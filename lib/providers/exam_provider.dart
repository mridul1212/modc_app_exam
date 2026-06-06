import 'dart:async';

import 'package:flutter/foundation.dart';

import '../l10n/app_strings.dart';
import '../models/candidate.dart';
import '../models/exam.dart';
import '../models/submit_payload.dart';
import '../services/api_client.dart';
import '../services/exam_service.dart';
import '../services/submission_storage.dart';
import '../services/user_session.dart';
import '../utils/time_formatter.dart';

enum ExamStatus {
  initial,
  loading,
  waitingToStart,
  ready,
  submitting,
  submitted,
  error,
  timeUp,
  examEnded,
}

enum TimerMode { waitingForStart, examRunning }

class ExamProvider extends ChangeNotifier {
  ExamProvider({
    ExamService? examService,
    UserSession? userSession,
    SubmissionStorage? submissionStorage,
  })  : _examService = examService ?? ExamService(),
        _userSession = userSession ?? UserSession(),
        _submissionStorage = submissionStorage ?? SubmissionStorage();

  final ExamService _examService;
  final UserSession _userSession;
  final SubmissionStorage _submissionStorage;

  ExamStatus _status = ExamStatus.initial;
  ExamData? _exam;
  Candidate? _candidate;
  String? _errorMessage;
  String? _submitMessage;
  int? _errorStatusCode;

  final Map<String, String> _answers = {};
  int _remainingSeconds = 0;
  TimerMode _timerMode = TimerMode.examRunning;
  DateTime? _examStartTime;
  Timer? _timer;
  bool _isActionLocked = false;

  ExamStatus get status => _status;
  ExamData? get exam => _exam;
  String? get errorMessage => _errorMessage;
  int? get errorStatusCode => _errorStatusCode;
  String? get submitMessage => _submitMessage;
  int get remainingSeconds => _remainingSeconds;
  TimerMode get timerMode => _timerMode;
  DateTime? get examStartTime => _examStartTime;
  Map<String, String> get answers => Map.unmodifiable(_answers);

  int get answeredCount => _answers.length;
  int get totalQuestions => _exam?.questions.length ?? 0;

  String get formattedTime => TimeFormatter.formatCountdown(_remainingSeconds);

  String get timerLabel => _timerMode == TimerMode.waitingForStart
      ? AppStrings.waitingForStart
      : AppStrings.timeRemaining;

  bool get isLoading => _status == ExamStatus.loading;
  bool get isSubmitting => _status == ExamStatus.submitting;
  bool get isWaitingToStart => _status == ExamStatus.waitingToStart;
  bool get canInteract =>
      _status == ExamStatus.ready && !_isActionLocked && _remainingSeconds > 0;

  String? getSelectedAnswer(String questionId) => _answers[questionId];

  Future<void> loadExam(Candidate candidate) async {
    if (_isActionLocked) return;
    _isActionLocked = true;

    _candidate = candidate;
    _status = ExamStatus.loading;
    _errorMessage = null;
    _errorStatusCode = null;
    _submitMessage = null;
    _answers.clear();
    notifyListeners();

    try {
      _exam = await _examService.fetchCurrentExam(token: candidate.token);
      _setupExamSchedule();
      notifyListeners();
    } on ApiException catch (e) {
      _status = ExamStatus.error;
      _errorMessage = AppStrings.errorWithCode(e.message, e.statusCode);
      _errorStatusCode = e.statusCode;
      notifyListeners();
    } catch (_) {
      _status = ExamStatus.error;
      _errorMessage = AppStrings.loadExamFailed;
      notifyListeners();
    } finally {
      _isActionLocked = false;
    }
  }

  void _setupExamSchedule() {
    final exam = _exam!;
    final window = exam.window;
    final now = DateTime.now().toUtc();

    if (window == null) {
      _beginExamTimer(exam.durationMinutes * 60);
      return;
    }

    _examStartTime = window.startTime;

    if (now.isBefore(window.startTime)) {
      _timerMode = TimerMode.waitingForStart;
      _status = ExamStatus.waitingToStart;
      _remainingSeconds = window.startTime.difference(now).inSeconds;
      _startTickTimer(_onWaitingTick);
      return;
    }

    if (now.isAfter(window.examEndTime)) {
      _status = ExamStatus.examEnded;
      _errorMessage = AppStrings.examTimeEnded;
      return;
    }

    _beginExamFromCurrentTime(exam, window, now);
  }

