import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_strings.dart';
import '../widgets/modc_screen_wrapper.dart';

class SubmitResultScreen extends StatelessWidget {
  const SubmitResultScreen({
    super.key,
    required this.message,
    this.isAutoSubmit = false,
    this.candidateName,
    this.rollNumber,
  });

  final String message;
  final bool isAutoSubmit;
  final String? candidateName;
  final String? rollNumber;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text(AppStrings.cannotGoBackAfterSubmit)),
          );
        }
      },
      child: Scaffold(
        body: ModcScreenWrapper(
          body: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isAutoSubmit
                        ? Icons.timer_off_outlined
                        : Icons.check_circle,
                    size: 80,
                    color: isAutoSubmit ? Colors.orange : Colors.green,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    isAutoSubmit
                        ? AppStrings.timeUpAutoSubmit
                        : AppStrings.examSubmitted,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (candidateName != null && candidateName!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      candidateName!,
                      style: theme.textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                  if (rollNumber != null && rollNumber!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      AppStrings.userRoll(rollNumber!),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Text(
                    message,
                    style: theme.textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue.shade800),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            AppStrings.submitCompleteNotice,
                            style: TextStyle(
                              color: Colors.blue.shade900,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  OutlinedButton.icon(
                    onPressed: () => SystemNavigator.pop(),
                    icon: const Icon(Icons.exit_to_app),
                    label: const Text(AppStrings.closeApp),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
