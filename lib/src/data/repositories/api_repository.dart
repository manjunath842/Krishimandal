import 'dart:convert';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../../domain/models/models.dart';
import '../services/api_service.dart';
import 'app_repository.dart';

class ApiRepository implements AppRepository {
  ApiRepository(this.api);

  final ApiService api;

  @override
  Future<FarmerProfile> getProfile() async =>
      FarmerProfile.fromJson(await api.get('/v1/profile'));

  @override
  Future<FarmerProfile> updateProfile(FarmerProfile profile) async =>
      FarmerProfile.fromJson(await api.put('/v1/profile', profile.toJson()));

  @override
  Future<FarmSummary> getFarmSummary(String farmId) async =>
      FarmSummary.fromJson(await api.get('/v1/farms/$farmId'));

  @override
  Future<MandiForecast> getMandiForecast() async =>
      MandiForecast.fromJson(await api.get('/v1/mandi-prices'));

  @override
  Future<List<SchemeMatch>> getSchemeMatches() async {
    final payload = await api.get('/v1/schemes/matches');
    return (payload['items'] as List<dynamic>)
        .map((item) => SchemeMatch.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<CropDiagnosis> diagnoseCrop(Uint8List imageBytes) async {
    final decoded = img.decodeImage(imageBytes);
    if (decoded == null) throw const FormatException('Unsupported image');
    final resized = decoded.width > 1600
        ? img.copyResize(decoded, width: 1600)
        : decoded;
    final safeBytes = Uint8List.fromList(img.encodeJpg(resized, quality: 86));
    final presign = await api.post('/v1/uploads/presign', {
      'contentType': 'image/jpeg',
      'purpose': 'crop-diagnosis',
    });
    await api.upload(presign['uploadUrl'] as String, safeBytes);
    final result = await api.post('/v1/diagnoses', {
      'objectKey': presign['objectKey'] as String,
    });
    return CropDiagnosis.fromJson(result);
  }

  @override
  Future<ChatMessage> sendAssistantMessage(
    String text,
    String languageCode,
  ) async {
    return ChatMessage.fromJson(
      await api.post('/v1/assistant/messages', {
        'text': text,
        'languageCode': languageCode,
      }),
    );
  }

  @override
  Future<CopilotResponse> sendCopilotMessage(CopilotRequest request) async =>
      CopilotResponse.fromJson(
        await api.post(
          '/v1/copilot/messages',
          request.toJson(),
          idempotencyKey: request.id,
        ),
      );

  @override
  Future<String> transcribeAudio(
    Uint8List audioBytes,
    String languageCode,
  ) async {
    final presign = await api.post('/v1/uploads/presign', {
      'contentType': 'audio/mp4',
      'purpose': 'voice-query',
    });
    await api.upload(
      presign['uploadUrl'] as String,
      audioBytes,
      contentType: 'audio/mp4',
    );
    final result = await api.post('/v1/speech/transcriptions', {
      'objectKey': presign['objectKey'] as String,
      'languageCode': languageCode,
    });
    return result['text'] as String;
  }

  @override
  Future<Uint8List?> synthesizeSpeech(String text, String languageCode) async {
    final result = await api.post('/v1/speech/synthesis', {
      'text': text,
      'languageCode': languageCode,
    });
    final encoded = result['audioBase64'] as String?;
    return encoded == null || encoded.isEmpty ? null : base64Decode(encoded);
  }

  @override
  Future<List<AlertItem>> getAlerts() async {
    final payload = await api.get('/v1/alerts');
    return (payload['items'] as List<dynamic>)
        .map((item) => AlertItem.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<AlertItem> markAlertRead(String id) async => AlertItem.fromJson(
    await api.patch('/v1/alerts/$id', const <String, dynamic>{'isRead': true}),
  );

  @override
  Future<List<FarmTask>> getTasks() async {
    final payload = await api.get('/v1/tasks');
    return (payload['items'] as List<dynamic>)
        .map((item) => FarmTask.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<FarmTask> createTask(FarmTask task) async => FarmTask.fromJson(
    await api.post('/v1/tasks', task.toJson(), idempotencyKey: task.id),
  );

  @override
  Future<FarmTask> updateTask(FarmTask task) async => FarmTask.fromJson(
    await api.patch(
      '/v1/tasks/${task.id}',
      task.toJson(),
      idempotencyKey: '${task.id}-${task.updatedAt.microsecondsSinceEpoch}',
    ),
  );

  @override
  Future<void> registerDevice(String token, String languageCode) async {
    await api.post('/v1/devices', {
      'token': token,
      'languageCode': languageCode,
    });
  }

  @override
  Future<void> submitFeedback(AnswerFeedback feedback) async {
    await api.post(
      '/v1/feedback',
      feedback.toJson(),
      idempotencyKey: feedback.id,
    );
  }

  @override
  Future<ExpertCase> createExpertCase(ExpertCase expertCase) async =>
      ExpertCase.fromJson(
        await api.post(
          '/v1/expert-cases',
          expertCase.toJson(),
          idempotencyKey: expertCase.id,
        ),
      );

  @override
  Future<ExpertCase> getExpertCase(String id) async =>
      ExpertCase.fromJson(await api.get('/v1/expert-cases/$id'));

  @override
  Future<List<ExpertCase>> getExpertCases() async {
    final payload = await api.get('/v1/expert/cases');
    return (payload['items'] as List<dynamic>)
        .map((item) => ExpertCase.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<ExpertCase> updateExpertCase(String id, String status) async =>
      ExpertCase.fromJson(
        await api.patch('/v1/expert/cases/$id', <String, dynamic>{
          'status': status,
        }),
      );

  @override
  Future<ExpertCase> addExpertNote(String id, ExpertNote note) async =>
      ExpertCase.fromJson(
        await api.post('/v1/expert/cases/$id/notes', note.toJson()),
      );

  @override
  Future<List<MarketQuote>> getMarketQuotes() async {
    final payload = await api.get('/v1/mandi-prices');
    final raw = payload['quotes'] as List<dynamic>? ?? const <dynamic>[];
    return raw
        .map((item) => MarketQuote.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<WeatherAdvisory>> getWeatherAdvisories() async {
    final payload = await api.get('/v1/dashboard');
    final raw = payload['weatherAdvisories'] as List<dynamic>? ?? const [];
    return raw
        .map((item) => WeatherAdvisory.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<ContentSyncEnvelope> syncContent(
    String? cursor,
  ) async => ContentSyncEnvelope.fromJson(
    await api.get(
      '/v1/content/sync${cursor == null ? '' : '?cursor=${Uri.encodeQueryComponent(cursor)}'}',
    ),
  );

  @override
  Future<List<LearningItem>> getLearningItems() async {
    final payload = await api.get('/v1/learning');
    return (payload['items'] as List<dynamic>)
        .map((item) => LearningItem.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<String> applyForScheme(
    String schemeId,
    Uint8List? documentBytes,
  ) async {
    String? objectKey;
    if (documentBytes != null) {
      final decoded = img.decodeImage(documentBytes);
      if (decoded == null) throw const FormatException('Unsupported document');
      final resized = decoded.width > 1800
          ? img.copyResize(decoded, width: 1800)
          : decoded;
      final safeBytes = Uint8List.fromList(img.encodeJpg(resized, quality: 88));
      final presign = await api.post('/v1/uploads/presign', {
        'contentType': 'image/jpeg',
        'purpose': 'scheme-document',
      });
      objectKey = presign['objectKey'] as String;
      await api.upload(presign['uploadUrl'] as String, safeBytes);
    }
    final payload = await api.post('/v1/scheme-applications', {
      'schemeId': schemeId,
      'documentObjectKey': ?objectKey,
    });
    return payload['applicationId'] as String;
  }
}
