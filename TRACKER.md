# NIVA — Work Tracker
Status: ⬜ todo · 🟨 in progress · ✅ done (code written, awaiting your run) · 🔧 needs your action · ⏭ deferred
Update rule: every work session edits this file first and last.

## Round 1 (earlier)
| # | Item | Status |
|---|---|---|
| R1-1 | last-done/next-due copy, neutral never-done, calendar-day maths | ✅ |
| R1-2 | Home "Also today"/"Done today", orb = due-today, Undo snackbar, resume refresh | ✅ |
| R1-3 | Smart reminders (ReminderPlanner + rolling one-shots) | ✅ |
| R1-4 | New icon (sprout + sparkles), splash, adaptive, mono | ✅ |
| R1-5 | AndroidManifest boot receivers/permissions | ✅ verified OK (user file) |

## Round 2 (this session)
### A. Cycle / period
| # | Item | Status |
|---|---|---|
| A1 | Cycle settings (usual cycle length, period duration) persisted | ✅ |
| A2 | Add last period with start date + duration (not just end date) | ✅ |
| A3 | Predictions work from 1 period + settings; learn from history after 2+ | ✅ |
| A4 | Late-period handling ("N days late"), adaptive window from variability | ✅ |
| A5 | Quick actions: "Period started today" / "ended today" | ✅ |
| A6 | Ignore absurd cycle lengths (<10, >120 d); no future start dates; duplicate guard | ✅ |
| A7 | Calendar + Home banner use configured duration when no end date | ✅ |
### B. Workflow
| # | Item | Status |
|---|---|---|
| B1 | Backfill: "Log for another day…" | ✅ |
| B2 | Onboarding: "When did you last do each?" page | ✅ |
| B3 | Onboarding: cycle setup page (last period, lengths) | ✅ |
| B4 | Card tap opens actions; visible ⋯ button; 48dp check | ✅ |
| B5 | Undo for Skip / Snooze; Cancel snooze; Undo skip | ✅ |
| B6 | Care list sorted by urgency | ✅ |
| B7 | Midnight auto-refresh timer on Home | ✅ |
| B8 | "Log something" quick-log sheet (search → one tap, Undo) for items not on today's list | ✅ |
| B9 | No spinner flicker on resume/refresh (`skipLoadingOnReload`) | ✅ |
### C. Animations / feel
| # | Item | Status |
|---|---|---|
| C1 | Staggered entrance (FadeSlideIn) on all screens | ✅ |
| C2 | Animated check (bounce + haptic), done-card fade | ✅ |
| C3 | Orb count transition + sparkle burst at 100% | ✅ |
| C4 | Tab cross-fade/slide, animated nav pill | ✅ |
| C5 | AnimatedSwitcher for Right-now card, AnimatedSize for lists | ✅ |
### D. Responsive / a11y
| # | Item | Status |
|---|---|---|
| D1 | Max content width, NavigationRail on wide/landscape | ✅ |
| D2 | Text-scale clamp (1.0–1.4), nav labels ≥12sp always visible, semantics | ✅ |
| D3 | Scrollable bottom sheets (no overflow on small phones), bottom padding for FAB | ✅ |
### E. Logic / robustness fixes
| # | Item | Status |
|---|---|---|
| E1 | DST-safe day maths (daysBetween/addDays helpers) | ✅ |
| E2 | Edit routine keeps custom emoji + preferredTime/carryOver persisted | ✅ |
| E3 | Coalesced stream emits (1 rebuild, not 5), date-bounded history query | ✅ |
| E4 | DB index on completions(routine_id, completed_at) via beforeOpen (no codegen) | ✅ |
| E5 | Seed in one transaction; purge stale snoozes at startup | ✅ |
| E6 | Snooze replaces previous snooze (no accumulation) | ✅ |
### F. Tests
| # | Item | Status |
|---|---|---|
| F1 | cycle_calculator tests (defaults, 1 entry, late, outliers, DST) | ✅ |
| F2 | repository tests (backfill, undo skip/snooze, snooze replace, purge) | ✅ |
| F3 | widget tests (RoutineCard, FadeSlideIn, NumberStepper) | ✅ |
### G. Deferred (see IMPROVEMENTS.md)
Home-screen widget, product tracker, cloud sync, import backup, notification action buttons, per-routine reminder time UI.

