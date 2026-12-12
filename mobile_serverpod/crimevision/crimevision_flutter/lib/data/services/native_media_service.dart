import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

class PickedEvidenceFile {
  const PickedEvidenceFile({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;
}

/// Cross-platform iOS & Android bridge for picking evidence media and saving PDF reports.
class NativeMediaService {
  static const _channel = MethodChannel('crimevision/native_media');

  Future<PickedEvidenceFile?> pickMediaFile() async {
    final raw = await _channel.invokeMapMethod<String, dynamic>('pickMediaFile');
    if (raw == null) return null;
    final name = raw['name']?.toString() ?? 'evidence.bin';
    final bytes = raw['bytes'];
    if (bytes is Uint8List) {
      return PickedEvidenceFile(name: name, bytes: bytes);
    }
    return null;
  }

  Future<String> savePdf({
    required String filename,
    required Uint8List bytes,
  }) async {
    try {
      final path = await _channel.invokeMethod<String>('savePdf', {
        'filename': filename,
        'bytes': bytes,
      });
      if (path != null && path.isNotEmpty) {
        return path;
      }
    } on MissingPluginException {
      // Fallback for desktop/web/unit tests where platform channel is absent.
    }
    final dir = await getApplicationDocumentsDirectory();
    final out = File('${dir.path}/$filename');
    await out.writeAsBytes(bytes, flush: true);
    return out.path;
  }
}
