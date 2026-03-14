import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/repositories/app_repository.dart';
import '../data/services/auth_service.dart';
import '../domain/models/models.dart';

class SessionViewModel extends ChangeNotifier {
  SessionViewModel({
    required this.authService,
    required this.repository,
    required this.preferences,
  });

  final AuthService authService;
  final AppRepository repository;
  final SharedPreferences preferences;

  bool initialized = false;
  bool languageChosen = false;
  bool signedIn = false;
  bool onboardingComplete = false;
  bool busy = false;
  String? error;
  String phoneNumber = '';
  Locale locale = const Locale('en');
  FarmerProfile? profile;

  Future<void> load() async {
    locale = Locale(preferences.getString('locale') ?? 'en');
    languageChosen = preferences.getBool('languageChosen') ?? false;
    signedIn = preferences.getBool('signedIn') ?? false;
    onboardingComplete = preferences.getBool('onboardingComplete') ?? false;
    phoneNumber = preferences.getString('phoneNumber') ?? '';
    if (signedIn && onboardingComplete) {
      try {
        profile = await repository.getProfile();
      } catch (_) {
        signedIn = false;
        onboardingComplete = false;
      }
    }
    initialized = true;
    notifyListeners();
  }

  Future<void> setLocale(Locale value) async {
    locale = value;
    languageChosen = true;
    await preferences.setString('locale', value.languageCode);
    await preferences.setBool('languageChosen', true);
    notifyListeners();
  }

  Future<bool> requestOtp(String phone) async {
    return _guard(() async {
      phoneNumber = phone.startsWith('+') ? phone : '+91$phone';
      await authService.requestOtp(phoneNumber);
      await preferences.setString('phoneNumber', phoneNumber);
    });
  }

  Future<bool> verifyOtp(String otp) async {
    var verified = false;
    final completed = await _guard(() async {
      verified = await authService.verifyOtp(otp);
      if (!verified) throw const FormatException('invalid-otp');
      signedIn = true;
      await preferences.setBool('signedIn', true);
    });
    return completed && verified;
  }

  Future<bool> completeOnboarding({
    required String name,
    required String district,
    required double farmSize,
    required String crop,
  }) async {
    return _guard(() async {
      final base = await repository.getProfile();
      profile = await repository.updateProfile(
        base.copyWith(
          name: name,
          phone: phoneNumber,
          district: district,
          farmSizeAcres: farmSize,
          primaryCrop: crop,
          languageCode: locale.languageCode,
        ),
      );
      onboardingComplete = true;
      await preferences.setBool('onboardingComplete', true);
    });
  }

  Future<void> updateProfile(FarmerProfile updated) async {
    await _guard(() async {
      profile = await repository.updateProfile(updated);
    });
  }

  Future<void> logout() async {
    await authService.signOut();
    signedIn = false;
    onboardingComplete = false;
    profile = null;
    await preferences.setBool('signedIn', false);
    await preferences.setBool('onboardingComplete', false);
    notifyListeners();
  }

  Future<bool> _guard(Future<void> Function() action) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } catch (exception) {
      error = exception.toString();
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}
