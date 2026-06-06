import 'package:flutter/material.dart';

/// Wraps screen content with SafeArea and consistent background padding.
class ModcScreenWrapper extends StatelessWidget {
  const ModcScreenWrapper({
    super.key,
    required this.body,
    this.bottomBar,
    this.backgroundColor,
    this.safeBottom = true,
    this.safeTop = true,
  });

  final Widget body;
  final Widget? bottomBar;
  final Color? backgroundColor;
  final bool safeBottom;
  final bool safeTop;

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? Theme.of(context).scaffoldBackgroundColor;

    return ColoredBox(
      color: bg,
      child: SafeArea(
        top: safeTop,
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: body,
            ),
            if (bottomBar != null)
              SafeArea(
                top: false,
                bottom: safeBottom,
                child: bottomBar!,
              ),
          ],
        ),
      ),
    );
  }
}
