import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'state/app_state.dart';
import 'ui/setup_wizard.dart';
import 'ui/shell.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  await state.init();
  runApp(AghvpnApp(state: state));
}

class AghvpnApp extends StatelessWidget {
  final AppState state;
  const AghvpnApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      // Rebuilds when the theme, the colour or the language changes (no restart needed).
      child: ListenableBuilder(
        listenable: Listenable.merge([
          state.themeColor,
          state.themeMode,
          state.language,
        ]),
        builder: (context, _) {
          final lang = state.language.value;
          return MaterialApp(
            // The app name is always "AGHVPN", in both languages.
            title: 'AGHVPN',
            debugShowCheckedModeBanner: false,
            locale: lang.locale,
            supportedLocales: const [Locale('fa'), Locale('en')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            // Persian is laid out right-to-left and English left-to-right, through the locale.
            builder: (context, child) => Directionality(
              textDirection: lang.isRtl ? TextDirection.rtl : TextDirection.ltr,
              child: Theme(
                data: scaleThemeText(Theme.of(context)),
                // Android can draw the app into the navigation bar area (notably with
                // gesture navigation). Keep every route's content above that inset.
                child: SafeArea(
                  top: false,
                  child: child ?? const SizedBox.shrink(),
                ),
              ),
            ),
            theme: buildTheme(
              Brightness.light,
              state.themeColor.value,
              language: lang,
            ),
            darkTheme: buildTheme(
              Brightness.dark,
              state.themeColor.value,
              language: lang,
            ),
            themeMode: state.themeMode.value,
            home: const _Root(),
          );
        },
      ),
    );
  }
}

/// The setup wizard until a VPN worker is set up, then the app shell.
class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final needsSetup = AppScope.of(context).needsSetup;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: needsSetup
          ? const SetupWizard(key: ValueKey('setup'))
          : const AppShell(key: ValueKey('shell')),
    );
  }
}
