import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../view_models/session_view_model.dart';
import '../core/ui_helpers.dart';

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: ContentWidth(
          maxWidth: 560,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 36, 24, 24),
            children: [
              const Align(alignment: Alignment.centerLeft, child: ModeBadge()),
              const SizedBox(height: 34),
              const AppMark(size: 82),
              const SizedBox(height: 24),
              Text(
                l10n.chooseLanguage,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(l10n.languageHint),
              const SizedBox(height: 28),
              _LanguageTile(code: 'kn', title: l10n.kannada, subtitle: 'ಕನ್ನಡ'),
              const SizedBox(height: 12),
              _LanguageTile(
                code: 'en',
                title: l10n.english,
                subtitle: 'English',
              ),
              const SizedBox(height: 12),
              _LanguageTile(code: 'hi', title: l10n.hindi, subtitle: 'हिन्दी'),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({
    required this.code,
    required this.title,
    required this.subtitle,
  });

  final String code;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () async {
          await context.read<SessionViewModel>().setLocale(Locale(code));
          if (context.mounted) context.go('/login');
        },
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Text(
                  code.toUpperCase(),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    Text(subtitle),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final formKey = GlobalKey<FormState>();
  final phoneController = TextEditingController();

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionViewModel>();
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: ContentWidth(
          maxWidth: 520,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 42, 24, 24),
            children: [
              const AppMark(),
              const SizedBox(height: 28),
              Text(
                l10n.phoneTitle,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(l10n.phoneSubtitle),
              const SizedBox(height: 30),
              Form(
                key: formKey,
                child: TextFormField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  autofillHints: const [AutofillHints.telephoneNumber],
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  decoration: InputDecoration(
                    labelText: l10n.phoneNumber,
                    prefixText: '+91 ',
                    prefixIcon: const Icon(Icons.phone_rounded),
                  ),
                  validator: (value) =>
                      value?.length == 10 ? null : l10n.requiredField,
                ),
              ),
              if (session.error != null) ...[
                const SizedBox(height: 12),
                Text(
                  l10n.somethingWentWrong,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: session.busy
                    ? null
                    : () async {
                        if (!formKey.currentState!.validate()) return;
                        final ok = await session.requestOtp(
                          phoneController.text,
                        );
                        if (ok && context.mounted) context.go('/otp');
                      },
                icon: session.busy
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.sms_rounded),
                label: Text(l10n.sendOtp),
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.shield_outlined,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.demoNotice,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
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

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final otpController = TextEditingController();
  String? localError;

  @override
  void dispose() {
    otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionViewModel>();
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        top: false,
        child: ContentWidth(
          maxWidth: 520,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            children: [
              Text(
                l10n.otpTitle,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(l10n.otpSubtitle),
              const SizedBox(height: 28),
              TextField(
                controller: otpController,
                autofocus: true,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  letterSpacing: 10,
                  fontWeight: FontWeight.w600,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                decoration: const InputDecoration(
                  hintText: '------',
                  counterText: '',
                ),
                maxLength: 6,
                onSubmitted: (_) => _verify(context),
              ),
              if (localError != null) ...[
                const SizedBox(height: 12),
                Text(
                  localError!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 20),
              FilledButton(
                onPressed: session.busy ? null : () => _verify(context),
                child: session.busy
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.verify),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _verify(BuildContext context) async {
    final ok = await context.read<SessionViewModel>().verifyOtp(
      otpController.text,
    );
    if (!context.mounted) return;
    if (ok) {
      context.go('/onboarding');
    } else {
      setState(() => localError = context.l10n.invalidOtp);
    }
  }
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController(text: 'ಶಿವಣ್ಣ');
  final sizeController = TextEditingController(text: '3.5');
  String district = 'Mysuru';
  String crop = 'Tomato';
  bool consent = false;

  @override
  void dispose() {
    nameController.dispose();
    sizeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionViewModel>();
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appName)),
      body: SafeArea(
        top: false,
        child: ContentWidth(
          maxWidth: 620,
          child: Form(
            key: formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
              children: [
                Text(
                  l10n.onboardingTitle,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: l10n.fullName,
                    prefixIcon: const Icon(Icons.person_outline_rounded),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? l10n.requiredField
                      : null,
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: district,
                  decoration: InputDecoration(
                    labelText: l10n.district,
                    prefixIcon: const Icon(Icons.location_on_outlined),
                  ),
                  items: const ['Bengaluru Rural', 'Mysuru', 'Belagavi']
                      .map(
                        (value) =>
                            DropdownMenuItem(value: value, child: Text(value)),
                      )
                      .toList(),
                  onChanged: (value) => district = value ?? district,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: sizeController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.farmSize,
                    prefixIcon: const Icon(Icons.straighten_rounded),
                  ),
                  validator: (value) => double.tryParse(value ?? '') == null
                      ? l10n.requiredField
                      : null,
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: crop,
                  decoration: InputDecoration(
                    labelText: l10n.primaryCrop,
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
                const SizedBox(height: 16),
                Card(
                  child: CheckboxListTile(
                    value: consent,
                    onChanged: (value) =>
                        setState(() => consent = value ?? false),
                    title: Text(l10n.consent),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: session.busy || !consent
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;
                          final ok = await session.completeOnboarding(
                            name: nameController.text.trim(),
                            district: district,
                            farmSize: double.parse(sizeController.text),
                            crop: crop,
                          );
                          if (ok && context.mounted) context.go('/dashboard');
                        },
                  child: session.busy
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.finishSetup),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
