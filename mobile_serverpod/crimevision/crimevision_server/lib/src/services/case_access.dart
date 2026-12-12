import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Shared authentication, case-ownership authorization, and storage helpers.
class CaseAccess {
  static const allowedImageExtensions = {
    '.jpg',
    '.jpeg',
    '.png',
    '.bmp',
    '.webp',
    '.tiff',
  };
  static const allowedVideoExtensions = {
    '.mp4',
    '.avi',
    '.mov',
    '.mkv',
    '.webm',
  };
  static const allowedAudioExtensions = {
    '.wav',
    '.mp3',
    '.m4a',
    '.ogg',
    '.flac',
  };

  /// Return authenticated user's identifier or throw an authorization error.
  static Future<AuthenticationInfo> requireAuth(Session session) async {
    final auth = session.authenticated;
    if (auth == null) {
      throw Exception('Authentication required');
    }
    return auth;
  }

  /// Fetch a case by UID and verify the caller owns it (or holds admin scope).
  static Future<CaseRecord> authorizeCase(
    Session session,
    String caseUid,
  ) async {
    final auth = await requireAuth(session);
    final record = await CaseRecord.db.findFirstRow(
      session,
      where: (t) => t.caseUid.equals(caseUid),
    );
    if (record == null) {
      throw Exception("Case '$caseUid' not found");
    }
    final isAdmin = auth.scopes.contains(Scope.admin);
    if (!isAdmin && record.ownerId != auth.userIdentifier) {
      throw Exception('Forbidden: you do not have access to this case');
    }
    return record;
  }

  static String? classifyMediaType(String filename) {
    final lower = filename.toLowerCase();
    final dot = lower.lastIndexOf('.');
    if (dot < 0) return null;
    final ext = lower.substring(dot);
    if (allowedImageExtensions.contains(ext)) return 'image';
    if (allowedVideoExtensions.contains(ext)) return 'video';
    if (allowedAudioExtensions.contains(ext)) return 'audio';
    return null;
  }

  static String sanitizeFilename(String filename) {
    final base = filename.split(RegExp(r'[/\\]')).last.trim();
    final cleaned = base.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    return cleaned.isEmpty ? 'evidence.bin' : cleaned;
  }

  static Future<void> storeEvidenceBytes(
    Session session, {
    required String storagePath,
    required Uint8List bytes,
  }) async {
    await session.storage.storeFile(
      storageId: 'private',
      path: storagePath,
      byteData: ByteData.sublistView(bytes),
    );
  }

  static Future<Uint8List?> retrieveEvidenceBytes(
    Session session,
    String storagePath,
  ) async {
    if (storagePath.trim().isEmpty) return null;
    final data = await session.storage.retrieveFile(
      storageId: 'private',
      path: storagePath,
    );
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }
}
