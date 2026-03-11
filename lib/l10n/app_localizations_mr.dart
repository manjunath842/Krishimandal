// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Marathi (`mr`).
class AppLocalizationsMr extends AppLocalizations {
  AppLocalizationsMr([String locale = 'mr']) : super(locale);

  @override
  String get appName => 'कृषिमंडळ';

  @override
  String get tagline => 'तुमच्या भाषेत शेतीविषयक माहिती';

  @override
  String get continueLabel => 'पुढे जा';

  @override
  String get chooseLanguage => 'तुमची भाषा निवडा';

  @override
  String get languageHint => 'ही भाषा नंतर प्रोफाइलमधून बदलता येईल.';

  @override
  String get english => 'इंग्रजी';

  @override
  String get kannada => 'कन्नड';

  @override
  String get hindi => 'हिंदी';

  @override
  String get marathi => 'मराठी';

  @override
  String get phoneTitle => 'फोनद्वारे साइन इन करा';

  @override
  String get phoneSubtitle => 'आम्ही या क्रमांकावर एकवेळचा कोड पाठवू.';

  @override
  String get phoneNumber => 'फोन क्रमांक';

  @override
  String get sendOtp => 'ओटीपी पाठवा';

  @override
  String get otpTitle => 'पडताळणी कोड टाका';

  @override
  String get otpSubtitle => 'डेमो कोड: 123456';

  @override
  String get verify => 'पडताळा';

  @override
  String get invalidOtp => 'कोड चुकीचा आहे. डेमोमध्ये 123456 वापरा.';

  @override
  String get onboardingTitle => 'तुमच्या शेतीबद्दल सांगा';

  @override
  String get fullName => 'शेतकऱ्याचे नाव';

  @override
  String get district => 'जिल्हा';

  @override
  String get farmSize => 'शेताचे क्षेत्र (एकर)';

  @override
  String get primaryCrop => 'मुख्य पीक';

  @override
  String get consent =>
      'शिफारसींसाठी माझ्या शेताच्या माहितीचा वापर करण्यास मी संमती देतो/देते.';

  @override
  String get finishSetup => 'सेटअप पूर्ण करा';

  @override
  String get requiredField => 'ही माहिती आवश्यक आहे';

  @override
  String get dashboard => 'होम';

  @override
  String get farm => 'माझे शेत';

  @override
  String get market => 'बाजार';

  @override
  String get schemes => 'योजना';

  @override
  String greeting(String name) {
    return 'नमस्कार, $name';
  }

  @override
  String get farmHealth => 'शेत आरोग्य';

  @override
  String get weather => 'हवामान';

  @override
  String get alerts => 'सूचना';

  @override
  String get mandiPrice => 'बाजारभाव';

  @override
  String get matchedSchemes => 'जुळलेल्या योजना';

  @override
  String harvestIn(int days) {
    return '$days दिवसांत कापणी';
  }

  @override
  String get viewDetails => 'तपशील पाहा';

  @override
  String get soil => 'माती';

  @override
  String get season => 'हंगाम';

  @override
  String get growth => 'वाढ';

  @override
  String get satelliteView => 'उपग्रह पीक दृश्य';

  @override
  String get healthy => 'निरोगी';

  @override
  String get needsAttention => 'लक्ष आवश्यक';

  @override
  String get priceForecast => 'भाव अंदाज';

  @override
  String get sellAdvice => 'विक्री / साठवण सल्ला';

  @override
  String get currentPrice => 'आजचा भाव';

  @override
  String get forecast7d => '7 दिवसांचा अंदाज';

  @override
  String get netRealization => 'निव्वळ प्राप्ती';

  @override
  String get eligibility => 'पात्रता';

  @override
  String get benefit => 'लाभ';

  @override
  String get apply => 'अर्ज करा';

  @override
  String get applied => 'अर्ज सादर झाला';

  @override
  String get diagnoseCrop => 'पीक तपासा';

  @override
  String get diagnosisTitle => 'पीक फोटो तपासणी';

  @override
  String get camera => 'फोटो काढा';

  @override
  String get gallery => 'गॅलरीमधून निवडा';

  @override
  String get analyzing => 'पिकाच्या फोटोचे विश्लेषण सुरू आहे...';

  @override
  String get severity => 'तीव्रता';

  @override
  String get confidence => 'विश्वास';

  @override
  String get treatment => 'सुचवलेला उपचार';

  @override
  String get assistant => 'कृषी सहाय्यक';

  @override
  String get assistantHint => 'पीक, भाव, हवामान किंवा योजनेबद्दल विचारा';

  @override
  String get send => 'पाठवा';

  @override
  String get learning => 'शिका';

  @override
  String get profile => 'प्रोफाइल';

  @override
  String get callUs => 'कृषिमंडळला कॉल करा';

  @override
  String get whatsapp => 'व्हॉट्सअॅप उघडा';

  @override
  String get logout => 'लॉग आउट';

  @override
  String get offlineReady => 'डेमो माहिती ऑफलाइन उपलब्ध आहे';

  @override
  String get demoMode => 'डेमो';

  @override
  String get productionMode => 'लाइव्ह';

  @override
  String get retry => 'पुन्हा प्रयत्न करा';

  @override
  String get somethingWentWrong => 'काहीतरी चूक झाली';

  @override
  String get noData => 'माहिती उपलब्ध नाही';

  @override
  String get source => 'स्रोत';

  @override
  String get readMore => 'अधिक वाचा';

  @override
  String minutes(int count) {
    return '$count मिनिटे';
  }

  @override
  String get selectDocument => 'कागदपत्र अपलोड करा';

  @override
  String get documentReady => 'कागदपत्र सुरक्षित अपलोडसाठी तयार आहे';

  @override
  String get settings => 'सेटिंग्ज';

  @override
  String get changeLanguage => 'भाषा बदला';

  @override
  String get save => 'जतन करा';

  @override
  String get saved => 'जतन केले';

  @override
  String get demoNotice =>
      'हा बिल्ड स्थानिक नमुना माहिती वापरतो आणि AWS शुल्क निर्माण करत नाही.';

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
