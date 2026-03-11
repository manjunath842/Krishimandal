import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../l10n/app_localizations.dart';
import 'config/app_config.dart';
import 'routing/app_router.dart';
import 'theme/app_theme.dart';
import 'view_models/session_view_model.dart';

class KrishiMandalApp extends StatefulWidget {
  const KrishiMandalApp({
    super.key,
    required this.session,
    required this.config,
  });

  final SessionViewModel session;
  final AppConfig config;

  @override
  State<KrishiMandalApp> createState() => _KrishiMandalAppState();
}

class _KrishiMandalAppState extends State<KrishiMandalApp> {
  late final router = createRouter(widget.session);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.session,
      builder: (context, _) {
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: 'KrishiMandal',
          theme: AppTheme.light(),
          locale: widget.session.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          routerConfig: router,
        );
      },
    );
  }
}
