import 'package:flutter/material.dart';
import 'login_page.dart';
import 'landing_page.dart';
import 'dashboard_page.dart';
import 'home_page.dart';
import 'seller_page.dart';
import 'admin_page.dart';
import 'owner_page.dart';
import 'control_panel.dart';

// ═══════════════════════════════════════════════════════════════
//  LIQUID GLASS PALETTE — Monochrome
// ═══════════════════════════════════════════════════════════════
class LG {
  static const bgMain       = Color(0xFF0A0A0C);
  static const bgSurface    = Color(0xFF14161A);

  static const glassLight   = Color(0x14FFFFFF);
  static const glassDark    = Color(0x0AFFFFFF);
  static const borderSoft   = Color(0x1AFFFFFF);
  static const borderMid    = Color(0x26FFFFFF);
  static const borderHard   = Color(0x33FFFFFF);

  static const textPrimary   = Color(0xFFF5F5F7);
  static const textSecondary = Color(0xFF9A9AA0);
  static const textDim       = Color(0xFF5A5A62);

  static const accentWhite   = Color(0xFFFFFFFF);
  static const accentRed     = Color(0xFFFF8A8A);
  static const accentGreen   = Color(0xFF86EFAC);
  static const accentBlue    = Color(0xFF8AB4FF);
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ZERO',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: LG.bgMain,
        useMaterial3: false,

        // ✅ INI YANG KETINGGALAN — SET FONT GLOBAL
        fontFamily: 'Orbitron',

        // ─── COLOR SCHEME ───
        colorScheme: const ColorScheme.dark().copyWith(
          primary: LG.accentWhite,
          secondary: LG.textSecondary,
          surface: LG.bgSurface,
        ),
        primaryColor: LG.accentWhite,

        // ─── APP BAR ───
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: LG.textPrimary,
          iconTheme: IconThemeData(color: LG.textPrimary),
          centerTitle: true,
        ),

        // ─── ICON ───
        iconTheme: const IconThemeData(color: LG.textPrimary),

        // ─── ELEVATED BUTTON ───
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: LG.textPrimary,
            foregroundColor: Colors.black,
            elevation: 0,
            padding: const EdgeInsets.symmetric(
                horizontal: 20, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 13,
              letterSpacing: 1.5,
            ),
          ),
        ),

        // ─── TEXT BUTTON ───
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: LG.textPrimary,
            textStyle: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              letterSpacing: 1,
            ),
          ),
        ),

        // ─── OUTLINED BUTTON ───
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: LG.textPrimary,
            side: const BorderSide(
              color: LG.borderMid,
              width: 1.2,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              letterSpacing: 1,
            ),
          ),
        ),

        // ─── FLOATING ACTION BUTTON ───
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: LG.textPrimary,
          foregroundColor: Colors.black,
          elevation: 0,
        ),

        // ─── INPUT DECORATION ───
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white.withValues(alpha: 0.05),
          hintStyle: const TextStyle(
            color: LG.textDim,
            fontSize: 13,
          ),
          labelStyle: const TextStyle(
            color: LG.textSecondary,
            fontSize: 13,
          ),
          floatingLabelStyle: const TextStyle(
            color: LG.textPrimary,
            fontSize: 12,
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: const BorderSide(
              color: LG.borderHard,
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: const BorderSide(
              color: LG.borderSoft,
              width: 1,
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),

        // ─── SNACK BAR ───
        snackBarTheme: SnackBarThemeData(
          backgroundColor: LG.bgSurface,
          contentTextStyle: const TextStyle(
            color: LG.textPrimary,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(
              color: LG.borderMid,
              width: 1,
            ),
          ),
          behavior: SnackBarBehavior.floating,
        ),

        // ─── DIVIDER ───
        dividerTheme: const DividerThemeData(
          color: LG.borderSoft,
          thickness: 1,
        ),

        // ─── DIALOG ───
        dialogTheme: const DialogThemeData(
          backgroundColor: LG.bgSurface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
        ),

        // ─── SWITCH ───
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return LG.textPrimary;
            }
            return LG.textDim;
          }),
          trackColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return Colors.white.withValues(alpha: 0.20);
            }
            return Colors.transparent;
          }),
        ),

        // ─── PROGRESS INDICATOR ───
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: LG.textPrimary,
        ),
      ),

      // ═══════════════════════════════════════════════════════════
      //  INITIAL ROUTE → LANDING PAGE
      // ═══════════════════════════════════════════════════════════
      initialRoute: '/landing',

      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/landing':
            return MaterialPageRoute(
              builder: (_) => const LandingPage(),
            );

          case '/login':
            return MaterialPageRoute(builder: (_) => const LoginPage());

          case '/dashboard':
            final args = settings.arguments as Map<String, dynamic>;
            return MaterialPageRoute(
              builder: (_) => DashboardPage(
                username: args['username'],
                password: args['password'],
                role: args['role'],
                sessionKey: args['key'],
                expiredDate: args['expiredDate'],
                listBug: List<Map<String, dynamic>>.from(
                    args['listBug'] ?? []),
                listDoos: List<Map<String, dynamic>>.from(
                    args['listDoos'] ?? []),
                news:
                    List<Map<String, dynamic>>.from(args['news'] ?? []),
                uid: args['uid'],
              ),
            );

          case '/home':
            final args = settings.arguments as Map<String, dynamic>;
            return MaterialPageRoute(
              builder: (_) => HomePage(
                username: args['username'],
                password: args['password'],
                listBug: List<Map<String, dynamic>>.from(
                    args['listBug'] ?? []),
                role: args['role'],
                expiredDate: args['expiredDate'],
                sessionKey: args['sessionKey'],
              ),
            );

          case '/seller':
            final args = settings.arguments as Map<String, dynamic>;
            return MaterialPageRoute(
              builder: (_) => SellerPage(
                keyToken: args['keyToken'],
              ),
            );

          case '/admin':
            final args = settings.arguments as Map<String, dynamic>;
            return MaterialPageRoute(
              builder: (_) => AdminPage(
                sessionKey: args['sessionKey'],
              ),
            );

          case '/owner':
            final args = settings.arguments as Map<String, dynamic>;
            return MaterialPageRoute(
              builder: (_) => OwnerPage(
                sessionKey: args['sessionKey'],
                username: args['username'],
              ),
            );

          case '/control_panel':
            final args = settings.arguments as Map<String, dynamic>?;
            return MaterialPageRoute(
              builder: (_) => ControlPanelPage(
                device: args != null ? args['device'] : null,
              ),
            );

          default:
            return MaterialPageRoute(
              builder: (_) => Scaffold(
                backgroundColor: LG.bgMain,
                body: const Center(
                  child: Text(
                    "404 - NOT FOUND",
                    style: TextStyle(
                      color: LG.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ),
            );
        }
      },
    );
  }
}