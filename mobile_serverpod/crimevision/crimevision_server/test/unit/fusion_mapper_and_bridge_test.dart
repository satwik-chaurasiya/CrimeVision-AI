import 'dart:convert';
import 'dart:typed_data';

import 'package:crimevision_server/src/generated/protocol.dart';
import 'package:crimevision_server/src/services/case_access.dart';
import 'package:crimevision_server/src/services/fusion_mapper.dart';
import 'package:crimevision_server/src/services/python_worker_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  group('CaseAccess media helpers', () {
    test('classifies supported image, video, and audio extensions', () {
      expect(CaseAccess.classifyMediaType('frame.JPG'), 'image');
      expect(CaseAccess.classifyMediaType('cctv.mp4'), 'video');
      expect(CaseAccess.classifyMediaType('call.wav'), 'audio');
      expect(CaseAccess.classifyMediaType('payload.exe'), isNull);
    });

    test('sanitizes directory traversal and unsafe characters', () {
      expect(
        CaseAccess.sanitizeFilename('../../etc/passwd?bad.png'),
        'passwd_bad.png',
      );
      expect(CaseAccess.sanitizeFilename(''), 'evidence.bin');
    });
  });

  group('FusionMapper', () {
    test('maps Python fusion JSON into typed FusionResultDto and scene3d', () {
      final raw = jsonEncode({
        'executive_summary': 'Armed robbery near counter.',
        'classification': {
          'primary_classification': 'Armed Robbery',
          'confidence': 0.87,
          'severity': 'High',
          'distribution': [
            {'category': 'Armed Robbery', 'probability': 0.87},
          ],
          'supporting_signals': {
            'max_subjects_in_scene': 2,
            'visual_weapons_detected': 1,
            'audio_weapon_mentions': ['knife'],
            'peak_video_motion': 0.14,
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
            'timestamp_sec': 1.5,
            'timestamp_formatted': '00:01.50',
            'modality': 'video',
            'source': 'clip.mp4',
            'event_title': 'Armed Threat',
            'details': 'Suspect brandished blade.',
            'indicators': {
              'people': 2,
              'weapons': ['knife'],
            },
            'severity': 'high',
            'certainty': 'high',
            'confidence': 0.92,
          },
        ],
        'hypotheses': [
          {
            'title': 'Primary Reconstruction',
            'likelihood': 'High',
            'narrative': 'Coordinated confrontation.',
            'supporting_evidence': ['Weapon detected'],
          },
        ],
        'scene_3d': {
          'scene_environment': 'Commercial Store',
          'primary_classification': 'Armed Robbery',
          'bounds': {'width': 12, 'depth': 10, 'height': 4},
          'entities': [
            {
              'id': 'ent_1',
              'label': 'person',
              'category': 'Human',
              'confidence': 0.91,
              'position': [-1.0, 0.88, 0.5],
              'dimensions': [0.55, 1.75, 0.45],
              'source': 'frame.jpg',
            },
          ],
          'motion_trajectory': [
            [-1.0, 0.15, 0.5],
            [1.2, 0.15, 1.0],
          ],
        },
        'modality_counts': {'images': 1, 'videos': 1, 'audio': 1},
      });

      final dto = FusionMapper.fromJsonString(raw);
      expect(dto, isNotNull);
      expect(dto!.primaryClassification, 'Armed Robbery');
      expect(dto.severity, 'High');
      expect(dto.timeline.single.weapons, ['knife']);
      expect(dto.scene3d.entities.single.x, -1.0);
      expect(dto.scene3d.motionTrajectory.length, 2);
      expect(dto.videoCount, 1);
    });

    test('builds Python bundle JSON from CaseRecord and EvidenceItem list', () {
      final now = DateTime.now().toUtc();
      final record = CaseRecord(
        caseUid: 'CASE-1234',
        ownerId: 'user-1',
        title: 'Store Case',
        description: 'Test',
        status: 'created',
        fusionJson: '{}',
        createdAt: now,
        updatedAt: now,
      );
      final ev = EvidenceItem(
        evidenceUid: 'ev1',
        caseUid: 'CASE-1234',
        originalFilename: 'frame.jpg',
        storedFilename: 'ev1_frame.jpg',
        mediaType: 'image',
        storagePath: 'CASE-1234/ev1_frame.jpg',
        sizeBytes: 100,
        analysisJson: jsonEncode({'filename': 'frame.jpg', 'people_count': 2}),
        createdAt: now,
      );

      final bundle = FusionMapper.toPythonBundle(
        caseRecord: record,
        evidence: [ev],
      );
      expect((bundle['case'] as Map)['case_id'], 'CASE-1234');
      expect((bundle['image_analyses'] as List).length, 1);
    });
  });

  group('PythonWorkerClient', () {
    test('sends X-Service-Token header and parses worker responses', () async {
      final mock = MockClient((req) async {
        expect(req.headers['X-Service-Token'], 'secret-123');
        if (req.url.path == '/api/internal/report/pdf') {
          return http.Response.bytes(Uint8List.fromList([37, 80, 68, 70]), 200);
        }
        return http.Response(jsonEncode({'status': 'fused'}), 200);
      });

      final client = PythonWorkerClient(
        baseUrl: 'http://worker.local',
        serviceToken: 'secret-123',
        httpClient: mock,
      );

      final fused = await client.fuseCase(
        caseMeta: {'case_id': 'C1'},
        imageAnalyses: const [],
        videoAnalyses: const [],
        audioAnalyses: const [],
      );
      expect(fused['status'], 'fused');

      final pdf = await client.generatePdfReport({'case': {'case_id': 'C1'}});
      expect(String.fromCharCodes(pdf), '%PDF');
    });
  });
}
