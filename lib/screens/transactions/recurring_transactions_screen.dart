import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shapes.dart';
import '../../models/recurring_transaction_model.dart';
import '../../providers/category_provider.dart';
import '../../providers/recurring_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../utils/amount_expression.dart';
import '../../utils/money_formatter.dart';
import '../../widgets/expressive_polygon.dart';
import '../../widgets/expressive_sheet.dart';
import '../../widgets/smart_amount_field.dart';

class RecurringTransactionsScreen extends StatefulWidget {
  const RecurringTransactionsScreen({super.key});

  @override
  State<RecurringTransactionsScreen> createState() =>
      _RecurringTransactionsScreenState();
}

class _RecurringTransactionsScreenState
    extends State<RecurringTransactionsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<RecurringProvider>().load();
      }
    });
  }

  Future<void> _openAddEditSheet([RecurringTransaction? existing]) async {
    await HapticFeedback.selectionClick();
    if (!mounted) return;

    final categories = context.read<CategoryProvider>().categories;
    final transactionProvider = context.read<TransactionProvider>();

    final titleController = TextEditingController(text: existing?.title ?? '');
    final amountController = TextEditingController(
      text: existing != null ? existing.amount.toString() : '',
    );
    final noteController = TextEditingController(text: existing?.note ?? '');

    String type = existing?.type ?? 'expense';
    String category =
        existing?.category ??
        (categories.where((c) => c.type == type).isNotEmpty
            ? categories.where((c) => c.type == type).first.name
            : 'Other');
    int dayOfMonth = existing?.dayOfMonth ?? 1;
    String? selectedBook = existing?.customBook;

    final formKey = GlobalKey<FormState>();

    final saved = await showExpressiveModalSheet<bool>(
      context: context,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final theme = Theme.of(ctx);
          final scheme = theme.colorScheme;
          final availableCategories = categories
              .where((c) => c.type == type)
              .toList();

          if (!availableCategories.any((c) => c.name == category)) {
            if (availableCategories.isNotEmpty) {
              category = availableCategories.first.name;
            }
          }

          return ExpressiveSheet(
            title: existing == null
                ? 'New Recurring Entry'
                : 'Edit Recurring Entry',
            subtitle:
                'Templates automatically remind you to log fixed cashflow.',
            body: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                        value: 'expense',
                        label: Text('Expense (Out)'),
                        icon: Icon(Icons.arrow_upward_rounded),
                      ),
                      ButtonSegment(
                        value: 'income',
                        label: Text('Income (In)'),
                        icon: Icon(Icons.arrow_downward_rounded),
                      ),
                    ],
                    selected: {type},
                    onSelectionChanged: (set) {
                      setModalState(() {
                        type = set.first;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: titleController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      hintText: 'e.g. Apartment Rent, Salary, WiFi',
                      prefixIcon: Icon(Icons.title_rounded),
                    ),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Enter a title' : null,
                  ),
                  const SizedBox(height: 14),
                  SmartAmountField(
                    controller: amountController,
                    labelText: 'Amount',
                    hintText: 'e.g. 15000',
                    compact: true,
                    validator: (value) {
                      if (value == null || value <= 0) {
                        return 'Enter a valid positive amount';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue:
                        availableCategories.any((c) => c.name == category)
                        ? category
                        : (availableCategories.isNotEmpty
                              ? availableCategories.first.name
                              : null),
                    dropdownColor: scheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(20),
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      prefixIcon: Icon(Icons.category_outlined),
                    ),
                    items: availableCategories.map((c) {
                      return DropdownMenuItem(
                        value: c.name,
                        child: Text(c.name),
                      );
                    }).toList(),
                    onChanged: (v) {
                      if (v != null) {
                        setModalState(() => category = v);
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(
                        AppShapes.standaloneRowRadius,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Day of the Month',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                'Due on day $dayOfMonth of every month',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_rounded),
                                onPressed: dayOfMonth > 1
                                    ? () => setModalState(() => dayOfMonth--)
                                    : null,
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                child: Text(
                                  '$dayOfMonth',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16,
                                    fontFeatures: [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add_rounded),
                                onPressed: dayOfMonth < 31
                                    ? () => setModalState(() => dayOfMonth++)
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (transactionProvider.customBooks.isNotEmpty) ...[
                    DropdownButtonFormField<String?>(
                      initialValue: selectedBook,
                      dropdownColor: scheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(20),
                      decoration: const InputDecoration(
                        labelText: 'Assign to Book (Optional)',
                        prefixIcon: Icon(Icons.folder_special_outlined),
                      ),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('Main Monthly Book'),
                        ),
                        ...transactionProvider.customBooks.map((b) {
                          return DropdownMenuItem<String?>(
                            value: b,
                            child: Text(b),
                          );
                        }),
                      ],
                      onChanged: (v) => setModalState(() => selectedBook = v),
                    ),
                    const SizedBox(height: 14),
                  ],
                  TextFormField(
                    controller: noteController,
                    decoration: const InputDecoration(
                      labelText: 'Note (Optional)',
                      hintText: 'Additional details or memo',
                      prefixIcon: Icon(Icons.notes_rounded),
                    ),
                  ),
                ],
              ),
            ),
            footer: SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed: () async {
                  if (formKey.currentState!.validate()) {
                    final provider = ctx.read<RecurringProvider>();
                    final amt =
                        AmountExpression.evaluate(amountController.text) ?? 0;
                    if (amt <= 0) return;
                    final item = RecurringTransaction(
                      id: existing?.id,
                      title: titleController.text.trim(),
                      amount: amt,
                      type: type,
                      category: category,
                      dayOfMonth: dayOfMonth,
                      customBook: selectedBook,
                      note: noteController.text.trim(),
                      lastAppliedMonth: existing?.lastAppliedMonth,
                      isActive: existing?.isActive ?? true,
                    );

                    if (existing == null) {
                      await provider.addRecurring(item);
                    } else {
                      await provider.updateRecurring(item);
                    }

                    if (ctx.mounted) {
                      Navigator.pop(ctx, true);
                    }
                  }
                },
                child: Text(
                  existing == null ? 'Create Template' : 'Save Changes',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          );
        },
      ),
    );

    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            existing == null
                ? 'Recurring template created.'
                : 'Template updated.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final provider = context.watch<RecurringProvider>();
    final items = provider.items;
    final dueItems = provider.dueItems;

    final now = DateTime.now();
    final currentMonthKey =
        '${now.year}-${now.month.toString().padLeft(2, '0')}';

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 76,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Recurring & Fixed',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 2),
            Text(
              'Automate rent, bills, salary & subscriptions',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddEditSheet(),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'New Template',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: provider.loading && items.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
              children: [
                // Due Banner if items are ready to apply
                if (dueItems.isNotEmpty) ...[
                  Builder(
                    builder: (context) {
                      final warn = AppSemanticColors.warning(context);
                      final pill = AppSemanticColors.pillPair(context, warn);
                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: pill.background,
                          borderRadius: BorderRadius.circular(
                            AppShapes.standaloneRowRadius,
                          ),
                        ),
                        child: Row(
                          children: [
                            ExpressivePolygonBadge(
                              icon: Icons.notifications_active_rounded,
                              shape: ExpressivePolygonShape.pentagon,
                              backgroundColor: warn,
                              iconColor: AppColors.accessibleForeground(warn),
                              size: 40,
                              iconSize: 20,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${dueItems.length} recurring ${dueItems.length == 1 ? 'item is' : 'items are'} due',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                      color: pill.foreground,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Apply now to record them into this month\'s ledger.',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: pill.foreground.withValues(
                                        alpha: 0.85,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: warn,
                                foregroundColor: AppColors.accessibleForeground(
                                  warn,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                              ),
                              onPressed: () async {
                                final applied = await provider.applyAllDue(
                                  context,
                                );
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        applied > 0
                                            ? 'Applied $applied recurring entries.'
                                            : 'No entries were applied.',
                                      ),
                                    ),
                                  );
                                }
                              },
                              child: const Text('Apply All'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],

                if (items.isEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 40,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainer,
                      boxShadow: AppDepth.card(context),
                      border: AppDepth.edge(context),
                      borderRadius: BorderRadius.circular(
                        AppShapes.chartCardRadius,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ExpressivePolygonBadge(
                          icon: Icons.autorenew_rounded,
                          shape: ExpressivePolygonShape.cookie9,
                          backgroundColor: scheme.secondaryContainer,
                          iconColor: scheme.onSecondaryContainer,
                          size: 56,
                          iconSize: 26,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'No Recurring Templates',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Set up fixed rent, monthly bills, or salary\nto log them easily every month.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  )
                else
                  ...List.generate(items.length, (index) {
                    final item = items[index];
                    final isAppliedThisMonth =
                        item.lastAppliedMonth == currentMonthKey;
                    final isDueNow = item.isDueForMonth(now);
                    final typeColor = item.isIncome
                        ? AppSemanticColors.income(context)
                        : AppSemanticColors.expense(context);
                    final typePill = AppSemanticColors.pillPair(
                      context,
                      typeColor,
                    );
                    final appliedColor = AppSemanticColors.income(context);
                    final appliedPill = AppSemanticColors.pillPair(
                      context,
                      appliedColor,
                    );

                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: index == items.length - 1
                            ? 0
                            : AppShapes.groupedGap,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDueNow
                              ? scheme.surfaceContainerHigh
                              : scheme.surfaceContainer,
                          borderRadius: AppShapes.groupedCornerRadius(
                            index,
                            items.length,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: typePill.background,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    item.isIncome
                                        ? Icons.arrow_downward_rounded
                                        : Icons.arrow_upward_rounded,
                                    color: typePill.foreground,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.cleanTitle,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 16,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${item.category} • Day ${item.dayOfMonth} of month',
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                Switch(
                                  value: item.isActive,
                                  onChanged: (_) => provider.toggleActive(item),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            const Divider(height: 1),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${item.isIncome ? '+' : '-'}${MoneyFormatter.currency(item.amount)}',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 17,
                                        color: typeColor,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                    if (item.customBook != null)
                                      Text(
                                        'Book: ${item.customBook}',
                                        style: theme.textTheme.bodySmall,
                                      ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    if (item.isActive) ...[
                                      if (isAppliedThisMonth)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: appliedPill.background,
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.check_circle_rounded,
                                                size: 14,
                                                color: appliedPill.foreground,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                'Applied this month',
                                                style: TextStyle(
                                                  color: appliedPill.foreground,
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 11,
                                                ),
                                              ),
                                            ],
                                          ),
                                        )
                                      else
                                        FilledButton.tonal(
                                          onPressed: () async {
                                            final ok = await provider
                                                .applyRecurring(item, context);
                                            if (context.mounted && ok) {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    '${item.cleanTitle} added to this month\'s ledger.',
                                                  ),
                                                  action: SnackBarAction(
                                                    label: 'Undo',
                                                    onPressed: () async {
                                                      await provider
                                                          .undoApplyRecurring(
                                                            item,
                                                            context,
                                                          );
                                                    },
                                                  ),
                                                ),
                                              );
                                            }
                                          },
                                          child: const Text('Apply Entry'),
                                        ),
                                    ],
                                    PopupMenuButton<String>(
                                      icon: const Icon(Icons.more_vert_rounded),
                                      onSelected: (val) async {
                                        if (val == 'undo_apply') {
                                          final confirm = await showDialog<bool>(
                                            context: context,
                                            builder: (ctx) => AlertDialog(
                                              title: Text(
                                                'Undo "${item.cleanTitle}"?',
                                              ),
                                              content: const Text(
                                                'This will mark the entry as unapplied for this month and remove the recorded transaction from your ledger.',
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed: () =>
                                                      Navigator.pop(ctx, false),
                                                  child: const Text('Cancel'),
                                                ),
                                                FilledButton(
                                                  onPressed: () =>
                                                      Navigator.pop(ctx, true),
                                                  child: const Text(
                                                    'Undo Apply',
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                          if (confirm == true &&
                                              context.mounted) {
                                            final ok = await provider
                                                .undoApplyRecurring(
                                                  item,
                                                  context,
                                                );
                                            if (context.mounted && ok) {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    'Undid "${item.cleanTitle}" for this month.',
                                                  ),
                                                ),
                                              );
                                            }
                                          }
                                        } else if (val == 'edit') {
                                          _openAddEditSheet(item);
                                        } else if (val == 'delete') {
                                          final confirm = await showDialog<bool>(
                                            context: context,
                                            builder: (ctx) => AlertDialog(
                                              title: Text(
                                                'Delete "${item.cleanTitle}"?',
                                              ),
                                              content: const Text(
                                                'This template will be removed. Existing recorded transactions will remain in your history.',
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed: () =>
                                                      Navigator.pop(ctx, false),
                                                  child: const Text('Cancel'),
                                                ),
                                                FilledButton(
                                                  style: FilledButton.styleFrom(
                                                    backgroundColor:
                                                        scheme.error,
                                                    foregroundColor:
                                                        scheme.onError,
                                                  ),
                                                  onPressed: () =>
                                                      Navigator.pop(ctx, true),
                                                  child: const Text('Delete'),
                                                ),
                                              ],
                                            ),
                                          );
                                          if (confirm == true &&
                                              item.id != null) {
                                            await provider.deleteRecurring(
                                              item.id!,
                                            );
                                          }
                                        }
                                      },
                                      itemBuilder: (_) => [
                                        if (isAppliedThisMonth)
                                          const PopupMenuItem(
                                            value: 'undo_apply',
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.undo_rounded,
                                                  size: 18,
                                                  color: Colors.orangeAccent,
                                                ),
                                                SizedBox(width: 8),
                                                Text(
                                                  'Undo Apply',
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        const PopupMenuItem(
                                          value: 'edit',
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.edit_outlined,
                                                size: 18,
                                              ),
                                              SizedBox(width: 8),
                                              Text('Edit Template'),
                                            ],
                                          ),
                                        ),
                                        const PopupMenuItem(
                                          value: 'delete',
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.delete_outline_rounded,
                                                size: 18,
                                                color: Colors.redAccent,
                                              ),
                                              SizedBox(width: 8),
                                              Text(
                                                'Delete',
                                                style: TextStyle(
                                                  color: Colors.redAccent,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
    );
  }
}
