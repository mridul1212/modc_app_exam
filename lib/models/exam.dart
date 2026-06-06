class ExamOption {
  const ExamOption({required this.optionKey, required this.text});

  final String optionKey;
  final String text;

  factory ExamOption.fromJson(Map<String, dynamic> json) {
    return ExamOption(
      optionKey: (json['option_key'] ?? '').toString(),
      text: (json['text'] ?? '').toString().trim(),
    );
  }
}

class ExamQuestion {
  const ExamQuestion({
    required this.id,
    required this.questionNumber,
    required this.questionText,
    required this.options,
    required this.mark,
  });

  final String id;
  final int questionNumber;
  final String questionText;
  final List<ExamOption> options;
  final int mark;

  factory ExamQuestion.fromJson(Map<String, dynamic> json) {
    final optionsJson = json['options'] as List<dynamic>? ?? [];
    return ExamQuestion(
      id: (json['id'] ?? '').toString(),
      questionNumber: json['question_number'] as int? ?? 0,
      questionText: (json['question_text'] ?? '').toString(),
      options: optionsJson
          .map((e) => ExamOption.fromJson(e as Map<String, dynamic>))
          .toList(),
      mark: json['mark'] as int? ?? 1,
    );
  }
}

class ExamWindow {
  const ExamWindow({
    required this.startTime,
    required this.examEndTime,
    required this.submitEndTime,
    required this.canAccessQuestions,
    required this.canSubmit,
    required this.remainingExamMinutes,
    required this.remainingSubmitMinutes,
  });

  final DateTime startTime;
  final DateTime examEndTime;
  final DateTime submitEndTime;
  final bool canAccessQuestions;
  final bool canSubmit;
  final int remainingExamMinutes;
  final int remainingSubmitMinutes;

  factory ExamWindow.fromJson(Map<String, dynamic> json) {
    return ExamWindow(
      startTime: _parseDate(json['start_time']),
      examEndTime: _parseDate(json['exam_end_time']),
      submitEndTime: _parseDate(json['submit_end_time']),
      canAccessQuestions: json['can_access_questions'] as bool? ?? false,
      canSubmit: json['can_submit'] as bool? ?? false,
      remainingExamMinutes: json['remaining_exam_minutes'] as int? ?? 0,
      remainingSubmitMinutes: json['remaining_submit_minutes'] as int? ?? 0,
    );
  }

  static DateTime _parseDate(dynamic value) {
    if (value == null) return DateTime.now().toUtc();
    return DateTime.parse(value.toString()).toUtc();
  }
}

class ExamData {
  const ExamData({
    required this.examId,
    required this.examName,
    required this.batchName,
    required this.batchId,
    required this.durationMinutes,
    required this.totalQuestions,
    required this.questions,
    this.window,
  });

  final String examId;
  final String examName;
  final String batchName;
  final String batchId;
  final int durationMinutes;
  final int totalQuestions;
  final List<ExamQuestion> questions;
  final ExamWindow? window;

  factory ExamData.fromJson(Map<String, dynamic> json) {
    final questionsJson = json['questions'] as List<dynamic>? ?? [];
    final windowJson = json['window'];

    return ExamData(
      examId: (json['exam_id'] ?? '').toString(),
      examName: (json['exam_name'] ?? '').toString(),
      batchName: (json['batch_name'] ?? '').toString(),
      batchId: (json['batch_id'] ?? '').toString(),
      durationMinutes: json['duration_minutes'] as int? ?? 30,
      totalQuestions: json['total_questions'] as int? ?? 0,
      questions: questionsJson
          .map((e) => ExamQuestion.fromJson(e as Map<String, dynamic>))
          .toList(),
      window: windowJson is Map<String, dynamic>
          ? ExamWindow.fromJson(windowJson)
          : null,
    );
  }
}