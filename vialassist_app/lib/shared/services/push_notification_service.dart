import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:vialassist_app/shared/services/global_notification_service.dart';

class PushNotificationService {
  PushNotificationService._();
  static final PushNotificationService instance = PushNotificationService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  String? _fcmToken;

  String? get currentToken => _fcmToken;

  Future<String?> initAndGetToken() async {
    try {
      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      print('🔔 Permiso de notificaciones: ${settings.authorizationStatus}');

      final token = await _messaging.getToken();
      _fcmToken = token;

      print('🔥 FCM TOKEN: $token');

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        final title =
            message.notification?.title?.trim().isNotEmpty == true
                ? message.notification!.title!
                : 'Nueva notificación';

        final body =
            message.notification?.body?.trim().isNotEmpty == true
                ? message.notification!.body!
                : 'Tienes una nueva actualización.';

        final data = Map<String, dynamic>.from(message.data);

        print('📲 Notificación en foreground');
        print('   title: $title');
        print('   body: $body');
        print('   data: $data');

        GlobalNotificationService.instance.show(
          title: title,
          body: body,
          data: data,
        );
      });

      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        print('🚀 Usuario abrió una notificación');
        print('   data: ${message.data}');
      });

      _messaging.onTokenRefresh.listen((newToken) {
        _fcmToken = newToken;
        print('♻️ Token FCM actualizado: $newToken');
      });

      return token;
    } catch (e) {
      print('❌ Error inicializando push: $e');
      return null;
    }
  }

  Future<RemoteMessage?> getInitialMessage() async {
    return _messaging.getInitialMessage();
  }

  String getPlatformName() {
    if (Platform.isAndroid) return 'android';
    if (Platform.isIOS) return 'ios';
    if (Platform.isMacOS) return 'macos';
    if (Platform.isWindows) return 'windows';
    if (Platform.isLinux) return 'linux';
    return 'mobile';
  }
}