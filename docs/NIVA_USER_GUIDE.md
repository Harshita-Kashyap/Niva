# Niva — User Guide

Niva is a calm, private tracker for self-care routines. It answers two questions:
**"What did I do today?"** and **"What should I do next, and when?"**
No account, no internet, no streaks, no guilt. Everything stays on your phone.

## 1. Your first 2 minutes
1. Read the 3 intro cards, then **"When did you last…"** — tap when you last did each routine (or skip). This makes day one accurate.
2. **Your cycle** (optional): pick your last period's first day, your usual cycle length and period length. Skip if you don't track.
3. Tap **Begin**.

## 2. The five tabs
| Tab | Use it to |
|---|---|
| **Home** | See today: the orb (progress), **Right now**, **Also today**, **Done today** |
| **Care** | Browse every routine by category, add / edit / pause |
| **Rhythm** | Period + cycle: next-period estimate, calendar, history, settings |
| **Insights** | Gentle patterns of your care over time (no scores) |
| **Me** | Name, cycle settings, theme, reminders, export your data |

## 3. Daily workflow (30 seconds)
1. Open **Home**. The card under *Right now* is the most useful thing to do.
2. Did it? Tap **Done ✓** (or the ○ on any card). A small **Undo** appears for 4 seconds.
3. Did something that isn't listed? Tap **Log something**, search, tap.
4. Forgot to log yesterday? Tap the card → **Log for another day…**
5. Low energy? Tap the card → **Did a tiny version** (it still counts).
6. Not today? Tap the card → **Remind me tomorrow** or **Skip today**.

When everything due is done the orb says **All done ✨**. The orb only counts what is relevant *today*, so it can always be filled.

## 3b. Your daily companion features
- **This week's focus** (Home): tap the 🎯 card, pick up to 3 routines. They come first on Home until Sunday, and Insights tells you how many you touched.
- **Your 3 for today** (Home): when 4+ things are due, a card offers *Pick your 3*. Your plan appears first; the rest becomes "Also due". The orb then counts your plan, so a short day can still be a full orb.
- **How was today?** (evening): tap a mood face and an energy level — 10 seconds. After a week, **Insights → Mood & care** shows how your days relate to your care.
- **Why**: when editing a routine, write *why it matters*. It appears on Home's *Right now* card and in the routine's sheet on the days you need it.
- **Smart timing**: after ~5 logs at a similar time, the routine's sheet offers *"You usually do this around 9:15 PM — set it?"*.
- **Notification buttons**: reminders for routines with a time have **Done ✓** and **Tomorrow** buttons — answer without opening the app (Android).
- **Your week** (Insights): a warm one-line recap, your most-loved routine and focus progress.

## 3c. Calm, privacy and backup (Me tab)
- **Next 7 days** (Home): seven small day cells show what's *expected* each day; tap a day for the list. It's a forecast, not a promise.
- **Consistency ring** on routines you do most days: "5" = days you showed up in the last 7. It drifts down on quiet weeks and never resets to zero.
- **Gentle day**: one switch for lighter suggestions today only.
- **Quiet hours**: no reminders between two times (e.g. 10 PM – 7 AM).
- **Vacation mode**: pick a return date. Reminders stop, nothing is due, Home shows a rest card. *Resume now* ends it any time.
- **App lock**: opens Niva only with your phone's fingerprint / face / PIN. Niva never stores a password of its own. It is only switched on after you confirm once, and if your phone's lock ever becomes unavailable Niva offers *Turn off app lock* so you can't be locked out.
- **Private notifications**: reminders say only "You have a gentle reminder" on the lock screen.
- **Encrypted backup**: Me → Your data → *Encrypted backup*. Choose a password (6+ characters; it **cannot** be recovered). The backup is copied to the clipboard — paste it into a note or message to yourself. It includes routines, history, periods, cycle settings, name, why-notes, focus, check-ins, cycle links, guides, colours, product shelf and language.
- **Restore**: copy the backup text, then *Restore from clipboard* (asks for the password if encrypted). Safe to repeat: nothing is duplicated, and backups from earlier Niva versions still work.

### Home-screen widget (Android)
Long-press your home screen → **Widgets** → **Niva**. It shows *Today · 3/5*, the next routine, a progress bar and a **Done ✓** button that marks that routine **without opening the app**. Tap anywhere else to open Niva. It refreshes whenever you log something; after midnight it shows "Tap to plan your day" until you open Niva. With **App lock** or **Private notifications** on, the widget hides routine names (and the Done button).

### Android setup notes
Everything Android needs (widget files, `MainActivity` as `FlutterFragmentActivity`, permissions) ships in this build. Only if the App-lock confirmation crashes with "You need to use a Theme.AppCompat theme", set the parent of `LaunchTheme` and `NormalTheme` in `android/app/src/main/res/values/styles.xml` to `Theme.AppCompat.DayNight`.

