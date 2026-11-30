import 'enums.dart';

/// One-tap starting points. Everything is editable after choosing one.
class RoutineTemplate {
  const RoutineTemplate(this.name, this.emoji, this.category, this.times, this.days, {this.tiny, this.time});
  final String name;
  final String emoji;
  final RoutineCategory category;
  final int times;
  final int days;
  final String? tiny;
  final String? time; // "HH:mm"
}

const routineTemplates = [
  RoutineTemplate('Sunscreen', '🧴', RoutineCategory.skin, 1, 1, tiny: 'Just face and neck', time: '08:00'),
  RoutineTemplate('Night skincare', '🌸', RoutineCategory.skin, 1, 1, tiny: 'Cleanse and moisturise', time: '21:30'),
  RoutineTemplate('Face mask', '🧖', RoutineCategory.skin, 1, 7),
  RoutineTemplate('Hair oiling', '🌿', RoutineCategory.hair, 1, 7, tiny: 'Just the ends'),
  RoutineTemplate('Scalp massage', '💆', RoutineCategory.hair, 3, 7, tiny: '2 minutes'),
  RoutineTemplate('Nail care', '💅', RoutineCategory.body, 1, 14),
  RoutineTemplate('Drink water', '💧', RoutineCategory.body, 1, 1, tiny: 'One glass'),
  RoutineTemplate('Stretch', '🧘', RoutineCategory.movement, 3, 7, tiny: '3 stretches'),
  RoutineTemplate('Walk', '🚶', RoutineCategory.movement, 4, 7, tiny: 'Around the block'),
  RoutineTemplate('Workout', '🏋️', RoutineCategory.movement, 3, 7, tiny: '10 minutes'),
  RoutineTemplate('Journal', '📓', RoutineCategory.windDown, 1, 1, tiny: 'One line', time: '22:00'),
  RoutineTemplate('Meditate', '🧠', RoutineCategory.windDown, 1, 1, tiny: '1 minute of breathing'),
  RoutineTemplate('Read', '📚', RoutineCategory.learning, 5, 7, tiny: 'One page'),
  RoutineTemplate('Plan tomorrow', '🗓️', RoutineCategory.custom, 1, 1, time: '21:00'),
  RoutineTemplate('Water plants', '🪴', RoutineCategory.custom, 2, 7),
];
