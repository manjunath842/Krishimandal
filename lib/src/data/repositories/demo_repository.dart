import 'dart:convert';

import 'package:flutter/services.dart';

import '../../domain/models/models.dart';
import 'app_repository.dart';

class DemoRepository implements AppRepository {
  Map<String, dynamic>? _data;
  FarmerProfile? _profile;
  List<AlertItem>? _alerts;
  List<FarmTask>? _tasks;
  List<ExpertCase>? _expertCases;

  Future<Map<String, dynamic>> _load() async {
    if (_data != null) return _data!;
    final source = await rootBundle.loadString('assets/data/demo_data.json');
    _data = _resolveSampleDates(jsonDecode(source)) as Map<String, dynamic>;
    return _data!;
  }

  Object? _resolveSampleDates(Object? value) {
    if (value is Map<String, dynamic>) {
      return value.map((key, item) => MapEntry(key, _resolveSampleDates(item)));
    }
    if (value is List<dynamic>) {
      return value.map(_resolveSampleDates).toList();
    }
    if (value is String && value.startsWith('__SAMPLE_')) {
      final now = DateTime.now().toUtc();
      final date = switch (value) {
        '__SAMPLE_TOMORROW__' => now.add(const Duration(days: 1)),
        '__SAMPLE_NEXT_WEEK__' => now.add(const Duration(days: 7)),
        '__SAMPLE_YESTERDAY__' => now.subtract(const Duration(days: 1)),
        '__SAMPLE_TODAY_MORNING__' => DateTime.utc(
          now.year,
          now.month,
          now.day,
          4,
          30,
        ),
        '__SAMPLE_TODAY_AFTERNOON__' => DateTime.utc(
          now.year,
          now.month,
          now.day,
          11,
          30,
        ),
        _ => now,
      };
      return date.toIso8601String();
    }
    return value;
  }

  @override
  Future<FarmerProfile> getProfile() async {
    if (_profile != null) return _profile!;
    final data = await _load();
    return _profile = FarmerProfile.fromJson(
      data['profile'] as Map<String, dynamic>,
    );
  }

