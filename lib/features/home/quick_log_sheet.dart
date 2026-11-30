import 'package:flutter/material.dart';
import '../../core/l10n/app_strings.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/enums.dart';

/// "I did something that isn't on today's list" — one tap logs it.
/// Lists every active routine not yet done today, searchable by name.
Future<void> showQuickLogSheet(BuildContext context) => showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => const _QuickLogSheet(),
    );

class _QuickLogSheet extends ConsumerStatefulWidget {
  const _QuickLogSheet();

  @override
  ConsumerState<_QuickLogSheet> createState() => _QuickLogSheetState();
}

class _QuickLogSheetState extends ConsumerState<_QuickLogSheet> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(routinesProvider).value ?? const [];
    final items = all
        .where((r) => r.status != RoutineStatus.paused)
        .where((r) => r.rule.name.toLowerCase().contains(_q.toLowerCase()))
        .toList();
    final repo = ref.read(routineRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: context.tr('what_did_you_do'),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _q = v),
            ),
          ),
          Flexible(
            child: items.isEmpty
                ? const Padding(padding: EdgeInsets.all(24), child: Text('No matching routines.'))
                : ListView(
                    shrinkWrap: true,
                    children: [
                      for (final r in items)
                        ListTile(
                          leading: Text(r.rule.emoji, style: const TextStyle(fontSize: 22)),
                          title: Text(r.rule.name),
                          subtitle: Text(r.subtitle),
                          trailing: r.completedToday
                              ? Icon(Icons.check_circle, color: AppColors.of(context).success)
                              : const Icon(Icons.add_circle_outline),
                          onTap: r.completedToday
                              ? null
                              : () {
                                  HapticFeedback.lightImpact();
                                  Navigator.pop(context);
                                  repo.recordCompletion(r.rule.id);
                                  messenger
                                    ..clearSnackBars()
                                    ..showSnackBar(SnackBar(
                                      content: Text('${r.rule.name} logged ✓'),
                                      action: SnackBarAction(
                                        label: 'Undo',
                                        onPressed: () => repo.removeTodaysCompletion(r.rule.id),
                                      ),
                                    ));
                                },
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
