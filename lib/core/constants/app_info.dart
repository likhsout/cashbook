import 'package:package_info_plus/package_info_plus.dart';

class ChangelogEntry {
  final String version;
  final String title;
  final String date;
  final bool isLatest;
  final List<String> highlights;

  const ChangelogEntry({
    required this.version,
    required this.title,
    required this.date,
    this.isLatest = false,
    required this.highlights,
  });
}

class AppInfo {
  static const String appName = 'CashBook';
  static const String appTagline =
      'Fast, offline-first personal finance management';

  // Dynamic version state initialized from PackageInfo
  static String _version = '2.2.2';
  static int _buildNumber = 104;
  static bool _initialized = false;

  static String get currentVersion => _version;
  static int get currentBuildNumber => _buildNumber;
  static String get fullVersion => 'v$_version (Build $_buildNumber)';

  /// Reads version and build number directly from native platform / APK manifest.
  static Future<void> init() async {
    if (_initialized) return;
    try {
      final info = await PackageInfo.fromPlatform();
      if (info.version.isNotEmpty && info.version != '0.0.0') {
        _version = info.version;
      }
      final build = int.tryParse(info.buildNumber);
      if (build != null && build > 0) {
        _buildNumber = build;
      }
      _initialized = true;
    } catch (_) {}
  }

  // Developer & Repository Info
  static const String developerName = 'Likhon';
  static const String githubUsername = 'likhsout';
  static const String githubRepoName = 'cashbook';
  static const String githubUserUrl = 'https://github.com/likhsout';
  static const String githubRepoUrl = 'https://github.com/likhsout/cashbook';
  static const String githubReleasesUrl =
      'https://github.com/likhsout/cashbook/releases';
  static const String githubLatestReleaseApi =
      'https://api.github.com/repos/likhsout/cashbook/releases/latest';
  static const String githubIssuesUrl =
      'https://github.com/likhsout/cashbook/issues';

