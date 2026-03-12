import 'package:json_annotation/json_annotation.dart';

part 'models.g.dart';

@JsonSerializable()
class FarmerProfile {
  const FarmerProfile({
    required this.id,
    required this.name,
    required this.phone,
    required this.district,
    required this.state,
    required this.farmSizeAcres,
    required this.primaryCrop,
    required this.languageCode,
  });

  final String id;
  final String name;
  final String phone;
  final String district;
  final String state;
  final double farmSizeAcres;
  final String primaryCrop;
  final String languageCode;

  factory FarmerProfile.fromJson(Map<String, dynamic> json) =>
      _$FarmerProfileFromJson(json);
  Map<String, dynamic> toJson() => _$FarmerProfileToJson(this);

  FarmerProfile copyWith({
    String? name,
    String? phone,
    String? district,
    String? state,
    double? farmSizeAcres,
    String? primaryCrop,
    String? languageCode,
  }) {
    return FarmerProfile(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      district: district ?? this.district,
      state: state ?? this.state,
      farmSizeAcres: farmSizeAcres ?? this.farmSizeAcres,
      primaryCrop: primaryCrop ?? this.primaryCrop,
      languageCode: languageCode ?? this.languageCode,
    );
  }
}

@JsonSerializable()
class HealthScore {
  const HealthScore({
    required this.overall,
    required this.soil,
    required this.season,
    required this.growth,
    required this.weather,
  });

  final int overall;
  final int soil;
  final int season;
  final int growth;
  final int weather;

  factory HealthScore.fromJson(Map<String, dynamic> json) =>
      _$HealthScoreFromJson(json);
  Map<String, dynamic> toJson() => _$HealthScoreToJson(this);
}

@JsonSerializable()
class WeatherSummary {
  const WeatherSummary({
    required this.temperatureC,
    required this.condition,
    required this.rainChance,
    required this.humidity,
  });

  final int temperatureC;
  final String condition;
  final int rainChance;
  final int humidity;

  factory WeatherSummary.fromJson(Map<String, dynamic> json) =>
      _$WeatherSummaryFromJson(json);
  Map<String, dynamic> toJson() => _$WeatherSummaryToJson(this);
}

@JsonSerializable()
class FarmAlert {
  const FarmAlert({
    required this.id,
    required this.title,
    required this.message,
    required this.severity,
  });

  final String id;
  final String title;
  final String message;
  final String severity;

  factory FarmAlert.fromJson(Map<String, dynamic> json) =>
      _$FarmAlertFromJson(json);
  Map<String, dynamic> toJson() => _$FarmAlertToJson(this);
}

@JsonSerializable(explicitToJson: true)
class FarmSummary {
  const FarmSummary({
    required this.farmId,
    required this.crop,
    required this.village,
    required this.areaAcres,
    required this.health,
    required this.weather,
    required this.alerts,
    required this.harvestDays,
  });

  final String farmId;
  final String crop;
  final String village;
  final double areaAcres;
  final HealthScore health;
  final WeatherSummary weather;
  final List<FarmAlert> alerts;
  final int harvestDays;

  factory FarmSummary.fromJson(Map<String, dynamic> json) =>
      _$FarmSummaryFromJson(json);
  Map<String, dynamic> toJson() => _$FarmSummaryToJson(this);
}

@JsonSerializable()
class PricePoint {
  const PricePoint({required this.label, required this.price});

  final String label;
  final int price;

  factory PricePoint.fromJson(Map<String, dynamic> json) =>
      _$PricePointFromJson(json);
  Map<String, dynamic> toJson() => _$PricePointToJson(this);
}

@JsonSerializable(explicitToJson: true)
class MandiForecast {
  const MandiForecast({
    required this.crop,
    required this.mandi,
    required this.currentPrice,
    required this.forecastPrice,
    required this.netRealization,
    required this.advice,
    required this.history,
  });

  final String crop;
  final String mandi;
  final int currentPrice;
  final int forecastPrice;
  final int netRealization;
  final String advice;
  final List<PricePoint> history;

  factory MandiForecast.fromJson(Map<String, dynamic> json) =>
      _$MandiForecastFromJson(json);
  Map<String, dynamic> toJson() => _$MandiForecastToJson(this);
}

@JsonSerializable()
class SchemeMatch {
  const SchemeMatch({
    required this.id,
    required this.name,
    required this.benefit,
    required this.eligibility,
    required this.description,
    required this.sourceUrl,
  });

  final String id;
  final String name;
  final String benefit;
  final String eligibility;
  final String description;
  final String sourceUrl;

  factory SchemeMatch.fromJson(Map<String, dynamic> json) =>
      _$SchemeMatchFromJson(json);
  Map<String, dynamic> toJson() => _$SchemeMatchToJson(this);
}

@JsonSerializable()
class CropDiagnosis {
  const CropDiagnosis({
    required this.disease,
    required this.severity,
    required this.confidence,
    required this.treatments,
    this.imageQuality = 'Good',
    this.safetyWarning = '',
    this.requiresExpert = false,
  });

