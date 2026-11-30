/// Domain-level enums. These are the single source of truth — the database
/// stores them as their `.name` string via EnumConverter, and the UI reads
/// them straight from here. Never redefine these elsewhere.
library;

enum RoutineCategory { hair, skin, body, movement, windDown, learning, cycle, custom }

enum RoutinePriority { low, normal, important, essential }

enum FrequencyType { daily, timesPerWindow, everyNDays, monthly, eventBased, conditional }

enum CompletionType { normal, minimum, partial, manual }

enum DependencyType { hard, soft, conditional }

/// Calculated, not stored directly — recomputed fresh from rule + history
/// every time the scheduler runs.
enum RoutineStatus { completed, onTrack, dueSoon, due, overdue, skipped, paused }

/// The bucket the adaptive engine sorts a routine into for
/// "what should I do now?" — NOW / SOON / LATER / OPTIONAL from the plan.
enum ActionPriority { now, soon, later, optional }