  void _beginExamFromCurrentTime(ExamData exam, ExamWindow window, DateTime now) {
    final untilEnd = window.examEndTime.difference(now).inSeconds;
    final fullDuration = exam.durationMinutes * 60;
    final seconds = untilEnd < fullDuration ? untilEnd : fullDuration;

    if (seconds <= 0) {
      _status = ExamStatus.examEnded;
      _errorMessage = AppStrings.examTimeEnded;
      return;
    }

    _beginExamTimer(seconds);
  }

  void _beginExamTimer(int seconds) {
    _timerMode = TimerMode.examRunning;
    _status = ExamStatus.ready;
    _remainingSeconds = seconds;
    _startTickTimer(_onExamTick);
  }

  void _onWaitingTick() {
    if (_remainingSeconds <= 0) {
      _stopTimer();
      if (_exam != null) {
        _beginExamTimer(_exam!.durationMinutes * 60);
        notifyListeners();
      }
      return;
    }
    _remainingSeconds--;
    notifyListeners();
  }

  void _onExamTick() {
    if (_remainingSeconds <= 0) {
      _onTimeUp();
      return;
    }
    _remainingSeconds--;
    notifyListeners();
  }

  void _startTickTimer(void Function() onTick) {
    _stopTimer();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => onTick());
  }

  void selectAnswer(String questionId, String answerText) {
    if (!canInteract) return;
    _answers[questionId] = answerText.trim();
    notifyListeners();
  }

  Future<bool> submitExam({bool isAutoSubmit = false}) async {
    if (_isActionLocked || _candidate == null || _exam == null) {
      return false;
    }
    if (_status == ExamStatus.submitting ||
        _status == ExamStatus.submitted ||
        _status == ExamStatus.waitingToStart) {
      return false;
    }

    _isActionLocked = true;
    _status = ExamStatus.submitting;
    _errorMessage = null;
    _errorStatusCode = null;
    notifyListeners();

    try {
      final results = _answers.entries
          .map(
            (entry) => SubmitAnswer(
              questionId: entry.key,
              answer: entry.value,
            ),
          )
          .toList();

      final candidateId =
          _userSession.candidateId ?? _candidate!.id;

      final payload = SubmitPayload(
        examId: _exam!.examId,
        candidateId: candidateId,
        examBatchId: _exam!.batchId,
        results: results,
      );

      final response = await _examService.submitResult(
        payload: payload,
        token: _candidate!.token,
      );

      _stopTimer();
      _status = isAutoSubmit ? ExamStatus.timeUp : ExamStatus.submitted;
      _submitMessage =
          (response['message'] ?? AppStrings.submitSuccess).toString();

      await _submissionStorage.markExamCompleted(
        rollNumber: _userSession.rollNumber ?? _candidate!.rollNumber,
        candidateName: _userSession.fullName ?? _candidate!.fullName,
        message: _submitMessage!,
        isAutoSubmit: isAutoSubmit,
      );

      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _status = ExamStatus.ready;
      _errorMessage = AppStrings.errorWithCode(e.message, e.statusCode);
      _errorStatusCode = e.statusCode;
      notifyListeners();
      return false;
    } catch (_) {
      _status = ExamStatus.ready;
      _errorMessage = AppStrings.submitFailed;
      notifyListeners();
      return false;
    } finally {
      _isActionLocked = false;
    }
  }

  Future<void> _onTimeUp() async {
    _stopTimer();
    if (_status == ExamStatus.submitting || _status == ExamStatus.submitted) {
      return;
    }
    await submitExam(isAutoSubmit: true);
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void reset() {
    _stopTimer();
    _status = ExamStatus.initial;
    _exam = null;
    _candidate = null;
    _errorMessage = null;
    _errorStatusCode = null;
    _submitMessage = null;
    _answers.clear();
    _remainingSeconds = 0;
    _timerMode = TimerMode.examRunning;
    _examStartTime = null;
    _isActionLocked = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _stopTimer();
    super.dispose();
  }
}
