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
import 'dart:typed_data' as _idt;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
import '../auth/email_idp_endpoint.dart' as _iuc1hd5t;
import '../auth/jwt_refresh_endpoint.dart' as _inwq3ztq;
import '../endpoints/analysis_endpoint.dart' as _i0sl0qub;
import '../endpoints/cases_endpoint.dart' as _icnn8uiw;
import '../endpoints/chat_endpoint.dart' as _ihc7hrsa;
import '../endpoints/contact_endpoint.dart' as _iioqm6zp;
import '../endpoints/evidence_endpoint.dart' as _i2cvsm7u;
import '../endpoints/report_endpoint.dart' as _i90z2r7i;
import '../greetings/greeting_endpoint.dart' as _il624ik7;

class Endpoints extends _is.EndpointDispatch {
  @override
  void initializeEndpoints(_is.Server server) {
    initializeOwnEndpoints(server);
    modules['serverpod_auth_idp'] = _iais.Endpoints()
      ..initializeOwnEndpoints(server);
    modules['serverpod_auth_core'] = _iacs.Endpoints()
      ..initializeOwnEndpoints(server);
  }

  @override
  void initializeOwnEndpoints(_is.Server server) {
    var endpoints = <String, _is.Endpoint>{
      'emailIdp': _iuc1hd5t.EmailIdpEndpoint()
        ..initialize(
          server,
          'emailIdp',
          null,
        ),
      'jwtRefresh': _inwq3ztq.JwtRefreshEndpoint()
        ..initialize(
          server,
          'jwtRefresh',
          null,
        ),
      'analysis': _i0sl0qub.AnalysisEndpoint()
        ..initialize(
          server,
          'analysis',
          null,
        ),
      'cases': _icnn8uiw.CasesEndpoint()
        ..initialize(
          server,
          'cases',
          null,
        ),
      'chat': _ihc7hrsa.ChatEndpoint()
        ..initialize(
          server,
          'chat',
          null,
        ),
      'contact': _iioqm6zp.ContactEndpoint()
        ..initialize(
          server,
          'contact',
          null,
        ),
      'evidence': _i2cvsm7u.EvidenceEndpoint()
        ..initialize(
          server,
          'evidence',
          null,
        ),
      'report': _i90z2r7i.ReportEndpoint()
        ..initialize(
          server,
          'report',
          null,
        ),
      'greeting': _il624ik7.GreetingEndpoint()
        ..initialize(
          server,
          'greeting',
          null,
        ),
    };
    connectors['emailIdp'] = _is.EndpointConnector(
      name: 'emailIdp',
      endpoint: endpoints['emailIdp']!,
      methodConnectors: {
        'login': _is.MethodConnector(
          name: 'login',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(
              name: 'password',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint).login(
                    session,
                    email: params['email'],
                    password: params['password'],
                  ),
        ),
        'startRegistration': _is.MethodConnector(
          name: 'startRegistration',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .startRegistration(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyRegistrationCode': _is.MethodConnector(
          name: 'verifyRegistrationCode',
          params: {
            'accountRequestId': _is.ParameterDescription(
              name: 'accountRequestId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _is.ParameterDescription(
              name: 'verificationCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .verifyRegistrationCode(
                    session,
                    accountRequestId: params['accountRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishRegistration': _is.MethodConnector(
          name: 'finishRegistration',
          params: {
            'registrationToken': _is.ParameterDescription(
              name: 'registrationToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(
              name: 'password',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishRegistration(
                    session,
                    registrationToken: params['registrationToken'],
                    password: params['password'],
                  ),
        ),
        'startPasswordReset': _is.MethodConnector(
          name: 'startPasswordReset',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .startPasswordReset(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyPasswordResetCode': _is.MethodConnector(
          name: 'verifyPasswordResetCode',
          params: {
            'passwordResetRequestId': _is.ParameterDescription(
              name: 'passwordResetRequestId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _is.ParameterDescription(
              name: 'verificationCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .verifyPasswordResetCode(
                    session,
                    passwordResetRequestId: params['passwordResetRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishPasswordReset': _is.MethodConnector(
          name: 'finishPasswordReset',
          params: {
            'finishPasswordResetToken': _is.ParameterDescription(
              name: 'finishPasswordResetToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'newPassword': _is.ParameterDescription(
              name: 'newPassword',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishPasswordReset(
                    session,
                    finishPasswordResetToken:
                        params['finishPasswordResetToken'],
                    newPassword: params['newPassword'],
                  ),
        ),
        'hasAccount': _is.MethodConnector(
          name: 'hasAccount',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .hasAccount(session),
        ),
      },
    );
    connectors['jwtRefresh'] = _is.EndpointConnector(
      name: 'jwtRefresh',
      endpoint: endpoints['jwtRefresh']!,
      methodConnectors: {
        'refreshAccessToken': _is.MethodConnector(
          name: 'refreshAccessToken',
          params: {
            'refreshToken': _is.ParameterDescription(
              name: 'refreshToken',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['jwtRefresh'] as _inwq3ztq.JwtRefreshEndpoint)
                      .refreshAccessToken(
                        session,
                        refreshToken: params['refreshToken'],
                      ),
        ),
      },
    );
    connectors['analysis'] = _is.EndpointConnector(
      name: 'analysis',
      endpoint: endpoints['analysis']!,
      methodConnectors: {
        'processCase': _is.MethodConnector(
          name: 'processCase',
          params: {
            'caseUid': _is.ParameterDescription(
              name: 'caseUid',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'witnessTranscript': _is.ParameterDescription(
              name: 'witnessTranscript',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'force': _is.ParameterDescription(
              name: 'force',
              type: _is.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['analysis'] as _i0sl0qub.AnalysisEndpoint)
                  .processCase(
                    session,
                    params['caseUid'],
                    witnessTranscript: params['witnessTranscript'],
                    force: params['force'],
                  ),
        ),
        'watchCaseAnalysis': _is.MethodStreamConnector(
          name: 'watchCaseAnalysis',
          params: {
            'caseUid': _is.ParameterDescription(
              name: 'caseUid',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'witnessTranscript': _is.ParameterDescription(
              name: 'witnessTranscript',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'force': _is.ParameterDescription(
              name: 'force',
              type: _is.getType<bool>(),
              nullable: false,
            ),
          },
          streamParams: {},
          returnType: _is.MethodStreamReturnType.streamType,
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
                Map<String, Stream> streamParams,
              ) => (endpoints['analysis'] as _i0sl0qub.AnalysisEndpoint)
                  .watchCaseAnalysis(
                    session,
                    params['caseUid'],
                    witnessTranscript: params['witnessTranscript'],
                    force: params['force'],
                  ),
        ),
      },
    );
    connectors['cases'] = _is.EndpointConnector(
      name: 'cases',
      endpoint: endpoints['cases']!,
      methodConnectors: {
        'listCases': _is.MethodConnector(
          name: 'listCases',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['cases'] as _icnn8uiw.CasesEndpoint)
                  .listCases(session),
        ),
        'createCase': _is.MethodConnector(
          name: 'createCase',
          params: {
            'title': _is.ParameterDescription(
              name: 'title',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'description': _is.ParameterDescription(
              name: 'description',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['cases'] as _icnn8uiw.CasesEndpoint).createCase(
                    session,
                    params['title'],
                    params['description'],
                  ),
        ),
        'deleteCase': _is.MethodConnector(
          name: 'deleteCase',
          params: {
            'caseUid': _is.ParameterDescription(
              name: 'caseUid',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['cases'] as _icnn8uiw.CasesEndpoint).deleteCase(
                    session,
                    params['caseUid'],
                  ),
        ),
        'getCaseBundle': _is.MethodConnector(
          name: 'getCaseBundle',
          params: {
            'caseUid': _is.ParameterDescription(
              name: 'caseUid',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['cases'] as _icnn8uiw.CasesEndpoint).getCaseBundle(
                    session,
                    params['caseUid'],
                  ),
        ),
        'createDemoCase': _is.MethodConnector(
          name: 'createDemoCase',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['cases'] as _icnn8uiw.CasesEndpoint)
                  .createDemoCase(session),
        ),
      },
    );
    connectors['chat'] = _is.EndpointConnector(
      name: 'chat',
      endpoint: endpoints['chat']!,
      methodConnectors: {
        'getHistory': _is.MethodConnector(
          name: 'getHistory',
          params: {
            'caseUid': _is.ParameterDescription(
              name: 'caseUid',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['chat'] as _ihc7hrsa.ChatEndpoint).getHistory(
                    session,
                    params['caseUid'],
                  ),
        ),
        'sendMessage': _is.MethodConnector(
          name: 'sendMessage',
          params: {
            'caseUid': _is.ParameterDescription(
              name: 'caseUid',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'message': _is.ParameterDescription(
              name: 'message',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'mode': _is.ParameterDescription(
              name: 'mode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['chat'] as _ihc7hrsa.ChatEndpoint).sendMessage(
                    session,
                    params['caseUid'],
                    params['message'],
                    mode: params['mode'],
                  ),
        ),
        'clearHistory': _is.MethodConnector(
          name: 'clearHistory',
          params: {
            'caseUid': _is.ParameterDescription(
              name: 'caseUid',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['chat'] as _ihc7hrsa.ChatEndpoint).clearHistory(
                    session,
                    params['caseUid'],
                  ),
        ),
      },
    );
    connectors['contact'] = _is.EndpointConnector(
      name: 'contact',
      endpoint: endpoints['contact']!,
      methodConnectors: {
        'submitContact': _is.MethodConnector(
          name: 'submitContact',
          params: {
            'name': _is.ParameterDescription(
              name: 'name',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'subject': _is.ParameterDescription(
              name: 'subject',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'message': _is.ParameterDescription(
              name: 'message',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['contact'] as _iioqm6zp.ContactEndpoint)
                  .submitContact(
                    session,
                    params['name'],
                    params['email'],
                    params['subject'],
                    params['message'],
                  ),
        ),
      },
    );
    connectors['evidence'] = _is.EndpointConnector(
      name: 'evidence',
      endpoint: endpoints['evidence']!,
      methodConnectors: {
        'uploadEvidence': _is.MethodConnector(
          name: 'uploadEvidence',
          params: {
            'caseUid': _is.ParameterDescription(
              name: 'caseUid',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'filename': _is.ParameterDescription(
              name: 'filename',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'bytes': _is.ParameterDescription(
              name: 'bytes',
              type: _is.getType<_idt.ByteData>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['evidence'] as _i2cvsm7u.EvidenceEndpoint)
                  .uploadEvidence(
                    session,
                    params['caseUid'],
                    params['filename'],
                    params['bytes'],
                  ),
        ),
        'listEvidence': _is.MethodConnector(
          name: 'listEvidence',
          params: {
            'caseUid': _is.ParameterDescription(
              name: 'caseUid',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['evidence'] as _i2cvsm7u.EvidenceEndpoint)
                  .listEvidence(
                    session,
                    params['caseUid'],
                  ),
        ),
        'fetchMediaBytes': _is.MethodConnector(
          name: 'fetchMediaBytes',
          params: {
            'caseUid': _is.ParameterDescription(
              name: 'caseUid',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'subdir': _is.ParameterDescription(
              name: 'subdir',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'filename': _is.ParameterDescription(
              name: 'filename',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['evidence'] as _i2cvsm7u.EvidenceEndpoint)
                  .fetchMediaBytes(
                    session,
                    params['caseUid'],
                    params['subdir'],
                    params['filename'],
                  ),
        ),
      },
    );
    connectors['report'] = _is.EndpointConnector(
      name: 'report',
      endpoint: endpoints['report']!,
      methodConnectors: {
        'generatePdfReport': _is.MethodConnector(
          name: 'generatePdfReport',
          params: {
            'caseUid': _is.ParameterDescription(
              name: 'caseUid',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['report'] as _i90z2r7i.ReportEndpoint)
                  .generatePdfReport(
                    session,
                    params['caseUid'],
                  ),
        ),
      },
    );
    connectors['greeting'] = _is.EndpointConnector(
      name: 'greeting',
      endpoint: endpoints['greeting']!,
      methodConnectors: {
        'hello': _is.MethodConnector(
          name: 'hello',
          params: {
            'name': _is.ParameterDescription(
              name: 'name',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['greeting'] as _il624ik7.GreetingEndpoint).hello(
                    session,
                    params['name'],
                  ),
        ),
      },
    );
  }
}
