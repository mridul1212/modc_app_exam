import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';

class ExamGuidelinesPanel extends StatelessWidget {
  const ExamGuidelinesPanel({
    super.key,
    this.compact = false,
    this.showSubtitle = false,
  });

  final bool compact;
  final bool showSubtitle;

  static const _sectionGap = 20.0;
  static const _itemGap = 12.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final regularRules = AppStrings.guidelineRules.asMap().entries.where(
          (entry) =>
              compact
                  ? !AppStrings.highlightRuleIndexes.contains(entry.key)
                  : !AppStrings.highlightRuleIndexes.contains(entry.key),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            color: Colors.red.shade50,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.red.shade300, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.gpp_bad, color: Colors.red.shade800, size: 24),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      AppStrings.strictWarningTitle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: Colors.red.shade900,
                        fontWeight: FontWeight.bold,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...AppStrings.highlightRuleIndexes.map((index) {
                final isLast =
                    index == AppStrings.highlightRuleIndexes.last;
                return Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          '•',
                          style: TextStyle(
                            color: Colors.red.shade900,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            height: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          AppStrings.guidelineRules[index],
                          style: TextStyle(
                            color: Colors.red.shade900,
                            fontWeight: FontWeight.w600,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        if (showSubtitle && !compact) ...[
          const SizedBox(height: _sectionGap),
          Text(
            AppStrings.guidelinesSubtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.grey.shade700,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
        ],
        ...regularRules.map((entry) {
          return Padding(
            padding: const EdgeInsets.only(bottom: _itemGap),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${entry.key + 1}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      entry.value,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        height: 1.45,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