  @override
  Future<FarmerProfile> updateProfile(FarmerProfile profile) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return _profile = profile;
  }

  @override
  Future<FarmSummary> getFarmSummary(String farmId) async {
    final data = await _load();
    return FarmSummary.fromJson(data['farm'] as Map<String, dynamic>);
  }

  @override
  Future<MandiForecast> getMandiForecast() async {
    final data = await _load();
    return MandiForecast.fromJson(data['market'] as Map<String, dynamic>);
  }

  @override
  Future<List<SchemeMatch>> getSchemeMatches() async {
    final data = await _load();
    return (data['schemes'] as List<dynamic>)
        .map((item) => SchemeMatch.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<CropDiagnosis> diagnoseCrop(Uint8List imageBytes) async {
    await Future<void>.delayed(const Duration(seconds: 2));
    final data = await _load();
    return CropDiagnosis.fromJson(data['diagnosis'] as Map<String, dynamic>);
  }

  @override
  Future<ChatMessage> sendAssistantMessage(
    String text,
    String languageCode,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    final response = switch (languageCode) {
      'kn' =>
        'ಮೈಸೂರು ಎಪಿಎಂಸಿಯಲ್ಲಿ ಟೊಮೇಟೊ ಮಾದರಿ ಬೆಲೆ ಕ್ವಿಂಟಲ್‌ಗೆ ಸುಮಾರು ₹1,850 ಇದೆ. ಸಾಗಣೆ ವೆಚ್ಚ ಕಡಿತ ಮಾಡಿದ ನಂತರದ ಅಂದಾಜು ₹1,710.',
      'hi' =>
        'मैसूर एपीएमसी में टमाटर का मॉडल भाव लगभग ₹1,850 प्रति क्विंटल है। परिवहन के बाद अनुमानित शुद्ध मूल्य ₹1,710 है।',
      _ =>
        'Tomato is about ₹1,850 per quintal at Mysuru APMC. Estimated net realization after transport is ₹1,710.',
    };
    return ChatMessage(
      id: 'assistant-${DateTime.now().microsecondsSinceEpoch}',
      text: response,
      isUser: false,
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<CopilotResponse> sendCopilotMessage(CopilotRequest request) async {
    await Future<void>.delayed(const Duration(milliseconds: 650));
    final lower = request.text.toLowerCase();
    final asksWeather =
        lower.contains('weather') ||
        lower.contains('rain') ||
        request.text.contains('ಮಳೆ') ||
        request.text.contains('मौसम');
    final asksDisease =
        lower.contains('leaf') ||
        lower.contains('disease') ||
        request.text.contains('ಎಲೆ') ||
        request.text.contains('बीमारी');
    final text = switch (request.languageCode) {
      'kn' when asksWeather =>
        'ಇಂದು ಸಂಜೆ ಮೈಸೂರು ಜಿಲ್ಲೆಯಲ್ಲಿ ಗುಡುಗು ಸಹಿತ ಮಳೆಯ ಸಾಧ್ಯತೆ ಇದೆ. ಈಗ ಸಿಂಪಡಣೆ ಮಾಡಬೇಡಿ ಮತ್ತು ನೀರು ಹರಿಯುವ ಕಾಲುವೆಗಳನ್ನು ತೆರವುಗೊಳಿಸಿ.',
      'kn' when asksDisease =>
        'ಕೆಳಗಿನ ಎಲೆಗಳಲ್ಲಿ ಕಂದು ವೃತ್ತಾಕಾರದ ಕಲೆಗಳಿದ್ದರೆ ಆರಂಭಿಕ ಅಂಗಮಾರಿ ಇರಬಹುದು. ಎರಡು ಸ್ಪಷ್ಟ ಚಿತ್ರಗಳನ್ನು ಅಪ್‌ಲೋಡ್ ಮಾಡಿ; ರಾಸಾಯನಿಕ ಬಳಸುವ ಮೊದಲು ತಜ್ಞರ ಸಲಹೆ ಪಡೆಯಿರಿ.',
      'kn' =>
        'ಮೈಸೂರು ಎಪಿಎಂಸಿಯಲ್ಲಿ ಟೊಮೇಟೊ ಮಾದರಿ ಬೆಲೆ ₹1,850/ಕ್ವಿಂಟಲ್. 44 ಕಿ.ಮೀ ಸಾಗಣೆ ವೆಚ್ಚದ ನಂತರ ಅಂದಾಜು ನಿವ್ವಳ ₹1,710. ಕಳುಹಿಸುವ ಮೊದಲು ಇಂದಿನ ದರವನ್ನು ದೃಢಪಡಿಸಿ.',
      'hi' when asksWeather =>
        'आज शाम मैसूर जिले में गरज के साथ बारिश संभव है। अभी छिड़काव न करें और खेत की जल निकासी साफ रखें।',
      'hi' when asksDisease =>
        'निचली पत्तियों पर भूरे गोल धब्बे प्रारंभिक झुलसा हो सकते हैं। दो साफ फोटो अपलोड करें और रसायन लगाने से पहले विशेषज्ञ से पुष्टि लें।',
      'hi' =>
        'मैसूर एपीएमसी में टमाटर का मॉडल भाव ₹1,850/क्विंटल है। 44 किमी परिवहन के बाद अनुमानित शुद्ध मूल्य ₹1,710 है।',
      _ when asksWeather =>
        'Thunderstorms are possible in Mysuru this evening. Avoid spraying now and clear field drainage before the rain.',
      _ when asksDisease =>
        'Brown circular spots on lower leaves may indicate early blight. Upload two clear photos and confirm any chemical treatment with an expert.',
      _ =>
        'Mysuru APMC reports a tomato modal price of ₹1,850/quintal. Estimated net realization after transport is ₹1,710. Confirm the live quote before dispatch.',
    };
    final source = SourceCitation(
      id: asksWeather ? 'imd-mysuru' : 'ogd-mysuru-tomato',
      title: asksWeather
          ? 'Mysuru district weather advisory'
          : 'Daily mandi prices - Mysuru APMC',
      source: asksWeather ? 'IMD' : 'Karnataka OGD / AGMARKNET',
      publishedAt: DateTime.now().toUtc(),
      url: asksWeather
          ? 'https://mausam.imd.gov.in/'
          : 'https://karnataka.data.gov.in/',
    );
    return CopilotResponse(
      id: 'copilot-${DateTime.now().microsecondsSinceEpoch}',
      question: request.text,
      text: text,
      confidence: asksDisease ? 0.68 : 0.88,
      sources: <SourceCitation>[source],
      actions: <CopilotAction>[
        if (asksDisease)
          const CopilotAction(
            id: 'upload-photo',
            type: 'navigate',
            label: 'Upload crop photo',
            target: '/diagnosis',
          )
        else
          const CopilotAction(
            id: 'create-reminder',
            type: 'create_task',
            label: 'Create reminder',
            target: '/tasks',
            payload: <String, dynamic>{'category': 'inspection'},
          ),
        const CopilotAction(
          id: 'request-expert',
          type: 'expert',
          label: 'Request expert',
          target: '/expert-case',
        ),
      ],
      suggestions: asksWeather
          ? <String>[
              'When should I irrigate next?',
              'Create a drainage reminder',
            ]
          : <String>['Compare nearby mandis', 'What is today’s weather risk?'],
      createdAt: DateTime.now().toUtc(),
    );
  }

  @override
  Future<String> transcribeAudio(
    Uint8List audioBytes,
    String languageCode,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    return switch (languageCode) {
      'kn' => 'ಇಂದು ಮಳೆ ಬರುತ್ತದೆಯೇ?',
      'hi' => 'क्या आज बारिश होगी?',
      _ => 'Will it rain today?',
    };
  }

  @override
  Future<Uint8List?> synthesizeSpeech(String text, String languageCode) async =>
      null;

  @override
  Future<List<AlertItem>> getAlerts() async {
    if (_alerts != null) return List<AlertItem>.unmodifiable(_alerts!);
    final data = await _load();
    _alerts = (data['alerts'] as List<dynamic>)
        .map((item) => AlertItem.fromJson(item as Map<String, dynamic>))
        .toList();
    return List<AlertItem>.unmodifiable(_alerts!);
  }

  @override
  Future<AlertItem> markAlertRead(String id) async {
    final alerts = await getAlerts();
    final index = alerts.indexWhere((item) => item.id == id);
    if (index < 0) throw StateError('Alert not found');
    final updated = alerts[index].copyWith(isRead: true);
    _alerts![index] = updated;
    return updated;
  }

  @override
  Future<List<FarmTask>> getTasks() async {
    if (_tasks != null) return List<FarmTask>.unmodifiable(_tasks!);
    final data = await _load();
    _tasks = (data['tasks'] as List<dynamic>)
        .map((item) => FarmTask.fromJson(item as Map<String, dynamic>))
        .toList();
    return List<FarmTask>.unmodifiable(_tasks!);
  }

  @override
  Future<FarmTask> createTask(FarmTask task) async {
    await getTasks();
    _tasks!.add(task);
    return task;
  }

  @override
  Future<FarmTask> updateTask(FarmTask task) async {
    await getTasks();
    final index = _tasks!.indexWhere((item) => item.id == task.id);
    if (index < 0) throw StateError('Task not found');
    _tasks![index] = task;
    return task;
  }

  @override
  Future<void> registerDevice(String token, String languageCode) async {}

  @override
  Future<void> submitFeedback(AnswerFeedback feedback) async {}

  @override
  Future<ExpertCase> createExpertCase(ExpertCase expertCase) async {
    await getExpertCases();
    _expertCases!.insert(0, expertCase);
    return expertCase;
  }

  @override
  Future<ExpertCase> getExpertCase(String id) async {
    final cases = await getExpertCases();
    return cases.firstWhere((item) => item.id == id);
  }

  @override
  Future<List<ExpertCase>> getExpertCases() async {
    if (_expertCases != null) {
      return List<ExpertCase>.unmodifiable(_expertCases!);
    }
    final data = await _load();
    _expertCases = (data['expertCases'] as List<dynamic>)
        .map((item) => ExpertCase.fromJson(item as Map<String, dynamic>))
        .toList();
    return List<ExpertCase>.unmodifiable(_expertCases!);
  }

  @override
  Future<ExpertCase> updateExpertCase(String id, String status) async {
    await getExpertCases();
    final index = _expertCases!.indexWhere((item) => item.id == id);
    final current = _expertCases![index];
    final updated = ExpertCase(
      id: current.id,
      farmerId: current.farmerId,
      farmerName: current.farmerName,
      maskedPhone: current.maskedPhone,
      category: current.category,
      crop: current.crop,
      district: current.district,
      summary: current.summary,
      status: status,
      preferredCallbackAt: current.preferredCallbackAt,
      createdAt: current.createdAt,
      updatedAt: DateTime.now().toUtc(),
      notes: current.notes,
    );
    _expertCases![index] = updated;
    return updated;
  }

  @override
  Future<ExpertCase> addExpertNote(String id, ExpertNote note) async {
    final current = await getExpertCase(id);
    final updated = ExpertCase(
      id: current.id,
      farmerId: current.farmerId,
      farmerName: current.farmerName,
      maskedPhone: current.maskedPhone,
      category: current.category,
      crop: current.crop,
      district: current.district,
      summary: current.summary,
      status: current.status,
      preferredCallbackAt: current.preferredCallbackAt,
      createdAt: current.createdAt,
      updatedAt: DateTime.now().toUtc(),
      notes: <ExpertNote>[...current.notes, note],
    );
    final index = _expertCases!.indexWhere((item) => item.id == id);
    _expertCases![index] = updated;
    return updated;
  }

  @override
  Future<List<MarketQuote>> getMarketQuotes() async {
    final data = await _load();
    return (data['marketQuotes'] as List<dynamic>)
        .map((item) => MarketQuote.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<WeatherAdvisory>> getWeatherAdvisories() async {
    final data = await _load();
    return (data['weatherAdvisories'] as List<dynamic>)
        .map((item) => WeatherAdvisory.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<ContentSyncEnvelope> syncContent(String? cursor) async =>
      ContentSyncEnvelope(
        cursor: DateTime.now().toUtc().toIso8601String(),
        alerts: await getAlerts(),
        tasks: await getTasks(),
        marketQuotes: await getMarketQuotes(),
        weather: await getWeatherAdvisories(),
      );

  @override
  Future<List<LearningItem>> getLearningItems() async {
    final data = await _load();
    return (data['learning'] as List<dynamic>)
        .map((item) => LearningItem.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<String> applyForScheme(
    String schemeId,
    Uint8List? documentBytes,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    return 'KM-${DateTime.now().millisecondsSinceEpoch}';
  }
}
