import 'package:flutter/material.dart';

class ModcLogo extends StatelessWidget {
  const ModcLogo({
    super.key,
    this.size = 120,
    this.showBorder = true,
  });

  final double size;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: showBorder
          ? BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            )
          : null,
      child: ClipOval(
        child: Image.asset(
          'assets/images/modc_logo.png',
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

class ModcAppTitle extends StatelessWidget {
  const ModcAppTitle({
    super.key,
    this.showSubtitle = true,
  });

  final bool showSubtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Text(
          'MODC EXAM',
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            color: const Color(0xFFC62828),
          ),
        ),
        if (showSubtitle) ...[
          const SizedBox(height: 4),
          Text(
            'MODC App',
            textAlign: TextAlign.center,
            style: theme.textTheme.labelLarge?.copyWith(
              color: Colors.grey.shade600,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ],
    );
  }
}