## 3d. Body-aware & personal (Round 7)
- **Cycle link** (Edit routine → *Cycle link*): *Rest on period days* (great for waxing or intense workouts: the routine steps aside while you're on your period and the 7-day strip leaves it off predicted period days) or *Go gentle on period days* (stays available but suggests its tiny version).
- **Do it with me** (tap a routine → *Do it with me*): a calm timer with your own steps. Set it up in *Edit routine → Guided*: choose minutes and type one step per line. The time is split evenly across the steps, you get a gentle vibration on each new step, and **nothing is logged unless you tap "Log it as done"**.
- **Skin, hair & body notes**: after your evening check-in, tap notes like *Breakout*, *Frizzy hair*, *Cramps*. After about 10 check-ins, **Insights → Patterns in your notes** may point out things like "breakouts showed up more when night skincare had been skipped for 3 days". These are correlations, not proof.
- **Products** (Me → Products): track what you own — opened date, how many months it lasts after opening, price, and which routine uses it. You get days-left bars, *expiring soon* warnings and **cost per use** (price ÷ times you logged the linked routine since opening). Mark products *finished* when empty.
- **Colour per routine** (Edit routine → Colour): override the category colour on its cards.
- **Garden seasons** (Insights): the garden follows Summer / Monsoon / Autumn / Winter (tuned for India) with drifting leaves, rain, snow or sparkles and season-specific plants.
- **Hindi (beta)** (Me → Language): menus, headings and buttons are in Hindi, including date pickers. Sentences that Niva *generates* (like "Last done 3 days ago") are still English for now.
- **Pull down** on Home to refresh; sheets now settle with a soft spring.

## 4. Understanding the card text
- **"Last done 3 days ago · next in 2 days"** — Niva paces routines by their rhythm (e.g. 2× a week ≈ every 3–4 days), not fixed weekdays.
- **"Not logged yet"** — nothing recorded; it's neutral, never "overdue".
- **"Back on Tue"** — you snoozed it. **"Done today ✓"** — logged.
- A time in front (e.g. **7:30 AM ·**) means you set a time of day for it.

## 5. Make it yours (personalisation)
Care → **+** (new) or tap a routine → **Edit**:
- **Start from an idea** — 15 ready templates that pre-fill everything.
- **Icon** — tap the square next to the name; pick one or type any emoji.
- **Category** — colour + where it appears in Care.
- **How often** — quick choices or **Custom**: "N times within D days" (e.g. 2× every 10 days, or once every 5 days).
- **Time of day** — Morning / Afternoon / Evening / Night / any exact time. Orders your day, and (with reminders on) nudges you at that time.
- **Tiny version** — what counts on a low-energy day.
- **Rest between** — minimum days before it's due again (e.g. 2 days between hair washes).
- **Importance** — Low → Essential; important things surface first.
- **Follows another routine** — e.g. Conditioner after Shampoo.
Me → **Your name** changes the greeting; **Cycle settings** edits your numbers any time.

## 6. Cycle & period
- **Add last period**: Rhythm → *Add last period* → first day + "It lasted N days".
- **Today it started**: tap **Period started today**; when it ends tap **Period ended today**.
- The card shows *Day X · phase*, *Next period in N days* and a likely window. With only one logged period it uses your settings; after two or more it learns **your** real cycle and widens the window if you're irregular.
- If it's late you'll see *Expected N days ago* — just log it when it starts.
- On period days Home is gentler ("Your plans are lighter today") and *What should I do?* suggests less.
- Estimates are from your own entries, not medical advice.

## 7. Reminders (Me → Daily check-in)
- **One gentle daily check-in** at the time you choose. It names what's due ("🧴 Shampoo and 2 more today") and **stays silent when nothing is due or all is done**.
- Routines with a **time of day** get their own nudge at that time (only on days they're due).
- Reminders are re-planned every time you log something or open the app, and survive phone restarts.
- Android 13+: allow notifications when asked. If reminders don't arrive, disable battery optimisation for Niva.

## 8. Getting the most out of Niva
1. Spend 2 minutes on onboarding "last done" — it makes everything accurate from day one.
2. Give every routine a **tiny version**; tiny days keep the habit alive.
3. Use **Time of day** only for things that truly have a time (sunscreen, night skincare); leave the rest "Anytime".
4. Prefer **Skip/Remind tomorrow** over ignoring — Niva then plans around it.
5. Log at the moment, or batch-log at night with *Log for another day…*.
6. Check **Rhythm** weekly; log period start/end the day it happens to sharpen predictions.
7. Look at **Insights** monthly for patterns, not perfection.
8. Make an **Encrypted backup** from **Me** every month or two, and before changing phones.

## 9. FAQ
- *Why isn't a routine on Home?* It's on track (done recently). Use **Log something**, or find it in **Care**.
- *Can I delete by mistake?* Deleting asks to confirm; **Pause** keeps the history.
- *Does anything leave my phone?* No. No account, no analytics, no network.
