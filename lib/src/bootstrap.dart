import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'config/app_config.dart';
import 'data/repositories/api_repository.dart';
import 'data/repositories/app_repository.dart';
import 'data/repositories/demo_repository.dart';
import 'data/services/amplify_auth_service.dart';
import 'data/services/api_service.dart';
import 'data/services/auth_service.dart';
import 'data/services/connectivity_service.dart';
import 'data/services/local_database_service.dart';
import 'data/services/notification_service.dart';
import 'data/services/voice_service.dart';
import 'view_models/assistant_view_model.dart';
import 'view_models/diagnosis_view_model.dart';
import 'view_models/home_view_model.dart';
import 'view_models/pilot_view_model.dart';
import 'view_models/session_view_model.dart';

Future<void> bootstrap(AppConfig config) async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  final preferences = await SharedPreferences.getInstance();
  final AuthService authService = config.isDemo
      ? DemoAuthService()
      : AmplifyAuthService(config.amplifyConfig);
  final AppRepository repository;
  if (config.isDemo) {
    repository = DemoRepository();
  } else {
    final api = ApiService(
      baseUrl: config.apiBaseUrl,
      tokenProvider: authService.accessToken,
    );
    repository = ApiRepository(api);
  }
  final database = LocalDatabaseService();
  final connectivity = ConnectivityService();
  final voice = VoiceService();
  final session = SessionViewModel(
    authService: authService,
    repository: repository,
    preferences: preferences,
  );
  await session.load();
  final notifications = NotificationService(config, repository);
  await notifications.initialize(session.locale.languageCode);

  runApp(
    MultiProvider(
      providers: [
        Provider.value(value: config),
        Provider<AppRepository>.value(value: repository),
        Provider.value(value: database),
        Provider.value(value: notifications),
        ChangeNotifierProvider.value(value: session),
        ChangeNotifierProvider(create: (_) => HomeViewModel(repository)),
        ChangeNotifierProvider(create: (_) => DiagnosisViewModel(repository)),
        ChangeNotifierProvider(
          create: (_) => PilotViewModel(
            repository: repository,
            database: database,
            connectivity: connectivity,
            voice: voice,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => AssistantViewModel(repository, database),
        ),
      ],
      child: KrishiMandalApp(session: session, config: config),
    ),
  );
}
