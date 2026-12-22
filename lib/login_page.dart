import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:video_player/video_player.dart';
import 'dashboard_page.dart';
import 'splash_video_page.dart';
import 'widgets/custom_popup.dart';

const String baseUrl = "http://panel.pterodactyl.cloud:4569";

// ═══════════════════════════════════════════════════════════════
//  COLOR PALETTE — NEBULA DARK
// ═══════════════════════════════════════════════════════════════
class NC {
  static const bgBlack     = Color(0xFF000000);
  static const textWhite   = Color(0xFFFFFFFF);
  static const textDim     = Color(0xFF9A9A9A);
  static const textMuted   = Color(0xFF6B6B6B);
  static const borderSoft  = Color(0x1AFFFFFF); // 10% white
  static const borderMid   = Color(0x26FFFFFF); // 15% white
  static const glassDark   = Color(0x33000000); // 20% black
  static const glassLight  = Color(0x0AFFFFFF); // 4% white
  static const errorRed    = Color(0xFFFF5252);
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  final userController = TextEditingController();
  final passController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool isLoading = false;
  bool _obscurePassword = true;
  String? androidId;

  late VideoPlayerController _bgVideoController;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _initAnim();
    _initBgVideo();
    initLogin();
  }

  void _initAnim() {
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnim = CurvedAnimation(
        parent: _fadeController, curve: Curves.easeOut);
    _fadeController.forward();
  }

  void _initBgVideo() async {
    _bgVideoController =
        VideoPlayerController.asset('assets/videos/zero.mp4');
    try {
      await _bgVideoController.initialize();
      await _bgVideoController.setLooping(true);
      await _bgVideoController.setVolume(0);
      await _bgVideoController.play();
      if (mounted) setState(() {});
    } catch (e) {
      debugPrint("Video bg error: $e");
    }
  }

  // ═══════════════════════════════════════════════════════════════
  //  LOGIC
  // ═══════════════════════════════════════════════════════════════
  Future<void> initLogin() async {
    androidId = await getAndroidId();
    final prefs = await SharedPreferences.getInstance();
    final savedUser = prefs.getString("username");
    final savedPass = prefs.getString("password");
    final savedKey = prefs.getString("key");

    if (savedUser != null && savedPass != null && savedKey != null) {
      final uri = Uri.parse(
          "$baseUrl/myInfo?username=$savedUser&password=$savedPass&androidId=$androidId&key=$savedKey");
      try {
        final res = await http.get(uri);
        final data = jsonDecode(res.body);
        if (data['valid'] == true && mounted) {
          _goToDashboard(data, savedUser, savedPass);
        }
      } catch (_) {}
    }
  }

  Future<String> getAndroidId() async {
    final deviceInfo = DeviceInfoPlugin();
    final android = await deviceInfo.androidInfo;
    return android.id;
  }

  Future<void> login() async {
    if (!_formKey.currentState!.validate()) return;

    final username = userController.text.trim();
    final password = passController.text.trim();
    setState(() => isLoading = true);

    try {
      final validate = await http.post(
        Uri.parse("$baseUrl/validate"),
        body: {
          "username": username,
          "password": password,
          "androidId": androidId ?? "unknown_device",
        },
      );
      final validData = jsonDecode(validate.body);

      if (validData['expired'] == true) {
        _showPopup(
          title: "Access Expired",
          message: "Masa akses Anda telah habis.\nSilakan perpanjang akses.",
          showContact: true,
        );
      } else if (validData['valid'] != true) {
        final String errorMsg = (validData['message'] ?? "").toLowerCase();
        if (errorMsg.contains("perangkat") ||
            errorMsg.contains("device") ||
            errorMsg.contains("another")) {
          _showPopup(
            title: "Sesi Aktif",
            message:
                "Akun ini sedang login di perangkat lain.\nSilakan logout di perangkat lama.",
          );
        } else {
          _showPopup(
            title: "Login Gagal",
            message: "Username atau password salah.",
          );
        }
      } else {
        final prefs = await SharedPreferences.getInstance();
        prefs.setString("username", username);
        prefs.setString("password", password);
        prefs.setString("key", validData['key']);
        _goToDashboard(validData, username, password);
      }
    } catch (e) {
      _showPopup(
        title: "Connection Error",
        message: "Gagal terhubung ke server.",
      );
    }

    if (mounted) setState(() => isLoading = false);
  }

  void _goToDashboard(dynamic data, String username, String password) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => SplashVideoPage(
          nextPage: DashboardPage(
            username: username,
            password: password,
            role: data['role'],
            sessionKey: data['key'],
            expiredDate: data['expiredDate'],
            listBug: (data['listBug'] as List? ?? [])
                .map((e) => Map<String, dynamic>.from(e as Map))
                .toList(),
            listDoos: (data['listDDoS'] as List? ?? [])
                .map((e) => Map<String, dynamic>.from(e as Map))
                .toList(),
            news: (data['news'] as List? ?? [])
                .map((e) => Map<String, dynamic>.from(e as Map))
                .toList(),
            uid: data['uid'],
          ),
        ),
      ),
    );
  }

  void _showPopup({
    required String title,
    required String message,
    bool showContact = false,
  }) {
    final bool isError = title.toLowerCase().contains("gagal") ||
        title.toLowerCase().contains("expired") ||
        title.toLowerCase().contains("error");

    CustomPopup.show(
      context,
      title: title,
      message: message,
      icon: isError ? Icons.error_outline : Icons.info_outline,
      iconColor: isError ? NC.errorRed : NC.textWhite,
      cancelText: showContact ? "Contact Admin" : null,
      onCancel: showContact
          ? () async {
              await launchUrl(Uri.parse("https://t.me/hann_xd"),
                  mode: LaunchMode.externalApplication);
            }
          : null,
      confirmText: "Close",
    );
  }

  @override
  void dispose() {
    _bgVideoController.dispose();
    _fadeController.dispose();
    userController.dispose();
    passController.dispose();
    super.dispose();
  }

  // ═══════════════════════════════════════════════════════════════
  //  BUILD
  // ═══════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NC.bgBlack,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ─── BACKGROUND VIDEO ───
          if (_bgVideoController.value.isInitialized)
            FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _bgVideoController.value.size.width,
                height: _bgVideoController.value.size.height,
                child: VideoPlayer(_bgVideoController),
              ),
            )
          else
            Container(color: NC.bgBlack),

          // ─── DARK OVERLAY ───
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.75),
                  Colors.black.withValues(alpha: 0.55),
                  Colors.black.withValues(alpha: 0.85),
                ],
              ),
            ),
          ),

          // ─── CONTENT ───
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: Center(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 20),

                        // ─── TITLE ZERO ───
                        _buildTitle(),
                        const SizedBox(height: 10),
                        _buildSubtitleChip(),
                        const SizedBox(height: 30),

                        // ─── BANNER zero.jpg ───
                        _buildBanner(),
                        const SizedBox(height: 28),

                        // ─── FORM ───
                        _buildForm(),

                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //  TITLE ZERO
  // ═══════════════════════════════════════════════════════════════
  Widget _buildTitle() {
    return const Text(
      'ZERO',
      style: TextStyle(
        color: NC.textWhite,
        fontSize: 44,
        fontWeight: FontWeight.w900,
        letterSpacing: 8,
        height: 1.0,
      ),
    );
  }

  Widget _buildSubtitleChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: BoxDecoration(
        color: NC.glassDark,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: NC.borderMid, width: 1),
      ),
      child: const Text(
        'APK BUG X SADAP',
        style: TextStyle(
          color: NC.textWhite,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 3,
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //  BANNER zero.jpg
  // ═══════════════════════════════════════════════════════════════
  Widget _buildBanner() {
    return Container(
      height: 180,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: NC.borderSoft, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.6),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Image.asset(
          'assets/images/zero.jpg',
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: NC.glassDark,
            child: const Center(
              child: Icon(Icons.image_outlined,
                  color: NC.textMuted, size: 48),
            ),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //  FORM
  // ═══════════════════════════════════════════════════════════════
  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          // Username
          _buildGlassInput(
            controller: userController,
            hint: "USERNAME",
            icon: Icons.person_outline_rounded,
            validator: (v) =>
                (v == null || v.isEmpty) ? 'Username wajib diisi' : null,
          ),
          const SizedBox(height: 14),

          // Password
          _buildGlassInput(
            controller: passController,
            hint: "PASSWORD",
            icon: Icons.lock_outline_rounded,
            obscure: _obscurePassword,
            validator: (v) =>
                (v == null || v.isEmpty) ? 'Password wajib diisi' : null,
            suffix: GestureDetector(
              onTap: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
              child: Container(
                margin: const EdgeInsets.all(10),
                child: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: NC.textDim,
                  size: 20,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Login button
          _buildLoginButton(),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //  GLASS INPUT
  // ═══════════════════════════════════════════════════════════════
  Widget _buildGlassInput({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    Widget? suffix,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: NC.glassDark,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: NC.borderSoft, width: 1),
      ),
      child: TextFormField(
        controller: controller,
        obscureText: obscure,
        validator: validator,
        style: const TextStyle(
          color: NC.textWhite,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          letterSpacing: 1.5,
        ),
        cursorColor: NC.textWhite,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            color: NC.textMuted,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            letterSpacing: 2,
          ),
          prefixIcon: Icon(icon, color: NC.textDim, size: 20),
          suffixIcon: suffix,
          errorStyle: const TextStyle(
            color: NC.errorRed,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //  LOGIN BUTTON — Putih clean
  // ═══════════════════════════════════════════════════════════════
  Widget _buildLoginButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: isLoading ? null : login,
        style: ElevatedButton.styleFrom(
          backgroundColor: NC.textWhite,
          foregroundColor: Colors.black,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                ),
              )
            : const Text(
                "LOGIN",
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 4,
                ),
              ),
      ),
    );
  }
}