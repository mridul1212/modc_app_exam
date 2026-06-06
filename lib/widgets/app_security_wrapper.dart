import 'package:flutter/material.dart';

import '../utils/secure_exam_mode.dart';

/// Re-applies screenshot protection whenever the app returns to foreground.
class AppSecurityWrapper extends StatefulWidget {
  const AppSecurityWrapper({super.key, required this.child});

  final Widget child;

  @override
  State<AppSecurityWrapper> createState() => _AppSecurityWrapperState();
}

class _AppSecurityWrapperState extends State<AppSecurityWrapper>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      SecureExamMode.reapplyProtection();
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
