import 'dart:typed_data';

import '../../domain/models/models.dart';

abstract interface class AppRepository {
  Future<FarmerProfile> getProfile();
  Future<FarmerProfile> updateProfile(FarmerProfile profile);
  Future<FarmSummary> getFarmSummary(String farmId);
  Future<MandiForecast> getMandiForecast();
  Future<List<SchemeMatch>> getSchemeMatches();
  Future<CropDiagnosis> diagnoseCrop(Uint8List imageBytes);
  Future<ChatMessage> sendAssistantMessage(String text, String languageCode);
  Future<CopilotResponse> sendCopilotMessage(CopilotRequest request);
  Future<String> transcribeAudio(Uint8List audioBytes, String languageCode);
  Future<Uint8List?> synthesizeSpeech(String text, String languageCode);
  Future<List<AlertItem>> getAlerts();
  Future<AlertItem> markAlertRead(String id);
  Future<List<FarmTask>> getTasks();
  Future<FarmTask> createTask(FarmTask task);
  Future<FarmTask> updateTask(FarmTask task);
  Future<void> registerDevice(String token, String languageCode);
  Future<void> submitFeedback(AnswerFeedback feedback);
  Future<ExpertCase> createExpertCase(ExpertCase expertCase);
  Future<ExpertCase> getExpertCase(String id);
  Future<List<ExpertCase>> getExpertCases();
  Future<ExpertCase> updateExpertCase(String id, String status);
  Future<ExpertCase> addExpertNote(String id, ExpertNote note);
  Future<List<MarketQuote>> getMarketQuotes();
  Future<List<WeatherAdvisory>> getWeatherAdvisories();
  Future<ContentSyncEnvelope> syncContent(String? cursor);
  Future<List<LearningItem>> getLearningItems();
  Future<String> applyForScheme(String schemeId, Uint8List? documentBytes);
}
