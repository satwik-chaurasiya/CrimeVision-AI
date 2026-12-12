import 'package:crimevision_client/crimevision_client.dart';
import 'package:flutter/foundation.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

/// Abstraction over Serverpod RPC calls so Repositories and ViewModels can be unit tested.
abstract class ForensicApiGateway {
  ValueListenable<bool> get isAuthenticatedListenable;
  bool get isAuthenticated;
  Future<void> signOut();

  Future<List<CaseSummaryDto>> listCases();
  Future<CaseRecord> createCase(String title, String description);
  Future<bool> deleteCase(String caseUid);
  Future<CaseBundleDto> getCaseBundle(String caseUid);
  Future<CaseBundleDto> createDemoCase();

  Future<EvidenceItem> uploadEvidence(
    String caseUid,
    String filename,
    ByteData bytes,
  );
  Future<Uint8List?> fetchMediaBytes(
    String caseUid,
    String subdir,
    String filename,
  );

  Stream<AnalysisProgressEvent> watchCaseAnalysis(
    String caseUid, {
    String? witnessTranscript,
    bool force = false,
  });

  Future<ChatReplyDto> sendChatMessage(
    String caseUid,
    String message, {
    String mode = 'all',
  });
  Future<bool> clearChatHistory(String caseUid);

  Future<Uint8List> generatePdfReport(String caseUid);
}

/// Production implementation backed by the generated Serverpod [Client].
class ServerpodForensicGateway implements ForensicApiGateway {
  ServerpodForensicGateway(this._client) {
    _authNotifier = ValueNotifier<bool>(_client.auth.isAuthenticated);
    _client.auth.authInfoListenable.addListener(_syncAuth);
  }

  final Client _client;
  late final ValueNotifier<bool> _authNotifier;

  void _syncAuth() {
    _authNotifier.value = _client.auth.isAuthenticated;
  }

  @override
  ValueListenable<bool> get isAuthenticatedListenable => _authNotifier;

  @override
  bool get isAuthenticated => _client.auth.isAuthenticated;

  @override
  Future<void> signOut() => _client.auth.signOutDevice();

  @override
  Future<List<CaseSummaryDto>> listCases() => _client.cases.listCases();

  @override
  Future<CaseRecord> createCase(String title, String description) =>
      _client.cases.createCase(title, description);

  @override
  Future<bool> deleteCase(String caseUid) => _client.cases.deleteCase(caseUid);

  @override
  Future<CaseBundleDto> getCaseBundle(String caseUid) =>
      _client.cases.getCaseBundle(caseUid);

  @override
  Future<CaseBundleDto> createDemoCase() => _client.cases.createDemoCase();

  @override
  Future<EvidenceItem> uploadEvidence(
    String caseUid,
    String filename,
    ByteData bytes,
  ) =>
      _client.evidence.uploadEvidence(caseUid, filename, bytes);

  @override
  Future<Uint8List?> fetchMediaBytes(
    String caseUid,
    String subdir,
    String filename,
  ) async {
    final data =
        await _client.evidence.fetchMediaBytes(caseUid, subdir, filename);
    if (data == null) return null;
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }

  @override
  Stream<AnalysisProgressEvent> watchCaseAnalysis(
    String caseUid, {
    String? witnessTranscript,
    bool force = false,
  }) =>
      _client.analysis.watchCaseAnalysis(
        caseUid,
        witnessTranscript: witnessTranscript,
        force: force,
      );

  @override
  Future<ChatReplyDto> sendChatMessage(
    String caseUid,
    String message, {
    String mode = 'all',
  }) =>
      _client.chat.sendMessage(caseUid, message, mode: mode);

  @override
  Future<bool> clearChatHistory(String caseUid) =>
      _client.chat.clearHistory(caseUid);

  @override
  Future<Uint8List> generatePdfReport(String caseUid) async {
    final data = await _client.report.generatePdfReport(caseUid);
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }

  void dispose() {
    _client.auth.authInfoListenable.removeListener(_syncAuth);
    _authNotifier.dispose();
  }
}
