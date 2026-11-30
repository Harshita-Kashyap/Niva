import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../app/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/dates.dart';
import '../../core/utils/id.dart';
import '../../domain/product.dart';
import '../../shared/widgets/animated_entrance.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/number_stepper.dart';

/// Skincare & haircare shelf: know what's open, what's expiring and what
/// each product really costs per use.
class ProductsScreen extends ConsumerWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productsProvider).items;
    final completions = ref.watch(completionsProvider).value ?? const [];
    final routines = ref.watch(routinesProvider).value ?? const [];
    final names = {for (final r in routines) r.rule.id: r.rule.name};
    final now = DateTime.now();
    final sorted = [...products]..sort((a, b) {
        int rank(Product p) => switch (p.status(now)) {
              ProductStatus.expired => 0,
              ProductStatus.soon => 1,
              ProductStatus.ok => 2,
              ProductStatus.unopened => 3,
              ProductStatus.finished => 4,
            };
        final c = rank(a).compareTo(rank(b));
        return c != 0 ? c : a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });

    int usesOf(Product p) {
      if (p.routineId == null || p.openedOn == null) return 0;
      final from = dayOnly(p.openedOn!);
      final to = p.finishedOn == null ? addDays(dayOnly(now), 1) : addDays(dayOnly(p.finishedOn!), 1);
      return completions.where((c) => c.routineId == p.routineId && !c.completedAt.isBefore(from) && c.completedAt.isBefore(to)).length;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showProductSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Add product'),
      ),
      body: SafeArea(
        child: sorted.isEmpty
            ? Center(
                child: EmptyState(
                  emoji: '🧴',
                  title: 'Your shelf is empty',
                  message: 'Add a product to track when it expires and what each use costs.',
                  actionLabel: 'Add product',
                  onAction: () => showProductSheet(context),
                ),
              )
            : Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 120),
                    itemCount: sorted.length,
                    itemBuilder: (_, i) => FadeSlideIn(
                      key: ValueKey(sorted[i].id),
                      index: i,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: _ProductCard(product: sorted[i], uses: usesOf(sorted[i]), routineName: names[sorted[i].routineId]),
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _ProductCard extends ConsumerWidget {
  const _ProductCard({required this.product, required this.uses, required this.routineName});
  final Product product;
  final int uses;
  final String? routineName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final now = DateTime.now();
    final status = product.status(now);
    final left = product.daysLeft(now);
    final used = product.usedFraction(now);
    final cpu = product.costPerUse(uses);
    final (label, color) = switch (status) {
      ProductStatus.unopened => ('Unopened', colors.textSecondary),
      ProductStatus.ok => (left == null ? 'In use' : '$left days left', colors.success),
      ProductStatus.soon => ('$left days left', colors.warning),
      ProductStatus.expired => ('Expired', colors.danger),
      ProductStatus.finished => ('Finished', colors.textSecondary),
    };
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppShadows.soft(context),
        border: AppShadows.hairline(context, colors.divider),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => showProductSheet(context, existing: product),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text(product.emoji, style: const TextStyle(fontSize: 28)),
              const SizedBox(width: AppSpacing.smd),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(product.name, style: text.titleMedium),
                  if (product.openedOn != null)
                    Text('Opened ${DateFormat('d MMM yyyy').format(product.openedOn!)}', style: text.bodySmall),
                ]),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(12)),
                child: Text(label, style: text.bodySmall?.copyWith(color: color, fontWeight: FontWeight.w700)),
              ),
            ]),
            if (used != null && status != ProductStatus.finished) ...[
              const SizedBox(height: AppSpacing.sm),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: used),
                duration: AppMotion.emphasis,
                curve: AppMotion.enter,
                builder: (_, v, __) => ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(value: v, minHeight: 6, color: color, backgroundColor: colors.surfaceTint),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Wrap(spacing: AppSpacing.md, runSpacing: 2, children: [
              if (routineName != null) Text('🔗 $routineName', style: text.bodySmall),
              if (uses > 0) Text('$uses uses', style: text.bodySmall),
              if (cpu != null) Text('≈ ${cpu.toStringAsFixed(cpu < 10 ? 2 : 0)} per use', style: text.bodySmall),
            ]),
          ]),
        ),
      ),
    );
  }
}

Future<void> showProductSheet(BuildContext context, {Product? existing}) => showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _ProductSheet(existing: existing),
    );

