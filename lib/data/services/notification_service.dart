import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    tz.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Handle notification tap
        print('Notification tapped: ${response.payload}');
      },
    );
  }

  static Future<void> showTripReminder({
    required int id,
    required String tripTitle,
    required String destination,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'trip_reminder',
      'Trip Reminders',
      channelDescription: 'Reminders for upcoming trips',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      id,
      '✈️ Trip Reminder!',
      'Your trip to $destination ($tripTitle) is coming up!',
      details,
      payload: tripTitle,
    );
  }

  static Future<void> scheduleTripNotification({
    required int id,
    required String tripTitle,
    required String destination,
    required DateTime tripDate,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'trip_schedule',
      'Scheduled Trip Notifications',
      channelDescription: 'Notifications for scheduled trips',
      importance: Importance.high,
      priority: Priority.high,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );

    final scheduledDate = tz.TZDateTime.from(
      tripDate.subtract(const Duration(days: 1)),
      tz.local,
    );

    await _notifications.zonedSchedule(
      id,
      '🌍 Trip Tomorrow!',
      'Get ready! Your trip to $destination starts tomorrow.',
      scheduledDate,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: tripTitle,
    );
  }

  static Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  static Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }
}