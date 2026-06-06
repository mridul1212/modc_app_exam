import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';

class SubmitConfirmDialog extends StatelessWidget {
  const SubmitConfirmDialog({
    super.key,
    required this.answeredCount,
    required this.totalQuestions,
    required this.remainingTime,
  });

  final int answeredCount;
  final int totalQuestions;
  final String remainingTime;

  static Future<bool?> show(
    BuildContext context, {
    required int answeredCount,
    required int totalQuestions,
    required String remainingTime,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => SubmitConfirmDialog(
        answeredCount: answeredCount,
        totalQuestions: totalQuestions,
        remainingTime: remainingTime,
      ),
    );
  }

  int get unansweredCount => totalQuestions - answeredCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasUnanswered = unansweredCount > 0;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      icon: Icon(
        Icons.assignment_turned_in_outlined,
        size: 48,
        color: theme.colorScheme.primary,
      ),
      title: const Text(
        AppStrings.submitConfirmTitle,
        textAlign: TextAlign.center,
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              AppStrings.submitConfirmMessage,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
            ),
            const SizedBox(height: 16),
            _InfoRow(
              icon: Icons.check_circle_outline,
              iconColor: Colors.green.shade700,
              label: AppStrings.answeredQuestions,
              value: AppStrings.questionCount(answeredCount, totalQuestions),
            ),
            const SizedBox(height: 8),
            _InfoRow(
              icon: Icons.highlight_off_outlined,
              iconColor: hasUnanswered ? Colors.orange.shade800 : Colors.grey,
              label: AppStrings.unansweredQuestions,
              value: AppStrings.questionCountOnly(unansweredCount),
            ),
            const SizedBox(height: 8),
            _InfoRow(
              icon: Icons.timer_outlined,
              iconColor: theme.colorScheme.primary,
              label: AppStrings.timeRemaining,
              value: remainingTime,
            ),
            if (hasUnanswered) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.orange.shade800,
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        AppStrings.submitUnansweredWarning(unansweredCount),
                        style: TextStyle(
                          color: Colors.orange.shade900,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            Text(
              AppStrings.submitFinalWarning,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.red.shade700,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
      actionsAlignment: MainAxisAlignment.spaceEvenly,
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(false),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
          child: const Text(AppStrings.submitCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: Colors.green.shade700,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
          child: const Text(AppStrings.submitYes),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: iconColor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 14),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
