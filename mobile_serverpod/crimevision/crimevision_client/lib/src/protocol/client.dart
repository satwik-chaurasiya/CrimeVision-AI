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
import 'dart:async' as _ida;
import 'dart:typed_data' as _idt;
import 'package:crimevision_client/src/protocol/analysis_progress_event.dart'
    as _i1bggglf;
import 'package:crimevision_client/src/protocol/case_bundle_dto.dart'
    as _in8qts44;
import 'package:crimevision_client/src/protocol/case_record.dart' as _iyitcwg6;
import 'package:crimevision_client/src/protocol/case_summary_dto.dart'
    as _imr96kqt;
import 'package:crimevision_client/src/protocol/chat_message.dart' as _i2db4gnv;
import 'package:crimevision_client/src/protocol/chat_reply_dto.dart'
    as _ik5oq9vb;
import 'package:crimevision_client/src/protocol/contact_submission.dart'
    as _i7x964q4;
import 'package:crimevision_client/src/protocol/evidence_item.dart'
    as _i9io93fy;
import 'package:crimevision_client/src/protocol/greetings/greeting.dart'
    as _i32h98j9;
import 'package:http/http.dart' as _i85jenna;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'protocol.dart' as _il2as5qe;

/// Email + password identity provider endpoint for investigator accounts.
/// {@category Endpoint}
class EndpointEmailIdp extends _iaic.EndpointEmailIdpBase {
  EndpointEmailIdp(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'emailIdp';

  /// Logs in the user and returns a new session.
  ///
  /// Throws an [EmailAccountLoginException] in case of errors, with reason:
  /// - [EmailAccountLoginExceptionReason.invalidCredentials] if the email or
  ///   password is incorrect.
  /// - [EmailAccountLoginExceptionReason.tooManyAttempts] if there have been
  ///   too many failed login attempts.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<_iacc.AuthSuccess> login({
    required String email,
    required String password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'login',
    {
      'email': email,
      'password': password,
    },
  );

