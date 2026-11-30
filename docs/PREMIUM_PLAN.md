# NIVA — Market Analysis, User Needs & Premium Design Plan

Status: **Phase A + B are built** (see TRACKER.md, Round 5). Decisions taken: palette approved, Fraunces approved, `animations`/`local_auth` allowed, A+B together, Android first. Phases C and D remain.
Research date: November 2026. Sources are listed in §11.

---

## 1. The one-paragraph summary
Self-care apps today split into three camps: **habit trackers** (Streaks, Habitica, Productive…), **mood/wellness companions** (Finch, Daylio, Bearable, Fabulous) and **cycle trackers** (Flo, Clue, Stardust, Euki). Nobody owns the middle: *a calm, private, forgiving app that unifies routines + cycle + mood and tells you "what's next and when" without streaks, accounts, ads or paywalled basics.* That is Niva's lane. The plan is to (1) keep that positioning, (2) borrow the best proven ideas from each camp, and (3) make the app **look and feel premium** through a new palette, a strict design system and purposeful motion.

---

## 2. Landscape: who does similar work

### 2.1 Habit & routine trackers
| App | What it does well | Where users complain | Lesson for Niva |
|---|---|---|---|
| **Streaks** (iOS) | Minimal, fast, widgets/Watch, one-time price, stable | iOS-only, 24-habit cap, no trial, streak pressure | Speed + widgets matter; never cap routines |
| **Habitica** | Gamification, guilds, challenges | RPG metaphor = learning curve; dated look; free-tier limits | Don't force a game; offer light reward only |
| **Productive** | Flexible schedules, strong UI, reminders | Paywalled depth | Flexible frequency ("N per window") is a real need — Niva already has it |
| **Loop Habit Tracker** | Free, open source, private, "habit strength" score | Plain UI | Forgiving score beats a streak; privacy is a selling point |
| **Routinery / Fabulous** | Guided step-by-step routines, morning/evening rituals | Rigid sequences; billing confusion; bloated | "Do it with me" guided mode — but optional and light |
| **Griply** | Ties every habit to a goal ("why") | Android only | Niva's *why* note is the right idea; deepen it |

### 2.2 Self-care / mood companions
| App | Strength | Weakness | Lesson |
|---|---|---|---|
| **Finch** | Gentle, no-shame, virtual pet, huge ratings; praised for "no guilt trip" | Pet mechanic isn't for everyone; paid tier (~$30–70/yr depending on source/date) | Emotional warmth wins; Niva's garden is the adult, quieter equivalent |
| **Daylio** | 10-second mood + activity logging | Shallow insight | Fast check-in (Niva has it) + simple correlations |
| **Bearable** | Links mood, symptoms, cycle, habits and shows patterns | Complex, can overwhelm | "What affects me?" insights are the premium-feeling payoff |
| **Lifestack-style planners** | Routine planning tied to energy | — | Energy-aware suggestions (Niva already has "What should I do?") |

### 2.3 Cycle trackers
| App | Strength | Weakness |
|---|---|---|
| **Flo** | Most features, biggest user base, polished UI | Documented history of sharing health data with ad platforms; ongoing privacy distrust |
| **Clue** | Science-backed, GDPR-based, inclusive wording | Paid tier took over formerly free features |
| **Euki / Drip / Stardust** | On-device or privacy-first | Fewer features, shallower symptom logging |
| **Natural Cycles** | Regulated contraception use | Needs daily temperature discipline |
Independent testing in 2026 (Mozilla) rated privacy very differently across these apps — privacy is now a *deciding factor*, not a footnote.

### 2.4 Cross-cutting findings
- **Abandonment is the industry's core problem.** Many sources (mostly vendor blogs, so treat the exact numbers as indicative, not rigorous) say a majority of users quit trackers within 1–2 months. The reasons repeat everywhere: **streak anxiety**, rigid schedules that don't fit real life, guilt-based notifications, paywalled analytics, and cluttered feature creep.
- **What retains users:** forgiving progress ("consistency %" instead of streak-to-zero), tiny-version/low-energy paths, a visible *reason* behind each habit, fast logging, and an honest, trustworthy privacy story.

---

## 3. What users actually need (jobs-to-be-done)

