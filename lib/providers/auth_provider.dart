import 'package:flutter/foundation.dart';

import '../l10n/app_strings.dart';
import '../models/candidate.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/submission_storage.dart';
import '../services/user_session.dart';

enum AuthStatus { initial, loading, authenticated, error }

class AuthProvider extends ChangeNotifier {
  AuthProvider({
    AuthService? authService,
    UserSession? userSession,
    SubmissionStorage? submissionStorage,
  })  : _authService = authService ?? AuthService(),
        _userSession = userSession ?? UserSession(),
        _submissionStorage = submissionStorage ?? SubmissionStorage();

  final AuthService _authService;
  final UserSession _userSession;
  final SubmissionStorage _submissionStorage;

  AuthStatus _status = AuthStatus.initial;
  Candidate? _candidate;
  String? _errorMessage;
  int? _errorStatusCode;
  bool _isSubmitting = false;

  AuthStatus get status => _status;
  Candidate? get candidate => _candidate;
  UserSession get session => _userSession;
  String? get errorMessage => _errorMessage;
  int? get errorStatusCode => _errorStatusCode;
  bool get isLoading => _status == AuthStatus.loading;
  bool get isAuthenticated =>
      _status == AuthStatus.authenticated && _candidate != null;

  String? get savedUserId => _userSession.candidateId;
  String? get savedRollNumber => _userSession.rollNumber;

  Future<bool> login({
    required String district,
    required String rollNumber,
    required String fullName,
  }) async {
    if (_isSubmitting) return false;
    _isSubmitting = true;

    _status = AuthStatus.loading;
    _errorMessage = null;
    _errorStatusCode = null;
    notifyListeners();

    try {
      final alreadySubmitted = await _submissionStorage.isExamCompleted();
      if (alreadySubmitted) {
        _status = AuthStatus.error;
        _errorMessage = AppStrings.cannotLoginAfterSubmit;
        notifyListeners();
        return false;
      }

      _candidate = await _authService.login(
        district: district.trim(),
        rollNumber: rollNumber.trim(),
        fullName: fullName.trim(),
      );

      // Save user id and roll from login response (memory only).
      _userSession.save(_candidate!);

      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _status = AuthStatus.error;
      _errorMessage = AppStrings.errorWithCode(e.message, e.statusCode);
      _errorStatusCode = e.statusCode;
      notifyListeners();
      return false;
    } catch (_) {
      _status = AuthStatus.error;
      _errorMessage = AppStrings.loginFailed;
      notifyListeners();
      return false;
    } finally {
      _isSubmitting = false;
    }
  }

  void logout() {
    _candidate = null;
    _userSession.clear();
    _status = AuthStatus.initial;
    _errorMessage = null;
    _errorStatusCode = null;
    notifyListeners();
  }
}
