import 'package:flutter/foundation.dart';

import '../data/repositories/app_repository.dart';
import '../data/services/local_database_service.dart';
import '../domain/models/models.dart';

class AssistantViewModel extends ChangeNotifier {
  AssistantViewModel(this.repository, this.database);

  final AppRepository repository;
  final LocalDatabaseService database;

  final List<ChatMessage> messages = [];
  bool sending = false;
  String? error;

  Future<void> load() async {
    messages
      ..clear()
      ..addAll(await database.loadMessages());
    notifyListeners();
  }

  Future<void> send(String text, String languageCode) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || sending) return;
    final userMessage = ChatMessage(
      id: 'user-${DateTime.now().microsecondsSinceEpoch}',
      text: trimmed,
      isUser: true,
      createdAt: DateTime.now(),
    );
    messages.add(userMessage);
    sending = true;
    error = null;
    notifyListeners();
    await database.saveMessage(userMessage);
    try {
      final reply = await repository.sendAssistantMessage(
        trimmed,
        languageCode,
      );
      messages.add(reply);
      await database.saveMessage(reply);
    } catch (exception) {
      error = exception.toString();
    } finally {
      sending = false;
      notifyListeners();
    }
  }
}
