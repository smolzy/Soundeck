import 'package:flutter_test/flutter_test.dart';
import 'package:sounddex/models/discovered_sound.dart';
import 'package:sounddex/models/profile_stats.dart';

void main() {
  test('calculates level and an active consecutive-day streak', () {
    final today = DateTime(2026, 11, 30);
    final discoveries = List.generate(
      21,
      (index) =>
          _sound('Sound $index', today.subtract(Duration(days: index % 7))),
    );

    final stats = ProfileStats.fromDiscoveries(discoveries, now: today);

    expect(stats.soundCount, 21);
    expect(stats.level, 3);
    expect(stats.currentStreak, 7);
  });

  test('awards weather medal only when wind and storm are both found', () {
    final medals = calculateProfileMedals([
      _sound('Wind', DateTime(2026, 11, 30)),
    ], 0);

    expect(medals.first.isEarned, isTrue);
    expect(
      medals.singleWhere((medal) => medal.name == 'Météo').isEarned,
      isFalse,
    );
  });
}

DiscoveredSound _sound(String name, DateTime date) => DiscoveredSound(
  name: name,
  discoveredAt: date,
  bestScore: 0.8,
  audioPath: '$name.wav',
);
