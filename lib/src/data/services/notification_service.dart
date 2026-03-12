import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../../config/app_config.dart';
import '../repositories/app_repository.dart';

class NotificationService {
  NotificationService(this.config, this.repository);

  final AppConfig config;
  final AppRepository repository;

  Future<void> initialize(String languageCode) async {
    if (!config.hasFirebaseConfig) return;
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: FirebaseOptions(
          apiKey: config.firebaseApiKey,
          appId: config.firebaseAppId,
          messagingSenderId: config.firebaseMessagingSenderId,
          projectId: config.firebaseProjectId,
        ),
      );
    }
    final messaging = FirebaseMessaging.instance;
    await messaging.requestPermission(alert: true, badge: true, sound: true);
    final token = await messaging.getToken();
    if (token != null) await repository.registerDevice(token, languageCode);
    messaging.onTokenRefresh.listen(
      (value) => repository.registerDevice(value, languageCode),
    );
  }
}
