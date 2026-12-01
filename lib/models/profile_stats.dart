import 'discovered_sound.dart';

class ProfileStats {
  const ProfileStats({
    required this.soundCount,
    required this.level,
    required this.currentStreak,
  });

  final int soundCount;
  final int level;
  final int currentStreak;

  factory ProfileStats.fromDiscoveries(
    List<DiscoveredSound> discoveries, {
    DateTime? now,
  }) {
    final today = now ?? DateTime.now();
    final dates = discoveries
        .map(
          (sound) => DateTime(
            sound.discoveredAt.year,
            sound.discoveredAt.month,
            sound.discoveredAt.day,
          ),
        )
        .toSet();
    var cursor = DateTime(today.year, today.month, today.day);
    if (!dates.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }

    var streak = 0;
    while (dates.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    return ProfileStats(
      soundCount: discoveries.length,
      level: discoveries.length ~/ 10 + 1,
      currentStreak: streak,
    );
  }
}

class ProfileMedal {
  const ProfileMedal({
    required this.name,
    required this.requirement,
    required this.isEarned,
  });

  final String name;
  final String requirement;
  final bool isEarned;
}

List<ProfileMedal> calculateProfileMedals(
  List<DiscoveredSound> sounds,
  int currentStreak,
) {
  final labels = sounds.map((sound) => sound.name.toLowerCase()).toList();
  final birdCount = labels
      .where((name) => name.contains('bird') || name.contains('oiseau'))
      .length;
  final cityCount = labels.where(_isCitySound).length;
  final hasWind = labels.any(
    (name) => name.contains('wind') || name.contains('vent'),
  );
  final hasStorm = labels.any(
    (name) =>
        name.contains('thunder') ||
        name.contains('storm') ||
        name.contains('orage'),
  );

  return [
    ProfileMedal(
      name: 'Premier son',
      requirement: 'Découvre au moins un son.',
      isEarned: sounds.isNotEmpty,
    ),
    ProfileMedal(
      name: 'Ornithologue',
      requirement: 'Découvre 5 sons d’oiseaux.',
      isEarned: birdCount >= 5,
    ),
    ProfileMedal(
      name: 'Citadin',
      requirement: 'Découvre 5 sons de la ville.',
      isEarned: cityCount >= 5,
    ),
    ProfileMedal(
      name: 'Météo',
      requirement: 'Découvre le vent et l’orage.',
      isEarned: hasWind && hasStorm,
    ),
    ProfileMedal(
      name: 'Série de 7 jours',
      requirement: 'Découvre au moins un son pendant 7 jours consécutifs.',
      isEarned: currentStreak >= 7,
    ),
  ];
}

bool _isCitySound(String name) {
  const cityTerms = [
    'car',
    'traffic',
    'vehicle',
    'engine',
    'siren',
    'train',
    'aircraft',
    'road',
    'horn',
    'bus',
    'truck',
    'motor',
    'urban',
    'city',
    'construction',
    'brake',
    'moteur',
    'sirène',
  ];
  return cityTerms.any(name.contains);
}
