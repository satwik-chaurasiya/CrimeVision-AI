import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/case_access.dart';
import '../services/python_worker_client.dart';

/// Multimodal evidence upload, listing, and authenticated media retrieval.
class EvidenceEndpoint extends Endpoint {
  static const _uuid = Uuid();
  static const _maxBytes = 50 * 1024 * 1024; // 50 MB

  /// Upload an image, video, or audio file into an authorized case.
  Future<EvidenceItem> uploadEvidence(
    Session session,
    String caseUid,
    String filename,
    ByteData bytes,
  ) async {
    final record = await CaseAccess.authorizeCase(session, caseUid);
    final cleanName = CaseAccess.sanitizeFilename(filename);
    final mediaType = CaseAccess.classifyMediaType(cleanName);
    if (mediaType == null) {
      throw Exception("Unsupported file extension for '$cleanName'");
    }
    if (bytes.lengthInBytes == 0) {
      throw Exception('Uploaded file is empty');
    }
    if (bytes.lengthInBytes > _maxBytes) {
      throw Exception('Uploaded payload exceeds 50 MB limit');
    }

    final evidenceUid = _uuid.v4().replaceAll('-', '').substring(0, 12);
    final storedName = '${evidenceUid}_$cleanName';
    final storagePath = '${record.caseUid}/$storedName';
    final raw =
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes);

    await CaseAccess.storeEvidenceBytes(
      session,
      storagePath: storagePath,
      bytes: raw,
    );

    final now = DateTime.now().toUtc();
    final item = await EvidenceItem.db.insertRow(
      session,
      EvidenceItem(
        evidenceUid: evidenceUid,
        caseUid: record.caseUid,
        originalFilename: cleanName,
        storedFilename: storedName,
        mediaType: mediaType,
        storagePath: storagePath,
        sizeBytes: raw.length,
        analysisJson: '',
        createdAt: now,
      ),
    );

    record.updatedAt = now;
    await CaseRecord.db.updateRow(session, record);
    return item;
  }

  /// List evidence items belonging to an authorized case.
  Future<List<EvidenceItem>> listEvidence(
    Session session,
    String caseUid,
  ) async {
    await CaseAccess.authorizeCase(session, caseUid);
    return EvidenceItem.db.find(
      session,
      where: (t) => t.caseUid.equals(caseUid),
      orderBy: (t) => t.createdAt,
    );
  }

  /// Fetch annotated image, keyframe, or raw stored evidence bytes securely.
  Future<ByteData?> fetchMediaBytes(
    Session session,
    String caseUid,
    String subdir,
    String filename,
  ) async {
    await CaseAccess.authorizeCase(session, caseUid);
    final safeName = CaseAccess.sanitizeFilename(filename);

    if (subdir == 'raw') {
      final item = await EvidenceItem.db.findFirstRow(
        session,
        where: (t) =>
            t.caseUid.equals(caseUid) & t.storedFilename.equals(safeName),
      );
      if (item == null || item.storagePath.isEmpty) return null;
      final bytes =
          await CaseAccess.retrieveEvidenceBytes(session, item.storagePath);
      return bytes == null ? null : ByteData.sublistView(bytes);
    }

    if (subdir != 'annotated' && subdir != 'keyframes') {
      throw Exception('Invalid media directory');
    }

    final worker = PythonWorkerClient.forSession(session);
    final resp = await worker.fetchMedia(
      caseUid: caseUid,
      subdir: subdir,
      filename: safeName,
    );
    if (resp.statusCode >= 400) {
      return null;
    }
    return ByteData.sublistView(resp.bodyBytes);
  }
}
