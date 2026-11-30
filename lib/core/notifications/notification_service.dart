import 'package:flutter/foundation.dart'
    show kIsWeb, debugPrint, debugPrintStack;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'proven_notifications',
    'Proven Notifications',
    description: 'Notifications for Proven app',
    importance: Importance.max,
  );

  // تهيئة نظام الإشعارات
  static Future<void> initialize() async {
    if (kIsWeb || _initialized) return;

    try {
      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('ic_launcher');

      const InitializationSettings settings = InitializationSettings(
        android: androidSettings,
      );

      await _notifications.initialize(settings: settings);

      final androidPlugin = _notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();

      await androidPlugin?.createNotificationChannel(_channel);

      // Android 13+ requires runtime notification permission.
      await androidPlugin?.requestNotificationsPermission();

      await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        final notification = message.notification;

        final title =
            notification?.title ??
            message.data['title']?.toString() ??
            'Proven';

        final body =
            notification?.body ??
            message.data['body']?.toString() ??
            'You have a new notification';

        showNotification(
          id:
              message.messageId?.hashCode ??
              DateTime.now().millisecondsSinceEpoch.remainder(100000),
          title: title,
          body: body,
        ).catchError((Object error) {
          debugPrint('Failed to show foreground notification: $error');
        });
      });

      _initialized = true;
    } catch (error, stackTrace) {
      debugPrint('Notification initialization failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  // عرض إشعار محلي
  static Future<void> showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    if (kIsWeb) return;

    try {
      if (!_initialized) {
        await initialize();
      }

      if (!_initialized) {
        debugPrint('Notification was not initialized; notification skipped.');
        return;
      }

      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
            'proven_notifications',
            'Proven Notifications',
            channelDescription: 'Notifications for Proven app',
            importance: Importance.max,
            priority: Priority.high,
            icon: 'ic_launcher',
          );

      const NotificationDetails details = NotificationDetails(
        android: androidDetails,
      );

      await _notifications.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: details,
      );
    } catch (error, stackTrace) {
      debugPrint('Failed to show local notification: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }
}
