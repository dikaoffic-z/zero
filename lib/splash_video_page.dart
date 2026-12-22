import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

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
  static const accentSilver  = Color(0xFFE0E0E8);
}

class SplashVideoPage extends StatefulWidget {
  final Widget nextPage;

  const SplashVideoPage({super.key, required this.nextPage});

  @override
  State<SplashVideoPage> createState() => _SplashVideoPageState();
}

class _SplashVideoPageState extends State<SplashVideoPage>
    with TickerProviderStateMixin {
  late VideoPlayerController _controller;
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.3, end: 1.0).animate(
        CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    _controller = VideoPlayerController.asset('assets/videos/splash.mp4')
      ..initialize().then((_) {
        if (!mounted) return;
        setState(() {});
        _controller.setVolume(1.0);
        _controller.play();
        _controller.addListener(() {
          if (_controller.value.position >= _controller.value.duration) {
            _navigateToNextPage();
          }
        });
      });
  }

  void _navigateToNextPage() {
    if (_isNavigating) return;
    _isNavigating = true;
    _controller.pause();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => widget.nextPage),
    );
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LG.bgMain,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ═══════════════════════════════════════════════════
          //  VIDEO
          // ═══════════════════════════════════════════════════
          if (_controller.value.isInitialized)
            FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _controller.value.size.width,
                height: _controller.value.size.height,
                child: VideoPlayer(_controller),
              ),
            )
          else
            Container(
              color: LG.bgMain,
              child: const Center(
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(LG.textPrimary),
                  ),
                ),
              ),
            ),

          // ═══════════════════════════════════════════════════
          //  AMBIENT BLOBS
          // ═══════════════════════════════════════════════════
          Positioned(
            top: -100,
            right: -80,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.white.withValues(alpha: 0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -120,
            left: -100,
            child: Container(
              width: 340,
              height: 340,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.white.withValues(alpha: 0.05),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // ═══════════════════════════════════════════════════
          //  GRADIENT OVERLAY BAWAH
          // ═══════════════════════════════════════════════════
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: 280,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.5),
                    Colors.black.withValues(alpha: 0.95),
                  ],
                ),
              ),
            ),
          ),

          // ═══════════════════════════════════════════════════
          //  GRADIENT OVERLAY ATAS
          // ═══════════════════════════════════════════════════
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: Container(
              height: 180,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.80),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // ═══════════════════════════════════════════════════
          //  LOADING BADGE (KIRI ATAS)
          // ═══════════════════════════════════════════════════
          Positioned(
            top: MediaQuery.of(context).padding.top + 22,
            left: 20,
            child: _buildLoadingBadge(),
          ),

          // ═══════════════════════════════════════════════════
          //  SKIP BUTTON (KANAN ATAS)
          // ═══════════════════════════════════════════════════
          Positioned(
            top: MediaQuery.of(context).padding.top + 18,
            right: 20,
            child: _buildSkipButton(),
          ),

          // ═══════════════════════════════════════════════════
          //  BRAND TEXT (TENGAH BAWAH — TANPA CARD)
          // ═══════════════════════════════════════════════════
          Positioned(
            bottom: MediaQuery.of(context).size.height * 0.14,
            left: 0,
            right: 0,
            child: Center(child: _buildBrandText()),
          ),

          // ═══════════════════════════════════════════════════
          //  FOOTER TEXT
          // ═══════════════════════════════════════════════════
          Positioned(
            bottom: 26,
            left: 0,
            right: 0,
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shield_outlined,
                    color: LG.textSecondary.withValues(alpha: 0.8),
                    size: 12,
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    "SECURE CONNECTION · ENCRYPTED",
                    style: TextStyle(
                      color: LG.textSecondary,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  //  BRAND TEXT — POLOS TANPA CARD
  // ═══════════════════════════════════════════════════════════
  Widget _buildBrandText() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ─── JUDUL ZERO ───
        // Text dengan gradient + glow shadow
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFFFFF),
              Color(0xFFE0E0E8),
              Color(0xFFB0B0B8),
            ],
            stops: [0.0, 0.5, 1.0],
          ).createShader(bounds),
          child: const Text(
            'ZERO',
            style: TextStyle(
              color: Colors.white,
              fontSize: 56,
              fontWeight: FontWeight.w900,
              letterSpacing: 12,
              height: 1.0,
              shadows: [
                // Glow putih lembut
                Shadow(
                  blurRadius: 30,
                  color: Color(0x88FFFFFF),
                  offset: Offset(0, 0),
                ),
                // Shadow hitam tegas
                Shadow(
                  blurRadius: 15,
                  color: Color(0xCC000000),
                  offset: Offset(0, 4),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),

        // ─── SUBTITLE PROJECT dengan garis ───
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 30,
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    Colors.white.withValues(alpha: 0.6),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'PROJECT',
              style: TextStyle(
                color: Color(0xFFE0E0E8),
                fontSize: 13,
                fontWeight: FontWeight.w800,
                letterSpacing: 8,
                shadows: [
                  Shadow(
                    blurRadius: 10,
                    color: Color(0xAA000000),
                    offset: Offset(0, 2),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 30,
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withValues(alpha: 0.6),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════
  //  LOADING BADGE
  // ═══════════════════════════════════════════════════════════
  Widget _buildLoadingBadge() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.15),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedBuilder(
                animation: _pulseAnim,
                builder: (_, __) => Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: Colors.white
                        .withValues(alpha: 0.3 + _pulseAnim.value * 0.7),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white.withValues(alpha: 0.4),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 7),
              const Text(
                'LOADING',
                style: TextStyle(
                  color: LG.textPrimary,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  //  SKIP BUTTON
  // ═══════════════════════════════════════════════════════════
  Widget _buildSkipButton() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _navigateToNextPage,
            borderRadius: BorderRadius.circular(26),
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 28, vertical: 15),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: 0.18),
                    Colors.white.withValues(alpha: 0.06),
                  ],
                ),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.25),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'SKIP',
                    style: TextStyle(
                      color: LG.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3,
                    ),
                  ),
                  SizedBox(width: 10),
                  Icon(
                    Icons.skip_next_rounded,
                    color: LG.textPrimary,
                    size: 22,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}