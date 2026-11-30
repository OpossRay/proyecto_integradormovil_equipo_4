import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const initializationSettings = InitializationSettings(
      android: androidSettings,
    );

    await _notifications.initialize(settings: initializationSettings);

    // Solicitar permiso para mostrar notificaciones en Android 13 o superior.
    await _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  static Future<void> showActivitySaved(String activityTitle) async {
    const androidDetails = AndroidNotificationDetails(
      'activity_channel',
      'Registro de actividades',
      channelDescription: 'Notificaciones sobre actividades registradas',
      importance: Importance.high,
      priority: Priority.high,
    );

    const notificationDetails = NotificationDetails(android: androidDetails);

    await _notifications.show(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: 'Actividad registrada',
      body: 'Se guardó correctamente: $activityTitle',
      notificationDetails: notificationDetails,
    );
  }
}
