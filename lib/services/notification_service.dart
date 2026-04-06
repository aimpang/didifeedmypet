import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/pet.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (kIsWeb) return; // Not supported on web

    try {
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      final DarwinInitializationSettings initializationSettingsDarwin =
          DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      final InitializationSettings initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsDarwin,
      );

      await _flutterLocalNotificationsPlugin.initialize(settings: initializationSettings);
      _initialized = true;

      // On Android 13+ this permission is required; on lower versions it's a no-op.
      await _requestPlatformPermissionsIfSupported();
    } catch (e) {
      debugPrint('Error initializing notifications: $e');
    }
  }

  Future<void> _requestPlatformPermissionsIfSupported() async {
    if (kIsWeb) return;
    try {
      final androidImpl = _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      await androidImpl?.requestNotificationsPermission();

      final iosImpl = _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
      await iosImpl?.requestPermissions(alert: true, badge: true, sound: true);

      final macImpl = _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<MacOSFlutterLocalNotificationsPlugin>();
      await macImpl?.requestPermissions(alert: true, badge: true, sound: true);
    } catch (e) {
      debugPrint('Failed to request notification permissions: $e');
    }
  }

  Future<bool> showTestNotification({String? petName}) async {
    if (kIsWeb) return false;

    if (!_initialized) {
      await init();
    }
    if (!_initialized) return false;

    try {
      await _requestPlatformPermissionsIfSupported();

      final title = petName == null || petName.trim().isEmpty
          ? 'Test notification'
          : 'Test — feed $petName?';
      final body = 'If you can read this, notifications are working.';

      const androidDetails = AndroidNotificationDetails(
        'test_notifications',
        'Test Notifications',
        channelDescription: 'Used to verify local notifications work on this device.',
        importance: Importance.max,
        priority: Priority.high,
      );

      const details = NotificationDetails(
        android: androidDetails,
        iOS: DarwinNotificationDetails(),
        macOS: DarwinNotificationDetails(),
      );

      final id = DateTime.now().millisecondsSinceEpoch.remainder(1 << 31);
      await _flutterLocalNotificationsPlugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: details,
      );
      return true;
    } catch (e) {
      debugPrint('Failed to show test notification: $e');
      return false;
    }
  }

  Future<void> scheduleDailyReminder(Pet pet) async {
    if (!_initialized || pet.reminderTimes.isEmpty) return;

    for (int i = 0; i < pet.reminderTimes.length; i++) {
      final parts = pet.reminderTimes[i].split(':');
      if (parts.length != 2) continue;
      final hour = int.tryParse(parts[0]) ?? 8;
      final minute = int.tryParse(parts[1]) ?? 0;

      try {
        debugPrint('Scheduled notification ${i + 1} for ${pet.name} at $hour:$minute');

        // Actual implementation requires flutter_timezone and zonedSchedule
        /*
        final notificationId = '${pet.id}_$i'.hashCode;
        await _flutterLocalNotificationsPlugin.zonedSchedule(
          notificationId,
          'Time to feed ${pet.name}?',
          'Meal ${i + 1} of ${pet.reminderTimes.length} — tap to record.',
          _nextInstanceOfTime(hour, minute),
          const NotificationDetails(
            android: AndroidNotificationDetails('daily_feed', 'Daily Feed Reminders'),
            iOS: DarwinNotificationDetails(),
          ),
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.time,
        );
        */
      } catch (e) {
        debugPrint('Failed to schedule notification: $e');
      }
    }
  }

  Future<void> cancelReminders(Pet pet) async {
    if (!_initialized) return;
    // Cancel up to 3 (max meals) notifications for this pet
    for (int i = 0; i < 3; i++) {
      try {
        await _flutterLocalNotificationsPlugin.cancel(id: '${pet.id}_$i'.hashCode);
      } catch (e) {
        debugPrint('Failed to cancel notification: $e');
      }
    }
  }
}