  final String disease;
  final String severity;
  final double confidence;
  final List<String> treatments;
  @JsonKey(defaultValue: 'Good')
  final String imageQuality;
  @JsonKey(defaultValue: '')
  final String safetyWarning;
  @JsonKey(defaultValue: false)
  final bool requiresExpert;

  factory CropDiagnosis.fromJson(Map<String, dynamic> json) =>
      _$CropDiagnosisFromJson(json);
  Map<String, dynamic> toJson() => _$CropDiagnosisToJson(this);
}

@JsonSerializable()
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.createdAt,
  });

  final String id;
  final String text;
  final bool isUser;
  final DateTime createdAt;

  factory ChatMessage.fromJson(Map<String, dynamic> json) =>
      _$ChatMessageFromJson(json);
  Map<String, dynamic> toJson() => _$ChatMessageToJson(this);
}

@JsonSerializable()
class LearningItem {
  const LearningItem({
    required this.id,
    required this.title,
    required this.summary,
    required this.durationMinutes,
    required this.type,
    required this.url,
  });

  final String id;
  final String title;
  final String summary;
  final int durationMinutes;
  final String type;
  final String url;

  factory LearningItem.fromJson(Map<String, dynamic> json) =>
      _$LearningItemFromJson(json);
  Map<String, dynamic> toJson() => _$LearningItemToJson(this);
}

@JsonSerializable()
class SourceCitation {
  const SourceCitation({
    required this.id,
    required this.title,
    required this.source,
    required this.publishedAt,
    this.url = '',
    this.isStale = false,
  });

  final String id;
  final String title;
  final String source;
  final DateTime publishedAt;
  @JsonKey(defaultValue: '')
  final String url;
  @JsonKey(defaultValue: false)
  final bool isStale;

  factory SourceCitation.fromJson(Map<String, dynamic> json) =>
      _$SourceCitationFromJson(json);
  Map<String, dynamic> toJson() => _$SourceCitationToJson(this);
}

@JsonSerializable()
class CopilotAction {
  const CopilotAction({
    required this.id,
    required this.type,
    required this.label,
    required this.target,
    this.payload = const <String, dynamic>{},
  });

  final String id;
  final String type;
  final String label;
  final String target;
  final Map<String, dynamic> payload;

  factory CopilotAction.fromJson(Map<String, dynamic> json) =>
      _$CopilotActionFromJson(json);
  Map<String, dynamic> toJson() => _$CopilotActionToJson(this);
}

@JsonSerializable()
class CopilotRequest {
  const CopilotRequest({
    required this.id,
    required this.text,
    required this.languageCode,
    required this.farmerId,
    required this.context,
  });

  final String id;
  final String text;
  final String languageCode;
  final String farmerId;
  final Map<String, dynamic> context;

  factory CopilotRequest.fromJson(Map<String, dynamic> json) =>
      _$CopilotRequestFromJson(json);
  Map<String, dynamic> toJson() => _$CopilotRequestToJson(this);
}

@JsonSerializable(explicitToJson: true)
class CopilotResponse {
  const CopilotResponse({
    required this.id,
    required this.text,
    required this.confidence,
    required this.sources,
    required this.actions,
    required this.suggestions,
    required this.createdAt,
    this.question = '',
    this.isOffline = false,
    this.isStale = false,
  });

  final String id;
  final String text;
  final double confidence;
  final List<SourceCitation> sources;
  final List<CopilotAction> actions;
  final List<String> suggestions;
  final DateTime createdAt;
  @JsonKey(defaultValue: '')
  final String question;
  @JsonKey(defaultValue: false)
  final bool isOffline;
  @JsonKey(defaultValue: false)
  final bool isStale;

  factory CopilotResponse.fromJson(Map<String, dynamic> json) =>
      _$CopilotResponseFromJson(json);
  Map<String, dynamic> toJson() => _$CopilotResponseToJson(this);
}

@JsonSerializable()
class AlertItem {
  const AlertItem({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.severity,
    required this.target,
    required this.createdAt,
    required this.source,
    this.isRead = false,
    this.isStale = false,
  });

  final String id;
  final String type;
  final String title;
  final String message;
  final String severity;
  final String target;
  final DateTime createdAt;
  final String source;
  @JsonKey(defaultValue: false)
  final bool isRead;
  @JsonKey(defaultValue: false)
  final bool isStale;

  factory AlertItem.fromJson(Map<String, dynamic> json) =>
      _$AlertItemFromJson(json);
  Map<String, dynamic> toJson() => _$AlertItemToJson(this);

  AlertItem copyWith({bool? isRead}) => AlertItem(
    id: id,
    type: type,
    title: title,
    message: message,
    severity: severity,
    target: target,
    createdAt: createdAt,
    source: source,
    isRead: isRead ?? this.isRead,
    isStale: isStale,
  );
}

@JsonSerializable()
class FarmTask {
  const FarmTask({
    required this.id,
    required this.title,
    required this.category,
    required this.dueAt,
    required this.status,
    required this.source,
    required this.updatedAt,
    this.notes = '',
  });

