import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../services/submission_storage.dart';
import 'login_screen.dart';
import 'submit_result_screen.dart';

class AppEntryScreen extends StatefulWidget {
  const AppEntryScreen({super.key});

  @override
  State<AppEntryScreen> createState() => _AppEntryScreenState();
}

class _AppEntryScreenState extends State<AppEntryScreen> {
  final _storage = SubmissionStorage();

  @override
  void initState() {
    super.initState();
    _checkEntry();
  }

  Future<void> _checkEntry() async {
    final info = await _storage.getSubmittedInfo();
    if (!mounted) return;

    if (info != null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => SubmitResultScreen(
            message: info.message.isNotEmpty
                ? info.message
                : AppStrings.submitSuccess,
            isAutoSubmit: info.isAutoSubmit,
            candidateName: info.candidateName,
            rollNumber: info.rollNumber,
          ),
        ),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
