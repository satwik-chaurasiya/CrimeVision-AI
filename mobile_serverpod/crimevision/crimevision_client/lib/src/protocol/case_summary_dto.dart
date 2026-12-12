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

/// Case record paired with its current evidence count for dashboard lists.
abstract class CaseSummaryDto
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CaseSummaryDto._({
    required this.caseRecord,
    required this.evidenceCount,
  });

  factory CaseSummaryDto({
    required _idzrrvre.CaseRecord caseRecord,
    required int evidenceCount,
  }) = _CaseSummaryDtoImpl;

  factory CaseSummaryDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return CaseSummaryDto(
      caseRecord: _ihncqksp.Protocol().deserialize<_idzrrvre.CaseRecord>(
        jsonSerialization['caseRecord'],
      ),
      evidenceCount: jsonSerialization['evidenceCount'] as int,
    );
  }

  _idzrrvre.CaseRecord caseRecord;

  int evidenceCount;

  /// Returns a shallow copy of this [CaseSummaryDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CaseSummaryDto copyWith({
    _idzrrvre.CaseRecord? caseRecord,
    int? evidenceCount,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CaseSummaryDto',
      'caseRecord': caseRecord.toJson(),
      'evidenceCount': evidenceCount,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CaseSummaryDto',
      'caseRecord': caseRecord.toJsonForProtocol(),
      'evidenceCount': evidenceCount,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _CaseSummaryDtoImpl extends CaseSummaryDto {
  _CaseSummaryDtoImpl({
    required _idzrrvre.CaseRecord caseRecord,
    required int evidenceCount,
  }) : super._(
         caseRecord: caseRecord,
         evidenceCount: evidenceCount,
       );

  /// Returns a shallow copy of this [CaseSummaryDto]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CaseSummaryDto copyWith({
    _idzrrvre.CaseRecord? caseRecord,
    int? evidenceCount,
  }) {
    return CaseSummaryDto(
      caseRecord: caseRecord ?? this.caseRecord.copyWith(),
      evidenceCount: evidenceCount ?? this.evidenceCount,
    );
  }
}
