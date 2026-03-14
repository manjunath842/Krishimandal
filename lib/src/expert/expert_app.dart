import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../config/app_config.dart';
import '../data/repositories/api_repository.dart';
import '../data/repositories/app_repository.dart';
import '../data/repositories/demo_repository.dart';
import '../data/services/amplify_auth_service.dart';
import '../data/services/api_service.dart';
import '../data/services/auth_service.dart';
import '../domain/models/models.dart';
import '../theme/app_theme.dart';
import '../ui/core/ui_helpers.dart';

Future<void> bootstrapExpert(AppConfig config) async {
  WidgetsFlutterBinding.ensureInitialized();
  final AuthService auth = config.isDemo
      ? DemoAuthService()
      : AmplifyAuthService(config.amplifyConfig);
  await auth.initialize();
  final AppRepository repository = config.isDemo
      ? DemoRepository()
      : ApiRepository(
          ApiService(
            baseUrl: config.apiBaseUrl,
            tokenProvider: auth.accessToken,
          ),
        );
  runApp(
    MultiProvider(
      providers: [
        Provider.value(value: config),
        ChangeNotifierProvider(
          create: (_) => ExpertConsoleViewModel(auth, repository),
        ),
      ],
      child: const ExpertConsoleApp(),
    ),
  );
}

class ExpertConsoleApp extends StatelessWidget {
  const ExpertConsoleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'KrishiMandal Expert Console',
      theme: AppTheme.light(),
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      home: const ExpertConsoleRoot(),
    );
  }
}

class ExpertConsoleViewModel extends ChangeNotifier {
  ExpertConsoleViewModel(this.auth, this.repository);

  final AuthService auth;
  final AppRepository repository;
  bool signedIn = false;
  bool busy = false;
  String? error;
  String phone = '';
  List<ExpertCase> cases = <ExpertCase>[];
  ExpertCase? selected;

  Future<bool> requestOtp(String value) async {
    phone = value.startsWith('+') ? value : '+91$value';
    return _guard(() => auth.requestOtp(phone));
  }

  Future<bool> verify(String otp) async {
    var verified = false;
    final ok = await _guard(() async {
      verified = await auth.verifyOtp(otp);
      if (!verified) throw const FormatException('Invalid OTP');
      signedIn = true;
      await loadCases();
    });
    return ok && verified;
  }

