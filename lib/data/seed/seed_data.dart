import '../../core/utils/id.dart';
import '../../domain/enums.dart';
import '../../domain/models/routine_rule.dart';

/// First-launch seed set — the same examples the plan used throughout
/// (shampoo 2x/7d, conditioner weekly, hair mask 1x/14d, daily reading,
/// body wash, waxing). The person can edit or delete every one of these;
/// nothing here is special beyond being the starting point.
List<RoutineRule> buildSeedRoutines() {
  final now = DateTime.now();
  RoutineRule rule({
    required String name,
    required RoutineCategory category,
    required FrequencyType type,
    required int target,
    required int window,
    RoutinePriority priority = RoutinePriority.normal,
    String emoji = '🌿',
  }) {
    return RoutineRule(
      id: newId('routine'),
      name: name,
      category: category,
      frequencyType: type,
      targetCount: target,
      windowDays: window,
      priority: priority,
      createdAt: now,
      updatedAt: now,
      emoji: emoji,
    );
  }

  return [
    rule(
      name: 'Shampoo',
      category: RoutineCategory.hair,
      type: FrequencyType.timesPerWindow,
      target: 2,
      window: 7,
      emoji: '🧴',
    ),
    rule(
      name: 'Conditioner',
      category: RoutineCategory.hair,
      type: FrequencyType.timesPerWindow,
      target: 1,
      window: 7,
      emoji: '🫧',
    ),
    rule(
      name: 'Hair mask',
      category: RoutineCategory.hair,
      type: FrequencyType.timesPerWindow,
      target: 1,
      window: 14,
      emoji: '🌿',
    ),
    rule(
      name: 'Face wash & moisturiser',
      category: RoutineCategory.skin,
      type: FrequencyType.daily,
      target: 1,
      window: 1,
      emoji: '🌸',
    ),
    rule(
      name: 'Reading',
      category: RoutineCategory.learning,
      type: FrequencyType.daily,
      target: 1,
      window: 1,
      emoji: '📖',
    ),
    rule(
      name: 'Body wash',
      category: RoutineCategory.body,
      type: FrequencyType.timesPerWindow,
      target: 2,
      window: 7,
      emoji: '🫧',
    ),
    rule(
      name: 'Waxing',
      category: RoutineCategory.body,
      type: FrequencyType.timesPerWindow,
      target: 1,
      window: 30,
      priority: RoutinePriority.important,
      emoji: '✨',
    ),
    rule(
      name: 'Evening wind-down',
      category: RoutineCategory.windDown,
      type: FrequencyType.daily,
      target: 1,
      window: 1,
      priority: RoutinePriority.essential,
      emoji: '🌙',
    ),
  ];
}
