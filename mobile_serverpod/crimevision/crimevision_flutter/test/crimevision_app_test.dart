import 'dart:convert';

import 'package:crimevision/data/repositories/case_repository.dart';
import 'package:crimevision/data/services/forensic_api_gateway.dart';
import 'package:crimevision/data/services/native_media_service.dart';
import 'package:crimevision/ui/core/theme/forensic_theme.dart';
import 'package:crimevision/ui/core/widgets/forensic_widgets.dart';
import 'package:crimevision/ui/features/cases/view_models/cases_view_model.dart';
import 'package:crimevision/ui/features/cases/views/cases_screen.dart';
import 'package:crimevision/ui/features/workspace/view_models/workspace_view_model.dart';
import 'package:crimevision/ui/features/workspace/views/case_workspace_screen.dart';
import 'package:crimevision_client/crimevision_client.dart';
import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

class FakeForensicGateway implements ForensicApiGateway {
  final ValueNotifier<bool> _auth = ValueNotifier<bool>(true);
  bool clearedChat = false;

  late CaseBundleDto _bundle = _buildDemoBundle();

  static CaseBundleDto _buildDemoBundle() {
    final now = DateTime.utc(2026, 12, 11, 12, 0);
    return CaseBundleDto(
      caseRecord: CaseRecord(
        caseUid: 'CASE-DEMO1234',
        ownerId: 'user-1',
        title: 'Commercial Store Armed Incident',
        description: 'Demo CCTV, image, and 911 audio statement.',
        status: 'analyzed',
        fusionJson: '{}',
        createdAt: now,
        updatedAt: now,
      ),
      evidence: [
        EvidenceItem(
          evidenceUid: 'ev-img-1',
          caseUid: 'CASE-DEMO1234',
          originalFilename: 'surveillance_frame.jpg',
          storedFilename: 'demo_surveillance_frame.jpg',
          mediaType: 'image',
          storagePath: 'CASE-DEMO1234/demo_surveillance_frame.jpg',
          sizeBytes: 2048,
          analysisJson: jsonEncode({
            'filename': 'surveillance_frame.jpg',
            'people_count': 2,
            'weapon_count': 1,
            'total_detections': 3,
            'refined_summary': 'Armed suspect confronting store clerk.',
            'scene_classification': {'primary_scene': 'Commercial Store'},
            'detections': [
              {'label': 'person', 'confidence': 0.92},
              {'label': 'knife', 'confidence': 0.84},
            ],
          }),
          createdAt: now,
        ),
        EvidenceItem(
          evidenceUid: 'ev-aud-1',
          caseUid: 'CASE-DEMO1234',
          originalFilename: 'witness_911.wav',
          storedFilename: 'witness_911.wav',
          mediaType: 'audio',
          storagePath: '',
          sizeBytes: 512,
          analysisJson: jsonEncode({
            'filename': 'witness_911.wav',
            'duration_sec': 12.0,
            'transcript': 'Suspect held a knife near the counter.',
            'forensic_entities': {
              'weapon_mentions': ['knife'],
            },
            'facts': {
              'locations': ['store counter'],
            },
          }),
          createdAt: now,
        ),
      ],
      chatHistory: [
        ChatMessage(
          caseUid: 'CASE-DEMO1234',
          role: 'assistant',
          content: 'A knife indicator was detected across image and witness audio.',
          citations: ['Image:surveillance_frame.jpg'],
          createdAt: now,
        ),
      ],
      fusion: FusionResultDto(
        executiveSummary:
            'Commercial store incident involving 2 subjects and 1 weapon indicator.',
        primaryClassification: 'Armed Robbery',
        confidence: 0.89,
        severity: 'High',
        maxSubjectsInScene: 2,
        visualWeaponsDetected: 1,
        audioWeaponMentions: const ['knife'],
        peakVideoMotion: 0.16,
        consistencyScore: 0.92,
        consistencyMatchCount: 2,
        consistencyConflictCount: 0,
        distribution: [
          ClassificationProbabilityDto(
            category: 'Armed Robbery',
            probability: 0.89,
          ),
          ClassificationProbabilityDto(
            category: 'Assault',
            probability: 0.11,
          ),
        ],
        timeline: [
          TimelineEventDto(
            timestampSec: 0.0,
            timestampFormatted: '00:00.00',
            modality: 'image',
            source: 'surveillance_frame.jpg',
            eventTitle: 'Photographic Scene Capture',
            details: 'Armed suspect near counter.',
            peopleCount: 2,
            weapons: const ['knife'],
            severity: 'high',
            certainty: 'high',
            confidence: 0.9,
          ),
          TimelineEventDto(
            timestampSec: 4.5,
            timestampFormatted: '00:04.50',
            modality: 'audio',
            source: 'witness_911.wav',
            eventTitle: 'Witness Statement Corroboration',
            details: 'Clerk reported knife threat.',
            peopleCount: 0,
            weapons: const ['knife'],
            severity: 'high',
            certainty: 'high',
            confidence: 0.88,
          ),
        ],
        hypotheses: [
          HypothesisDto(
            title: 'Primary Reconstruction: Armed Robbery',
            likelihood: 'High',
            narrative: 'Suspect threatened clerk with bladed weapon.',
            supportingEvidence: const ['Visual + audio weapon match'],
          ),
        ],
        scene3d: Scene3dDto(
          sceneEnvironment: 'Commercial Store',
          primaryClassification: 'Armed Robbery',
          boundsWidth: 12,
          boundsDepth: 10,
          boundsHeight: 4,
          entities: [
            Scene3dEntityDto(
              id: 'ent_1',
              label: 'person',
              category: 'Human',
              x: -1.2,
              y: 0.88,
              z: 0.5,
              width: 0.55,
              height: 1.75,
              depth: 0.45,
              confidence: 0.92,
              source: 'surveillance_frame.jpg',
            ),
            Scene3dEntityDto(
              id: 'ent_2',
              label: 'knife',
              category: 'Weapon',
              x: 0.2,
              y: 0.2,
              z: 0.3,
              width: 0.4,
              height: 0.35,
              depth: 0.4,
              confidence: 0.84,
              source: 'surveillance_frame.jpg',
            ),
          ],
          motionTrajectory: [
            Scene3dPointDto(x: -1.2, y: 0.15, z: 0.5),
            Scene3dPointDto(x: 0.8, y: 0.15, z: 1.0),
          ],
        ),
        imageCount: 1,
        videoCount: 0,
        audioCount: 1,
      ),
    );
  }

