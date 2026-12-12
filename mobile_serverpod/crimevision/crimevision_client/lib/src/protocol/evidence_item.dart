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

/// Uploaded multimodal evidence item (image, video, audio) and its analysis JSON.
abstract class EvidenceItem
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  EvidenceItem._({
    this.id,
    required this.evidenceUid,
    required this.caseUid,
    required this.originalFilename,
    required this.storedFilename,
    required this.mediaType,
    required this.storagePath,
    required this.sizeBytes,
    required this.analysisJson,
    required this.createdAt,
  });

  factory EvidenceItem({
    int? id,
    required String evidenceUid,
    required String caseUid,
    required String originalFilename,
    required String storedFilename,
    required String mediaType,
    required String storagePath,
    required int sizeBytes,
    required String analysisJson,
    required DateTime createdAt,
  }) = _EvidenceItemImpl;

  factory EvidenceItem.fromJson(Map<String, dynamic> jsonSerialization) {
    return EvidenceItem(
      id: jsonSerialization['id'] as int?,
      evidenceUid: jsonSerialization['evidenceUid'] as String,
      caseUid: jsonSerialization['caseUid'] as String,
      originalFilename: jsonSerialization['originalFilename'] as String,
      storedFilename: jsonSerialization['storedFilename'] as String,
      mediaType: jsonSerialization['mediaType'] as String,
      storagePath: jsonSerialization['storagePath'] as String,
      sizeBytes: jsonSerialization['sizeBytes'] as int,
      analysisJson: jsonSerialization['analysisJson'] as String,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String evidenceUid;

  String caseUid;

  String originalFilename;

  String storedFilename;

  String mediaType;

  String storagePath;

  int sizeBytes;

  String analysisJson;

  DateTime createdAt;

  /// Returns a shallow copy of this [EvidenceItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  EvidenceItem copyWith({
    int? id,
    String? evidenceUid,
    String? caseUid,
    String? originalFilename,
    String? storedFilename,
    String? mediaType,
    String? storagePath,
    int? sizeBytes,
    String? analysisJson,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'EvidenceItem',
      if (id != null) 'id': id,
      'evidenceUid': evidenceUid,
      'caseUid': caseUid,
      'originalFilename': originalFilename,
      'storedFilename': storedFilename,
      'mediaType': mediaType,
      'storagePath': storagePath,
      'sizeBytes': sizeBytes,
      'analysisJson': analysisJson,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'EvidenceItem',
      if (id != null) 'id': id,
      'evidenceUid': evidenceUid,
      'caseUid': caseUid,
      'originalFilename': originalFilename,
      'storedFilename': storedFilename,
      'mediaType': mediaType,
      'storagePath': storagePath,
      'sizeBytes': sizeBytes,
      'analysisJson': analysisJson,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _EvidenceItemImpl extends EvidenceItem {
  _EvidenceItemImpl({
    int? id,
    required String evidenceUid,
    required String caseUid,
    required String originalFilename,
    required String storedFilename,
    required String mediaType,
    required String storagePath,
    required int sizeBytes,
    required String analysisJson,
    required DateTime createdAt,
  }) : super._(
         id: id,
         evidenceUid: evidenceUid,
         caseUid: caseUid,
         originalFilename: originalFilename,
         storedFilename: storedFilename,
         mediaType: mediaType,
         storagePath: storagePath,
         sizeBytes: sizeBytes,
         analysisJson: analysisJson,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [EvidenceItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  EvidenceItem copyWith({
    Object? id = _Undefined,
    String? evidenceUid,
    String? caseUid,
    String? originalFilename,
    String? storedFilename,
    String? mediaType,
    String? storagePath,
    int? sizeBytes,
    String? analysisJson,
    DateTime? createdAt,
  }) {
    return EvidenceItem(
      id: id is int? ? id : this.id,
      evidenceUid: evidenceUid ?? this.evidenceUid,
      caseUid: caseUid ?? this.caseUid,
      originalFilename: originalFilename ?? this.originalFilename,
      storedFilename: storedFilename ?? this.storedFilename,
      mediaType: mediaType ?? this.mediaType,
      storagePath: storagePath ?? this.storagePath,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      analysisJson: analysisJson ?? this.analysisJson,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
