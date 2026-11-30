import 'package:flutter/material.dart';
import '../../core/l10n/app_strings.dart';
import '../rhythm/rhythm_screen.dart';
import 'backup_section.dart';
import 'products_screen.dart';
import 'calm_controls.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_info.dart';
import '../../app/providers.dart';
import '../../app/reminder_sync.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/notifications/notification_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _reminderOn = false;
  TimeOfDay _time = const TimeOfDay(hour: 20, minute: 0);

  ThemeMode get themeMode => widget.themeMode;
  ValueChanged<ThemeMode> get onThemeModeChanged => widget.onThemeModeChanged;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _reminderOn = p.getBool('reminder_on') ?? false;
      _time = TimeOfDay(hour: p.getInt('reminder_h') ?? 20, minute: p.getInt('reminder_m') ?? 0);
    });
  }

  Future<void> _apply({bool? on, TimeOfDay? time}) async {
    final p = await SharedPreferences.getInstance();
    final newOn = on ?? _reminderOn;
    final newTime = time ?? _time;
    try {
      if (newOn && !await NotificationService.requestPermission()) return;
    } catch (_) {}
    await p.setBool('reminder_on', newOn);
    await p.setInt('reminder_h', newTime.hour);
    await p.setInt('reminder_m', newTime.minute);
    try {
      if (newOn) {
        await syncReminders(
          routines: ref.read(routinesProvider).value ?? const [],
          settings: ref.read(settingsProvider),
        );
      } else {
        await NotificationService.cancel();
      }
    } catch (_) {}
    if (mounted) setState(() { _reminderOn = newOn; _time = newTime; });
  }

  Future<void> _editName() async {
    final c = TextEditingController(text: ref.read(userNameProvider));
    final v = await showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('What should Niva call you?'),
        content: TextField(controller: c, autofocus: true, textCapitalization: TextCapitalization.words),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(d, c.text), child: const Text('Save')),
        ],
      ),
    );
    c.dispose();
    if (v != null) await ref.read(userNameProvider.notifier).set(v);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 120),
        children: [
          Text(context.tr('me_title'), style: Theme.of(context).textTheme.displayMedium),
          const SizedBox(height: AppSpacing.xl),
          Text(context.tr('sec_personalise'), style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: AppSpacing.smd),
          Container(
            decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(18)),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.badge_outlined),
                  title: Text(context.tr('your_name')),
                  subtitle: Text(ref.watch(userNameProvider).isEmpty ? 'Shown in your greeting' : ref.watch(userNameProvider)),
                  onTap: _editName,
                ),
                Divider(color: colors.divider, height: 1),
                ListTile(
                  leading: const Icon(Icons.translate),
                  title: Text(context.tr('language')),
                  subtitle: const Text('English · हिन्दी (beta)'),
                  trailing: SegmentedButton<String>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: 'en', label: Text('EN')),
                      ButtonSegment(value: 'hi', label: Text('हिं')),
                    ],
                    selected: {ref.watch(settingsProvider).language},
                    onSelectionChanged: (s) => ref.read(settingsProvider.notifier).setLanguage(s.first),
                  ),
                ),
                Divider(color: colors.divider, height: 1),
                Builder(builder: (context) {
                  final soon = ref.watch(productsProvider).expiringSoon(DateTime.now()).length;
                  return ListTile(
                    leading: const Icon(Icons.inventory_2_outlined),
                    title: Text(context.tr('products')),
                    subtitle: Text(soon > 0 ? '$soon expiring soon' : 'Expiry dates and cost per use'),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProductsScreen())),
                  );
                }),
                Divider(color: colors.divider, height: 1),
                ListTile(
                  leading: const Icon(Icons.favorite_border),
                  title: Text(context.tr('cycle_settings')),
                  subtitle: const Text('Usual cycle and period length'),
                  onTap: () => showCycleSettingsSheet(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(context.tr('sec_calm'), style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: AppSpacing.smd),
          const CalmControls(),
          const SizedBox(height: AppSpacing.xl),
          Text(context.tr('sec_appearance'), style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: AppSpacing.smd),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: RadioGroup<ThemeMode>(
              groupValue: themeMode,
              onChanged: (v) {
                if (v != null) onThemeModeChanged(v);
              },
              child: Column(
              children: [
                _ThemeOption(
                  label: 'Light',
                  mode: ThemeMode.light,
                  current: themeMode,
                  onChanged: onThemeModeChanged,
                ),
                Divider(color: colors.divider, height: 1),
                _ThemeOption(
                  label: 'Dark',
                  mode: ThemeMode.dark,
                  current: themeMode,
                  onChanged: onThemeModeChanged,
                ),
                Divider(color: colors.divider, height: 1),
                _ThemeOption(
                  label: 'System',
                  mode: ThemeMode.system,
                  current: themeMode,
                  onChanged: onThemeModeChanged,
                ),
              ],
            ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('DAILY CHECK-IN', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: AppSpacing.smd),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(18)),
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('One gentle reminder a day', style: Theme.of(context).textTheme.bodyLarge),
                  value: _reminderOn,
                  onChanged: (v) => _apply(on: v),
                ),
                if (_reminderOn)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('Time', style: Theme.of(context).textTheme.bodyLarge),
                    trailing: Text(_time.format(context)),
                    onTap: () async {
                      final t = await showTimePicker(context: context, initialTime: _time);
                      if (t != null) _apply(time: t);
                    },
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(context.tr('sec_data'), style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: AppSpacing.smd),
          const BackupSection(),
          const SizedBox(height: AppSpacing.xl),
          Text(context.tr('sec_about'), style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: AppSpacing.smd),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              '${AppInfo.name} — ${AppInfo.tagline}.\n${AppInfo.meaning}\nYou don\'t fail. You return.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.label,
    required this.mode,
    required this.current,
    required this.onChanged,
  });

  final String label;
  final ThemeMode mode;
  final ThemeMode current;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return RadioListTile<ThemeMode>(
      contentPadding: EdgeInsets.zero,
      title: Text(label, style: Theme.of(context).textTheme.bodyLarge),
      value: mode,
    );
  }
}