### 3.1 Three personas
- **Aanya, busy professional (27):** 8–10 small care routines, no time to plan. Wants *"tell me the one thing to do, and remind me only when it matters."*
- **Meera, student with irregular cycle (21):** wants a period estimate that doesn't pretend to be exact, in an app that doesn't sell her data.
- **Riya, low-energy / overwhelmed days (30):** wants permission to do less. Hates streaks and "you missed" messages.

### 3.2 Needs, ranked
| # | Need | Niva today | Gap |
|---|---|---|---|
| 1 | **Log in ≤ 2 taps** | ✅ tap, undo, quick-log | widget / lock-screen shortcut |
| 2 | **Know what's next & when** | ✅ last-done / next-due / paced scheduling | next-due on a calendar-style "coming up" view |
| 3 | **No guilt** | ✅ no streaks, neutral "not logged yet", skip/snooze/tiny | forgiving *consistency* score |
| 4 | **Trust: private, offline, no account** | ✅ architecture is local | **app lock (PIN/biometric)**, encrypted backup, import |
| 5 | **Works on low-energy days** | ✅ tiny version, energy-aware suggestions | "gentle day" toggle you can switch on yourself |
| 6 | **Feels good to open** | ◐ decent | **premium visual + motion upgrade (this plan)** |
| 7 | **Understand myself** | ✅ mood vs care, weekly recap | symptom/skin/hair notes, richer cycle insights |
| 8 | **Cycle that fits my body** | ✅ settings + learning | cycle-aware routine scheduling (unique!) |
| 9 | **Reminders that respect me** | ✅ smart, silent when done, action buttons | quiet hours, per-day pause |
| 10 | **Keep my data when I switch phone** | ❌ export only | **import / restore** |

---

## 4. What will make Niva stand out (positioning)
1. **Anti-streak, pro-rhythm.** Paced scheduling ("2× a week ≈ every 3–4 days") instead of fixed weekdays or chains. Competitors mostly offer streaks or rigid days.
2. **Privacy by architecture.** No account, no network, no analytics — the strongest answer to the 2026 period-app trust problem. Add app lock + encrypted backup to make it visible.
3. **Routines + cycle + mood in one calm place.** Others make you juggle 2–3 apps.
4. **Cycle-aware self-care.** Suggest lighter plans on period days, hair-removal/intense workouts away from tender days, masks in the luteal phase. Very few apps connect the cycle to *routines*.
5. **Energy-aware "what now?".** Already built; polish it into a signature interaction.
6. **Premium calm.** Quiet luxury visuals (§6) rather than gamified candy colors.

What to **avoid** (from competitor complaints): routine caps, paywalled basics, streak resets, guilt notifications, billing confusion, cluttered dashboards, RPG overhead, ad/analytics SDKs.

---

## 5. Features to adopt (and our twist)
| Idea (from) | Adopt? | Niva's twist | Priority |
|---|---|---|---|
| Home-screen / lock-screen widget (Streaks, Finch) | ✅ | "Today 3/5 + next item", tap to mark | P1 |
| Forgiving habit strength (Loop, Griply) | ✅ | "Consistency: 5 of last 7 days" ring per routine; never resets to 0 | P1 |
| Goal/why linkage (Griply) | ✅ done basic | Show the *why* on lock-screen reminder too | P2 |
| Guided routine mode (Routinery/Fabulous) | ✅ light | "Do it with me": optional step list + timer (e.g. mask 15 min) | P2 |
| Mood + symptom correlations (Bearable) | ✅ | Optional tags (skin: clear/breakout; hair: oily/dry) → "breakouts follow late nights" style insights | P2 |
| App lock (privacy apps) | ✅ | Biometric/PIN; hide notification text option | P1 |
| Encrypted backup + import (privacy apps) | ✅ | One file, password-encrypted, works across phones | P1 |
| Pet/garden reward (Finch) | ◐ | Our **garden** grows quietly; add gentle seasonal growth, no pet, no guilt | P3 |
| Social/guilds (Habitica) | ❌ | Skip — conflicts with privacy | — |
| Product tracker (skincare apps) | ✅ | Open-date, expiry, "empty" log, cost-per-use | P3 |
| Quiet hours / vacation mode | ✅ | Pause everything for N days without breaking anything | P1 |
| Calendar "coming up" week view | ✅ | 7-day strip showing what's expected each day (from `nextDue`) | P1 |
| Localization (India-first: Hindi + English) | ✅ | Strings externalised; Hindi first | P2 |

