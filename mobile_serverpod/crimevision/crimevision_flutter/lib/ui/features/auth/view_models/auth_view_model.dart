import 'package:crimevision/data/services/forensic_api_gateway.dart';
import 'package:flutter/foundation.dart';

/// Manages investigator authentication state and theme preference.
class AuthViewModel extends ChangeNotifier {
  AuthViewModel({required this.gateway}) {
    _isAuthenticated = gateway.isAuthenticated;
    gateway.isAuthenticatedListenable.addListener(_onAuthChanged);
  }

  final ForensicApiGateway gateway;
  bool _isAuthenticated = false;
  bool _isBusy = false;
  String? _error;

  bool get isAuthenticated => _isAuthenticated;
  bool get isBusy => _isBusy;
  String? get error => _error;

  void _onAuthChanged() {
    final next = gateway.isAuthenticatedListenable.value;
    if (next != _isAuthenticated) {
      _isAuthenticated = next;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    _isBusy = true;
    _error = null;
    notifyListeners();
    try {
      await gateway.signOut();
    } catch (e) {
      _error = 'Sign out failed: $e';
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    gateway.isAuthenticatedListenable.removeListener(_onAuthChanged);
    super.dispose();
  }
}
