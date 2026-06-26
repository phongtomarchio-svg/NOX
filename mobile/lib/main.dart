import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/app_state.dart';
import 'core/router.dart';
import 'core/theme.dart';
import 'services/auth_service.dart';
import 'services/venue_scraper.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('it', null);
  await AuthService.instance.restoreSession();
  // Carica eventi siti in background (non blocca l'avvio)
  VenueScraper.instance.fetchAll().then((events) {
    AppState.I.setSiteEvents(events);
  }).catchError((_) {});
  runApp(const NightlifeApp());
}

/// Abilita lo scroll col trascinamento del mouse/trackpad.
class _AppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.stylus,
      };
}

class NightlifeApp extends StatelessWidget {
  const NightlifeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'NOX',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      scrollBehavior: _AppScrollBehavior(),
      routerConfig: appRouter,
      locale: const Locale('it'),
      supportedLocales: const [Locale('it'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
