class SubmitAnswer {
  const SubmitAnswer({required this.questionId, required this.answer});

  final String questionId;
  final String answer;

  Map<String, dynamic> toJson() => {
        'question_id': questionId,
        'answer': answer,
      };
}

class SubmitPayload {
  const SubmitPayload({
    required this.examId,
    required this.candidateId,
    required this.examBatchId,
    required this.results,
    this.isIncognito = false,
  });

  final String examId;
  final String candidateId;
  final String examBatchId;
  final bool isIncognito;
  final List<SubmitAnswer> results;

  Map<String, dynamic> toJson() => {
        'exam_id': examId,
        'candidate_id': candidateId,
        'exam_batch_id': examBatchId,
        'is_incognito': isIncognito,
        'results': results.map((e) => e.toJson()).toList(),
      };
}
