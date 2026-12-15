import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  static const int _waterReminderBaseId = 9000;
  static const int _maxWaterSlots = 24;
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (kIsWeb || _initialized) return;
    try {
      tz.initializeTimeZones();

      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidSettings);
      await _plugin.initialize(initSettings);

      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      _initialized = true;
    } catch (e) {
      debugPrint('Notification initialize notice: $e');
    }
  }

  static Future<void> scheduleReminder({
    required int id,
    required String title,
    required String body,
    required String time,
    required List<int> repeatDays,
  }) async {
    if (kIsWeb) return;
    await initialize();
    final parts = time.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);

    final now = DateTime.now();
    var scheduledDate = DateTime(now.year, now.month, now.day, hour, minute);
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        tz.TZDateTime.from(scheduledDate, tz.local),
        _notificationDetails(),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: repeatDays.isNotEmpty ? DateTimeComponents.time : null,
      );
    } catch (e) {
      debugPrint('scheduleReminder notice: $e');
    }
  }

  static Future<void> scheduleDailyWaterReminders({
    required List<({int hour, int minute})> slots,
    required int cupMl,
  }) async {
    if (kIsWeb) return;
    await initialize();
    await cancelWaterReminders();

    final now = DateTime.now();
    final count = slots.length > _maxWaterSlots ? _maxWaterSlots : slots.length;
    for (int i = 0; i < count; i++) {
      final slot = slots[i];
      var scheduled = DateTime(now.year, now.month, now.day, slot.hour, slot.minute);
      if (scheduled.isBefore(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }
      final timeLabel =
          '${slot.hour.toString().padLeft(2, '0')}:${slot.minute.toString().padLeft(2, '0')}';
      try {
        await _plugin.zonedSchedule(
          _waterReminderBaseId + i,
          '💧 Đến giờ uống nước rồi! ($timeLabel)',
          'Hãy uống 1 ly khoảng $cupMl ml để cơ thể luôn tỉnh táo và đủ nước nhé.',
          tz.TZDateTime.from(scheduled, tz.local),
          _waterNotificationDetails(),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      } catch (e) {
        debugPrint('scheduleDailyWaterReminders slot $i notice: $e');
      }
    }
  }

  static Future<void> cancelWaterReminders() async {
    if (kIsWeb) return;
    try {
      for (int i = 0; i < _maxWaterSlots; i++) {
        await _plugin.cancel(_waterReminderBaseId + i);
      }
    } catch (e) {
      debugPrint('cancelWaterReminders notice: $e');
    }
  }

  static NotificationDetails _notificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'suckhoe_channel',
        'SứcKhỏe+ Nhắc nhở',
        channelDescription: 'Thông báo nhắc nhở sức khỏe',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      ),
    );
  }

  static NotificationDetails _waterNotificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'suckhoe_water_channel',
        'Nhắc nhở uống nước',
        channelDescription: 'Thông báo nhắc uống nước định kỳ trong ngày',
        importance: Importance.max,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      ),
    );
  }

  static Future<void> cancelReminder(int id) async {
    if (kIsWeb) return;
    await _plugin.cancel(id);
  }

  static Future<void> cancelAll() async {
    if (kIsWeb) return;
    await _plugin.cancelAll();
  }

  static Future<void> showImmediateNotification({
    required String title,
    required String body,
  }) async {
    if (kIsWeb) return;
    await initialize();
    try {
      await _plugin.show(0, title, body, _waterNotificationDetails());
    } catch (e) {
      debugPrint('showImmediateNotification notice: $e');
    }
  }
}
