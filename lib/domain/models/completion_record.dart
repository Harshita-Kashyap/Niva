import '../enums.dart';

class CompletionRecord {
  const CompletionRecord({
    required this.id,
    required this.routineId,
    required this.completedAt,
    this.type = CompletionType.normal,
    this.notes,
  });

  final String id;
  final String routineId;
  final DateTime completedAt;
  final CompletionType type;
  final String? notes;
}
