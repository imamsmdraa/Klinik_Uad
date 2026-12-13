import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/app_config.dart';
import 'core/app_theme.dart';
import 'firebase_options.dart';
import 'routes/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppConfig.validate();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  debugPrint(
    'Firebase berhasil diinisialisasi (projectId: ${Firebase.app().options.projectId})',
  );

  runApp(const ProviderScope(child: KlinikUadApp()));
}

class KlinikUadApp extends StatelessWidget {
  const KlinikUadApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Klinik UAD',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.light,
      initialRoute: AppRouter.intro,
      routes: AppRouter.routes,
    );
  }
}

/// Compatibility alias for the default Flutter template entry point.
class MyApp extends KlinikUadApp {
  const MyApp({super.key});
}