  // Changelog History
  static const List<ChangelogEntry> changelog = [
    ChangelogEntry(
      version: 'v2.2.2',
      title: 'v2.2.2: Savings From and To Main Balance',
      date: 'December 2026',
      isLatest: true,
      highlights: [
        'Add to Savings now asks where the money comes from: Main Balance or another source.',
        'Withdraw now asks where the money goes: back to Main Balance or spent elsewhere.',
        'Choosing Main Balance records the matching entry in your main ledger, and editing or deleting the savings entry keeps both in step.',
      ],
    ),
    ChangelogEntry(
      version: 'v2.2.1',
      title: 'v2.2.1: Daily Reminder Notification Fix',
      date: 'December 2026',
      isLatest: false,
      highlights: [
        'Fixed the Daily Expense Reminder so it arrives as a real phone notification in release builds.',
        'The app now asks for notification permission when a reminder is already switched on.',
        'Added a proper bell icon for the reminder in the status bar.',
      ],
    ),
    ChangelogEntry(
      version: 'v2.2.0',
      title: 'v2.2.0: Material 3 Expressive Redesign & Outfit Typography',
      date: 'December 2026',
      isLatest: false,
      highlights: [
        'Adopted Material 3 Expressive surface layering across Home, Transactions, Reports, Debt, Savings, Settings, and sheets, with white cards lifted off a soft tinted background by gentle shadows.',
        'Applied global static Outfit font family (weights 100–900) with tabular numerals and lifted percentage readouts.',
        'Added calibrated 6-step tonal surface ladder, Dynamic Color normalization, Elevated Slate Dark & OLED True Black mode, and WCAG AA brightness-aware semantic status pills.',
        'Introduced Expressive geometric polygon badges, cached watermarks, rounded-cap Donut & capsule Bar charts, BottomSearchBar, and 36dp ExpressiveSheet modals.',
        'Daily Expense Reminder is now a real phone notification that skips days where you have already logged something.',
      ],
    ),
    ChangelogEntry(
      version: 'v2.1.1',
      title: 'v2.1.1: In-App Updater Fallback & Version Parsing Fix',
      date: 'December 2026',
      isLatest: false,
      highlights: [
        'Fixed the in-app updater Atom feed fallback so it reads the exact release tag instead of the release title when GitHub API is rate-limited.',
        'Added case-insensitive (Build N) version parsing so direct APK download links resolve cleanly.',
      ],
    ),
    ChangelogEntry(
      version: 'v2.1.0',
      title: 'v2.1.0: Gradient UI, Floating Dock & Smooth Tab Swiping',
      date: 'December 2026',
      isLatest: false,
      highlights: [
        'Added selectable atmospheric gradient backgrounds (Plain, Mist, Sky Mist, Lavender, Ocean Dusk) with light and dark modes.',
        'Replaced the bottom bar with a floating pill navigation dock, smooth horizontal swipe between tabs, and an animated + Add pill.',
        'Updated Settings → Appearance with 3 mode pills, Dynamic Color toggle, 9 color swatches, and background previews, plus Savings/Debts/Recurring shortcut tiles.',
        'Updated icons with scalloped badges, View-all section headers, scrolling header subtitles, and clearer + action buttons on Transactions and Debt.',
        'Added a Clear All action on the Debt screen to delete all debt entries safely in one step.',
      ],
    ),
    ChangelogEntry(
      version: 'v2.0.1',
      title: 'v2.0.1: Repository Migration & In-App Updater Fix',
      date: 'November 2026',
      isLatest: false,
      highlights: [
        'Updated repository and in-app update source to github.com/likhsout/cashbook.',
        'Includes all v2.0.0 improvements: Google sign-in fix, AES-256-GCM backups, debt-payment restore remapping, and CSV import fixes.',
      ],
    ),
    ChangelogEntry(
      version: 'v2.0.0',
      title: 'v2.0.0 Milestone: Google Auth, Safer Backups & Data Integrity',
      date: 'November 2026',
      isLatest: false,
      highlights: [
        'Google sign-in for Drive backup works again, with a clearer message if the setup is ever wrong.',
        'Auto-backup no longer replaces an existing cloud backup from a new install; it pauses until you choose Restore Cloud or Backup Now.',
        'Restoring a backup keeps debt payments linked to the right cash and savings entries.',
        'Backups now include recurring templates, and leave app lock and Google account settings on the device.',
        'CSV import works again, rejects impossible dates and keeps the first row of files without a header.',
        'Password-protected backups use stronger AES-256-GCM encryption. Older encrypted backups still open.',
        'Savings can be added to without being limited by the main cash balance.',
        'Recurring entries set for day 29-31 now fall on the last day of shorter months.',
        'Turning off App Lock asks for authentication, and amounts line up with fixed-width digits.',
      ],
    ),
    ChangelogEntry(
      version: 'v1.8.2',
      title: 'In-App Downloads, Update Frequency & CI/CD',
      date: 'September 2026',
      highlights: [
        'Live streaming APK download progress bar with speed (MB/s) and percentage.',
        'Direct native APK installer prompt on download completion.',
        'Configurable background update check frequency (Startup, Daily, Weekly, Manual) in Settings.',
        'Automated GitHub Actions CI/CD release workflow on tag push.',
      ],
    ),
    ChangelogEntry(
      version: 'v1.8.1',
      title: 'OTA Update Verification & Fixes',
      date: 'September 2026',
      highlights: [
        'Enhanced in-app update checker verification against live GitHub releases.',
        'Refined direct APK download link handling and notification triggers.',
        'Optimized build pipeline and release version packaging.',
      ],
    ),
    ChangelogEntry(
      version: 'v1.8.0',
      title: 'In-App GitHub Release Update System',
      date: 'September 2026',
      highlights: [
        'Automatic startup update checker with glassmorphic dialog notification.',
        'Interactive in-app update checker modal in Settings with animated radar scanner.',
        'Resilient two-tier fallback: GitHub REST API + Atom feed & raw repo rate-limit bypass.',
        'Direct 1-tap APK downloads with URL-encoded release tag links.',
      ],
    ),
    ChangelogEntry(
      version: 'v1.7.9',
      title: 'About Hub & Versioning Updates',
      date: 'September 2026',
      highlights: [
        'Integrated dynamic PackageInfo version resolution for accurate GitHub update checks.',
        'Refined About & Updates hub with rate-limit resilient Atom feed fallback.',
        'General performance improvements and code cleanup.',
      ],
    ),
    ChangelogEntry(
      version: 'v1.7.8',
      title: 'Time Display & About Hub',
      date: 'September 2026',
      highlights: [
        'Added time display alongside dates in the Home activity feed and Transactions list.',
        'Interactive Home feed: tap any transaction to view details, edit, duplicate, or delete.',
        'Dedicated About & Updates screen with GitHub profile, version history, and live release checker.',
        'Rate-limit resilient update checker with automatic GitHub Atom feed fallback.',
      ],
    ),
    ChangelogEntry(
      version: 'v1.7.4',
      title: 'Time Selection & Dedicated Rows',
      date: 'September 2026',
      highlights: [
        'Native 12-hour AM/PM time picker integrated into transaction creation & editing.',
        'Dedicated Date and Time display rows in Cash and Savings detail sheets.',
      ],
    ),
    ChangelogEntry(
      version: 'v1.7.0',
      title: 'Google Drive Cloud Sync & Security',
      date: 'September 2026',
      highlights: [
        'Automatic Google Drive cloud backup and cross-device restore.',
        'End-to-end AES-256 backup encryption with password protection.',
        'Data integrity diagnostics, conflict resolution, and automatic database health repairs.',
      ],
    ),
    ChangelogEntry(
      version: 'v1.6.0',
      title: 'Complete Debt & Loan Management',
      date: 'August 2026',
      highlights: [
        'Track money you owe vs. money owed to you with borrower/lender contacts.',
        'Partial payment recording, due date extension history, and status badges (Open, Overdue, Paid).',
      ],
    ),
    ChangelogEntry(
      version: 'v1.5.0',
      title: 'Savings & Reserve Fund Vault',
      date: 'August 2026',
      highlights: [
        'Dedicated savings transfers and balance isolation from daily operating cash.',
        'Deposit and withdrawal history with notes and instant metrics.',
      ],
    ),
    ChangelogEntry(
      version: 'v1.4.0',
      title: 'Monthly Budgets & Visual Analytics',
      date: 'August 2026',
      highlights: [
        'Category-level spending limits with progress indicators and threshold warnings.',
        'Interactive monthly cashflow bar charts and spending category donut charts.',
      ],
    ),
    ChangelogEntry(
      version: 'v1.3.0',
      title: 'Recurring Transactions & Statements',
      date: 'July 2026',
      highlights: [
        'Automate recurring income and expenses (daily, weekly, monthly, yearly).',
        'Export statement reports in both CSV and formatted PDF formats.',
      ],
    ),
    ChangelogEntry(
      version: 'v1.0.0',
      title: 'Initial Release',
      date: 'July 2026',
      highlights: [
        'Offline-first SQLite ledger with lightning fast Cash In & Cash Out recording.',
        'Custom books and monthly partitioning for organized tracking.',
        'Biometric fingerprint, face, PIN, and pattern app security lock.',
      ],
    ),
  ];
}
