import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/discovered_sound.dart';
import '../models/profile_stats.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import '../services/sound_collection_repository.dart';
import '../theme/sounddex_colors.dart';
import '../theme/sounddex_typography.dart';
import '../widgets/sound_icon.dart';
import '../widgets/sounddex_primitives.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _profileService = ProfileService();
  final _authService = AuthService();
  final _repository = SoundCollectionRepository();
  late Future<_ProfileData> _profileFuture;
  bool _isBusy = false;
  String? _actionError;

  @override
  void initState() {
    super.initState();
    _profileFuture = _loadProfile();
  }

  Future<_ProfileData> _loadProfile() async {
    final results = await Future.wait([
      _profileService.loadUsername(),
      _profileService.loadGlobalRank(),
      _repository.getDiscoveredSounds(),
    ]);
    final sounds = results[2] as List<DiscoveredSound>;
    final stats = ProfileStats.fromDiscoveries(sounds);
    return _ProfileData(
      username: results[0] as String,
      rank: results[1] as int?,
      stats: stats,
      medals: calculateProfileMedals(sounds, stats.currentStreak),
    );
  }

  Future<void> _editUsername(String currentUsername) async {
    final value = await showDialog<String>(
      context: context,
      builder: (_) => _UsernameEditDialog(initialUsername: currentUsername),
    );
    if (value == null) return;

    setState(() {
      _isBusy = true;
      _actionError = null;
    });
    try {
      await _profileService.updateUsername(value);
      if (mounted) setState(() => _profileFuture = _loadProfile());
    } on ProfileServiceException catch (error) {
      if (mounted) setState(() => _actionError = error.message);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _signOut() async {
    setState(() {
      _isBusy = true;
      _actionError = null;
    });
    try {
      await _authService.signOut();
      if (!mounted) return;
      _returnToLogin();
    } on AuthServiceException catch (error) {
      if (mounted) setState(() => _actionError = error.message);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _deleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer ton compte ?'),
        content: const Text(
          'Cette action supprimera définitivement ton compte et ses données '
          'sur le serveur. Ton carnet et tes enregistrements locaux seront '
          'conservés sur ce téléphone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer définitivement'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() {
      _isBusy = true;
      _actionError = null;
    });
    try {
      await _authService.deleteAccount();
      if (!mounted) return;
      _returnToLogin();
    } on AuthServiceException catch (error) {
      if (mounted) setState(() => _actionError = error.message);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  String _friendlyProfileError(Object error) {
    final message = error.toString().toLowerCase();
    if (message.contains('socket') ||
        message.contains('network') ||
        message.contains('connection') ||
        message.contains('failed to fetch') ||
        message.contains('timeout')) {
      return 'Connexion impossible. Vérifie ton réseau puis réessaie.';
    }
    if (message.contains('503') || message.contains('unavailable')) {
      return 'Le profil est temporairement indisponible. Réessaie plus tard.';
    }
    return 'Impossible de charger le profil. Réessaie dans un instant.';
  }

  void _returnToLogin() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  void dispose() {
    unawaited(_repository.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_authService.isAuthenticated) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profil')),
        body: const Center(child: Text('Connecte-toi pour participer')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: FutureBuilder<_ProfileData>(
        future: _profileFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _ProfileError(
              message: _friendlyProfileError(snapshot.error!),
              onRetry: () => setState(() => _profileFuture = _loadProfile()),
            );
          }
          if (!snapshot.hasData) {
            return const Padding(
              padding: EdgeInsets.all(24),
              child: ThinProgressBar(value: null),
            );
          }
          return _buildProfile(context, snapshot.data!);
        },
      ),
    );
  }

  Widget _buildProfile(BuildContext context, _ProfileData data) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        Center(
          child: Column(
            children: [
              Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: SoundDexColors.ink),
                ),
                child: Center(
                  child: Text(
                    data.username.isEmpty
                        ? '?'
                        : data.username[0].toUpperCase(),
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(data.username, style: SoundDexTypography.title),
                  IconButton(
                    tooltip: 'Modifier le pseudo',
                    onPressed: _isBusy
                        ? null
                        : () => _editUsername(data.username),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                  ),
                ],
              ),
              Text(
                'Explorateur, niveau ${data.stats.level}',
                style: const TextStyle(
                  color: SoundDexColors.accessibleSecondaryText,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Divider(color: SoundDexColors.line),
        Row(
          children: [
            _StatItem(value: '${data.stats.soundCount}', label: 'sons'),
            _StatItem(value: data.rank?.toString() ?? '—', label: 'rang'),
            _StatItem(
              value: '${data.stats.currentStreak}',
              label: 'jours de série',
            ),
          ],
        ),
        const Divider(color: SoundDexColors.line),
        const SizedBox(height: 12),
        Text('Médailles', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.spaceEvenly,
          spacing: 12,
          runSpacing: 12,
          children: data.medals.map((medal) {
            return _MedalBadge(medal: medal, iconName: _medalIcon(medal.name));
          }).toList(),
        ),
        if (_actionError != null) ...[
          const SizedBox(height: 16),
          Text(
            _actionError!,
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const SizedBox(height: 28),
        GhostButton(
          label: _isBusy ? 'Patiente…' : 'Se déconnecter',
          onPressed: _isBusy ? null : _signOut,
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: _isBusy ? null : _deleteAccount,
          child: const Text(
            'Supprimer mon compte',
            style: TextStyle(color: SoundDexColors.accessibleTerracotta),
          ),
        ),
      ],
    );
  }

  String _medalIcon(String name) => switch (name) {
    'Ornithologue' => 'oiseau',
    'Citadin' => 'moteur',
    'Météo' => 'orage',
    'Série de 7 jours' => 'vent',
    _ => 'carnet',
  };
}

class _UsernameEditDialog extends StatefulWidget {
  const _UsernameEditDialog({required this.initialUsername});

  final String initialUsername;

  @override
  State<_UsernameEditDialog> createState() => _UsernameEditDialogState();
}

class _UsernameEditDialogState extends State<_UsernameEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialUsername);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Modifier le pseudo'),
    content: Form(
      key: _formKey,
      child: TextFormField(
        controller: _controller,
        autofocus: true,
        maxLength: 20,
        decoration: const InputDecoration(labelText: 'Pseudo'),
        validator: (text) {
          final length = (text ?? '').trim().length;
          return length >= 3 && length <= 20
              ? null
              : 'Entre 3 et 20 caractères.';
        },
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Annuler'),
      ),
      FilledButton(
        onPressed: () {
          if (_formKey.currentState!.validate()) {
            Navigator.pop(context, _controller.text.trim());
          }
        },
        child: const Text('Enregistrer'),
      ),
    ],
  );
}

class _ProfileData {
  const _ProfileData({
    required this.username,
    required this.rank,
    required this.stats,
    required this.medals,
  });

  final String username;
  final int? rank;
  final ProfileStats stats;
  final List<ProfileMedal> medals;
}

class _StatItem extends StatelessWidget {
  const _StatItem({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(value, style: SoundDexTypography.title.copyWith(fontSize: 22)),
        Text(
          label,
          style: const TextStyle(color: SoundDexColors.accessibleSecondaryText),
        ),
      ],
    ),
  );
}

