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
import 'chat_message.dart' as _ivuncx2e;

/// Response from forensic AI chat including the new assistant reply and updated history.
abstract class ChatReplyDto
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ChatReplyDto._({
    required this.reply,
    required this.history,
  });

  factory ChatReplyDto({
    required _ivuncx2e.ChatMessage reply,
    required List<_ivuncx2e.ChatMessage> history,
  }) = _ChatReplyDtoImpl;

  factory ChatReplyDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return ChatReplyDto(
      reply: _ihncqksp.Protocol().deserialize<_ivuncx2e.ChatMessage>(
        jsonSerialization['reply'],
      ),
      history: _ihncqksp.Protocol().deserialize<List<_ivuncx2e.ChatMessage>>(
        jsonSerialization['history'],
      ),
    );
  }

  _ivuncx2e.ChatMessage reply;

  List<_ivuncx2e.ChatMessage> history;

  /// Returns a shallow copy of this [ChatReplyDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ChatReplyDto copyWith({
    _ivuncx2e.ChatMessage? reply,
    List<_ivuncx2e.ChatMessage>? history,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ChatReplyDto',
      'reply': reply.toJson(),
      'history': history.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ChatReplyDto',
      'reply': reply.toJsonForProtocol(),
      'history': history.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _ChatReplyDtoImpl extends ChatReplyDto {
  _ChatReplyDtoImpl({
    required _ivuncx2e.ChatMessage reply,
    required List<_ivuncx2e.ChatMessage> history,
  }) : super._(
         reply: reply,
         history: history,
       );

  /// Returns a shallow copy of this [ChatReplyDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ChatReplyDto copyWith({
    _ivuncx2e.ChatMessage? reply,
    List<_ivuncx2e.ChatMessage>? history,
  }) {
    return ChatReplyDto(
      reply: reply ?? this.reply.copyWith(),
      history: history ?? this.history.map((e0) => e0.copyWith()).toList(),
    );
  }
}
