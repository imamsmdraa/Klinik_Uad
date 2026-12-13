import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/app_config.dart';
import 'core/app_theme.dart';
import 'firebase_options.dart';
import 'models/demo_account.dart';
import 'providers/app_providers.dart';
import 'routes/app_router.dart';
import 'services/firebase_clinic_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppConfig.validate();

  DemoAccount? restoredAccount;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint(
      'Firebase berhasil diinisialisasi (projectId: ${Firebase.app().options.projectId})',
    );
    restoredAccount = await FirebaseClinicService().restoreActiveSession();
  } catch (e) {
    debugPrint('Peringatan inisialisasi Firebase (fallback mode lokal): $e');
  }

  runApp(
    ProviderScope(
      overrides: [
        if (restoredAccount != null)
          currentUserProvider.overrideWith((ref) => restoredAccount!),
      ],
      child: KlinikUadApp(
        initialRoute: restoredAccount == null
            ? AppRouter.intro
            : (restoredAccount.isProfileCompleted
                  ? AppRouter.home
                  : AppRouter.completeProfile),
      ),
    ),
  );
}

class KlinikUadApp extends StatelessWidget {
  const KlinikUadApp({super.key, this.initialRoute = AppRouter.intro});

  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Klinik UAD',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.light,
      initialRoute: initialRoute,
      routes: AppRouter.routes,
    );
  }
}

/// Compatibility alias for the default Flutter template entry point.
class MyApp extends KlinikUadApp {
  const MyApp({super.key});
}
