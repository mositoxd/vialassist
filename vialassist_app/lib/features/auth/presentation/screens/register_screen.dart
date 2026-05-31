import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/models/check_availability_request.dart';
import '../../data/models/register_request_model.dart';
import '../../data/services/auth_service.dart';
import 'verify_code_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = AuthService();
  final _picker = ImagePicker();

  final _nombresController = TextEditingController();
  final _apellidosController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _celularController = TextEditingController();
  final _ciController = TextEditingController();
  final _direccionController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  bool _isCheckingUsername = false;
  bool _isCheckingEmail = false;

  bool? _emailAvailable;
  bool? _usernameAvailable;
  List<String> _usernameSuggestions = [];

  File? _selectedImage;

  Timer? _usernameDebounce;
  Timer? _emailDebounce;

  @override
  void dispose() {
    _nombresController.dispose();
    _apellidosController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _celularController.dispose();
    _ciController.dispose();
    _direccionController.dispose();
    _usernameDebounce?.cancel();
    _emailDebounce?.cancel();
    super.dispose();
  }

  Future<void> _showImageSourceSheet() async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 46,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Seleccionar foto de perfil',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 14),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.black,
                    child: Icon(Icons.camera_alt, color: Colors.white),
                  ),
                  title: const Text('Tomar foto'),
                  onTap: () async {
                    Navigator.pop(context);
                    await _pickImage(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.black,
                    child: Icon(Icons.photo_library, color: Colors.white),
                  ),
                  title: const Text('Elegir de galería'),
                  onTap: () async {
                    Navigator.pop(context);
                    await _pickImage(ImageSource.gallery);
                  },
                ),
                if (_selectedImage != null)
                  ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Colors.red,
                      child: Icon(Icons.delete, color: Colors.white),
                    ),
                    title: const Text('Quitar foto'),
                    onTap: () {
                      Navigator.pop(context);
                      setState(() => _selectedImage = null);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 1200,
    );

    if (picked != null) {
      setState(() {
        _selectedImage = File(picked.path);
      });
    }
  }

  void _onUsernameChanged(String value) {
    _usernameDebounce?.cancel();

    final username = value.trim();
    if (username.isEmpty || username.length < 3) {
      setState(() {
        _usernameAvailable = null;
        _usernameSuggestions = [];
        _isCheckingUsername = false;
      });
      return;
    }

    setState(() => _isCheckingUsername = true);

    _usernameDebounce = Timer(const Duration(milliseconds: 500), () async {
      await _checkUsernameAvailability();
    });
  }

  void _onEmailChanged(String value) {
    _emailDebounce?.cancel();

    final email = value.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() {
        _emailAvailable = null;
        _isCheckingEmail = false;
      });
      return;
    }

    setState(() => _isCheckingEmail = true);

    _emailDebounce = Timer(const Duration(milliseconds: 500), () async {
      await _checkEmailAvailability();
    });
  }

  Future<void> _checkUsernameAvailability() async {
    final username = _usernameController.text.trim();
    if (username.isEmpty || username.length < 3) return;

    try {
      final result = await _service.checkAvailability(
        CheckAvailabilityRequest(
          username: username,
          email: _emailController.text.trim().isEmpty
              ? 'temp@email.com'
              : _emailController.text.trim(),
        ),
      );

      if (!mounted) return;

      setState(() {
        _usernameAvailable = result.usernameAvailable;
        _usernameSuggestions = result.usernameSuggestions;
        _isCheckingUsername = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isCheckingUsername = false;
      });
    }
  }

  Future<void> _checkEmailAvailability() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) return;

    try {
      final result = await _service.checkAvailability(
        CheckAvailabilityRequest(
          email: email,
          username: _usernameController.text.trim().isEmpty
              ? 'temp_user_123'
              : _usernameController.text.trim(),
        ),
      );

      if (!mounted) return;

      setState(() {
        _emailAvailable = result.emailAvailable;
        _isCheckingEmail = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isCheckingEmail = false;
      });
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    if (_emailAvailable == false) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El correo ya está registrado')),
      );
      return;
    }

    if (_usernameAvailable == false) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El username ya está ocupado')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _service.register(
        RegisterRequestModel(
          username: _usernameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
          confirmPassword: _confirmPasswordController.text.trim(),
          nombres: _nombresController.text.trim(),
          apellidos: _apellidosController.text.trim(),
          celular: _celularController.text.trim().isEmpty
              ? null
              : _celularController.text.trim(),
          ci: _ciController.text.trim().isEmpty
              ? null
              : _ciController.text.trim(),
          direccion: _direccionController.text.trim().isEmpty
              ? null
              : _direccionController.text.trim(),
          fotoPerfil: _selectedImage,
        ),
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => VerifyCodeScreen(
            email: _emailController.text.trim(),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al registrarse: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  InputDecoration _inputDecoration(
    String label,
    IconData icon, {
    Widget? suffixIcon,
    String? hintText,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hintText,
      prefixIcon: Icon(icon, color: Colors.black87, size: 20),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: const Color(0xFFF1F3F5),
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
      labelStyle: const TextStyle(
        color: Colors.black54,
        fontWeight: FontWeight.w500,
      ),
      hintStyle: TextStyle(
        color: Colors.grey.shade500,
      ),
    );
  }

  Widget _availabilityText({
    required bool? available,
    required bool isChecking,
    required String okText,
    required String badText,
  }) {
    if (isChecking) {
      return const Padding(
        padding: EdgeInsets.only(top: 6, left: 4),
        child: Row(
          children: [
            SizedBox(
              width: 13,
              height: 13,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 8),
            Flexible(
              child: Text(
                'Verificando...',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.black54,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (available == null) return const SizedBox(height: 19);

    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          available ? okText : badText,
          style: TextStyle(
            color: available ? Colors.green : Colors.red,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.left,
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hintText,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      validator: validator,
      onChanged: onChanged,
      maxLines: maxLines,
      decoration: _inputDecoration(
        label,
        icon,
        hintText: hintText,
        suffixIcon: suffixIcon,
      ),
    );
  }

  Widget _buildFieldWithStatus({
    required Widget field,
    required bool? available,
    required bool isChecking,
    required String okText,
    required String badText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        field,
        _availabilityText(
          available: available,
          isChecking: isChecking,
          okText: okText,
          badText: badText,
        ),
      ],
    );
  }

  Widget _buildTwoColumns({
    required Widget left,
    required Widget right,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: left),
        const SizedBox(width: 12),
        Expanded(child: right),
      ],
    );
  }

  Widget _buildSuggestions() {
    if (_usernameSuggestions.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _usernameSuggestions.map((suggestion) {
            return ActionChip(
              label: Text(suggestion),
              onPressed: () {
                _usernameController.text = suggestion;
                _onUsernameChanged(suggestion);
                setState(() {});
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    return GestureDetector(
      onTap: _showImageSourceSheet,
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: 108,
                height: 108,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black,
                  image: _selectedImage != null
                      ? DecorationImage(
                          image: FileImage(_selectedImage!),
                          fit: BoxFit.cover,
                        )
                      : null,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.10),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: _selectedImage == null
                    ? const Icon(
                        Icons.person,
                        color: Colors.white,
                        size: 42,
                      )
                    : null,
              ),
              Positioned(
                right: 2,
                bottom: 2,
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.black12),
                  ),
                  child: const Icon(
                    Icons.camera_alt,
                    size: 18,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _selectedImage == null ? 'Agregar foto de perfil' : 'Cambiar foto',
            style: const TextStyle(
              color: Colors.black54,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Crear cuenta'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                _buildAvatar(),
                const SizedBox(height: 22),

                _buildTwoColumns(
                  left: _buildField(
                    controller: _nombresController,
                    label: 'Nombres',
                    hintText: 'Tus nombres',
                    icon: Icons.person_outline,
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Requerido' : null,
                  ),
                  right: _buildField(
                    controller: _apellidosController,
                    label: 'Apellidos',
                    hintText: 'Tus apellidos',
                    icon: Icons.badge_outlined,
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Requerido' : null,
                  ),
                ),
                const SizedBox(height: 14),

                _buildTwoColumns(
                  left: _buildFieldWithStatus(
                    field: _buildField(
                      controller: _usernameController,
                      label: 'Username',
                      hintText: 'usuario',
                      icon: Icons.alternate_email,
                      onChanged: _onUsernameChanged,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Requerido';
                        if (v.contains(' ')) return 'Sin espacios';
                        if (v.trim().length < 3) return 'Min 3';
                        return null;
                      },
                    ),
                    available: _usernameAvailable,
                    isChecking: _isCheckingUsername,
                    okText: 'Username disponible',
                    badText: 'Username ocupado',
                  ),
                  right: _buildFieldWithStatus(
                    field: _buildField(
                      controller: _emailController,
                      label: 'Correo',
                      hintText: 'correo@email.com',
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      onChanged: _onEmailChanged,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Requerido';
                        if (!v.contains('@')) return 'Inválido';
                        return null;
                      },
                    ),
                    available: _emailAvailable,
                    isChecking: _isCheckingEmail,
                    okText: 'Correo disponible',
                    badText: 'Correo registrado',
                  ),
                ),

                _buildSuggestions(),
                const SizedBox(height: 14),

                _buildTwoColumns(
                  left: _buildField(
                    controller: _passwordController,
                    label: 'Contraseña',
                    hintText: '********',
                    icon: Icons.lock_outline,
                    obscureText: _obscurePassword,
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() => _obscurePassword = !_obscurePassword);
                      },
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Requerido';
                      if (v.length < 6) return 'Min 6';
                      return null;
                    },
                  ),
                  right: _buildField(
                    controller: _confirmPasswordController,
                    label: 'Confirmar',
                    hintText: '********',
                    icon: Icons.lock_reset_outlined,
                    obscureText: _obscureConfirmPassword,
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _obscureConfirmPassword =
                              !_obscureConfirmPassword;
                        });
                      },
                      icon: Icon(
                        _obscureConfirmPassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Requerido';
                      if (v != _passwordController.text) {
                        return 'No coincide';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 14),

                _buildTwoColumns(
                  left: _buildField(
                    controller: _celularController,
                    label: 'Celular',
                    hintText: '7XXXXXXXX',
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                  ),
                  right: _buildField(
                    controller: _ciController,
                    label: 'CI',
                    hintText: '1234567',
                    icon: Icons.credit_card_outlined,
                  ),
                ),
                const SizedBox(height: 14),

                _buildField(
                  controller: _direccionController,
                  label: 'Dirección',
                  hintText: 'Tu dirección',
                  icon: Icons.location_on_outlined,
                  maxLines: 2,
                ),
                const SizedBox(height: 22),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.black54,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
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
                        : const Text(
                            'Crear cuenta',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}