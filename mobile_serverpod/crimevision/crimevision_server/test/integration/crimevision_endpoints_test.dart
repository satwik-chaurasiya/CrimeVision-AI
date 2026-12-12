import 'dart:convert';
import 'dart:typed_data';

import 'package:crimevision_server/src/services/python_worker_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  final mockHttp = MockClient((request) async {
    final path = request.url.path;
    if (path == '/api/internal/demo') {
      return http.Response(
        jsonEncode({
          'case_id': 'CASE-DEMO',
          'media_items': [
            {
              'evidence_id': 'demoimg001',
              'original_filename': 'surveillance_frame.jpg',
              'stored_filename': 'demo_surveillance_frame.jpg',
              'media_type': 'image',
              'size_bytes': 4,
              'content_base64': base64Encode([0xFF, 0xD8, 0xFF, 0xE0]),
            },
          ],
          'witness_analysis': {
            'filename': 'witness_note.txt',
            'transcript': 'Suspect entered store with a knife.',
            'forensic_entities': {
              'weapon_mentions': ['knife'],
            },
          },
        }),
        200,
      );
    }
    if (path == '/api/internal/analyze/evidence') {
      return http.Response(
        jsonEncode({
          'status': 'success',
          'media_type': 'image',
          'analysis': {
            'filename': 'surveillance_frame.jpg',
            'people_count': 2,
            'weapon_count': 1,
            'weapons_detected': ['knife'],
            'total_detections': 3,
            'refined_summary': 'Armed suspect near counter.',
            'scene_classification': {'primary_scene': 'Commercial Store / Counter'},
            'scene_3d': {
              'scene_environment': 'Commercial Store / Counter',
              'bounds': {'width': 12, 'depth': 10, 'height': 4},
              'entities': [
                {
                  'id': 'ent_1',
                  'label': 'person',
                  'category': 'Human',
                  'confidence': 0.91,
                  'position': [-1.2, 0.88, 0.4],
                  'dimensions': [0.55, 1.75, 0.45],
                },
              ],
            },
          },
        }),
        200,
      );
    }
    if (path == '/api/internal/fuse') {
      return http.Response(
        jsonEncode({
          'status': 'fused',
          'fusion': {
            'executive_summary': 'Armed confrontation near commercial counter.',
            'classification': {
              'primary_classification': 'Armed Robbery',
              'confidence': 0.88,
              'severity': 'High',
              'distribution': [
                {'category': 'Armed Robbery', 'probability': 0.88},
                {'category': 'Assault', 'probability': 0.12},
              ],
              'supporting_signals': {
                'max_subjects_in_scene': 2,
                'visual_weapons_detected': 1,
                'audio_weapon_mentions': ['knife'],
                'peak_video_motion': 0.16,
              },
            },
            'consistency': {
              'overall_score': 0.9,
              'matches': [
                {'type': 'weapon_corroboration'},
              ],
              'conflicts': [],
            },
            'timeline': [
              {
                'timestamp_sec': 0.0,
                'timestamp_formatted': '00:00.00',
                'modality': 'image',
                'source': 'surveillance_frame.jpg',
                'event_title': 'Photographic Scene Capture',
                'details': 'Armed suspect detected.',
                'indicators': {
                  'people': 2,
                  'weapons': ['knife'],
                },
                'severity': 'high',
                'certainty': 'high',
                'confidence': 0.9,
              },
            ],
            'hypotheses': [
              {
                'title': 'Primary Reconstruction: Armed Robbery',
                'likelihood': 'High',
                'narrative': 'Suspect confronted clerk with knife.',
                'supporting_evidence': ['Visual weapon + witness report'],
              },
            ],
            'scene_3d': {
              'scene_environment': 'Commercial Store / Counter',
              'primary_classification': 'Armed Robbery',
              'bounds': {'width': 12, 'depth': 10, 'height': 4},
              'entities': [
                {
                  'id': 'ent_1',
                  'label': 'person',
                  'category': 'Human',
                  'confidence': 0.91,
                  'position': [-1.2, 0.88, 0.4],
                  'dimensions': [0.55, 1.75, 0.45],
                  'source': 'surveillance_frame.jpg',
                },
              ],
              'motion_trajectory': [
                [-1.2, 0.15, 0.4],
                [0.8, 0.15, 1.1],
              ],
            },
            'modality_counts': {'images': 1, 'videos': 0, 'audio': 1},
          },
        }),
        200,
      );
    }
    if (path == '/api/internal/chat') {
      return http.Response(
        jsonEncode({
          'content': 'A knife indicator was detected in surveillance_frame.jpg.',
          'citations': ['Image:surveillance_frame.jpg'],
        }),
        200,
      );
    }
    if (path == '/api/internal/report/pdf') {
      return http.Response.bytes(
        Uint8List.fromList('%PDF-1.4\n%CrimeVisionTest\n'.codeUnits),
        200,
        headers: {'content-type': 'application/pdf'},
      );
    }
    return http.Response('Not found', 404);
  });

  setUpAll(() {
    PythonWorkerClient.overrideFactory = (_) => PythonWorkerClient(
          baseUrl: 'http://mock.local',
          serviceToken: 'test-token',
          httpClient: mockHttp,
        );
  });

  tearDownAll(() {
    PythonWorkerClient.overrideFactory = null;
  });

  withServerpod('Given CrimeVision forensic endpoints', (sessionBuilder, endpoints) {
    test('unauthenticated callers are rejected across protected endpoints', () async {
      await expectLater(endpoints.cases.listCases(sessionBuilder), throwsException);
      await expectLater(
        endpoints.cases.createCase(sessionBuilder, 'Unauth', 'Blocked'),
        throwsException,
      );
      await expectLater(
        endpoints.chat.sendMessage(sessionBuilder, 'CASE-NONE', 'hello', mode: 'all'),
        throwsException,
      );
    });

    test('authenticated owner flow: create, upload, stream analysis, chat, PDF, and IDOR isolation', () async {
      final userA = sessionBuilder.copyWith(
        authentication: AuthenticationOverride.authenticationInfo(
          '11111111-1111-1111-1111-111111111111',
          {},
        ),
      );
      final userB = sessionBuilder.copyWith(
        authentication: AuthenticationOverride.authenticationInfo(
          '22222222-2222-2222-2222-222222222222',
          {},
        ),
      );

      // 1. Create demo case & verify stored evidence
      final demoBundle = await endpoints.cases.createDemoCase(userA);
      final caseUid = demoBundle.caseRecord.caseUid;
      expect(demoBundle.evidence.length, 2);

      // 2. Upload an extra image and reject invalid extension
      final uploaded = await endpoints.evidence.uploadEvidence(
        userA,
        caseUid,
        'extra_frame.png',
        ByteData.view(Uint8List.fromList([0x89, 0x50, 0x4E, 0x47]).buffer),
      );
      expect(uploaded.mediaType, 'image');

      await expectLater(
        endpoints.evidence.uploadEvidence(
          userA,
          caseUid,
          'malware.exe',
          ByteData.view(Uint8List.fromList([1, 2, 3]).buffer),
        ),
        throwsException,
      );

      // 3. Stream multimodal analysis progress
      final progressEvents = await endpoints.analysis
          .watchCaseAnalysis(
            userA,
            caseUid,
            witnessTranscript: 'Witness saw a knife.',
            force: false,
          )
          .toList();
      expect(progressEvents.first.stage, 'starting');
      expect(progressEvents.last.stage, 'completed');
      expect(progressEvents.last.progress, 1.0);

      // 4. Verify typed FusionResultDto persisted
      final updatedBundle = await endpoints.cases.getCaseBundle(userA, caseUid);
      expect(updatedBundle.caseRecord.status, 'analyzed');
      expect(updatedBundle.fusion?.primaryClassification, 'Armed Robbery');
      expect(updatedBundle.fusion?.scene3d.entities.length, 1);

      // 5. Forensic chat + history + clear
      final chatReply = await endpoints.chat.sendMessage(
        userA,
        caseUid,
        'Was there a weapon?',
        mode: 'all',
      );
      expect(chatReply.reply.content.toLowerCase(), contains('knife'));
      expect(chatReply.history.length, 2);

      // 6. PDF generation
      final pdfBytes = await endpoints.report.generatePdfReport(userA, caseUid);
      expect(String.fromCharCodes(pdfBytes.buffer.asUint8List(0, 5)), '%PDF-');

      // 7. IDOR isolation: User B must not see or access User A's case
      final bCases = await endpoints.cases.listCases(userB);
      expect(bCases.any((c) => c.caseRecord.caseUid == caseUid), isFalse);
      await expectLater(endpoints.cases.getCaseBundle(userB, caseUid), throwsException);
      await expectLater(endpoints.cases.deleteCase(userB, caseUid), throwsException);
      await expectLater(
        endpoints.chat.sendMessage(userB, caseUid, 'leak', mode: 'all'),
        throwsException,
      );

      // 8. Owner can clear chat and delete case
      expect(await endpoints.chat.clearHistory(userA, caseUid), isTrue);
      expect(await endpoints.cases.deleteCase(userA, caseUid), isTrue);
    });
  });
}
