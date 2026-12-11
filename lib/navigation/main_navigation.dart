import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_motion.dart';
import '../core/theme/app_shapes.dart';
import '../core/theme/app_theme.dart';
import '../providers/cloud_sync_provider.dart';
import '../providers/recurring_provider.dart';
import '../providers/transaction_provider.dart';
import '../screens/debt/debt_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/reports/reports_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/transactions/add_transaction_screen.dart';
import '../screens/transactions/recurring_transactions_screen.dart';
import '../screens/transactions/transactions_screen.dart';
import '../services/notification_service.dart';
import '../widgets/app_backdrop.dart';
import '../widgets/expressive_pressable.dart';
import '../widgets/expressive_sheet.dart';
import '../widgets/floating_nav_dock.dart';
import '../widgets/savings_transfer_sheet.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation>
    with WidgetsBindingObserver {
  int _currentIndex = 0;
  late final PageController _pageController = PageController();
  bool _isAnimatingToPage = false;
  late final TransactionProvider _transactionProvider;

  void _syncReminderWithTransactions() {
    if (!mounted) return;
    NotificationService.syncWithTransactions(context);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _transactionProvider = context.read<TransactionProvider>();
    _transactionProvider.addListener(_syncReminderWithTransactions);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      context.read<CloudSyncProvider>().scheduleAutoSync(
        delay: const Duration(seconds: 3),
      );

      NotificationService.checkDailyReminder(context);
      NotificationService.syncWithTransactions(context);

      final recurring = context.read<RecurringProvider>();
      await recurring.load();
      if (!mounted) return;
      final due = recurring.dueItems;
      if (due.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(
                  Icons.autorenew_rounded,
                  color: Theme.of(context).colorScheme.inversePrimary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '${due.length} recurring ${due.length == 1 ? 'item is' : 'items are'} due this month.',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            action: SnackBarAction(
              label: 'Review',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const RecurringTransactionsScreen(),
                  ),
                );
              },
            ),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _transactionProvider.removeListener(_syncReminderWithTransactions);
    _pageController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<CloudSyncProvider>().scheduleAutoSync(
        delay: const Duration(seconds: 2),
      );
      NotificationService.checkDailyReminder(context);
      NotificationService.syncWithTransactions(context);
    }
  }

  final _screens = const [
    _KeepAlivePage(child: HomeScreen()),
    _KeepAlivePage(child: TransactionsScreen()),
    _KeepAlivePage(child: ReportsScreen()),
    _KeepAlivePage(child: SettingsScreen()),
  ];

  Future<void> _selectTab(int index) async {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
    _isAnimatingToPage = true;
    try {
      await _pageController.animateToPage(
        index,
        duration: AppMotion.medium,
        curve: AppMotion.standardCurve,
      );
    } finally {
      _isAnimatingToPage = false;
    }
  }

  Future<void> _quickAdd() async {
    await HapticFeedback.selectionClick();
    if (!mounted) return;

    final action = await showExpressiveModalSheet<_QuickAction>(
      context: context,
      builder: (sheetContext) {
        final incomeColor = AppSemanticColors.income(sheetContext);
        final expenseColor = AppSemanticColors.expense(sheetContext);
        final savingsColor = AppSemanticColors.savings(sheetContext);
        final scheme = Theme.of(sheetContext).colorScheme;

        return ExpressiveSheet(
          title: 'Quick Add',
          subtitle: 'Record cash flow, savings, or a debt entry',
          body: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _QuickTile(
                icon: Icons.south_west_rounded,
                title: 'Cash In',
                color: AppSemanticColors.pillPair(sheetContext, incomeColor),
                borderRadius: AppShapes.groupedCornerRadius(0, 4),
                onTap: () => Navigator.pop(sheetContext, _QuickAction.cashIn),
              ),
              const SizedBox(height: AppShapes.groupedGap),
              _QuickTile(
                icon: Icons.north_east_rounded,
                title: 'Cash Out',
                color: AppSemanticColors.pillPair(sheetContext, expenseColor),
                borderRadius: AppShapes.groupedCornerRadius(1, 4),
                onTap: () => Navigator.pop(sheetContext, _QuickAction.cashOut),
              ),
              const SizedBox(height: AppShapes.groupedGap),
              _QuickTile(
                icon: Icons.savings_outlined,
                title: 'Add to Savings',
                color: AppSemanticColors.pillPair(sheetContext, savingsColor),
                borderRadius: AppShapes.groupedCornerRadius(2, 4),
                onTap: () => Navigator.pop(sheetContext, _QuickAction.savings),
              ),
              const SizedBox(height: AppShapes.groupedGap),
              _QuickTile(
                icon: Icons.handshake_outlined,
                title: 'Add Debt',
                color: (
                  background: scheme.primaryContainer,
                  foreground: scheme.onPrimaryContainer,
                ),
                borderRadius: AppShapes.groupedCornerRadius(3, 4),
                onTap: () => Navigator.pop(sheetContext, _QuickAction.debt),
              ),
            ],
          ),
        );
      },
    );

    if (!mounted || action == null) return;

    if (action == _QuickAction.debt) {
      await Navigator.push<void>(
        context,
        MaterialPageRoute(
          builder: (_) => const DebtScreen(openAddOnStart: true),
        ),
      );
      return;
    }

    if (action == _QuickAction.savings) {
      final changed = await showSavingsTransferSheet(context, deposit: true);

      if (!mounted || changed != true) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Money moved to savings.')));
      return;
    }

    final type = action == _QuickAction.cashIn ? 'income' : 'expense';
    final transactions = context.read<TransactionProvider>();
    final initialDate = transactions.isCurrentMonthSelected
        ? DateTime.now()
        : DateTime(
            transactions.selectedMonth.year,
            transactions.selectedMonth.month,
            1,
            12,
            0,
          );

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

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.overlayStyleFor(brightness),
      child: PopScope(
        canPop: _currentIndex == 0,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop || _currentIndex == 0) return;
          HapticFeedback.selectionClick();
          _selectTab(0);
        },
        child: Scaffold(
          extendBody: true,
          body: AppBackdropBackground(
            child: SafeArea(
              top: false,
              bottom: false,
              child: PageView(
                controller: _pageController,
                physics: const PageScrollPhysics(),
                onPageChanged: (index) {
                  if (_isAnimatingToPage || index == _currentIndex) return;
                  HapticFeedback.selectionClick();
                  setState(() => _currentIndex = index);
                },
                children: _screens,
              ),
            ),
          ),
          floatingActionButton: AnimatedSwitcher(
            duration: AppMotion.quick,
            switchInCurve: AppMotion.standardCurve,
            switchOutCurve: AppMotion.standardCurve,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: ScaleTransition(scale: animation, child: child),
            ),
            child: _currentIndex == 0
                ? FloatingActionButton.extended(
                    key: const ValueKey('home-add-fab'),
                    onPressed: _quickAdd,
                    tooltip: 'Quick Add',
                    elevation: 0,
                    highlightElevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppShapes.fabRadius),
                    ),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text(
                      'Add',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  )
                : const SizedBox.shrink(key: ValueKey('no-fab')),
          ),
          bottomNavigationBar: FloatingNavDock(
            selectedIndex: _currentIndex,
            onSelected: _selectTab,
            items: const [
              FloatingNavDockItem(
                icon: Icons.home_outlined,
                selectedIcon: Icons.home_rounded,
                label: 'Home',
              ),
              FloatingNavDockItem(
                icon: Icons.receipt_long_outlined,
                selectedIcon: Icons.receipt_long_rounded,
                label: 'Transactions',
              ),
              FloatingNavDockItem(
                icon: Icons.insights_outlined,
                selectedIcon: Icons.insights_rounded,
                label: 'Reports',
              ),
              FloatingNavDockItem(
                icon: Icons.settings_outlined,
                selectedIcon: Icons.settings_rounded,
                label: 'Settings',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KeepAlivePage extends StatefulWidget {
  final Widget child;

  const _KeepAlivePage({required this.child});

  @override
  State<_KeepAlivePage> createState() => _KeepAlivePageState();
}

class _KeepAlivePageState extends State<_KeepAlivePage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

enum _QuickAction { cashIn, cashOut, savings, debt }

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final ({Color background, Color foreground}) color;
  final BorderRadius borderRadius;
  final VoidCallback onTap;

  const _QuickTile({
    required this.icon,
    required this.title,
    required this.color,
    required this.borderRadius,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ExpressivePressable(
      onTap: onTap,
      color: scheme.surfaceContainerLowest,
      borderRadius: borderRadius,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 58),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.background,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color.foreground, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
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
      ),
    );
  }
}
