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

/// Persistent forensic chat turn tied to a specific case.
abstract class ChatMessage
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ChatMessage._({
    this.id,
    required this.caseUid,
    required this.role,
    required this.content,
    required this.citations,
    required this.createdAt,
  });

  factory ChatMessage({
    int? id,
    required String caseUid,
    required String role,
    required String content,
    required List<String> citations,
    required DateTime createdAt,
  }) = _ChatMessageImpl;

  factory ChatMessage.fromJson(Map<String, dynamic> jsonSerialization) {
    return ChatMessage(
      id: jsonSerialization['id'] as int?,
      caseUid: jsonSerialization['caseUid'] as String,
      role: jsonSerialization['role'] as String,
      content: jsonSerialization['content'] as String,
      citations: _ihncqksp.Protocol().deserialize<List<String>>(
        jsonSerialization['citations'],
      ),
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String caseUid;

  String role;

  String content;

  List<String> citations;

  DateTime createdAt;

  /// Returns a shallow copy of this [ChatMessage]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ChatMessage copyWith({
    int? id,
    String? caseUid,
    String? role,
    String? content,
    List<String>? citations,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ChatMessage',
      if (id != null) 'id': id,
      'caseUid': caseUid,
      'role': role,
      'content': content,
      'citations': citations.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ChatMessage',
      if (id != null) 'id': id,
      'caseUid': caseUid,
      'role': role,
      'content': content,
      'citations': citations.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ChatMessageImpl extends ChatMessage {
  _ChatMessageImpl({
    int? id,
    required String caseUid,
    required String role,
    required String content,
    required List<String> citations,
    required DateTime createdAt,
  }) : super._(
         id: id,
         caseUid: caseUid,
         role: role,
         content: content,
         citations: citations,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [ChatMessage]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ChatMessage copyWith({
    Object? id = _Undefined,
    String? caseUid,
    String? role,
    String? content,
    List<String>? citations,
    DateTime? createdAt,
  }) {
    return ChatMessage(
      id: id is int? ? id : this.id,
      caseUid: caseUid ?? this.caseUid,
      role: role ?? this.role,
      content: content ?? this.content,
      citations: citations ?? this.citations.map((e0) => e0).toList(),
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
