// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'client.dart';
import 'data/repositories/case_repository.dart';
import 'data/services/forensic_api_gateway.dart';
import 'data/services/native_media_service.dart';
import 'ui/core/theme/forensic_theme.dart';
import 'ui/features/auth/view_models/auth_view_model.dart';
import 'ui/features/auth/views/auth_screen.dart';
import 'ui/features/cases/view_models/cases_view_model.dart';
import 'ui/features/cases/views/cases_screen.dart';
import 'ui/features/workspace/view_models/workspace_view_model.dart';
import 'ui/features/workspace/views/case_workspace_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();

  final gateway = ServerpodForensicGateway(client);
  final mediaService = NativeMediaService();
  final repository = CaseRepository(gateway: gateway);

  runApp(
    CrimeVisionApp(
      gateway: gateway,
      repository: repository,
      mediaService: mediaService,
      serverUrl: resolvedServerUrl,
    ),
  );
}

class CrimeVisionApp extends StatefulWidget {
  const CrimeVisionApp({
    super.key,
    required this.gateway,
    required this.repository,
    required this.mediaService,
    required this.serverUrl,
    this.authViewModelOverride,
    this.casesViewModelOverride,
    this.workspaceViewModelOverride,
  });

  final ForensicApiGateway gateway;
  final CaseRepository repository;
  final NativeMediaService mediaService;
  final String serverUrl;
  final AuthViewModel? authViewModelOverride;
  final CasesViewModel? casesViewModelOverride;
  final WorkspaceViewModel? workspaceViewModelOverride;

  @override
  State<CrimeVisionApp> createState() => _CrimeVisionAppState();
}

class _CrimeVisionAppState extends State<CrimeVisionApp> {
  late final AuthViewModel _authVm;
  late final CasesViewModel _casesVm;
  late final WorkspaceViewModel _workspaceVm;

  ThemeMode _themeMode = ThemeMode.dark;
  String? _activeCaseUid;

  @override
  void initState() {
    super.initState();
    _authVm = widget.authViewModelOverride ??
        AuthViewModel(gateway: widget.gateway);
    _casesVm = widget.casesViewModelOverride ??
        CasesViewModel(repository: widget.repository);
    _workspaceVm = widget.workspaceViewModelOverride ??
        WorkspaceViewModel(
          repository: widget.repository,
          mediaService: widget.mediaService,
        );
  }

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CrimeVision AI',
      debugShowCheckedModeBanner: false,
      theme: ForensicTheme.build(Brightness.light),
      darkTheme: ForensicTheme.build(Brightness.dark),
      themeMode: _themeMode,
      home: ListenableBuilder(
        listenable: _authVm,
        builder: (context, _) {
          if (!_authVm.isAuthenticated) {
            return AuthScreen(
              client: client,
              serverUrl: widget.serverUrl,
              themeMode: _themeMode,
              onToggleTheme: _toggleTheme,
              onAuthenticated: () => setState(() {}),
            );
          }

          if (_activeCaseUid != null) {
            return CaseWorkspaceScreen(
              key: ValueKey(_activeCaseUid),
              caseUid: _activeCaseUid!,
              viewModel: _workspaceVm,
              onBackToCases: () {
                setState(() => _activeCaseUid = null);
                _casesVm.loadCases();
              },
            );
          }

          return CasesScreen(
            viewModel: _casesVm,
            themeMode: _themeMode,
            onToggleTheme: _toggleTheme,
            onSignOut: () async {
              setState(() => _activeCaseUid = null);
              await _authVm.signOut();
            },
            onOpenCase: (caseUid) {
              setState(() => _activeCaseUid = caseUid);
            },
          );
        },
      ),
    );
  }
}
