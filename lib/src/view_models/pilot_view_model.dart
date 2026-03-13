import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../data/repositories/app_repository.dart';
import '../data/services/connectivity_service.dart';
import '../data/services/local_database_service.dart';
import '../data/services/voice_service.dart';
import '../domain/models/models.dart';

class PilotViewModel extends ChangeNotifier {
  PilotViewModel({
    required this.repository,
    required this.database,
    required this.connectivity,
    required this.voice,
  });

  final AppRepository repository;
  final LocalDatabaseService database;
  final ConnectivityService connectivity;
  final VoiceService voice;
  final Uuid _uuid = const Uuid();

  StreamSubscription<bool>? _connectivitySubscription;
  bool initialized = false;
  bool loading = false;
  bool sending = false;
  bool recording = false;
  bool transcribing = false;
  bool syncing = false;
  bool online = true;
  String? error;
  String? voiceMessage;
  String? activeCaseId;
  List<CopilotResponse> conversations = <CopilotResponse>[];
  List<AlertItem> alerts = <AlertItem>[];
  List<FarmTask> tasks = <FarmTask>[];
  List<MarketQuote> marketQuotes = <MarketQuote>[];
  List<WeatherAdvisory> weather = <WeatherAdvisory>[];

  Future<void> initialize() async {
    if (initialized || loading) return;
    loading = true;
    notifyListeners();
    conversations = await database.loadCached(
      'copilot',
      CopilotResponse.fromJson,
    );
    alerts = await database.loadCached('alert', AlertItem.fromJson);
    tasks = await database.loadCached('task', FarmTask.fromJson);
    online = await connectivity.isOnline;
    _connectivitySubscription = connectivity.changes.listen((isOnline) {
      online = isOnline;
      notifyListeners();
      if (isOnline) unawaited(syncOutbox());
    });
    try {
      await refresh();
    } finally {
      loading = false;
      initialized = true;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    error = null;
    try {
      final results = await Future.wait<Object>(<Future<Object>>[
        repository.getAlerts(),
        repository.getTasks(),
        repository.getMarketQuotes(),
        repository.getWeatherAdvisories(),
      ]);
      alerts = results[0] as List<AlertItem>;
      tasks = results[1] as List<FarmTask>;
      marketQuotes = results[2] as List<MarketQuote>;
      weather = results[3] as List<WeatherAdvisory>;
      await database.saveAllCached(
        'alert',
        alerts.map((item) => MapEntry(item.id, item.toJson())),
      );
      await database.saveAllCached(
        'task',
        tasks.map((item) => MapEntry(item.id, item.toJson())),
      );
    } catch (exception) {
      error = exception.toString();
    }
    notifyListeners();
  }

  Future<void> ask({
    required String text,
    required FarmerProfile profile,
    required FarmSummary farm,
    required String languageCode,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || sending) return;
    sending = true;
    error = null;
    notifyListeners();
    final id = _uuid.v4();
    final request = CopilotRequest(
      id: id,
      text: trimmed,
      languageCode: languageCode,
      farmerId: profile.id,
      context: <String, dynamic>{
        'district': profile.district,
        'crop': profile.primaryCrop,
        'farmSizeAcres': profile.farmSizeAcres,
        'weather': farm.weather.toJson(),
        'alerts': alerts.take(3).map((item) => item.toJson()).toList(),
        'tasks': tasks.take(5).map((item) => item.toJson()).toList(),
        'recentConversationIds': conversations
            .take(3)
            .map((item) => item.id)
            .toList(),
      },
    );
    try {
      if (!online) throw const OfflineException();
      final response = await repository.sendCopilotMessage(request);
      conversations = <CopilotResponse>[response, ...conversations];
      await database.saveCached('copilot', response.id, response.toJson());
    } catch (exception) {
      await database.enqueue(
        SyncOperation(
          id: id,
          type: 'copilot_message',
          payload: request.toJson(),
          createdAt: DateTime.now().toUtc(),
        ),
      );
      final queued = CopilotResponse(
        id: id,
        question: trimmed,
        text: languageCode == 'kn'
            ? 'ಪ್ರಶ್ನೆಯನ್ನು ಉಳಿಸಲಾಗಿದೆ. ಇಂಟರ್ನೆಟ್ ಬಂದಾಗ ಉತ್ತರ ಕಳುಹಿಸಲಾಗುತ್ತದೆ.'
            : languageCode == 'hi'
            ? 'प्रश्न सुरक्षित है। इंटरनेट लौटने पर उत्तर भेजा जाएगा।'
            : 'Question saved. It will be sent when internet returns.',
        confidence: 0,
        sources: const <SourceCitation>[],
        actions: const <CopilotAction>[],
        suggestions: const <String>[],
        createdAt: DateTime.now().toUtc(),
        isOffline: true,
        isStale: true,
      );
      conversations = <CopilotResponse>[queued, ...conversations];
      await database.saveCached('copilot', queued.id, queued.toJson());
    } finally {
      sending = false;
      notifyListeners();
    }
  }

  Future<bool> startRecording() async {
    voiceMessage = null;
    try {
      recording = await voice.start();
      if (!recording) voiceMessage = 'permission';
    } catch (_) {
      voiceMessage = 'failed';
      recording = false;
    }
    notifyListeners();
    return recording;
  }

  Future<String?> stopRecording(String languageCode) async {
    if (!recording) return null;
    recording = false;
    transcribing = true;
    notifyListeners();
    try {
      final bytes = await voice.stop();
      if (bytes == null || bytes.isEmpty) return null;
      if (!online) {
        voiceMessage = 'offline';
        return null;
      }
      return await repository.transcribeAudio(bytes, languageCode);
    } catch (_) {
      voiceMessage = 'failed';
      return null;
    } finally {
      transcribing = false;
      notifyListeners();
    }
  }

  Future<void> speak(CopilotResponse response, String languageCode) async {
    try {
      final bytes = await repository.synthesizeSpeech(
        response.text,
        languageCode,
      );
      if (bytes != null) await voice.play(bytes);
    } catch (_) {
      voiceMessage = 'failed';
      notifyListeners();
    }
  }

  Future<void> createTaskFromAction(
    CopilotAction action,
    String languageCode,
  ) async {
    final now = DateTime.now().toUtc();
    final task = FarmTask(
      id: _uuid.v4(),
      title: languageCode == 'kn'
          ? 'ಜಮೀನು ಪರಿಶೀಲಿಸಿ'
          : languageCode == 'hi'
          ? 'खेत का निरीक्षण करें'
          : 'Inspect the field',
      category: action.payload['category'] as String? ?? 'general',
      dueAt: now.add(const Duration(hours: 4)),
      status: 'open',
      source: 'Copilot action',
      updatedAt: now,
      notes: '',
    );
    tasks = <FarmTask>[task, ...tasks];
    await database.saveCached('task', task.id, task.toJson());
    try {
      if (!online) throw const OfflineException();
      await repository.createTask(task);
    } catch (_) {
      await database.enqueue(
        SyncOperation(
          id: task.id,
          type: 'create_task',
          payload: task.toJson(),
          createdAt: now,
        ),
      );
    }
    notifyListeners();
  }

  Future<void> toggleTask(FarmTask task) async {
    final updated = task.copyWith(
      status: task.status == 'completed' ? 'open' : 'completed',
      updatedAt: DateTime.now().toUtc(),
    );
    tasks = tasks.map((item) => item.id == task.id ? updated : item).toList();
    await database.saveCached('task', updated.id, updated.toJson());
    try {
      if (!online) throw const OfflineException();
      await repository.updateTask(updated);
    } catch (_) {
      await database.enqueue(
        SyncOperation(
          id: '${updated.id}-${updated.updatedAt.microsecondsSinceEpoch}',
          type: 'update_task',
          payload: updated.toJson(),
          createdAt: updated.updatedAt,
        ),
      );
    }
    notifyListeners();
  }

  Future<void> markAlertRead(AlertItem alert) async {
    final updated = alert.copyWith(isRead: true);
    alerts = alerts
        .map((item) => item.id == alert.id ? updated : item)
        .toList();
    await database.saveCached('alert', updated.id, updated.toJson());
    try {
      if (online) await repository.markAlertRead(alert.id);
    } catch (_) {}
    notifyListeners();
  }

  Future<void> submitFeedback(
    CopilotResponse response,
    bool helpful, {
    String reason = '',
  }) async {
    final feedback = AnswerFeedback(
      id: _uuid.v4(),
      responseId: response.id,
      isHelpful: helpful,
      reason: reason,
      createdAt: DateTime.now().toUtc(),
    );
    try {
      if (!online) throw const OfflineException();
      await repository.submitFeedback(feedback);
    } catch (_) {
      await database.enqueue(
        SyncOperation(
          id: feedback.id,
          type: 'feedback',
          payload: feedback.toJson(),
          createdAt: feedback.createdAt,
        ),
      );
    }
  }

  Future<ExpertCase> requestExpert({
    required FarmerProfile profile,
    required String summary,
    required String category,
  }) async {
    final now = DateTime.now().toUtc();
    final expertCase = ExpertCase(
      id: _uuid.v4(),
      farmerId: profile.id,
      farmerName: profile.name,
      maskedPhone: profile.phone.length >= 4
          ? '******${profile.phone.substring(profile.phone.length - 4)}'
          : '******',
      category: category,
      crop: profile.primaryCrop,
      district: profile.district,
      summary: summary,
      status: 'new',
      preferredCallbackAt: now.add(const Duration(hours: 2)),
      createdAt: now,
      updatedAt: now,
      notes: const <ExpertNote>[],
    );
    activeCaseId = expertCase.id;
    try {
      if (!online) throw const OfflineException();
      return await repository.createExpertCase(expertCase);
    } catch (_) {
      await database.enqueue(
        SyncOperation(
          id: expertCase.id,
          type: 'expert_case',
          payload: expertCase.toJson(),
          createdAt: now,
        ),
      );
      return expertCase;
    } finally {
      notifyListeners();
    }
  }

  Future<void> syncOutbox() async {
    if (syncing || !online) return;
    syncing = true;
    notifyListeners();
    final operations = await database.loadOutbox();
    for (final operation in operations) {
      try {
        switch (operation.type) {
          case 'copilot_message':
            final response = await repository.sendCopilotMessage(
              CopilotRequest.fromJson(operation.payload),
            );
            conversations = <CopilotResponse>[
              response,
              ...conversations.where((item) => item.id != operation.id),
            ];
            await database.saveCached(
              'copilot',
              response.id,
              response.toJson(),
            );
          case 'create_task':
            await repository.createTask(FarmTask.fromJson(operation.payload));
          case 'update_task':
            await repository.updateTask(FarmTask.fromJson(operation.payload));
          case 'feedback':
            await repository.submitFeedback(
              AnswerFeedback.fromJson(operation.payload),
            );
          case 'expert_case':
            await repository.createExpertCase(
              ExpertCase.fromJson(operation.payload),
            );
        }
        await database.removeOutbox(operation.id);
      } catch (_) {
        break;
      }
    }
    syncing = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    unawaited(voice.dispose());
    super.dispose();
  }
}

class OfflineException implements Exception {
  const OfflineException();
}
