import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_info.dart';
import '../../core/theme/app_shapes.dart';
import '../../providers/cloud_sync_provider.dart';
import '../../providers/security_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/notification_service.dart';
import '../../widgets/expressive_polygon.dart';
import '../../widgets/expressive_pressable.dart';
import '../../widgets/expressive_sheet.dart';
import '../../widgets/section_header.dart';
import '../../widgets/update_checker_modal.dart';
import '../debt/debt_screen.dart';
import '../savings/savings_screen.dart';
import '../transactions/recurring_transactions_screen.dart';
import 'about_screen.dart';
import 'appearance_screen.dart';
import 'budget_screen.dart';
import 'category_management_screen.dart';
import 'currency_screen.dart';
import 'data_management_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _setAppLock(BuildContext context, bool enabled) async {
    final security = context.read<SecurityProvider>();

    if (!enabled) {
      final disabled = await security.disableAppLock();
      if (!context.mounted || disabled) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(security.message ?? 'Could not turn off App Lock.'),
        ),
      );
      return;
    }

    final success = await security.enableAppLock();

    if (!context.mounted || success) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(security.message ?? 'Could not enable App Lock.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final security = context.watch<SecurityProvider>();
    final settings = context.watch<SettingsProvider>();
    final cloudSync = context.watch<CloudSyncProvider>();

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 76,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Settings',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 2),
            Text(
              'Manage CashBook',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 116),
        children: [
          Row(
            children: [
              Expanded(
                child: _FeatureShortcutTile(
                  icon: Icons.savings_rounded,
                  label: 'Savings',
                  shape: ExpressivePolygonShape.clover4,
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.primaryContainer,
                  foregroundColor: Theme.of(
                    context,
                  ).colorScheme.onPrimaryContainer,
                  badgeColor: Theme.of(context).colorScheme.primary,
                  badgeIconColor: Theme.of(context).colorScheme.onPrimary,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SavingsScreen()),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _FeatureShortcutTile(
                  icon: Icons.handshake_rounded,
                  label: 'Debts',
                  shape: ExpressivePolygonShape.cookie7,
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.secondaryContainer,
                  foregroundColor: Theme.of(
                    context,
                  ).colorScheme.onSecondaryContainer,
                  badgeColor: Theme.of(context).colorScheme.secondary,
                  badgeIconColor: Theme.of(context).colorScheme.onSecondary,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const DebtScreen()),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _FeatureShortcutTile(
                  icon: Icons.autorenew_rounded,
                  label: 'Recurring',
                  shape: ExpressivePolygonShape.cookie9,
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.tertiaryContainer,
                  foregroundColor: Theme.of(
                    context,
                  ).colorScheme.onTertiaryContainer,
                  badgeColor: Theme.of(context).colorScheme.tertiary,
                  badgeIconColor: Theme.of(context).colorScheme.onTertiary,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const RecurringTransactionsScreen(),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          const SectionHeader(title: 'Appearance'),
          const SizedBox(height: 10),
          _Tile(
            icon: Icons.palette_outlined,
            title: 'Appearance',
            subtitle: 'Theme mode, Dynamic Color and Theme Color',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AppearanceScreen()),
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Security'),
          const SizedBox(height: 10),
          _SettingsSwitchTile(
            icon: Icons.fingerprint_rounded,
            title: 'App Lock',
            subtitle: 'Fingerprint, face, PIN, pattern or password',
            value: security.appLockEnabled,
            onChanged: security.isAuthenticating
                ? null
                : (value) => _setAppLock(context, value),
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Reminders & Alerts'),
          const SizedBox(height: 10),
          _SettingsSwitchTile(
            icon: Icons.notifications_active_outlined,
            title: 'Daily Expense Reminder',
            subtitle: settings.dailyReminderEnabled
                ? 'Remind daily at ${settings.dailyReminderTime.format(context)}'
                : 'Get prompted if you haven\'t logged expenses today',
            value: settings.dailyReminderEnabled,
            onChanged: (val) async {
              if (val) {
                final granted = await NotificationService.requestPermission();
                if (!context.mounted) return;
                if (!granted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Notification permission is required for daily reminders.',
                      ),
                    ),
                  );
                  return;
                }
              }
              await settings.setDailyReminderEnabled(val);
            },
          ),
          if (settings.dailyReminderEnabled) ...[
            const SizedBox(height: 8),
            _Tile(
              icon: Icons.schedule_rounded,
              title: 'Reminder Time',
              subtitle: 'Tap to change time',
              trailing: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  settings.dailyReminderTime.format(context),
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              onTap: () async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime: settings.dailyReminderTime,
                );
                if (picked != null) {
                  await settings.setDailyReminderTime(picked);
                }
              },
            ),
          ],
          const SizedBox(height: 20),
          const SectionHeader(title: 'Cloud & Sync'),
          const SizedBox(height: 10),
          if (cloudSync.isSignedIn)
            _SettingsRowCard(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DataManagementScreen()),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 21,
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.primaryContainer,
                      backgroundImage:
                          cloudSync.userPhotoUrl != null &&
                              cloudSync.userPhotoUrl!.isNotEmpty
                          ? NetworkImage(cloudSync.userPhotoUrl!)
                          : null,
                      child:
                          (cloudSync.userPhotoUrl == null ||
                              cloudSync.userPhotoUrl!.isEmpty)
                          ? Text(
                              (cloudSync.userDisplayName?.isNotEmpty == true
                                      ? cloudSync.userDisplayName![0]
                                      : cloudSync.userEmail?.isNotEmpty == true
                                      ? cloudSync.userEmail![0]
                                      : 'G')
                                  .toUpperCase(),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(
                                  context,
                                ).colorScheme.onPrimaryContainer,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            cloudSync.userDisplayName ??
                                cloudSync.userEmail ??
                                'Google Account',
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            cloudSync.isSyncing
                                ? 'Syncing with Google Drive...'
                                : cloudSync.autoSyncEnabled
                                ? 'Auto-Sync enabled • Google Drive'
                                : 'Connected to Google Drive',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const _ChevronWell(),
                  ],
                ),
              ),
            )
          else
            _Tile(
              icon: Icons.cloud_sync_outlined,
              title: 'Google Cloud Sync',
              subtitle: 'Connect Google Drive for auto-backup & restore',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DataManagementScreen()),
              ),
            ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Money'),
          const SizedBox(height: 10),
          _Tile(
            icon: Icons.currency_exchange_rounded,
            title: 'Currency',
            subtitle:
                'Active: ${settings.currencyCode} (${settings.currencySymbol})',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CurrencyScreen()),
            ),
          ),
          const SizedBox(height: 8),
          _Tile(
            icon: Icons.category_outlined,
            title: 'Categories',
            subtitle: 'Income and expense categories',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const CategoryManagementScreen(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          _Tile(
            icon: Icons.autorenew_rounded,
            title: 'Recurring & Fixed',
            subtitle: 'Automate rent, bills, salary & subscriptions',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const RecurringTransactionsScreen(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          _Tile(
            icon: Icons.account_balance_wallet_outlined,
            title: 'Monthly Budgets',
            subtitle: 'Plan limits and track spending',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const BudgetScreen()),
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'About & Updates'),
          const SizedBox(height: 10),
          _Tile(
            icon: Icons.system_update_rounded,
            title: 'Check for Updates',
            subtitle: 'Verify GitHub releases & latest APK build',
            onTap: () => UpdateCheckerModal.show(context),
          ),
          const SizedBox(height: 8),
          _Tile(
            icon: Icons.update_rounded,
            title: 'Update Frequency',
            subtitle: settings.updateFrequency.title,
            onTap: () => _showUpdateFrequencyDialog(context),
          ),
          const SizedBox(height: 8),
          _Tile(
            icon: Icons.info_outline_rounded,
            title: 'About CashBook',
            subtitle: '${AppInfo.fullVersion} • Changelog & GitHub',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AboutScreen()),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showUpdateFrequencyDialog(BuildContext context) async {
    final settings = context.read<SettingsProvider>();
    final current = settings.updateFrequency;

    await showExpressiveModalSheet<void>(
      context: context,
      builder: (ctx) {
        final scheme = Theme.of(ctx).colorScheme;
        final frequencies = UpdateFrequency.values;

        return ExpressiveSheet(
          title: 'Auto Update Check Frequency',
          subtitle:
              'Choose how frequently CashBook checks GitHub for releases in the background.',
          body: Column(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(frequencies.length, (index) {
              final freq = frequencies[index];
              final selected = freq == current;

              return Padding(
                padding: EdgeInsets.only(
                  bottom: index == frequencies.length - 1
                      ? 0
                      : AppShapes.groupedGap,
                ),
                child: ExpressivePressable(
                  onTap: () {
                    settings.setUpdateFrequency(freq);
                    Navigator.pop(ctx);
                  },
                  color: selected
                      ? scheme.primaryContainer
                      : scheme.surfaceContainerLowest,
                  borderRadius: AppShapes.groupedCornerRadius(
                    index,
                    frequencies.length,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          selected
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          color: selected
                              ? scheme.onPrimaryContainer
                              : scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                freq.title,
                                style: Theme.of(ctx).textTheme.titleSmall
                                    ?.copyWith(
                                      color: selected
                                          ? scheme.onPrimaryContainer
                                          : scheme.onSurface,
                                      fontWeight: selected
                                          ? FontWeight.w800
                                          : FontWeight.w600,
                                    ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                freq.description,
                                style: Theme.of(ctx).textTheme.bodySmall
                                    ?.copyWith(
                                      color: selected
                                          ? scheme.onPrimaryContainer
                                                .withValues(alpha: 0.85)
                                          : scheme.onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}

class _SettingsRowCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;

  const _SettingsRowCard({required this.child, this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppShapes.standaloneRowRadius);

    if (onTap == null) {
      return Semantics(
        container: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: AppDepth.card(context),
          ),
          child: Material(
            color: scheme.surfaceContainer,
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: AppDepth.edgeSide(context),
            ),
            clipBehavior: Clip.antiAlias,
            child: child,
          ),
        ),
      );
    }

    return ExpressivePressable(
      onTap: onTap,
      color: scheme.surfaceContainer,
      elevated: true,
      borderRadius: radius,
      child: child,
    );
  }
}

class _ChevronWell extends StatelessWidget {
  const _ChevronWell();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.chevron_right_rounded,
        size: 18,
        color: scheme.onSurfaceVariant,
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback onTap;

  const _Tile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _SettingsRowCard(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            _SettingsIcon(icon: icon),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            trailing ?? const _ChevronWell(),
          ],
        ),
      ),
    );
  }
}

class _SettingsSwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  const _SettingsSwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return _SettingsRowCard(
      child: SwitchListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        secondary: _SettingsIcon(icon: icon),
        title: Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}

class _SettingsIcon extends StatelessWidget {
  final IconData icon;

  const _SettingsIcon({required this.icon});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 20, color: scheme.onPrimaryContainer),
    );
  }
}

class _FeatureShortcutTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final ExpressivePolygonShape shape;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color badgeColor;
  final Color badgeIconColor;
  final VoidCallback onTap;

  const _FeatureShortcutTile({
    required this.icon,
    required this.label,
    required this.shape,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.badgeColor,
    required this.badgeIconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ExpressivePressable(
      onTap: onTap,
      color: backgroundColor,
      borderRadius: BorderRadius.circular(AppShapes.featureTileRadius),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 100),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppShapes.featureTileRadius),
          child: Stack(
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: ExpressiveWatermark(
                    shape: shape,
                    color: foregroundColor,
                    watermarkSize: 66,
                    offset: const Offset(14, -14),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ExpressivePolygonBadge(
                      icon: icon,
                      shape: shape,
                      backgroundColor: badgeColor,
                      iconColor: badgeIconColor,
                      size: 38,
                      iconSize: 18,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: foregroundColor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
