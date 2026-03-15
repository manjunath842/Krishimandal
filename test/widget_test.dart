import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:krishimandal/src/app.dart';
import 'package:krishimandal/src/config/app_config.dart';
import 'package:krishimandal/src/data/repositories/demo_repository.dart';
import 'package:krishimandal/src/data/services/auth_service.dart';
import 'package:krishimandal/src/view_models/session_view_model.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final localeCase in const [
    ('kn', 'ನಿಮ್ಮ ಭಾಷೆಯನ್ನು ಆಯ್ಕೆಮಾಡಿ'),
    ('en', 'Choose your language'),
    ('hi', 'अपनी भाषा चुनें'),
  ]) {
    testWidgets(
      '${localeCase.$1} language selection supports 200% text scaling',
      (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        SharedPreferences.setMockInitialValues({
          'locale': localeCase.$1,
          'languageChosen': false,
        });
        final session = SessionViewModel(
          authService: DemoAuthService(),
          repository: DemoRepository(),
          preferences: await SharedPreferences.getInstance(),
        );
        await session.load();

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              Provider<AppConfig>.value(value: AppConfig.demo),
              ChangeNotifierProvider<SessionViewModel>.value(value: session),
            ],
            child: KrishiMandalApp(session: session, config: AppConfig.demo),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(localeCase.$2), findsOneWidget);
        await tester.drag(find.byType(ListView), const Offset(0, -500));
        await tester.pumpAndSettle();
        expect(find.text('ಕನ್ನಡ'), findsAtLeastNWidgets(1));
        expect(find.text('मराठी'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
