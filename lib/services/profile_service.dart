import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_config.dart';

class ProfileServiceException implements Exception {
  const ProfileServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ProfileService {
  SupabaseClient get _client {
    final client = supabaseClient;
    if (client == null || client.auth.currentUser == null) {
      throw const ProfileServiceException(
        'Connecte-toi pour accéder au profil.',
      );
    }
    return client;
  }

  Future<String> loadUsername() async {
    try {
      final userId = _client.auth.currentUser!.id;
      final profile = await _client
          .from('profiles')
          .select('username')
          .eq('id', userId)
          .maybeSingle();
      return profile?['username'] as String? ??
          _client.auth.currentUser!.userMetadata?['username'] as String? ??
          'Explorateur';
    } on PostgrestException catch (error) {
      throw ProfileServiceException(
        'Impossible de charger le profil : ${error.message}',
      );
    }
  }

  Future<void> updateUsername(String username) async {
    final normalized = username.trim();
    if (normalized.length < 3 || normalized.length > 20) {
      throw const ProfileServiceException(
        'Le pseudo doit contenir entre 3 et 20 caractères.',
      );
    }
    try {
      await _client
          .from('profiles')
          .update({'username': normalized})
          .eq('id', _client.auth.currentUser!.id);
    } on PostgrestException catch (error) {
      if (error.code == '23505' ||
          error.message.toLowerCase().contains('duplicate')) {
        throw const ProfileServiceException(
          'Ce pseudo est déjà utilisé. Choisis-en un autre.',
        );
      }
      throw ProfileServiceException(
        'Impossible de modifier le pseudo : ${error.message}',
      );
    }
  }

  Future<int?> loadGlobalRank() async {
    try {
      final row = await _client
          .from('leaderboard')
          .select('total')
          .eq('user_id', _client.auth.currentUser!.id)
          .maybeSingle();
      if (row == null) return null;
      final total = (row['total'] as num).toInt();
      final higher = await _client
          .from('leaderboard')
          .select('user_id')
          .gt('total', total)
          .count(CountOption.exact);
      return higher.count + 1;
    } on PostgrestException catch (error) {
      throw ProfileServiceException(
        'Impossible de charger le rang : ${error.message}',
      );
    }
  }
}
