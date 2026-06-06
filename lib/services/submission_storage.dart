import 'package:shared_preferences/shared_preferences.dart';

class SubmittedExamInfo {
  const SubmittedExamInfo({
    required this.rollNumber,
    required this.candidateName,
    required this.message,
    required this.isAutoSubmit,
  });

  final String rollNumber;
  final String candidateName;
  final String message;
  final bool isAutoSubmit;
}

/// Persists exam submission so user cannot login again after submit.
class SubmissionStorage {
  static const _completedKey = 'exam_completed';
  static const _rollKey = 'submitted_roll';
  static const _nameKey = 'submitted_name';
  static const _messageKey = 'submit_message';
  static const _autoSubmitKey = 'submit_auto';

  Future<bool> isExamCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_completedKey) ?? false;
  }

  Future<void> markExamCompleted({
    required String rollNumber,
    required String candidateName,
    required String message,
    bool isAutoSubmit = false,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_completedKey, true);
    await prefs.setString(_rollKey, rollNumber);
    await prefs.setString(_nameKey, candidateName);
    await prefs.setString(_messageKey, message);
    await prefs.setBool(_autoSubmitKey, isAutoSubmit);
  }

  Future<SubmittedExamInfo?> getSubmittedInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final completed = prefs.getBool(_completedKey) ?? false;
    if (!completed) return null;

    return SubmittedExamInfo(
      rollNumber: prefs.getString(_rollKey) ?? '',
      candidateName: prefs.getString(_nameKey) ?? '',
      message: prefs.getString(_messageKey) ?? '',
      isAutoSubmit: prefs.getBool(_autoSubmitKey) ?? false,
    );
  }
}
