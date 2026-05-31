import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vialassist_app/features/notifications/presentation/screens/pagos_cliente_screen.dart';

import '../../../../shared/services/storage_service.dart';
import '../../../auth/data/models/usuario_response_model.dart';
import '../../../auth/data/services/auth_service.dart';
import '../../../auth/presentation/screens/login_screen.dart';
import '../../../vehiculos/presentation/screens/mis_vehiculos_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _authService = AuthService();
  final StorageService _storageService = StorageService();
  final ImagePicker _picker = ImagePicker();

  final _formKey = GlobalKey<FormState>();

  final _nombresController = TextEditingController();
  final _apellidosController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _celularController = TextEditingController();
  final _ciController = TextEditingController();
  final _direccionController = TextEditingController();

  bool _isLoading = true;
  bool _isEditMode = false;
  bool _isSaving = false;
  bool _isLoggingOut = false;

  UsuarioResponseModel? _user;
  File? _selectedImage;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nombresController.dispose();
    _apellidosController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _celularController.dispose();
    _ciController.dispose();
    _direccionController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);

    try {
      final user = await _authService.getMe();

      _user = user;

      _nombresController.text = user.nombres ?? '';
      _apellidosController.text = user.apellidos ?? '';
      _usernameController.text = user.username;
      _emailController.text = user.email;
      _celularController.text = user.celular ?? '';
      _ciController.text = user.ci ?? '';
      _direccionController.text = user.direccion ?? '';

      if (mounted) {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      if (!mounted) return;

      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al cargar perfil: $e')),
      );
    }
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

  Future<void> _showImageSourceSheet() async {
    if (!_isEditMode) return;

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
                    title: const Text('Quitar foto nueva'),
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

  void _toggleEditMode() {
    setState(() {
      _isEditMode = !_isEditMode;

      if (!_isEditMode && _user != null) {
        _nombresController.text = _user!.nombres ?? '';
        _apellidosController.text = _user!.apellidos ?? '';
        _usernameController.text = _user!.username;
        _emailController.text = _user!.email;
        _celularController.text = _user!.celular ?? '';
        _ciController.text = _user!.ci ?? '';
        _direccionController.text = _user!.direccion ?? '';
        _selectedImage = null;
      }
    });
  }

  Future<void> _saveProfile() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      await Future.delayed(const Duration(milliseconds: 900));

      if (!mounted) return;

      setState(() {
        _isEditMode = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perfil actualizado correctamente')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al actualizar perfil: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _logout() async {
    setState(() => _isLoggingOut = true);

    try {
      try {
        await _authService.logout();
      } catch (_) {}

      await _storageService.clearAll();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al cerrar sesión: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoggingOut = false);
      }
    }
  }

  InputDecoration _inputDecoration(
    String label,
    IconData icon, {
    String? hintText,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hintText,
      prefixIcon: Icon(icon, color: Colors.black87, size: 20),
      filled: true,
      fillColor: _isEditMode ? const Color(0xFFF1F3F5) : const Color(0xFFE9ECEF),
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
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      labelStyle: const TextStyle(
        color: Colors.black54,
        fontWeight: FontWeight.w500,
      ),
      hintStyle: TextStyle(color: Colors.grey.shade500),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hintText,
    TextInputType? keyboardType,
    int maxLines = 1,
    bool enabled = true,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      enabled: enabled,
      validator: validator,
      decoration: _inputDecoration(
        label,
        icon,
        hintText: hintText,
      ),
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

  Widget _buildAvatar() {
    ImageProvider? imageProvider;

    if (_selectedImage != null) {
      imageProvider = FileImage(_selectedImage!);
    } else if ((_user?.fotoPerfil ?? '').isNotEmpty) {
      imageProvider = NetworkImage(_user!.fotoPerfil!);
    }

    return GestureDetector(
      onTap: _showImageSourceSheet,
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black,
                  image: imageProvider != null
                      ? DecorationImage(
                          image: imageProvider,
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
                child: imageProvider == null
                    ? const Icon(
                        Icons.person,
                        color: Colors.white,
                        size: 42,
                      )
                    : null,
              ),
              if (_isEditMode)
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
            _isEditMode ? 'Cambiar foto' : 'Foto de perfil',
            style: const TextStyle(
              color: Colors.black54,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard() {
    final fullName =
        '${_user?.nombres ?? ''} ${_user?.apellidos ?? ''}'.trim().isEmpty
            ? _user?.username ?? 'Usuario'
            : '${_user?.nombres ?? ''} ${_user?.apellidos ?? ''}'.trim();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          const Icon(Icons.verified_user, color: Colors.white, size: 30),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fullName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _user?.email ?? '',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: (_user?.emailVerificado ?? false)
                  ? Colors.green
                  : Colors.orange,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              (_user?.emailVerificado ?? false) ? 'Verificado' : 'Pendiente',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color backgroundColor = Colors.white,
    Color iconColor = Colors.black,
    Color titleColor = Colors.black,
    Color subtitleColor = Colors.black54,
    Color trailingColor = Colors.black45,
  }) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: Colors.black.withOpacity(0.06),
                child: Icon(icon, color: iconColor),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: titleColor,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: subtitleColor,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: trailingColor, size: 28),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _goToMisVehiculos() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const MisVehiculosScreen(),
      ),
    );
  }
  Future<void> _goToMisPagos() async {
  await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const ClienteTransaccionesScreen(),
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Mi perfil'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          if (!_isLoading)
            IconButton(
              onPressed: _isSaving ? null : _toggleEditMode,
              icon: Icon(_isEditMode ? Icons.close : Icons.edit_outlined),
              tooltip: _isEditMode ? 'Cancelar edición' : 'Editar perfil',
            ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Colors.black),
              )
            : RefreshIndicator(
                onRefresh: _loadProfile,
                color: Colors.black,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        _buildHeaderCard(),
                        const SizedBox(height: 22),
                        _buildAvatar(),
                        const SizedBox(height: 22),

                        _buildTwoColumns(
                          left: _buildField(
                            controller: _nombresController,
                            label: 'Nombres',
                            hintText: 'Tus nombres',
                            icon: Icons.person_outline,
                            enabled: _isEditMode,
                            validator: (v) {
                              if (!_isEditMode) return null;
                              if (v == null || v.trim().isEmpty) {
                                return 'Requerido';
                              }
                              return null;
                            },
                          ),
                          right: _buildField(
                            controller: _apellidosController,
                            label: 'Apellidos',
                            hintText: 'Tus apellidos',
                            icon: Icons.badge_outlined,
                            enabled: _isEditMode,
                            validator: (v) {
                              if (!_isEditMode) return null;
                              if (v == null || v.trim().isEmpty) {
                                return 'Requerido';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(height: 14),

                        _buildTwoColumns(
                          left: _buildField(
                            controller: _usernameController,
                            label: 'Username',
                            hintText: 'usuario',
                            icon: Icons.alternate_email,
                            enabled: false,
                          ),
                          right: _buildField(
                            controller: _emailController,
                            label: 'Correo',
                            hintText: 'correo@email.com',
                            icon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            enabled: false,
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
                            enabled: _isEditMode,
                          ),
                          right: _buildField(
                            controller: _ciController,
                            label: 'CI',
                            hintText: '1234567',
                            icon: Icons.credit_card_outlined,
                            enabled: _isEditMode,
                          ),
                        ),
                        const SizedBox(height: 14),

                        _buildField(
                          controller: _direccionController,
                          label: 'Dirección',
                          hintText: 'Tu dirección',
                          icon: Icons.location_on_outlined,
                          maxLines: 2,
                          enabled: _isEditMode,
                        ),
                        const SizedBox(height: 22),

                        _buildMenuButton(
                        icon: Icons.directions_car_outlined,
                        title: 'Mis vehículos',
                        subtitle: 'Administra los vehículos registrados en tu cuenta',
                        onTap: _goToMisVehiculos,
                      ),
                      const SizedBox(height: 14),

                      _buildMenuButton(
                        icon: Icons.payments_outlined,
                        title: 'Mis pagos',
                        subtitle: 'Consulta tus transacciones y pagos realizados',
                        onTap: _goToMisPagos,
                      ),
                      const SizedBox(height: 14),

                        _buildMenuButton(
                          icon: Icons.logout_rounded,
                          title: 'Cerrar sesión',
                          subtitle: 'Salir de tu cuenta en este dispositivo',
                          onTap: _isLoggingOut ? () {} : _logout,
                          backgroundColor: const Color(0xFFFFF1F1),
                          iconColor: Colors.red,
                          titleColor: Colors.red,
                          subtitleColor: Colors.redAccent,
                          trailingColor: Colors.redAccent,
                        ),
                        const SizedBox(height: 24),

                        if (_isEditMode)
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton(
                              onPressed: _isSaving ? null : _saveProfile,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.black,
                                foregroundColor: Colors.white,
                                disabledBackgroundColor: Colors.black54,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                elevation: 0,
                              ),
                              child: _isSaving
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2.4,
                                      ),
                                    )
                                  : const Text(
                                      'Guardar cambios',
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
      ),
    );
  }
}