  /// Starts the registration for a new user account with an email-based login
  /// associated to it.
  ///
  /// Upon successful completion of this method, an email will have been
  /// sent to [email] with a verification link, which the user must open to
  /// complete the registration.
  ///
  /// Returns an account request ID, which can be used to complete the
  /// registration. If the email is already registered, the returned ID will not
  /// be valid.
  ///
  /// Throws an [EmailAccountRequestException] with reason
  /// [EmailAccountRequestExceptionReason.tooManyAttempts] if too many
  /// registrations have been started for [email] within the configured
  /// timeframe.
  @override
  _ida.Future<_isc.UuidValue> startRegistration({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startRegistration',
        {'email': email},
      );

  /// Verifies an account request code and returns a token
  /// that can be used to complete the account creation.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if no request exists
  ///   for the given [accountRequestId] or [verificationCode] is invalid.
  @override
  _ida.Future<String> verifyRegistrationCode({
    required _isc.UuidValue accountRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyRegistrationCode',
    {
      'accountRequestId': accountRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a new account registration, creating a new auth user with a
  /// profile and attaching the given email account to it.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [registrationToken]
  ///   is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  ///
  /// Returns a session for the newly created user.
  @override
  _ida.Future<_iacc.AuthSuccess> finishRegistration({
    required String registrationToken,
    required String password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishRegistration',
    {
      'registrationToken': registrationToken,
      'password': password,
    },
  );

  /// Requests a password reset for [email].
  ///
  /// If the email address is registered, an email with reset instructions will
  /// be send out. If the email is unknown, this method will have no effect.
  ///
  /// Always returns a password reset request ID, which can be used to complete
  /// the reset. If the email is not registered, the returned ID will not be
  /// valid.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to request a password reset.
  ///
  @override
  _ida.Future<_isc.UuidValue> startPasswordReset({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startPasswordReset',
        {'email': email},
      );

  /// Verifies a password reset code and returns a finishPasswordResetToken
  /// that can be used to finish the password reset.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to verify the password reset.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// If multiple steps are required to complete the password reset, this endpoint
  /// should be overridden to return credentials for the next step instead
  /// of the credentials for setting the password.
  @override
  _ida.Future<String> verifyPasswordResetCode({
    required _isc.UuidValue passwordResetRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyPasswordResetCode',
    {
      'passwordResetRequestId': passwordResetRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a password reset request by setting a new password.
  ///
  /// The [verificationCode] returned from [verifyPasswordResetCode] is used to
  /// validate the password reset request.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.policyViolation] if the new
  ///   password does not comply with the password policy.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<void> finishPasswordReset({
    required String finishPasswordResetToken,
    required String newPassword,
  }) => caller.callServerEndpoint<void>(
    'emailIdp',
    'finishPasswordReset',
    {
      'finishPasswordResetToken': finishPasswordResetToken,
      'newPassword': newPassword,
    },
  );

  @override
  _ida.Future<bool> hasAccount() => caller.callServerEndpoint<bool>(
    'emailIdp',
    'hasAccount',
    {},
  );
}

/// By extending [RefreshJwtTokensEndpoint], the JWT token refresh endpoint
/// is made available on the server and enables automatic token refresh on the client.
/// {@category Endpoint}
class EndpointJwtRefresh extends _iacc.EndpointRefreshJwtTokens {
  EndpointJwtRefresh(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'jwtRefresh';

  /// Creates a new token pair for the given [refreshToken].
  ///
  /// If [refreshToken] is omitted, cookie-mode web clients fall back to the
  /// configured HttpOnly refresh cookie. When neither source is present this
  /// throws [RefreshTokenNotFoundException], the same public "no usable refresh
  /// credential" exception used for unknown refresh tokens.
  ///
  /// Can throw the following exceptions:
  /// -[RefreshTokenMalformedException]: refresh token is malformed and could
  ///   not be parsed. Not expected to happen for tokens issued by the server.
  /// -[RefreshTokenNotFoundException]: refresh token is unknown to the server.
  ///   Either the token was deleted or generated by a different server.
  /// -[RefreshTokenExpiredException]: refresh token has expired. Will happen
  ///   only if it has not been used within configured `refreshTokenLifetime`.
  /// -[RefreshTokenInvalidSecretException]: refresh token is incorrect, meaning
  ///   it does not refer to the current secret refresh token. This indicates
  ///   either a malfunctioning client or a malicious attempt by someone who has
  ///   obtained the refresh token. In this case the underlying refresh token
  ///   will be deleted, and access to it will expire fully when the last access
  ///   token is elapsed.
  ///
  /// This endpoint is unauthenticated, meaning the client won't include any
  /// authentication information with the call.
  @override
  _ida.Future<_iacc.AuthSuccess> refreshAccessToken({String? refreshToken}) =>
      caller.callServerEndpoint<_iacc.AuthSuccess>(
        'jwtRefresh',
        'refreshAccessToken',
        {'refreshToken': refreshToken},
        authenticated: false,
      );
}

/// Orchestrates multimodal forensic analysis and streams live progress to mobile clients.
/// {@category Endpoint}
class EndpointAnalysis extends _isc.EndpointRef {
  EndpointAnalysis(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'analysis';

  /// Run full multimodal reconstruction and return the updated case bundle.
  _ida.Future<_in8qts44.CaseBundleDto> processCase(
    String caseUid, {
    String? witnessTranscript,
    required bool force,
  }) => caller.callServerEndpoint<_in8qts44.CaseBundleDto>(
    'analysis',
    'processCase',
    {
      'caseUid': caseUid,
      'witnessTranscript': witnessTranscript,
      'force': force,
    },
  );

  /// Stream real-time stage progress during multimodal case reconstruction.
  _ida.Stream<_i1bggglf.AnalysisProgressEvent> watchCaseAnalysis(
    String caseUid, {
    String? witnessTranscript,
    required bool force,
  }) =>
      caller.callStreamingServerEndpoint<
        _ida.Stream<_i1bggglf.AnalysisProgressEvent>,
        _i1bggglf.AnalysisProgressEvent
      >(
        'analysis',
        'watchCaseAnalysis',
        {
          'caseUid': caseUid,
          'witnessTranscript': witnessTranscript,
          'force': force,
        },
        {},
      );
}

/// Case lifecycle management, bundle retrieval, and demo case synthesis.
/// {@category Endpoint}
class EndpointCases extends _isc.EndpointRef {
  EndpointCases(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'cases';

  /// List forensic cases owned by the authenticated investigator (or all for admin).
  _ida.Future<List<_imr96kqt.CaseSummaryDto>> listCases() =>
      caller.callServerEndpoint<List<_imr96kqt.CaseSummaryDto>>(
        'cases',
        'listCases',
        {},
      );

  /// Create a new forensic investigation case bound to the authenticated caller.
  _ida.Future<_iyitcwg6.CaseRecord> createCase(
    String title,
    String description,
  ) => caller.callServerEndpoint<_iyitcwg6.CaseRecord>(
    'cases',
    'createCase',
    {
      'title': title,
      'description': description,
    },
  );

  /// Delete a case and its evidence and chat records (owner or admin only).
  _ida.Future<bool> deleteCase(String caseUid) =>
      caller.callServerEndpoint<bool>(
        'cases',
        'deleteCase',
        {'caseUid': caseUid},
      );

  /// Fetch the full case intelligence bundle including evidence, fusion DTO, and chat history.
  _ida.Future<_in8qts44.CaseBundleDto> getCaseBundle(String caseUid) =>
      caller.callServerEndpoint<_in8qts44.CaseBundleDto>(
        'cases',
        'getCaseBundle',
        {'caseUid': caseUid},
      );

  /// Generate a ready-to-analyze synthetic multimodal demo case via the Python AI worker.
  _ida.Future<_in8qts44.CaseBundleDto> createDemoCase() =>
      caller.callServerEndpoint<_in8qts44.CaseBundleDto>(
        'cases',
        'createDemoCase',
        {},
      );
}

/// Grounded persistent AI forensic chat endpoint for investigators.
/// {@category Endpoint}
class EndpointChat extends _isc.EndpointRef {
  EndpointChat(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'chat';

  /// Return persistent chat history for an authorized case.
  _ida.Future<List<_i2db4gnv.ChatMessage>> getHistory(String caseUid) =>
      caller.callServerEndpoint<List<_i2db4gnv.ChatMessage>>(
        'chat',
        'getHistory',
        {'caseUid': caseUid},
      );

  /// Submit a forensic question grounded in case evidence and persist both turns.
  _ida.Future<_ik5oq9vb.ChatReplyDto> sendMessage(
    String caseUid,
    String message, {
    required String mode,
  }) => caller.callServerEndpoint<_ik5oq9vb.ChatReplyDto>(
    'chat',
    'sendMessage',
    {
      'caseUid': caseUid,
      'message': message,
      'mode': mode,
    },
  );

  /// Clear all chat turns for an authorized case.
  _ida.Future<bool> clearHistory(String caseUid) =>
      caller.callServerEndpoint<bool>(
        'chat',
        'clearHistory',
        {'caseUid': caseUid},
      );
}

/// Contact inquiry endpoint persisted in PostgreSQL.
/// {@category Endpoint}
class EndpointContact extends _isc.EndpointRef {
  EndpointContact(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'contact';

  _ida.Future<_i7x964q4.ContactSubmission> submitContact(
    String name,
    String email,
    String subject,
    String message,
  ) => caller.callServerEndpoint<_i7x964q4.ContactSubmission>(
    'contact',
    'submitContact',
    {
      'name': name,
      'email': email,
      'subject': subject,
      'message': message,
    },
  );
}

/// Multimodal evidence upload, listing, and authenticated media retrieval.
/// {@category Endpoint}
class EndpointEvidence extends _isc.EndpointRef {
  EndpointEvidence(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'evidence';

  /// Upload an image, video, or audio file into an authorized case.
  _ida.Future<_i9io93fy.EvidenceItem> uploadEvidence(
    String caseUid,
    String filename,
    _idt.ByteData bytes,
  ) => caller.callServerEndpoint<_i9io93fy.EvidenceItem>(
    'evidence',
    'uploadEvidence',
    {
      'caseUid': caseUid,
      'filename': filename,
      'bytes': bytes,
    },
  );

  /// List evidence items belonging to an authorized case.
  _ida.Future<List<_i9io93fy.EvidenceItem>> listEvidence(String caseUid) =>
      caller.callServerEndpoint<List<_i9io93fy.EvidenceItem>>(
        'evidence',
        'listEvidence',
        {'caseUid': caseUid},
      );

  /// Fetch annotated image, keyframe, or raw stored evidence bytes securely.
  _ida.Future<_idt.ByteData?> fetchMediaBytes(
    String caseUid,
    String subdir,
    String filename,
  ) => caller.callServerEndpoint<_idt.ByteData?>(
    'evidence',
    'fetchMediaBytes',
    {
      'caseUid': caseUid,
      'subdir': subdir,
      'filename': filename,
    },
  );
}

/// Generates forensic PDF intelligence reports for authorized cases.
/// {@category Endpoint}
class EndpointReport extends _isc.EndpointRef {
  EndpointReport(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'report';

  /// Generate and return PDF report bytes for an authorized case.
  _ida.Future<_idt.ByteData> generatePdfReport(String caseUid) =>
      caller.callServerEndpoint<_idt.ByteData>(
        'report',
        'generatePdfReport',
        {'caseUid': caseUid},
      );
}

/// This is an example endpoint that returns a greeting message through
/// its [hello] method.
/// {@category Endpoint}
class EndpointGreeting extends _isc.EndpointRef {
  EndpointGreeting(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'greeting';

  /// Returns a personalized greeting message: "Hello {name}".
  _ida.Future<_i32h98j9.Greeting> hello(String name) =>
      caller.callServerEndpoint<_i32h98j9.Greeting>(
        'greeting',
        'hello',
        {'name': name},
      );
}

class Modules {
  Modules(Client client) : _client = client;

  final Client _client;

  late final _iaic.Caller serverpod_auth_idp = _iaic.Caller(_client);

  late final _iacc.Caller serverpod_auth_core = _iacc.Caller(_client);
}

class Client extends _isc.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _isc.MethodCallContext,
      Object,
      StackTrace,
    )?
    onFailedCall,
    Function(_isc.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
    _i85jenna.Client? httpClientOverride,
  }) : super(
         host,
         _il2as5qe.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
         httpClientOverride: httpClientOverride,
       );

  late final EndpointEmailIdp emailIdp = EndpointEmailIdp(this);

  late final EndpointJwtRefresh jwtRefresh = EndpointJwtRefresh(this);

  late final EndpointAnalysis analysis = EndpointAnalysis(this);

  late final EndpointCases cases = EndpointCases(this);

  late final EndpointChat chat = EndpointChat(this);

  late final EndpointContact contact = EndpointContact(this);

  late final EndpointEvidence evidence = EndpointEvidence(this);

  late final EndpointReport report = EndpointReport(this);

  late final EndpointGreeting greeting = EndpointGreeting(this);

  late final Modules modules = Modules(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {
    'emailIdp': emailIdp,
    'jwtRefresh': jwtRefresh,
    'analysis': analysis,
    'cases': cases,
    'chat': chat,
    'contact': contact,
    'evidence': evidence,
    'report': report,
    'greeting': greeting,
  };

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {
    'serverpod_auth_idp': modules.serverpod_auth_idp,
    'serverpod_auth_core': modules.serverpod_auth_core,
  };
}
