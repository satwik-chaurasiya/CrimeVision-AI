import 'dart:convert';

import 'package:crimevision_client/crimevision_client.dart';
import 'package:equatable/equatable.dart';

class ForensicCaseSummary extends Equatable {
  const ForensicCaseSummary({
    required this.caseUid,
    required this.title,
    required this.description,
    required this.status,
    required this.evidenceCount,
    required this.updatedAt,
  });

  factory ForensicCaseSummary.fromDto(CaseSummaryDto dto) {
    return ForensicCaseSummary(
      caseUid: dto.caseRecord.caseUid,
      title: dto.caseRecord.title,
      description: dto.caseRecord.description,
      status: dto.caseRecord.status,
      evidenceCount: dto.evidenceCount,
      updatedAt: dto.caseRecord.updatedAt,
    );
  }

  final String caseUid;
  final String title;
  final String description;
  final String status;
  final int evidenceCount;
  final DateTime updatedAt;

  @override
  List<Object?> get props =>
      [caseUid, title, description, status, evidenceCount, updatedAt];
}

class EvidenceDomainItem extends Equatable {
  const EvidenceDomainItem({
    required this.evidenceUid,
    required this.caseUid,
    required this.originalFilename,
    required this.storedFilename,
    required this.mediaType,
    required this.sizeBytes,
    required this.analysis,
    required this.createdAt,
  });

  factory EvidenceDomainItem.fromDto(EvidenceItem dto) {
    Map<String, dynamic> parsed = const {};
    if (dto.analysisJson.trim().isNotEmpty) {
      final raw = jsonDecode(dto.analysisJson);
      if (raw is Map<String, dynamic>) {
        parsed = raw;
      }
    }
    return EvidenceDomainItem(
      evidenceUid: dto.evidenceUid,
      caseUid: dto.caseUid,
      originalFilename: dto.originalFilename,
      storedFilename: dto.storedFilename,
      mediaType: dto.mediaType,
      sizeBytes: dto.sizeBytes,
      analysis: parsed,
      createdAt: dto.createdAt,
    );
  }

  final String evidenceUid;
  final String caseUid;
  final String originalFilename;
  final String storedFilename;
  final String mediaType;
  final int sizeBytes;
  final Map<String, dynamic> analysis;
  final DateTime createdAt;

  bool get isAnalyzed => analysis.isNotEmpty;

  String? get annotatedFilename {
    final url = analysis['annotated_image_url']?.toString();
    if (url == null || url.isEmpty) return null;
    return url.split('/').last;
  }

  @override
  List<Object?> get props => [
        evidenceUid,
        caseUid,
        originalFilename,
        storedFilename,
        mediaType,
        sizeBytes,
        createdAt,
      ];
}

class ForensicCaseBundle extends Equatable {
  const ForensicCaseBundle({
    required this.caseUid,
    required this.title,
    required this.description,
    required this.status,
    required this.evidence,
    required this.chatHistory,
    required this.fusion,
  });

  factory ForensicCaseBundle.fromDto(CaseBundleDto dto) {
    return ForensicCaseBundle(
      caseUid: dto.caseRecord.caseUid,
      title: dto.caseRecord.title,
      description: dto.caseRecord.description,
      status: dto.caseRecord.status,
      evidence: dto.evidence.map(EvidenceDomainItem.fromDto).toList(),
      chatHistory: dto.chatHistory
          .map(
            (m) => ChatEntry(
              role: m.role,
              content: m.content,
              citations: m.citations,
              createdAt: m.createdAt,
            ),
          )
          .toList(),
      fusion: dto.fusion,
    );
  }

  final String caseUid;
  final String title;
  final String description;
  final String status;
  final List<EvidenceDomainItem> evidence;
  final List<ChatEntry> chatHistory;
  final FusionResultDto? fusion;

  List<EvidenceDomainItem> get imageEvidence =>
      evidence.where((e) => e.mediaType == 'image' && e.isAnalyzed).toList();

  List<EvidenceDomainItem> get videoEvidence =>
      evidence.where((e) => e.mediaType == 'video' && e.isAnalyzed).toList();

  List<EvidenceDomainItem> get audioEvidence =>
      evidence.where((e) => e.mediaType == 'audio' && e.isAnalyzed).toList();

  @override
  List<Object?> get props =>
      [caseUid, title, description, status, evidence, chatHistory, fusion];
}

class ChatEntry extends Equatable {
  const ChatEntry({
    required this.role,
    required this.content,
    required this.citations,
    required this.createdAt,
  });

  final String role;
  final String content;
  final List<String> citations;
  final DateTime createdAt;

  bool get isUser => role == 'user';

  @override
  List<Object?> get props => [role, content, citations, createdAt];
}
