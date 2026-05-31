import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

import '../../utils/solicitud_file_storage_helper.dart';
import 'audio_message_player_widget.dart';

class SolicitudAudioRecorderWidget extends StatefulWidget {
  final ValueChanged<List<File>> onChanged;
  final int maxAudios;

  const SolicitudAudioRecorderWidget({
    super.key,
    required this.onChanged,
    this.maxAudios = 1,
  });

  @override
  State<SolicitudAudioRecorderWidget> createState() =>
      _SolicitudAudioRecorderWidgetState();
}

class _SolicitudAudioRecorderWidgetState
    extends State<SolicitudAudioRecorderWidget> {
  final AudioRecorder _audioRecorder = AudioRecorder();

  bool _isRecording = false;
  bool _isCheckingPermission = false;
  bool _isStopping = false;

  Timer? _timer;
  int _elapsedSeconds = 0;

  final List<File> _audios = [];
  String? _currentRecordingPath;

  @override
  void dispose() {
    _timer?.cancel();
    _audioRecorder.dispose();
    super.dispose();
  }

  Future<bool> _requestMicPermission() async {
    final micStatus = await Permission.microphone.request();

    if (!micStatus.isGranted) {
      _showError('Debes conceder permiso al micrófono');
      return false;
    }

    final hasPermission = await _audioRecorder.hasPermission();
    if (!hasPermission) {
      _showError('No se pudo obtener permiso para grabar audio');
      return false;
    }

    return true;
  }

  Future<String> _buildPersistentAudioPath() async {
    final dir = await getApplicationDocumentsDirectory();
    final audiosDir = Directory('${dir.path}/solicitudes_evidencias/audios');

    if (!await audiosDir.exists()) {
      await audiosDir.create(recursive: true);
    }

    return '${audiosDir.path}/solicitud_audio_${DateTime.now().millisecondsSinceEpoch}.m4a';
  }

  Future<void> _startRecording() async {
    if (_isRecording || _isCheckingPermission || _isStopping) return;

    try {
      setState(() {
        _isCheckingPermission = true;
      });

      final granted = await _requestMicPermission();
      if (!granted) return;

      final filePath = await _buildPersistentAudioPath();
      _currentRecordingPath = filePath;

      await _audioRecorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 64000,
          sampleRate: 22050,
        ),
        path: filePath,
      );

      _elapsedSeconds = 0;
      _startTimer();

      if (!mounted) return;
      setState(() {
        _isRecording = true;
      });
    } catch (e) {
      _showError('Error al iniciar grabación: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isCheckingPermission = false;
        });
      }
    }
  }

  Future<void> _stopRecording() async {
    if (!_isRecording || _isStopping) return;

    try {
      _isStopping = true;

      final path = await _audioRecorder.stop();
      _timer?.cancel();

      final finalPath = path ?? _currentRecordingPath;
      _currentRecordingPath = null;

      if (finalPath == null) {
        if (mounted) {
          setState(() {
            _isRecording = false;
            _isStopping = false;
          });
        }
        return;
      }

      final file = File(finalPath);

      if (!await file.exists()) {
        _showError('El archivo de audio no existe');
        if (mounted) {
          setState(() {
            _isRecording = false;
            _isStopping = false;
          });
        }
        return;
      }

      if (_elapsedSeconds <= 0) {
        await SolicitudFileStorageHelper.safeDelete(file);
        if (mounted) {
          setState(() {
            _isRecording = false;
            _isStopping = false;
            _elapsedSeconds = 0;
          });
        }
        return;
      }

      if (_audios.length >= widget.maxAudios) {
        final old = _audios.removeAt(0);
        await SolicitudFileStorageHelper.safeDelete(old);
      }

      _audios.add(file);
      widget.onChanged(List<File>.from(_audios));

      if (!mounted) return;
      setState(() {
        _isRecording = false;
        _isStopping = false;
        _elapsedSeconds = 0;
      });
    } catch (e) {
      _showError('Error al detener el audio: $e');
      if (mounted) {
        setState(() {
          _isRecording = false;
          _isStopping = false;
          _elapsedSeconds = 0;
        });
      }
    }
  }

  Future<void> _cancelRecording() async {
    try {
      _timer?.cancel();

      final isRecording = await _audioRecorder.isRecording();
      if (isRecording) {
        await _audioRecorder.stop();
      }

      if (_currentRecordingPath != null) {
        await SolicitudFileStorageHelper.safeDelete(File(_currentRecordingPath!));
      }

      _currentRecordingPath = null;

      if (!mounted) return;
      setState(() {
        _isRecording = false;
        _elapsedSeconds = 0;
      });
    } catch (_) {
      _currentRecordingPath = null;
      if (!mounted) return;
      setState(() {
        _isRecording = false;
        _elapsedSeconds = 0;
      });
    }
  }

  Future<void> _deleteAudio(int index) async {
    try {
      final file = _audios[index];
      await SolicitudFileStorageHelper.safeDelete(file);

      _audios.removeAt(index);
      widget.onChanged(List<File>.from(_audios));

      if (!mounted) return;
      setState(() {});
    } catch (e) {
      _showError('No se pudo eliminar el audio: $e');
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _elapsedSeconds++;
      });
    });
  }

  void _showError(String message) {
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

  String _formatDuration(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  Widget _buildMicButton() {
    return GestureDetector(
      onLongPressStart: (_) => _startRecording(),
      onLongPressEnd: (_) => _stopRecording(),
      onLongPressCancel: _cancelRecording,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: _isRecording ? 84 : 72,
        height: _isRecording ? 84 : 72,
        decoration: BoxDecoration(
          color: _isRecording ? Colors.redAccent : Colors.black,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: (_isRecording ? Colors.redAccent : Colors.black)
                  .withOpacity(0.22),
              blurRadius: _isRecording ? 20 : 12,
              spreadRadius: _isRecording ? 4 : 1,
            ),
          ],
        ),
        child: Icon(
          _isRecording ? Icons.graphic_eq_rounded : Icons.mic_rounded,
          color: Colors.white,
          size: 32,
        ),
      ),
    );
  }

  Widget _buildRecordedAudioItem(File file, int index) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.mic, color: Colors.black87),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Audio grabado',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => _deleteAudio(index),
                icon: const Icon(Icons.delete_outline_rounded),
                color: Colors.redAccent,
              ),
            ],
          ),
          const SizedBox(height: 8),
          AudioMessagePlayerWidget(
            audioFile: file,
            title: 'Evidencia de audio',
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.black12),
        color: const Color(0xFFF8F9FA),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.keyboard_voice_rounded,
                color: Colors.black87,
                size: 22,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Audio de evidencia',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Center(child: _buildMicButton()),
          const SizedBox(height: 14),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: _isRecording
                ? Container(
                    key: const ValueKey('recording'),
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.redAccent.withOpacity(0.2),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Grabando... ${_formatDuration(_elapsedSeconds)}',
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Mantén presionado para grabar y suelta para guardar',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.black54,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  )
                : Container(
                    key: const ValueKey('idle'),
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.black12),
                    ),
                    child: const Text(
                      'Mantén presionado el micrófono para grabar un audio corto.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.black54,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
          ),
          if (_isCheckingPermission) ...[
            const SizedBox(height: 12),
            const Row(
              children: [
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Solicitando permisos...',
                    style: TextStyle(color: Colors.black54),
                  ),
                ),
              ],
            ),
          ],
          if (_audios.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Text(
              'Audios adjuntos',
              style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            ...List.generate(_audios.length, (index) {
              return _buildRecordedAudioItem(_audios[index], index);
            }),
          ],
        ],
      ),
    );
  }
}