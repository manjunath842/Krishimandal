enum AppEnvironment { demo, production }

class AppConfig {
  const AppConfig({
    required this.environment,
    required this.apiBaseUrl,
    required this.amplifyConfig,
    required this.firebaseProjectId,
    required this.firebaseAppId,
    required this.firebaseApiKey,
    required this.firebaseMessagingSenderId,
  });

  final AppEnvironment environment;
  final String apiBaseUrl;
  final String amplifyConfig;
  final String firebaseProjectId;
  final String firebaseAppId;
  final String firebaseApiKey;
  final String firebaseMessagingSenderId;

  bool get isDemo => environment == AppEnvironment.demo;
  bool get hasFirebaseConfig =>
      firebaseProjectId.isNotEmpty &&
      firebaseAppId.isNotEmpty &&
      firebaseApiKey.isNotEmpty &&
      firebaseMessagingSenderId.isNotEmpty;

  static const demo = AppConfig(
    environment: AppEnvironment.demo,
    apiBaseUrl: '',
    amplifyConfig: '',
    firebaseProjectId: '',
    firebaseAppId: '',
    firebaseApiKey: '',
    firebaseMessagingSenderId: '',
  );

  static const production = AppConfig(
    environment: AppEnvironment.production,
    apiBaseUrl: String.fromEnvironment('API_BASE_URL'),
    amplifyConfig: String.fromEnvironment('AMPLIFY_CONFIG'),
    firebaseProjectId: String.fromEnvironment('FIREBASE_PROJECT_ID'),
    firebaseAppId: String.fromEnvironment('FIREBASE_APP_ID'),
    firebaseApiKey: String.fromEnvironment('FIREBASE_API_KEY'),
    firebaseMessagingSenderId: String.fromEnvironment(
      'FIREBASE_MESSAGING_SENDER_ID',
    ),
  );
}
