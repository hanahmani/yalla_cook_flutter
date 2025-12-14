
import 'package:flutter/material.dart';
import 'app_router.dart';
import 'services/recipe_service.dart';
import 'services/theme_service.dart';
import 'services/locale_service.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await RecipeService.I.init(); // init persistance des recettes utilisateur
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeService()),
        ChangeNotifierProvider(create: (_) => LocaleService()),
      ],
      child: const YallaCookApp(),
    ),
  );
}

class YallaCookApp extends StatelessWidget {
  const YallaCookApp({super.key});

  @override
  Widget build(BuildContext context) {
    final seed = const Color(0xFF0BA360);
    final lightScheme = ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.light);
    final darkScheme = ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark);

    ThemeData buildTheme(ColorScheme scheme, Brightness brightness) => ThemeData(
          colorScheme: scheme,
          useMaterial3: true,
          brightness: brightness,
          textTheme: brightness == Brightness.light ? ThemeData.light().textTheme : ThemeData.dark().textTheme,
          appBarTheme: AppBarTheme(
            centerTitle: true,
            elevation: 0,
            backgroundColor: scheme.surface,
            foregroundColor: scheme.onSurface,
          ),
          cardTheme: CardThemeData(
            clipBehavior: Clip.antiAlias,
            elevation: 1,
            surfaceTintColor: scheme.primary,
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          chipTheme: ChipThemeData(
            selectedColor: scheme.primaryContainer,
            backgroundColor: scheme.surfaceContainerHighest,
            labelStyle: TextStyle(color: scheme.onSurfaceVariant),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          ),
          listTileTheme: const ListTileThemeData(
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          ),
        );

    final themeService = Provider.of<ThemeService>(context);
    final localeService = Provider.of<LocaleService>(context);

    return MaterialApp(
      title: 'Yalla-Cook',
      theme: buildTheme(lightScheme, Brightness.light),
      darkTheme: buildTheme(darkScheme, Brightness.dark),
      themeMode: themeService.themeMode,
      locale: localeService.locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      onGenerateRoute: AppRouter.onGenerateRoute,
      initialRoute: AppRouter.home,
      debugShowCheckedModeBanner: false,
    );
  }
}
