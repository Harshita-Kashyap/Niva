# Niva — Architecture

Flutter · Riverpod · Drift (SQLite) · flutter_local_notifications · shared_preferences. Offline-first, no backend.

## 1. Layers
```
lib/
 main.dart                 bootstrap (DB, notifications, ProviderScope)
 app/                      NivaApp (theme, text-scale clamp), MainShell (nav, responsive), providers.dart
 core/                     theme (colors, spacing, motion, radius), notifications, utils (dates, id, time_format)
 domain/                   PURE Dart — no Flutter/DB imports → fully unit-tested
   enums.dart  frequency.dart  routine_templates.dart
   models/                 RoutineRule, RoutineWithStatus, PeriodEntryModel, CycleSettings, CompletionRecord
   scheduler/              RoutineScheduler (status/next-due/suggestions), CycleCalculator
   reminders/              ReminderPlanner (what to notify and when)
 data/
   local/app_database.dart Drift schema + migrations + index
   repositories/           RoutineRepository, PeriodRepository (only place that touches the DB)
   seed/ export/
 features/                 home, care, rhythm, insights, profile, onboarding  (screens + sheets)
 shared/widgets/           RoutineCard, DailyOrb, FadeSlideIn, SparkleBurst, NumberStepper, routine_actions
```
Dependency rule: `features → app/providers → data → domain`. `domain` depends on nothing.

## 2. Data model (SQLite)
| Table | Purpose |
|---|---|
| routines | the *rule*: name, category, frequencyType, targetCount, windowDays, priority, minimumGapDays, tinyVersion, emoji, preferredTime, enabled |
| completions | every time you did something (normal / minimum) with timestamp |
| routine_skips | "skip today" markers |
| schedule_overrides | snoozes ("back tomorrow") |
| routine_dependencies | "B follows A" |
| period_entries | start, optional end, notes |
Prefs (SharedPreferences): onboarded, theme_mode, reminder_on/h/m, cycle_len, period_len, user_name.
**Key idea:** status is never stored. It is *derived* each time from rule + history, so editing a rule or back-filling a day instantly and correctly changes everything.

### Journal (non-routine personal data)
`domain/journal_state.dart` holds *why* notes, weekly intentions (keyed by Monday), today's picks and check-ins as one immutable, JSON-serialisable object; `JournalNotifier` persists it under `journal_v1` in SharedPreferences (pruned on write; decode never throws). Chosen over new Drift tables so no schema migration/codegen is needed. **Migration path**: add tables, import `JournalState.decode(...)` once in `onUpgrade`, then delete the key.
Pure insight modules in `domain/insights/`: `TimingInsights`, `WeeklyRecap`, `CheckInInsights`.

## 3. Data flow
```mermaid
flowchart LR
  UI[Screens / sheets] -- user action --> Repo[Repositories]
  Repo -- write --> DB[(Drift / SQLite)]
  DB -- table watch --> Repo
  Repo -- debounced 40 ms --> Eval[RoutineScheduler.evaluate]
  Eval --> Stream[routinesProvider: List RoutineWithStatus]
  Stream --> UI
  Stream --> Shell[MainShell listener]
  Shell --> Planner[ReminderPlanner] --> Notif[NotificationService]
```
1. Tap ○ → `recordCompletion` inserts a row.
2. Drift notifies; the repository coalesces 5 table streams into one emit, reads rules + last ~13 months of completions, runs the scheduler for each routine.
3. `routinesProvider` pushes `RoutineWithStatus` (status, priority, subtitle, lastDone, nextDue, completedToday, snoozedUntil) to the UI.
4. `MainShell` listens and re-plans notifications.
Home also refreshes on app resume and at midnight.

## 4. Scheduler (heart of the app)
- **Daily**: due until done today; yesterday carries no debt.
- **N times per window / every N days**: ideal gap = windowDays ÷ targetCount; progress = daysSinceLast ÷ idealGap → *onTrack (<0.7) → dueSoon → due (≥1) → overdue (≥1.5)*; reaching the target in the window = onTrack; `minimumGapDays` holds it on-track.
- Never-done → neutral `dueSoon` + "Not logged yet".
- Priority demotes/promotes the *action* level (low → "soon"); skipped/snoozed/paused/completed override.
- `nextDue = lastDone + max(idealGap, minimumGap)`.
- All calendar maths uses `core/utils/dates.dart` (DST-safe).
- `getNextBestActions(energy, minutes, gentleDay)` powers "What should I do?".

## 5. Cycle engine
`CycleCalculator.compute(entries, defaultCycleLength, defaultPeriodLength)`: needs 1 entry; ignores future starts and gaps outside 10–120 days; with ≥2 valid gaps uses the mean of the last 3 (window ± max(2, stdDev≤5) days) else the user's setting. Period end = recorded end, else start + periodLength − 1 (`PeriodEntryModel.effectiveEnd`).

