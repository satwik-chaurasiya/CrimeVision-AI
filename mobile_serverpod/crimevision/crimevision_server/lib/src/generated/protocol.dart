/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:crimevision_server/src/generated/case_summary_dto.dart'
    as _ilbamo73;
import 'package:crimevision_server/src/generated/chat_message.dart'
    as _i8yf8lre;
import 'package:crimevision_server/src/generated/evidence_item.dart'
    as _iodkn4zm;
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
import 'analysis_progress_event.dart' as _i8llsfq0;
import 'case_bundle_dto.dart' as _ii5p7aob;
import 'case_record.dart' as _idzrrvre;
import 'case_summary_dto.dart' as _iri04kpj;
import 'chat_message.dart' as _ivuncx2e;
import 'chat_reply_dto.dart' as _i1rjnldj;
import 'classification_probability_dto.dart' as _isvj6qzh;
import 'contact_submission.dart' as _iuqubkin;
import 'evidence_item.dart' as _idvtj3i7;
import 'fusion_result_dto.dart' as _izdqldy6;
import 'greetings/greeting.dart' as _izw8z7ou;
import 'hypothesis_dto.dart' as _i8dwsqqg;
import 'scene3d_dto.dart' as _ikbxqf0u;
import 'scene3d_entity_dto.dart' as _i4s0qtgq;
import 'scene3d_point_dto.dart' as _inkxl8g7;
import 'timeline_event_dto.dart' as _id7pqxsk;
export 'analysis_progress_event.dart';
export 'case_bundle_dto.dart';
export 'case_record.dart';
export 'case_summary_dto.dart';
export 'chat_message.dart';
export 'chat_reply_dto.dart';
export 'classification_probability_dto.dart';
export 'contact_submission.dart';
export 'evidence_item.dart';
export 'fusion_result_dto.dart';
export 'greetings/greeting.dart';
export 'hypothesis_dto.dart';
export 'scene3d_dto.dart';
export 'scene3d_entity_dto.dart';
export 'scene3d_point_dto.dart';
export 'timeline_event_dto.dart';

