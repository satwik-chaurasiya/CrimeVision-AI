import 'dart:async';

import 'package:crimevision/data/repositories/case_repository.dart';
import 'package:crimevision/data/services/native_media_service.dart';
import 'package:crimevision/domain/models/forensic_models.dart';
import 'package:crimevision_client/crimevision_client.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// ViewModel driving the active case workspace (evidence, streaming reconstruction, chat, PDF).
class WorkspaceViewModel extends ChangeNotifier {
  WorkspaceViewModel({
    required this.repository,
    required this.mediaService,
  });

  final CaseRepository repository;
  final NativeMediaService mediaService;

  ForensicCaseBundle? _bundle;
  bool _isLoading = false;
  bool _isUploading = false;
  bool _isAnalyzing = false;
  bool _isChatBusy = false;
  bool _isExportingPdf = false;
  AnalysisProgressEvent? _progressEvent;
  String? _error;
  String? _statusMessage;

  String _timelineFilter = 'all';
  String _chatMode = 'all';
  int _activeTabIndex = 0;

  ForensicCaseBundle? get bundle => _bundle;
  bool get isLoading => _isLoading;
  bool get isUploading => _isUploading;
  bool get isAnalyzing => _isAnalyzing;
  bool get isChatBusy => _isChatBusy;
  bool get isExportingPdf => _isExportingPdf;
  AnalysisProgressEvent? get progressEvent => _progressEvent;
  String? get error => _error;
  String? get statusMessage => _statusMessage;
  String get timelineFilter => _timelineFilter;
  String get chatMode => _chatMode;
  int get activeTabIndex => _activeTabIndex;

  void setActiveTab(int index) {
    if (_activeTabIndex == index) return;
    _activeTabIndex = index;
    notifyListeners();
  }

  void setTimelineFilter(String modality) {
    _timelineFilter = modality;
    notifyListeners();
  }

  void setChatMode(String mode) {
    _chatMode = mode;
    notifyListeners();
  }

  void clearNotifications() {
    _error = null;
    _statusMessage = null;
    notifyListeners();
  }

  Future<void> loadBundle(String caseUid) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _bundle = await repository.fetchCaseBundle(caseUid);
    } catch (e) {
      _error = 'Failed to load case: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> pickAndUploadEvidence() async {
    final current = _bundle;
    if (current == null) return;

    _isUploading = true;
    _error = null;
    _statusMessage = null;
    notifyListeners();
    try {
      final picked = await mediaService.pickMediaFile();
      if (picked == null) {
        return;
      }
      await repository.uploadEvidence(
        caseUid: current.caseUid,
        filename: picked.name,
        bytes: picked.bytes,
      );
      await loadBundle(current.caseUid);
      _statusMessage = 'Uploaded ${picked.name}';
      await HapticFeedback.selectionClick();
    } catch (e) {
      _error = 'Evidence upload failed: $e';
    } finally {
      _isUploading = false;
      notifyListeners();
    }
  }

  Future<void> runReconstruction({
    String? witnessTranscript,
    bool force = false,
  }) async {
    final current = _bundle;
    if (current == null || _isAnalyzing) return;

    _isAnalyzing = true;
    _error = null;
    _statusMessage = null;
    _progressEvent = null;
    notifyListeners();

    try {
      await for (final event in repository.watchReconstruction(
        caseUid: current.caseUid,
        witnessTranscript: witnessTranscript,
        force: force,
      )) {
        _progressEvent = event;
        notifyListeners();
        if (event.stage == 'error') {
          _error = event.message;
        }
      }
      await loadBundle(current.caseUid);
      if (_error == null) {
        _statusMessage = 'Multimodal reconstruction complete.';
        await HapticFeedback.mediumImpact();
      }
    } catch (e) {
      _error = 'Reconstruction failed: $e';
    } finally {
      _isAnalyzing = false;
      notifyListeners();
    }
  }

  Future<void> sendChatMessage(String message) async {
    final current = _bundle;
    final clean = message.trim();
    if (current == null || clean.isEmpty || _isChatBusy) return;

    _isChatBusy = true;
    _error = null;
    notifyListeners();
    try {
      final updatedHistory = await repository.sendChatMessage(
        caseUid: current.caseUid,
        message: clean,
        mode: _chatMode,
      );
      _bundle = ForensicCaseBundle(
        caseUid: current.caseUid,
        title: current.title,
        description: current.description,
        status: current.status,
        evidence: current.evidence,
        chatHistory: updatedHistory,
        fusion: current.fusion,
      );
    } catch (e) {
      _error = 'Forensic chat failed: $e';
    } finally {
      _isChatBusy = false;
      notifyListeners();
    }
  }

  Future<void> clearChat() async {
    final current = _bundle;
    if (current == null) return;
    _isChatBusy = true;
    _error = null;
    notifyListeners();
    try {
      await repository.clearChat(current.caseUid);
      _bundle = ForensicCaseBundle(
        caseUid: current.caseUid,
        title: current.title,
        description: current.description,
        status: current.status,
        evidence: current.evidence,
        chatHistory: const [],
        fusion: current.fusion,
      );
    } catch (e) {
      _error = 'Could not clear chat: $e';
    } finally {
      _isChatBusy = false;
      notifyListeners();
    }
  }

  Future<String?> exportPdfReport() async {
    final current = _bundle;
    if (current == null || _isExportingPdf) return null;

    _isExportingPdf = true;
    _error = null;
    notifyListeners();
    try {
      final bytes = await repository.exportPdfReport(current.caseUid);
      final saved = await mediaService.savePdf(
        filename: 'CrimeVision_Report_${current.caseUid}.pdf',
        bytes: bytes,
      );
      _statusMessage = 'PDF saved to $saved';
      await HapticFeedback.mediumImpact();
      return saved;
    } catch (e) {
      _error = 'PDF export failed: $e';
      return null;
    } finally {
      _isExportingPdf = false;
      notifyListeners();
    }
  }

  Future<Uint8List?> loadMediaBytes({
    required String subdir,
    required String filename,
  }) {
    final current = _bundle;
    if (current == null) return Future.value(null);
    return repository.fetchMediaBytes(
      caseUid: current.caseUid,
      subdir: subdir,
      filename: filename,
    );
  }
}
