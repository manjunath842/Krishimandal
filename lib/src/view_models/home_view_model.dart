import 'package:flutter/foundation.dart';

import '../data/repositories/app_repository.dart';
import '../domain/models/models.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel(this.repository);

  final AppRepository repository;

  bool loading = false;
  String? error;
  FarmerProfile? profile;
  FarmSummary? farm;
  MandiForecast? market;
  List<SchemeMatch> schemes = const [];
  List<LearningItem> learning = const [];

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final results = await Future.wait<Object>([
        repository.getProfile(),
        repository.getFarmSummary('farm-001'),
        repository.getMandiForecast(),
        repository.getSchemeMatches(),
        repository.getLearningItems(),
      ]);
      profile = results[0] as FarmerProfile;
      farm = results[1] as FarmSummary;
      market = results[2] as MandiForecast;
      schemes = results[3] as List<SchemeMatch>;
      learning = results[4] as List<LearningItem>;
    } catch (exception) {
      error = exception.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<String> applyForScheme(String schemeId, Uint8List? documentBytes) =>
      repository.applyForScheme(schemeId, documentBytes);
}
