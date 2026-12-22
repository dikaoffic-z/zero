import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'login_page.dart';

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
  static const accentBlue    = Color(0xFF8AB4FF);
  static const accentGreen   = Color(0xFF86EFAC);
  static const accentRed     = Color(0xFFFF8A8A);
  static const accentPink    = Color(0xFFFFA8C8);
  static const accentCyan    = Color(0xFF7DE0E0);
}

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  late VideoPlayerController _videoController;
  bool _isInitialized = false;
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    _initVideo();
  }

  // ═══════════════════════════════════════════════════════════
  //  BACKGROUND VIDEO — PAKAI SUARA
  // ═══════════════════════════════════════════════════════════
  void _initVideo() async {
    _videoController = VideoPlayerController.asset('assets/videos/bg.mp4');

    try {
      await _videoController.initialize();
      await _videoController.setLooping(true);
      await _videoController.setVolume(1.0); // ← SUARA NYALA
      await _videoController.play();

      if (mounted) setState(() => _isInitialized = true);
    } catch (e) {
      debugPrint("Video init error: $e");
    }
  }

  // ═══════════════════════════════════════════════════════════
  //  NAVIGATE TO LOGIN — MATIIN SUARA VIDEO
  // ═══════════════════════════════════════════════════════════
  void _goToLogin() async {
    if (_isNavigating) return;
    _isNavigating = true;

    // Matiin suara video sebelum pindah
    try {
      await _videoController.setVolume(0.0);
      await _videoController.pause();
    } catch (_) {}

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const LoginPage(),
        transitionDuration: const Duration(milliseconds: 500),
        transitionsBuilder: (_, anim, __, child) {
          return FadeTransition(opacity: anim, child: child);
        },
      ),
    );
  }

  Future<void> _openUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      debugPrint("Could not launch $uri");
    }
  }

  @override
  void dispose() {
    _videoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ═══════════════════════════════════════════════════
          //  BACKGROUND VIDEO
          // ═══════════════════════════════════════════════════
          if (_isInitialized)
            FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _videoController.value.size.width,
                height: _videoController.value.size.height,
                child: VideoPlayer(_videoController),
              ),
            )
          else
            Container(color: Colors.black),

          // ═══════════════════════════════════════════════════
          //  DARK OVERLAY GRADIENT
          // ═══════════════════════════════════════════════════
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.30),
                  Colors.black.withValues(alpha: 0.50),
                  Colors.black.withValues(alpha: 0.85),
                ],
                stops: const [0.0, 0.45, 1.0],
              ),
            ),
          ),

          // ═══════════════════════════════════════════════════
          //  CONTENT
          // ═══════════════════════════════════════════════════
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // ─── LOGO ───
                  _buildLogo(),
                  const SizedBox(height: 24),

                  // ─── TITLE ───
                  const Text(
                    'WELCOME BACK',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // ─── TAGLINE ───
                  const Text(
                    'Premium tools for your digital needs.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.5,
                    ),
                  ),

                  const SizedBox(height: 28),

                  // ─── 3 FEATURE CHIPS ───
                  _buildFeatureChips(),

                  const SizedBox(height: 16),

                  // ─── SOSMED BUTTONS ───
                  _buildSocialButtons(),

                  const SizedBox(height: 16),

                  // ─── POWERED BY ───
                  const Text(
                    'Powered by ZERO',
                    style: TextStyle(
                      color: Colors.white38,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ─── CHECK PRICING ───
                  _buildPricingButton(),

                  const SizedBox(height: 12),

                  // ─── SIGN IN NOW ───
                  _buildSignInButton(),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  //  LOGO — CIRCLE GLASS
  // ═══════════════════════════════════════════════════════════
  Widget _buildLogo() {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.black.withValues(alpha: 0.5),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.30),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.10),
            blurRadius: 30,
            spreadRadius: 2,
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/images/logo.png',
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Icon(
            Icons.bolt_rounded,
            color: Colors.white,
            size: 44,
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  //  3 FEATURE CHIPS — FAST, SAFE, 24/7
  // ═══════════════════════════════════════════════════════════
  Widget _buildFeatureChips() {
    return Row(
      children: [
        Expanded(
          child: _featureChip(
            icon: Icons.flash_on_rounded,
            label: 'Fast',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _featureChip(
            icon: Icons.shield_rounded,
            label: 'Safe',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _featureChip(
            icon: Icons.support_agent_rounded,
            label: '24/7',
          ),
        ),
      ],
    );
  }

  Widget _featureChip({
    required IconData icon,
    required String label,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.18),
              width: 1,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: Colors.white, size: 22),
              const SizedBox(height: 6),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  //  SOSMED BUTTONS — TELEGRAM + TIKTOK
  // ═══════════════════════════════════════════════════════════
  Widget _buildSocialButtons() {
    return Row(
      children: [
        Expanded(
          child: _socialButton(
            icon: FontAwesomeIcons.telegram,
            label: 'Telegram',
            url: 'https://t.me/kyzxkanz_md',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _socialButton(
            icon: FontAwesomeIcons.tiktok,
            label: 'TikTok',
            url: 'https://www.tiktok.com/@vinzvip',
          ),
        ),
      ],
    );
  }

  Widget _socialButton({
    required IconData icon,
    required String label,
    required String url,
  }) {
    return GestureDetector(
      onTap: () => _openUrl(url),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.18),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FaIcon(icon, color: Colors.white, size: 16),
                const SizedBox(width: 10),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  //  CHECK PRICING BUTTON — KE TELEGRAM
  // ═══════════════════════════════════════════════════════════
  Widget _buildPricingButton() {
    return GestureDetector(
      onTap: () => _openUrl('https://t.me/kyzxkanz_md'),
      child: Container(
        width: double.infinity,
        height: 54,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.25),
            width: 1.2,
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.work_outline_rounded,
                color: Colors.white, size: 18),
            SizedBox(width: 10),
            Text(
              'Check Pricing',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  //  SIGN IN NOW BUTTON — KE LOGIN PAGE
  // ═══════════════════════════════════════════════════════════
  Widget _buildSignInButton() {
    return GestureDetector(
      onTap: _goToLogin,
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.20),
              blurRadius: 20,
            ),
          ],
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Sign In Now',
              style: TextStyle(
                color: Colors.black,
                fontSize: 15,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
            SizedBox(width: 8),
            Icon(Icons.arrow_forward_rounded,
                color: Colors.black, size: 18),
          ],
        ),
      ),
    );
  }
}