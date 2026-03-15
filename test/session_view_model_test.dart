import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:krishimandal/src/data/repositories/demo_repository.dart';
import 'package:krishimandal/src/data/services/auth_service.dart';
import 'package:krishimandal/src/domain/models/models.dart';
import 'package:krishimandal/src/view_models/session_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('demo sign-in accepts only the fixed OTP', () async {
    SharedPreferences.setMockInitialValues({});
    final session = SessionViewModel(
      authService: DemoAuthService(),
      repository: DemoRepository(),
      preferences: await SharedPreferences.getInstance(),
    );
    await session.load();

    await session.setLocale(const Locale('en'));
    expect(await session.requestOtp('9876543210'), isTrue);
    expect(await session.verifyOtp('000000'), isFalse);
    expect(session.signedIn, isFalse);
    expect(await session.verifyOtp('123456'), isTrue);
    expect(session.signedIn, isTrue);
    expect(session.phoneNumber, '+919876543210');
  });

  test('demo repository parses bundled farm and market data', () async {
    final repository = DemoRepository();

    final farm = await repository.getFarmSummary('farm-ka-001');
    final market = await repository.getMandiForecast();

    expect(farm.health.overall, inInclusiveRange(0, 100));
    expect(farm.alerts, isNotEmpty);
    expect(market.history, isNotEmpty);
    expect(market.forecastPrice, greaterThan(0));
    expect(farm.village, 'Hunsur');
  });

  test(
    'pilot repository returns cited copilot actions and Karnataka tasks',
    () async {
      final repository = DemoRepository();
      final response = await repository.sendCopilotMessage(
        const CopilotRequest(
          id: 'test-request',
          text: 'ಇಂದು ಮಳೆ ಬರುತ್ತದೆಯೇ?',
          languageCode: 'kn',
          farmerId: 'farmer-ka-1001',
          context: <String, dynamic>{'district': 'Mysuru', 'crop': 'Tomato'},
        ),
      );
      final tasks = await repository.getTasks();
      final quotes = await repository.getMarketQuotes();

      expect(response.text, contains('ಮಳೆ'));
      expect(response.sources, isNotEmpty);
      expect(response.actions, isNotEmpty);
      expect(tasks, isNotEmpty);
      expect(quotes.first.source, contains('AGMARKNET'));
    },
  );
}
