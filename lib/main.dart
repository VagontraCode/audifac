import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/audio/audio_handler.dart';
import 'core/licenses.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'data/app_database.dart';
import 'features/shell/app_shell.dart';
import 'l10n/l10n.dart';
import 'providers/player_providers.dart';
import 'providers/theme_providers.dart';
import 'providers/user_data_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  registerNativeLicenses();

  final (audioHandler, database) = await (initAudioHandler(), AppDatabase.open()).wait;
  final bootstrap = await Bootstrap.load(database);

  runApp(
    ProviderScope(
      overrides: [
        audioHandlerProvider.overrideWithValue(audioHandler),
        databaseProvider.overrideWithValue(database),
        bootstrapProvider.overrideWithValue(bootstrap),
      ],
      child: const AudifacApp(),
    ),
  );
}

class AudifacApp extends ConsumerWidget {
  const AudifacApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(settingsProvider.select((s) => s.themeMode));
    final language = ref.watch(settingsProvider.select((s) => s.languageCode));
    // Material You (opt-in): tokens tinted from the wallpaper accent.
    final wallpaper = ref.watch(settingsProvider.select((s) => s.wallpaperColors));
    final seed = wallpaper ? ref.watch(systemAccentProvider).value : null;

    return MaterialApp(
      title: 'audifac',
      debugShowCheckedModeBanner: false,
      theme: seed == null ? AppTheme.light() : AppTheme.light(AppPalette.fromSeed(seed, Brightness.light)),
      darkTheme: seed == null ? AppTheme.dark() : AppTheme.dark(AppPalette.fromSeed(seed, Brightness.dark)),
      themeMode: themeMode,
      locale: language.isEmpty ? null : Locale(language),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, child) {
        final dark = Theme.of(context).brightness == Brightness.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: Colors.transparent,
          ),
          child: child!,
        );
      },
      home: const AppShell(),
    );
  }
}
