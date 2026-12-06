import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import 'core/providers/locale_provider.dart';
import 'core/providers/theme_provider.dart';
import 'core/services/review_service.dart';
import 'features/home/home_screen.dart';
import 'features/journal/models/journal_entry.dart';
import 'features/onboarding/screens/onboarding_screen.dart';
import 'features/premium/providers/premium_provider.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final dir = await getApplicationDocumentsDirectory();
  await Isar.open([JournalEntrySchema], directory: dir.path);

  final onboardingDone = await OnboardingScreen.isComplete();
  unawaited(ReviewService.recordAppOpen());

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ChangeNotifierProvider(create: (_) => PremiumProvider()..init()),
      ],
      child: SiginakApp(showOnboarding: !onboardingDone),
    ),
  );
}

class SiginakApp extends StatelessWidget {
  final bool showOnboarding;
  const SiginakApp({super.key, required this.showOnboarding});

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();
    final lp = context.watch<LocaleProvider>();
    return MaterialApp(
      title: 'Sığınak',
      debugShowCheckedModeBanner: false,
      theme: tp.buildTheme(),
      locale: lp.locale,
      supportedLocales: LocaleProvider.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: showOnboarding ? const OnboardingScreen() : const HomeScreen(),
    );
  }
}
