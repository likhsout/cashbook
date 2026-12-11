import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_info.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shapes.dart';
import '../../services/app_update_service.dart';
import '../../widgets/expressive_polygon.dart';
import '../../widgets/expressive_pressable.dart';
import '../../widgets/section_header.dart';
import '../../widgets/update_checker_modal.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  final AppUpdateService _updateService = AppUpdateService();
  bool _isChecking = false;
  UpdateCheckResult? _updateResult;
  DateTime? _lastCheckedTime;

  @override
  void initState() {
    super.initState();
    _checkForUpdates();
  }

  Future<void> _checkForUpdates() async {
    if (_isChecking) return;

    setState(() {
      _isChecking = true;
      _updateResult = null;
    });

    await AppInfo.init();
    final result = await _updateService.checkForUpdates();

    if (!mounted) return;

    setState(() {
      _isChecking = false;
      _updateResult = result;
      _lastCheckedTime = DateTime.now();
    });
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not open $url')));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not open link.')));
      }
    }
  }

  Future<void> _shareApp() async {
    await HapticFeedback.selectionClick();
    await SharePlus.instance.share(
      ShareParams(
        text:
            'Check out CashBook - a fast, offline-first personal finance app: ${AppInfo.githubRepoUrl}',
        subject: 'CashBook App',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        title: const Text(
          'About CashBook',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Share App',
            onPressed: _shareApp,
            icon: const Icon(Icons.share_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          // Branding Hero Card
          _buildHeroCard(theme, scheme),
          const SizedBox(height: 16),

          // Update Checker Card
          _buildUpdateCheckerCard(theme, scheme),
          const SizedBox(height: 20),

          // Developer & GitHub Card
          const SectionHeader(title: 'Developer & GitHub'),
          const SizedBox(height: 10),
          _buildDeveloperCard(theme, scheme),
          const SizedBox(height: 20),

          // Changelog Timeline
          const SectionHeader(title: 'Version History & Changelog'),
          const SizedBox(height: 10),
          _buildChangelogList(theme, scheme),
          const SizedBox(height: 20),

          // Open Source & Privacy Badge
          _buildPrivacyCard(theme, scheme),
        ],
      ),
    );
  }

  Widget _buildHeroCard(ThemeData theme, ColorScheme scheme) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppShapes.heroCardRadius),
      child: Stack(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(AppShapes.heroCardRadius),
            ),
            child: Column(
              children: [
                ExpressivePolygonBadge(
                  icon: Icons.account_balance_wallet_rounded,
                  shape: ExpressivePolygonShape.sunny,
                  backgroundColor: scheme.primary,
                  iconColor: scheme.onPrimary,
                  size: 72,
                  iconSize: 34,
                ),
                const SizedBox(height: 14),
                Text(
                  AppInfo.appName,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppInfo.appTagline,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onPrimaryContainer.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    AppInfo.fullVersion,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      color: scheme.onSurface,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: ExpressiveWatermark(
                shape: ExpressivePolygonShape.sunny,
                color: scheme.onPrimaryContainer,
                watermarkSize: 124,
                offset: const Offset(20, -20),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpdateCheckerCard(ThemeData theme, ColorScheme scheme) {
    final result = _updateResult;
    final isUpdateAvailable = result != null && result.hasUpdate;
    final isSuccess = result != null && result.isSuccess;

    final statusInk = _isChecking
        ? scheme.primary
        : (isUpdateAvailable
              ? AppSemanticColors.savings(context)
              : (isSuccess
                    ? AppSemanticColors.income(context)
                    : AppSemanticColors.expense(context)));
    final statusPill = AppSemanticColors.pillPair(context, statusInk);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isUpdateAvailable
            ? scheme.primaryContainer
            : scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppShapes.standaloneRowRadius),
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
                  color: statusPill.background,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _isChecking
                      ? Icons.sync_rounded
                      : (isUpdateAvailable
                            ? Icons.system_update_rounded
                            : (isSuccess
                                  ? Icons.check_circle_outline_rounded
                                  : Icons.cloud_off_rounded)),
                  color: statusPill.foreground,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isChecking
                          ? 'Checking for updates...'
                          : (isUpdateAvailable
                                ? 'Update Available: ${result.latestVersion}'
                                : (isSuccess
                                      ? 'You\'re on the latest version'
                                      : 'Update check failed')),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isUpdateAvailable
                            ? scheme.onPrimaryContainer
                            : scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _lastCheckedTime != null
                          ? 'Checked: ${DateFormat('hh:mm a').format(_lastCheckedTime!)}'
                          : 'GitHub Releases API',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isUpdateAvailable
                            ? scheme.onPrimaryContainer.withValues(alpha: 0.8)
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (!_isChecking) ...[
                IconButton(
                  tooltip: 'Update Modal',
                  onPressed: () => UpdateCheckerModal.show(context),
                  icon: const Icon(Icons.open_in_full_rounded, size: 18),
                ),
                IconButton(
                  tooltip: 'Check Again',
                  onPressed: _checkForUpdates,
                  icon: const Icon(Icons.refresh_rounded, size: 20),
                ),
              ] else
                const Padding(
                  padding: EdgeInsets.all(8),
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2.2),
                  ),
                ),
            ],
          ),

          if (isUpdateAvailable) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                if (result.formattedApkSize != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.file_present_rounded, size: 13),
                        const SizedBox(width: 4),
                        Text(
                          result.formattedApkSize!,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                if (result.publishedAt != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.calendar_today_rounded, size: 13),
                        const SizedBox(width: 4),
                        Text(
                          DateFormat('MMM d, yyyy').format(result.publishedAt!),
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            if (result.releaseNotes != null &&
                result.releaseNotes!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (result.releaseTitle != null)
                      Text(
                        result.releaseTitle!,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    const SizedBox(height: 4),
                    Text(
                      result.releaseNotes!,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                if (result.downloadUrl != null) ...[
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _openUrl(result.downloadUrl!),
                      icon: const Icon(Icons.download_rounded, size: 18),
                      label: const Text('Download APK'),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    backgroundColor: scheme.surfaceContainerLowest,
                    foregroundColor: scheme.onSurface,
                  ),
                  onPressed: () =>
                      _openUrl(result.htmlUrl ?? AppInfo.githubReleasesUrl),
                  icon: const Icon(Icons.open_in_new_rounded, size: 16),
                  label: const Text('View Release'),
                ),
              ],
            ),
          ],

          if (!isUpdateAvailable && isSuccess) ...[
            const SizedBox(height: 10),
            Text(
              'Running v${AppInfo.currentVersion} (Build ${AppInfo.currentBuildNumber}). No new updates found on GitHub.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],

          if (!isSuccess && result?.errorMessage != null) ...[
            const SizedBox(height: 8),
            Text(
              result!.errorMessage!,
              style: TextStyle(fontSize: 12, color: scheme.error),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
              ),
              onPressed: () => _openUrl(AppInfo.githubReleasesUrl),
              icon: const Icon(Icons.open_in_new_rounded, size: 16),
              label: const Text('Visit GitHub Releases page'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDeveloperCard(ThemeData theme, ColorScheme scheme) {
    final rows = [
      (
        icon: Icons.person_outline_rounded,
        title: '${AppInfo.developerName} (@${AppInfo.githubUsername})',
        subtitle: 'Developer & Maintainer',
        url: AppInfo.githubUserUrl,
      ),
      (
        icon: Icons.code_rounded,
        title: '${AppInfo.githubUsername}/${AppInfo.githubRepoName}',
        subtitle: 'GitHub Source Code Repository',
        url: AppInfo.githubRepoUrl,
      ),
      (
        icon: Icons.bug_report_outlined,
        title: 'Issue Tracker',
        subtitle: 'Report bugs or request new features',
        url: AppInfo.githubIssuesUrl,
      ),
    ];

    return Column(
      children: List.generate(rows.length, (index) {
        final row = rows[index];
        return Padding(
          padding: EdgeInsets.only(
            bottom: index == rows.length - 1 ? 0 : AppShapes.groupedGap,
          ),
          child: ExpressivePressable(
            onTap: () => _openUrl(row.url),
            color: scheme.surfaceContainer,
            elevated: true,
            borderRadius: AppShapes.groupedCornerRadius(index, rows.length),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      row.icon,
                      size: 20,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          row.title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(row.subtitle, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.open_in_new_rounded,
                    size: 18,
                    color: scheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildChangelogList(ThemeData theme, ColorScheme scheme) {
    final entries = AppInfo.changelog;

    return Column(
      children: List.generate(entries.length, (index) {
        final entry = entries[index];
        final savingsColor = AppSemanticColors.savings(context);
        final latestPill = AppSemanticColors.pillPair(context, savingsColor);

        return Padding(
          padding: EdgeInsets.only(
            bottom: index == entries.length - 1 ? 0 : AppShapes.groupedGap,
          ),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: entry.isLatest
                  ? scheme.surfaceContainerHigh
                  : scheme.surfaceContainer,
              borderRadius: AppShapes.groupedCornerRadius(
                index,
                entries.length,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: entry.isLatest
                            ? scheme.primary
                            : scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        entry.version,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                          color: entry.isLatest
                              ? scheme.onPrimary
                              : scheme.onSurfaceVariant,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    if (entry.isLatest) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: latestPill.background,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Latest',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                            color: latestPill.foreground,
                          ),
                        ),
                      ),
                    ],
                    const Spacer(),
                    Text(
                      entry.date,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  entry.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 8),
                ...entry.highlights.map(
                  (point) => Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 6, right: 8),
                          child: Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              color: scheme.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            point,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildPrivacyCard(ThemeData theme, ColorScheme scheme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(AppShapes.standaloneRowRadius),
      ),
      child: Row(
        children: [
          ExpressivePolygonBadge(
            icon: Icons.shield_outlined,
            shape: ExpressivePolygonShape.cookie7,
            backgroundColor: scheme.secondary,
            iconColor: scheme.onSecondary,
            size: 40,
            iconSize: 20,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '100% Offline & Private',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.onSecondaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Your financial data stays exclusively on your device. Built with Flutter, Dart & SQLite.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSecondaryContainer.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
