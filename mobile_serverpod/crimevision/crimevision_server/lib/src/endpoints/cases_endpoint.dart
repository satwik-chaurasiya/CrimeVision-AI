import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/case_access.dart';
import '../services/fusion_mapper.dart';
import '../services/python_worker_client.dart';

/// Case lifecycle management, bundle retrieval, and demo case synthesis.
class CasesEndpoint extends Endpoint {
  static const _uuid = Uuid();

  /// List forensic cases owned by the authenticated investigator (or all for admin).
  Future<List<CaseSummaryDto>> listCases(Session session) async {
    final auth = await CaseAccess.requireAuth(session);
    final isAdmin = auth.scopes.contains(Scope.admin);

    final rows = await CaseRecord.db.find(
      session,
      where: isAdmin ? null : (t) => t.ownerId.equals(auth.userIdentifier),
      orderBy: (t) => t.updatedAt.desc(),
    );

    final summaries = <CaseSummaryDto>[];
    for (final row in rows) {
      final count = await EvidenceItem.db.count(
        session,
        where: (t) => t.caseUid.equals(row.caseUid),
      );
      summaries.add(CaseSummaryDto(caseRecord: row, evidenceCount: count));
    }
    return summaries;
  }

  /// Create a new forensic investigation case bound to the authenticated caller.
  Future<CaseRecord> createCase(
    Session session,
    String title,
    String description,
  ) async {
    final auth = await CaseAccess.requireAuth(session);
    final cleanTitle =
        title.trim().isEmpty ? 'Untitled Forensic Case' : title.trim();
    if (cleanTitle.length > 200) {
      throw Exception('Case title exceeds 200 characters');
    }
    final cleanDesc = description.trim();
    if (cleanDesc.length > 2000) {
      throw Exception('Case description exceeds 2000 characters');
    }

    final now = DateTime.now().toUtc();
    final caseUid =
        'CASE-${_uuid.v4().replaceAll('-', '').substring(0, 8).toUpperCase()}';

    return CaseRecord.db.insertRow(
      session,
      CaseRecord(
        caseUid: caseUid,
        ownerId: auth.userIdentifier,
        title: cleanTitle,
        description: cleanDesc,
        status: 'created',
        fusionJson: '{}',
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  /// Delete a case and its evidence and chat records (owner or admin only).
  Future<bool> deleteCase(Session session, String caseUid) async {
    final record = await CaseAccess.authorizeCase(session, caseUid);
    await ChatMessage.db.deleteWhere(
      session,
      where: (t) => t.caseUid.equals(caseUid),
    );
    await EvidenceItem.db.deleteWhere(
      session,
      where: (t) => t.caseUid.equals(caseUid),
    );
    await CaseRecord.db.deleteRow(session, record);
    return true;
  }

  /// Fetch the full case intelligence bundle including evidence, fusion DTO, and chat history.
  Future<CaseBundleDto> getCaseBundle(Session session, String caseUid) async {
    final record = await CaseAccess.authorizeCase(session, caseUid);
    final evidence = await EvidenceItem.db.find(
      session,
      where: (t) => t.caseUid.equals(caseUid),
      orderBy: (t) => t.createdAt,
    );
    final chatHistory = await ChatMessage.db.find(
      session,
      where: (t) => t.caseUid.equals(caseUid),
      orderBy: (t) => t.id,
    );

    return CaseBundleDto(
      caseRecord: record,
      evidence: evidence,
      chatHistory: chatHistory,
      fusion: FusionMapper.fromJsonString(record.fusionJson),
    );
  }

  /// Generate a ready-to-analyze synthetic multimodal demo case via the Python AI worker.
  Future<CaseBundleDto> createDemoCase(Session session) async {
    final record = await createCase(
      session,
      'Commercial Store Armed Incident (Demo)',
      'Synthesized surveillance image, CCTV clip, and 911 witness statement for end-to-end multimodal reconstruction.',
    );

    final worker = PythonWorkerClient.forSession(session);
    final demoPayload = await worker.generateDemo(record.caseUid);
    final now = DateTime.now().toUtc();

    final mediaItems = (demoPayload['media_items'] as List? ?? []).whereType<Map>();
    for (final raw in mediaItems) {
      final evUid = raw['evidence_id']?.toString() ??
          _uuid.v4().replaceAll('-', '').substring(0, 12);
      final uniqueEvUid = '${record.caseUid.toLowerCase()}_$evUid';
      final origName = raw['original_filename']?.toString() ?? 'evidence.bin';
      final storedName = raw['stored_filename']?.toString() ?? origName;
      final mediaType = raw['media_type']?.toString() ?? 'image';
      final b64 = raw['content_base64']?.toString() ?? '';
      final bytes = base64Decode(b64);
      final storagePath = '${record.caseUid}/$uniqueEvUid-$storedName';

      await CaseAccess.storeEvidenceBytes(
        session,
        storagePath: storagePath,
        bytes: bytes,
      );

      await EvidenceItem.db.insertRow(
        session,
        EvidenceItem(
          evidenceUid: uniqueEvUid,
          caseUid: record.caseUid,
          originalFilename: origName,
          storedFilename: storedName,
          mediaType: mediaType,
          storagePath: storagePath,
          sizeBytes: bytes.length,
          analysisJson: '',
          createdAt: now,
        ),
      );
    }

    final witness = demoPayload['witness_analysis'];
    if (witness is Map<String, dynamic>) {
      final noteUid = '${record.caseUid.toLowerCase()}_witness001';
      await EvidenceItem.db.insertRow(
        session,
        EvidenceItem(
          evidenceUid: noteUid,
          caseUid: record.caseUid,
          originalFilename:
              witness['filename']?.toString() ?? 'witness_statement.txt',
          storedFilename: 'witness_statement.txt',
          mediaType: 'audio',
          storagePath: '',
          sizeBytes: jsonEncode(witness).length,
          analysisJson: jsonEncode(witness),
          createdAt: now,
        ),
      );
    }

    return getCaseBundle(session, record.caseUid);
  }
}
