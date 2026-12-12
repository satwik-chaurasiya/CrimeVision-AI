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

/// Persistent forensic investigation case owned by an authenticated user.
abstract class CaseRecord
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CaseRecord._({
    this.id,
    required this.caseUid,
    required this.ownerId,
    required this.title,
    required this.description,
    required this.status,
    required this.fusionJson,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CaseRecord({
    int? id,
    required String caseUid,
    required String ownerId,
    required String title,
    required String description,
    required String status,
    required String fusionJson,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _CaseRecordImpl;

  factory CaseRecord.fromJson(Map<String, dynamic> jsonSerialization) {
    return CaseRecord(
      id: jsonSerialization['id'] as int?,
      caseUid: jsonSerialization['caseUid'] as String,
      ownerId: jsonSerialization['ownerId'] as String,
      title: jsonSerialization['title'] as String,
      description: jsonSerialization['description'] as String,
      status: jsonSerialization['status'] as String,
      fusionJson: jsonSerialization['fusionJson'] as String,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      updatedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String caseUid;

  String ownerId;

  String title;

  String description;

  String status;

  String fusionJson;

  DateTime createdAt;

  DateTime updatedAt;

  /// Returns a shallow copy of this [CaseRecord]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CaseRecord copyWith({
    int? id,
    String? caseUid,
    String? ownerId,
    String? title,
    String? description,
    String? status,
    String? fusionJson,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CaseRecord',
      if (id != null) 'id': id,
      'caseUid': caseUid,
      'ownerId': ownerId,
      'title': title,
      'description': description,
      'status': status,
      'fusionJson': fusionJson,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CaseRecord',
      if (id != null) 'id': id,
      'caseUid': caseUid,
      'ownerId': ownerId,
      'title': title,
      'description': description,
      'status': status,
      'fusionJson': fusionJson,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CaseRecordImpl extends CaseRecord {
  _CaseRecordImpl({
    int? id,
    required String caseUid,
    required String ownerId,
    required String title,
    required String description,
    required String status,
    required String fusionJson,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         caseUid: caseUid,
         ownerId: ownerId,
         title: title,
         description: description,
         status: status,
         fusionJson: fusionJson,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [CaseRecord]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CaseRecord copyWith({
    Object? id = _Undefined,
    String? caseUid,
    String? ownerId,
    String? title,
    String? description,
    String? status,
    String? fusionJson,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CaseRecord(
      id: id is int? ? id : this.id,
      caseUid: caseUid ?? this.caseUid,
      ownerId: ownerId ?? this.ownerId,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      fusionJson: fusionJson ?? this.fusionJson,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
