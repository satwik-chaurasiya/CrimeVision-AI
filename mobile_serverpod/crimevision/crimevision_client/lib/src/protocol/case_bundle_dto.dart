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
import 'case_record.dart' as _idzrrvre;
import 'chat_message.dart' as _ivuncx2e;
import 'evidence_item.dart' as _idvtj3i7;
import 'fusion_result_dto.dart' as _izdqldy6;

/// Complete case intelligence bundle returned to the mobile application.
abstract class CaseBundleDto
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CaseBundleDto._({
    required this.caseRecord,
    required this.evidence,
    required this.chatHistory,
    this.fusion,
  });

  factory CaseBundleDto({
    required _idzrrvre.CaseRecord caseRecord,
    required List<_idvtj3i7.EvidenceItem> evidence,
    required List<_ivuncx2e.ChatMessage> chatHistory,
    _izdqldy6.FusionResultDto? fusion,
  }) = _CaseBundleDtoImpl;

  factory CaseBundleDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return CaseBundleDto(
      caseRecord: _ihncqksp.Protocol().deserialize<_idzrrvre.CaseRecord>(
        jsonSerialization['caseRecord'],
      ),
      evidence: _ihncqksp.Protocol().deserialize<List<_idvtj3i7.EvidenceItem>>(
        jsonSerialization['evidence'],
      ),
      chatHistory: _ihncqksp.Protocol()
          .deserialize<List<_ivuncx2e.ChatMessage>>(
            jsonSerialization['chatHistory'],
          ),
      fusion: jsonSerialization['fusion'] == null
          ? null
          : _ihncqksp.Protocol().deserialize<_izdqldy6.FusionResultDto>(
              jsonSerialization['fusion'],
            ),
    );
  }

  _idzrrvre.CaseRecord caseRecord;

  List<_idvtj3i7.EvidenceItem> evidence;

  List<_ivuncx2e.ChatMessage> chatHistory;

  _izdqldy6.FusionResultDto? fusion;

  /// Returns a shallow copy of this [CaseBundleDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CaseBundleDto copyWith({
    _idzrrvre.CaseRecord? caseRecord,
    List<_idvtj3i7.EvidenceItem>? evidence,
    List<_ivuncx2e.ChatMessage>? chatHistory,
    _izdqldy6.FusionResultDto? fusion = const _UndefinedCaseBundleDto$fusion(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CaseBundleDto',
      'caseRecord': caseRecord.toJson(),
      'evidence': evidence.toJson(valueToJson: (v) => v.toJson()),
      'chatHistory': chatHistory.toJson(valueToJson: (v) => v.toJson()),
      if (fusion != null) 'fusion': fusion?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CaseBundleDto',
      'caseRecord': caseRecord.toJsonForProtocol(),
      'evidence': evidence.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'chatHistory': chatHistory.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      if (fusion != null) 'fusion': fusion?.toJsonForProtocol(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _UndefinedCaseBundleDto$fusion extends _isc.UndefinedSentinel
    implements _izdqldy6.FusionResultDto {
  const _UndefinedCaseBundleDto$fusion();
}

class _CaseBundleDtoImpl extends CaseBundleDto {
  _CaseBundleDtoImpl({
    required _idzrrvre.CaseRecord caseRecord,
    required List<_idvtj3i7.EvidenceItem> evidence,
    required List<_ivuncx2e.ChatMessage> chatHistory,
    _izdqldy6.FusionResultDto? fusion,
  }) : super._(
         caseRecord: caseRecord,
         evidence: evidence,
         chatHistory: chatHistory,
         fusion: fusion,
       );

  /// Returns a shallow copy of this [CaseBundleDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CaseBundleDto copyWith({
    _idzrrvre.CaseRecord? caseRecord,
    List<_idvtj3i7.EvidenceItem>? evidence,
    List<_ivuncx2e.ChatMessage>? chatHistory,
    _izdqldy6.FusionResultDto? fusion = const _UndefinedCaseBundleDto$fusion(),
  }) {
    return CaseBundleDto(
      caseRecord: caseRecord ?? this.caseRecord.copyWith(),
      evidence: evidence ?? this.evidence.map((e0) => e0.copyWith()).toList(),
      chatHistory:
          chatHistory ?? this.chatHistory.map((e0) => e0.copyWith()).toList(),
      fusion: fusion is _isc.UndefinedSentinel
          ? this.fusion?.copyWith()
          : fusion,
    );
  }
}
