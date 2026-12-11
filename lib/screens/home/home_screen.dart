import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shapes.dart';
import '../../models/debt_model.dart';
import '../../models/transaction_model.dart';
import '../../providers/cloud_sync_provider.dart';
import '../../providers/debt_provider.dart';
import '../../providers/savings_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../utils/money_formatter.dart';
import '../../services/app_update_service.dart';
import '../../widgets/book_picker_sheet.dart';
import '../../widgets/expressive_polygon.dart';
import '../../widgets/expressive_pressable.dart';
import '../../widgets/expressive_sheet.dart';
import '../../widgets/section_header.dart';
import '../../widgets/transaction_tile.dart';
import '../../widgets/update_popup_dialog.dart';
import '../debt/debt_screen.dart';
import '../savings/savings_screen.dart';
import '../transactions/add_transaction_screen.dart';
import '../transactions/transactions_screen.dart';
import '../transactions/widgets/transaction_detail_sheets.dart';
import '../transactions/widgets/transaction_models.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static bool _startupUpdateChecked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<SavingsProvider>().load();
      context.read<DebtProvider>().load();

      if (!_startupUpdateChecked) {
        _startupUpdateChecked = true;
        _checkAppUpdateSilently();
      }
    });
  }

  Future<void> _checkAppUpdateSilently() async {
    await Future.delayed(const Duration(milliseconds: 2200));
    if (!mounted) return;

    try {
      final settings = context.read<SettingsProvider>();
      if (!settings.shouldCheckForUpdate()) return;

      final service = AppUpdateService();
      final result = await service.checkForUpdates();
      if (!mounted) return;

      await settings.recordUpdateCheckNow();
      if (!mounted) return;

      if (result.hasUpdate) {
        await UpdatePopupDialog.show(context, result);
      }
    } catch (_) {}
  }

  Future<void> _openAdd(String type) async {
    await HapticFeedback.selectionClick();
    if (!mounted) return;

    final transactions = context.read<TransactionProvider>();
    final initialDate = transactions.isCustomBookSelected
        ? DateTime.now()
        : (transactions.isCurrentMonthSelected
              ? DateTime.now()
              : DateTime(
                  transactions.selectedMonth.year,
                  transactions.selectedMonth.month,
                  1,
                  12,
                  0,
                ));

    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            AddTransactionScreen(initialType: type, initialDate: initialDate),
      ),
    );

    if (!mounted || saved != true) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(type == 'income' ? 'Cash in saved.' : 'Cash out saved.'),
      ),
    );
  }

  Future<void> _editTransaction(CashTransaction item) async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddTransactionScreen(transaction: item),
      ),
    );

    if (!mounted || updated != true) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Transaction updated.')));
  }

  Future<void> _duplicateTransaction(
    TransactionProvider provider,
    CashTransaction item,
  ) async {
    await HapticFeedback.mediumImpact();

    final success = await provider.addTransaction(
      CashTransaction(
        type: item.type,
        amount: item.amount,
        category: item.category,
        date: DateTime.now(),
        note: item.note,
      ),
    );

    if (success && mounted) {
      context.read<CloudSyncProvider>().scheduleAutoSync();
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Transaction duplicated.'
              : provider.errorMessage ?? 'Could not duplicate transaction.',
        ),
      ),
    );
  }

  Future<bool> _confirmDelete(CashTransaction item) async {
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Delete transaction?'),
            content: Text(
              item.cleanNote.isEmpty
                  ? 'Delete this ${item.category} transaction?'
                  : 'Delete "${item.cleanNote}"?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Delete'),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _deleteWithUndo(
    TransactionProvider provider,
    CashTransaction item,
  ) async {
    if (item.id == null) return;

    final deleted = await provider.deleteTransaction(item.id!);
    if (!mounted) return;

    if (!deleted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.errorMessage ?? 'Could not delete transaction.',
          ),
        ),
      );
      return;
    }

    if (mounted) {
      context.read<CloudSyncProvider>().scheduleAutoSync();
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Transaction deleted.'),
          duration: const Duration(seconds: 5),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              final restored = await provider.restoreTransaction(item);
              if (!mounted) return;
              if (restored) {
                context.read<CloudSyncProvider>().scheduleAutoSync();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Could not restore transaction.'),
                  ),
                );
              }
            },
          ),
        ),
      );
  }

  Future<void> _showCashDetails(
    TransactionProvider provider,
    CashTransaction item,
  ) async {
    await HapticFeedback.selectionClick();
    if (!mounted) return;

    final action = await showExpressiveModalSheet<CashAction>(
      context: context,
      builder: (sheetContext) => CashDetailSheet(item: item),
    );

    if (!mounted || action == null) return;

    switch (action) {
      case CashAction.edit:
        await _editTransaction(item);
        break;
      case CashAction.duplicate:
        await _duplicateTransaction(provider, item);
        break;
      case CashAction.delete:
        final confirmed = await _confirmDelete(item);
        if (confirmed && mounted) {
          await HapticFeedback.mediumImpact();
          await _deleteWithUndo(provider, item);
        }
        break;
    }
  }

  Future<void> _pickBookMonth() async {
    await HapticFeedback.selectionClick();
    if (!mounted) return;
    await BookPickerSheet.show(context);
  }

  @override
  Widget build(BuildContext context) {
    final transactions = context.watch<TransactionProvider>();
    final savings = context.watch<SavingsProvider>();
    final debts = context.watch<DebtProvider>();
    final settings = context.watch<SettingsProvider>();

    final activeBookTitle = transactions.activeBookTitle;
    final isCustomBook = transactions.isCustomBookSelected;
    final bookIncome = transactions.currentBookIncome;
    final bookExpense = transactions.currentBookExpense;
    final bookNet = transactions.currentBookNet;

    final savingsBalance = savings.balance;
    final bookTransactions = transactions.currentBookTransactions;

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        titleSpacing: 16,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'CashBook',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              DateFormat('EEE, dd MMM yyyy').format(DateTime.now()),
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 12,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          _BookSelectorPill(
            title: activeBookTitle,
            isCustomBook: isCustomBook,
            onTap: _pickBookMonth,
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            transactions.loadTransactions(),
            savings.load(),
            debts.load(),
          ]);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 148),
          children: [
            // Unified Book Hero Card
            _BookHeroCard(
              monthLabel: activeBookTitle,
              netBalance: bookNet,
              income: bookIncome,
              expense: bookExpense,
              isHidden: settings.hideBalance,
              onToggleVisibility: settings.toggleBalanceVisibility,
              onCashIn: () => _openAdd('income'),
              onCashOut: () => _openAdd('expense'),
            ),
            const SizedBox(height: 14),

            // Compact 2-Column Bento Glance Cluster (Savings & Debt)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _GlanceCard(
                      icon: Icons.savings_outlined,
                      shape: ExpressivePolygonShape.cookie7,
                      label: 'Savings',
                      value: settings.hideBalance
                          ? '••••'
                          : MoneyFormatter.currency(savingsBalance),
                      pill: AppSemanticColors.pillPair(
                        context,
                        AppSemanticColors.savings(context),
                      ),
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(AppShapes.heroCardRadius),
                        right: Radius.circular(AppShapes.groupedInnerRadius),
                      ),
                      onTap: () => Navigator.push<void>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SavingsScreen(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppShapes.groupedGap),
                  Expanded(
                    child: _GlanceCard(
                      icon: Icons.handshake_outlined,
                      shape: ExpressivePolygonShape.cookie9,
                      label: 'Debt',
                      value: settings.hideBalance
                          ? '••••'
                          : (debts.totalYouOwe > 0
                                ? '-${MoneyFormatter.currency(debts.totalYouOwe)}'
                                : (debts.totalOwedToYou > 0
                                      ? '+${MoneyFormatter.currency(debts.totalOwedToYou)}'
                                      : '${MoneyFormatter.currencySymbol}0')),
                      pill: debts.totalYouOwe > 0
                          ? (
                              background: scheme.errorContainer,
                              foreground: scheme.onErrorContainer,
                            )
                          : (
                              background: scheme.primaryContainer,
                              foreground: scheme.onPrimaryContainer,
                            ),
                      subtitle: debts.overdueCount > 0
                          ? '${debts.overdueCount} overdue'
                          : (debts.openCount > 0
                                ? '${debts.openCount} open'
                                : null),
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(AppShapes.groupedInnerRadius),
                        right: Radius.circular(AppShapes.heroCardRadius),
                      ),
                      onTap: () => Navigator.push<void>(
                        context,
                        MaterialPageRoute(builder: (_) => const DebtScreen()),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (debts.nextAttentionDebt != null) ...[
              const SizedBox(height: 10),
              _DebtReminderCard(
                item: debts.nextAttentionDebt!,
                remaining: debts.remainingFor(debts.nextAttentionDebt!),
                status: debts.statusFor(debts.nextAttentionDebt!),
                onTap: () => Navigator.push<void>(
                  context,
                  MaterialPageRoute(builder: (_) => const DebtScreen()),
                ),
              ),
            ],

            const SizedBox(height: 22),

            // Activity Feed Header
            SectionHeader(
              title: '$activeBookTitle Activity',
              onViewAll: () => Navigator.push<void>(
                context,
                MaterialPageRoute(builder: (_) => const TransactionsScreen()),
              ),
            ),
            const SizedBox(height: 10),

            // Activity List (grouped corners)
            if (bookTransactions.isEmpty)
              const _EmptyCard()
            else
              ...List.generate(bookTransactions.take(8).length, (index) {
                final visible = bookTransactions.take(8).toList();
                final item = visible[index];
                return TransactionTile(
                  title: item.cleanNote.isEmpty
                      ? item.category
                      : item.cleanNote,
                  category: item.category,
                  amount: item.amount,
                  isIncome: item.isIncome,
                  dateLabel: DateFormat('dd MMM, hh:mm a').format(item.date),
                  borderRadius: AppShapes.groupedCornerRadius(
                    index,
                    visible.length,
                  ),
                  onTap: () => _showCashDetails(transactions, item),
                );
              }),
          ],
        ),
      ),
    );
  }
}