---

## 6. Premium design system

### 6.1 Principles
1. **Calm luxury**: restraint, generous whitespace, one accent, soft depth.
2. **Useful first**: every visual choice must improve scanning ("what's next?") or feedback.
3. **Consistent tokens**: no ad-hoc padding, radii, colors or durations — everything via tokens.
4. **Motion with meaning**: it confirms, guides or delights; never blocks.

### 6.2 New colour palette — "Moonstone & Amethyst"
Replaces the current sage/ivory. Deep amethyst as brand, champagne for sparkle, jewel-tone categories, warm pearl neutrals. Text pairs are chosen for ≥ 4.5:1 contrast (AA).

**Light**
| Token | Hex | Use |
|---|---|---|
| `bg` Pearl | `#F8F5F2` | page background |
| `surface` | `#FFFFFF` | cards |
| `surfaceTint` Lilac mist | `#F1ECF3` | chips, inputs, subtle panels |
| `ink` | `#1F1B24` | primary text |
| `inkSoft` | `#6B6474` | secondary text |
| `primary` Amethyst | `#5B3E7A` | buttons, active nav, focus |
| `primarySoft` | `#E9E0F2` | selected backgrounds |
| `accent` Champagne | `#C9A66B` | sparkles, highlights, premium touches (decorative, not for small text) |
| `success` / `warning` / `danger` | `#3F8F6B` / `#C98A3D` / `#B8454F` | states |
| `divider` | `#E6DFE8` | hairlines |

**Dark**
| Token | Hex |
|---|---|
| `bg` | `#14111A` |
| `surface` | `#1D1925` |
| `surfaceTint` | `#272131` |
| `ink` / `inkSoft` | `#F1EDF5` / `#A59DB0` |
| `primary` / `primarySoft` | `#B79AE0` / `#3A2A52` |
| `accent` | `#E3C48A` |

**Category colours (muted jewel tones, same in both modes with adjusted lightness)**
Hair `#8B6BB1` orchid · Skin `#D98F8A` rosewood · Body `#5FA3A0` lagoon · Movement `#E0A458` amber · Mind `#5C6FB5` indigo · Learning `#4F9D7F` jade · Custom `#A58D7A` taupe · Cycle `#C65D7B` berry.

**Signature gradient** (hero orb, primary buttons, onboarding): `#5B3E7A → #8B6BB1 → #D98F8A` at low saturation, with a faint champagne glow. Used sparingly — one gradient per screen.

### 6.3 Typography
- Display / big numbers / greetings: a soft serif (e.g. **Fraunces**) for a boutique feel.
- Body & UI: keep **DM Sans** (clean, readable).
- Scale (4 styles only): Display 34/40 · Title 20/28 · Body 16/24 · Caption 13/18; labels uppercase 12 with +0.8 tracking.
- Minimum text 12sp; supports 1.4× system scaling.

### 6.4 Space, shape, depth
- Spacing scale: **4 · 8 · 12 · 16 · 24 · 32 · 48** (tokens already exist; audit for strays).
- Radii: control 12 · card 20 · hero 28 · sheet 32 · pill 999.
- Shadows: two levels only — `soft` (0 4 16, 6% ink) and `lifted` (0 12 32, 10% ink); hairline borders in dark mode instead of shadows.
- Glass/blur only on the nav bar and sheets (not in scrolling lists, for 60/120fps).
- Status/navigation bars styled via `SystemUiOverlayStyle` to blend with the background; native splash colour = first screen colour (no white flash).

### 6.5 Component upgrades
- **Routine card**: category-tinted left accent, soft shadow, progress micro-ring ("5/7 days"), swipe right = Done, swipe left = Tomorrow (with animated reveal), long-press = sheet.
- **Right-now hero**: large gradient-tinted card, why-quote in serif italic, primary pill button.
- **Orb**: gradient arc + inner "breathing" glow; count rolls like an odometer; completion = sparkle burst + champagne ring pulse.
- **Bottom nav**: floating glass pill, sliding indicator that morphs between tabs.
- **Sheets**: 32px top radius, drag handle, spring settle.
- **Empty states**: illustrated (vector, tinted by palette) with one clear CTA.
- **Loading**: shimmer skeleton cards instead of spinners.
- **Charts/insights**: rounded bars, animated draw-in, tap to reveal tooltip.

