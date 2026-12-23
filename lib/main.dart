import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/theme/app_theme.dart';
import 'screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.bgBlack,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const AppKuApp());
}

class AppKuApp extends StatelessWidget {
  const AppKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'APPKU',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const SplashScreen(),
    );
  }
}
