import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io' show File, Directory;

/// Guarda/comparte bytes de un archivo de forma multiplataforma.
/// - Web: dispara descarga vía `share_plus` (usa Web Share API o fallback).
/// - Móvil/Desktop: guarda en el directorio de documentos y comparte.
class FileSaveService {
  const FileSaveService();

  Future<void> saveAndShare({
    required Uint8List bytes,
    required String fileName,
    String? mimeType,
  }) async {
    if (kIsWeb) {
      await Share.shareXFiles(
        <XFile>[XFile.fromData(bytes, name: fileName, mimeType: mimeType)],
      );
      return;
    }

    final Directory dir = await getApplicationDocumentsDirectory();
    final String path = '${dir.path}/$fileName';
    final File file = File(path);
    await file.writeAsBytes(bytes);

    await Share.shareXFiles(<XFile>[XFile(path, mimeType: mimeType)]);
  }
}