  @override
  ValueListenable<bool> get isAuthenticatedListenable => _auth;

  @override
  bool get isAuthenticated => _auth.value;

  @override
  Future<void> signOut() async => _auth.value = false;

  @override
  Future<List<CaseSummaryDto>> listCases() async => [
        CaseSummaryDto(
          caseRecord: _bundle.caseRecord,
          evidenceCount: _bundle.evidence.length,
        ),
      ];

  @override
  Future<CaseRecord> createCase(String title, String description) async {
    return _bundle.caseRecord;
  }

  @override
  Future<bool> deleteCase(String caseUid) async => true;

  @override
  Future<CaseBundleDto> getCaseBundle(String caseUid) async => _bundle;

  @override
  Future<CaseBundleDto> createDemoCase() async => _bundle;

  @override
  Future<EvidenceItem> uploadEvidence(
    String caseUid,
    String filename,
    ByteData bytes,
  ) async =>
      _bundle.evidence.first;

  @override
  Future<Uint8List?> fetchMediaBytes(
    String caseUid,
    String subdir,
    String filename,
  ) async =>
      null;

  @override
  Stream<AnalysisProgressEvent> watchCaseAnalysis(
    String caseUid, {
    String? witnessTranscript,
    bool force = false,
  }) async* {
    final now = DateTime.utc(2026, 12, 11);
    yield AnalysisProgressEvent(
      caseUid: caseUid,
      stage: 'starting',
      progress: 0.1,
      message: 'Starting...',
      timestamp: now,
    );
    yield AnalysisProgressEvent(
      caseUid: caseUid,
      stage: 'completed',
      progress: 1.0,
      message: 'Complete',
      timestamp: now,
    );
  }

