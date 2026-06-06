import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../models/candidate.dart';
import '../providers/auth_provider.dart';
import '../providers/exam_provider.dart';
import '../utils/secure_exam_mode.dart';
import '../utils/time_formatter.dart';
import '../widgets/error_view.dart';
import '../widgets/exam_guidelines_panel.dart';
import 'exam_screen.dart';

class GuidelinesScreen extends StatefulWidget {
  const GuidelinesScreen({super.key, required this.candidate});

  final Candidate candidate;

  @override
  State<GuidelinesScreen> createState() => _GuidelinesScreenState();
}

class _GuidelinesScreenState extends State<GuidelinesScreen> {
  bool _accepted = false;

  static const _horizontalPadding = 16.0;
  static const _sectionGap = 20.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ExamProvider>().loadExam(widget.candidate);
    });
  }

  Future<void> _enterExam() async {
    if (!_accepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.acceptRulesRequired)),
      );
      return;
    }

    await SecureExamMode.enableExamMode();

    if (!mounted) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ExamScreen(candidate: widget.candidate),
      ),
    );
  }

  bool _showBottomBar(ExamProvider exam) {
    return !exam.isLoading &&
        exam.status != ExamStatus.error &&
        exam.status != ExamStatus.examEnded;
  }

  Widget _buildBottomBar() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(color: Colors.grey.shade200),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Material(
                color: Theme.of(context).colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(12),
                child: CheckboxListTile(
                  value: _accepted,
                  onChanged: (value) {
                    setState(() => _accepted = value ?? false);
                  },
                  title: const Text(
                    AppStrings.guidelinesAcceptCheckbox,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  dense: true,
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _accepted ? _enterExam : null,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 52),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text(
                  AppStrings.guidelinesContinue,
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final exam = context.watch<ExamProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.appTitle),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _buildBody(exam, theme)),
          if (_showBottomBar(exam)) _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildBody(ExamProvider exam, ThemeData theme) {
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

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(
        _horizontalPadding,
        12,
        _horizontalPadding,
        20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ExamStatusBanner(
            isWaiting: exam.isWaitingToStart,
            countdown: exam.formattedTime,
            examStartTime: exam.examStartTime,
            examName: exam.exam?.examName,
            rollNumber: widget.candidate.rollNumber,
            userName: widget.candidate.fullName,
          ),
          const SizedBox(height: _sectionGap),
          Text(
            AppStrings.guidelinesTitle,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            AppStrings.guidelinesSubtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.grey.shade700,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          const ExamGuidelinesPanel(),
        ],
      ),
    );
  }
}

class _ExamStatusBanner extends StatelessWidget {
  const _ExamStatusBanner({
    required this.isWaiting,
    required this.countdown,
    this.examStartTime,
    this.examName,
    this.rollNumber,
    this.userName,
  });

  final bool isWaiting;
  final String countdown;
  final DateTime? examStartTime;
  final String? examName;
  final String? rollNumber;
  final String? userName;

  @override
  Widget build(BuildContext context) {
    final color = isWaiting ? Colors.orange : Colors.green;
    final bgColor = isWaiting ? Colors.orange.shade50 : Colors.green.shade50;
    final hasUserInfo = (userName != null && userName!.isNotEmpty) ||
        (rollNumber != null && rollNumber!.isNotEmpty);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.shade300, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (examName != null && examName!.isNotEmpty) ...[
            Text(
              examName!,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (hasUserInfo) ...[
            Text(
              [
                if (userName != null && userName!.isNotEmpty) userName,
                if (rollNumber != null && rollNumber!.isNotEmpty)
                  AppStrings.userRoll(rollNumber!),
              ].join('  •  '),
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: 13,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 14),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  isWaiting ? Icons.hourglass_top : Icons.play_circle_fill,
                  color: color.shade800,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isWaiting
                          ? AppStrings.examNotStartedYet
                          : AppStrings.examAlreadyStarted,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        height: 1.3,
                        color: color.shade900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isWaiting
                          ? AppStrings.examNotStartedNotice
                          : AppStrings.examStartedNotice,
                      style: TextStyle(
                        color: color.shade800,
                        height: 1.45,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (isWaiting) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.orange.shade300),
              ),
              child: Column(
                children: [
                  Text(
                    AppStrings.waitingForStart,
                    style: TextStyle(
                      color: Colors.orange.shade800,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    countdown,
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange.shade900,
                      letterSpacing: 2,
                      height: 1.1,
                    ),
                  ),
                  if (examStartTime != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      '${AppStrings.examStartsAt}: '
                      '${TimeFormatter.formatDateTimeBn(examStartTime!)}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.35,
                        color: Colors.orange.shade800,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
