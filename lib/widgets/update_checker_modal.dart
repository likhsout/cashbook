import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/constants/app_info.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_motion.dart';
import '../core/theme/app_shapes.dart';
import '../services/app_update_service.dart';
import 'expressive_polygon.dart';
import 'expressive_progress.dart';
import 'expressive_sheet.dart';
import 'metric_percent_text.dart';

class UpdateCheckerModal extends StatefulWidget {
  final AppUpdateService? updateService;

  const UpdateCheckerModal({super.key, this.updateService});

  /// Displays the interactive update checker modal sheet.
  static Future<void> show(
    BuildContext context, {
    AppUpdateService? updateService,
  }) async {
    await showExpressiveModalSheet<void>(
      context: context,
      builder: (_) => UpdateCheckerModal(updateService: updateService),
    );
  }

  @override
  State<UpdateCheckerModal> createState() => _UpdateCheckerModalState();
}

class _UpdateCheckerModalState extends State<UpdateCheckerModal> {
  late final AppUpdateService _service;

  bool _isChecking = true;
  UpdateCheckResult? _result;
  DateTime? _checkedAt;

  StreamSubscription<DownloadProgress>? _downloadSub;
  DownloadProgress? _progress;
  bool _isDownloading = false;

  @override
  void initState() {
    super.initState();
    _service = widget.updateService ?? AppUpdateService();
    _runCheck();
  }

  @override
  void dispose() {
    _downloadSub?.cancel();
    super.dispose();
  }

  void _startInAppDownload(String downloadUrl) {
    HapticFeedback.selectionClick();
    setState(() {
      _isDownloading = true;
      _progress = const DownloadProgress(
        receivedBytes: 0,
        totalBytes: 0,
        progress: 0,
      );
    });

    _downloadSub?.cancel();
    _downloadSub = _service
        .downloadApkFile(url: downloadUrl)
        .listen(
          (progress) {
            if (!mounted) return;
            setState(() {
              _progress = progress;
              if (progress.isCompleted) {
                _isDownloading = false;
              }
            });
          },
          onError: (err) {
            if (!mounted) return;
            setState(() {
              _isDownloading = false;
              _progress = DownloadProgress(
                receivedBytes: 0,
                totalBytes: 0,
                progress: 0,
                isFailed: true,
                errorMessage: err.toString(),
              );
            });
          },
        );
  }

  void _cancelDownload() {
    HapticFeedback.selectionClick();
    _downloadSub?.cancel();
    setState(() {
      _isDownloading = false;
      _progress = null;
    });
  }

