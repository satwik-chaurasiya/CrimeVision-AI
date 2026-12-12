import 'package:crimevision/data/repositories/case_repository.dart';
import 'package:crimevision/domain/models/forensic_models.dart';
import 'package:flutter/foundation.dart';

/// ViewModel for the Cases dashboard (list, create, demo generation, delete).
class CasesViewModel extends ChangeNotifier {
  CasesViewModel({required this.repository});

  final CaseRepository repository;

  List<ForensicCaseSummary> _cases = const [];
  bool _isLoading = false;
  bool _isMutating = false;
  String? _error;

  List<ForensicCaseSummary> get cases => _cases;
  bool get isLoading => _isLoading;
  bool get isMutating => _isMutating;
  String? get error => _error;

  Future<void> loadCases() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _cases = await repository.fetchCases();
    } catch (e) {
      _error = 'Unable to load cases: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ForensicCaseBundle?> createCase({
    required String title,
    required String description,
  }) async {
    _isMutating = true;
    _error = null;
    notifyListeners();
    try {
      final bundle = await repository.createCase(
        title: title,
        description: description,
      );
      await loadCases();
      return bundle;
    } catch (e) {
      _error = 'Could not create case: $e';
      return null;
    } finally {
      _isMutating = false;
      notifyListeners();
    }
  }

  Future<ForensicCaseBundle?> createDemoCase() async {
    _isMutating = true;
    _error = null;
    notifyListeners();
    try {
      final bundle = await repository.createDemoCase();
      await loadCases();
      return bundle;
    } catch (e) {
      _error = 'Demo case creation failed: $e';
      return null;
    } finally {
      _isMutating = false;
      notifyListeners();
    }
  }

  Future<bool> deleteCase(String caseUid) async {
    _isMutating = true;
    _error = null;
    notifyListeners();
    try {
      await repository.deleteCase(caseUid);
      _cases = _cases.where((c) => c.caseUid != caseUid).toList();
      return true;
    } catch (e) {
      _error = 'Delete failed: $e';
      return false;
    } finally {
      _isMutating = false;
      notifyListeners();
    }
  }
}