class Protocol extends _is.DatabaseSerializationManager
    implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _is.ProtocolDeserialization get deserializationMetadata =>
      _is.ProtocolDeserialization.cached(
        this,
        types: const [
          _is.getType<_i8llsfq0.AnalysisProgressEvent>,
          _is.getType<_ii5p7aob.CaseBundleDto>,
          _is.getType<_idzrrvre.CaseRecord>,
          _is.getType<_iri04kpj.CaseSummaryDto>,
          _is.getType<_ivuncx2e.ChatMessage>,
          _is.getType<_i1rjnldj.ChatReplyDto>,
          _is.getType<_isvj6qzh.ClassificationProbabilityDto>,
          _is.getType<_iuqubkin.ContactSubmission>,
          _is.getType<_idvtj3i7.EvidenceItem>,
          _is.getType<_izdqldy6.FusionResultDto>,
          _is.getType<_izw8z7ou.Greeting>,
          _is.getType<_i8dwsqqg.HypothesisDto>,
          _is.getType<_ikbxqf0u.Scene3dDto>,
          _is.getType<_i4s0qtgq.Scene3dEntityDto>,
          _is.getType<_inkxl8g7.Scene3dPointDto>,
          _is.getType<_id7pqxsk.TimelineEventDto>,
          _is.getType<_i8llsfq0.AnalysisProgressEvent?>,
          _is.getType<_ii5p7aob.CaseBundleDto?>,
          _is.getType<_idzrrvre.CaseRecord?>,
          _is.getType<_iri04kpj.CaseSummaryDto?>,
          _is.getType<_ivuncx2e.ChatMessage?>,
          _is.getType<_i1rjnldj.ChatReplyDto?>,
          _is.getType<_isvj6qzh.ClassificationProbabilityDto?>,
          _is.getType<_iuqubkin.ContactSubmission?>,
          _is.getType<_idvtj3i7.EvidenceItem?>,
          _is.getType<_izdqldy6.FusionResultDto?>,
          _is.getType<_izw8z7ou.Greeting?>,
          _is.getType<_i8dwsqqg.HypothesisDto?>,
          _is.getType<_ikbxqf0u.Scene3dDto?>,
          _is.getType<_i4s0qtgq.Scene3dEntityDto?>,
          _is.getType<_inkxl8g7.Scene3dPointDto?>,
          _is.getType<_id7pqxsk.TimelineEventDto?>,
          _is.getType<List<_idvtj3i7.EvidenceItem>>,
          _is.getType<List<_ivuncx2e.ChatMessage>>,
          _is.getType<List<String>>,
          _is.getType<List<_isvj6qzh.ClassificationProbabilityDto>>,
          _is.getType<List<_id7pqxsk.TimelineEventDto>>,
          _is.getType<List<_i8dwsqqg.HypothesisDto>>,
          _is.getType<List<_i4s0qtgq.Scene3dEntityDto>>,
          _is.getType<List<_inkxl8g7.Scene3dPointDto>>,
          _is.getType<List<_ilbamo73.CaseSummaryDto>>,
          _is.getType<List<_i8yf8lre.ChatMessage>>,
          _is.getType<List<_iodkn4zm.EvidenceItem>>,
        ],
        modules: const [
          _iais.Protocol.new,
          _iacs.Protocol.new,
          _isp.Protocol.new,
        ],
        classNames: const [
          'AnalysisProgressEvent',
          'CaseBundleDto',
          'CaseRecord',
          'CaseSummaryDto',
          'ChatMessage',
          'ChatReplyDto',
          'ClassificationProbabilityDto',
          'ContactSubmission',
          'EvidenceItem',
          'FusionResultDto',
          'Greeting',
          'HypothesisDto',
          'Scene3dDto',
          'Scene3dEntityDto',
          'Scene3dPointDto',
          'TimelineEventDto',
        ],
      );

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._iais.Protocol().getOwnTableDefinitions(),
    ..._iacs.Protocol().getOwnTableDefinitions(),
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'cases',
      dartName: 'CaseRecord',
      schema: 'public',
      module: 'crimevision',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'caseUid',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'ownerId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'title',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'description',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'fusionJson',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'case_uid_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'caseUid',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'case_owner_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'ownerId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'chat_messages',
      dartName: 'ChatMessage',
      schema: 'public',
      module: 'crimevision',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'caseUid',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'role',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'content',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'citations',
          columnType: _isp.ColumnType.json,
          isNullable: false,
          dartType: 'List<String>',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'chat_case_uid_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'caseUid',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'contact_submissions',
      dartName: 'ContactSubmission',
      schema: 'public',
      module: 'crimevision',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'email',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'subject',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'message',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'evidence_items',
      dartName: 'EvidenceItem',
      schema: 'public',
      module: 'crimevision',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'evidenceUid',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'caseUid',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'originalFilename',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'storedFilename',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'mediaType',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'storagePath',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'sizeBytes',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'analysisJson',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'evidence_uid_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'evidenceUid',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'evidence_case_uid_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'caseUid',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
  ];

  static String? getClassNameFromObjectJson(dynamic data) =>
      _is.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _is.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _is.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _i8llsfq0.AnalysisProgressEvent) {
      return _i8llsfq0.AnalysisProgressEvent.fromJson(data) as T;
    }
    if (t == _ii5p7aob.CaseBundleDto) {
      return _ii5p7aob.CaseBundleDto.fromJson(data) as T;
    }
    if (t == _idzrrvre.CaseRecord) {
      return _idzrrvre.CaseRecord.fromJson(data) as T;
    }
    if (t == _iri04kpj.CaseSummaryDto) {
      return _iri04kpj.CaseSummaryDto.fromJson(data) as T;
    }
    if (t == _ivuncx2e.ChatMessage) {
      return _ivuncx2e.ChatMessage.fromJson(data) as T;
    }
    if (t == _i1rjnldj.ChatReplyDto) {
      return _i1rjnldj.ChatReplyDto.fromJson(data) as T;
    }
    if (t == _isvj6qzh.ClassificationProbabilityDto) {
      return _isvj6qzh.ClassificationProbabilityDto.fromJson(data) as T;
    }
    if (t == _iuqubkin.ContactSubmission) {
      return _iuqubkin.ContactSubmission.fromJson(data) as T;
    }
    if (t == _idvtj3i7.EvidenceItem) {
      return _idvtj3i7.EvidenceItem.fromJson(data) as T;
    }
    if (t == _izdqldy6.FusionResultDto) {
      return _izdqldy6.FusionResultDto.fromJson(data) as T;
    }
    if (t == _izw8z7ou.Greeting) {
      return _izw8z7ou.Greeting.fromJson(data) as T;
    }
    if (t == _i8dwsqqg.HypothesisDto) {
      return _i8dwsqqg.HypothesisDto.fromJson(data) as T;
    }
    if (t == _ikbxqf0u.Scene3dDto) {
      return _ikbxqf0u.Scene3dDto.fromJson(data) as T;
    }
    if (t == _i4s0qtgq.Scene3dEntityDto) {
      return _i4s0qtgq.Scene3dEntityDto.fromJson(data) as T;
    }
    if (t == _inkxl8g7.Scene3dPointDto) {
      return _inkxl8g7.Scene3dPointDto.fromJson(data) as T;
    }
    if (t == _id7pqxsk.TimelineEventDto) {
      return _id7pqxsk.TimelineEventDto.fromJson(data) as T;
    }
    if (t == _is.getType<_i8llsfq0.AnalysisProgressEvent?>()) {
      return (data != null
              ? _i8llsfq0.AnalysisProgressEvent.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_ii5p7aob.CaseBundleDto?>()) {
      return (data != null ? _ii5p7aob.CaseBundleDto.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_idzrrvre.CaseRecord?>()) {
      return (data != null ? _idzrrvre.CaseRecord.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iri04kpj.CaseSummaryDto?>()) {
      return (data != null ? _iri04kpj.CaseSummaryDto.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ivuncx2e.ChatMessage?>()) {
      return (data != null ? _ivuncx2e.ChatMessage.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i1rjnldj.ChatReplyDto?>()) {
      return (data != null ? _i1rjnldj.ChatReplyDto.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_isvj6qzh.ClassificationProbabilityDto?>()) {
      return (data != null
              ? _isvj6qzh.ClassificationProbabilityDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_iuqubkin.ContactSubmission?>()) {
      return (data != null ? _iuqubkin.ContactSubmission.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_idvtj3i7.EvidenceItem?>()) {
      return (data != null ? _idvtj3i7.EvidenceItem.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_izdqldy6.FusionResultDto?>()) {
      return (data != null ? _izdqldy6.FusionResultDto.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i8dwsqqg.HypothesisDto?>()) {
      return (data != null ? _i8dwsqqg.HypothesisDto.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ikbxqf0u.Scene3dDto?>()) {
      return (data != null ? _ikbxqf0u.Scene3dDto.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i4s0qtgq.Scene3dEntityDto?>()) {
      return (data != null ? _i4s0qtgq.Scene3dEntityDto.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_inkxl8g7.Scene3dPointDto?>()) {
      return (data != null ? _inkxl8g7.Scene3dPointDto.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_id7pqxsk.TimelineEventDto?>()) {
      return (data != null ? _id7pqxsk.TimelineEventDto.fromJson(data) : null)
          as T;
    }
    if (t == List<_idvtj3i7.EvidenceItem>) {
      return (data as List)
              .map((e) => deserialize<_idvtj3i7.EvidenceItem>(e))
              .toList()
          as T;
    }
    if (t == List<_ivuncx2e.ChatMessage>) {
      return (data as List)
              .map((e) => deserialize<_ivuncx2e.ChatMessage>(e))
              .toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_isvj6qzh.ClassificationProbabilityDto>) {
      return (data as List)
              .map(
                (e) => deserialize<_isvj6qzh.ClassificationProbabilityDto>(e),
              )
              .toList()
          as T;
    }
    if (t == List<_id7pqxsk.TimelineEventDto>) {
      return (data as List)
              .map((e) => deserialize<_id7pqxsk.TimelineEventDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i8dwsqqg.HypothesisDto>) {
      return (data as List)
              .map((e) => deserialize<_i8dwsqqg.HypothesisDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i4s0qtgq.Scene3dEntityDto>) {
      return (data as List)
              .map((e) => deserialize<_i4s0qtgq.Scene3dEntityDto>(e))
              .toList()
          as T;
    }
    if (t == List<_inkxl8g7.Scene3dPointDto>) {
      return (data as List)
              .map((e) => deserialize<_inkxl8g7.Scene3dPointDto>(e))
              .toList()
          as T;
    }
    if (t == List<_ilbamo73.CaseSummaryDto>) {
      return (data as List)
              .map((e) => deserialize<_ilbamo73.CaseSummaryDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i8yf8lre.ChatMessage>) {
      return (data as List)
              .map((e) => deserialize<_i8yf8lre.ChatMessage>(e))
              .toList()
          as T;
    }
    if (t == List<_iodkn4zm.EvidenceItem>) {
      return (data as List)
              .map((e) => deserialize<_iodkn4zm.EvidenceItem>(e))
              .toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _is.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _i8llsfq0.AnalysisProgressEvent => 'AnalysisProgressEvent',
      _ii5p7aob.CaseBundleDto => 'CaseBundleDto',
      _idzrrvre.CaseRecord => 'CaseRecord',
      _iri04kpj.CaseSummaryDto => 'CaseSummaryDto',
      _ivuncx2e.ChatMessage => 'ChatMessage',
      _i1rjnldj.ChatReplyDto => 'ChatReplyDto',
      _isvj6qzh.ClassificationProbabilityDto => 'ClassificationProbabilityDto',
      _iuqubkin.ContactSubmission => 'ContactSubmission',
      _idvtj3i7.EvidenceItem => 'EvidenceItem',
      _izdqldy6.FusionResultDto => 'FusionResultDto',
      _izw8z7ou.Greeting => 'Greeting',
      _i8dwsqqg.HypothesisDto => 'HypothesisDto',
      _ikbxqf0u.Scene3dDto => 'Scene3dDto',
      _i4s0qtgq.Scene3dEntityDto => 'Scene3dEntityDto',
      _inkxl8g7.Scene3dPointDto => 'Scene3dPointDto',
      _id7pqxsk.TimelineEventDto => 'TimelineEventDto',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('crimevision.', '');
    }

    switch (data) {
      case _i8llsfq0.AnalysisProgressEvent():
        return 'AnalysisProgressEvent';
      case _ii5p7aob.CaseBundleDto():
        return 'CaseBundleDto';
      case _idzrrvre.CaseRecord():
        return 'CaseRecord';
      case _iri04kpj.CaseSummaryDto():
        return 'CaseSummaryDto';
      case _ivuncx2e.ChatMessage():
        return 'ChatMessage';
      case _i1rjnldj.ChatReplyDto():
        return 'ChatReplyDto';
      case _isvj6qzh.ClassificationProbabilityDto():
        return 'ClassificationProbabilityDto';
      case _iuqubkin.ContactSubmission():
        return 'ContactSubmission';
      case _idvtj3i7.EvidenceItem():
        return 'EvidenceItem';
      case _izdqldy6.FusionResultDto():
        return 'FusionResultDto';
      case _izw8z7ou.Greeting():
        return 'Greeting';
      case _i8dwsqqg.HypothesisDto():
        return 'HypothesisDto';
      case _ikbxqf0u.Scene3dDto():
        return 'Scene3dDto';
      case _i4s0qtgq.Scene3dEntityDto():
        return 'Scene3dEntityDto';
      case _inkxl8g7.Scene3dPointDto():
        return 'Scene3dPointDto';
      case _id7pqxsk.TimelineEventDto():
        return 'TimelineEventDto';
    }
    className = _iais.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacs.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'AnalysisProgressEvent') {
      return deserialize<_i8llsfq0.AnalysisProgressEvent>(data['data']);
    }
    if (dataClassName == 'CaseBundleDto') {
      return deserialize<_ii5p7aob.CaseBundleDto>(data['data']);
    }
    if (dataClassName == 'CaseRecord') {
      return deserialize<_idzrrvre.CaseRecord>(data['data']);
    }
    if (dataClassName == 'CaseSummaryDto') {
      return deserialize<_iri04kpj.CaseSummaryDto>(data['data']);
    }
    if (dataClassName == 'ChatMessage') {
      return deserialize<_ivuncx2e.ChatMessage>(data['data']);
    }
    if (dataClassName == 'ChatReplyDto') {
      return deserialize<_i1rjnldj.ChatReplyDto>(data['data']);
    }
    if (dataClassName == 'ClassificationProbabilityDto') {
      return deserialize<_isvj6qzh.ClassificationProbabilityDto>(data['data']);
    }
    if (dataClassName == 'ContactSubmission') {
      return deserialize<_iuqubkin.ContactSubmission>(data['data']);
    }
    if (dataClassName == 'EvidenceItem') {
      return deserialize<_idvtj3i7.EvidenceItem>(data['data']);
    }
    if (dataClassName == 'FusionResultDto') {
      return deserialize<_izdqldy6.FusionResultDto>(data['data']);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_izw8z7ou.Greeting>(data['data']);
    }
    if (dataClassName == 'HypothesisDto') {
      return deserialize<_i8dwsqqg.HypothesisDto>(data['data']);
    }
    if (dataClassName == 'Scene3dDto') {
      return deserialize<_ikbxqf0u.Scene3dDto>(data['data']);
    }
    if (dataClassName == 'Scene3dEntityDto') {
      return deserialize<_i4s0qtgq.Scene3dEntityDto>(data['data']);
    }
    if (dataClassName == 'Scene3dPointDto') {
      return deserialize<_inkxl8g7.Scene3dPointDto>(data['data']);
    }
    if (dataClassName == 'TimelineEventDto') {
      return deserialize<_id7pqxsk.TimelineEventDto>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iais.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacs.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(10),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iais.Protocol().registerHostProtocol('crimevision', this);
    _iacs.Protocol().registerHostProtocol('crimevision', this);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _iais.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _iacs.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _idzrrvre.CaseRecord:
        return _idzrrvre.CaseRecord.t;
      case _ivuncx2e.ChatMessage:
        return _ivuncx2e.ChatMessage.t;
      case _iuqubkin.ContactSubmission:
        return _iuqubkin.ContactSubmission.t;
      case _idvtj3i7.EvidenceItem:
        return _idvtj3i7.EvidenceItem.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

  @override
  String getModuleName() => 'crimevision';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iais.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacs.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
