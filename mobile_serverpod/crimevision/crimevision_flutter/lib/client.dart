import 'dart:async';

import 'package:crimevision_client/crimevision_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';

late final Client client;
late final String resolvedServerUrl;

/// Resolves the Serverpod API URL and maps `localhost` to `10.0.2.2` on Android emulators.
Future<String> resolvePlatformServerUrl() async {
  var raw = await getServerUrl();
  if (raw.contains('://localhost')) {
    raw = raw.replaceFirst('://localhost', '://$localhost');
  }
  if (!raw.endsWith('/')) {
    raw = '$raw/';
  }
  return raw;
}

Future<void> initializeClient() async {
  resolvedServerUrl = await resolvePlatformServerUrl();
  client = Client(resolvedServerUrl)
    ..connectivityMonitor = FlutterConnectivityMonitor()
    ..authSessionManager = FlutterAuthSessionManager();
  unawaited(client.auth.initialize());
}
