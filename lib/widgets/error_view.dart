import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';

class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    required this.message,
    this.statusCode,
    this.onRetry,
    this.onBack,
    this.retryLabel = AppStrings.retry,
    this.backLabel = AppStrings.backToLogin,
  });

  final String message;
  final int? statusCode;
  final VoidCallback? onRetry;
  final VoidCallback? onBack;
  final String retryLabel;
  final String backLabel;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red.shade700),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
            if (statusCode != null) ...[
              const SizedBox(height: 8),
              Text(
                'স্ট্যাটাস কোড: $statusCode',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
            if (onRetry != null) ...[
              const SizedBox(height: 24),
              FilledButton(
                onPressed: onRetry,
                child: Text(retryLabel),
              ),
            ],
            if (onBack != null) ...[
              const SizedBox(height: 12),
              TextButton(
                onPressed: onBack,
                child: Text(backLabel),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
