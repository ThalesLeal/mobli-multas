import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/splash_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MultaApp());
}

class MultaApp extends StatelessWidget {
  const MultaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Multas Agente',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      // Contorna assert parentDataDirty (Flutter 3.33+ / simulador iOS).
      builder: (context, child) =>
          ExcludeSemantics(child: child ?? const SizedBox.shrink()),
      home: const SplashPage(),
    );
  }
}
