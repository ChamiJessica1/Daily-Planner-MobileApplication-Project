import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzdata;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    tzdata.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const settings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(settings);
  }

  static Future<void> cancel(int id) async {
    await _plugin.cancel(id);
  }

  static Future<void> scheduleTaskReminder(
    int id,
    String title,
    String description,
    String date, // yyyy-MM-dd
    String reminderTime, // like 2:30 PM
  ) async {
    try {
      final taskDate = DateTime.parse(date);
      final parsed = DateFormat.jm().parse(reminderTime);
      final scheduled = DateTime(
        taskDate.year,
        taskDate.month,
        taskDate.day,
        parsed.hour,
        parsed.minute,
      );

      // Prevent scheduling in the past
      if (scheduled.isBefore(DateTime.now())) return;

      const androidDetails = AndroidNotificationDetails(
        'task_channel',
        'Task Reminders',
        channelDescription: 'Notifications for scheduled task reminders',
        importance: Importance.max,
        priority: Priority.high,
      );

      const details = NotificationDetails(android: androidDetails);

      await _plugin.zonedSchedule(
        id,
        "⏰ Reminder: $title",
        description.isEmpty ? "It's time for your task!" : description,
        tz.TZDateTime.from(scheduled, tz.local),
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.dateAndTime,
      );
    } catch (_) {}
  }
}
