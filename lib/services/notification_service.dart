import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../providers/settings_provider.dart';
import '../providers/transaction_provider.dart';
import '../screens/transactions/add_transaction_screen.dart';

class NotificationService {
  NotificationService._();

  static const int _dailyReminderId = 1001;
  static const String _smallIcon = 'ic_stat_reminder';
  static const String _channelId = 'cashbook_daily_reminder';
  static const String _channelName = 'Daily Expense Reminder';
  static const String _channelDescription =
      'Daily reminder to log your expenses and income in CashBook';

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;
  static DateTime? _lastReminderDate;

  /// Day on which the user last had a transaction logged "today". While it is
  /// still that day, today's system reminder is skipped.
  static DateTime? _loggedDay;
  static String? _lastScheduleKey;
  static bool _permissionChecked = false;

  static bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static bool get _loggedToday =>
      _loggedDay != null && _isSameDay(_loggedDay!, DateTime.now());

  /// Tells the scheduler whether a transaction is already logged today, then
  /// reschedules so the system reminder only fires on days with nothing logged.
  static Future<void> updateLoggedToday({
    required bool hasTransactionToday,
    required bool enabled,
    required TimeOfDay time,
  }) async {
    _loggedDay = hasTransactionToday ? DateTime.now() : null;
    await syncDailyReminder(enabled: enabled, time: time);
  }

  static Future<void> init() async {
    if (_initialized) return;
    try {
      tz_data.initializeTimeZones();
      _configureLocalTimeZone();

      const androidInit = AndroidInitializationSettings(_smallIcon);
      const initSettings = InitializationSettings(android: androidInit);
      await _plugin.initialize(initSettings);
      _initialized = true;
    } catch (error) {
      // Expected in unit tests (no platform plugins); logged so real failures
      // on a device are visible in logcat.
      debugPrint('NotificationService.init failed: $error');
    }
  }

  /// Picks the tz database location whose UTC offsets match this device for
  /// every month of the coming year, so daylight-saving zones stay correct.
  /// Falls back to a current-offset match, then leaves the default (UTC).
  static void _configureLocalTimeZone() {
    final now = DateTime.now();
    final samples = [
      for (var i = 0; i < 12; i++) DateTime(now.year, now.month + i, 15, 12),
    ];
    final nowOffsetMs = now.timeZoneOffset.inMilliseconds;
    tz.Location? offsetOnlyMatch;

    for (final location in tz.timeZoneDatabase.locations.values) {
      if (location.currentTimeZone.offset != nowOffsetMs) continue;
      offsetOnlyMatch ??= location;
      final matchesAllYear = samples.every(
        (sample) =>
            location.timeZone(sample.millisecondsSinceEpoch).offset ==
            sample.timeZoneOffset.inMilliseconds,
      );
      if (matchesAllYear) {
        tz.setLocalLocation(location);
        return;
      }
    }
    if (offsetOnlyMatch != null) tz.setLocalLocation(offsetOnlyMatch);
  }

  static Future<bool> requestPermission() async {
    try {
      await init();
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android == null) return true;
      final granted = await android.requestNotificationsPermission();
      return granted ?? true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> syncDailyReminder({
    required bool enabled,
    required TimeOfDay time,
  }) async {
    if (!enabled) {
      _lastScheduleKey = null;
      await cancelDailyReminder();
      return;
    }

    try {
      await init();
      if (!_initialized) return;

      // A reminder switched on before this version never asked for the
      // Android 13+ notification permission, so ask once per app start.
      if (!_permissionChecked) {
        _permissionChecked = true;
        await requestPermission();
      }

      final now = tz.TZDateTime.now(tz.local);
      var scheduled = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        time.hour,
        time.minute,
      );
      // Skip today when its time has passed or something is already logged.
      if (scheduled.isBefore(now) || _loggedToday) {
        scheduled = tz.TZDateTime(
          tz.local,
          now.year,
          now.month,
          now.day + 1,
          time.hour,
          time.minute,
        );
      }

      final scheduleKey = scheduled.toIso8601String();
      if (scheduleKey == _lastScheduleKey) return;

      const androidDetails = AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        icon: _smallIcon,
      );

      await _plugin.zonedSchedule(
        _dailyReminderId,
        'Daily Expense Reminder',
        'Take a quick moment to log today\'s income and expenses in CashBook.',
        scheduled,
        const NotificationDetails(android: androidDetails),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      _lastScheduleKey = scheduleKey;
    } catch (error) {
      debugPrint('NotificationService: scheduling reminder failed: $error');
    }
  }

  static Future<void> cancelDailyReminder() async {
    try {
      if (!_initialized) return;
      await _plugin.cancel(_dailyReminderId);
    } catch (_) {}
  }

  /// Reads today's transactions and keeps the system reminder in step.
  static void syncWithTransactions(BuildContext context) {
    final settings = context.read<SettingsProvider>();
    if (!settings.isLoaded || !settings.dailyReminderEnabled) return;
    final txProvider = context.read<TransactionProvider>();
    if (txProvider.isLoading) return;
    final now = DateTime.now();
    final hasToday = txProvider.transactions.any(
      (t) => _isSameDay(t.date, now),
    );
    updateLoggedToday(
      hasTransactionToday: hasToday,
      enabled: true,
      time: settings.dailyReminderTime,
    );
  }

  /// Checks if daily reminder is due and shows a friendly in-app check-in banner.
  static void checkDailyReminder(BuildContext context) {
    final settings = context.read<SettingsProvider>();
    if (!settings.dailyReminderEnabled) return;

    final now = DateTime.now();
    final reminderTime = settings.dailyReminderTime;
    final scheduledToday = DateTime(
      now.year,
      now.month,
      now.day,
      reminderTime.hour,
      reminderTime.minute,
    );

    // If current time is after reminder time
    if (now.isAfter(scheduledToday)) {
      // Check if already prompted today
      if (_lastReminderDate != null &&
          _lastReminderDate!.year == now.year &&
          _lastReminderDate!.month == now.month &&
          _lastReminderDate!.day == now.day) {
        return;
      }

      final txProvider = context.read<TransactionProvider>();
      final hasTodayTx = txProvider.transactions.any(
        (t) =>
            t.date.year == now.year &&
            t.date.month == now.month &&
            t.date.day == now.day,
      );

      // If no transactions have been logged today, prompt user
      if (!hasTodayTx) {
        _lastReminderDate = now;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              content: Row(
                children: [
                  const Icon(
                    Icons.notifications_active_rounded,
                    color: Colors.amberAccent,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Daily Expense Reminder',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          'Have you recorded today\'s expenses (${DateFormat('dd MMM').format(now)})?',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              action: SnackBarAction(
                label: 'Add Now',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AddTransactionScreen(),
                    ),
                  );
                },
              ),
            ),
          );
        });
      }
    }
  }
}
