import 'dart:async';
import 'package:flutter/material.dart';

class GlobalNotificationData {
  final String title;
  final String body;
  final Map<String, dynamic> data;

  GlobalNotificationData({
    required this.title,
    required this.body,
    this.data = const {},
  });
}

class GlobalNotificationOverlay extends StatefulWidget {
  final Widget child;
  final void Function(GlobalNotificationData notification)? onTapNotification;

  const GlobalNotificationOverlay({
    super.key,
    required this.child,
    this.onTapNotification,
  });

  @override
  State<GlobalNotificationOverlay> createState() =>
      GlobalNotificationOverlayState();
}

class GlobalNotificationOverlayState extends State<GlobalNotificationOverlay>
    with SingleTickerProviderStateMixin {
  GlobalNotificationData? _notification;
  Timer? _timer;

  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  bool get isShowing => _notification != null;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
      reverseDuration: const Duration(milliseconds: 220),
    );

    _fadeAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _scaleAnimation = Tween<double>(
      begin: 0.9,
      end: 1,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
  }

  void showNotification(GlobalNotificationData notification) {
    _timer?.cancel();

    if (_notification != null) {
      _notification = notification;
      setState(() {});
      return;
    }

    setState(() {
      _notification = notification;
    });

    _controller.forward(from: 0);
  }

  Future<void> hideNotification() async {
    if (_notification == null) return;

    _timer?.cancel();
    await _controller.reverse();

    if (!mounted) return;

    setState(() {
      _notification = null;
    });
  }

  void _handleTap() {
    final current = _notification;
    if (current == null) return;

    widget.onTapNotification?.call(current);
    hideNotification();
  }

  Color _getAccentColor() {
    final tipo = (_notification?.data['tipo'] ?? '').toString().toLowerCase();

    switch (tipo) {
      case 'sin_talleres':
        return Colors.orange;
      case 'solicitud':
        return Colors.blue;
      case 'emergencia':
        return Colors.red;
      default:
        return Colors.black;
    }
  }

  IconData _getIcon() {
    final tipo = (_notification?.data['tipo'] ?? '').toString().toLowerCase();

    switch (tipo) {
      case 'sin_talleres':
        return Icons.info_outline_rounded;
      case 'solicitud':
        return Icons.build_circle_outlined;
      case 'emergencia':
        return Icons.warning_amber_rounded;
      default:
        return Icons.notifications_active_rounded;
    }
  }

  String _getActionLabel() {
    final tipo = (_notification?.data['tipo'] ?? '').toString().toLowerCase();

    switch (tipo) {
      case 'sin_talleres':
        return 'Ir a avisos';
      case 'solicitud':
        return 'Ver solicitud';
      case 'emergencia':
        return 'Revisar';
      default:
        return 'Aceptar';
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_notification != null)
          Positioned.fill(
            child: Material(
              color: Colors.black.withOpacity(0.45),
              child: SafeArea(
                child: Center(
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: ScaleTransition(
                      scale: _scaleAnimation,
                      child: Container(
                        width: MediaQuery.of(context).size.width * 0.86,
                        constraints: const BoxConstraints(maxWidth: 380),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.25),
                              blurRadius: 24,
                              offset: const Offset(0, 12),
                            ),
                          ],
                          border: Border.all(
                            color: _getAccentColor().withOpacity(0.16),
                            width: 1.2,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 74,
                              height: 74,
                              decoration: BoxDecoration(
                                color: _getAccentColor().withOpacity(0.10),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                _getIcon(),
                                size: 38,
                                color: _getAccentColor(),
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              _notification!.title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              _notification!.body,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.black.withOpacity(0.72),
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 22),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: hideNotification,
                                    style: OutlinedButton.styleFrom(
                                      minimumSize: const Size.fromHeight(48),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      side: BorderSide(
                                        color: Colors.black.withOpacity(0.15),
                                      ),
                                    ),
                                    child: const Text(
                                      'Cerrar',
                                      style: TextStyle(
                                        color: Colors.black87,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: _handleTap,
                                    style: ElevatedButton.styleFrom(
                                      minimumSize: const Size.fromHeight(48),
                                      backgroundColor: _getAccentColor(),
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                    child: Text(
                                      _getActionLabel(),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}