  Future<void> _installApk(String filePath) async {
    await HapticFeedback.selectionClick();
    final success = await AppUpdateService.installApk(filePath);
    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not trigger package installer. Opening browser download...',
          ),
        ),
      );
      final downloadUrl = _result?.downloadUrl ?? AppInfo.githubReleasesUrl;
      _openUrl(downloadUrl);
    }
  }

  Future<void> _runCheck() async {
    if (!mounted) return;
    setState(() {
      _isChecking = true;
      _result = null;
      _isDownloading = false;
      _progress = null;
    });

    final res = await _service.checkForUpdates();

    if (!mounted) return;
    setState(() {
      _isChecking = false;
      _result = res;
      _checkedAt = DateTime.now();
    });
  }

  Future<void> _openUrl(String url) async {
    await HapticFeedback.selectionClick();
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
        ).showSnackBar(const SnackBar(content: Text('Could not open link.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppShapes.sheetRadius),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 28,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 38,
            height: 4,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: scheme.onSurfaceVariant.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          AnimatedSwitcher(
            duration: AppMotion.medium,
            child: _buildStateContent(theme, scheme, isDark),
          ),
        ],
      ),
    );
  }

  Widget _buildStateContent(ThemeData theme, ColorScheme scheme, bool isDark) {
    if (_isChecking) {
      return _buildCheckingView(theme, scheme, isDark);
    }

    final result = _result;
    if (result == null || !result.isSuccess) {
      return _buildErrorView(theme, scheme, isDark, result?.errorMessage);
    }

    if (result.hasUpdate) {
      return _buildUpdateAvailableView(theme, scheme, isDark, result);
    }

    return _buildUpToDateView(theme, scheme, isDark);
  }

  // 1. Loading / Radar Animation View
  Widget _buildCheckingView(ThemeData theme, ColorScheme scheme, bool isDark) {
    return Padding(
      key: const ValueKey('checking_view'),
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          _RadarAnimationWidget(color: scheme.primary),
          const SizedBox(height: 20),
          const Text(
            'Checking GitHub for Updates...',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            'Querying GitHub releases and repository fallbacks',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: isDark ? const Color(0xFF96A19D) : const Color(0xFF6F7774),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  // 2. Up to Date View
  Widget _buildUpToDateView(ThemeData theme, ColorScheme scheme, bool isDark) {
    return Column(
      key: const ValueKey('uptodate_view'),
      children: [
        Container(
          width: 68,
          height: 68,
          decoration: BoxDecoration(
            color: AppSemanticColors.income(context).withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.check_circle_rounded,
            color: AppSemanticColors.income(context),
            size: 38,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'You\'re Up to Date!',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _checkedAt != null
              ? 'Checked at ${DateFormat('hh:mm a').format(_checkedAt!)} • Latest build of CashBook'
              : 'You are running the latest build of CashBook.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: isDark ? const Color(0xFF96A19D) : const Color(0xFF6F7774),
          ),
        ),
        const SizedBox(height: 16),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(AppShapes.standaloneRowRadius),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Installed Version',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'v${AppInfo.currentVersion} (Build ${AppInfo.currentBuildNumber})',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              Builder(
                builder: (context) {
                  final incomePill = AppSemanticColors.pillPair(
                    context,
                    AppSemanticColors.income(context),
                  );
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: incomePill.background,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Latest',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: incomePill.foreground,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        Row(
          children: [
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: () => _openUrl(AppInfo.githubReleasesUrl),
                style: FilledButton.styleFrom(
                  backgroundColor: scheme.surfaceContainerLowest,
                  foregroundColor: scheme.onSurface,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: const Icon(Icons.open_in_new_rounded, size: 18),
                label: const Text(
                  'View on GitHub',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(width: 10),
            IconButton.filledTonal(
              tooltip: 'Check Again',
              onPressed: _runCheck,
              style: IconButton.styleFrom(
                backgroundColor: scheme.primaryContainer,
                foregroundColor: scheme.onPrimaryContainer,
                padding: const EdgeInsets.all(14),
              ),
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
      ],
    );
  }

  // 3. Update Available View
  Widget _buildUpdateAvailableView(
    ThemeData theme,
    ColorScheme scheme,
    bool isDark,
    UpdateCheckResult result,
  ) {
    final apkSize = result.formattedApkSize;
    final formattedDate = result.publishedAt != null
        ? DateFormat('MMM d, yyyy').format(result.publishedAt!)
        : 'Latest Release';

    final downloadUrl = result.downloadUrl ?? AppInfo.githubReleasesUrl;
    final releaseUrl = result.htmlUrl ?? AppInfo.githubReleasesUrl;

    final isCompleted = _progress?.isCompleted == true;
    final isFailed = _progress?.isFailed == true;
    final savingsColor = AppSemanticColors.savings(context);
    final savingsPill = AppSemanticColors.pillPair(context, savingsColor);

    return Column(
      key: const ValueKey('update_available_view'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: ExpressivePolygonBadge(
            icon: isCompleted
                ? Icons.check_circle_rounded
                : _isDownloading
                ? Icons.downloading_rounded
                : Icons.system_update_rounded,
            shape: ExpressivePolygonShape.sunny,
            backgroundColor: scheme.primaryContainer,
            iconColor: scheme.onPrimaryContainer,
            size: 66,
            iconSize: 30,
          ),
        ),
        const SizedBox(height: 14),

        Text(
          isCompleted
              ? 'Download Complete!'
              : _isDownloading
              ? 'Downloading Update...'
              : 'Update Available!',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          isCompleted
              ? 'Ready to install CashBook update.'
              : _isDownloading
              ? 'Please keep the app open while downloading.'
              : 'A newer release of CashBook is available on GitHub.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: isDark ? const Color(0xFF96A19D) : const Color(0xFF6F7774),
          ),
        ),
        const SizedBox(height: 14),

        // Comparison Pill
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Column(
                  children: [
                    Text(
                      'Installed',
                      style: TextStyle(
                        fontSize: 11,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'v${AppInfo.currentVersion}+${AppInfo.currentBuildNumber}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 18,
                  color: scheme.primary,
                ),
              ),
              Flexible(
                child: Column(
                  children: [
                    Text(
                      'New Version',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: savingsColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: savingsPill.background,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        result.latestBuildNumber != null
                            ? 'v${result.latestVersion}+${result.latestBuildNumber}'
                            : 'v${result.latestVersion}',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: savingsPill.foreground,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Chips
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (apkSize != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.file_present_rounded, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      apkSize,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
            ],
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today_rounded, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    formattedDate,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // In-App Download Progress Card
        if (_isDownloading || isCompleted || isFailed) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isCompleted
                          ? 'Downloaded APK'
                          : isFailed
                          ? 'Download Failed'
                          : 'Downloading...',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (_progress != null && !_progress!.isFailed)
                      MetricPercentText(
                        '${_progress!.percentage}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: scheme.primary,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                ExpressiveProgress(
                  value: isCompleted
                      ? 1.0
                      : isFailed
                      ? 0.0
                      : _progress?.progress ?? 0.0,
                  height: 8,
                  color: isCompleted
                      ? savingsColor
                      : isFailed
                      ? scheme.error
                      : scheme.primary,
                ),
                const SizedBox(height: 8),
                if (_progress != null && !isFailed && !isCompleted)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_progress!.formattedReceived} / ${_progress!.formattedTotal}',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: isDark
                              ? const Color(0xFF96A19D)
                              : const Color(0xFF6F7774),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        _progress!.formattedSpeed,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                if (isFailed)
                  Text(
                    _progress?.errorMessage ??
                        'An error occurred during download.',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: scheme.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Release Notes (shown when not downloading)
        if (!_isDownloading &&
            result.releaseNotes != null &&
            result.releaseNotes!.trim().isNotEmpty) ...[
          Container(
            constraints: const BoxConstraints(maxHeight: 120),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(16),
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (result.releaseTitle != null &&
                      result.releaseTitle!.isNotEmpty) ...[
                    Text(
                      result.releaseTitle!,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                  Text(
                    result.releaseNotes!.trim(),
                    style: theme.textTheme.bodySmall?.copyWith(height: 1.35),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Action Buttons
        if (isCompleted && _progress?.filePath != null) ...[
          FilledButton.icon(
            onPressed: () => _installApk(_progress!.filePath!),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              backgroundColor: savingsColor,
              foregroundColor: AppColors.accessibleForeground(savingsColor),
            ),
            icon: const Icon(Icons.install_mobile_rounded, size: 20),
            label: const Text(
              'Install Update',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 8),
        ] else if (_isDownloading) ...[
          FilledButton.tonalIcon(
            onPressed: _cancelDownload,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 13),
              backgroundColor: scheme.errorContainer,
              foregroundColor: scheme.onErrorContainer,
            ),
            icon: const Icon(Icons.cancel_outlined, size: 18),
            label: const Text(
              'Cancel Download',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 8),
        ] else ...[
          FilledButton.icon(
            onPressed: () => _startInAppDownload(downloadUrl),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            icon: const Icon(Icons.download_rounded, size: 20),
            label: const Text(
              'Download APK',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 8),
        ],

        Row(
          children: [
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: () {
                  Navigator.of(context).pop();
                  _openUrl(releaseUrl);
                },
                style: FilledButton.styleFrom(
                  backgroundColor: scheme.surfaceContainerLowest,
                  foregroundColor: scheme.onSurface,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                icon: const Icon(Icons.open_in_new_rounded, size: 16),
                label: const Text(
                  'GitHub Release',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      ],
    );
  }

  // 4. Error View
  Widget _buildErrorView(
    ThemeData theme,
    ColorScheme scheme,
    bool isDark,
    String? error,
  ) {
    return Column(
      key: const ValueKey('error_view'),
      children: [
        ExpressivePolygonBadge(
          icon: Icons.cloud_off_rounded,
          shape: ExpressivePolygonShape.pentagon,
          backgroundColor: scheme.errorContainer,
          iconColor: scheme.onErrorContainer,
          size: 64,
          iconSize: 30,
        ),
        const SizedBox(height: 16),
        const Text(
          'Update Check Failed',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            error ??
                'Could not connect to GitHub. Please check your internet connection.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: 20),

        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: _runCheck,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text(
                  'Retry Check',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.tonal(
              onPressed: () => _openUrl(AppInfo.githubReleasesUrl),
              style: FilledButton.styleFrom(
                backgroundColor: scheme.surfaceContainerLowest,
                foregroundColor: scheme.onSurface,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 13,
                ),
              ),
              child: const Text('Open Releases'),
            ),
          ],
        ),
      ],
    );
  }
}

class _RadarAnimationWidget extends StatefulWidget {
  final Color color;

  const _RadarAnimationWidget({required this.color});

  @override
  State<_RadarAnimationWidget> createState() => _RadarAnimationWidgetState();
}

class _RadarAnimationWidgetState extends State<_RadarAnimationWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140,
      height: 140,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            painter: _RadarPulsePainter(
              progress: _controller.value,
              color: widget.color,
            ),
            child: Center(
              child: Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: widget.color,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.sync_rounded,
                  color: AppColors.accessibleForeground(widget.color),
                  size: 28,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Custom radar pulse animator
class _RadarPulsePainter extends CustomPainter {
  final double progress;
  final Color color;

  _RadarPulsePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = math.min(size.width, size.height) / 2;

    for (var i = 0; i < 3; i++) {
      final waveProgress = (progress + (i * 0.33)) % 1.0;
      final radius = maxRadius * waveProgress;
      final opacity = (1.0 - waveProgress).clamp(0.0, 0.6);

      final paint = Paint()
        ..color = color.withValues(alpha: opacity * 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;

      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPulsePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
