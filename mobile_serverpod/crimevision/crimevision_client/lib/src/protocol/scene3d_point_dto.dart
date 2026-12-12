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

/// 3D coordinate point for suspect motion trajectory.
abstract class Scene3dPointDto
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Scene3dPointDto._({
    required this.x,
    required this.y,
    required this.z,
  });

  factory Scene3dPointDto({
    required double x,
    required double y,
    required double z,
  }) = _Scene3dPointDtoImpl;

  factory Scene3dPointDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return Scene3dPointDto(
      x: (jsonSerialization['x'] as num).toDouble(),
      y: (jsonSerialization['y'] as num).toDouble(),
      z: (jsonSerialization['z'] as num).toDouble(),
    );
  }

  double x;

  double y;

  double z;

  /// Returns a shallow copy of this [Scene3dPointDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Scene3dPointDto copyWith({
    double? x,
    double? y,
    double? z,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Scene3dPointDto',
      'x': x,
      'y': y,
      'z': z,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Scene3dPointDto',
      'x': x,
      'y': y,
      'z': z,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Scene3dPointDtoImpl extends Scene3dPointDto {
  _Scene3dPointDtoImpl({
    required double x,
    required double y,
    required double z,
  }) : super._(
         x: x,
         y: y,
         z: z,
       );

  /// Returns a shallow copy of this [Scene3dPointDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Scene3dPointDto copyWith({
    double? x,
    double? y,
    double? z,
  }) {
    return Scene3dPointDto(
      x: x ?? this.x,
      y: y ?? this.y,
      z: z ?? this.z,
    );
  }
}
