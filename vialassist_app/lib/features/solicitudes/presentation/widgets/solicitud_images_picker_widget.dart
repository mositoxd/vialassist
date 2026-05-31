import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../utils/solicitud_file_storage_helper.dart';

class SolicitudImagesPickerWidget extends StatefulWidget {
  final ValueChanged<List<File>> onChanged;
  final int maxImages;
  final int maxSizeInBytes;

  const SolicitudImagesPickerWidget({
    super.key,
    required this.onChanged,
    this.maxImages = 5,
    this.maxSizeInBytes = 1024 * 1024, // 1 MB
  });

  @override
  State<SolicitudImagesPickerWidget> createState() =>
      _SolicitudImagesPickerWidgetState();
}

class _SolicitudImagesPickerWidgetState
    extends State<SolicitudImagesPickerWidget> {
  final ImagePicker _picker = ImagePicker();

  List<File> _images = [];
  bool _processing = false;

  Future<void> _showSourceSheet() async {
    if (_images.length >= widget.maxImages) {
      _showMessage('Solo puedes agregar hasta ${widget.maxImages} imágenes');
      return;
    }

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
                  'Agregar imágenes',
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
                    await _pickFromCamera();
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
                    await _pickFromGallery();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickFromCamera() async {
    try {
      setState(() => _processing = true);

      final XFile? picked = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 35,
        maxWidth: 1280,
      );

      if (picked == null) {
        setState(() => _processing = false);
        return;
      }

      final compressed = await _compressImage(File(picked.path));

      if (compressed == null) {
        setState(() => _processing = false);
        _showMessage('No se pudo procesar la imagen');
        return;
      }

      if (await compressed.length() > widget.maxSizeInBytes) {
        await SolicitudFileStorageHelper.safeDelete(compressed);
        setState(() => _processing = false);
        _showMessage('La imagen aún supera 1 MB. Intenta con otra.');
        return;
      }

      final persistentFile = await SolicitudFileStorageHelper.persistFile(
        compressed,
        prefix: 'img',
      );

      await SolicitudFileStorageHelper.safeDelete(compressed);

      setState(() {
        _images.add(persistentFile);
        _processing = false;
      });

      widget.onChanged(List<File>.from(_images));
    } catch (e) {
      setState(() => _processing = false);
      _showMessage('Error al abrir la cámara: $e');
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      setState(() => _processing = true);

      final remaining = widget.maxImages - _images.length;

      final List<XFile> picked = await _picker.pickMultiImage(
        imageQuality: 35,
        maxWidth: 1280,
      );

      if (picked.isEmpty) {
        setState(() => _processing = false);
        return;
      }

      final selected = picked.take(remaining).toList();
      final List<File> processed = [];

      for (final item in selected) {
        final compressed = await _compressImage(File(item.path));

        if (compressed == null) {
          continue;
        }

        final size = await compressed.length();

        if (size <= widget.maxSizeInBytes) {
          final persistentFile = await SolicitudFileStorageHelper.persistFile(
            compressed,
            prefix: 'img',
          );
          processed.add(persistentFile);
        }

        await SolicitudFileStorageHelper.safeDelete(compressed);
      }

      setState(() {
        _images.addAll(processed);
        _processing = false;
      });

      widget.onChanged(List<File>.from(_images));

      if (processed.isEmpty) {
        _showMessage('No se pudieron agregar imágenes válidas menores a 1 MB');
      } else if (picked.length > remaining) {
        _showMessage(
          'Solo se agregaron $remaining imágenes por el límite máximo',
        );
      }
    } catch (e) {
      setState(() => _processing = false);
      _showMessage('Error al abrir la galería: $e');
    }
  }

  Future<File?> _compressImage(File file) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final targetPath =
          '${tempDir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';

      final Uint8List? result = await FlutterImageCompress.compressWithFile(
        file.absolute.path,
        minWidth: 960,
        minHeight: 960,
        quality: 28,
        format: CompressFormat.jpeg,
      );

      if (result == null) return null;

      final compressedFile = File(targetPath);
      await compressedFile.writeAsBytes(result, flush: true);

      final size = await compressedFile.length();

      if (size <= widget.maxSizeInBytes) {
        return compressedFile;
      }

      final Uint8List? secondTry = await FlutterImageCompress.compressWithFile(
        file.absolute.path,
        minWidth: 800,
        minHeight: 800,
        quality: 20,
        format: CompressFormat.jpeg,
      );

      if (secondTry == null) return null;

      await compressedFile.writeAsBytes(secondTry, flush: true);
      return compressedFile;
    } catch (_) {
      return null;
    }
  }

  Future<void> _removeImage(int index) async {
    final file = _images[index];
    await SolicitudFileStorageHelper.safeDelete(file);

    setState(() {
      _images.removeAt(index);
    });

    widget.onChanged(List<File>.from(_images));
  }

  void _showPreview(File file) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: InteractiveViewer(
            child: Image.file(file, fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.black,
        content: Text(
          message,
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: _processing ? null : _showSourceSheet,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.black12),
              color: const Color(0xFFF8F9FA),
            ),
            child: Column(
              children: [
                _processing
                    ? const SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          color: Colors.black,
                          strokeWidth: 2.4,
                        ),
                      )
                    : const Icon(
                        Icons.add_photo_alternate_outlined,
                        color: Colors.black87,
                        size: 40,
                      ),
                const SizedBox(height: 8),
                Text(
                  _processing
                      ? 'Procesando imágenes...'
                      : 'Agregar imágenes',
                  style: const TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Máx. ${widget.maxImages} imágenes · menos de 1 MB c/u',
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_images.isNotEmpty) ...[
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: List.generate(_images.length, (index) {
              final file = _images[index];

              return Stack(
                children: [
                  InkWell(
                    onTap: () => _showPreview(file),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: 82,
                      height: 82,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.black12),
                        image: DecorationImage(
                          image: FileImage(file),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: InkWell(
                      onTap: () => _removeImage(index),
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(
                          color: Colors.black,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          size: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ],
    );
  }
}