  @override
  Future<ChatReplyDto> sendChatMessage(
    String caseUid,
    String message, {
    String mode = 'all',
  }) async {
    final now = DateTime.utc(2026, 12, 11);
    final userTurn = ChatMessage(
      caseUid: caseUid,
      role: 'user',
      content: message,
      citations: const [],
      createdAt: now,
    );
    final replyTurn = ChatMessage(
      caseUid: caseUid,
      role: 'assistant',
      content: 'Grounded reply for: $message',
      citations: const ['Timeline@00:00.00'],
      createdAt: now,
    );
    final updated = [..._bundle.chatHistory, userTurn, replyTurn];
    _bundle = CaseBundleDto(
      caseRecord: _bundle.caseRecord,
      evidence: _bundle.evidence,
      chatHistory: updated,
      fusion: _bundle.fusion,
    );
    return ChatReplyDto(reply: replyTurn, history: updated);
  }

  @override
  Future<bool> clearChatHistory(String caseUid) async {
    clearedChat = true;
    _bundle = CaseBundleDto(
      caseRecord: _bundle.caseRecord,
      evidence: _bundle.evidence,
      chatHistory: const [],
      fusion: _bundle.fusion,
    );
    return true;
  }

  @override
  Future<Uint8List> generatePdfReport(String caseUid) async =>
      Uint8List.fromList('%PDF-1.4\n'.codeUnits);
}

class FakeNativeMediaService extends NativeMediaService {
  @override
  Future<PickedEvidenceFile?> pickMediaFile() async => PickedEvidenceFile(
        name: 'scene_photo.jpg',
        bytes: Uint8List.fromList([0xFF, 0xD8, 0xFF]),
      );