## Round 3 — personalisation + docs
| # | Item | Status |
|---|---|---|
| H1 | Custom frequency ("N times within D days"), friendly description, safe clamping | ✅ |
| H2 | Pick any icon (grid + type any emoji); edit keeps it | ✅ |
| H3 | Time of day per routine (presets + exact), shown on card, orders Home | ✅ |
| H4 | Per-routine timed reminders (only on due days); daily check-in excludes them | ✅ |
| H5 | 15 one-tap routine templates | ✅ |
| H6 | Importance (segmented), rest-between up to 7 d, tiny version, follows | ✅ |
| H7 | Your name in greeting; Cycle settings shortcut in Me | ✅ |
| H8 | **Fixed latent compile error**: ProfileScreen used `ref` in a plain State → now ConsumerStatefulWidget | ✅ |
| H9 | Docs: USER_GUIDE.md, ARCHITECTURE.md, README | ✅ |
| H10 | Tests: frequency, time format, templates, timed reminders | ✅ |
| H11 | Custom categories / per-routine colour | ⏭ needs DB column + build_runner |
| H12 | Fixed 2 test-code bugs in widgets_test.dart (merged semantics label; missing pump between taps) | ✅ |

## Round 4 — intentional companion
| # | Item | Status |
|---|---|---|
| I1 | Weekly intention (focus 1–3 routines, shown first, progress) | ✅ |
| I2 | Routine "why" (editable, shown on Right-now card + sheet) | ✅ |
| I3 | 10-second evening check-in (mood+energy) + mood↔care insight | ✅ |
| I4 | "Pick your 3 for today" plan | ✅ |
| I5 | Smart timing suggestion (learned from your logs) | ✅ |
| I6 | Notification buttons Done / Tomorrow (works without opening app) | ✅ |
| I7 | Weekly recap card (Insights) | ✅ |
| I8 | Desktop polish: mouse-drag scroll, width cap, rail | ✅ |
| I9 | Tests for all pure logic + journal persistence | ✅ |
Storage note: I1–I4 use a versioned JSON blob in SharedPreferences (no DB schema change → no build_runner). Migration path to Drift tables documented in ARCHITECTURE.md.

| I10 | Orb ignores skipped picks; check-in mean-based comparison (fixed while testing logic by hand) | ✅ |

## Round 5 — premium redesign: Phase A + B (BUILT, awaiting your run)
Decisions: palette approved · Fraunces serif approved · `animations` + `local_auth` allowed · A+B together · Android first.
| # | Item | Status |
|---|---|---|
| J1 | Market/user-needs analysis + positioning (docs/PREMIUM_PLAN.md) | ✅ |
| A1 | "Moonstone & Amethyst" palette (light + dark), WCAG-tested | ✅ |
| A2 | Fraunces serif for greetings/big numbers; type scale | ✅ |
| A3 | Full component theme (buttons, chips, inputs, sheets, dialogs, pickers, snackbar, FAB, rail…) | ✅ |
| A4 | Shadow tokens (soft/lifted; hairline in dark), motion tokens, radii | ✅ |
| A5 | Premium routine card: accent edge, gradient icon, soft shadow | ✅ |
| A6 | Right-now hero card (gradient, serif title, full-width Done) + brand glow behind Home | ✅ |
| A7 | Floating glass nav pill + sliding indicator | ✅ |
| A8 | Status/nav bar edge-to-edge styling, splash + adaptive icon recoloured | ✅ |
| A9 | Illustrated-style empty states (EmptyState widget) | ✅ |
| B1 | Fade-through tab transition (state preserved) | ✅ |
| B2 | Shared-axis page transitions for every pushed screen + onboarding steps (swipe or Next) | ✅ |
| B3 | Container transform: "Add routine" button expands into the form | ✅ |
| B4 | Swipe right = Done/Undo, swipe left = Tomorrow (springs back, haptic) | ✅ |
| B5 | Orb: gradient sweep arc + breathing glow + rolling count + sparkle burst | ✅ |
| B6 | Shimmer skeletons replace spinners (Home, Care, Rhythm) | ✅ |
| B7 | Insight bars grow in sequence; floating intro emoji; rolling numbers (`AnimatedCount`) | ✅ |
| B8 | Reduce-motion respected in all new animations | ✅ |
| B9 | Hero transitions | ⏭ skipped on purpose: Home and Care are both mounted (IndexedStack), duplicate Hero tags would crash; container transform used instead |
| B10 | Spring-settle bottom sheets, pull-to-refresh bounce | ⏭ later (low value vs. risk) |
| T1 | Tests: WCAG contrast of every palette pair, swipe actions, skeleton, empty state, count, shadows | ✅ |
| P1 | Phase C (coming-up strip, consistency ring, quiet hours, app lock, backup import, widget) | ⬜ next |
| P2 | Phase D (cycle-aware scheduling, guided mode, product tracker, Hindi) | ⬜ |

