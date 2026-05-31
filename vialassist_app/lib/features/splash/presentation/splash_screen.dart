import 'package:flutter/material.dart';
import 'package:vialassist_app/features/auth/data/services/auth_local_service.dart';
import 'package:vialassist_app/features/auth/presentation/screens/login_screen.dart';
import 'package:vialassist_app/shared/services/push_notification_service.dart';
import 'package:vialassist_app/shared/widgets/app_shell.dart';
import 'package:vialassist_app/shared/widgets/tecnico_app_shell.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pulseAnimation;
  late final Animation<double> _radarAnimation;
  late final Animation<double> _fadeAnimation;

  final AuthLocalService _authLocalService = AuthLocalService();

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _radarAnimation = Tween<double>(begin: 0.2, end: 1.8).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.5, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _handleNavigation();
  }

  Future<void> _handleNavigation() async {
    await Future.delayed(const Duration(seconds: 3));

    await PushNotificationService.instance.initAndGetToken();

    if (!mounted) return;

    final token = await _authLocalService.getAccessToken();
    final user = await _authLocalService.getUser();

    if (!mounted) return;

    Widget nextScreen = const LoginScreen();

    if (token != null && token.isNotEmpty && user != null) {
      if (user.hasRole('Cliente')) {
        nextScreen = const AppShell();
      } else if (user.hasRole('Tecnico')) {
        nextScreen = const TecnicoAppShell();
      } else {
        nextScreen = const LoginScreen();
      }
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => nextScreen),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildRadarCircle(double sizeMultiplier, double opacity) {
    return Container(
      width: 140 * sizeMultiplier,
      height: 140 * sizeMultiplier,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.black.withOpacity(opacity),
          width: 2,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 220,
                  height: 220,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      _buildRadarCircle(
                        _radarAnimation.value,
                        _fadeAnimation.value,
                      ),
                      _buildRadarCircle(
                        (_radarAnimation.value * 0.75).clamp(0.2, 1.8),
                        (_fadeAnimation.value * 0.7).clamp(0.0, 1.0),
                      ),
                      Transform.scale(
                        scale: _pulseAnimation.value,
                        child: Container(
                          width: 110,
                          height: 110,
                          decoration: BoxDecoration(
                            color: Colors.black,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.15),
                                blurRadius: 20,
                                spreadRadius: 3,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.local_shipping,
                            size: 50,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  'GruaNow',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Asistencia vial inmediata',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}