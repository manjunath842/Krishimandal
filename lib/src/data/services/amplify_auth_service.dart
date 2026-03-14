import 'package:amplify_auth_cognito/amplify_auth_cognito.dart';
import 'package:amplify_flutter/amplify_flutter.dart';

import 'auth_service.dart';

class AmplifyAuthService implements AuthService {
  AmplifyAuthService(this.configuration);

  final String configuration;
  bool _configured = false;

  @override
  Future<void> initialize() async {
    if (_configured) return;
    if (configuration.isEmpty) {
      throw StateError('AMPLIFY_CONFIG is required for the production flavor.');
    }
    if (!Amplify.isConfigured) {
      await Amplify.addPlugin(AmplifyAuthCognito());
      await Amplify.configure(configuration);
    }
    _configured = true;
  }

  @override
  Future<void> requestOtp(String phoneNumber) async {
    await initialize();
    try {
      await Amplify.Auth.signUp(
        username: phoneNumber,
        options: SignUpOptions(
          userAttributes: {AuthUserAttributeKey.phoneNumber: phoneNumber},
        ),
      );
    } on UsernameExistsException {
      // Existing farmers continue directly to the passwordless sign-in flow.
    }
    var result = await Amplify.Auth.signIn(username: phoneNumber);
    if (result.nextStep.signInStep ==
        AuthSignInStep.continueSignInWithFirstFactorSelection) {
      final available = result.nextStep.availableFactors ?? const {};
      if (!available.contains(AuthFactorType.smsOtp)) {
        throw StateError('Cognito SMS OTP is not enabled for this user pool.');
      }
      result = await Amplify.Auth.confirmSignIn(
        confirmationValue: AuthFactorType.smsOtp.value,
      );
    }
    if (result.isSignedIn) return;
    final step = result.nextStep.signInStep;
    if (step != AuthSignInStep.confirmSignInWithOtp &&
        step != AuthSignInStep.confirmSignInWithOtpCode &&
        step != AuthSignInStep.confirmSignInWithSmsMfaCode) {
      throw StateError('Cognito did not start an SMS OTP challenge: $step');
    }
  }

  @override
  Future<bool> verifyOtp(String otp) async {
    final result = await Amplify.Auth.confirmSignIn(confirmationValue: otp);
    return result.isSignedIn;
  }

  @override
  Future<String?> accessToken() async {
    await initialize();
    final session = await Amplify.Auth.fetchAuthSession();
    if (session is CognitoAuthSession) {
      return session.userPoolTokensResult.value.accessToken.raw;
    }
    return null;
  }

  @override
  Future<void> signOut() => Amplify.Auth.signOut();
}
