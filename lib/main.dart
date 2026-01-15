import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/constants/supabase_config.dart';
import 'package:context_analysis_app/features/onboarding/screens/splash_screen.dart';
import 'package:context_analysis_app/features/auth/screens/login_screen.dart'; // Import LoginScreen
import 'package:context_analysis_app/features/dashboard/screens/dashboard_screen.dart'; // Import Dashboard
import 'theme_manager.dart'; 

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inisialisasi Supabase menggunakan config yang tersedia
  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Membungkus dengan ValueListenableBuilder untuk memantau perubahan tema secara global
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeManager.themeNotifier,
      builder: (_, ThemeMode currentMode, __) {
        return MaterialApp(
          title: 'Context Analysis App',
          debugShowCheckedModeBanner: false,
          
          // Pengaturan Tema Terang
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            primaryColor: const Color(0xFF136DEC),
            scaffoldBackgroundColor: const Color(0xFFF6F7F8),
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.transparent,
              elevation: 0,
            ),
          ),

          // Pengaturan Tema Gelap
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            primaryColor: const Color(0xFF136DEC),
            scaffoldBackgroundColor: const Color(0xFF101822),
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.transparent,
              elevation: 0,
            ),
          ),

          // Tentukan mode tema yang sedang aktif
          themeMode: currentMode, 

          // Mendefinisikan rute navigasi untuk mendukung fitur Logout
          initialRoute: '/',
          routes: {
            '/': (context) => const SplashScreen(),
            '/login': (context) => const LoginScreen(), // Rute tujuan setelah Logout
            '/dashboard': (context) => const DashboardScreen(),
          },
        );
      },
    );
  }
}