import 'package:crimevision_client/crimevision_client.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../../../core/theme/forensic_theme.dart';

/// Investigator authentication screen wrapping Serverpod SignInWidget in a responsive card.
class AuthScreen extends StatelessWidget {
  const AuthScreen({
    super.key,
    required this.client,
    required this.serverUrl,
    required this.themeMode,
    required this.onToggleTheme,
    required this.onAuthenticated,
  });

  final Client client;
  final String serverUrl;
  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;
  final VoidCallback onAuthenticated;

  @override
  Widget build(BuildContext context) {
    final colors = context.forensicColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('CrimeVision AI'),
        actions: [
          Semantics(
            label: isDark ? 'Switch to light theme' : 'Switch to dark theme',
            button: true,
            child: IconButton(
              onPressed: onToggleTheme,
              tooltip: isDark ? 'Light mode' : 'Dark mode',
              icon: Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: colors.bgSurface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: colors.borderSubtle),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            gradient: LinearGradient(
                              colors: [colors.brandPrimary, colors.accentCyan],
                            ),
                          ),
                          child: const ExcludeSemantics(
                            child: Icon(
                              Icons.shield_outlined,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Multimodal Forensic Platform',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Sign in to manage cases, upload scene media, and inspect 3D reconstructions.',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: SignInWidget(
                        client: client,
                        onAuthenticated: onAuthenticated,
                        onError: (err) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Authentication failed: $err'),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Semantics(
                    label: 'Connected Serverpod endpoint $serverUrl',
                    child: Text(
                      'Serverpod endpoint: $serverUrl',
                      textAlign: TextAlign.center,
                      style: ForensicTheme.mono(
                        context,
                        fontSize: 11.5,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
