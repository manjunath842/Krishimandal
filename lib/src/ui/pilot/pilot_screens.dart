import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../domain/models/models.dart';
import '../../theme/app_theme.dart';
import '../../view_models/home_view_model.dart';
import '../../view_models/pilot_view_model.dart';
import '../../view_models/session_view_model.dart';
import '../core/ui_helpers.dart';

class PilotHomeScreen extends StatefulWidget {
  const PilotHomeScreen({super.key});

  @override
  State<PilotHomeScreen> createState() => _PilotHomeScreenState();
}

class _PilotHomeScreenState extends State<PilotHomeScreen> {
  final questionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final home = context.read<HomeViewModel>();
      if (home.profile == null && !home.loading) home.load();
      context.read<PilotViewModel>().initialize();
    });
  }

  @override
  void dispose() {
    questionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pilot = context.watch<PilotViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.copilot),
        actions: <Widget>[
          _ConnectionBadge(pilot: pilot),
          IconButton(
            tooltip: context.l10n.alertInbox,
            onPressed: () => context.push('/alerts'),
            icon: Badge(
              isLabelVisible: pilot.alerts.any((item) => !item.isRead),
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
          IconButton(
            tooltip: context.l10n.profile,
            onPressed: () => context.push('/profile'),
            icon: const Icon(Icons.account_circle_outlined),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: HomeDataGate(
          builder: (context, home) {
            final profile = home.profile!;
            final farm = home.farm!;
            return RefreshIndicator(
              onRefresh: () async {
                await Future.wait<void>(<Future<void>>[
                  home.load(),
                  pilot.refresh(),
                ]);
              },
              child: ContentWidth(
                maxWidth: 900,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                context.l10n.greeting(profile.name),
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${profile.district} • ${profile.primaryCrop} • ${profile.farmSizeAcres} acres',
                              ),
                            ],
                          ),
                        ),
                        const ModeBadge(),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _VoiceCard(
                      pilot: pilot,
                      controller: questionController,
                      onSubmit: (text) => _ask(context, text, profile, farm),
                    ),
                    if (pilot.voiceMessage != null) ...<Widget>[
                      const SizedBox(height: 10),
                      _VoiceFallback(message: pilot.voiceMessage!),
                    ],
                    const SizedBox(height: 20),
                    Text(
                      context.l10n.suggestedQuestions,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _suggestions(context)
                          .map(
                            (question) => ActionChip(
                              avatar: const Icon(
                                Icons.auto_awesome_outlined,
                                size: 18,
                              ),
                              label: Text(question),
                              onPressed: () =>
                                  _ask(context, question, profile, farm),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 22),
                    _FarmSnapshot(home: home, pilot: pilot),
                    const SizedBox(height: 22),
                    SectionHeader(
                      title: context.l10n.alerts,
                      action: context.l10n.viewDetails,
                      onAction: () => context.push('/alerts'),
                    ),
                    const SizedBox(height: 10),
                    for (final alert in pilot.alerts.take(2))
                      _AlertTile(
                        alert: alert,
                        onTap: () {
                          pilot.markAlertRead(alert);
                          context.push(alert.target);
                        },
                      ),
                    const SizedBox(height: 18),
                    SectionHeader(
                      title: context.l10n.recentConversations,
                      action: context.l10n.viewDetails,
                      onAction: () => context.push('/copilot'),
                    ),
                    const SizedBox(height: 10),
                    if (pilot.conversations.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Text(context.l10n.assistantHint),
                        ),
                      )
                    else
                      for (final response in pilot.conversations.take(2))
                        CopilotResponseCard(response: response, compact: true),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _ask(
    BuildContext context,
    String text,
    FarmerProfile profile,
    FarmSummary farm,
  ) async {
    questionController.clear();
    await context.read<PilotViewModel>().ask(
      text: text,
      profile: profile,
      farm: farm,
      languageCode: Localizations.localeOf(context).languageCode,
    );
    if (context.mounted) context.push('/copilot');
  }

  List<String> _suggestions(BuildContext context) {
    return switch (Localizations.localeOf(context).languageCode) {
      'kn' => <String>[
        'ಇಂದು ಮಳೆ ಬರುತ್ತದೆಯೇ?',
        'ಟೊಮೇಟೊಗೆ ಉತ್ತಮ ಮಂಡಿ ಯಾವುದು?',
        'ಇಂದು ಜಮೀನಿನಲ್ಲಿ ಏನು ಮಾಡಬೇಕು?',
      ],
      'hi' => <String>[
        'क्या आज बारिश होगी?',
        'टमाटर के लिए सबसे अच्छी मंडी कौन सी है?',
        'आज खेत में क्या करना है?',
      ],
      _ => <String>[
        'Will it rain today?',
        'Which mandi is best for tomato?',
        'What should I do on the farm today?',
      ],
    };
  }
}

class _VoiceCard extends StatelessWidget {
  const _VoiceCard({
    required this.pilot,
    required this.controller,
    required this.onSubmit,
  });

  final PilotViewModel pilot;
  final TextEditingController controller;
  final ValueChanged<String> onSubmit;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer.withAlpha(115),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: <Widget>[
            Semantics(
              button: true,
              label: context.l10n.holdToTalk,
              child: GestureDetector(
                onLongPressStart: (_) => pilot.startRecording(),
                onLongPressEnd: (_) async {
                  final transcript = await pilot.stopRecording(
                    Localizations.localeOf(context).languageCode,
                  );
                  if (transcript != null && transcript.isNotEmpty) {
                    controller.text = transcript;
                  }
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 124,
                  height: 124,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: pilot.recording
                        ? Theme.of(context).colorScheme.error
                        : Theme.of(context).colorScheme.primary,
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Theme.of(
                          context,
                        ).colorScheme.primary.withAlpha(55),
                        blurRadius: pilot.recording ? 30 : 14,
                        spreadRadius: pilot.recording ? 10 : 2,
                      ),
                    ],
                  ),
                  child: pilot.transcribing
                      ? const Padding(
                          padding: EdgeInsets.all(42),
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 3,
                          ),
                        )
                      : Icon(
                          pilot.recording
                              ? Icons.graphic_eq_rounded
                              : Icons.mic_rounded,
                          size: 54,
                          color: Colors.white,
                        ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              pilot.recording
                  ? context.l10n.releaseToSend
                  : context.l10n.holdToTalk,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: controller,
              minLines: 1,
              maxLines: 4,
              textInputAction: TextInputAction.send,
              onSubmitted: onSubmit,
              decoration: InputDecoration(
                hintText: context.l10n.typeQuestion,
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
                suffixIcon: IconButton(
                  tooltip: context.l10n.send,
                  onPressed: pilot.sending
                      ? null
                      : () => onSubmit(controller.text),
                  icon: pilot.sending
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send_rounded),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VoiceFallback extends StatelessWidget {
  const _VoiceFallback({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final text = switch (message) {
      'permission' => context.l10n.permissionDenied,
      'offline' => context.l10n.queued,
      _ => context.l10n.voiceFailed,
    };
    return MaterialBanner(
      content: Text(text),
      leading: const Icon(Icons.keyboard_alt_outlined),
      actions: const <Widget>[SizedBox.shrink()],
    );
  }
}

class _FarmSnapshot extends StatelessWidget {
  const _FarmSnapshot({required this.home, required this.pilot});

  final HomeViewModel home;
  final PilotViewModel pilot;

  @override
  Widget build(BuildContext context) {
    final farm = home.farm!;
    final market = home.market!;
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 680 ? 4 : 2;
        return GridView.count(
          crossAxisCount: columns,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: columns == 4 ? 1.25 : 1.1,
          children: <Widget>[
            MetricCard(
              icon: Icons.health_and_safety_outlined,
              label: context.l10n.farmHealth,
              value: '${farm.health.overall}/100',
            ),
            MetricCard(
              icon: Icons.thunderstorm_outlined,
              label: context.l10n.weather,
              value: '${farm.weather.rainChance}%',
              accent: Colors.blue,
            ),
            MetricCard(
              icon: Icons.currency_rupee_rounded,
              label: context.l10n.netAfterTransport,
              value: '₹${market.netRealization}',
              accent: AppTheme.earth,
            ),
            MetricCard(
              icon: Icons.task_alt_rounded,
              label: context.l10n.tasks,
              value:
                  '${pilot.tasks.where((item) => item.status != 'completed').length}',
            ),
          ],
        );
      },
    );
  }
}

class CopilotConversationScreen extends StatefulWidget {
  const CopilotConversationScreen({super.key});

  @override
  State<CopilotConversationScreen> createState() =>
      _CopilotConversationScreenState();
}

class _CopilotConversationScreenState extends State<CopilotConversationScreen> {
  final controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pilot = context.watch<PilotViewModel>();
    final home = context.watch<HomeViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.copilot),
        actions: <Widget>[
          _ConnectionBadge(pilot: pilot),
          IconButton(
            tooltip: context.l10n.expertSupport,
            onPressed: () => context.push('/expert-case'),
            icon: const Icon(Icons.support_agent_rounded),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: <Widget>[
            Expanded(
              child: pilot.conversations.isEmpty
                  ? Center(child: Text(context.l10n.assistantHint))
                  : ListView.separated(
                      reverse: true,
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
                      itemCount: pilot.conversations.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) => CopilotResponseCard(
                        response: pilot.conversations[index],
                      ),
                    ),
            ),
            Material(
              elevation: 8,
              color: Theme.of(context).colorScheme.surface,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  12,
                  16,
                  12 + MediaQuery.viewInsetsOf(context).bottom,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Expanded(
                      child: TextField(
                        controller: controller,
                        minLines: 1,
                        maxLines: 4,
                        decoration: InputDecoration(
                          hintText: context.l10n.typeQuestion,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      tooltip: context.l10n.send,
                      onPressed: pilot.sending || home.profile == null
                          ? null
                          : () async {
                              final text = controller.text;
                              controller.clear();
                              await pilot.ask(
                                text: text,
                                profile: home.profile!,
                                farm: home.farm!,
                                languageCode: Localizations.localeOf(
                                  context,
                                ).languageCode,
                              );
                            },
                      icon: pilot.sending
                          ? const SizedBox.square(
                              dimension: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.send_rounded),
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
}

class CopilotResponseCard extends StatelessWidget {
  const CopilotResponseCard({
    super.key,
    required this.response,
    this.compact = false,
  });

  final CopilotResponse response;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final pilot = context.read<PilotViewModel>();
    final profile = context.read<SessionViewModel>().profile;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (response.question.isNotEmpty) ...<Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Icon(Icons.person_outline_rounded, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      response.question,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),
            ],
            Text(response.text),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Chip(
                  avatar: Icon(
                    response.confidence >= 0.75
                        ? Icons.verified_outlined
                        : Icons.warning_amber_rounded,
                    size: 18,
                  ),
                  label: Text(
                    '${context.l10n.confidence}: ${(response.confidence * 100).round()}%',
                  ),
                ),
                if (response.isOffline)
                  Chip(
                    avatar: const Icon(Icons.cloud_off_rounded, size: 18),
                    label: Text(context.l10n.queued),
                  ),
                if (response.isStale)
                  Chip(
                    avatar: const Icon(Icons.history_rounded, size: 18),
                    label: Text(context.l10n.staleData),
                  ),
              ],
            ),
            if (!compact && response.sources.isNotEmpty) ...<Widget>[
              const SizedBox(height: 10),
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: EdgeInsets.zero,
                leading: const Icon(Icons.fact_check_outlined),
                title: Text(context.l10n.sourcesAndTime),
                children: response.sources
                    .map(
                      (source) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        title: Text(source.source),
                        subtitle: Text(
                          '${source.title}\n${DateFormat.yMMMd().add_jm().format(source.publishedAt.toLocal())}',
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
            if (!compact && response.actions.isNotEmpty) ...<Widget>[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: response.actions
                    .map(
                      (action) => FilledButton.tonalIcon(
                        onPressed: () async {
                          if (action.type == 'create_task') {
                            await pilot.createTaskFromAction(
                              action,
                              Localizations.localeOf(context).languageCode,
                            );
                            if (context.mounted) context.push('/tasks');
                          } else if (action.type == 'expert' &&
                              profile != null) {
                            await pilot.requestExpert(
                              profile: profile,
                              summary: response.text,
                              category: 'copilot_low_confidence',
                            );
                            if (context.mounted) context.push('/expert-case');
                          } else if (context.mounted) {
                            context.push(action.target);
                          }
                        },
                        icon: Icon(_actionIcon(action.type)),
                        label: Text(action.label),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Text(
                    context.l10n.helpful,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  IconButton(
                    tooltip: 'Yes',
                    onPressed: () => pilot.submitFeedback(response, true),
                    icon: const Icon(Icons.thumb_up_alt_outlined),
                  ),
                  IconButton(
                    tooltip: 'No',
                    onPressed: () => _negativeFeedback(context, pilot),
                    icon: const Icon(Icons.thumb_down_alt_outlined),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: context.l10n.speakAnswer,
                    onPressed: () => pilot.speak(
                      response,
                      Localizations.localeOf(context).languageCode,
                    ),
                    icon: const Icon(Icons.volume_up_outlined),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _negativeFeedback(
    BuildContext context,
    PilotViewModel pilot,
  ) async {
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.feedbackReason),
        content: TextField(
          controller: controller,
          minLines: 2,
          maxLines: 4,
          autofocus: true,
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(context.l10n.send),
          ),
        ],
      ),
    );
    controller.dispose();
    if (reason != null) {
      await pilot.submitFeedback(response, false, reason: reason);
    }
  }

  IconData _actionIcon(String type) => switch (type) {
    'create_task' => Icons.add_task_rounded,
    'expert' => Icons.support_agent_rounded,
    _ => Icons.arrow_forward_rounded,
  };
}

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pilot = context.watch<PilotViewModel>();
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.alertInbox)),
      body: SafeArea(
        top: false,
        child: ContentWidth(
          maxWidth: 760,
          child: pilot.alerts.isEmpty
              ? Center(child: Text(context.l10n.noAlerts))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: pilot.alerts.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final alert = pilot.alerts[index];
                    return _AlertTile(
                      alert: alert,
                      onTap: () {
                        pilot.markAlertRead(alert);
                        context.push(alert.target);
                      },
                    );
                  },
                ),
        ),
      ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  const _AlertTile({required this.alert, required this.onTap});

  final AlertItem alert;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: alert.isRead
          ? null
          : Theme.of(context).colorScheme.primaryContainer.withAlpha(75),
      child: ListTile(
        minTileHeight: 82,
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: alert.severity == 'warning'
              ? AppTheme.warning.withAlpha(40)
              : Theme.of(context).colorScheme.primaryContainer,
          child: Icon(
            alert.type == 'weather'
                ? Icons.thunderstorm_outlined
                : alert.type == 'market'
                ? Icons.trending_up_rounded
                : Icons.notifications_outlined,
          ),
        ),
        title: Text(
          alert.title,
          style: TextStyle(
            fontWeight: alert.isRead ? FontWeight.w400 : FontWeight.w600,
          ),
        ),
        subtitle: Text('${alert.message}\n${alert.source}'),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pilot = context.watch<PilotViewModel>();
    final open = pilot.tasks.where((item) => item.status != 'completed');
    final completed = pilot.tasks.where((item) => item.status == 'completed');
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.taskPlanner),
        actions: <Widget>[_ConnectionBadge(pilot: pilot)],
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: ContentWidth(
          maxWidth: 760,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: <Widget>[
              for (final task in open) _TaskTile(task: task),
              if (open.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Text(context.l10n.allCaughtUp),
                  ),
                ),
              if (completed.isNotEmpty) ...<Widget>[
                const SizedBox(height: 18),
                Text(
                  context.l10n.completed,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                for (final task in completed) _TaskTile(task: task),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({required this.task});

  final FarmTask task;

  @override
  Widget build(BuildContext context) {
    final complete = task.status == 'completed';
    return Card(
      child: CheckboxListTile(
        value: complete,
        onChanged: (_) => context.read<PilotViewModel>().toggleTask(task),
        secondary: CircleAvatar(
          child: Icon(
            task.category == 'irrigation'
                ? Icons.water_drop_outlined
                : task.category == 'harvest'
                ? Icons.inventory_2_outlined
                : Icons.fact_check_outlined,
          ),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            decoration: complete ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(
          '${DateFormat.MMMd().add_jm().format(task.dueAt.toLocal())}\n${task.source}',
        ),
        isThreeLine: true,
      ),
    );
  }
}

class ExpertCaseScreen extends StatelessWidget {
  const ExpertCaseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pilot = context.watch<PilotViewModel>();
    final profile = context.watch<SessionViewModel>().profile;
    final latest = pilot.conversations.isEmpty
        ? null
        : pilot.conversations.first;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.expertSupport)),
      body: SafeArea(
        top: false,
        child: ContentWidth(
          maxWidth: 620,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: <Widget>[
              const Icon(Icons.support_agent_rounded, size: 72),
              const SizedBox(height: 16),
              Text(
                context.l10n.requestExpert,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                latest?.text ?? context.l10n.lowConfidence,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '${context.l10n.primaryCrop}: ${profile?.primaryCrop ?? ''}',
                      ),
                      Text(
                        '${context.l10n.district}: ${profile?.district ?? ''}',
                      ),
                      const SizedBox(height: 8),
                      Text(context.l10n.callbackTime),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat.yMMMd().add_jm().format(
                          DateTime.now().add(const Duration(hours: 2)),
                        ),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              if (pilot.activeCaseId == null)
                FilledButton.icon(
                  onPressed: profile == null
                      ? null
                      : () => pilot.requestExpert(
                          profile: profile,
                          summary: latest?.text ?? 'Farmer requested support',
                          category: 'farmer_request',
                        ),
                  icon: const Icon(Icons.call_outlined),
                  label: Text(context.l10n.requestExpert),
                )
              else
                Card(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: ListTile(
                    leading: const Icon(Icons.check_circle_outline_rounded),
                    title: Text(context.l10n.caseSubmitted),
                    subtitle: Text(
                      '${context.l10n.caseStatus}: ${context.l10n.newCase}\nID: ${pilot.activeCaseId}',
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConnectionBadge extends StatelessWidget {
  const _ConnectionBadge({required this.pilot});

  final PilotViewModel pilot;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Tooltip(
        message: pilot.syncing
            ? context.l10n.syncing
            : pilot.online
            ? context.l10n.fresh
            : context.l10n.offline,
        child: Icon(
          pilot.syncing
              ? Icons.sync_rounded
              : pilot.online
              ? Icons.cloud_done_outlined
              : Icons.cloud_off_outlined,
          color: pilot.online
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.error,
        ),
      ),
    );
  }
}
