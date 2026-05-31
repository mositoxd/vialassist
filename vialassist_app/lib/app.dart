import 'package:flutter/material.dart';
import 'package:vialassist_app/shared/services/global_notification_service.dart';
import 'package:vialassist_app/shared/widgets/app_shell.dart';
import 'core/theme/app_theme.dart';
import 'features/splash/presentation/splash_screen.dart';
import 'shared/widgets/global_notification_overlay.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  void _handleNotificationTap(GlobalNotificationData n) {
    final tipo = (n.data['tipo'] ?? '').toString();
    final url = (n.data['url'] ?? '').toString();
    final solicitudId = n.data['solicitud_id'];

    debugPrint(
      '🔗 Tap en notificación: tipo=$tipo url=$url solicitudId=$solicitudId',
    );

    final navigator = navigatorKey.currentState;
    if (navigator == null) {
      debugPrint('❌ Navigator no disponible todavía');
      return;
    }

    navigator.pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const AppShell(initialIndex: 3),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'GruaNow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      builder: (context, child) {
        return GlobalNotificationOverlay(
          key: GlobalNotificationService.instance.overlayKey,
          onTapNotification: (notification) =>
              _handleNotificationTap(notification),
          child: child ?? const SizedBox.shrink(),
        );
      },
home: const SplashScreen());
  }
}