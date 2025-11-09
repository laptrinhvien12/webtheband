import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/home_screen.dart';
import 'screens/details_screen.dart';
import 'screens/player_screen.dart';
import 'screens/user_activity_screen.dart';
import 'models/anime.dart';
import 'services/auth_service.dart';
import 'services/library_service.dart';
import 'services/review_service.dart';
import 'services/settings_service.dart';
import 'l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await auth.init(); // ⬅️ khởi tạo tài khoản + trạng thái đăng nhập
  // Force logout on startup so the app always shows the login screen first
  // (per project requirement: show login every time app opens)
  auth.logout();
  await library.init(); // ⬅️ giữ nguyên: favorites + history
  await reviewService.init();
  await settings.init(); // ⬅️ init app settings (locale, etc.)
  runApp(const AnimeApp());
}

class AnimeApp extends StatefulWidget {
  const AnimeApp({super.key});
  @override
  State<AnimeApp> createState() =>
      _AnimeAppState();
}

class _AnimeAppState extends State<AnimeApp> {
  ThemeMode _themeMode = ThemeMode.light;
  void _toggleTheme(bool isDark) => setState(
    () => _themeMode = isDark
        ? ThemeMode.dark
        : ThemeMode.light,
  );


  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: settings,
      builder: (context, _) {
        final locale = settings.localeCode != null
            ? Locale(settings.localeCode!)
            : null;

            return MaterialApp(
              title: 'XemPhimVuiii',
          debugShowCheckedModeBanner: false,
          locale: locale,
          supportedLocales: const [
            Locale('vi'), // Vietnamese - default
            Locale('en'), // English
          ],
          localizationsDelegates: [
            appLocalizationsDelegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          themeMode: _themeMode,
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            // deep red / white theme for a calmer, mature look
            colorSchemeSeed: Colors.redAccent.shade700,
            textTheme: GoogleFonts.poppinsTextTheme(),
            scaffoldBackgroundColor: Colors.white,
            appBarTheme: AppBarTheme(
              elevation: 1,
              centerTitle: false,
              backgroundColor: Colors.red.shade900,
              foregroundColor: Colors.white,
            ),
            navigationBarTheme: NavigationBarThemeData(
              labelTextStyle: MaterialStateProperty.all(
                GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            // for dark mode use deep red accents on dark surfaces
            colorSchemeSeed: Colors.redAccent.shade700,
            textTheme: GoogleFonts.poppinsTextTheme(ThemeData(brightness: Brightness.dark).textTheme),
            scaffoldBackgroundColor: const Color(0xFF121212),
            appBarTheme: AppBarTheme(
              elevation: 1,
              centerTitle: false,
              backgroundColor: Colors.black87,
              foregroundColor: Colors.white,
            ),
            navigationBarTheme: NavigationBarThemeData(
              labelTextStyle: MaterialStateProperty.all(
                GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          onGenerateRoute: (settings) {
            Widget err(String m) => Scaffold(
                  appBar: AppBar(
                    title: const Text('Lỗi điều hướng'),
                  ),
                  body: Center(child: Text(m)),
                );

            if (settings.name == DetailsScreen.route) {
              final arg = settings.arguments;
              if (arg is! Anime) {
                return MaterialPageRoute(
                    builder: (_) => err('Thiếu hoặc sai arguments (Details)'));
              }
              return MaterialPageRoute(
                  builder: (_) => DetailsScreen(anime: arg));
            }

            if (settings.name == PlayerScreen.route) {
              final arg = settings.arguments;
              if (arg is! Anime) {
                return MaterialPageRoute(
                    builder: (_) => err('Thiếu hoặc sai arguments (Player)'));
              }
              return MaterialPageRoute(
                  builder: (_) => PlayerScreen(anime: arg));
            }

              if (settings.name == UserActivityScreen.route) {
                return MaterialPageRoute(
                    builder: (_) => const UserActivityScreen());
              }

              return MaterialPageRoute(
                builder: (_) => HomeScreen(
                      onToggleTheme: _toggleTheme,
                      isDark: _themeMode == ThemeMode.dark,
                      // always open Account tab on startup so user sees login screen
                      initialIndex: 3,
                    ));
          },
        );
      },
    );
  }
}