class _MedalBadge extends StatelessWidget {
  const _MedalBadge({required this.medal, required this.iconName});

  final ProfileMedal medal;
  final String iconName;

  @override
  Widget build(BuildContext context) {
    final color = medal.isEarned
        ? SoundDexColors.terracotta
        : SoundDexColors.locked;
    return Semantics(
      button: true,
      label:
          'Médaille ${medal.name}. '
          '${medal.isEarned ? 'Obtenue.' : medal.requirement}',
      child: InkWell(
        onTap: () => showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(medal.name),
            content: Text(
              medal.isEarned ? 'Médaille obtenue !' : medal.requirement,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Fermer'),
              ),
            ],
          ),
        ),
        child: SizedBox(
          width: 92,
          child: Column(
            children: [
              CustomPaint(
                painter: medal.isEarned ? null : _DashedCirclePainter(color),
                child: Container(
                  width: 54,
                  height: 54,
                  decoration: medal.isEarned
                      ? BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: color),
                        )
                      : null,
                  alignment: Alignment.center,
                  child: ExcludeSemantics(
                    child: SoundIcon(name: iconName, size: 27, color: color),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                medal.name,
                maxLines: 2,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: medal.isEarned
                      ? SoundDexColors.accessibleTerracotta
                      : SoundDexColors.accessibleSecondaryText,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedCirclePainter extends CustomPainter {
  const _DashedCirclePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final rect = Offset.zero & size;
    const dashCount = 24;
    const dashSweep = 0.13;
    for (var index = 0; index < dashCount; index++) {
      canvas.drawArc(
        rect,
        index * (6.283185307179586 / dashCount),
        dashSweep,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedCirclePainter oldDelegate) =>
      oldDelegate.color != color;
}

class _ProfileError extends StatelessWidget {
  const _ProfileError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          GhostButton(label: 'Réessayer', onPressed: onRetry),
        ],
      ),
    ),
  );
}
