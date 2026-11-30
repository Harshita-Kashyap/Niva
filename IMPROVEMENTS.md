# NIVA — Critical Review & Prioritised Roadmap

Legend: ✅ done in this patch · 🔧 needs you (Android/iOS files, run build) · P0 = fix now, P1 = next, P2 = nice, P3 = dream

## A. Verdict as a real user ("what did I do today / when's next?")
Strengths: calm tone, offline, no account, "tiny version" + skip/snooze without guilt, gentle period-day mode.
Weaknesses that hurt the core job:
1. Can't answer "when do I do it next?" — cards never showed last-done or next date. ✅
2. Day 1 felt like failure: never-done items were "overdue / Still waiting for you". ✅
3. Home showed 1 "Right now" + max 3 "Coming up"; the rest of today was invisible. ✅
4. Orb counted *every* routine (e.g. 1/8) so it could never fill — demotivating. ✅
5. Reminder was one generic daily ping, fired even when all done, ignored per-routine times. ✅ (partly)
6. Accidental tap = silent un-log/log, no undo. ✅
7. Weekly items said "Done this week ✓" when done today (misleading). ✅
8. Can't log something you did yesterday / forgot ("backfill"). ❌ → P0 below
9. Long-press is the only path to Edit/Skip/Snooze — undiscoverable. ❌
10. App left open past midnight showed yesterday's state. ✅ (refresh on resume)

## B. Verdict as a developer
Good: clean layers (domain/data/features), rules+history model, pure scheduler, Drift, Riverpod.
Issues found:
- Scheduler used `inHours/24` (late-night log → "0.4 days") → now calendar-day maths ✅
- `watchAllWithStatus` re-reads *whole* history 5× per change (5 table watchers) → debounce + date-bound. ❌ P1
- `EnumConverter.fromSql` silently falls back to `values.first` → corrupt data hides. ❌ P1
- Seed inserts one-by-one, not in a transaction. ❌ P2
- `updateRoutine` doesn't persist `preferredTime`/`carryOver`; `preferredTime`, `carryOver`, `eventBased`, `monthly`, `conditional`, dependencies have **no UI or logic** (dead schema). ❌ P1
- Stale notification channel id `ritua_daily` (old name) ✅; fixed-UTC trick drifted at DST → now rolling one-shots ✅
- `removeTodaysCompletion` deletes *all* of today's completions (can't have 2 logs/day). ❌ P2
- Snooze rows accumulate forever; skips can't be undone. ❌ P2
- Accessibility: 28dp check target (now 48dp ✅), 10sp nav labels, emoji-only icons without semantics, no large-text testing. ❌ P1
- Only 5 tests, all in `widget_test.dart`; no DB, UI or notification tests. ✅ (now ~30)
- `README` is Flutter boilerplate; no CI. ❌ P2

## C. Done in round 1 (round 2 is tracked in TRACKER.md)
| Change | File |
|---|---|
| last-done / next-due / neverDone on every routine, calendar-day maths, neutral never-done, honest copy | `domain/scheduler/routine_scheduler.dart`, `models/routine_with_status.dart` |
| Home: full "Also today" list, "Done today" list, orb = due-today only, Undo snackbar, refresh on resume | `features/home/home_screen.dart` |
| 48dp tap target | `shared/widgets/routine_card.dart` |
| Smart reminders: names what's due, silent when all done, re-planned on every data change, 7-day one-shots | `domain/reminders/reminder_planner.dart`, `core/notifications/notification_service.dart`, `app/main_shell.dart`, `profile_screen.dart` |
| Skin seed routine (Skin tab was empty) | `data/seed/seed_data.dart` |
| `AppDatabase.forTesting` | `data/local/app_database.dart` |
| New icon: new sprout + sparkles (sage/ivory/gold), adaptive + mono + splash | `assets/icon/*` |
| Tests | `test/domain/*`, `test/data/*` |

## D. Prioritised backlog
### P0 — core usability (do next)
1. **Backfill / "I did it on…"**: date picker on the action sheet + "Log earlier" in Home. Needs `recordCompletion(id, at:)`.
2. **First-run "When did you last do each?"** step in onboarding (chips: today / yesterday / this week / not sure) → accurate schedule from day 1.
3. **Quick-log FAB**: search-as-you-type list of all routines → one tap logs. Replace the hidden long-press with a visible ⋯ button on each card; keep long-press as shortcut.
4. **Tap notification → open Home** (payload + `onDidReceiveNotificationResponse`); add notification action buttons "Done" / "Tomorrow".
5. 🔧 Android: `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `ScheduledNotificationReceiver` + `ScheduledNotificationBootReceiver` in `AndroidManifest.xml` (without these reminders die after reboot). The android/ folder wasn't in the zip — send it if you want me to patch it.
6. Per-routine reminder time (`preferredTime` already in schema) and "remind me only if due".

### P1 — reliability & depth
7. Timeline view per routine: list of past logs, edit/delete a single log, streak/gap chart.
8. Undo for Skip and Snooze (snackbar), and clear stale overrides.
9. Debounced, date-bounded `watchAllWithStatus` (single combined Drift query / `Rx.combineLatest`); add DB indexes on `completions(routineId, completedAt)`.
10. Strict enum parsing + migration tests (schema v2→v3).
11. Implement or remove: `eventBased`, `monthly`, `conditional`, dependencies, `carryOver` (e.g. "Conditioner after Shampoo" UI).
12. Accessibility pass: min 12sp labels, TalkBack labels on nav + orb, dynamic text 200%, contrast check for terracotta/sage in dark mode.
13. Backup **import** (export exists) + auto-backup to a user-picked folder.

### P2 — polish
14. Home screen widget (Android) / Quick Settings tile: "Today 3/5" + tap to mark.
15. Smart suggestions: "You usually wash hair on Sundays" (day-of-week histogram from history).
16. Streak that forgives: "5 of last 7 days" instead of strict streaks.
17. Snooze options (tonight / 2 days / next week), not only tomorrow.
18. Haptics + subtle confetti/sparkle on 100% orb (ties to the new icon).
19. Empty states with one-tap "Add popular routines" templates (skin AM/PM, nails, laundry, plants).
20. CI: `flutter analyze` + `flutter test` on push; README + screenshots.

### P3 — ideas that would make it awesome
21. **Cycle-aware scheduling**: auto-delay waxing/hair-removal/intense workouts around period; suggest hair mask in luteal phase (always "estimated").
22. **"Do it with me" mode**: guided 2-minute timer per routine (mask: 20 min timer + notification when done).
23. **Product tracker**: log product used, ml/expiry ("serum opens 12 Oct, expires in 6 mo").
24. **Weekly gentle recap**: "You cared for yourself 14 times — hair mask is 3 days away."
25. Optional encrypted cloud sync (Drive/iCloud) — keep offline-first.
26. Photo journal for hair/skin progress, stored locally.
27. Voice/Assistant shortcut: "Hey Google, log shampoo in Niva".

## E. What I need from you
- Run: `flutter pub get && flutter test && flutter pub run flutter_launcher_icons && dart run flutter_native_splash:create`
- Paste any compile errors (I couldn't compile). Likeliest spots: `home_screen.dart` (new State class), `main_shell.dart` (ConsumerState).
- Send `android/app/src/main/AndroidManifest.xml` for P0-5.
- Tell me which P0 you want next; backfill + onboarding "last done" is my pick.
