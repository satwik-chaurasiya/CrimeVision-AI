import 'dart:convert';

import '../generated/protocol.dart';

/// Translates Python fusion/analysis JSON payloads to typed Serverpod DTOs and vice versa.
class FusionMapper {
  static double _toDouble(dynamic value, [double fallback = 0.0]) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? fallback;
  }

  static int _toInt(dynamic value, [int fallback = 0]) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }

  static List<String> _toStringList(dynamic value) {
    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }
    return const [];
  }

  static FusionResultDto? fromJsonString(String rawJson) {
    if (rawJson.trim().isEmpty || rawJson.trim() == '{}') {
      return null;
    }
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic> || decoded.isEmpty) {
      return null;
    }
    return fromMap(decoded);
  }

  static FusionResultDto fromMap(Map<String, dynamic> map) {
    final cls = (map['classification'] as Map?)?.cast<String, dynamic>() ?? {};
    final signals =
        (cls['supporting_signals'] as Map?)?.cast<String, dynamic>() ?? {};
    final consistency =
        (map['consistency'] as Map?)?.cast<String, dynamic>() ?? {};
    final counts =
        (map['modality_counts'] as Map?)?.cast<String, dynamic>() ?? {};
    final sceneMap = (map['scene_3d'] as Map?)?.cast<String, dynamic>() ?? {};
    final bounds = (sceneMap['bounds'] as Map?)?.cast<String, dynamic>() ?? {};

    final distList = (cls['distribution'] as List? ?? [])
        .whereType<Map>()
        .map(
          (item) => ClassificationProbabilityDto(
            category: item['category']?.toString() ?? 'Unknown',
            probability: _toDouble(item['probability']),
          ),
        )
        .toList();

    final timelineList = (map['timeline'] as List? ?? [])
        .whereType<Map>()
        .map((ev) {
      final indicators =
          (ev['indicators'] as Map?)?.cast<String, dynamic>() ?? {};
      return TimelineEventDto(
        timestampSec: _toDouble(ev['timestamp_sec']),
        timestampFormatted: ev['timestamp_formatted']?.toString() ?? '00:00.00',
        modality: ev['modality']?.toString() ?? 'unknown',
        source: ev['source']?.toString() ?? '',
        eventTitle: ev['event_title']?.toString() ?? 'Event',
        details: ev['details']?.toString() ?? '',
        peopleCount: _toInt(indicators['people']),
        weapons: _toStringList(indicators['weapons']),
        severity: ev['severity']?.toString() ?? 'low',
        certainty: ev['certainty']?.toString() ?? 'medium',
        confidence: _toDouble(ev['confidence'], 0.65),
      );
    }).toList();

    final hypothesesList = (map['hypotheses'] as List? ?? [])
        .whereType<Map>()
        .map(
          (h) => HypothesisDto(
            title: h['title']?.toString() ?? 'Hypothesis',
            likelihood: h['likelihood']?.toString() ?? 'Medium',
            narrative: h['narrative']?.toString() ?? '',
            supportingEvidence: _toStringList(h['supporting_evidence']),
          ),
        )
        .toList();

    final entities = (sceneMap['entities'] as List? ?? [])
        .whereType<Map>()
        .map((ent) {
      final pos = ent['position'] as List? ?? const [0, 0.5, 0];
      final dims = ent['dimensions'] as List? ?? const [0.5, 1.0, 0.5];
      return Scene3dEntityDto(
        id: ent['id']?.toString() ?? 'ent',
        label: ent['label']?.toString() ?? 'Object',
        category: ent['category']?.toString() ?? 'Object',
        x: pos.isNotEmpty ? _toDouble(pos[0]) : 0.0,
        y: pos.length > 1 ? _toDouble(pos[1]) : 0.5,
        z: pos.length > 2 ? _toDouble(pos[2]) : 0.0,
        width: dims.isNotEmpty ? _toDouble(dims[0], 0.5) : 0.5,
        height: dims.length > 1 ? _toDouble(dims[1], 1.0) : 1.0,
        depth: dims.length > 2 ? _toDouble(dims[2], 0.5) : 0.5,
        confidence: _toDouble(ent['confidence'], 0.6),
        source: ent['source']?.toString() ?? '',
      );
    }).toList();

    final trajectory = (sceneMap['motion_trajectory'] as List? ?? [])
        .whereType<List>()
        .map(
          (pt) => Scene3dPointDto(
            x: pt.isNotEmpty ? _toDouble(pt[0]) : 0.0,
            y: pt.length > 1 ? _toDouble(pt[1]) : 0.15,
            z: pt.length > 2 ? _toDouble(pt[2]) : 0.0,
          ),
        )
        .toList();

    return FusionResultDto(
      executiveSummary: map['executive_summary']?.toString() ?? '',
      primaryClassification:
          cls['primary_classification']?.toString() ?? 'Unclassified',
      confidence: _toDouble(cls['confidence']),
      severity: cls['severity']?.toString() ?? 'Low',
      maxSubjectsInScene: _toInt(signals['max_subjects_in_scene']),
      visualWeaponsDetected: _toInt(signals['visual_weapons_detected']),
      audioWeaponMentions: _toStringList(signals['audio_weapon_mentions']),
      peakVideoMotion: _toDouble(signals['peak_video_motion']),
      consistencyScore: _toDouble(consistency['overall_score'], 0.5),
      consistencyMatchCount: (consistency['matches'] as List? ?? []).length,
      consistencyConflictCount:
          (consistency['conflicts'] as List? ?? []).length,
      distribution: distList,
      timeline: timelineList,
      hypotheses: hypothesesList,
      scene3d: Scene3dDto(
        sceneEnvironment:
            sceneMap['scene_environment']?.toString() ?? 'Crime Scene',
        primaryClassification:
            sceneMap['primary_classification']?.toString() ??
                (cls['primary_classification']?.toString() ?? 'Unclassified'),
        boundsWidth: _toDouble(bounds['width'], 12.0),
        boundsDepth: _toDouble(bounds['depth'], 10.0),
        boundsHeight: _toDouble(bounds['height'], 4.0),
        entities: entities,
        motionTrajectory: trajectory,
      ),
      imageCount: _toInt(counts['images']),
      videoCount: _toInt(counts['videos']),
      audioCount: _toInt(counts['audio']),
    );
  }

  /// Build the JSON bundle payload expected by Python ChatService and ReportService.
  static Map<String, dynamic> toPythonBundle({
    required CaseRecord caseRecord,
    required List<EvidenceItem> evidence,
  }) {
    final imageAnalyses = <Map<String, dynamic>>[];
    final videoAnalyses = <Map<String, dynamic>>[];
    final audioAnalyses = <Map<String, dynamic>>[];

    for (final ev in evidence) {
      if (ev.analysisJson.trim().isEmpty) continue;
      final parsed = jsonDecode(ev.analysisJson);
      if (parsed is! Map<String, dynamic>) continue;
      if (ev.mediaType == 'image') {
        imageAnalyses.add(parsed);
      } else if (ev.mediaType == 'video') {
        videoAnalyses.add(parsed);
      } else if (ev.mediaType == 'audio') {
        audioAnalyses.add(parsed);
      }
    }

    Map<String, dynamic> fusionMap = {};
    if (caseRecord.fusionJson.trim().isNotEmpty &&
        caseRecord.fusionJson.trim() != '{}') {
      final decoded = jsonDecode(caseRecord.fusionJson);
      if (decoded is Map<String, dynamic>) {
        fusionMap = decoded;
      }
    }

    return {
      'case': {
        'case_id': caseRecord.caseUid,
        'title': caseRecord.title,
        'description': caseRecord.description,
        'status': caseRecord.status,
      },
      'image_analyses': imageAnalyses,
      'video_analyses': videoAnalyses,
      'audio_analyses': audioAnalyses,
      'fusion': fusionMap,
    };
  }
}
