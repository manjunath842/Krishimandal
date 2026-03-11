// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'कृषिमंडल';

  @override
  String get tagline => 'आपकी भाषा में खेती की समझ';

  @override
  String get continueLabel => 'आगे बढ़ें';

  @override
  String get chooseLanguage => 'अपनी भाषा चुनें';

  @override
  String get languageHint => 'इसे बाद में प्रोफ़ाइल से बदला जा सकता है।';

  @override
  String get english => 'अंग्रेज़ी';

  @override
  String get kannada => 'कन्नड़';

  @override
  String get hindi => 'हिन्दी';

  @override
  String get marathi => 'मराठी';

  @override
  String get phoneTitle => 'फ़ोन से साइन इन करें';

  @override
  String get phoneSubtitle =>
      'हम इस नंबर पर एक बार उपयोग होने वाला कोड भेजेंगे।';

  @override
  String get phoneNumber => 'फ़ोन नंबर';

  @override
  String get sendOtp => 'ओटीपी भेजें';

  @override
  String get otpTitle => 'सत्यापन कोड डालें';

  @override
  String get otpSubtitle => 'डेमो कोड: 123456';

  @override
  String get verify => 'सत्यापित करें';

  @override
  String get invalidOtp => 'कोड गलत है। डेमो में 123456 उपयोग करें।';

  @override
  String get onboardingTitle => 'अपने खेत के बारे में बताएं';

  @override
  String get fullName => 'किसान का नाम';

  @override
  String get district => 'ज़िला';

  @override
  String get farmSize => 'खेत का आकार (एकड़)';

  @override
  String get primaryCrop => 'मुख्य फसल';

  @override
  String get consent =>
      'मैं सुझाव देने के लिए अपने खेत के डेटा के उपयोग की सहमति देता/देती हूं।';

  @override
  String get finishSetup => 'सेटअप पूरा करें';

  @override
  String get requiredField => 'यह जानकारी आवश्यक है';

  @override
  String get dashboard => 'होम';

  @override
  String get farm => 'मेरा खेत';

  @override
  String get market => 'मंडी';

  @override
  String get schemes => 'योजनाएं';

  @override
  String greeting(String name) {
    return 'नमस्ते, $name';
  }

  @override
  String get farmHealth => 'खेत का स्वास्थ्य';

  @override
  String get weather => 'मौसम';

  @override
  String get alerts => 'चेतावनी';

  @override
  String get mandiPrice => 'मंडी भाव';

  @override
  String get matchedSchemes => 'मिली हुई योजनाएं';

  @override
  String harvestIn(int days) {
    return '$days दिन में कटाई';
  }

  @override
  String get viewDetails => 'विवरण देखें';

  @override
  String get soil => 'मिट्टी';

  @override
  String get season => 'मौसम चक्र';

  @override
  String get growth => 'विकास';

  @override
  String get satelliteView => 'सैटेलाइट फसल दृश्य';

  @override
  String get healthy => 'स्वस्थ';

  @override
  String get needsAttention => 'ध्यान आवश्यक';

  @override
  String get priceForecast => 'भाव का पूर्वानुमान';

  @override
  String get sellAdvice => 'बेचने / भंडारण की सलाह';

  @override
  String get currentPrice => 'आज का भाव';

  @override
  String get forecast7d => '7-दिन का अनुमान';

  @override
  String get netRealization => 'शुद्ध प्राप्ति';

  @override
  String get eligibility => 'पात्रता';

  @override
  String get benefit => 'लाभ';

  @override
  String get apply => 'आवेदन करें';

  @override
  String get applied => 'आवेदन जमा हुआ';

  @override
  String get diagnoseCrop => 'फसल जांचें';

  @override
  String get diagnosisTitle => 'फसल फोटो जांच';

  @override
  String get camera => 'फोटो लें';

  @override
  String get gallery => 'गैलरी से चुनें';

  @override
  String get analyzing => 'फसल की तस्वीर जांची जा रही है...';

  @override
  String get severity => 'गंभीरता';

  @override
  String get confidence => 'विश्वसनीयता';

  @override
  String get treatment => 'सुझाया गया उपचार';

  @override
  String get assistant => 'कृषि सहायक';

  @override
  String get assistantHint => 'फसल, भाव, मौसम या योजना के बारे में पूछें';

  @override
  String get send => 'भेजें';

  @override
  String get learning => 'सीखें';

  @override
  String get profile => 'प्रोफ़ाइल';

  @override
  String get callUs => 'कृषिमंडल को कॉल करें';

  @override
  String get whatsapp => 'व्हाट्सऐप खोलें';

  @override
  String get logout => 'लॉग आउट';

  @override
  String get offlineReady => 'डेमो डेटा ऑफ़लाइन उपलब्ध है';

  @override
  String get demoMode => 'डेमो';

  @override
  String get productionMode => 'लाइव';

  @override
  String get retry => 'फिर कोशिश करें';

  @override
  String get somethingWentWrong => 'कुछ गलत हुआ';

  @override
  String get noData => 'कोई डेटा उपलब्ध नहीं';

  @override
  String get source => 'स्रोत';

  @override
  String get readMore => 'और पढ़ें';

  @override
  String minutes(int count) {
    return '$count मिनट';
  }

  @override
  String get selectDocument => 'दस्तावेज़ अपलोड करें';

  @override
  String get documentReady => 'दस्तावेज़ सुरक्षित अपलोड के लिए तैयार है';

  @override
  String get settings => 'सेटिंग';

  @override
  String get changeLanguage => 'भाषा बदलें';

  @override
  String get save => 'सहेजें';

  @override
  String get saved => 'सहेजा गया';

  @override
  String get demoNotice =>
      'यह बिल्ड कर्नाटक का नमूना डेटा उपयोग करता है और AWS शुल्क नहीं बनाता।';

  @override
  String get copilot => 'फार्म कोपायलट';

  @override
  String get holdToTalk => 'बोलने के लिए दबाकर रखें';

  @override
  String get releaseToSend => 'भेजने के लिए छोड़ें';

  @override
  String get typeQuestion => 'अपना सवाल लिखें';

  @override
  String get suggestedQuestions => 'सुझाए गए सवाल';

  @override
  String get recentConversations => 'हाल की बातचीत';

  @override
  String get sourcesAndTime => 'स्रोत और समय';

  @override
  String get actionRequired => 'कार्रवाई जरूरी';

  @override
  String get createReminder => 'रिमाइंडर बनाएं';

  @override
  String get requestExpert => 'विशेषज्ञ से मदद लें';

  @override
  String get uploadCropPhoto => 'फसल फोटो अपलोड करें';

  @override
  String get checkMandi => 'मंडी देखें';

  @override
  String get helpful => 'क्या यह जवाब मददगार था?';

  @override
  String get feedbackReason => 'बताएं क्या सुधारना चाहिए';

  @override
  String get tasks => 'काम';

  @override
  String get taskPlanner => 'खेत के काम की योजना';

  @override
  String get markComplete => 'पूरा करें';

  @override
  String get completed => 'पूरा';

  @override
  String get dueToday => 'आज करना है';

  @override
  String get alertInbox => 'अलर्ट इनबॉक्स';

  @override
  String get noAlerts => 'अभी कोई अलर्ट नहीं';

  @override
  String get offline => 'ऑफ़लाइन';

  @override
  String get syncing => 'सिंक हो रहा है';

  @override
  String get queued => 'इंटरनेट आने पर भेजा जाएगा';

  @override
  String get staleData => 'कैश डेटा - समय जांचें';

  @override
  String get expertSupport => 'विशेषज्ञ सहायता';

  @override
  String get callbackTime => 'कॉल के लिए पसंदीदा समय';

  @override
  String get caseSubmitted => 'विशेषज्ञ अनुरोध भेजा गया';

  @override
  String get caseStatus => 'केस स्थिति';

  @override
  String get newCase => 'नया';

  @override
  String get accepted => 'स्वीकार किया गया';

  @override
  String get resolved => 'समाधान हुआ';

  @override
  String get speakAnswer => 'जवाब सुनें';

  @override
  String get stopSpeaking => 'ऑडियो रोकें';

  @override
  String get permissionDenied =>
      'माइक्रोफ़ोन अनुमति उपलब्ध नहीं है। आप लिखकर पूछ सकते हैं।';

  @override
  String get voiceFailed =>
      'वॉइस सेवा उपलब्ध नहीं है। लिखकर पूछना अभी भी काम करेगा।';

  @override
  String get pilotDistricts => 'पायलट जिले: बेंगलुरु ग्रामीण, मैसूर और बेलगावी';

  @override
  String get fresh => 'ताज़ा';

  @override
  String get lowConfidence => 'कम भरोसा - विशेषज्ञ समीक्षा सुझाई गई';

  @override
  String get safetyWarning => 'सुरक्षा चेतावनी';

  @override
  String get netAfterTransport => 'परिवहन के बाद शुद्ध';

  @override
  String get distance => 'दूरी';

  @override
  String get transport => 'परिवहन';

  @override
  String get offlineAvailable => 'ऑफ़लाइन उपलब्ध';

  @override
  String get allCaughtUp => 'सब पूरा है';
}