  @override
  Future<String> savePdf({
    required String filename,
    required Uint8List bytes,
  }) async =>
      '/tmp/$filename';
}

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;

  group('ViewModels & Repositories', () {
    test('CasesViewModel loads cases and creates demo case', () async {
      final repo = CaseRepository(gateway: FakeForensicGateway());
      final vm = CasesViewModel(repository: repo);

      await vm.loadCases();
      expect(vm.cases.length, 1);
      expect(vm.cases.first.caseUid, 'CASE-DEMO1234');

      final demo = await vm.createDemoCase();
      expect(demo?.fusion?.primaryClassification, 'Armed Robbery');
    });

    test('WorkspaceViewModel streams reconstruction, sends chat, and exports PDF',
        () async {
      final repo = CaseRepository(gateway: FakeForensicGateway());
      final vm = WorkspaceViewModel(
        repository: repo,
        mediaService: FakeNativeMediaService(),
      );

      await vm.loadBundle('CASE-DEMO1234');
      expect(vm.bundle?.evidence.length, 2);

      await vm.runReconstruction();
      expect(vm.progressEvent?.stage, 'completed');

      await vm.sendChatMessage('What weapon was used?');
      expect(vm.bundle?.chatHistory.length, 3);

      final savedPath = await vm.exportPdfReport();
      expect(savedPath, contains('CASE-DEMO1234.pdf'));
    });
  });

  group('UI/UX Pro Max Responsive & Accessibility Widget Tests', () {
    testWidgets(
      'Small phone (375px) uses bottom NavigationBar and renders Overview, Timeline, 3D Scene, and Chat',
      (tester) async {
        tester.view.physicalSize = const Size(375, 812);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final repo = CaseRepository(gateway: FakeForensicGateway());
        final vm = WorkspaceViewModel(
          repository: repo,
          mediaService: FakeNativeMediaService(),
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: ForensicTheme.build(Brightness.light),
            darkTheme: ForensicTheme.build(Brightness.dark),
            themeMode: ThemeMode.dark,
            home: CaseWorkspaceScreen(
              caseUid: 'CASE-DEMO1234',
              viewModel: vm,
              onBackToCases: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(NavigationBar), findsOneWidget);
        expect(find.byType(NavigationRail), findsNothing);
        expect(find.text('Armed Robbery'), findsWidgets);
        expect(find.byType(SeverityBadge), findsWidgets);
        expect(find.byType(ProbabilityBar), findsWidgets);

        // Switch to Timeline tab and filter to audio
        await tester.tap(find.text('Timeline'));
        await tester.pumpAndSettle();
        expect(find.text('Photographic Scene Capture'), findsOneWidget);
        await tester.tap(find.text('Audio'));
        await tester.pumpAndSettle();
        expect(find.text('Photographic Scene Capture'), findsNothing);
        expect(find.text('Witness Statement Corroboration'), findsOneWidget);

        // Switch to 3D Scene tab and verify accessible coordinate list + presets
        await tester.tap(find.text('3D Scene'));
        await tester.pumpAndSettle();
        expect(find.text('Spatial Entity Coordinates'), findsOneWidget);
        expect(find.text('person (Human)'), findsOneWidget);
        await tester.tap(find.text('Top'));
        await tester.pumpAndSettle();

        // Switch to Chat tab and send message
        await tester.tap(find.text('Chat'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'Where was the knife?');
        await tester.tap(find.byIcon(Icons.send_rounded));
        await tester.pumpAndSettle();
        expect(
          find.text('Grounded reply for: Where was the knife?'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Tablet / landscape (900px) adapts to NavigationRail and renders CasesScreen grid',
      (tester) async {
        tester.view.physicalSize = const Size(900, 700);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final repo = CaseRepository(gateway: FakeForensicGateway());
        final workspaceVm = WorkspaceViewModel(
          repository: repo,
          mediaService: FakeNativeMediaService(),
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: ForensicTheme.build(Brightness.light),
            darkTheme: ForensicTheme.build(Brightness.dark),
            themeMode: ThemeMode.light,
            home: CaseWorkspaceScreen(
              caseUid: 'CASE-DEMO1234',
              viewModel: workspaceVm,
              onBackToCases: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(NavigationRail), findsOneWidget);
        expect(find.byType(NavigationBar), findsNothing);

        final casesVm = CasesViewModel(repository: repo);
        await tester.pumpWidget(
          MaterialApp(
            theme: ForensicTheme.build(Brightness.light),
            home: CasesScreen(
              viewModel: casesVm,
              themeMode: ThemeMode.light,
              onToggleTheme: () {},
              onSignOut: () {},
              onOpenCase: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(GridView), findsOneWidget);
        expect(find.text('Commercial Store Armed Incident'), findsOneWidget);
      },
    );

    testWidgets(
      'Dynamic Type (1.5x) and Reduced Motion render Media Forensics & Overview without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(375, 812);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final repo = CaseRepository(gateway: FakeForensicGateway());
        final vm = WorkspaceViewModel(
          repository: repo,
          mediaService: FakeNativeMediaService(),
        );

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(375, 812),
              textScaler: TextScaler.linear(1.5),
              disableAnimations: true,
            ),
            child: MaterialApp(
              theme: ForensicTheme.build(Brightness.light),
              darkTheme: ForensicTheme.build(Brightness.dark),
              themeMode: ThemeMode.dark,
              home: CaseWorkspaceScreen(
                caseUid: 'CASE-DEMO1234',
                viewModel: vm,
                onBackToCases: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Media'));
        await tester.pumpAndSettle();
        expect(find.text('surveillance_frame.jpg'), findsOneWidget);

        await tester.tap(find.text('Audio (1)'));
        await tester.pumpAndSettle();
        expect(find.text('witness_911.wav'), findsOneWidget);
      },
    );
  });
}
