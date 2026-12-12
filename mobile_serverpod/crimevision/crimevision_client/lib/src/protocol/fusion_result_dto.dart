/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:crimevision_client/src/protocol/protocol.dart' as _ihncqksp;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'classification_probability_dto.dart' as _isvj6qzh;
import 'hypothesis_dto.dart' as _i8dwsqqg;
import 'scene3d_dto.dart' as _ikbxqf0u;
import 'timeline_event_dto.dart' as _id7pqxsk;

/// Multimodal fusion intelligence summary, classification, timeline, hypotheses, and 3D scene.
abstract class FusionResultDto
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  FusionResultDto._({
    required this.executiveSummary,
    required this.primaryClassification,
    required this.confidence,
    required this.severity,
    required this.maxSubjectsInScene,
    required this.visualWeaponsDetected,
    required this.audioWeaponMentions,
    required this.peakVideoMotion,
    required this.consistencyScore,
    required this.consistencyMatchCount,
    required this.consistencyConflictCount,
    required this.distribution,
    required this.timeline,
    required this.hypotheses,
    required this.scene3d,
    required this.imageCount,
    required this.videoCount,
    required this.audioCount,
  });

  factory FusionResultDto({
    required String executiveSummary,
    required String primaryClassification,
    required double confidence,
    required String severity,
    required int maxSubjectsInScene,
    required int visualWeaponsDetected,
    required List<String> audioWeaponMentions,
    required double peakVideoMotion,
    required double consistencyScore,
    required int consistencyMatchCount,
    required int consistencyConflictCount,
    required List<_isvj6qzh.ClassificationProbabilityDto> distribution,
    required List<_id7pqxsk.TimelineEventDto> timeline,
    required List<_i8dwsqqg.HypothesisDto> hypotheses,
    required _ikbxqf0u.Scene3dDto scene3d,
    required int imageCount,
    required int videoCount,
    required int audioCount,
  }) = _FusionResultDtoImpl;

  factory FusionResultDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return FusionResultDto(
      executiveSummary: jsonSerialization['executiveSummary'] as String,
      primaryClassification:
          jsonSerialization['primaryClassification'] as String,
      confidence: (jsonSerialization['confidence'] as num).toDouble(),
      severity: jsonSerialization['severity'] as String,
      maxSubjectsInScene: jsonSerialization['maxSubjectsInScene'] as int,
      visualWeaponsDetected: jsonSerialization['visualWeaponsDetected'] as int,
      audioWeaponMentions: _ihncqksp.Protocol().deserialize<List<String>>(
        jsonSerialization['audioWeaponMentions'],
      ),
      peakVideoMotion: (jsonSerialization['peakVideoMotion'] as num).toDouble(),
      consistencyScore: (jsonSerialization['consistencyScore'] as num)
          .toDouble(),
      consistencyMatchCount: jsonSerialization['consistencyMatchCount'] as int,
      consistencyConflictCount:
          jsonSerialization['consistencyConflictCount'] as int,
      distribution: _ihncqksp.Protocol()
          .deserialize<List<_isvj6qzh.ClassificationProbabilityDto>>(
            jsonSerialization['distribution'],
          ),
      timeline: _ihncqksp.Protocol()
          .deserialize<List<_id7pqxsk.TimelineEventDto>>(
            jsonSerialization['timeline'],
          ),
      hypotheses: _ihncqksp.Protocol()
          .deserialize<List<_i8dwsqqg.HypothesisDto>>(
            jsonSerialization['hypotheses'],
          ),
      scene3d: _ihncqksp.Protocol().deserialize<_ikbxqf0u.Scene3dDto>(
        jsonSerialization['scene3d'],
      ),
      imageCount: jsonSerialization['imageCount'] as int,
      videoCount: jsonSerialization['videoCount'] as int,
      audioCount: jsonSerialization['audioCount'] as int,
    );
  }

  String executiveSummary;

  String primaryClassification;

  double confidence;

  String severity;

  int maxSubjectsInScene;

  int visualWeaponsDetected;

  List<String> audioWeaponMentions;

  double peakVideoMotion;

  double consistencyScore;

  int consistencyMatchCount;

  int consistencyConflictCount;

  List<_isvj6qzh.ClassificationProbabilityDto> distribution;

  List<_id7pqxsk.TimelineEventDto> timeline;

  List<_i8dwsqqg.HypothesisDto> hypotheses;

  _ikbxqf0u.Scene3dDto scene3d;

  int imageCount;

  int videoCount;

  int audioCount;

  /// Returns a shallow copy of this [FusionResultDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  FusionResultDto copyWith({
    String? executiveSummary,
    String? primaryClassification,
    double? confidence,
    String? severity,
    int? maxSubjectsInScene,
    int? visualWeaponsDetected,
    List<String>? audioWeaponMentions,
    double? peakVideoMotion,
    double? consistencyScore,
    int? consistencyMatchCount,
    int? consistencyConflictCount,
    List<_isvj6qzh.ClassificationProbabilityDto>? distribution,
    List<_id7pqxsk.TimelineEventDto>? timeline,
    List<_i8dwsqqg.HypothesisDto>? hypotheses,
    _ikbxqf0u.Scene3dDto? scene3d,
    int? imageCount,
    int? videoCount,
    int? audioCount,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'FusionResultDto',
      'executiveSummary': executiveSummary,
      'primaryClassification': primaryClassification,
      'confidence': confidence,
      'severity': severity,
      'maxSubjectsInScene': maxSubjectsInScene,
      'visualWeaponsDetected': visualWeaponsDetected,
      'audioWeaponMentions': audioWeaponMentions.toJson(),
      'peakVideoMotion': peakVideoMotion,
      'consistencyScore': consistencyScore,
      'consistencyMatchCount': consistencyMatchCount,
      'consistencyConflictCount': consistencyConflictCount,
      'distribution': distribution.toJson(valueToJson: (v) => v.toJson()),
      'timeline': timeline.toJson(valueToJson: (v) => v.toJson()),
      'hypotheses': hypotheses.toJson(valueToJson: (v) => v.toJson()),
      'scene3d': scene3d.toJson(),
      'imageCount': imageCount,
      'videoCount': videoCount,
      'audioCount': audioCount,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'FusionResultDto',
      'executiveSummary': executiveSummary,
      'primaryClassification': primaryClassification,
      'confidence': confidence,
      'severity': severity,
      'maxSubjectsInScene': maxSubjectsInScene,
      'visualWeaponsDetected': visualWeaponsDetected,
      'audioWeaponMentions': audioWeaponMentions.toJson(),
      'peakVideoMotion': peakVideoMotion,
      'consistencyScore': consistencyScore,
      'consistencyMatchCount': consistencyMatchCount,
      'consistencyConflictCount': consistencyConflictCount,
      'distribution': distribution.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'timeline': timeline.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'hypotheses': hypotheses.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'scene3d': scene3d.toJsonForProtocol(),
      'imageCount': imageCount,
      'videoCount': videoCount,
      'audioCount': audioCount,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _FusionResultDtoImpl extends FusionResultDto {
  _FusionResultDtoImpl({
    required String executiveSummary,
    required String primaryClassification,
    required double confidence,
    required String severity,
    required int maxSubjectsInScene,
    required int visualWeaponsDetected,
    required List<String> audioWeaponMentions,
    required double peakVideoMotion,
    required double consistencyScore,
    required int consistencyMatchCount,
    required int consistencyConflictCount,
    required List<_isvj6qzh.ClassificationProbabilityDto> distribution,
    required List<_id7pqxsk.TimelineEventDto> timeline,
    required List<_i8dwsqqg.HypothesisDto> hypotheses,
    required _ikbxqf0u.Scene3dDto scene3d,
    required int imageCount,
    required int videoCount,
    required int audioCount,
  }) : super._(
         executiveSummary: executiveSummary,
         primaryClassification: primaryClassification,
         confidence: confidence,
         severity: severity,
         maxSubjectsInScene: maxSubjectsInScene,
         visualWeaponsDetected: visualWeaponsDetected,
         audioWeaponMentions: audioWeaponMentions,
         peakVideoMotion: peakVideoMotion,
         consistencyScore: consistencyScore,
         consistencyMatchCount: consistencyMatchCount,
         consistencyConflictCount: consistencyConflictCount,
         distribution: distribution,
         timeline: timeline,
         hypotheses: hypotheses,
         scene3d: scene3d,
         imageCount: imageCount,
         videoCount: videoCount,
         audioCount: audioCount,
       );

  /// Returns a shallow copy of this [FusionResultDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  FusionResultDto copyWith({
    String? executiveSummary,
    String? primaryClassification,
    double? confidence,
    String? severity,
    int? maxSubjectsInScene,
    int? visualWeaponsDetected,
    List<String>? audioWeaponMentions,
    double? peakVideoMotion,
    double? consistencyScore,
    int? consistencyMatchCount,
    int? consistencyConflictCount,
    List<_isvj6qzh.ClassificationProbabilityDto>? distribution,
    List<_id7pqxsk.TimelineEventDto>? timeline,
    List<_i8dwsqqg.HypothesisDto>? hypotheses,
    _ikbxqf0u.Scene3dDto? scene3d,
    int? imageCount,
    int? videoCount,
    int? audioCount,
  }) {
    return FusionResultDto(
      executiveSummary: executiveSummary ?? this.executiveSummary,
      primaryClassification:
          primaryClassification ?? this.primaryClassification,
      confidence: confidence ?? this.confidence,
      severity: severity ?? this.severity,
      maxSubjectsInScene: maxSubjectsInScene ?? this.maxSubjectsInScene,
      visualWeaponsDetected:
          visualWeaponsDetected ?? this.visualWeaponsDetected,
      audioWeaponMentions:
          audioWeaponMentions ??
          this.audioWeaponMentions.map((e0) => e0).toList(),
      peakVideoMotion: peakVideoMotion ?? this.peakVideoMotion,
      consistencyScore: consistencyScore ?? this.consistencyScore,
      consistencyMatchCount:
          consistencyMatchCount ?? this.consistencyMatchCount,
      consistencyConflictCount:
          consistencyConflictCount ?? this.consistencyConflictCount,
      distribution:
          distribution ?? this.distribution.map((e0) => e0.copyWith()).toList(),
      timeline: timeline ?? this.timeline.map((e0) => e0.copyWith()).toList(),
      hypotheses:
          hypotheses ?? this.hypotheses.map((e0) => e0.copyWith()).toList(),
      scene3d: scene3d ?? this.scene3d.copyWith(),
      imageCount: imageCount ?? this.imageCount,
      videoCount: videoCount ?? this.videoCount,
      audioCount: audioCount ?? this.audioCount,
    );
  }
}
