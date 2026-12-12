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

/// 3D spatial entity detected in scene reconstruction.
abstract class Scene3dEntityDto
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Scene3dEntityDto._({
    required this.id,
    required this.label,
    required this.category,
    required this.x,
    required this.y,
    required this.z,
    required this.width,
    required this.height,
    required this.depth,
    required this.confidence,
    required this.source,
  });

  factory Scene3dEntityDto({
    required String id,
    required String label,
    required String category,
    required double x,
    required double y,
    required double z,
    required double width,
    required double height,
    required double depth,
    required double confidence,
    required String source,
  }) = _Scene3dEntityDtoImpl;

  factory Scene3dEntityDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return Scene3dEntityDto(
      id: jsonSerialization['id'] as String,
      label: jsonSerialization['label'] as String,
      category: jsonSerialization['category'] as String,
      x: (jsonSerialization['x'] as num).toDouble(),
      y: (jsonSerialization['y'] as num).toDouble(),
      z: (jsonSerialization['z'] as num).toDouble(),
      width: (jsonSerialization['width'] as num).toDouble(),
      height: (jsonSerialization['height'] as num).toDouble(),
      depth: (jsonSerialization['depth'] as num).toDouble(),
      confidence: (jsonSerialization['confidence'] as num).toDouble(),
      source: jsonSerialization['source'] as String,
    );
  }

  String id;

  String label;

  String category;

  double x;

  double y;

  double z;

  double width;

  double height;

  double depth;

  double confidence;

  String source;

  /// Returns a shallow copy of this [Scene3dEntityDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Scene3dEntityDto copyWith({
    String? id,
    String? label,
    String? category,
    double? x,
    double? y,
    double? z,
    double? width,
    double? height,
    double? depth,
    double? confidence,
    String? source,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Scene3dEntityDto',
      'id': id,
      'label': label,
      'category': category,
      'x': x,
      'y': y,
      'z': z,
      'width': width,
      'height': height,
      'depth': depth,
      'confidence': confidence,
      'source': source,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Scene3dEntityDto',
      'id': id,
      'label': label,
      'category': category,
      'x': x,
      'y': y,
      'z': z,
      'width': width,
      'height': height,
      'depth': depth,
      'confidence': confidence,
      'source': source,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Scene3dEntityDtoImpl extends Scene3dEntityDto {
  _Scene3dEntityDtoImpl({
    required String id,
    required String label,
    required String category,
    required double x,
    required double y,
    required double z,
    required double width,
    required double height,
    required double depth,
    required double confidence,
    required String source,
  }) : super._(
         id: id,
         label: label,
         category: category,
         x: x,
         y: y,
         z: z,
         width: width,
         height: height,
         depth: depth,
         confidence: confidence,
         source: source,
       );

  /// Returns a shallow copy of this [Scene3dEntityDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Scene3dEntityDto copyWith({
    String? id,
    String? label,
    String? category,
    double? x,
    double? y,
    double? z,
    double? width,
    double? height,
    double? depth,
    double? confidence,
    String? source,
  }) {
    return Scene3dEntityDto(
      id: id ?? this.id,
      label: label ?? this.label,
      category: category ?? this.category,
      x: x ?? this.x,
      y: y ?? this.y,
      z: z ?? this.z,
      width: width ?? this.width,
      height: height ?? this.height,
      depth: depth ?? this.depth,
      confidence: confidence ?? this.confidence,
      source: source ?? this.source,
    );
  }
}