---

## 7. Animation plan (mapped to Flutter's animation categories)

| Flutter approach | Where we apply it in Niva |
|---|---|
| **Implicit** (`AnimatedContainer/Opacity/Scale/Size/Align/Switcher/CrossFade`) | Card state change (done/undone), chip selection, expand/collapse sections, subtitle swap, snackbar-less inline confirmations, theme transitions |
| **Custom implicit** (`TweenAnimationBuilder`) | Number roll-up (orb count, week totals), progress rings filling, calendar day highlight, colour tween between categories |
| **Built-in explicit** (`Fade/Slide/Scale/RotationTransition` + controller) | Onboarding page entrances, tab content swap, sheet content stagger, check-in emoji bounce |
| **Custom explicit** (`AnimatedBuilder`, `CustomPainter`) | Orb gradient sweep + breathing glow, sparkle burst, garden growth, wave/ripple on completion, animated chart bars |
| **Staggered** (one controller, `Interval`s) | Home sections pouring in, history list, insight cards, template chips |
| **Physics-based** (`SpringSimulation`, `Curves.elasticOut`, `DraggableScrollableSheet`) | Check-circle pop, swipe-to-complete snap-back, bottom sheets settling, pull-to-refresh bounce |
| **Hero** | Routine emoji/icon: card → edit screen; orb → insights garden; template chip → form header |
| **Material motion** (`animations` package) | **Container transform**: card → routine detail/sheet · **Shared axis (X)**: onboarding steps · **Shared axis (Y)**: Add/Edit flows · **Fade through**: bottom-nav tabs · **Fade**: dialogs |

**Motion tokens:** `micro 120ms` · `quick 200ms` · `standard 320ms` · `emphasis 500ms` · `celebrate 1100ms`; curves: `easeOutCubic` (enter), `easeInCubic` (exit), `easeInOutCubicEmphasized` (shared axis), `elasticOut` (playful pops).

**Rules:** UI transitions 150–350 ms; celebration only on real milestones (orb complete, focus complete, first log of the week); haptics paired with every primary action (light = toggle, medium = milestone); **always respect "remove animations"**; animate transform/opacity (cheap), avoid animating layout-heavy or blur-heavy widgets inside lists; profile on a mid-range Android in profile mode (target: no jank > 16 ms).

### 7.1 Screen-by-screen motion list
- **Launch**: splash → Home with logo fade-up; no white flash.
- **Onboarding**: shared-axis X between pages, floating sparkle particles, button morphs "Next → Begin".
- **Home**: staggered entrance; orb arc draws on load; count rolls; swipe-to-complete cards; Right-now card cross-fades when next item changes; "All done" → champagne glow pulse; check-in emojis bounce and the chosen one scales.
- **Care**: category chips slide an indicator; list re-orders with `AnimatedList`-style insert/remove; FAB extends/shrinks on scroll.
- **Add/Edit routine**: shared-axis Y; emoji picker pops with scale; frequency stepper numbers roll; template chip hero-flies into the form.
- **Rhythm**: cycle ring draws day-by-day; countdown number rolls; calendar month change slides horizontally; period days pulse softly on "today".
- **Insights**: bars grow in sequence; garden plants sway subtly; recap card count-up.
- **Me**: toggles with spring thumbs; theme switch cross-fades.
- **Sheets/dialogs**: container transform from the tapped card.
- **Notifications → app**: deep link opens the relevant card with a brief highlight.

---

