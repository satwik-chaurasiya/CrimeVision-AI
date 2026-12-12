import 'dart:typed_data';

import 'package:crimevision_client/crimevision_client.dart';

import '../../domain/models/forensic_models.dart';
import '../services/forensic_api_gateway.dart';

/// Repository managing case CRUD, evidence uploads, media caching, and analysis streams.
class CaseRepository {
  CaseRepository({required this.gateway});

  final ForensicApiGateway gateway;
  final Map<String, Uint8List> _mediaCache = {};

  Future<List<ForensicCaseSummary>> fetchCases() async {
    final items = await gateway.listCases();
    return items.map(ForensicCaseSummary.fromDto).toList();
  }

  Future<ForensicCaseBundle> createCase({
    required String title,
    required String description,
  }) async {
    final created = await gateway.createCase(title, description);
    return fetchCaseBundle(created.caseUid);
  }

  Future<ForensicCaseBundle> createDemoCase() async {
    final bundle = await gateway.createDemoCase();
    return ForensicCaseBundle.fromDto(bundle);
  }

  Future<void> deleteCase(String caseUid) async {
    await gateway.deleteCase(caseUid);
    _mediaCache.removeWhere((k, _) => k.startsWith('$caseUid/'));
  }

  Future<ForensicCaseBundle> fetchCaseBundle(String caseUid) async {
    final dto = await gateway.getCaseBundle(caseUid);
    return ForensicCaseBundle.fromDto(dto);
  }

  Future<EvidenceDomainItem> uploadEvidence({
    required String caseUid,
    required String filename,
    required Uint8List bytes,
  }) async {
    final dto = await gateway.uploadEvidence(
      caseUid,
      filename,
      ByteData.sublistView(bytes),
    );
    return EvidenceDomainItem.fromDto(dto);
  }

  Stream<AnalysisProgressEvent> watchReconstruction({
    required String caseUid,
    String? witnessTranscript,
    bool force = false,
  }) {
    return gateway.watchCaseAnalysis(
      caseUid,
      witnessTranscript: witnessTranscript,
      force: force,
    );
  }

  Future<Uint8List?> fetchMediaBytes({
    required String caseUid,
    required String subdir,
    required String filename,
  }) async {
    final key = '$caseUid/$subdir/$filename';
    final cached = _mediaCache[key];
    if (cached != null) return cached;

    final bytes = await gateway.fetchMediaBytes(caseUid, subdir, filename);
    if (bytes != null) {
      _mediaCache[key] = bytes;
    }
    return bytes;
  }

  Future<List<ChatEntry>> sendChatMessage({
    required String caseUid,
    required String message,
    String mode = 'all',
  }) async {
    final reply = await gateway.sendChatMessage(caseUid, message, mode: mode);
    return reply.history
        .map(
          (m) => ChatEntry(
            role: m.role,
            content: m.content,
            citations: m.citations,
            createdAt: m.createdAt,
          ),
        )
        .toList();
  }

  Future<void> clearChat(String caseUid) async {
    await gateway.clearChatHistory(caseUid);
  }

  Future<Uint8List> exportPdfReport(String caseUid) {
    return gateway.generatePdfReport(caseUid);
  }
}
