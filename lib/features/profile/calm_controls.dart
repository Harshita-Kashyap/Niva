import 'package:flutter/material.dart';
import '../../core/l10n/app_strings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../app/lock_gate.dart';
import '../../app/providers.dart';
import '../../core/security/authenticator.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/dates.dart';
import '../../core/utils/time_format.dart';

String _minLabel(int m) => friendlyTime(toHm(m ~/ 60, m % 60)) ?? '';

/// Gentle day, quiet hours, vacation mode, app lock and private notifications.
class CalmControls extends ConsumerWidget {
  const CalmControls({super.key});

  Future<void> _pickMinutes(BuildContext context, int current, ValueChanged<int> onPicked) async {
    final t = await showTimePicker(context: context, initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60));
    if (t != null) onPicked(t.hour * 60 + t.minute);
  }

  Future<void> _startVacation(BuildContext context, WidgetRef ref) async {
    final today = dayOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: addDays(today, 3),
      firstDate: addDays(today, 1),
      lastDate: addDays(today, 120),
      helpText: 'Back to routines on…',
    );
    if (picked != null) await ref.read(settingsProvider.notifier).startVacation(addDays(dayOnly(picked), -1));
  }

  Future<void> _toggleLock(BuildContext context, WidgetRef ref, bool on) async {
    final notifier = ref.read(settingsProvider.notifier);
    if (!on) {
      await notifier.setLock(false);
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    // Prove it works *before* enabling, so nobody is ever locked out by a bad setup.
    final r = await ref.read(authenticatorProvider).authenticate('Confirm to turn on app lock');
    if (r == AuthResult.success) {
      await notifier.setLock(true);
    } else {
      messenger.showSnackBar(SnackBar(
        content: Text(r == AuthResult.unavailable
            ? 'Set a screen lock (PIN, pattern or fingerprint) in your phone settings first.'
            : 'Not confirmed — app lock stays off.'),
      ));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColors.of(context);
    final s = ref.watch(settingsProvider);
    final n = ref.read(settingsProvider.notifier);
    final now = DateTime.now();
    final onVacation = s.onVacation(now);
    Widget card(List<Widget> children) => Container(
          decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(18)),
          child: Column(children: children),
        );
    Widget div() => Divider(color: colors.divider, height: 1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        card([
          SwitchListTile(
            secondary: const Icon(Icons.spa_outlined),
            title: Text(context.tr('gentle_day')),
            subtitle: const Text('Lighter suggestions for today only'),
            value: s.gentleToday(now),
            onChanged: n.setGentleToday,
          ),
          div(),
          SwitchListTile(
            secondary: const Icon(Icons.bedtime_outlined),
            title: Text(context.tr('quiet_hours')),
            subtitle: Text(s.quietEnabled
                ? 'No reminders ${_minLabel(s.quietStartMin)} – ${_minLabel(s.quietEndMin)}'
                : 'Mute reminders overnight'),
            value: s.quietEnabled,
            onChanged: (v) => n.setQuiet(enabled: v),
          ),
          if (s.quietEnabled) ...[
            ListTile(
              contentPadding: const EdgeInsets.only(left: 72, right: 20),
              title: const Text('From'),
              trailing: Text(_minLabel(s.quietStartMin)),
              onTap: () => _pickMinutes(context, s.quietStartMin, (m) => n.setQuiet(startMin: m)),
            ),
            ListTile(
              contentPadding: const EdgeInsets.only(left: 72, right: 20),
              title: const Text('Until'),
              trailing: Text(_minLabel(s.quietEndMin)),
              onTap: () => _pickMinutes(context, s.quietEndMin, (m) => n.setQuiet(endMin: m)),
            ),
          ],
          div(),
          SwitchListTile(
            secondary: const Icon(Icons.beach_access_outlined),
            title: Text(context.tr('vacation_mode')),
            subtitle: Text(onVacation
                ? 'Resting until ${DateFormat('EEE d MMM').format(addDays(s.vacationUntil!, 1))}. No reminders, nothing due.'
                : 'Pause reminders and the to-do list for a few days'),
            value: onVacation,
            onChanged: (v) => v ? _startVacation(context, ref) : n.endVacation(),
          ),
        ]),
        const SizedBox(height: AppSpacing.xl),
        Text(context.tr('sec_privacy'), style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: AppSpacing.smd),
        card([
          SwitchListTile(
            secondary: const Icon(Icons.lock_outline),
            title: Text(context.tr('app_lock')),
            subtitle: const Text('Use your phone\'s fingerprint, face or PIN to open Niva'),
            value: s.lockEnabled,
            onChanged: (v) => _toggleLock(context, ref, v),
          ),
          div(),
          SwitchListTile(
            secondary: const Icon(Icons.visibility_off_outlined),
            title: Text(context.tr('private_notifs')),
            subtitle: const Text('Hide routine names on your lock screen'),
            value: s.privateNotifications,
            onChanged: n.setPrivateNotifications,
          ),
        ]),
      ],
    );
  }
}
