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

/// Single crime classification probability entry.
abstract class ClassificationProbabilityDto
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ClassificationProbabilityDto._({
    required this.category,
    required this.probability,
  });

  factory ClassificationProbabilityDto({
    required String category,
    required double probability,
  }) = _ClassificationProbabilityDtoImpl;

  factory ClassificationProbabilityDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return ClassificationProbabilityDto(
      category: jsonSerialization['category'] as String,
      probability: (jsonSerialization['probability'] as num).toDouble(),
    );
  }

  String category;

  double probability;

  /// Returns a shallow copy of this [ClassificationProbabilityDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ClassificationProbabilityDto copyWith({
    String? category,
    double? probability,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ClassificationProbabilityDto',
      'category': category,
      'probability': probability,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ClassificationProbabilityDto',
      'category': category,
      'probability': probability,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _ClassificationProbabilityDtoImpl extends ClassificationProbabilityDto {
  _ClassificationProbabilityDtoImpl({
    required String category,
    required double probability,
  }) : super._(
         category: category,
         probability: probability,
       );

  /// Returns a shallow copy of this [ClassificationProbabilityDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ClassificationProbabilityDto copyWith({
    String? category,
    double? probability,
  }) {
    return ClassificationProbabilityDto(
      category: category ?? this.category,
      probability: probability ?? this.probability,
    );
  }
}
