import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/providers/app_providers.dart';
import 'core/theme/colors.dart';
import 'presentation/pages/auth_page.dart';
import 'presentation/pages/world_boss_page.dart';

late final FirebaseFirestore appFirestore;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
    appFirestore = FirebaseFirestore.instance;
  } catch (e) {
    // Failsafe for testing or unconfigured web app.
    appFirestore = FakeFirebaseFirestore();
  }

  runApp(
    MultiProvider(providers: AppProviders.providers, child: const AetherApp()),
  );
}

class AetherApp extends StatelessWidget {
  const AetherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aether World Boss',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: AppColors.primary,
        scaffoldBackgroundColor: AppColors.background,
      ),
      initialRoute: '/',
      routes: <String, WidgetBuilder>{
        '/': (_) => const AuthPage(),
        '/world': (_) => const WorldBossPage(),
      },
    );
  }
}