## Round 6 — Phase C: more useful (BUILT, awaiting your run)
| # | Item | Status |
|---|---|---|
| K1 | "Next 7 days" strip (projected from next-due + pacing) with day sheets | ✅ |
| K2 | Forgiving consistency ring ("5 of last 7") on daily-ish routines | ✅ |
| K3 | Quiet hours (overnight-aware) applied to daily + per-routine reminders | ✅ |
| K4 | Vacation mode (reminders off, nothing due, rest card, resume anytime) | ✅ |
| K5 | Gentle day self-toggle (feeds "What should I do?") | ✅ |
| K6 | App lock via device biometrics/PIN, enable-after-proof, fail-safe turn-off | ✅ |
| K7 | Private notifications (generic lock-screen text) | ✅ |
| K8 | Encrypted backup (AES-256-GCM + PBKDF2) + restore with password; backup now includes settings, journal, preferred time, gaps | ✅ |
| K9 | Single reminder-sync path (routines + settings changes) | ✅ |
| K10 | Tests: coming-up, ring data, rules, settings, relock, crypto round-trip/tamper/wrong password, export→import on a fresh DB, LockGate flows, calm controls | ✅ |
| K11 | Android home-screen widget (progress, next routine, Done button works with app closed, privacy-aware, stale-day safe) + MainActivity → FlutterFragmentActivity | ✅ |
| K13 | Tests for widget summary (progress, ordering, done, vacation, private) | ✅ |
| K12 | Correction: earlier notes said "no import" — import from clipboard already existed; it is now upgraded (encrypted, complete) | ✅ |
No manual Android steps remain (MainActivity.kt and manifest ship in the zip). If you already customised MainActivity.kt, merge instead of overwriting.

## Round 7 — Phase D + leftovers (BUILT, awaiting your run)
| # | Item | Status |
|---|---|---|
| L1 | Cycle-aware routines: rest or go gentle on period days (Home, widget, reminders, 7-day forecast) | ✅ |
| L2 | "Do it with me": guided steps + timer, haptics, explicit logging | ✅ |
| L3 | Skin/hair/body tags on check-in + "Patterns in your notes" insight | ✅ |
| L4 | Product tracker: expiry bars, soon/expired, cost per use, finish/delete, in backups | ✅ |
| L5 | Garden seasons (4 seasons, plants per season, ambient particles) | ✅ |
| L6 | Hindi (beta): nav, Home, Care, Rhythm, Me, Insights, sheets, lock screen, pickers, dates | ✅ |
| L7 | Per-routine colour override | ✅ |
| L8 | Pull-to-refresh on Home; spring-settling routine sheet (was skipped in Round 5) | ✅ |
| L9 | Backup now carries products, language, journal v2 | ✅ |
| L10 | Tests: journal v2, cycle awareness, guided plan + screen, tag insights, products, seasons, strings, garden | ✅ |
| L11 | Hindi for domain-generated sentences ("Last done 3 days ago", recaps…) | ⏭ needs the domain layer to take a locale |
| L12 | Custom categories | ⏭ not needed now: emoji + colour + name cover it; real categories need a DB schema change + build_runner |
| L13 | Hero transitions | ⏭ intentionally skipped (duplicate-tag crash risk with IndexedStack) |

## Logic audit (found & fixed this round)
- Editing a routine reset its custom emoji and dropped preferredTime/carryOver → fixed (E2).
- `Duration(days:)` / `inDays` calendar maths breaks on DST days → replaced everywhere in domain code (E1).
- Period with no end date was hard-coded to 5 days in 3 places → single `effectiveEnd(settings)` (A7).
- Period predictions needed 2 periods → now 1 + settings (A3); absurd gaps ignored (A6); future starts ignored.
- Snoozes accumulated forever → replaced + purged (E5/E6). Skip/snooze had no Undo → added (B5).
- Theme-mode change would not reach Profile if screens were cached → kept as getter in shell.
- Refresh on resume showed a spinner and replayed entrance animations → fixed (B9).
- Known & accepted: `EnumConverter` falls back to first enum value on unknown strings (prevents crashes after a downgrade).

## Manual test script (≈5 min, please run)
1. Fresh install → intro → "When did you last…" chips → cycle page (pick a date, steppers) → Begin.
2. Home: orb shows x/y of *today's* items; tap ○ → pop + haptic + Undo snackbar; complete all → sparkle burst + "All done".
3. Tap a card body → sheet: "Log for another day…", Skip (Undo), Remind tomorrow (Undo), Edit (emoji kept), Pause.
4. "Log something" → search → log an on-track routine.
5. Rhythm: card shows "Next period in N days"; "Period started today" / "Period ended today"; ⚙ tune → change lengths → prediction updates; Add period with duration stepper; try adding a duplicate within 7 days (error shown).
6. Me → reminder on → set time 2 min ahead → notification text names what's due; mark all done → no notification.
7. Rotate to landscape / tablet width ≥720dp → side rail; font size 1.3× → no clipping.
8. Reboot phone → reminder still arrives (boot receiver present in manifest ✓).

## Next candidates (not started)
Notification action buttons (Done/Tomorrow), per-routine reminder time UI, backup import, home-screen widget, product tracker, cycle-aware scheduling.
