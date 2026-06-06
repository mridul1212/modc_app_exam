import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/exam_provider.dart';
import 'screens/app_entry_screen.dart';
import 'services/submission_storage.dart';
import 'services/user_session.dart';
import 'l10n/app_strings.dart';
import 'utils/secure_exam_mode.dart';
import 'widgets/app_security_wrapper.dart';

final _userSession = UserSession();
final _submissionStorage = SubmissionStorage();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await SecureExamMode.enableScreenshotProtection();
  } catch (_) {
    // Continue if native secure mode is unavailable.
  }
  runApp(const McqExamApp());
}

class McqExamApp extends StatelessWidget {
  const McqExamApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(
            userSession: _userSession,
            submissionStorage: _submissionStorage,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => ExamProvider(
            userSession: _userSession,
            submissionStorage: _submissionStorage,
          ),
        ),
      ],
      child: AppSecurityWrapper(
        child: MaterialApp(
          title: AppStrings.appTitle,
          debugShowCheckedModeBanner: false,
          locale: const Locale('bn', 'BD'),
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF1565C0),
              brightness: Brightness.light,
            ),
            useMaterial3: true,
            inputDecorationTheme: const InputDecorationTheme(
              border: OutlineInputBorder(),
            ),
          ),
          home: const AppEntryScreen(),
        ),
      ),
    );
  }
}
