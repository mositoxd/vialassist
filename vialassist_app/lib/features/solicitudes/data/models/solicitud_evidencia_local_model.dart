import 'dart:io';

class SolicitudEvidenciaLocalModel {
  final File file;
  final String tipo; // imagen | audio

  SolicitudEvidenciaLocalModel({
    required this.file,
    required this.tipo,
  });
}