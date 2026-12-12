import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/case_access.dart';
import '../services/fusion_mapper.dart';
import '../services/python_worker_client.dart';

/// Orchestrates multimodal forensic analysis and streams live progress to mobile clients.
class AnalysisEndpoint extends Endpoint {
  static const _uuid = Uuid();

  /// Run full multimodal reconstruction and return the updated case bundle.
  Future<CaseBundleDto> processCase(
    Session session,
    String caseUid, {
    String? witnessTranscript,
    bool force = false,
  }) async {
    await for (final event in _runPipeline(
      session,
      caseUid,
      witnessTranscript: witnessTranscript,
      force: force,
    )) {
      if (event.stage == 'error') {
        throw Exception(event.message);
      }
    }
    return _loadBundle(session, caseUid);
  }

  /// Stream real-time stage progress during multimodal case reconstruction.
  Stream<AnalysisProgressEvent> watchCaseAnalysis(
    Session session,
    String caseUid, {
    String? witnessTranscript,
    bool force = false,
  }) {
    return _runPipeline(
      session,
      caseUid,
      witnessTranscript: witnessTranscript,
      force: force,
    );
  }

  Stream<AnalysisProgressEvent> _runPipeline(
    Session session,
    String caseUid, {
    String? witnessTranscript,
    bool force = false,
  }) async* {
    final record = await CaseAccess.authorizeCase(session, caseUid);
    final worker = PythonWorkerClient.forSession(session);

    AnalysisProgressEvent emit(String stage, double progress, String message) {
      return AnalysisProgressEvent(
        caseUid: caseUid,
        stage: stage,
        progress: progress,
        message: message,
        timestamp: DateTime.now().toUtc(),
      );
    }

    try {
      record.status = 'processing';
      record.updatedAt = DateTime.now().toUtc();
      await CaseRecord.db.updateRow(session, record);
      yield emit('starting', 0.05, 'Initializing forensic pipeline...');

      final transcript = (witnessTranscript ?? '').trim();
      if (transcript.isNotEmpty) {
        yield emit('audio', 0.15, 'Analyzing witness statement text...');
        final res = await worker.analyzeTranscript(transcript: transcript);
        final analysis = res['analysis'];
        if (analysis is Map<String, dynamic>) {
          final uid = _uuid.v4().replaceAll('-', '').substring(0, 12);
          await EvidenceItem.db.insertRow(
            session,
            EvidenceItem(
              evidenceUid: uid,
              caseUid: caseUid,
              originalFilename:
                  analysis['filename']?.toString() ?? 'witness_note.txt',
              storedFilename: 'witness_note.txt',
              mediaType: 'audio',
              storagePath: '',
              sizeBytes: jsonEncode(analysis).length,
              analysisJson: jsonEncode(analysis),
              createdAt: DateTime.now().toUtc(),
            ),
          );
        }
      }

      final evidenceList = await EvidenceItem.db.find(
        session,
        where: (t) => t.caseUid.equals(caseUid),
        orderBy: (t) => t.createdAt,
      );

      final pending = evidenceList.where((ev) {
        if (ev.storagePath.trim().isEmpty) return false;
        return force || ev.analysisJson.trim().isEmpty;
      }).toList();

      final total = pending.isEmpty ? 1 : pending.length;
      for (var i = 0; i < pending.length; i++) {
        final item = pending[i];
        final baseProgress = 0.2 + (0.55 * (i / total));
        yield emit(
          item.mediaType,
          baseProgress,
          'Analyzing ${item.mediaType}: ${item.originalFilename}',
        );

        final rawBytes =
            await CaseAccess.retrieveEvidenceBytes(session, item.storagePath);
        if (rawBytes == null) continue;

        final res = await worker.analyzeEvidenceBytes(
          caseUid: caseUid,
          evidenceUid: item.evidenceUid,
          filename: item.originalFilename,
          bytes: rawBytes,
        );
        final analysis = res['analysis'];
        if (analysis is Map<String, dynamic>) {
          item.analysisJson = jsonEncode(analysis);
          await EvidenceItem.db.updateRow(session, item);
        }
      }

      yield emit('fusion', 0.85, 'Correlating multimodal timeline & 3D scene...');
      final refreshed = await EvidenceItem.db.find(
        session,
        where: (t) => t.caseUid.equals(caseUid),
        orderBy: (t) => t.createdAt,
      );
      final bundleMap = FusionMapper.toPythonBundle(
        caseRecord: record,
        evidence: refreshed,
      );

      final fused = await worker.fuseCase(
        caseMeta: bundleMap['case'] as Map<String, dynamic>,
        imageAnalyses:
            (bundleMap['image_analyses'] as List).cast<Map<String, dynamic>>(),
        videoAnalyses:
            (bundleMap['video_analyses'] as List).cast<Map<String, dynamic>>(),
        audioAnalyses:
            (bundleMap['audio_analyses'] as List).cast<Map<String, dynamic>>(),
      );

      final fusionObj = fused['fusion'];
      record.fusionJson = jsonEncode(fusionObj ?? {});
      record.status = 'analyzed';
      record.updatedAt = DateTime.now().toUtc();
      await CaseRecord.db.updateRow(session, record);

      yield emit('completed', 1.0, 'Forensic reconstruction complete.');
    } catch (err) {
      record.status = 'failed';
      record.updatedAt = DateTime.now().toUtc();
      await CaseRecord.db.updateRow(session, record);
      yield emit('error', 1.0, err.toString());
    }
  }

  Future<CaseBundleDto> _loadBundle(Session session, String caseUid) async {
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
}