## 8. Premium checklist (from your reference list) — status & plan
| Area | Item | Status today | Plan |
|---|---|---|---|
| Design system | Fixed spacing/radii | ◐ tokens exist; some strays | audit + lint rule |
| | 3–4 text styles | ◐ | consolidate to 4 + serif display |
| | Central `ThemeData`/`ThemeExtension` | ✅ colours ✅ | add shadows, gradients, motion to extension |
| Colour & depth | Restrained palette | ◐ | **new Moonstone & Amethyst palette** |
| | Soft shadows / gradients | ◐ | two shadow tokens + signature gradient |
| | System overlay styling | ❌ | add `SystemUiOverlayStyle` per theme |
| | Splash matches first screen | ✅ configured | recolour to new palette |
| Motion | 150–350 ms curves | ✅ mostly | formal tokens + audit |
| | Micro-interactions + haptics | ✅ partial | extend to swipe, nav, toggles |
| | Hero transitions | ❌ | add (emoji, orb) |
| | Shimmer instead of spinners | ❌ | add skeletons |
| Edge cases | Rich empty/error states | ◐ | illustrated empty states |
| | 60/120 fps | unknown | profile-mode audit, `const`, `RepaintBoundary` on orb/garden |
| | Study top apps | ✅ done in §2 | mood-board of Finch, Bearable, Streaks, Clue for reference |

---

## 9. Build roadmap (proposed order)
**Phase A — Foundation (premium base)**
1. New palette + dark mode in `AppColors`; gradients/shadows/motion in `ThemeExtension`.
2. Typography (serif display), overlay styles, splash/icon recolour (icon keeps sprout + sparkles, new palette).
3. Component restyle: card, Right-now hero, nav, sheets, chips, inputs, buttons.

**Phase B — Motion**
4. Add `animations` package; fade-through tabs, shared-axis flows, container transform for card→sheet.
5. Swipe-to-complete/tomorrow, spring pops, number roll, orb gradient + breathing, shimmer skeletons, hero transitions.
6. Illustrated empty states.

**Phase C — Usefulness upgrades**
7. 7-day "Coming up" strip; forgiving consistency ring per routine.
8. Quiet hours + vacation mode; "gentle day" self-toggle.
9. App lock (biometric/PIN) + hide notification text; encrypted backup **+ import**.
10. Android home-screen widget.

**Phase D — Differentiators**
11. Cycle-aware routine scheduling (period-day & luteal suggestions).
12. Guided "Do it with me" mode with timer; light skin/hair tags + insights.
13. Product tracker; Hindi localization; garden seasons.

**Quality gates each phase:** `flutter analyze` clean, tests green, profile-mode frame check on a real Android device, reduce-motion check, 1.4× text check, light + dark screenshots.

---

## 10. Decisions I need from you
1. **Palette**: approve "Moonstone & Amethyst" (§6.2), or tell me a mood (e.g. "warmer / more rose / more green") and I'll adjust before building.
2. **Display font**: soft serif (Fraunces) for greetings/numbers — yes/no?
3. **Packages**: OK to add the official `animations` package (Material motion) and `local_auth` (biometrics) later? (`flutter_animate`/Lottie are *not* needed.)
4. **Scope of first build**: Phase A + B together (visual + motion) — recommended — or Phase A only first?
5. **Platforms that matter most**: Android phone only, or also Windows desktop polish?

---

## 11. Sources consulted (Nov 2026)
- Habit-tracker comparisons: griply.app/compare/best-habit-tracker-apps · themeaningmovement.com/habit-tracker-app · productive.fish/blog/habit-tracking · habitstreak comparison page · unstar.app (Streaks/Habitica review analysis)
- Self-care / mood apps: lifestack.ai (Fabulous & Daylio alternatives, self-care apps) · goalsandprogress.com (self-care tracking apps) · makeheadway.com (self-care apps)
- Cycle apps & privacy: mozillafoundation.org "Nothing Personal" 2026 period-app privacy review · digitaltrends.com coverage of that review · bearable.app period-tracker guide · unstar.app Flo/Clue/Stardust review analysis · floriva & tuta.com privacy comparisons
- Abandonment & streak anxiety: habitdoom.com (streak anxiety; why trackers stop working) · dev.to posts on habit-app abandonment · pledgeup & mindcrate blogs · UW study on fitness-tracking guilt (nutritioninsight.com)
- Design/animation references: Flutter docs (docs.flutter.dev/ui/animations), the `animations` package (pub.dev/packages/animations), and the premium-UI guidance you supplied.

**Caveat:** several sources are vendor or affiliate blogs; I used them for *qualitative patterns* (what users praise/complain about), not as precise statistics. Prices change often — verify before quoting.
