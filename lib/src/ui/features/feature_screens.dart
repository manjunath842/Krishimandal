import 'dart:typed_data';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../domain/models/models.dart';
import '../../theme/app_theme.dart';
import '../../view_models/assistant_view_model.dart';
import '../../view_models/diagnosis_view_model.dart';
import '../../view_models/home_view_model.dart';
import '../../view_models/pilot_view_model.dart';
import '../../view_models/session_view_model.dart';
import '../core/ui_helpers.dart';

class FarmScreen extends StatelessWidget {
  const FarmScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.farm),
        actions: [
          IconButton(
            tooltip: context.l10n.diagnoseCrop,
            onPressed: () => context.push('/diagnosis'),
            icon: const Icon(Icons.camera_alt_outlined),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: HomeDataGate(
          builder: (context, model) {
            final farm = model.farm!;
            return ContentWidth(
              maxWidth: 850,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final details = Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                farm.crop,
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 6),
                              Text('${farm.village} • ${farm.areaAcres} acres'),
                              const SizedBox(height: 10),
                              Chip(
                                avatar: const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 18,
                                ),
                                label: Text(
                                  context.l10n.harvestIn(farm.harvestDays),
                                ),
                              ),
                            ],
                          );
                          if (constraints.maxWidth < 430) {
                            return Column(
                              children: [
                                details,
                                const SizedBox(height: 20),
                                HealthRing(score: farm.health.overall),
                              ],
                            );
                          }
                          return Row(
                            children: [
                              Expanded(child: details),
                              HealthRing(score: farm.health.overall),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SectionHeader(title: context.l10n.farmHealth),
                  const SizedBox(height: 10),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        children: [
                          _HealthRow(
                            label: context.l10n.soil,
                            score: farm.health.soil,
                          ),
                          _HealthRow(
                            label: context.l10n.season,
                            score: farm.health.season,
                          ),
                          _HealthRow(
                            label: context.l10n.growth,
                            score: farm.health.growth,
                          ),
                          _HealthRow(
                            label: context.l10n.weather,
                            score: farm.health.weather,
                            isLast: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SectionHeader(title: context.l10n.satelliteView),
                  const SizedBox(height: 10),
                  const NdviMap(height: 230),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      _Legend(
                        color: const Color(0xFF2D7B45),
                        label: context.l10n.healthy,
                      ),
                      _Legend(
                        color: const Color(0xFFE5B740),
                        label: context.l10n.needsAttention,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SectionHeader(title: context.l10n.alerts),
                  const SizedBox(height: 10),
                  for (final alert in farm.alerts) ...[
                    Card(
                      child: ListTile(
                        minTileHeight: 78,
                        leading: Icon(
                          alert.severity == 'warning'
                              ? Icons.warning_amber_rounded
                              : Icons.water_drop_outlined,
                          color: alert.severity == 'warning'
                              ? AppTheme.warning
                              : Colors.blue,
                        ),
                        title: Text(alert.title),
                        subtitle: Text(alert.message),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _HealthRow extends StatelessWidget {
  const _HealthRow({
    required this.label,
    required this.score,
    this.isLast = false,
  });

  final String label;
  final int score;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 18),
      child: Row(
        children: [
          SizedBox(width: 82, child: Text(label)),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: score / 25,
                minHeight: 10,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '$score/25',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 7),
        Text(label),
      ],
    );
  }
}

class MarketScreen extends StatelessWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.market)),
      body: SafeArea(
        top: false,
        bottom: false,
        child: HomeDataGate(
          builder: (context, model) {
            final market = model.market!;
            final quotes = context.watch<PilotViewModel>().marketQuotes;
            return ContentWidth(
              maxWidth: 850,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
                children: [
                  Card(
                    color: const Color(0xFF2D4335),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${market.crop} • ${market.mandi}',
                            style: const TextStyle(color: Colors.white70),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '₹${market.currentPrice} / quintal',
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '+₹${market.forecastPrice - market.currentPrice} expected in 7 days',
                            style: const TextStyle(color: Color(0xFFBCE5C7)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (quotes.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    SectionHeader(title: context.l10n.netAfterTransport),
                    const SizedBox(height: 10),
                    for (final quote in quotes)
                      Card(
                        child: ListTile(
                          leading: const CircleAvatar(
                            child: Icon(Icons.storefront_outlined),
                          ),
                          title: Text('${quote.mandi} • ₹${quote.modalPrice}'),
                          subtitle: Text(
                            '${quote.distanceKm.round()} km • '
                            '${context.l10n.transport}: ₹${quote.transportCost}\n'
                            '${quote.source}',
                          ),
                          trailing: Text(
                            '₹${quote.netRealization}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          isThreeLine: true,
                        ),
                      ),
                  ],
                  const SizedBox(height: 18),
                  SectionHeader(title: context.l10n.priceForecast),
                  const SizedBox(height: 10),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 24, 22, 12),
                      child: SizedBox(
                        height: 245,
                        child: LineChart(_chartData(context, market)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cards = [
                        MetricCard(
                          icon: Icons.payments_outlined,
                          label: context.l10n.currentPrice,
                          value: '₹${market.currentPrice}',
                        ),
                        MetricCard(
                          icon: Icons.trending_up_rounded,
                          label: context.l10n.forecast7d,
                          value: '₹${market.forecastPrice}',
                        ),
                        MetricCard(
                          icon: Icons.account_balance_wallet_outlined,
                          label: context.l10n.netRealization,
                          value: '₹${market.netRealization}',
                          accent: AppTheme.earth,
                        ),
                      ];
                      if (constraints.maxWidth >= 680) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (var i = 0; i < cards.length; i++) ...[
                              Expanded(child: cards[i]),
                              if (i < cards.length - 1)
                                const SizedBox(width: 12),
                            ],
                          ],
                        );
                      }
                      return Column(
                        children: [
                          for (final card in cards) ...[
                            SizedBox(width: double.infinity, child: card),
                            const SizedBox(height: 10),
                          ],
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  SectionHeader(title: context.l10n.sellAdvice),
                  const SizedBox(height: 10),
                  Card(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.inventory_2_outlined,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 14),
                          Expanded(child: Text(market.advice)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  LineChartData _chartData(BuildContext context, MandiForecast market) {
    final minPrice =
        market.history
            .map((point) => point.price)
            .reduce((a, b) => a < b ? a : b) -
        30;
    final maxPrice =
        market.history
            .map((point) => point.price)
            .reduce((a, b) => a > b ? a : b) +
        50;
    return LineChartData(
      minY: minPrice.toDouble(),
      maxY: maxPrice.toDouble(),
      gridData: FlGridData(
        drawVerticalLine: false,
        getDrawingHorizontalLine: (_) => FlLine(
          color: Theme.of(context).colorScheme.outlineVariant,
          strokeWidth: 1,
        ),
      ),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 48,
            getTitlesWidget: (value, meta) => Text(
              '₹${value.toInt()}',
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: 1,
            getTitlesWidget: (value, meta) {
              final index = value.toInt();
              if (index < 0 || index >= market.history.length) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  market.history[index].label.substring(0, 3),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              );
            },
          ),
        ),
      ),
      lineBarsData: [
        LineChartBarData(
          spots: [
            for (var i = 0; i < market.history.length; i++)
              FlSpot(i.toDouble(), market.history[i].price.toDouble()),
          ],
          isCurved: true,
          color: Theme.of(context).colorScheme.primary,
          barWidth: 4,
          dotData: const FlDotData(show: true),
          belowBarData: BarAreaData(
            show: true,
            color: Theme.of(context).colorScheme.primary.withAlpha(24),
          ),
        ),
      ],
    );
  }
}

class SchemesScreen extends StatefulWidget {
  const SchemesScreen({super.key});

  @override
  State<SchemesScreen> createState() => _SchemesScreenState();
}

class _SchemesScreenState extends State<SchemesScreen> {
  final picker = ImagePicker();
  Uint8List? document;
  final applying = <String>{};
  final applied = <String, String>{};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.schemes)),
      body: SafeArea(
        top: false,
        bottom: false,
        child: HomeDataGate(
          builder: (context, model) {
            return ContentWidth(
              maxWidth: 850,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
                children: [
                  Card(
                    color: Theme.of(context).colorScheme.secondaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.verified_user_outlined),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              '${model.schemes.length} ${context.l10n.matchedSchemes.toLowerCase()} '
                              'based on your farm profile.',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: _selectDocument,
                    icon: const Icon(Icons.document_scanner_outlined),
                    label: Text(
                      document == null
                          ? context.l10n.selectDocument
                          : context.l10n.documentReady,
                    ),
                  ),
                  const SizedBox(height: 18),
                  for (final scheme in model.schemes) ...[
                    _SchemeCard(
                      scheme: scheme,
                      applying: applying.contains(scheme.id),
                      applicationId: applied[scheme.id],
                      onApply: () => _apply(model, scheme),
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _selectDocument() async {
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1800,
    );
    if (file != null) {
      final bytes = await file.readAsBytes();
      if (mounted) setState(() => document = bytes);
    }
  }

  Future<void> _apply(HomeViewModel model, SchemeMatch scheme) async {
    setState(() => applying.add(scheme.id));
    try {
      final id = await model.applyForScheme(scheme.id, document);
      if (mounted) setState(() => applied[scheme.id] = id);
    } finally {
      if (mounted) setState(() => applying.remove(scheme.id));
    }
  }
}

class _SchemeCard extends StatelessWidget {
  const _SchemeCard({
    required this.scheme,
    required this.applying,
    required this.applicationId,
    required this.onApply,
  });

  final SchemeMatch scheme;
  final bool applying;
  final String? applicationId;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.primaryContainer,
                  child: Icon(
                    Icons.account_balance_rounded,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    scheme.name,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(scheme.description),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(
                  avatar: const Icon(Icons.check_circle_outline, size: 18),
                  label: Text(
                    '${context.l10n.eligibility}: ${scheme.eligibility}',
                  ),
                ),
                Chip(
                  avatar: const Icon(Icons.currency_rupee_rounded, size: 18),
                  label: Text(scheme.benefit),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (applicationId != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('${context.l10n.applied}: $applicationId'),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => launchUrl(
                        Uri.parse(scheme.sourceUrl),
                        mode: LaunchMode.externalApplication,
                      ),
                      child: Text(context.l10n.source),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: applying ? null : onApply,
                      child: applying
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(context.l10n.apply),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class DiagnosisScreen extends StatelessWidget {
  const DiagnosisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.diagnosisTitle)),
      body: SafeArea(
        top: false,
        child: Consumer<DiagnosisViewModel>(
          builder: (context, model, _) {
            return ContentWidth(
              maxWidth: 720,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
                children: [
                  if (model.imageBytes == null)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 42,
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.eco_outlined,
                              size: 74,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              context.l10n.diagnosisTitle,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Use a clear, close photo of an affected leaf in daylight.',
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.memory(
                        model.imageBytes!,
                        height: 260,
                        fit: BoxFit.cover,
                      ),
                    ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: model.analyzing
                              ? null
                              : () => model.pickAndAnalyze(ImageSource.camera),
                          icon: const Icon(Icons.camera_alt_rounded),
                          label: Text(context.l10n.camera),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: model.analyzing
                              ? null
                              : () => model.pickAndAnalyze(ImageSource.gallery),
                          icon: const Icon(Icons.photo_library_outlined),
                          label: Text(context.l10n.gallery),
                        ),
                      ),
                    ],
                  ),
                  if (model.analyzing) ...[
                    const SizedBox(height: 24),
                    const LinearProgressIndicator(),
                    const SizedBox(height: 10),
                    Text(context.l10n.analyzing, textAlign: TextAlign.center),
                  ],
                  if (model.error != null) ...[
                    const SizedBox(height: 18),
                    MessagePanel(
                      icon: Icons.error_outline_rounded,
                      message: context.l10n.somethingWentWrong,
                    ),
                  ],
                  if (model.result != null) ...[
                    const SizedBox(height: 20),
                    _DiagnosisResult(result: model.result!),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DiagnosisResult extends StatelessWidget {
  const _DiagnosisResult({required this.result});

  final CropDiagnosis result;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppTheme.warning.withAlpha(35),
                  child: const Icon(
                    Icons.bug_report_outlined,
                    color: AppTheme.earth,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    result.disease,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(
                  label: Text('${context.l10n.severity}: ${result.severity}'),
                ),
                Chip(
                  label: Text(
                    '${context.l10n.confidence}: ${(result.confidence * 100).round()}%',
                  ),
                ),
                Chip(label: Text('Quality: ${result.imageQuality}')),
              ],
            ),
            if (result.safetyWarning.isNotEmpty) ...[
              const SizedBox(height: 14),
              Card(
                color: Theme.of(context).colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.health_and_safety_outlined),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${context.l10n.safetyWarning}: '
                          '${result.safetyWarning}',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Text(
              context.l10n.treatment,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            for (var i = 0; i < result.treatments.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 11,
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.primaryContainer,
                      child: Text(
                        '${i + 1}',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(result.treatments[i])),
                  ],
                ),
              ),
            if (result.requiresExpert) ...[
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => context.push('/expert-case'),
                icon: const Icon(Icons.support_agent_rounded),
                label: Text(context.l10n.requestExpert),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final controller = TextEditingController();
  final scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<AssistantViewModel>().load(),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<AssistantViewModel>();
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: Text(context.l10n.assistant),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(child: ModeBadge()),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: model.messages.isEmpty
                  ? MessagePanel(
                      icon: Icons.record_voice_over_outlined,
                      message: context.l10n.assistantHint,
                    )
                  : ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      itemCount: model.messages.length,
                      itemBuilder: (context, index) =>
                          _MessageBubble(message: model.messages[index]),
                    ),
            ),
            if (model.sending) const LinearProgressIndicator(minHeight: 2),
            Material(
              color: Colors.white,
              elevation: 8,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: controller,
                        minLines: 1,
                        maxLines: 4,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _send(model),
                        decoration: InputDecoration(
                          hintText: context.l10n.assistantHint,
                          prefixIcon: const Icon(Icons.agriculture_outlined),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      tooltip: context.l10n.send,
                      onPressed: model.sending ? null : () => _send(model),
                      icon: const Icon(Icons.send_rounded),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _send(AssistantViewModel model) async {
    final text = controller.text;
    if (text.trim().isEmpty) return;
    controller.clear();
    await model.send(
      text,
      context.read<SessionViewModel>().locale.languageCode,
    );
    if (scrollController.hasClients) {
      await scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: message.isUser ? colors.primary : Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(message.isUser ? 18 : 4),
              bottomRight: Radius.circular(message.isUser ? 4 : 18),
            ),
            border: message.isUser
                ? null
                : Border.all(color: colors.outlineVariant),
          ),
          child: Text(
            message.text,
            style: TextStyle(
              color: message.isUser ? colors.onPrimary : colors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class LearningScreen extends StatelessWidget {
  const LearningScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.learning)),
      body: SafeArea(
        top: false,
        child: HomeDataGate(
          builder: (context, model) {
            return ContentWidth(
              maxWidth: 850,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
                itemCount: model.learning.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final item = model.learning[index];
                  return Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => launchUrl(
                        Uri.parse(item.url),
                        mode: LaunchMode.externalApplication,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 66,
                              height: 66,
                              decoration: BoxDecoration(
                                color: Theme.of(
                                  context,
                                ).colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                item.type.toLowerCase().contains('audio')
                                    ? Icons.headphones_rounded
                                    : Icons.menu_book_rounded,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(item.summary),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 8,
                                    children: [
                                      Chip(label: Text(item.type)),
                                      if (item.type.toLowerCase().contains(
                                        'offline',
                                      ))
                                        Chip(
                                          avatar: const Icon(
                                            Icons.download_done_rounded,
                                            size: 18,
                                          ),
                                          label: Text(
                                            context.l10n.offlineAvailable,
                                          ),
                                        ),
                                      Chip(
                                        label: Text(
                                          context.l10n.minutes(
                                            item.durationMinutes,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.open_in_new_rounded, size: 20),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController nameController;
  late final TextEditingController districtController;
  late final TextEditingController sizeController;
  late String crop;

  @override
  void initState() {
    super.initState();
    final profile = context.read<SessionViewModel>().profile;
    nameController = TextEditingController(text: profile?.name ?? '');
    districtController = TextEditingController(text: profile?.district ?? '');
    sizeController = TextEditingController(
      text: profile?.farmSizeAcres.toString() ?? '',
    );
    crop = profile?.primaryCrop ?? 'Tomato';
  }

  @override
  void dispose() {
    nameController.dispose();
    districtController.dispose();
    sizeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionViewModel>();
    final profile = session.profile;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.profile)),
      body: SafeArea(
        top: false,
        child: ContentWidth(
          maxWidth: 650,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
            children: [
              Center(
                child: CircleAvatar(
                  radius: 44,
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.primaryContainer,
                  child: Text(
                    (profile?.name.isNotEmpty ?? false)
                        ? profile!.name.substring(0, 1).toUpperCase()
                        : 'K',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: context.l10n.fullName,
                  prefixIcon: const Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: districtController,
                decoration: InputDecoration(
                  labelText: context.l10n.district,
                  prefixIcon: const Icon(Icons.location_on_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: sizeController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: context.l10n.farmSize,
                  prefixIcon: const Icon(Icons.straighten_rounded),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: crop,
                decoration: InputDecoration(
                  labelText: context.l10n.primaryCrop,
                  prefixIcon: const Icon(Icons.grass_rounded),
                ),
                items: const ['Ragi', 'Paddy', 'Maize', 'Tomato', 'Sugarcane']
                    .map(
                      (value) =>
                          DropdownMenuItem(value: value, child: Text(value)),
                    )
                    .toList(),
                onChanged: (value) => crop = value ?? crop,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: session.locale.languageCode,
                decoration: InputDecoration(
                  labelText: context.l10n.changeLanguage,
                  prefixIcon: const Icon(Icons.translate_rounded),
                ),
                items: const [
                  DropdownMenuItem(value: 'kn', child: Text('ಕನ್ನಡ')),
                  DropdownMenuItem(value: 'en', child: Text('English')),
                  DropdownMenuItem(value: 'hi', child: Text('हिन्दी')),
                ],
                onChanged: (value) {
                  if (value != null) session.setLocale(Locale(value));
                },
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: session.busy || profile == null
                    ? null
                    : () async {
                        await session.updateProfile(
                          profile.copyWith(
                            name: nameController.text.trim(),
                            district: districtController.text.trim(),
                            farmSizeAcres:
                                double.tryParse(sizeController.text) ??
                                profile.farmSizeAcres,
                            primaryCrop: crop,
                            languageCode: session.locale.languageCode,
                          ),
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(context.l10n.saved)),
                          );
                        }
                      },
                icon: const Icon(Icons.save_outlined),
                label: Text(context.l10n.save),
              ),
              const SizedBox(height: 20),
              SectionHeader(title: context.l10n.settings),
              const SizedBox(height: 10),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      minTileHeight: 64,
                      leading: const Icon(Icons.phone_in_talk_outlined),
                      title: Text(context.l10n.callUs),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => launchUrl(Uri.parse('tel:1800123456')),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      minTileHeight: 64,
                      leading: const Icon(Icons.chat_outlined),
                      title: Text(context.l10n.whatsapp),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => launchUrl(
                        Uri.parse(
                          'https://wa.me/919876543210?text=Namaste%20KrishiMandal',
                        ),
                        mode: LaunchMode.externalApplication,
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      minTileHeight: 64,
                      leading: Icon(
                        Icons.logout_rounded,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      title: Text(context.l10n.logout),
                      onTap: () async {
                        await session.logout();
                        if (context.mounted) context.go('/login');
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
