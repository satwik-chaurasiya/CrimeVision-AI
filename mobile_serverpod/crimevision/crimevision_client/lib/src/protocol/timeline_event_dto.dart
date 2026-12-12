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

/// Chronological multimodal timeline event.
abstract class TimelineEventDto
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  TimelineEventDto._({
    required this.timestampSec,
    required this.timestampFormatted,
    required this.modality,
    required this.source,
    required this.eventTitle,
    required this.details,
    required this.peopleCount,
    required this.weapons,
    required this.severity,
    required this.certainty,
    required this.confidence,
  });

  factory TimelineEventDto({
    required double timestampSec,
    required String timestampFormatted,
    required String modality,
    required String source,
    required String eventTitle,
    required String details,
    required int peopleCount,
    required List<String> weapons,
    required String severity,
    required String certainty,
    required double confidence,
  }) = _TimelineEventDtoImpl;

  factory TimelineEventDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return TimelineEventDto(
      timestampSec: (jsonSerialization['timestampSec'] as num).toDouble(),
      timestampFormatted: jsonSerialization['timestampFormatted'] as String,
      modality: jsonSerialization['modality'] as String,
      source: jsonSerialization['source'] as String,
      eventTitle: jsonSerialization['eventTitle'] as String,
      details: jsonSerialization['details'] as String,
      peopleCount: jsonSerialization['peopleCount'] as int,
      weapons: _ihncqksp.Protocol().deserialize<List<String>>(
        jsonSerialization['weapons'],
      ),
      severity: jsonSerialization['severity'] as String,
      certainty: jsonSerialization['certainty'] as String,
      confidence: (jsonSerialization['confidence'] as num).toDouble(),
    );
  }

  double timestampSec;

  String timestampFormatted;

  String modality;

  String source;

  String eventTitle;

  String details;

  int peopleCount;

  List<String> weapons;

  String severity;

  String certainty;

  double confidence;

  /// Returns a shallow copy of this [TimelineEventDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  TimelineEventDto copyWith({
    double? timestampSec,
    String? timestampFormatted,
    String? modality,
    String? source,
    String? eventTitle,
    String? details,
    int? peopleCount,
    List<String>? weapons,
    String? severity,
    String? certainty,
    double? confidence,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TimelineEventDto',
      'timestampSec': timestampSec,
      'timestampFormatted': timestampFormatted,
      'modality': modality,
      'source': source,
      'eventTitle': eventTitle,
      'details': details,
      'peopleCount': peopleCount,
      'weapons': weapons.toJson(),
      'severity': severity,
      'certainty': certainty,
      'confidence': confidence,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TimelineEventDto',
      'timestampSec': timestampSec,
      'timestampFormatted': timestampFormatted,
      'modality': modality,
      'source': source,
      'eventTitle': eventTitle,
      'details': details,
      'peopleCount': peopleCount,
      'weapons': weapons.toJson(),
      'severity': severity,
      'certainty': certainty,
      'confidence': confidence,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _TimelineEventDtoImpl extends TimelineEventDto {
  _TimelineEventDtoImpl({
    required double timestampSec,
    required String timestampFormatted,
    required String modality,
    required String source,
    required String eventTitle,
    required String details,
    required int peopleCount,
    required List<String> weapons,
    required String severity,
    required String certainty,
    required double confidence,
  }) : super._(
         timestampSec: timestampSec,
         timestampFormatted: timestampFormatted,
         modality: modality,
         source: source,
         eventTitle: eventTitle,
         details: details,
         peopleCount: peopleCount,
         weapons: weapons,
         severity: severity,
         certainty: certainty,
         confidence: confidence,
       );

  /// Returns a shallow copy of this [TimelineEventDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  TimelineEventDto copyWith({
    double? timestampSec,
    String? timestampFormatted,
    String? modality,
    String? source,
    String? eventTitle,
    String? details,
    int? peopleCount,
    List<String>? weapons,
    String? severity,
    String? certainty,
    double? confidence,
  }) {
    return TimelineEventDto(
      timestampSec: timestampSec ?? this.timestampSec,
      timestampFormatted: timestampFormatted ?? this.timestampFormatted,
      modality: modality ?? this.modality,
      source: source ?? this.source,
      eventTitle: eventTitle ?? this.eventTitle,
      details: details ?? this.details,
      peopleCount: peopleCount ?? this.peopleCount,
      weapons: weapons ?? this.weapons.map((e0) => e0).toList(),
      severity: severity ?? this.severity,
      certainty: certainty ?? this.certainty,
      confidence: confidence ?? this.confidence,
    );
  }
}
