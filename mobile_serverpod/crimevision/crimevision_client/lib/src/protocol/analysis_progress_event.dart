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
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// Real-time stage progress event streamed during multimodal analysis.
abstract class AnalysisProgressEvent
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AnalysisProgressEvent._({
    required this.caseUid,
    required this.stage,
    required this.progress,
    required this.message,
    required this.timestamp,
  });

  factory AnalysisProgressEvent({
    required String caseUid,
    required String stage,
    required double progress,
    required String message,
    required DateTime timestamp,
  }) = _AnalysisProgressEventImpl;

  factory AnalysisProgressEvent.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return AnalysisProgressEvent(
      caseUid: jsonSerialization['caseUid'] as String,
      stage: jsonSerialization['stage'] as String,
      progress: (jsonSerialization['progress'] as num).toDouble(),
      message: jsonSerialization['message'] as String,
      timestamp: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['timestamp'],
      ),
    );
  }

  String caseUid;

  String stage;

  double progress;

  String message;

  DateTime timestamp;

  /// Returns a shallow copy of this [AnalysisProgressEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AnalysisProgressEvent copyWith({
    String? caseUid,
    String? stage,
    double? progress,
    String? message,
    DateTime? timestamp,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AnalysisProgressEvent',
      'caseUid': caseUid,
      'stage': stage,
      'progress': progress,
      'message': message,
      'timestamp': timestamp.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AnalysisProgressEvent',
      'caseUid': caseUid,
      'stage': stage,
      'progress': progress,
      'message': message,
      'timestamp': timestamp.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _AnalysisProgressEventImpl extends AnalysisProgressEvent {
  _AnalysisProgressEventImpl({
    required String caseUid,
    required String stage,
    required double progress,
    required String message,
    required DateTime timestamp,
  }) : super._(
         caseUid: caseUid,
         stage: stage,
         progress: progress,
         message: message,
         timestamp: timestamp,
       );

  /// Returns a shallow copy of this [AnalysisProgressEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AnalysisProgressEvent copyWith({
    String? caseUid,
    String? stage,
    double? progress,
    String? message,
    DateTime? timestamp,
  }) {
    return AnalysisProgressEvent(
      caseUid: caseUid ?? this.caseUid,
      stage: stage ?? this.stage,
      progress: progress ?? this.progress,
      message: message ?? this.message,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