  final String id;
  final String title;
  final String category;
  final DateTime dueAt;
  final String status;
  final String source;
  final DateTime updatedAt;
  @JsonKey(defaultValue: '')
  final String notes;

  factory FarmTask.fromJson(Map<String, dynamic> json) =>
      _$FarmTaskFromJson(json);
  Map<String, dynamic> toJson() => _$FarmTaskToJson(this);

  FarmTask copyWith({String? status, DateTime? updatedAt}) => FarmTask(
    id: id,
    title: title,
    category: category,
    dueAt: dueAt,
    status: status ?? this.status,
    source: source,
    updatedAt: updatedAt ?? this.updatedAt,
    notes: notes,
  );
}

@JsonSerializable()
class SyncOperation {
  const SyncOperation({
    required this.id,
    required this.type,
    required this.payload,
    required this.createdAt,
    this.attempts = 0,
    this.status = 'queued',
  });

  final String id;
  final String type;
  final Map<String, dynamic> payload;
  final DateTime createdAt;
  @JsonKey(defaultValue: 0)
  final int attempts;
  @JsonKey(defaultValue: 'queued')
  final String status;

  factory SyncOperation.fromJson(Map<String, dynamic> json) =>
      _$SyncOperationFromJson(json);
  Map<String, dynamic> toJson() => _$SyncOperationToJson(this);
}

@JsonSerializable()
class ExpertNote {
  const ExpertNote({
    required this.id,
    required this.author,
    required this.text,
    required this.createdAt,
  });

  final String id;
  final String author;
  final String text;
  final DateTime createdAt;

  factory ExpertNote.fromJson(Map<String, dynamic> json) =>
      _$ExpertNoteFromJson(json);
  Map<String, dynamic> toJson() => _$ExpertNoteToJson(this);
}

@JsonSerializable(explicitToJson: true)
class ExpertCase {
  const ExpertCase({
    required this.id,
    required this.farmerId,
    required this.farmerName,
    required this.maskedPhone,
    required this.category,
    required this.crop,
    required this.district,
    required this.summary,
    required this.status,
    required this.preferredCallbackAt,
    required this.createdAt,
    required this.updatedAt,
    required this.notes,
  });

  final String id;
  final String farmerId;
  final String farmerName;
  final String maskedPhone;
  final String category;
  final String crop;
  final String district;
  final String summary;
  final String status;
  final DateTime preferredCallbackAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<ExpertNote> notes;

  factory ExpertCase.fromJson(Map<String, dynamic> json) =>
      _$ExpertCaseFromJson(json);
  Map<String, dynamic> toJson() => _$ExpertCaseToJson(this);
}

@JsonSerializable()
class AnswerFeedback {
  const AnswerFeedback({
    required this.id,
    required this.responseId,
    required this.isHelpful,
    required this.reason,
    required this.createdAt,
  });

  final String id;
  final String responseId;
  final bool isHelpful;
  final String reason;
  final DateTime createdAt;

  factory AnswerFeedback.fromJson(Map<String, dynamic> json) =>
      _$AnswerFeedbackFromJson(json);
  Map<String, dynamic> toJson() => _$AnswerFeedbackToJson(this);
}

@JsonSerializable()
class MarketQuote {
  const MarketQuote({
    required this.id,
    required this.crop,
    required this.mandi,
    required this.district,
    required this.modalPrice,
    required this.distanceKm,
    required this.transportCost,
    required this.netRealization,
    required this.source,
    required this.updatedAt,
  });

  final String id;
  final String crop;
  final String mandi;
  final String district;
  final int modalPrice;
  final double distanceKm;
  final int transportCost;
  final int netRealization;
  final String source;
  final DateTime updatedAt;

  factory MarketQuote.fromJson(Map<String, dynamic> json) =>
      _$MarketQuoteFromJson(json);
  Map<String, dynamic> toJson() => _$MarketQuoteToJson(this);
}

@JsonSerializable()
class WeatherAdvisory {
  const WeatherAdvisory({
    required this.id,
    required this.district,
    required this.summary,
    required this.severity,
    required this.validUntil,
    required this.source,
    required this.updatedAt,
  });

  final String id;
  final String district;
  final String summary;
  final String severity;
  final DateTime validUntil;
  final String source;
  final DateTime updatedAt;

  factory WeatherAdvisory.fromJson(Map<String, dynamic> json) =>
      _$WeatherAdvisoryFromJson(json);
  Map<String, dynamic> toJson() => _$WeatherAdvisoryToJson(this);
}

@JsonSerializable(explicitToJson: true)
class ContentSyncEnvelope {
  const ContentSyncEnvelope({
    required this.cursor,
    required this.alerts,
    required this.tasks,
    required this.marketQuotes,
    required this.weather,
  });

  final String cursor;
  final List<AlertItem> alerts;
  final List<FarmTask> tasks;
  final List<MarketQuote> marketQuotes;
  final List<WeatherAdvisory> weather;

  factory ContentSyncEnvelope.fromJson(Map<String, dynamic> json) =>
      _$ContentSyncEnvelopeFromJson(json);
  Map<String, dynamic> toJson() => _$ContentSyncEnvelopeToJson(this);
}
