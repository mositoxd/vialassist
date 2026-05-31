import 'package:flutter/material.dart';
import 'package:vialassist_app/shared/widgets/global_notification_overlay.dart';

class GlobalNotificationService {
  GlobalNotificationService._();
  static final GlobalNotificationService instance = GlobalNotificationService._();

  final GlobalKey<GlobalNotificationOverlayState> overlayKey =
      GlobalKey<GlobalNotificationOverlayState>();

  void show({
    required String title,
    required String body,
    Map<String, dynamic> data = const {},
  }) {
    overlayKey.currentState?.showNotification(
      GlobalNotificationData(
        title: title,
        body: body,
        data: data,
      ),
    );
  }

  void hide() {
    overlayKey.currentState?.hideNotification();
  }
}