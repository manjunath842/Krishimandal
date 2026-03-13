import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../theme/app_theme.dart';
import '../../view_models/home_view_model.dart';
import '../core/ui_helpers.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    final model = context.read<HomeViewModel>();
    if (model.profile == null && !model.loading) {
      WidgetsBinding.instance.addPostFrameCallback((_) => model.load());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.spa_rounded),
            SizedBox(width: 8),
            Flexible(child: Text('KrishiMandal')),
          ],
        ),
        actions: [
          IconButton(
            tooltip: context.l10n.assistant,
            onPressed: () => context.push('/assistant'),
            icon: const Icon(Icons.mic_rounded),
          ),
          IconButton(
            tooltip: context.l10n.profile,
            onPressed: () => context.push('/profile'),
            icon: const Icon(Icons.account_circle_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: HomeDataGate(
          builder: (context, model) {
            final profile = model.profile!;
            final farm = model.farm!;
            final market = model.market!;
            return RefreshIndicator(
              onRefresh: model.load,
              child: ContentWidth(
                maxWidth: 900,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.l10n.greeting(profile.name),
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 4),
                              Text('${farm.village} • ${farm.crop}'),
                            ],
                          ),
                        ),
                        const ModeBadge(),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Card(
                      color: Theme.of(context).colorScheme.primary,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final compact = constraints.maxWidth < 470;
                            final details = Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.l10n.farmHealth,
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  context.l10n.harvestIn(farm.harvestDays),
                                  style: const TextStyle(color: Colors.white70),
                                ),
                                const SizedBox(height: 18),
                                FilledButton.tonalIcon(
                                  onPressed: () => context.go('/farm'),
                                  icon: const Icon(Icons.arrow_forward_rounded),
                                  label: Text(context.l10n.viewDetails),
                                ),
                              ],
                            );
                            final ring = HealthRing(
                              score: farm.health.overall,
                              size: 108,
                              foregroundColor: Colors.white,
                              trackColor: Colors.white24,
                            );
                            if (compact) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  details,
                                  const SizedBox(height: 22),
                                  Center(
                                    child: Theme(
                                      data: Theme.of(context).copyWith(
                                        colorScheme: Theme.of(context)
                                            .colorScheme
                                            .copyWith(
                                              primary: Colors.white,
                                              primaryContainer: Colors.white24,
                                            ),
                                      ),
                                      child: ring,
                                    ),
                                  ),
                                ],
                              );
                            }
                            return Row(
                              children: [
                                Expanded(child: details),
                                const SizedBox(width: 16),
                                Theme(
                                  data: Theme.of(context).copyWith(
                                    colorScheme: Theme.of(context).colorScheme
                                        .copyWith(
                                          primary: Colors.white,
                                          primaryContainer: Colors.white24,
                                        ),
                                  ),
                                  child: ring,
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = constraints.maxWidth >= 700 ? 4 : 2;
                        return GridView.count(
                          crossAxisCount: columns,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: columns == 4 ? 1.15 : 1.05,
                          children: [
                            MetricCard(
                              icon: Icons.cloud_outlined,
                              label: context.l10n.weather,
                              value: '${farm.weather.temperatureC}°C',
                            ),
                            MetricCard(
                              icon: Icons.currency_rupee_rounded,
                              label: context.l10n.mandiPrice,
                              value: '₹${market.currentPrice}',
                              accent: AppTheme.earth,
                            ),
                            MetricCard(
                              icon: Icons.account_balance_outlined,
                              label: context.l10n.matchedSchemes,
                              value: '${model.schemes.length}',
                            ),
                            MetricCard(
                              icon: Icons.water_drop_outlined,
                              label: '${context.l10n.weather} • rain',
                              value: '${farm.weather.rainChance}%',
                              accent: Colors.blue,
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 22),
                    SectionHeader(
                      title: context.l10n.alerts,
                      action: context.l10n.viewDetails,
                      onAction: () => context.go('/farm'),
                    ),
                    const SizedBox(height: 10),
                    for (final alert in farm.alerts) ...[
                      Card(
                        child: ListTile(
                          minTileHeight: 72,
                          leading: CircleAvatar(
                            backgroundColor: alert.severity == 'warning'
                                ? AppTheme.warning.withAlpha(35)
                                : Theme.of(
                                    context,
                                  ).colorScheme.primaryContainer,
                            child: Icon(
                              alert.severity == 'warning'
                                  ? Icons.warning_amber_rounded
                                  : Icons.info_outline_rounded,
                              color: alert.severity == 'warning'
                                  ? AppTheme.earth
                                  : Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          title: Text(alert.title),
                          subtitle: Text(alert.message),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    const SizedBox(height: 12),
                    SectionHeader(title: context.l10n.satelliteView),
                    const SizedBox(height: 10),
                    const NdviMap(),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () => context.push('/diagnosis'),
                            icon: const Icon(Icons.camera_alt_outlined),
                            label: Text(context.l10n.diagnoseCrop),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => context.push('/learning'),
                            icon: const Icon(Icons.school_outlined),
                            label: Text(context.l10n.learning),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