class _BookSelectorPill extends StatelessWidget {
  final String title;
  final bool isCustomBook;
  final VoidCallback onTap;

  const _BookSelectorPill({
    required this.title,
    required this.isCustomBook,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Material(
      color: isCustomBook
          ? scheme.primaryContainer
          : scheme.surfaceContainerHigh,
      elevation: 0,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        customBorder: const StadiumBorder(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isCustomBook
                      ? Icons.folder_special_rounded
                      : Icons.auto_stories_rounded,
                  size: 15,
                  color: isCustomBook
                      ? scheme.onPrimaryContainer
                      : scheme.primary,
                ),
                const SizedBox(width: 6),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 92),
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                      color: isCustomBook
                          ? scheme.onPrimaryContainer
                          : scheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(width: 2),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 16,
                  color: isCustomBook
                      ? scheme.onPrimaryContainer
                      : scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BookHeroCard extends StatelessWidget {
  final String monthLabel;
  final int netBalance;
  final int income;
  final int expense;
  final bool isHidden;
  final VoidCallback onToggleVisibility;
  final VoidCallback onCashIn;
  final VoidCallback onCashOut;

  const _BookHeroCard({
    required this.monthLabel,
    required this.netBalance,
    required this.income,
    required this.expense,
    required this.isHidden,
    required this.onToggleVisibility,
    required this.onCashIn,
    required this.onCashOut,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bg = scheme.primaryContainer;
    final fg = scheme.onPrimaryContainer;
    final stripBg = scheme.surfaceContainerLowest;
    final incomeColor = AppSemanticColors.income(context);
    final expenseColor = AppSemanticColors.expense(context);
    final incomePill = AppSemanticColors.pillPair(context, incomeColor);
    final expensePill = AppSemanticColors.pillPair(context, expenseColor);

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppShapes.heroCardRadius),
        boxShadow: AppDepth.hero(context, bg),
      ),
      child: Stack(
        children: [
          ExpressiveWatermark(
            shape: ExpressivePolygonShape.sunny,
            color: fg,
            watermarkSize: 140,
            alignment: Alignment.topRight,
            offset: const Offset(28, -28),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${monthLabel.toUpperCase()} NET',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: fg.withValues(alpha: 0.78),
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: isHidden ? 'Show balance' : 'Hide balance',
                      onPressed: onToggleVisibility,
                      style: IconButton.styleFrom(
                        foregroundColor: fg,
                        backgroundColor: stripBg,
                        minimumSize: const Size(40, 40),
                      ),
                      icon: Icon(
                        isHidden
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 18,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),

                // Large Net Balance
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    isHidden
                        ? '${MoneyFormatter.currencySymbol} ••••••'
                        : MoneyFormatter.currency(netBalance),
                    style: theme.textTheme.headlineLarge?.copyWith(
                      color: fg,
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Cash In / Cash Out Solid Strip
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: stripBg,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: incomePill.background,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.south_west_rounded,
                                size: 14,
                                color: incomePill.foreground,
                              ),
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Cash In',
                                    style: theme.textTheme.labelSmall,
                                  ),
                                  Text(
                                    isHidden
                                        ? '••••'
                                        : MoneyFormatter.currency(income),
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      color: incomeColor,
                                      fontWeight: FontWeight.w800,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 28,
                        color: scheme.outlineVariant.withValues(alpha: 0.6),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Row(
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: expensePill.background,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.north_east_rounded,
                                size: 14,
                                color: expensePill.foreground,
                              ),
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Cash Out',
                                    style: theme.textTheme.labelSmall,
                                  ),
                                  Text(
                                    isHidden
                                        ? '••••'
                                        : MoneyFormatter.currency(expense),
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      color: expenseColor,
                                      fontWeight: FontWeight.w800,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Flat Pill Action Buttons (zero borders, zero shadows)
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: onCashIn,
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Cash In'),
                        style: FilledButton.styleFrom(
                          backgroundColor: scheme.primary,
                          foregroundColor: scheme.onPrimary,
                          elevation: 0,
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: onCashOut,
                        icon: const Icon(Icons.remove_rounded, size: 18),
                        label: const Text('Cash Out'),
                        style: FilledButton.styleFrom(
                          backgroundColor: stripBg,
                          foregroundColor: fg,
                          elevation: 0,
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GlanceCard extends StatelessWidget {
  final IconData icon;
  final ExpressivePolygonShape shape;
  final String label;
  final String value;
  final ({Color background, Color foreground}) pill;
  final String? subtitle;
  final BorderRadius borderRadius;
  final VoidCallback onTap;

  const _GlanceCard({
    required this.icon,
    required this.shape,
    required this.label,
    required this.value,
    required this.pill,
    this.subtitle,
    required this.borderRadius,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ExpressivePressable(
      onTap: onTap,
      color: scheme.surfaceContainer,
      elevated: true,
      borderRadius: borderRadius,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ExpressivePolygonBadge(
                  icon: icon,
                  shape: shape,
                  backgroundColor: pill.background,
                  iconColor: pill.foreground,
                  size: 38,
                  iconSize: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                color: pill.foreground,
                fontWeight: FontWeight.w800,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 2),
              Text(
                subtitle!,
                style: theme.textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DebtReminderCard extends StatelessWidget {
  final DebtItem item;
  final int remaining;
  final String status;
  final VoidCallback onTap;

  const _DebtReminderCard({
    required this.item,
    required this.remaining,
    required this.status,
    required this.onTap,
  });

  String _dueLabel() {
    final dueDate = item.dueDate;
    if (dueDate == null) return 'Needs attention';

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    final days = due.difference(today).inDays;

    if (days < 0) {
      final late = days.abs();
      return '$late day${late == 1 ? '' : 's'} overdue';
    }
    if (days == 0) return 'Due today';
    if (days == 1) return 'Due tomorrow';
    return 'Due in $days days';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final overdue = status == 'Overdue';
    final pill = overdue
        ? (
            background: scheme.errorContainer,
            foreground: scheme.onErrorContainer,
          )
        : AppSemanticColors.pillPair(
            context,
            AppSemanticColors.warning(context),
          );

    return ExpressivePressable(
      onTap: onTap,
      color: scheme.surfaceContainer,
      elevated: true,
      borderRadius: BorderRadius.circular(AppShapes.standaloneRowRadius),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            ExpressivePolygonBadge(
              icon: overdue
                  ? Icons.warning_amber_rounded
                  : Icons.schedule_rounded,
              shape: overdue
                  ? ExpressivePolygonShape.pentagon
                  : ExpressivePolygonShape.cookie7,
              backgroundColor: pill.background,
              iconColor: pill.foreground,
              size: 40,
              iconSize: 19,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_dueLabel()} • ${item.person}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${item.isYouOwe ? 'You owe' : 'Owed to you'} ${MoneyFormatter.currency(remaining)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        boxShadow: AppDepth.card(context),
        border: AppDepth.edge(context),
        borderRadius: BorderRadius.circular(AppShapes.chartCardRadius),
      ),
      child: Column(
        children: [
          ExpressivePolygonBadge(
            icon: Icons.receipt_long_outlined,
            shape: ExpressivePolygonShape.clover4,
            backgroundColor: scheme.primaryContainer,
            iconColor: scheme.onPrimaryContainer,
            size: 64,
            iconSize: 28,
          ),
          const SizedBox(height: 14),
          Text(
            'No transactions in this book',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Tap Cash In or Cash Out above to record an entry.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
