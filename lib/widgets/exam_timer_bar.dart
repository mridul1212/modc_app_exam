import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../providers/exam_provider.dart';
import '../utils/time_formatter.dart';

class ExamTimerBar extends StatelessWidget {
  const ExamTimerBar({
    super.key,
    required this.formattedTime,
    required this.answeredCount,
    required this.totalQuestions,
    required this.examName,
    required this.timerMode,
    this.examStartTime,
    this.rollNumber,
    this.userName,
  });

  final String formattedTime;
  final int answeredCount;
  final int totalQuestions;
  final String examName;
  final TimerMode timerMode;
  final DateTime? examStartTime;
  final String? rollNumber;
  final String? userName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isWaiting = timerMode == TimerMode.waitingForStart;
    final isLowTime = !isWaiting && _parseMinutes(formattedTime) < 5;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isWaiting
            ? Colors.orange.shade50
            : theme.colorScheme.primaryContainer,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            examName,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          if (rollNumber != null || userName != null) ...[
            const SizedBox(height: 4),
            Text(
              [
                if (userName != null && userName!.isNotEmpty) userName,
                if (rollNumber != null && rollNumber!.isNotEmpty)
                  AppStrings.userRoll(rollNumber!),
              ].join('  •  '),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                isWaiting ? Icons.hourglass_top : Icons.timer_outlined,
                color: isWaiting
                    ? Colors.orange.shade800
                    : (isLowTime ? Colors.red : theme.colorScheme.primary),
                size: 20,
              ),
              const SizedBox(width: 6),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isWaiting
                        ? AppStrings.waitingForStart
                        : AppStrings.timeRemaining,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isWaiting
                          ? Colors.orange.shade800
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    formattedTime,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isWaiting
                          ? Colors.orange.shade900
                          : (isLowTime ? Colors.red : null),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              if (!isWaiting)
                Text(
                  '${AppStrings.answered}: '
                  '${AppStrings.answeredCount(answeredCount, totalQuestions)}',
                  style: theme.textTheme.bodyMedium,
                ),
            ],
          ),
          if (isWaiting && examStartTime != null) ...[
            const SizedBox(height: 6),
            Text(
              '${AppStrings.examStartsAt}: '
              '${TimeFormatter.formatDateTimeBn(examStartTime!)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.orange.shade800,
              ),
            ),
          ],
        ],
      ),
    );
  }

  int _parseMinutes(String time) {
    final parts = time.split(':');
    if (parts.length == 3) {
      final hours = int.tryParse(parts[0]) ?? 0;
      final minutes = int.tryParse(parts[1]) ?? 0;
      return hours * 60 + minutes;
    }
    if (parts.length == 2) {
      return int.tryParse(parts[0]) ?? 0;
    }
    return 0;
  }
}
