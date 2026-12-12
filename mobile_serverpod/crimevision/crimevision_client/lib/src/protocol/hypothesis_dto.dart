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

/// Plausible forensic reconstruction hypothesis.
abstract class HypothesisDto
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  HypothesisDto._({
    required this.title,
    required this.likelihood,
    required this.narrative,
    required this.supportingEvidence,
  });

  factory HypothesisDto({
    required String title,
    required String likelihood,
    required String narrative,
    required List<String> supportingEvidence,
  }) = _HypothesisDtoImpl;

  factory HypothesisDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return HypothesisDto(
      title: jsonSerialization['title'] as String,
      likelihood: jsonSerialization['likelihood'] as String,
      narrative: jsonSerialization['narrative'] as String,
      supportingEvidence: _ihncqksp.Protocol().deserialize<List<String>>(
        jsonSerialization['supportingEvidence'],
      ),
    );
  }

  String title;

  String likelihood;

  String narrative;

  List<String> supportingEvidence;

  /// Returns a shallow copy of this [HypothesisDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  HypothesisDto copyWith({
    String? title,
    String? likelihood,
    String? narrative,
    List<String>? supportingEvidence,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'HypothesisDto',
      'title': title,
      'likelihood': likelihood,
      'narrative': narrative,
      'supportingEvidence': supportingEvidence.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'HypothesisDto',
      'title': title,
      'likelihood': likelihood,
      'narrative': narrative,
      'supportingEvidence': supportingEvidence.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _HypothesisDtoImpl extends HypothesisDto {
  _HypothesisDtoImpl({
    required String title,
    required String likelihood,
    required String narrative,
    required List<String> supportingEvidence,
  }) : super._(
         title: title,
         likelihood: likelihood,
         narrative: narrative,
         supportingEvidence: supportingEvidence,
       );

  /// Returns a shallow copy of this [HypothesisDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  HypothesisDto copyWith({
    String? title,
    String? likelihood,
    String? narrative,
    List<String>? supportingEvidence,
  }) {
    return HypothesisDto(
      title: title ?? this.title,
      likelihood: likelihood ?? this.likelihood,
      narrative: narrative ?? this.narrative,
      supportingEvidence:
          supportingEvidence ??
          this.supportingEvidence.map((e0) => e0).toList(),
    );
  }
}
