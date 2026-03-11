// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'KrishiMandal';

  @override
  String get tagline => 'Farm intelligence in your language';

  @override
  String get continueLabel => 'Continue';

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get languageHint => 'You can change this later from your profile.';

  @override
  String get english => 'English';

  @override
  String get kannada => 'Kannada';

  @override
  String get hindi => 'Hindi';

  @override
  String get marathi => 'Marathi';

  @override
  String get phoneTitle => 'Sign in with phone';

  @override
  String get phoneSubtitle => 'We will send a one-time code to this number.';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get sendOtp => 'Send OTP';

  @override
  String get otpTitle => 'Enter verification code';

  @override
  String get otpSubtitle => 'Demo code: 123456';

  @override
  String get verify => 'Verify';

  @override
  String get invalidOtp => 'The code is incorrect. Use 123456 in demo mode.';

  @override
  String get onboardingTitle => 'Tell us about your farm';

  @override
  String get fullName => 'Farmer name';

  @override
  String get district => 'District';

  @override
  String get farmSize => 'Farm size (acres)';

  @override
  String get primaryCrop => 'Primary crop';

  @override
  String get consent =>
      'I consent to using my farm data to provide recommendations.';

  @override
  String get finishSetup => 'Finish setup';

  @override
  String get requiredField => 'This field is required';

  @override
  String get dashboard => 'Home';

  @override
  String get farm => 'My farm';

  @override
  String get market => 'Market';

  @override
  String get schemes => 'Schemes';

  @override
  String greeting(String name) {
    return 'Namaste, $name';
  }

  @override
  String get farmHealth => 'Farm health';

  @override
  String get weather => 'Weather';

  @override
  String get alerts => 'Alerts';

  @override
  String get mandiPrice => 'Mandi price';

  @override
  String get matchedSchemes => 'Matched schemes';

  @override
  String harvestIn(int days) {
    return 'Harvest in $days days';
  }

  @override
  String get viewDetails => 'View details';

  @override
  String get soil => 'Soil';

  @override
  String get season => 'Season';

  @override
  String get growth => 'Growth';

  @override
  String get satelliteView => 'Satellite crop view';

  @override
  String get healthy => 'Healthy';

  @override
  String get needsAttention => 'Needs attention';

  @override
  String get priceForecast => 'Price forecast';

  @override
  String get sellAdvice => 'Sell / store advice';

  @override
  String get currentPrice => 'Current price';

  @override
  String get forecast7d => '7-day forecast';

  @override
  String get netRealization => 'Net realization';

  @override
  String get eligibility => 'Eligibility';

  @override
  String get benefit => 'Benefit';

  @override
  String get apply => 'Apply';

  @override
  String get applied => 'Application submitted';

  @override
  String get diagnoseCrop => 'Diagnose crop';

  @override
  String get diagnosisTitle => 'Crop photo diagnosis';

  @override
  String get camera => 'Take photo';

  @override
  String get gallery => 'Choose from gallery';

  @override
  String get analyzing => 'Analyzing crop image...';

  @override
  String get severity => 'Severity';

  @override
  String get confidence => 'Confidence';

  @override
  String get treatment => 'Recommended treatment';

  @override
  String get assistant => 'Farm assistant';

  @override
  String get assistantHint => 'Ask about crops, prices, weather, or schemes';

  @override
  String get send => 'Send';

  @override
  String get learning => 'Learning';

  @override
  String get profile => 'Profile';

  @override
  String get callUs => 'Call KrishiMandal';

  @override
  String get whatsapp => 'Open WhatsApp';

  @override
  String get logout => 'Log out';

  @override
  String get offlineReady => 'Demo data available offline';

  @override
  String get demoMode => 'DEMO';

  @override
  String get productionMode => 'LIVE';

  @override
  String get retry => 'Retry';

  @override
  String get somethingWentWrong => 'Something went wrong';

  @override
  String get noData => 'No data available';

  @override
  String get source => 'Source';

  @override
  String get readMore => 'Read more';

  @override
  String minutes(int count) {
    return '$count min';
  }

  @override
  String get selectDocument => 'Upload document';

  @override
  String get documentReady => 'Document ready for secure upload';

  @override
  String get settings => 'Settings';

  @override
  String get changeLanguage => 'Change language';

  @override
  String get save => 'Save';

  @override
  String get saved => 'Saved';

  @override
  String get demoNotice =>
      'This build uses realistic Karnataka sample data and does not create AWS charges.';

  @override
  String get copilot => 'Farm copilot';

  @override
  String get holdToTalk => 'Hold to talk';

  @override
  String get releaseToSend => 'Release to send';

  @override
  String get typeQuestion => 'Type your question';

  @override
  String get suggestedQuestions => 'Suggested questions';

  @override
  String get recentConversations => 'Recent conversations';

  @override
  String get sourcesAndTime => 'Sources and timestamps';

  @override
  String get actionRequired => 'Action required';

  @override
  String get createReminder => 'Create reminder';

  @override
  String get requestExpert => 'Request expert';

  @override
  String get uploadCropPhoto => 'Upload crop photo';

  @override
  String get checkMandi => 'Check mandi';

  @override
  String get helpful => 'Was this helpful?';

  @override
  String get feedbackReason => 'Tell us what should be corrected';

  @override
  String get tasks => 'Tasks';

  @override
  String get taskPlanner => 'Farm task planner';

  @override
  String get markComplete => 'Mark complete';

  @override
  String get completed => 'Completed';

  @override
  String get dueToday => 'Due today';

  @override
  String get alertInbox => 'Alert inbox';

  @override
  String get noAlerts => 'No alerts right now';

  @override
  String get offline => 'Offline';

  @override
  String get syncing => 'Syncing';

  @override
  String get queued => 'Queued until internet returns';

  @override
  String get staleData => 'Cached data - check timestamp';

  @override
  String get expertSupport => 'Expert support';

  @override
  String get callbackTime => 'Preferred callback time';

  @override
  String get caseSubmitted => 'Expert request submitted';

  @override
  String get caseStatus => 'Case status';

  @override
  String get newCase => 'New';

  @override
  String get accepted => 'Accepted';

  @override
  String get resolved => 'Resolved';

  @override
  String get speakAnswer => 'Speak answer';

  @override
  String get stopSpeaking => 'Stop audio';

  @override
  String get permissionDenied =>
      'Microphone permission is unavailable. You can type instead.';

  @override
  String get voiceFailed =>
      'Voice service is unavailable. Your typed question still works.';

  @override
  String get pilotDistricts =>
      'Pilot districts: Bengaluru Rural, Mysuru and Belagavi';

  @override
  String get fresh => 'Fresh';

  @override
  String get lowConfidence => 'Low confidence - expert review recommended';

  @override
  String get safetyWarning => 'Safety warning';

  @override
  String get netAfterTransport => 'Net after transport';

  @override
  String get distance => 'Distance';

  @override
  String get transport => 'Transport';

  @override
  String get offlineAvailable => 'Available offline';

  @override
  String get allCaughtUp => 'All caught up';
}
