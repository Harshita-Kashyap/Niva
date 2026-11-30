import '../enums.dart';

/// "Never store your routines as fixed dates. Store them as rules +
/// history" — this is the rule half. It never changes when you complete
/// or skip an occurrence; only Add/Edit routine touches it.
class RoutineRule {
  const RoutineRule({
    required this.id,
    required this.name,
    required this.category,
    required this.frequencyType,
    required this.targetCount,
    required this.windowDays,
    this.carryOver = false,
    this.minimumGapDays,
    this.priority = RoutinePriority.normal,
    this.preferredTime,
    this.enabled = true,
    required this.createdAt,
    required this.updatedAt,
    this.emoji = '🌿',
    this.tinyVersion,
  });

  final String id;
  final String name;
  final RoutineCategory category;
  final FrequencyType frequencyType;
  final int targetCount;
  final int windowDays;
  final bool carryOver;
  final int? minimumGapDays;
  final RoutinePriority priority;
  final String? preferredTime;
  final bool enabled;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String emoji;
  final String? tinyVersion;

  RoutineRule copyWith({
    String? name,
    RoutineCategory? category,
    FrequencyType? frequencyType,
    int? targetCount,
    int? windowDays,
    bool? carryOver,
    int? minimumGapDays,
    RoutinePriority? priority,
    String? preferredTime,
    bool? enabled,
    DateTime? updatedAt,
    String? emoji,
    String? tinyVersion,
  }) {
    return RoutineRule(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      frequencyType: frequencyType ?? this.frequencyType,
      targetCount: targetCount ?? this.targetCount,
      windowDays: windowDays ?? this.windowDays,
      carryOver: carryOver ?? this.carryOver,
      minimumGapDays: minimumGapDays ?? this.minimumGapDays,
      priority: priority ?? this.priority,
      preferredTime: preferredTime ?? this.preferredTime,
      enabled: enabled ?? this.enabled,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      emoji: emoji ?? this.emoji,
      tinyVersion: tinyVersion ?? this.tinyVersion,
    );
  }
}
