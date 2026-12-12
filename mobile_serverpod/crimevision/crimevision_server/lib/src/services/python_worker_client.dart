import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';

/// HTTP bridge client communicating with the Python CrimeVision AI worker.
class PythonWorkerClient {
  PythonWorkerClient({
    String? baseUrl,
    this.serviceToken,
    http.Client? httpClient,
  })  : _baseUrl = (baseUrl ??
                Platform.environment['PYTHON_WORKER_URL'] ??
                'http://127.0.0.1:5000')
            .replaceAll(RegExp(r'/+$'), ''),
        _http = httpClient ?? http.Client();

  final String _baseUrl;
  final String? serviceToken;
  final http.Client _http;

  /// Optional factory override used by Serverpod integration tests.
  static PythonWorkerClient Function(Session session)? overrideFactory;

  static PythonWorkerClient forSession(Session session) {
    if (overrideFactory != null) {
      return overrideFactory!(session);
    }
    final isProd = session.serverpod.runMode == ServerpodRunMode.production;
    final url = Platform.environment['PYTHON_WORKER_URL'] ??
        session.passwords['pythonWorkerUrl'] ??
        (isProd
            ? 'https://crimevision-ai-5j85.onrender.com'
            : 'http://127.0.0.1:5000');
    final token = Platform.environment['INTERNAL_SERVICE_TOKEN'] ??
        session.passwords['pythonWorkerToken'] ??
        (isProd ? '' : 'dev-crimevision-internal-token');
    return PythonWorkerClient(baseUrl: url, serviceToken: token);
  }

  Map<String, String> _headers({bool jsonContent = false}) {
    final headers = <String, String>{
      'X-Service-Token': serviceToken ?? '',
    };
    if (jsonContent) {
      headers['Content-Type'] = 'application/json';
    }
    return headers;
  }

  Uri _uri(String path) => Uri.parse('$_baseUrl$path');

  Future<Map<String, dynamic>> generateDemo(String caseUid) async {
    final resp = await _http.post(
      _uri('/api/internal/demo'),
      headers: _headers(jsonContent: true),
      body: jsonEncode({'case_id': caseUid}),
    );
    return _decodeJson(resp);
  }

  Future<Map<String, dynamic>> analyzeEvidenceBytes({
    required String caseUid,
    required String evidenceUid,
    required String filename,
    required Uint8List bytes,
  }) async {
    final req = http.MultipartRequest('POST', _uri('/api/internal/analyze/evidence'))
      ..headers.addAll(_headers())
      ..fields['case_id'] = caseUid
      ..fields['evidence_id'] = evidenceUid
      ..files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: filename),
      );
    final streamed = await _http.send(req);
    final resp = await http.Response.fromStream(streamed);
    return _decodeJson(resp);
  }

  Future<Map<String, dynamic>> analyzeTranscript({
    required String transcript,
    String speaker = 'Investigator Note / Witness',
  }) async {
    final resp = await _http.post(
      _uri('/api/internal/analyze/evidence'),
      headers: _headers(jsonContent: true),
      body: jsonEncode({
        'witness_transcript': transcript,
        'speaker': speaker,
      }),
    );
    return _decodeJson(resp);
  }

  Future<Map<String, dynamic>> fuseCase({
    required Map<String, dynamic> caseMeta,
    required List<Map<String, dynamic>> imageAnalyses,
    required List<Map<String, dynamic>> videoAnalyses,
    required List<Map<String, dynamic>> audioAnalyses,
  }) async {
    final resp = await _http.post(
      _uri('/api/internal/fuse'),
      headers: _headers(jsonContent: true),
      body: jsonEncode({
        'case': caseMeta,
        'image_analyses': imageAnalyses,
        'video_analyses': videoAnalyses,
        'audio_analyses': audioAnalyses,
      }),
    );
    return _decodeJson(resp);
  }

  Future<Map<String, dynamic>> askChat({
    required Map<String, dynamic> bundle,
    required String message,
    required String mode,
    required List<Map<String, dynamic>> history,
  }) async {
    final resp = await _http.post(
      _uri('/api/internal/chat'),
      headers: _headers(jsonContent: true),
      body: jsonEncode({
        'bundle': bundle,
        'message': message,
        'mode': mode,
        'history': history,
      }),
    );
    return _decodeJson(resp);
  }

  Future<Uint8List> generatePdfReport(Map<String, dynamic> bundle) async {
    final resp = await _http.post(
      _uri('/api/internal/report/pdf'),
      headers: _headers(jsonContent: true),
      body: jsonEncode(bundle),
    );
    if (resp.statusCode >= 400) {
      throw Exception('PDF generation failed (${resp.statusCode}): ${resp.body}');
    }
    return resp.bodyBytes;
  }

  Future<http.Response> fetchMedia({
    required String caseUid,
    required String subdir,
    required String filename,
  }) async {
    return _http.get(
      _uri('/api/internal/media/$caseUid/$subdir/$filename'),
      headers: _headers(),
    );
  }

  Map<String, dynamic> _decodeJson(http.Response resp) {
    final decoded = jsonDecode(resp.body);
    if (resp.statusCode >= 400) {
      final err = decoded is Map ? decoded['error'] : resp.body;
      throw Exception('Python worker error (${resp.statusCode}): $err');
    }
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    throw Exception('Unexpected Python worker payload');
  }
}
