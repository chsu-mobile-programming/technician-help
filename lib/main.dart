import 'package:flutter/material.dart';
import 'models/app_settings.dart';
import 'services/history_manager_service.dart';
import 'pages/onboarding_page.dart';
import 'pages/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppSettings.load();
  await HistoryManager.loadHistory(); 
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Technician Help',
      debugShowCheckedModeBanner: false,
            theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF624895)).copyWith(
          primary: const Color(0xFF624895),
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,

        // Делаем весь базовый текст фиолетовым
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Color(0xFF624895)),
          bodyMedium: TextStyle(color: Color(0xFF624895)),
          titleMedium: TextStyle(color: Color(0xFF624895)),
          titleLarge: TextStyle(color: Color(0xFF624895)),
        ),

        // Настраиваем AppBar 
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFF624895),
          elevation: 0,
        ),

        // Настройка NavigationBar
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: const Color(0xFF624895),
          indicatorColor: Colors.white,
          labelTextStyle: WidgetStateProperty.all(
            const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.white),
          ),
        ),
      ),
      home: const _RootRouter(),
    );
  }
}

/// Определяет стартовый экран: онбординг или главный экран.
class _RootRouter extends StatefulWidget {
  const _RootRouter();

  @override
  State<_RootRouter> createState() => _RootRouterState();
}

class _RootRouterState extends State<_RootRouter> {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AppSettings.onboardingDone,
      builder: (context, done, _) {
        if (!done) {
          return OnboardingPage(
            onComplete: () {
            },
          );
        }
        return const HomePage();
      },
    );
  }
}