class _ProductSheet extends ConsumerStatefulWidget {
  const _ProductSheet({this.existing});
  final Product? existing;

  @override
  ConsumerState<_ProductSheet> createState() => _ProductSheetState();
}

class _ProductSheetState extends ConsumerState<_ProductSheet> {
  late final _name = TextEditingController(text: widget.existing?.name ?? '');
  late final _price = TextEditingController(text: widget.existing?.price?.toString() ?? '');
  late final _emoji = TextEditingController(text: widget.existing?.emoji ?? '🧴');
  late DateTime? _opened = widget.existing?.openedOn;
  late int _pao = widget.existing?.shelfLifeMonths ?? 0; // 0 = unknown
  late String? _routineId = widget.existing?.routineId;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _emoji.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = dayOnly(DateTime.now());
    final d = await showDatePicker(
      context: context,
      initialDate: _opened ?? today,
      firstDate: addDays(today, -365 * 3),
      lastDate: today,
      helpText: 'When did you open it?',
    );
    if (d != null) setState(() => _opened = dayOnly(d));
  }

  Future<void> _save({bool finished = false}) async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Give it a name');
      return;
    }
    final price = double.tryParse(_price.text.trim().replaceAll(',', '.'));
    final old = widget.existing;
    final emoji = _emoji.text.trim().isEmpty ? '🧴' : _emoji.text.trim().characters.first;
    final p = Product(
      id: old?.id ?? newId('product'),
      name: name,
      emoji: emoji,
      openedOn: _opened,
      shelfLifeMonths: _pao > 0 ? _pao : null,
      price: price != null && price >= 0 ? price : null,
      routineId: _routineId,
      finishedOn: finished ? dayOnly(DateTime.now()) : old?.finishedOn,
    );
    await ref.read(productsProvider.notifier).save(p);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final routines = ref.watch(routinesProvider).value ?? const [];
    final text = Theme.of(context).textTheme;
    final old = widget.existing;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg + MediaQuery.of(context).viewInsets.bottom),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        Text(old == null ? 'Add a product' : 'Edit product', style: text.titleLarge),
        const SizedBox(height: AppSpacing.md),
        Row(children: [
          SizedBox(width: 64, child: TextField(controller: _emoji, textAlign: TextAlign.center, style: const TextStyle(fontSize: 24))),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: TextField(controller: _name, textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(hintText: 'e.g. Vitamin C serum', errorText: _error))),
        ]),
        const SizedBox(height: AppSpacing.md),
        OutlinedButton.icon(
          onPressed: _pickDate,
          icon: const Icon(Icons.calendar_today_outlined, size: 18),
          label: Text(_opened == null ? 'Opened on… (optional)' : 'Opened ${DateFormat('d MMM yyyy').format(_opened!)}'),
        ),
        const SizedBox(height: AppSpacing.md),
        NumberStepper(label: 'Lasts after opening', value: _pao, min: 0, max: 60, suffix: _pao == 0 ? 'unknown' : 'mo', onChanged: (v) => setState(() => _pao = v)),
        const SizedBox(height: AppSpacing.md),
        TextField(controller: _price, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(hintText: 'Price paid (optional)')),
        const SizedBox(height: AppSpacing.md),
        Text('Used in routine (for cost per use)', style: text.bodySmall),
        DropdownButton<String?>(
          isExpanded: true,
          value: routines.any((r) => r.rule.id == _routineId) ? _routineId : null,
          items: [
            const DropdownMenuItem<String?>(value: null, child: Text('No routine')),
            for (final r in routines) DropdownMenuItem<String?>(value: r.rule.id, child: Text('${r.rule.emoji} ${r.rule.name}')),
          ],
          onChanged: (v) => setState(() => _routineId = v),
        ),
        const SizedBox(height: AppSpacing.lg),
        FilledButton(onPressed: _save, child: const Text('Save')),
        if (old != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Row(children: [
            if (old.finishedOn == null)
              Expanded(child: TextButton(onPressed: () => _save(finished: true), child: const Text('Mark finished'))),
            Expanded(
              child: TextButton(
                onPressed: () async {
                  await ref.read(productsProvider.notifier).delete(old.id);
                  if (context.mounted) Navigator.pop(context);
                },
                child: const Text('Delete'),
              ),
            ),
          ]),
        ],
      ]),
    );
  }
}
