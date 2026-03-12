// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FarmerProfile _$FarmerProfileFromJson(Map<String, dynamic> json) =>
    FarmerProfile(
      id: json['id'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String,
      district: json['district'] as String,
      state: json['state'] as String,
      farmSizeAcres: (json['farmSizeAcres'] as num).toDouble(),
      primaryCrop: json['primaryCrop'] as String,
      languageCode: json['languageCode'] as String,
    );

Map<String, dynamic> _$FarmerProfileToJson(FarmerProfile instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'phone': instance.phone,
      'district': instance.district,
      'state': instance.state,
      'farmSizeAcres': instance.farmSizeAcres,
      'primaryCrop': instance.primaryCrop,
      'languageCode': instance.languageCode,
    };

HealthScore _$HealthScoreFromJson(Map<String, dynamic> json) => HealthScore(
  overall: (json['overall'] as num).toInt(),
  soil: (json['soil'] as num).toInt(),
  season: (json['season'] as num).toInt(),
  growth: (json['growth'] as num).toInt(),
  weather: (json['weather'] as num).toInt(),
);

Map<String, dynamic> _$HealthScoreToJson(HealthScore instance) =>
    <String, dynamic>{
      'overall': instance.overall,
      'soil': instance.soil,
      'season': instance.season,
      'growth': instance.growth,
      'weather': instance.weather,
    };

WeatherSummary _$WeatherSummaryFromJson(Map<String, dynamic> json) =>
    WeatherSummary(
      temperatureC: (json['temperatureC'] as num).toInt(),
      condition: json['condition'] as String,
      rainChance: (json['rainChance'] as num).toInt(),
      humidity: (json['humidity'] as num).toInt(),
    );

Map<String, dynamic> _$WeatherSummaryToJson(WeatherSummary instance) =>
    <String, dynamic>{
      'temperatureC': instance.temperatureC,
      'condition': instance.condition,
      'rainChance': instance.rainChance,
      'humidity': instance.humidity,
    };

FarmAlert _$FarmAlertFromJson(Map<String, dynamic> json) => FarmAlert(
  id: json['id'] as String,
  title: json['title'] as String,
  message: json['message'] as String,
  severity: json['severity'] as String,
);

Map<String, dynamic> _$FarmAlertToJson(FarmAlert instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'message': instance.message,
  'severity': instance.severity,
};

FarmSummary _$FarmSummaryFromJson(Map<String, dynamic> json) => FarmSummary(
  farmId: json['farmId'] as String,
  crop: json['crop'] as String,
  village: json['village'] as String,
  areaAcres: (json['areaAcres'] as num).toDouble(),
  health: HealthScore.fromJson(json['health'] as Map<String, dynamic>),
  weather: WeatherSummary.fromJson(json['weather'] as Map<String, dynamic>),
  alerts: (json['alerts'] as List<dynamic>)
      .map((e) => FarmAlert.fromJson(e as Map<String, dynamic>))
      .toList(),
  harvestDays: (json['harvestDays'] as num).toInt(),
);

Map<String, dynamic> _$FarmSummaryToJson(FarmSummary instance) =>
    <String, dynamic>{
      'farmId': instance.farmId,
      'crop': instance.crop,
      'village': instance.village,
      'areaAcres': instance.areaAcres,
      'health': instance.health.toJson(),
      'weather': instance.weather.toJson(),
      'alerts': instance.alerts.map((e) => e.toJson()).toList(),
      'harvestDays': instance.harvestDays,
    };

PricePoint _$PricePointFromJson(Map<String, dynamic> json) => PricePoint(
  label: json['label'] as String,
  price: (json['price'] as num).toInt(),
);

Map<String, dynamic> _$PricePointToJson(PricePoint instance) =>
    <String, dynamic>{'label': instance.label, 'price': instance.price};

MandiForecast _$MandiForecastFromJson(Map<String, dynamic> json) =>
    MandiForecast(
      crop: json['crop'] as String,
      mandi: json['mandi'] as String,
      currentPrice: (json['currentPrice'] as num).toInt(),
      forecastPrice: (json['forecastPrice'] as num).toInt(),
      netRealization: (json['netRealization'] as num).toInt(),
      advice: json['advice'] as String,
      history: (json['history'] as List<dynamic>)
          .map((e) => PricePoint.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$MandiForecastToJson(MandiForecast instance) =>
    <String, dynamic>{
      'crop': instance.crop,
      'mandi': instance.mandi,
      'currentPrice': instance.currentPrice,
      'forecastPrice': instance.forecastPrice,
      'netRealization': instance.netRealization,
      'advice': instance.advice,
      'history': instance.history.map((e) => e.toJson()).toList(),
    };

SchemeMatch _$SchemeMatchFromJson(Map<String, dynamic> json) => SchemeMatch(
  id: json['id'] as String,
  name: json['name'] as String,
  benefit: json['benefit'] as String,
  eligibility: json['eligibility'] as String,
  description: json['description'] as String,
  sourceUrl: json['sourceUrl'] as String,
);

Map<String, dynamic> _$SchemeMatchToJson(SchemeMatch instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'benefit': instance.benefit,
      'eligibility': instance.eligibility,
      'description': instance.description,
      'sourceUrl': instance.sourceUrl,
    };

CropDiagnosis _$CropDiagnosisFromJson(Map<String, dynamic> json) =>
    CropDiagnosis(
      disease: json['disease'] as String,
      severity: json['severity'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      treatments: (json['treatments'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      imageQuality: json['imageQuality'] as String? ?? 'Good',
      safetyWarning: json['safetyWarning'] as String? ?? '',
      requiresExpert: json['requiresExpert'] as bool? ?? false,
    );

Map<String, dynamic> _$CropDiagnosisToJson(CropDiagnosis instance) =>
    <String, dynamic>{
      'disease': instance.disease,
      'severity': instance.severity,
      'confidence': instance.confidence,
      'treatments': instance.treatments,
      'imageQuality': instance.imageQuality,
      'safetyWarning': instance.safetyWarning,
      'requiresExpert': instance.requiresExpert,
    };

ChatMessage _$ChatMessageFromJson(Map<String, dynamic> json) => ChatMessage(
  id: json['id'] as String,
  text: json['text'] as String,
  isUser: json['isUser'] as bool,
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$ChatMessageToJson(ChatMessage instance) =>
    <String, dynamic>{
      'id': instance.id,
      'text': instance.text,
      'isUser': instance.isUser,
      'createdAt': instance.createdAt.toIso8601String(),
    };

LearningItem _$LearningItemFromJson(Map<String, dynamic> json) => LearningItem(
  id: json['id'] as String,
  title: json['title'] as String,
  summary: json['summary'] as String,
  durationMinutes: (json['durationMinutes'] as num).toInt(),
  type: json['type'] as String,
  url: json['url'] as String,
);

Map<String, dynamic> _$LearningItemToJson(LearningItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'summary': instance.summary,
      'durationMinutes': instance.durationMinutes,
      'type': instance.type,
      'url': instance.url,
    };

SourceCitation _$SourceCitationFromJson(Map<String, dynamic> json) =>
    SourceCitation(
      id: json['id'] as String,
      title: json['title'] as String,
      source: json['source'] as String,
      publishedAt: DateTime.parse(json['publishedAt'] as String),
      url: json['url'] as String? ?? '',
      isStale: json['isStale'] as bool? ?? false,
    );

Map<String, dynamic> _$SourceCitationToJson(SourceCitation instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'source': instance.source,
      'publishedAt': instance.publishedAt.toIso8601String(),
      'url': instance.url,
      'isStale': instance.isStale,
    };

CopilotAction _$CopilotActionFromJson(Map<String, dynamic> json) =>
    CopilotAction(
      id: json['id'] as String,
      type: json['type'] as String,
      label: json['label'] as String,
      target: json['target'] as String,
      payload:
          json['payload'] as Map<String, dynamic>? ?? const <String, dynamic>{},
    );

Map<String, dynamic> _$CopilotActionToJson(CopilotAction instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'label': instance.label,
      'target': instance.target,
      'payload': instance.payload,
    };

CopilotRequest _$CopilotRequestFromJson(Map<String, dynamic> json) =>
    CopilotRequest(
      id: json['id'] as String,
      text: json['text'] as String,
      languageCode: json['languageCode'] as String,
      farmerId: json['farmerId'] as String,
      context: json['context'] as Map<String, dynamic>,
    );

Map<String, dynamic> _$CopilotRequestToJson(CopilotRequest instance) =>
    <String, dynamic>{
      'id': instance.id,
      'text': instance.text,
      'languageCode': instance.languageCode,
      'farmerId': instance.farmerId,
      'context': instance.context,
    };

CopilotResponse _$CopilotResponseFromJson(Map<String, dynamic> json) =>
    CopilotResponse(
      id: json['id'] as String,
      text: json['text'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      sources: (json['sources'] as List<dynamic>)
          .map((e) => SourceCitation.fromJson(e as Map<String, dynamic>))
          .toList(),
      actions: (json['actions'] as List<dynamic>)
          .map((e) => CopilotAction.fromJson(e as Map<String, dynamic>))
          .toList(),
      suggestions: (json['suggestions'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      question: json['question'] as String? ?? '',
      isOffline: json['isOffline'] as bool? ?? false,
      isStale: json['isStale'] as bool? ?? false,
    );

Map<String, dynamic> _$CopilotResponseToJson(CopilotResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'text': instance.text,
      'confidence': instance.confidence,
      'sources': instance.sources.map((e) => e.toJson()).toList(),
      'actions': instance.actions.map((e) => e.toJson()).toList(),
      'suggestions': instance.suggestions,
      'createdAt': instance.createdAt.toIso8601String(),
      'question': instance.question,
      'isOffline': instance.isOffline,
      'isStale': instance.isStale,
    };

AlertItem _$AlertItemFromJson(Map<String, dynamic> json) => AlertItem(
  id: json['id'] as String,
  type: json['type'] as String,
  title: json['title'] as String,
  message: json['message'] as String,
  severity: json['severity'] as String,
  target: json['target'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  source: json['source'] as String,
  isRead: json['isRead'] as bool? ?? false,
  isStale: json['isStale'] as bool? ?? false,
);

Map<String, dynamic> _$AlertItemToJson(AlertItem instance) => <String, dynamic>{
  'id': instance.id,
  'type': instance.type,
  'title': instance.title,
  'message': instance.message,
  'severity': instance.severity,
  'target': instance.target,
  'createdAt': instance.createdAt.toIso8601String(),
  'source': instance.source,
  'isRead': instance.isRead,
  'isStale': instance.isStale,
};

FarmTask _$FarmTaskFromJson(Map<String, dynamic> json) => FarmTask(
  id: json['id'] as String,
  title: json['title'] as String,
  category: json['category'] as String,
  dueAt: DateTime.parse(json['dueAt'] as String),
  status: json['status'] as String,
  source: json['source'] as String,
  updatedAt: DateTime.parse(json['updatedAt'] as String),
  notes: json['notes'] as String? ?? '',
);

Map<String, dynamic> _$FarmTaskToJson(FarmTask instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'category': instance.category,
  'dueAt': instance.dueAt.toIso8601String(),
  'status': instance.status,
  'source': instance.source,
  'updatedAt': instance.updatedAt.toIso8601String(),
  'notes': instance.notes,
};

SyncOperation _$SyncOperationFromJson(Map<String, dynamic> json) =>
    SyncOperation(
      id: json['id'] as String,
      type: json['type'] as String,
      payload: json['payload'] as Map<String, dynamic>,
      createdAt: DateTime.parse(json['createdAt'] as String),
      attempts: (json['attempts'] as num?)?.toInt() ?? 0,
      status: json['status'] as String? ?? 'queued',
    );

Map<String, dynamic> _$SyncOperationToJson(SyncOperation instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'payload': instance.payload,
      'createdAt': instance.createdAt.toIso8601String(),
      'attempts': instance.attempts,
      'status': instance.status,
    };

ExpertNote _$ExpertNoteFromJson(Map<String, dynamic> json) => ExpertNote(
  id: json['id'] as String,
  author: json['author'] as String,
  text: json['text'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$ExpertNoteToJson(ExpertNote instance) =>
    <String, dynamic>{
      'id': instance.id,
      'author': instance.author,
      'text': instance.text,
      'createdAt': instance.createdAt.toIso8601String(),
    };

ExpertCase _$ExpertCaseFromJson(Map<String, dynamic> json) => ExpertCase(
  id: json['id'] as String,
  farmerId: json['farmerId'] as String,
  farmerName: json['farmerName'] as String,
  maskedPhone: json['maskedPhone'] as String,
  category: json['category'] as String,
  crop: json['crop'] as String,
  district: json['district'] as String,
  summary: json['summary'] as String,
  status: json['status'] as String,
  preferredCallbackAt: DateTime.parse(json['preferredCallbackAt'] as String),
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
  notes: (json['notes'] as List<dynamic>)
      .map((e) => ExpertNote.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ExpertCaseToJson(ExpertCase instance) =>
    <String, dynamic>{
      'id': instance.id,
      'farmerId': instance.farmerId,
      'farmerName': instance.farmerName,
      'maskedPhone': instance.maskedPhone,
      'category': instance.category,
      'crop': instance.crop,
      'district': instance.district,
      'summary': instance.summary,
      'status': instance.status,
      'preferredCallbackAt': instance.preferredCallbackAt.toIso8601String(),
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'notes': instance.notes.map((e) => e.toJson()).toList(),
    };

AnswerFeedback _$AnswerFeedbackFromJson(Map<String, dynamic> json) =>
    AnswerFeedback(
      id: json['id'] as String,
      responseId: json['responseId'] as String,
      isHelpful: json['isHelpful'] as bool,
      reason: json['reason'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$AnswerFeedbackToJson(AnswerFeedback instance) =>
    <String, dynamic>{
      'id': instance.id,
      'responseId': instance.responseId,
      'isHelpful': instance.isHelpful,
      'reason': instance.reason,
      'createdAt': instance.createdAt.toIso8601String(),
    };

MarketQuote _$MarketQuoteFromJson(Map<String, dynamic> json) => MarketQuote(
  id: json['id'] as String,
  crop: json['crop'] as String,
  mandi: json['mandi'] as String,
  district: json['district'] as String,
  modalPrice: (json['modalPrice'] as num).toInt(),
  distanceKm: (json['distanceKm'] as num).toDouble(),
  transportCost: (json['transportCost'] as num).toInt(),
  netRealization: (json['netRealization'] as num).toInt(),
  source: json['source'] as String,
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$MarketQuoteToJson(MarketQuote instance) =>
    <String, dynamic>{
      'id': instance.id,
      'crop': instance.crop,
      'mandi': instance.mandi,
      'district': instance.district,
      'modalPrice': instance.modalPrice,
      'distanceKm': instance.distanceKm,
      'transportCost': instance.transportCost,
      'netRealization': instance.netRealization,
      'source': instance.source,
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

WeatherAdvisory _$WeatherAdvisoryFromJson(Map<String, dynamic> json) =>
    WeatherAdvisory(
      id: json['id'] as String,
      district: json['district'] as String,
      summary: json['summary'] as String,
      severity: json['severity'] as String,
      validUntil: DateTime.parse(json['validUntil'] as String),
      source: json['source'] as String,
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$WeatherAdvisoryToJson(WeatherAdvisory instance) =>
    <String, dynamic>{
      'id': instance.id,
      'district': instance.district,
      'summary': instance.summary,
      'severity': instance.severity,
      'validUntil': instance.validUntil.toIso8601String(),
      'source': instance.source,
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

ContentSyncEnvelope _$ContentSyncEnvelopeFromJson(Map<String, dynamic> json) =>
    ContentSyncEnvelope(
      cursor: json['cursor'] as String,
      alerts: (json['alerts'] as List<dynamic>)
          .map((e) => AlertItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      tasks: (json['tasks'] as List<dynamic>)
          .map((e) => FarmTask.fromJson(e as Map<String, dynamic>))
          .toList(),
      marketQuotes: (json['marketQuotes'] as List<dynamic>)
          .map((e) => MarketQuote.fromJson(e as Map<String, dynamic>))
          .toList(),
      weather: (json['weather'] as List<dynamic>)
          .map((e) => WeatherAdvisory.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$ContentSyncEnvelopeToJson(
  ContentSyncEnvelope instance,
) => <String, dynamic>{
  'cursor': instance.cursor,
  'alerts': instance.alerts.map((e) => e.toJson()).toList(),
  'tasks': instance.tasks.map((e) => e.toJson()).toList(),
  'marketQuotes': instance.marketQuotes.map((e) => e.toJson()).toList(),
  'weather': instance.weather.map((e) => e.toJson()).toList(),
};
