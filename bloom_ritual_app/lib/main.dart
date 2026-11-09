import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'providers/bloom_provider.dart';
import 'services/preferences_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final hasCompletedOnboarding =
      await PreferencesService.hasCompletedOnboarding();

  final bloomProvider = BloomProvider();

  // ✅ FIX: tunggu init selesai sebelum runApp
  await bloomProvider.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: bloomProvider),
      ],
      child: BloomApp(hasCompletedOnboarding: hasCompletedOnboarding),
    ),
  );
}

class BloomApp extends StatelessWidget {
  final bool hasCompletedOnboarding;

  const BloomApp({super.key, required this.hasCompletedOnboarding});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BloomProvider>();

    return MaterialApp.router(
      title: 'Bloom Ritual',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: createRouter(
        initialLocation: hasCompletedOnboarding ? '/home' : '/',
        provider: provider,
      ),
    );
  }
}
