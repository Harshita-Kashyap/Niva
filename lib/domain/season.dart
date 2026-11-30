/// Four seasons tuned for India / northern hemisphere. Pure and testable.
enum Season { summer, monsoon, autumn, winter }

Season seasonOf(DateTime d) {
  final m = d.month;
  if (m >= 3 && m <= 5) return Season.summer;
  if (m >= 6 && m <= 9) return Season.monsoon;
  if (m == 10 || m == 11) return Season.autumn;
  return Season.winter; // Dec – Feb
}

extension SeasonInfo on Season {
  String get label => switch (this) {
        Season.summer => 'Summer',
        Season.monsoon => 'Monsoon',
        Season.autumn => 'Autumn',
        Season.winter => 'Winter',
      };

  String get emoji => switch (this) {
        Season.summer => '☀️',
        Season.monsoon => '🌧️',
        Season.autumn => '🍂',
        Season.winter => '❄️',
      };

  String get blurb => switch (this) {
        Season.summer => 'Warm days. Your garden is reaching for the light.',
        Season.monsoon => 'Rain on the leaves. Everything grows a little greener.',
        Season.autumn => 'Golden light. A good time to slow down and gather.',
        Season.winter => 'Quiet and cosy. Roots grow even when nothing shows.',
      };

  /// Plant growth stages for 0-2, 3-5, 6-9 and 10+ logs this month.
  List<String> get stages => switch (this) {
        Season.summer => ['🌱', '🌿', '🌻', '🌺'],
        Season.monsoon => ['🌱', '🍀', '🌿', '🪷'],
        Season.autumn => ['🌱', '🌿', '🍁', '🌼'],
        Season.winter => ['🌱', '🌿', '🌼', '🌸'],
      };

  /// Drifting ambient particle.
  String get particle => switch (this) {
        Season.summer => '✦',
        Season.monsoon => '💧',
        Season.autumn => '🍂',
        Season.winter => '❄',
      };
}

String stageEmoji(Season s, int logs) {
  final st = s.stages;
  return logs < 3 ? st[0] : logs < 6 ? st[1] : logs < 10 ? st[2] : st[3];
}
