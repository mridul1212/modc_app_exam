class AppStrings {
  AppStrings._();

  // App
  static const String appTitle = 'MODC EXAM';
  static const String appSubtitle = 'MODC App';

  // Login
  static const String loginTitle = 'পরীক্ষায় লগইন';
  static const String loginSubtitle = 'পরীক্ষা শুরু করতে আপনার তথ্য দিন';
  static const String district = 'জেলা';
  static const String rollNumber = 'রোল নম্বর';
  static const String fullName = 'পূর্ণ নাম';
  static const String loginButton = 'লগইন করুন ও পরীক্ষা শুরু করুন';
  static const String districtRequired = 'জেলা নির্বাচন করুন';
  static const String selectDistrict = 'জেলা নির্বাচন করুন';
  static const String loadingDistricts = 'জেলা তালিকা লোড হচ্ছে...';
  static const String districtsLoadFailed = 'জেলা তালিকা লোড করতে ব্যর্থ';
  static const String rollRequired = 'রোল নম্বর প্রয়োজন';
  static const String nameRequired = 'পূর্ণ নাম প্রয়োজন';

  // Guidelines
  static const String guidelinesTitle = 'পরীক্ষার নিয়মাবলী';
  static const String guidelinesSubtitle =
      'পরীক্ষা শুরু করার আগে নিচের নিয়মগুলো মনোযোগ দিয়ে পড়ুন';
  static const String guidelinesAcceptCheckbox =
      'আমি সব নিয়ম পড়েছি এবং মেনে চলতে সম্মত';
  static const String guidelinesContinue = 'পরীক্ষায় প্রবেশ করুন';
  static const String examNotStartedYet = 'পরীক্ষা এখনো শুরু হয়নি';
  static const String examAlreadyStarted = 'পরীক্ষা ইতিমধ্যে শুরু হয়েছে';
  static const String examNotStartedNotice =
      'পরীক্ষা শুরু না হওয়া পর্যন্ত প্রশ্নের উত্তর দেওয়া যাবে না। নিচের সময় শেষ হলে স্বয়ংক্রিয়ভাবে প্রশ্ন খুলবে।';
  static const String examStartedNotice =
      'পরীক্ষা শুরু হয়ে গেছে। এখনই প্রশ্ন দেখা ও উত্তর দেওয়া শুরু করুন।';
  static const String strictWarningTitle = '⚠ গুরুত্বপূর্ণ সতর্কতা';

  static const List<String> guidelineRules = [
    'স্ক্রিনশট বা স্ক্রিন রেকর্ডিং করা সম্পূর্ণ নিষিদ্ধ।',
    'স্ক্রিন শেয়ার, অন্য অ্যাপ ব্যবহার বা ফোনে কল করা যাবে না।',
    'পরীক্ষার সময় অ্যাপ থেকে বের হওয়া বা অন্য অ্যাপে যাওয়া নিষিদ্ধ।',
    'পরীক্ষা চলাকালীন স্ক্রিন বন্ধ হবে না — স্ক্রিন সচল রাখা হবে।',
    'নিজের উত্তর নিজেই দিতে হবে — কারো সাহায্য নেওয়া বেআইনি।',
    'নির্ধারিত সময়ের মধ্যে উত্তর জমা দিতে হবে।',
    'সময় শেষ হলে আপনার দেওয়া উত্তর স্বয়ংক্রিয়ভাবে জমা হবে।',
    'জমা দেওয়ার আগে উত্তর পরিবর্তন করা যাবে।',
  ];

  static const List<int> highlightRuleIndexes = [0, 1, 2, 4];

  // Exam
  static String userRoll(String roll) => 'রোল: $roll';
  static const String loadingExam = 'পরীক্ষার প্রশ্ন লোড হচ্ছে...';
  static const String waitingForStart = 'পরীক্ষা শুরু হতে বাকি';
  static const String examStartsAt = 'পরীক্ষা শুরু হবে';
  static const String timeRemaining = 'সময় বাকি';
  static const String answered = 'উত্তর দেওয়া';
  static const String submitExam = 'পরীক্ষা জমা দিন';
  static const String submitConfirmTitle = 'পরীক্ষা জমা দেবেন?';
  static const String submitConfirmMessage =
      'আপনি কি নিশ্চিত যে আপনি এখন পরীক্ষার উত্তরপত্র জমা দিতে চান?';
  static const String answeredQuestions = 'উত্তর দেওয়া প্রশ্ন';
  static const String unansweredQuestions = 'উত্তর দেননি';
  static const String submitFinalWarning =
      'জমা দেওয়ার পর আর কোনো উত্তর পরিবর্তন করা যাবে না।';
  static const String submitCancel = 'না, ফিরে যাই';
  static const String submitYes = 'হ্যাঁ, জমা দিন';
  static const String cancel = 'বাতিল';
  static const String submit = 'জমা দিন';
  static const String retry = 'আবার চেষ্টা করুন';
  static const String backToLogin = 'লগইনে ফিরে যান';
  static const String noExamData = 'পরীক্ষার তথ্য পাওয়া যায়নি';
  static const String examInProgress = 'পরীক্ষা চলমান';
  static const String stayInApp =
      'অনুগ্রহ করে পরীক্ষা অ্যাপে থাকুন। পরীক্ষার সময় অ্যাপ ছেড়ে যাওয়া যাবে না।';
  static const String continueExam = 'পরীক্ষা চালিয়ে যান';
  static const String backDisabled = 'পরীক্ষার সময় পিছনে যাওয়া নিষিদ্ধ।';
  static const String pleaseWait =
      'অনুগ্রহ করে অপেক্ষা করুন। পরীক্ষা শীঘ্রই শুরু হবে।';
  static const String waitingShowGuidelines =
      'পরীক্ষা শুরু হওয়া পর্যন্ত নিয়মাবলী মেনে অপেক্ষা করুন। প্রশ্ন শীঘ্রই দেখানো হবে।';

  // Result
  static const String examSubmitted = 'পরীক্ষা জমা হয়েছে';
  static const String timeUpAutoSubmit = 'সময় শেষ — স্বয়ংক্রিয় জমা';
  static const String submitSuccess = 'পরীক্ষা সফলভাবে জমা হয়েছে';
  static const String submitCompleteNotice =
      'আপনার পরীক্ষা জমা সম্পন্ন হয়েছে। আর লগইন বা পরীক্ষা দেওয়া যাবে না। অনুগ্রহ করে অ্যাপ বন্ধ করুন।';
  static const String cannotGoBackAfterSubmit =
      'পরীক্ষা জমা দেওয়ার পর পিছনে যাওয়া যাবে না।';
  static const String cannotLoginAfterSubmit =
      'আপনি ইতিমধ্যে পরীক্ষা জমা দিয়েছেন। আবার লগইন করা যাবে না।';
  static const String closeApp = 'অ্যাপ বন্ধ করুন';

  // Errors
  static const String loginFailed = 'লগইন ব্যর্থ হয়েছে। আবার চেষ্টা করুন।';
  static const String loadExamFailed =
      'পরীক্ষা লোড করতে ব্যর্থ। আবার চেষ্টা করুন।';
  static const String submitFailed = 'জমা দিতে ব্যর্থ। আবার চেষ্টা করুন।';
  static const String noInternet = 'ইন্টারনেট সংযোগ নেই। আবার চেষ্টা করুন।';
  static const String connectionTimeout =
      'সার্ভারে সংযোগ সময় শেষ। আবার চেষ্টা করুন।';
  static const String invalidResponse = 'সার্ভার থেকে ভুল তথ্য এসেছে।';
  static const String examTimeEnded = 'পরীক্ষার সময় শেষ হয়ে গেছে।';
  static const String examNotAvailable = 'পরীক্ষা এখনো খোলা নেই।';
  static const String networkError = 'নেটওয়ার্ক ত্রুটি হয়েছে।';
  static const String acceptRulesRequired =
      'পরীক্ষায় প্রবেশ করতে নিয়মাবলী মেনে নিতে হবে।';

  static String questionCount(int count, int total) => '$count / $total টি';
  static String questionCountOnly(int count) => '$count টি';

  static String submitUnansweredWarning(int count) =>
      'আপনি $count টি প্রশ্নের উত্তর দেননি। জমা দিলে সেগুলো খালি থাকবে।';

  static String answeredCount(int answered, int total) => '$answered / $total';

  static String errorWithCode(String message, int? code) {
    if (code != null) {
      return '$message (কোড: $code)';
    }
    return message;
  }
}
