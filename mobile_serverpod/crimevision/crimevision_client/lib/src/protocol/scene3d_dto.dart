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
import 'scene3d_entity_dto.dart' as _i4s0qtgq;
import 'scene3d_point_dto.dart' as _inkxl8g7;

/// Aggregated 3D crime scene spatial layout and trajectory.
abstract class Scene3dDto
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Scene3dDto._({
    required this.sceneEnvironment,
    required this.primaryClassification,
    required this.boundsWidth,
    required this.boundsDepth,
    required this.boundsHeight,
    required this.entities,
    required this.motionTrajectory,
  });

  factory Scene3dDto({
    required String sceneEnvironment,
    required String primaryClassification,
    required double boundsWidth,
    required double boundsDepth,
    required double boundsHeight,
    required List<_i4s0qtgq.Scene3dEntityDto> entities,
    required List<_inkxl8g7.Scene3dPointDto> motionTrajectory,
  }) = _Scene3dDtoImpl;

  factory Scene3dDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return Scene3dDto(
      sceneEnvironment: jsonSerialization['sceneEnvironment'] as String,
      primaryClassification:
          jsonSerialization['primaryClassification'] as String,
      boundsWidth: (jsonSerialization['boundsWidth'] as num).toDouble(),
      boundsDepth: (jsonSerialization['boundsDepth'] as num).toDouble(),
      boundsHeight: (jsonSerialization['boundsHeight'] as num).toDouble(),
      entities: _ihncqksp.Protocol()
          .deserialize<List<_i4s0qtgq.Scene3dEntityDto>>(
            jsonSerialization['entities'],
          ),
      motionTrajectory: _ihncqksp.Protocol()
          .deserialize<List<_inkxl8g7.Scene3dPointDto>>(
            jsonSerialization['motionTrajectory'],
          ),
    );
  }

  String sceneEnvironment;

  String primaryClassification;

  double boundsWidth;

  double boundsDepth;

  double boundsHeight;

  List<_i4s0qtgq.Scene3dEntityDto> entities;

  List<_inkxl8g7.Scene3dPointDto> motionTrajectory;

  /// Returns a shallow copy of this [Scene3dDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Scene3dDto copyWith({
    String? sceneEnvironment,
    String? primaryClassification,
    double? boundsWidth,
    double? boundsDepth,
    double? boundsHeight,
    List<_i4s0qtgq.Scene3dEntityDto>? entities,
    List<_inkxl8g7.Scene3dPointDto>? motionTrajectory,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Scene3dDto',
      'sceneEnvironment': sceneEnvironment,
      'primaryClassification': primaryClassification,
      'boundsWidth': boundsWidth,
      'boundsDepth': boundsDepth,
      'boundsHeight': boundsHeight,
      'entities': entities.toJson(valueToJson: (v) => v.toJson()),
      'motionTrajectory': motionTrajectory.toJson(
        valueToJson: (v) => v.toJson(),
      ),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Scene3dDto',
      'sceneEnvironment': sceneEnvironment,
      'primaryClassification': primaryClassification,
      'boundsWidth': boundsWidth,
      'boundsDepth': boundsDepth,
      'boundsHeight': boundsHeight,
      'entities': entities.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'motionTrajectory': motionTrajectory.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Scene3dDtoImpl extends Scene3dDto {
  _Scene3dDtoImpl({
    required String sceneEnvironment,
    required String primaryClassification,
    required double boundsWidth,
    required double boundsDepth,
    required double boundsHeight,
    required List<_i4s0qtgq.Scene3dEntityDto> entities,
    required List<_inkxl8g7.Scene3dPointDto> motionTrajectory,
  }) : super._(
         sceneEnvironment: sceneEnvironment,
         primaryClassification: primaryClassification,
         boundsWidth: boundsWidth,
         boundsDepth: boundsDepth,
         boundsHeight: boundsHeight,
         entities: entities,
         motionTrajectory: motionTrajectory,
       );

  /// Returns a shallow copy of this [Scene3dDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Scene3dDto copyWith({
    String? sceneEnvironment,
    String? primaryClassification,
    double? boundsWidth,
    double? boundsDepth,
    double? boundsHeight,
    List<_i4s0qtgq.Scene3dEntityDto>? entities,
    List<_inkxl8g7.Scene3dPointDto>? motionTrajectory,
  }) {
    return Scene3dDto(
      sceneEnvironment: sceneEnvironment ?? this.sceneEnvironment,
      primaryClassification:
          primaryClassification ?? this.primaryClassification,
      boundsWidth: boundsWidth ?? this.boundsWidth,
      boundsDepth: boundsDepth ?? this.boundsDepth,
      boundsHeight: boundsHeight ?? this.boundsHeight,
      entities: entities ?? this.entities.map((e0) => e0.copyWith()).toList(),
      motionTrajectory:
          motionTrajectory ??
          this.motionTrajectory.map((e0) => e0.copyWith()).toList(),
    );
  }
}