## 6. Notifications
`ReminderPlanner` (pure) → `NotificationService` (plugin). Rolling one-shot schedule, rebuilt on every change: daily check-in for 7 days (today's text is real; silent if nothing due) + per-routine reminders for routines with a time (3-day horizon, capped at 40). One-shots avoid DST drift; boot receivers in the manifest restore them after reboot.

Notification buttons: routine reminders carry `payload = routineId` and Done/Tomorrow actions; `app/notification_actions.dart` is a top-level `@pragma('vm:entry-point')` handler that opens a short-lived Drift connection in the background isolate and calls `recordCompletion` / `snoozeUntilTomorrow`. The UI refreshes on next resume.

## 6b. Calm controls, privacy, backup (Round 6)
- `AppSettings` (domain) + `SettingsNotifier` (SharedPreferences): quiet hours, vacation window, gentle day, app lock, private notifications. `ReminderRules` (pure) answers `allows(DateTime)`; `ReminderPlanner.timedReminders(..., rules:)` and `NotificationService.scheduleUpcoming(rules:, private:)` apply it. `app/reminder_sync.dart` is the single place that re-plans notifications (called from `MainShell` on routine *or* settings change, and from the reminder switch).
- `ComingUp.compute` projects each routine's `nextDue` + pacing gap over 7 days. `RoutineWithStatus.activeDaysLast7` powers the forgiving ring.
- App lock: `core/security/authenticator.dart` (seam over `local_auth`, three outcomes: success/failed/unavailable) + `app/lock_gate.dart` (wraps the whole app in `MaterialApp.builder`; locks at launch and after 30 s in background; fail-safe "turn off" path). Enabling requires a successful authentication first.
- Backup v2: `buildExportJson(db, extras:)` / `importWithExtras` (idempotent merge, accepts legacy "Ritua" files); `BackupCrypto` = gzip → AES-256-GCM, key = PBKDF2-HMAC-SHA256 (150 000 iterations, random salt/nonce per backup), text format `NIVA1.<iterations>.<base64>`. Preference-backed data (cycle settings, name, journal) travels in `extras`.

- Home-screen widget: `WidgetSummary` (pure) → `pushWidget` (`home_widget` shared data) → native `NivaWidgetProvider.kt` renders `res/layout/niva_widget.xml`. A `widget_date` stamp lets the widget show a neutral state after midnight. The Done button fires `niva://done` to `widgetBackgroundCallback` (background isolate, own Drift connection) which marks `widget_next_id` and re-pushes. Names are hidden when App lock/private mode is on.

## 6c. Body-aware & personal (Round 7)
- **Journal v2** (`journal_state.dart`): adds `cycleModes`, `guides`, `colors` and check-in `tags`; v1 blobs still decode. Still one JSON blob in SharedPreferences (`journal_v1`).
- **Cycle awareness**: `CycleAwareness.apply` is a pure transform used by `todayRoutinesProvider` (Home, widget and reminders all read this derived list instead of the raw `routinesProvider`). `ComingUp.compute(pausedOnPeriod:, isPeriodDay:)` applies it to forecasts; `periodDayCheckProvider` covers recorded + predicted period days.
- **Guided sessions**: `GuidedPlan` (pure timing: even split of total time across steps) + `GuidedSessionScreen` (1 s `Timer.periodic`, haptics per step, logs only on explicit confirmation).
- **Tag insights**: `TagInsights.compute` compares how often a tag appears when a routine was / wasn't done in the last 3 days; needs ≥10 check-ins, ≥3 tagged days and a ≥30 pp gap; wording always says "a pattern, not proof".
- **Products**: `Product` / `ProductsState` (pure; clamped month arithmetic, status, used fraction, cost per use) persisted by `ProductsNotifier` under `products_v1`; included in backups.
- **Seasons**: `Season`/`seasonOf` (pure) drive `GardenView` colours, plants and a particle painter (respects reduce-motion).
- **Localization**: `AppStrings` + `context.tr(key)` (English/Hindi map, synchronous delegate so the first frame is correct), `flutter_localizations` for pickers, `Intl.defaultLocale` for dates, language in `AppSettings`. Domain-generated sentences are not translated yet (documented limitation).

## 7a. Premium design system (Round 5)
- Tokens: `AppColors` ("Moonstone & Amethyst", light/dark, + `signature`/`glow` gradients), `AppShadows` (soft/lifted; hairline in dark), `AppMotion` (micro 160 · quick 200 · standard 320 · emphasis 500 · ambient 1200 · celebrate 1100 ms; enter/exit/emphasized/playful/spring curves), `AppRadius`, `AppSpacing`. Contrast is enforced by `test/core/theme_contrast_test.dart`.
- `AppTheme` configures every Material component (buttons, chips, inputs, sheets, dialogs, pickers, snackbar, FAB, rail) so screens need no one-off styling; Fraunces for display/numbers, DM Sans for UI.
- Motion: Material motion via the `animations` package — fade-through (tabs), shared-axis (pushed routes + onboarding), container transform (Add routine). Custom: `FadeSlideIn`, swipe `Dismissible` that springs back, orb painter (sweep gradient + breathing glow), `SparkleBurst`, `AnimatedCount`, shimmer `SkeletonBox`, `EmptyState`.
- Performance rules: glass blur only on the nav pill; animate transform/opacity; repeating controllers are always disposed; every animation checks `MediaQuery.disableAnimations`.

## 7. UI system
- Tokens: `AppColors` (ThemeExtension, light/dark), `AppSpacing`, `AppRadius`, `AppMotion` (160/320/1200 ms, 4 curves).
- Motion: `FadeSlideIn` staggered entrance, bouncing check, orb sweep + `SparkleBurst`, tab cross-fade, animated nav pill. Honors `disableAnimations`.
- Responsive: content max-width 680; `NavigationRail` ≥ 720 dp; text scale clamped 0.9–1.4; sheets are scrollable & keyboard-safe; 48 dp targets; semantics labels on interactive controls.

## 8. Testing
`test/domain` (scheduler, cycle, planner, frequency, time, templates) · `test/data` (in-memory Drift repository tests) · `test/widgets_test.dart` (card, stepper, entrance). Run `flutter test`.

## 9. Extending
- *New field on a routine*: add column in `app_database.dart`, bump `schemaVersion`, write migration, run `dart run build_runner build`, map in repository + `RoutineRule`.
- *New frequency type*: add to `FrequencyType`, handle in `RoutineScheduler._computeStatus/_nextDue`, expose in `Frequency`, add tests.
- *Custom categories / per-routine colour* need a schema change (see above) — not yet done.
