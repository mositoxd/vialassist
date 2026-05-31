import 'dart:async';

import 'package:flutter/material.dart';
import 'package:vialassist_app/features/auth/data/models/login_request_model.dart';
import 'package:vialassist_app/features/auth/data/services/auth_local_service.dart';
import 'package:vialassist_app/features/auth/data/services/auth_service.dart';
import 'package:vialassist_app/features/auth/presentation/screens/register_screen.dart';
import 'package:vialassist_app/shared/services/push_notification_service.dart';
import 'package:vialassist_app/shared/widgets/app_shell.dart';
import 'package:vialassist_app/shared/widgets/tecnico_app_shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  final _authService = AuthService();
  final _authLocalService = AuthLocalService();

  bool _obscurePassword = true;
  bool _isLoading = false;

  int _failedAttempts = 0;
  bool _isBlocked = false;
  int _remainingSeconds = 0;
  Timer? _blockTimer;

  late final AnimationController _iconController;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _rotationAnimation;

  static const int _maxAttempts = 3;
  static const int _blockDurationSeconds = 180; // 3 minutos

  @override
  void initState() {
    super.initState();

    _iconController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.08,
    ).animate(
      CurvedAnimation(
        parent: _iconController,
        curve: Curves.easeInOut,
      ),
    );

    _rotationAnimation = Tween<double>(
      begin: -0.02,
      end: 0.02,
    ).animate(
      CurvedAnimation(
        parent: _iconController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    _iconController.dispose();
    _blockTimer?.cancel();
    super.dispose();
  }

  InputDecoration _inputDecoration({
    required String hintText,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      prefixIcon: Icon(icon, color: Colors.black87),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.black, width: 1.2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.red, width: 1.2),
      ),
      hintStyle: const TextStyle(
        color: Colors.black45,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  String _formatRemainingTime(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;

    if (minutes > 0) {
      return '$minutes min ${seconds.toString().padLeft(2, '0')} seg';
    }
    return '$seconds seg';
  }

  void _startBlockTimer() {
    _blockTimer?.cancel();

    setState(() {
      _isBlocked = true;
      _remainingSeconds = _blockDurationSeconds;
    });

    _blockTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_remainingSeconds <= 1) {
        timer.cancel();
        setState(() {
          _isBlocked = false;
          _remainingSeconds = 0;
          _failedAttempts = 0;
        });
      } else {
        setState(() {
          _remainingSeconds--;
        });
      }
    });
  }
Future<void> _submitLogin() async {
  FocusScope.of(context).unfocus();

  if (_isBlocked) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Demasiados intentos. Espera ${_formatRemainingTime(_remainingSeconds)}',
        ),
        backgroundColor: Colors.orange.shade700,
      ),
    );
    return;
  }

  if (!_formKey.currentState!.validate()) return;

  setState(() => _isLoading = true);

  try {
    final pushToken = PushNotificationService.instance.currentToken;
    final plataforma = PushNotificationService.instance.getPlatformName();

    print('🪪 Token que se enviará al login: $pushToken');

    final response = await _authService.login(
      LoginRequestModel(
        identifier: _identifierController.text.trim(),
        password: _passwordController.text.trim(),
        pushToken: pushToken,
        plataforma: plataforma,
        proveedor: 'fcm',
        userAgent: 'flutter-mobile',
      ),
    );

    await _authLocalService.saveSession(response);

    if (!mounted) return;

    setState(() {
      _failedAttempts = 0;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Bienvenido ${response.usuario.nombres?.isNotEmpty == true ? response.usuario.nombres : response.usuario.username}',
        ),
      ),
    );

    Widget nextScreen;

    if (response.usuario.hasRole('Cliente')) {
      nextScreen = const AppShell();
    } else if (response.usuario.hasRole('Tecnico')) {
      nextScreen = const TecnicoAppShell();
    } else {
      await _authLocalService.clearSession();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Tu cuenta no tiene un rol válido para ingresar a esta aplicación.',
          ),
          backgroundColor: Colors.red.shade600,
        ),
      );
      return;
    }

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => nextScreen,
      ),
    );
  } catch (e) {
    if (!mounted) return;

    _failedAttempts++;

    if (_failedAttempts >= _maxAttempts) {
      _startBlockTimer();
    }

    final attemptsLeft = (_maxAttempts - _failedAttempts).clamp(0, _maxAttempts);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _failedAttempts >= _maxAttempts
              ? 'Se bloqueó el acceso por 3 minutos'
              : 'Error al iniciar sesión. Intentos restantes: $attemptsLeft',
        ),
        backgroundColor: Colors.red.shade600,
      ),
    );
  } finally {
    if (mounted) setState(() => _isLoading = false);
  }
}

  Widget _buildAnimatedHeader() {
    return AnimatedBuilder(
      animation: _iconController,
      builder: (_, child) {
        return Transform.rotate(
          angle: _rotationAnimation.value,
          child: Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          ),
        );
      },
      child: Container(
        width: 108,
        height: 108,
        decoration: BoxDecoration(
          color: Colors.black,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.14),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: const Icon(
          Icons.local_shipping_rounded,
          color: Colors.white,
          size: 50,
        ),
      ),
    );
  }

  Widget _buildAuthCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF3F6),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          TextFormField(
            controller: _identifierController,
            decoration: _inputDecoration(
              hintText: 'Correo o username',
              icon: Icons.person_outline_rounded,
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Ingresa tu correo o username';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            decoration: _inputDecoration(
              hintText: 'Contraseña',
              icon: Icons.lock_outline_rounded,
              suffixIcon: IconButton(
                onPressed: () {
                  setState(() => _obscurePassword = !_obscurePassword);
                },
                icon: Icon(
                  _obscurePassword ? Icons.visibility_off : Icons.visibility,
                ),
              ),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Ingresa tu contraseña';
              }
              return null;
            },
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {},
              child: const Text(
                '¿Olvidaste tu contraseña?',
                style: TextStyle(
                  color: Color(0xFF2F80ED),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBlockInfo() {
    if (_isBlocked) {
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 14),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.red.withOpacity(0.18)),
        ),
        child: Row(
          children: [
            Icon(Icons.lock_clock_rounded, color: Colors.red.shade700),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Acceso bloqueado temporalmente. Intenta de nuevo en ${_formatRemainingTime(_remainingSeconds)}.',
                style: TextStyle(
                  color: Colors.red.shade700,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (_failedAttempts > 0) {
      final attemptsLeft = _maxAttempts - _failedAttempts;
      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Text(
          'Intentos restantes: $attemptsLeft de $_maxAttempts',
          style: TextStyle(
            color: Colors.orange.shade700,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const SizedBox(height: 18),
                    _buildAnimatedHeader(),
                    const SizedBox(height: 24),
                    Text(
                      'Iniciar sesión',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Accede con tu correo o username para continuar',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.black54,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 26),

                    _buildAuthCard(),
                    _buildBlockInfo(),

                    const SizedBox(height: 22),

                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: (_isLoading || _isBlocked) ? null : _submitLogin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.black38,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.4,
                                ),
                              )
                            : Text(
                                _isBlocked
                                    ? 'Bloqueado temporalmente'
                                    : 'Iniciar sesión',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          '¿No tienes cuenta?',
                          style: TextStyle(color: Colors.black87),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const RegisterScreen(),
                              ),
                            );
                          },
                          child: const Text(
                            'Crear cuenta',
                            style: TextStyle(
                              color: Color(0xFF2F80ED),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}