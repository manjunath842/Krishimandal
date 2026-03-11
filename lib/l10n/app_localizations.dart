import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_kn.dart';
import 'app_localizations_mr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
    Locale('kn'),
    Locale('mr'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'KrishiMandal'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Farm intelligence in your language'**
  String get tagline;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguage;

  /// No description provided for @languageHint.
  ///
  /// In en, this message translates to:
  /// **'You can change this later from your profile.'**
  String get languageHint;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @kannada.
  ///
  /// In en, this message translates to:
  /// **'Kannada'**
  String get kannada;

  /// No description provided for @hindi.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get hindi;

  /// No description provided for @marathi.
  ///
  /// In en, this message translates to:
  /// **'Marathi'**
  String get marathi;

  /// No description provided for @phoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with phone'**
  String get phoneTitle;

  /// No description provided for @phoneSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We will send a one-time code to this number.'**
  String get phoneSubtitle;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneNumber;

  /// No description provided for @sendOtp.
  ///
  /// In en, this message translates to:
  /// **'Send OTP'**
  String get sendOtp;

  /// No description provided for @otpTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter verification code'**
  String get otpTitle;

  /// No description provided for @otpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Demo code: 123456'**
  String get otpSubtitle;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @invalidOtp.
  ///
  /// In en, this message translates to:
  /// **'The code is incorrect. Use 123456 in demo mode.'**
  String get invalidOtp;

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us about your farm'**
  String get onboardingTitle;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Farmer name'**
  String get fullName;

  /// No description provided for @district.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get district;

  /// No description provided for @farmSize.
  ///
  /// In en, this message translates to:
  /// **'Farm size (acres)'**
  String get farmSize;

  /// No description provided for @primaryCrop.
  ///
  /// In en, this message translates to:
  /// **'Primary crop'**
  String get primaryCrop;

  /// No description provided for @consent.
  ///
  /// In en, this message translates to:
  /// **'I consent to using my farm data to provide recommendations.'**
  String get consent;

  /// No description provided for @finishSetup.
  ///
  /// In en, this message translates to:
  /// **'Finish setup'**
  String get finishSetup;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get requiredField;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get dashboard;

  /// No description provided for @farm.
  ///
  /// In en, this message translates to:
  /// **'My farm'**
  String get farm;

  /// No description provided for @market.
  ///
  /// In en, this message translates to:
  /// **'Market'**
  String get market;

  /// No description provided for @schemes.
  ///
  /// In en, this message translates to:
  /// **'Schemes'**
  String get schemes;

  /// No description provided for @greeting.
  ///
  /// In en, this message translates to:
  /// **'Namaste, {name}'**
  String greeting(String name);

  /// No description provided for @farmHealth.
  ///
  /// In en, this message translates to:
  /// **'Farm health'**
  String get farmHealth;

  /// No description provided for @weather.
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get weather;

  /// No description provided for @alerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get alerts;

  /// No description provided for @mandiPrice.
  ///
  /// In en, this message translates to:
  /// **'Mandi price'**
  String get mandiPrice;

  /// No description provided for @matchedSchemes.
  ///
  /// In en, this message translates to:
  /// **'Matched schemes'**
  String get matchedSchemes;

  /// No description provided for @harvestIn.
  ///
  /// In en, this message translates to:
  /// **'Harvest in {days} days'**
  String harvestIn(int days);

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get viewDetails;

  /// No description provided for @soil.
  ///
  /// In en, this message translates to:
  /// **'Soil'**
  String get soil;

  /// No description provided for @season.
  ///
  /// In en, this message translates to:
  /// **'Season'**
  String get season;

  /// No description provided for @growth.
  ///
  /// In en, this message translates to:
  /// **'Growth'**
  String get growth;

  /// No description provided for @satelliteView.
  ///
  /// In en, this message translates to:
  /// **'Satellite crop view'**
  String get satelliteView;

  /// No description provided for @healthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy'**
  String get healthy;

  /// No description provided for @needsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get needsAttention;

  /// No description provided for @priceForecast.
  ///
  /// In en, this message translates to:
  /// **'Price forecast'**
  String get priceForecast;

  /// No description provided for @sellAdvice.
  ///
  /// In en, this message translates to:
  /// **'Sell / store advice'**
  String get sellAdvice;

  /// No description provided for @currentPrice.
  ///
  /// In en, this message translates to:
  /// **'Current price'**
  String get currentPrice;

  /// No description provided for @forecast7d.
  ///
  /// In en, this message translates to:
  /// **'7-day forecast'**
  String get forecast7d;

  /// No description provided for @netRealization.
  ///
  /// In en, this message translates to:
  /// **'Net realization'**
  String get netRealization;

  /// No description provided for @eligibility.
  ///
  /// In en, this message translates to:
  /// **'Eligibility'**
  String get eligibility;

  /// No description provided for @benefit.
  ///
  /// In en, this message translates to:
  /// **'Benefit'**
  String get benefit;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @applied.
  ///
  /// In en, this message translates to:
  /// **'Application submitted'**
  String get applied;

  /// No description provided for @diagnoseCrop.
  ///
  /// In en, this message translates to:
  /// **'Diagnose crop'**
  String get diagnoseCrop;

  /// No description provided for @diagnosisTitle.
  ///
  /// In en, this message translates to:
  /// **'Crop photo diagnosis'**
  String get diagnosisTitle;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get gallery;

  /// No description provided for @analyzing.
  ///
  /// In en, this message translates to:
  /// **'Analyzing crop image...'**
  String get analyzing;

  /// No description provided for @severity.
  ///
  /// In en, this message translates to:
  /// **'Severity'**
  String get severity;

  /// No description provided for @confidence.
  ///
  /// In en, this message translates to:
  /// **'Confidence'**
  String get confidence;

  /// No description provided for @treatment.
  ///
  /// In en, this message translates to:
  /// **'Recommended treatment'**
  String get treatment;

  /// No description provided for @assistant.
  ///
  /// In en, this message translates to:
  /// **'Farm assistant'**
  String get assistant;

  /// No description provided for @assistantHint.
  ///
  /// In en, this message translates to:
  /// **'Ask about crops, prices, weather, or schemes'**
  String get assistantHint;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @learning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get learning;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @callUs.
  ///
  /// In en, this message translates to:
  /// **'Call KrishiMandal'**
  String get callUs;

  /// No description provided for @whatsapp.
  ///
  /// In en, this message translates to:
  /// **'Open WhatsApp'**
  String get whatsapp;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @offlineReady.
  ///
  /// In en, this message translates to:
  /// **'Demo data available offline'**
  String get offlineReady;

  /// No description provided for @demoMode.
  ///
  /// In en, this message translates to:
  /// **'DEMO'**
  String get demoMode;

  /// No description provided for @productionMode.
  ///
  /// In en, this message translates to:
  /// **'LIVE'**
  String get productionMode;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWentWrong;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get noData;

  /// No description provided for @source.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get source;

  /// No description provided for @readMore.
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get readMore;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String minutes(int count);

  /// No description provided for @selectDocument.
  ///
  /// In en, this message translates to:
  /// **'Upload document'**
  String get selectDocument;

  /// No description provided for @documentReady.
  ///
  /// In en, this message translates to:
  /// **'Document ready for secure upload'**
  String get documentReady;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @changeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Change language'**
  String get changeLanguage;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @demoNotice.
  ///
  /// In en, this message translates to:
  /// **'This build uses realistic Karnataka sample data and does not create AWS charges.'**
  String get demoNotice;

  /// No description provided for @copilot.
  ///
  /// In en, this message translates to:
  /// **'Farm copilot'**
  String get copilot;

  /// No description provided for @holdToTalk.
  ///
  /// In en, this message translates to:
  /// **'Hold to talk'**
  String get holdToTalk;

  /// No description provided for @releaseToSend.
  ///
  /// In en, this message translates to:
  /// **'Release to send'**
  String get releaseToSend;

  /// No description provided for @typeQuestion.
  ///
  /// In en, this message translates to:
  /// **'Type your question'**
  String get typeQuestion;

  /// No description provided for @suggestedQuestions.
  ///
  /// In en, this message translates to:
  /// **'Suggested questions'**
  String get suggestedQuestions;

  /// No description provided for @recentConversations.
  ///
  /// In en, this message translates to:
  /// **'Recent conversations'**
  String get recentConversations;

  /// No description provided for @sourcesAndTime.
  ///
  /// In en, this message translates to:
  /// **'Sources and timestamps'**
  String get sourcesAndTime;

  /// No description provided for @actionRequired.
  ///
  /// In en, this message translates to:
  /// **'Action required'**
  String get actionRequired;

  /// No description provided for @createReminder.
  ///
  /// In en, this message translates to:
  /// **'Create reminder'**
  String get createReminder;

  /// No description provided for @requestExpert.
  ///
  /// In en, this message translates to:
  /// **'Request expert'**
  String get requestExpert;

  /// No description provided for @uploadCropPhoto.
  ///
  /// In en, this message translates to:
  /// **'Upload crop photo'**
  String get uploadCropPhoto;

  /// No description provided for @checkMandi.
  ///
  /// In en, this message translates to:
  /// **'Check mandi'**
  String get checkMandi;

  /// No description provided for @helpful.
  ///
  /// In en, this message translates to:
  /// **'Was this helpful?'**
  String get helpful;

  /// No description provided for @feedbackReason.
  ///
  /// In en, this message translates to:
  /// **'Tell us what should be corrected'**
  String get feedbackReason;

  /// No description provided for @tasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tasks;

  /// No description provided for @taskPlanner.
  ///
  /// In en, this message translates to:
  /// **'Farm task planner'**
  String get taskPlanner;

  /// No description provided for @markComplete.
  ///
  /// In en, this message translates to:
  /// **'Mark complete'**
  String get markComplete;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @dueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get dueToday;

  /// No description provided for @alertInbox.
  ///
  /// In en, this message translates to:
  /// **'Alert inbox'**
  String get alertInbox;

  /// No description provided for @noAlerts.
  ///
  /// In en, this message translates to:
  /// **'No alerts right now'**
  String get noAlerts;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @syncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing'**
  String get syncing;

  /// No description provided for @queued.
  ///
  /// In en, this message translates to:
  /// **'Queued until internet returns'**
  String get queued;

  /// No description provided for @staleData.
  ///
  /// In en, this message translates to:
  /// **'Cached data - check timestamp'**
  String get staleData;

  /// No description provided for @expertSupport.
  ///
  /// In en, this message translates to:
  /// **'Expert support'**
  String get expertSupport;

  /// No description provided for @callbackTime.
  ///
  /// In en, this message translates to:
  /// **'Preferred callback time'**
  String get callbackTime;

  /// No description provided for @caseSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Expert request submitted'**
  String get caseSubmitted;

  /// No description provided for @caseStatus.
  ///
  /// In en, this message translates to:
  /// **'Case status'**
  String get caseStatus;

  /// No description provided for @newCase.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newCase;

  /// No description provided for @accepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get accepted;

  /// No description provided for @resolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get resolved;

  /// No description provided for @speakAnswer.
  ///
  /// In en, this message translates to:
  /// **'Speak answer'**
  String get speakAnswer;

  /// No description provided for @stopSpeaking.
  ///
  /// In en, this message translates to:
  /// **'Stop audio'**
  String get stopSpeaking;

  /// No description provided for @permissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission is unavailable. You can type instead.'**
  String get permissionDenied;

  /// No description provided for @voiceFailed.
  ///
  /// In en, this message translates to:
  /// **'Voice service is unavailable. Your typed question still works.'**
  String get voiceFailed;

  /// No description provided for @pilotDistricts.
  ///
  /// In en, this message translates to:
  /// **'Pilot districts: Bengaluru Rural, Mysuru and Belagavi'**
  String get pilotDistricts;

  /// No description provided for @fresh.
  ///
  /// In en, this message translates to:
  /// **'Fresh'**
  String get fresh;

  /// No description provided for @lowConfidence.
  ///
  /// In en, this message translates to:
  /// **'Low confidence - expert review recommended'**
  String get lowConfidence;

  /// No description provided for @safetyWarning.
  ///
  /// In en, this message translates to:
  /// **'Safety warning'**
  String get safetyWarning;

  /// No description provided for @netAfterTransport.
  ///
  /// In en, this message translates to:
  /// **'Net after transport'**
  String get netAfterTransport;

  /// No description provided for @distance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get distance;

  /// No description provided for @transport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get transport;

  /// No description provided for @offlineAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available offline'**
  String get offlineAvailable;

  /// No description provided for @allCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'All caught up'**
  String get allCaughtUp;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi', 'kn', 'mr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'kn':
      return AppLocalizationsKn();
    case 'mr':
      return AppLocalizationsMr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
