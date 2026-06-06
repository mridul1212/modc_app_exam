import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../models/candidate.dart';
import '../models/exam.dart';
import '../providers/auth_provider.dart';
import '../providers/exam_provider.dart';
import '../utils/secure_exam_mode.dart';
import '../widgets/error_view.dart';
import '../widgets/exam_guidelines_panel.dart';
import '../widgets/exam_timer_bar.dart';
import '../widgets/modc_screen_wrapper.dart';
import '../widgets/question_card.dart';
import '../widgets/submit_confirm_dialog.dart';
import 'submit_result_screen.dart';

class ExamScreen extends StatefulWidget {
  const ExamScreen({super.key, required this.candidate});

  final Candidate candidate;

  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> with WidgetsBindingObserver {
  bool _hasNavigatedToResult = false;
  final ScrollController _scrollController = ScrollController();

  static const _scrollPhysics = BouncingScrollPhysics(
    parent: AlwaysScrollableScrollPhysics(),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _enableSecureMode();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final exam = context.read<ExamProvider>();
      if (exam.exam == null && !exam.isLoading) {
        exam.loadExam(widget.candidate);
      }
    });
  }

  Future<void> _enableSecureMode() async {
    await SecureExamMode.enableExamMode();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollController.dispose();
    SecureExamMode.disableExamMode();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final exam = context.read<ExamProvider>();

    if (state == AppLifecycleState.resumed) {
      SecureExamMode.enableExamMode();
    }

    if (state == AppLifecycleState.paused &&
        exam.status != ExamStatus.submitted &&
        exam.status != ExamStatus.timeUp &&
        exam.status != ExamStatus.submitting &&
        exam.status != ExamStatus.waitingToStart) {
      _showLeaveWarning();
    }
  }

  void _showLeaveWarning() {
    if (!mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.examInProgress),
        content: const Text(AppStrings.stayInApp),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(AppStrings.continueExam),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmSubmit(ExamProvider exam) async {
    if (!exam.canInteract && !exam.isSubmitting) return;

    final confirmed = await SubmitConfirmDialog.show(
      context,
      answeredCount: exam.answeredCount,
      totalQuestions: exam.totalQuestions,
      remainingTime: exam.formattedTime,
    );

    if (confirmed == true) {
      await _submitAndNavigate(exam);
    }
  }

  Future<void> _submitAndNavigate(ExamProvider exam) async {
    final success = await exam.submitExam();
    if (!mounted) return;

    if (success) {
      _hasNavigatedToResult = true;
      await SecureExamMode.disableExamMode();
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => SubmitResultScreen(
            message: exam.submitMessage ?? AppStrings.submitSuccess,
            isAutoSubmit: exam.status == ExamStatus.timeUp,
            candidateName: widget.candidate.fullName,
            rollNumber: widget.candidate.rollNumber,
          ),
        ),
      );
    } else if (exam.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(exam.errorMessage!),
          backgroundColor: Colors.red.shade700,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  Widget? _buildSubmitBar(ExamProvider exam) {
    if (exam.status != ExamStatus.ready) return null;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: FilledButton(
        onPressed: exam.isSubmitting ? null : () => _confirmSubmit(exam),
        style: FilledButton.styleFrom(
          minimumSize: const Size(double.infinity, 52),
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        child: exam.isSubmitting
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Text(
                AppStrings.submitExam,
                style: TextStyle(fontSize: 16),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final exam = context.watch<ExamProvider>();

    if (!_hasNavigatedToResult &&
        exam.status == ExamStatus.timeUp &&
        exam.submitMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted || _hasNavigatedToResult) return;
        _hasNavigatedToResult = true;
        final navigator = Navigator.of(context);
        final message = exam.submitMessage!;
        await SecureExamMode.disableExamMode();
        if (!mounted) return;
        await navigator.pushReplacement(
          MaterialPageRoute(
            builder: (_) => SubmitResultScreen(
              message: message,
              isAutoSubmit: true,
              candidateName: widget.candidate.fullName,
              rollNumber: widget.candidate.rollNumber,
            ),
          ),
        );
      });
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text(AppStrings.backDisabled)),
          );
        }
      },
      child: Scaffold(
        body: ModcScreenWrapper(
          bottomBar: _buildSubmitBar(exam),
          body: _buildBody(exam),
        ),
      ),
    );
  }

  Widget _buildBody(ExamProvider exam) {
    if (exam.isLoading || exam.status == ExamStatus.initial) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(AppStrings.loadingExam),
          ],
        ),
      );
    }

    if (exam.status == ExamStatus.error ||
        exam.status == ExamStatus.examEnded) {
      return ErrorView(
        message: exam.errorMessage ??
            (exam.status == ExamStatus.examEnded
                ? AppStrings.examTimeEnded
                : AppStrings.loadExamFailed),
        statusCode: exam.errorStatusCode,
        onRetry: exam.status == ExamStatus.error
            ? () => exam.loadExam(widget.candidate)
            : null,
        onBack: () {
          context.read<AuthProvider>().logout();
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
      );
    }

    if (exam.exam == null) {
      return const Center(child: Text(AppStrings.noExamData));
    }

    final examData = exam.exam!;
    final canAnswer = exam.canInteract;
    final isWaiting = exam.isWaitingToStart;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExamTimerBar(
          formattedTime: exam.formattedTime,
          answeredCount: exam.answeredCount,
          totalQuestions: exam.totalQuestions,
          examName: examData.examName,
          timerMode: exam.timerMode,
          examStartTime: exam.examStartTime,
          rollNumber: widget.candidate.rollNumber,
          userName: widget.candidate.fullName,
        ),
        if (exam.isSubmitting) const LinearProgressIndicator(minHeight: 3),
        Expanded(
          child: Scrollbar(
            controller: _scrollController,
            thumbVisibility: true,
            radius: const Radius.circular(8),
            child: isWaiting
                ? _buildWaitingView(exam, bottomInset)
                : _buildQuestionList(examData, exam, canAnswer, bottomInset),
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionList(
    ExamData examData,
    ExamProvider exam,
    bool canAnswer,
    double bottomInset,
  ) {
    return CustomScrollView(
      controller: _scrollController,
      physics: _scrollPhysics,
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(12, 10, 12, 16 + bottomInset),
          sliver: SliverList.separated(
            itemCount: examData.questions.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final question = examData.questions[index];
              return QuestionCard(
                key: ValueKey(question.id),
                question: question,
                selectedAnswer: exam.getSelectedAnswer(question.id),
                enabled: canAnswer,
                onSelect: (text) => exam.selectAnswer(question.id, text),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildWaitingView(ExamProvider exam, double bottomInset) {
    return SingleChildScrollView(
      controller: _scrollController,
      physics: _scrollPhysics,
      padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + bottomInset),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange.shade300, width: 1.5),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.hourglass_top,
                  size: 48,
                  color: Colors.orange.shade800,
                ),
                const SizedBox(height: 12),
                Text(
                  AppStrings.examNotStartedYet,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange.shade900,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  AppStrings.waitingShowGuidelines,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.orange.shade800,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  exam.formattedTime,
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange.shade900,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppStrings.waitingForStart,
                  style: TextStyle(
                    color: Colors.orange.shade800,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const ExamGuidelinesPanel(compact: true),
        ],
      ),
    );
  }
}
