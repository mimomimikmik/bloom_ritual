import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'app.dart';
import 'providers/bloom_provider.dart';
import 'services/preferences_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final hasCompletedOnboarding =
      await PreferencesService.hasCompletedOnboarding();
  final bloomProvider = BloomProvider();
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

class BloomApp extends StatefulWidget {
  final bool hasCompletedOnboarding;
  const BloomApp({super.key, required this.hasCompletedOnboarding});

  @override
  State<BloomApp> createState() => _BloomAppState();
}

class _BloomAppState extends State<BloomApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = createRouter(
      initialLocation: widget.hasCompletedOnboarding ? '/home' : '/',
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Bloom Ritual',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: _router,
    );
  }
}