  Future<void> loadCases() async {
    busy = true;
    notifyListeners();
    try {
      cases = await repository.getExpertCases();
      if (selected != null) {
        selected = cases.cast<ExpertCase?>().firstWhere(
          (item) => item?.id == selected?.id,
          orElse: () => cases.isEmpty ? null : cases.first,
        );
      }
    } catch (exception) {
      error = exception.toString();
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  void select(ExpertCase value) {
    selected = value;
    notifyListeners();
  }

  Future<void> setStatus(String status) async {
    final current = selected;
    if (current == null) return;
    await _guard(() async {
      final updated = await repository.updateExpertCase(current.id, status);
      _replace(updated);
    });
  }

  Future<void> addNote(String text) async {
    final current = selected;
    if (current == null || text.trim().isEmpty) return;
    await _guard(() async {
      final updated = await repository.addExpertNote(
        current.id,
        ExpertNote(
          id: 'note-${DateTime.now().microsecondsSinceEpoch}',
          author: 'Pilot agronomist',
          text: text.trim(),
          createdAt: DateTime.now().toUtc(),
        ),
      );
      _replace(updated);
    });
  }

  void _replace(ExpertCase updated) {
    cases = cases
        .map((item) => item.id == updated.id ? updated : item)
        .toList();
    selected = updated;
  }

  Future<bool> _guard(Future<void> Function() action) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } catch (exception) {
      error = exception.toString();
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}

class ExpertConsoleRoot extends StatelessWidget {
  const ExpertConsoleRoot({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<ExpertConsoleViewModel>();
    return model.signedIn ? const ExpertConsoleScreen() : const ExpertLogin();
  }
}

class ExpertLogin extends StatefulWidget {
  const ExpertLogin({super.key});

  @override
  State<ExpertLogin> createState() => _ExpertLoginState();
}

class _ExpertLoginState extends State<ExpertLogin> {
  final phone = TextEditingController();
  final otp = TextEditingController();
  bool otpSent = false;

  @override
  void dispose() {
    phone.dispose();
    otp.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<ExpertConsoleViewModel>();
    return Scaffold(
      body: SafeArea(
        child: ContentWidth(
          maxWidth: 480,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(28, 70, 28, 28),
            children: <Widget>[
              const AppMark(size: 72),
              const SizedBox(height: 24),
              Text(
                'Expert console',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Restricted to Cognito Expert and Admin groups. Farmer contact details remain masked.',
              ),
              const SizedBox(height: 26),
              TextField(
                controller: phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone number',
                  prefixText: '+91 ',
                ),
              ),
              if (otpSent) ...<Widget>[
                const SizedBox(height: 14),
                TextField(
                  controller: otp,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'OTP (demo: 123456)',
                  ),
                ),
              ],
              if (model.error != null) ...<Widget>[
                const SizedBox(height: 10),
                Text(
                  model.error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 18),
              FilledButton(
                onPressed: model.busy
                    ? null
                    : () async {
                        if (!otpSent) {
                          final ok = await model.requestOtp(phone.text);
                          if (ok && mounted) setState(() => otpSent = true);
                        } else {
                          await model.verify(otp.text);
                        }
                      },
                child: model.busy
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(otpSent ? 'Verify and open console' : 'Send OTP'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ExpertConsoleScreen extends StatelessWidget {
  const ExpertConsoleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<ExpertConsoleViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('KrishiMandal Expert Console'),
        actions: <Widget>[
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Chip(
              avatar: Icon(Icons.admin_panel_settings_outlined, size: 18),
              label: Text('Expert'),
            ),
          ),
          IconButton(
            tooltip: 'Refresh',
            onPressed: model.busy ? null : model.loadCases,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 800) {
              return model.selected == null
                  ? const _CaseQueue()
                  : _CaseDetail(onBack: () => model.selected = null);
            }
            return Row(
              children: <Widget>[
                const SizedBox(width: 380, child: _CaseQueue()),
                const VerticalDivider(width: 1),
                Expanded(
                  child: model.selected == null
                      ? const Center(
                          child: Text('Select a farmer support case'),
                        )
                      : const _CaseDetail(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CaseQueue extends StatelessWidget {
  const _CaseQueue();

  @override
  Widget build(BuildContext context) {
    final model = context.watch<ExpertConsoleViewModel>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Text(
          'Case queue',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text('${model.cases.length} pilot cases'),
        const SizedBox(height: 16),
        for (final item in model.cases)
          Card(
            color: model.selected?.id == item.id
                ? Theme.of(context).colorScheme.primaryContainer
                : null,
            child: ListTile(
              onTap: () => model.select(item),
              leading: CircleAvatar(child: Text(item.crop.characters.first)),
              title: Text(item.summary),
              subtitle: Text(
                '${item.district} • ${item.crop}\n${item.maskedPhone}',
              ),
              isThreeLine: true,
              trailing: _StatusChip(status: item.status),
            ),
          ),
      ],
    );
  }
}

class _CaseDetail extends StatefulWidget {
  const _CaseDetail({this.onBack});

  final VoidCallback? onBack;

  @override
  State<_CaseDetail> createState() => _CaseDetailState();
}

class _CaseDetailState extends State<_CaseDetail> {
  final note = TextEditingController();

  @override
  void dispose() {
    note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<ExpertConsoleViewModel>();
    final item = model.selected;
    if (item == null) return const SizedBox.shrink();
    return ListView(
      padding: const EdgeInsets.all(24),
      children: <Widget>[
        if (widget.onBack != null)
          Align(
            alignment: Alignment.centerLeft,
            child: BackButton(onPressed: widget.onBack),
          ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: 12,
          children: <Widget>[
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  item.farmerName,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text('${item.district} • ${item.crop} • ${item.maskedPhone}'),
              ],
            ),
            _StatusChip(status: item.status),
          ],
        ),
        const SizedBox(height: 22),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'Farmer issue',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Text(item.summary),
                const SizedBox(height: 14),
                Text('Category: ${item.category}'),
                Text(
                  'Preferred callback: ${item.preferredCallbackAt.toLocal()}',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: <Widget>[
            FilledButton.tonal(
              onPressed: model.busy ? null : () => model.setStatus('accepted'),
              child: const Text('Accept case'),
            ),
            FilledButton.tonal(
              onPressed: model.busy ? null : () => model.setStatus('scheduled'),
              child: const Text('Callback scheduled'),
            ),
            FilledButton(
              onPressed: model.busy ? null : () => model.setStatus('resolved'),
              child: const Text('Resolve case'),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          'Audit notes',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        for (final entry in item.notes)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.note_alt_outlined),
            title: Text(entry.text),
            subtitle: Text('${entry.author} • ${entry.createdAt.toLocal()}'),
          ),
        const SizedBox(height: 10),
        TextField(
          controller: note,
          minLines: 2,
          maxLines: 5,
          decoration: const InputDecoration(
            labelText: 'Add internal case note',
            helperText: 'Do not include unrelated farmer profile information.',
          ),
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.icon(
            onPressed: model.busy
                ? null
                : () async {
                    await model.addNote(note.text);
                    note.clear();
                  },
            icon: const Icon(Icons.add_comment_outlined),
            label: const Text('Add note'),
          ),
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(
        status == 'resolved'
            ? Icons.check_circle_outline_rounded
            : Icons.schedule_rounded,
        size: 18,
      ),
      label: Text(status.toUpperCase()),
    );
  }
}
