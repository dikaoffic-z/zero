import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/status.dart' as status;
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

// Import halaman lain
import 'admin_page.dart';
import 'owner_page.dart';
import 'home_page.dart';
import 'seller_page.dart';
import 'tools_gateway.dart';
import 'landing_page.dart';
import 'bug_sender.dart';
import 'contact_page.dart';
import 'profile_page.dart';
import 'riwayat_page.dart';
import 'info_page.dart';
import 'partner_page.dart';
import 'moderator_page.dart';
import 'control_panel.dart';
import 'widgets/custom_popup.dart';

// ═══════════════════════════════════════════════════════════════
//  LIQUID GLASS PALETTE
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
  static const accentGold    = Color(0xFFFFD34D);
  static const accentRed     = Color(0xFFFF8A8A);
  static const accentBlue    = Color(0xFF8AB4FF);
  static const accentGreen   = Color(0xFF86EFAC);
  static const accentPurple  = Color(0xFFB8A0FF);
  static const accentPink    = Color(0xFFFFA8C8);
}

// ═══════════════════════════════════════════════════════════════
//  DASHBOARD PAGE
// ═══════════════════════════════════════════════════════════════
class DashboardPage extends StatefulWidget {
  final String username;
  final String password;
  final String role;
  final String expiredDate;
  final String sessionKey;
  final List<Map<String, dynamic>> listBug;
  final List<Map<String, dynamic>> listDoos;
  final List<dynamic> news;
  final String? uid;

  const DashboardPage({
    super.key,
    required this.username,
    required this.password,
    required this.role,
    required this.expiredDate,
    required this.listBug,
    required this.listDoos,
    required this.sessionKey,
    required this.news,
    this.uid,
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  late WebSocketChannel channel;

  late String sessionKey;
  late String username;
  late String password;
  late String role;
  late String expiredDate;
  late List<Map<String, dynamic>> listBug;
  late List<Map<String, dynamic>> listDoos;
  late List<dynamic> newsList;
  late String? uid;

  String androidId = "unknown";
  String deviceName = "Unknown Device";
  File? _profileImage;

  int _bottomNavIndex = 0;
  Widget _selectedPage = const Placeholder();

  int onlineUsers = 0;
  int activeConnections = 0;

  late PageController _newsPageController;
  double _currentNewsPage = 0.0;
  Timer? _newsTimer;

  // ─── BATTERY & TIME STATE ───
  final Battery _battery = Battery();
  int batteryLevel = 0;
  bool isCharging = false;
  Timer? _clockTimer;
  DateTime _now = DateTime.now();

  // ─── VIDEO CONTROLLERS ───
  VideoPlayerController? _bannerVideoController;

  @override
  void initState() {
    super.initState();

    sessionKey = widget.sessionKey;
    username = widget.username;
    password = widget.password;
    role = widget.role;
    expiredDate = widget.expiredDate;
    listBug = widget.listBug;
    listDoos = widget.listDoos;
    newsList = widget.news;
    uid = widget.uid;

    _initBannerVideo();
    _initNewsBanner();
    _initDeviceInfo();
    _initBatteryMonitor();
    _initClock();

    _selectedPage = _buildHomePage();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 450),
      vsync: this,
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _controller.forward();

    _initAndroidIdAndConnect();
    _loadProfileImage();
  }

  // ═══════════════════════════════════════════════════════════
  //  INIT DEVICE INFO (NAMA DEVICE + BATTERY)
  // ═══════════════════════════════════════════════════════════
  Future<void> _initDeviceInfo() async {
    try {
      final deviceInfo = await DeviceInfoPlugin().androidInfo;
      if (mounted) {
        setState(() {
          deviceName = "${deviceInfo.brand} ${deviceInfo.model}";
        });
      }
    } catch (_) {
      if (mounted) setState(() => deviceName = "Unknown Device");
    }
  }

  // ═══════════════════════════════════════════════════════════
  //  BATTERY MONITOR
  // ═══════════════════════════════════════════════════════════
  void _initBatteryMonitor() async {
    // Ambil level awal
    try {
      final level = await _battery.batteryLevel;
      final state = await _battery.batteryState;
      if (mounted) {
        setState(() {
          batteryLevel = level;
          isCharging = state == BatteryState.charging ||
              state == BatteryState.full;
        });
      }
    } catch (_) {}

    // Listen perubahan
    _battery.onBatteryStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          isCharging = state == BatteryState.charging ||
              state == BatteryState.full;
        });
      }
    });

    // Update tiap 30 detik
    Timer.periodic(const Duration(seconds: 30), (_) async {
      try {
        final level = await _battery.batteryLevel;
        if (mounted) setState(() => batteryLevel = level);
      } catch (_) {}
    });
  }

  // ═══════════════════════════════════════════════════════════
  //  CLOCK — UPDATE PER DETIK
  // ═══════════════════════════════════════════════════════════
  void _initClock() {
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  // ═══════════════════════════════════════════════════════════
  //  BANNER VIDEO (MUTED + AUTO LOOP)
  // ═══════════════════════════════════════════════════════════
  void _initBannerVideo() async {
    _bannerVideoController =
        VideoPlayerController.asset('assets/videos/banner.mp4')
          ..initialize().then((_) {
            if (!mounted) return;
            setState(() {});
            _bannerVideoController?.setVolume(0);
            _bannerVideoController?.setLooping(true);   // ← LOOP
            _bannerVideoController?.play();
            // Force play kalau berenti (jaga-jaga)
            _bannerVideoController?.addListener(_bannerListener);
          }).catchError((_) {});
  }

  void _bannerListener() {
    if (_bannerVideoController == null) return;
    final ctrl = _bannerVideoController!;
    // Kalau udah selesai tapi looping gagal, restart manual
    if (ctrl.value.isInitialized &&
        !ctrl.value.isPlaying &&
        ctrl.value.position >= ctrl.value.duration) {
      ctrl.seekTo(Duration.zero);
      ctrl.play();
    }
  }

  void _initNewsBanner() {
    _newsPageController =
        PageController(initialPage: 0, viewportFraction: 0.9);
    _newsPageController.addListener(() {
      if (_newsPageController.hasClients && _newsPageController.page != null) {
        _currentNewsPage = _newsPageController.page!;
      }
    });

    if (newsList.isNotEmpty) {
      _newsTimer = Timer.periodic(const Duration(seconds: 5), (Timer timer) {
        if (_newsPageController.hasClients) {
          int targetIndex = (_currentNewsPage + 1).round() % newsList.length;
          _newsPageController.animateToPage(
            targetIndex,
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeInOut,
          );
        }
      });
    }
  }

  Future<void> _loadProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    final imagePath = prefs.getString('profile_image_$username');
    if (imagePath != null && imagePath.isNotEmpty && mounted) {
      setState(() => _profileImage = File(imagePath));
    }
  }

  Future<void> _initAndroidIdAndConnect() async {
    final deviceInfo = await DeviceInfoPlugin().androidInfo;
    androidId = deviceInfo.id;
    _connectToWebSocket();
  }

  void _connectToWebSocket() {
    try {
      channel = WebSocketChannel.connect(
        Uri.parse('ws://panel.pterodactyl.cloud:4569'),
      );
      channel.sink.add(jsonEncode({
        "type": "validate",
        "key": sessionKey,
        "androidId": androidId,
      }));
      channel.sink.add(jsonEncode({"type": "stats"}));

      channel.stream.listen((event) {
        final data = jsonDecode(event);
        if (data['type'] == 'myInfo') {
          if (data['valid'] == false) {
            if (data['reason'] == 'androidIdMismatch') {
              _handleInvalidSession(
                  "Akun ini sudah login di perangkat lain.");
            } else if (data['reason'] == 'keyInvalid') {
              _handleInvalidSession(
                  "Key tidak valid. Silakan login ulang.");
            }
          }
        }
        if (data['type'] == 'stats') {
          if (mounted) {
            setState(() {
              onlineUsers = data['onlineUsers'] ?? 0;
              activeConnections = data['activeConnections'] ?? 0;
            });
          }
        }
      });
    } catch (e) {
      debugPrint('Failed to connect WebSocket: $e');
    }
  }

  Future<void> _openUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception("Could not launch $uri");
    }
  }

  void _handleInvalidSession(String message) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    if (!mounted) return;
    CustomPopup.show(
      context,
      title: "Session Expired",
      message: message,
      icon: Icons.error_outline,
      iconColor: LG.accentRed,
      confirmText: "OK",
      onConfirm: () {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LandingPage()),
          (route) => false,
        );
      },
    );
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LandingPage()),
      (route) => false,
    );
  }

  void _onBottomNavTapped(int index) {
    if (index == 1) {
      _showWhatsAppMenu();
      return;
    }
    setState(() {
      _bottomNavIndex = index;
      if (index == 0) {
        _selectedPage = _buildHomePage();
      } else if (index == 2) {
        _selectedPage = InfoPage(sessionKey: sessionKey);
      } else if (index == 3) {
        _selectedPage = ToolsPage(
          sessionKey: sessionKey,
          userRole: role,
          listDoos: listDoos,
        );
      } else if (index == 4) {
        _selectedPage = const ControlPanelPage();
      }
    });
  }

  // ═══════════════════════════════════════════════════════════
  //  WHATSAPP MENU
  // ═══════════════════════════════════════════════════════════
  void _showWhatsAppMenu() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (context) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
          child: Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            insetPadding: const EdgeInsets.symmetric(horizontal: 24),
            child: TweenAnimationBuilder(
              duration: const Duration(milliseconds: 400),
              tween: Tween<double>(begin: 0.85, end: 1.0),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return Transform.scale(
                  scale: value,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
                      child: Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white.withValues(alpha: 0.12),
                              Colors.white.withValues(alpha: 0.04),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.18),
                            width: 1.2,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 70,
                              height: 70,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Colors.white.withValues(alpha: 0.18),
                                    Colors.white.withValues(alpha: 0.05),
                                  ],
                                ),
                                border: Border.all(
                                  color:
                                      Colors.white.withValues(alpha: 0.22),
                                  width: 1.2,
                                ),
                              ),
                              child: const Center(
                                child: Icon(
                                  FontAwesomeIcons.whatsapp,
                                  size: 30,
                                  color: LG.accentGreen,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              "WHATSAPP HUB",
                              style: TextStyle(
                                color: LG.textPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 2,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              "Pilih aksi di bawah",
                              style: TextStyle(
                                color: LG.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 22),
                            _buildWhatsAppOption(
                              icon: Icons.bug_report_rounded,
                              color: LG.accentRed,
                              title: "WhatsApp Crash",
                              subtitle: "Kirim payload & crash code",
                              onTap: () {
                                Navigator.pop(context);
                                setState(() {
                                  _bottomNavIndex = 1;
                                  _selectedPage = HomePage(
                                    username: username,
                                    password: password,
                                    listBug: listBug,
                                    role: role,
                                    expiredDate: expiredDate,
                                    sessionKey: sessionKey,
                                  );
                                });
                              },
                            ),
                            const SizedBox(height: 10),
                            _buildWhatsAppOption(
                              icon: Icons.devices_rounded,
                              color: LG.accentBlue,
                              title: "Manage Sender",
                              subtitle: "Pair device & manage session",
                              onTap: () {
                                Navigator.pop(context);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => BugSenderPage(
                                      sessionKey: sessionKey,
                                      username: username,
                                      role: role,
                                    ),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 18),
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: TextButton(
                                onPressed: () => Navigator.pop(context),
                                style: TextButton.styleFrom(
                                  foregroundColor: LG.textPrimary,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    side: BorderSide(
                                      color: Colors.white
                                          .withValues(alpha: 0.15),
                                      width: 1,
                                    ),
                                  ),
                                ),
                                child: const Text(
                                  "TUTUP",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildWhatsAppOption({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.12),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.08),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.15),
                        width: 1,
                      ),
                    ),
                    child: Icon(icon, color: color, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: LG.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            color: LG.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios,
                    color: LG.textDim,
                    size: 12,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _onSidebarTabSelected(int index) {
    setState(() {
      if (index == 1) {
        _selectedPage = SellerPage(keyToken: sessionKey);
      } else if (index == 2) {
        _selectedPage = AdminPage(sessionKey: sessionKey);
      } else if (index == 3) {
        _selectedPage = OwnerPage(sessionKey: sessionKey, username: username);
      } else if (index == 4) {
        _selectedPage = PartnerPage(sessionKey: sessionKey, username: username);
      } else if (index == 5) {
        _selectedPage = ModeratorPage(
          sessionKey: sessionKey,
          username: username,
        );
      }
    });
    Navigator.pop(context);
  }

  // ═══════════════════════════════════════════════════════════
  //  HOME PAGE — LAYOUT COMPACT
  // ═══════════════════════════════════════════════════════════
  Widget _buildHomePage() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 14.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 6),

          // ── BANNER VIDEO + PROFILE (DINAMIS) ──
          _buildBannerWithProfile(),
          const SizedBox(height: 10),

          // ── STATISTIK STRIP (COMPACT) ──
          _buildStatStrip(),
          const SizedBox(height: 12),

          // ── QUICK MENU GRID ──
          _buildSectionTitle("QUICK MENU"),
          const SizedBox(height: 8),
          _buildQuickMenuGrid(),
          const SizedBox(height: 12),

          // ── JADWAL SHOLAT ──
          _buildSectionTitle("JADWAL SHOLAT"),
          const SizedBox(height: 8),
          _buildPrayerCard(),
          const SizedBox(height: 12),

          // ── MARKET ──
          _buildSectionTitle("MARKET"),
          const SizedBox(height: 8),
          _buildMarketCard(),
          const SizedBox(height: 12),

          // ── NEWS ──
          if (newsList.isNotEmpty) ...[
            _buildSectionTitle("LATEST NEWS"),
            const SizedBox(height: 8),
            _buildNewsSlider(),
            const SizedBox(height: 12),
          ],

          const SizedBox(height: 110),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  //  STATISTIK STRIP — 3 CARD COMPACT
  // ═══════════════════════════════════════════════════════════
  Widget _buildStatStrip() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            icon: Icons.people_alt_rounded,
            iconColor: LG.accentGreen,
            label: "ONLINE",
            value: "$onlineUsers",
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatCard(
            icon: Icons.link_rounded,
            iconColor: LG.accentBlue,
            label: "SENDER",
            value: "$activeConnections",
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatCard(
            icon: Icons.access_time_rounded,
            iconColor: LG.accentGold,
            label: "EXP",
            value: expiredDate.length > 10
                ? expiredDate.substring(0, 10)
                : expiredDate,
            small: true,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    bool small = false,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.10),
                Colors.white.withValues(alpha: 0.03),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.12),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                  border: Border.all(
                    color: iconColor.withValues(alpha: 0.30),
                    width: 1,
                  ),
                ),
                child: Icon(icon, color: iconColor, size: 13),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value,
                      style: TextStyle(
                        color: LG.textPrimary,
                        fontSize: small ? 10 : 13,
                        fontWeight: FontWeight.w900,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    Text(
                      label,
                      style: const TextStyle(
                        color: LG.textSecondary,
                        fontSize: 8,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  //  SECTION TITLE
  // ═══════════════════════════════════════════════════════════
  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 16,
          decoration: BoxDecoration(
            color: LG.textPrimary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: LG.textPrimary,
            fontSize: 11,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════
  //  QUICK MENU GRID — 4x2 COMPACT
  // ═══════════════════════════════════════════════════════════
  Widget _buildQuickMenuGrid() {
    final items = [
      _QuickMenuItem(
        icon: FontAwesomeIcons.whatsapp,
        label: "WhatsApp",
        color: LG.accentGreen,
        onTap: _showWhatsAppMenu,
      ),
      _QuickMenuItem(
        icon: Icons.phone_android_rounded,
        label: "RAT",
        color: LG.accentRed,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ControlPanelPage()),
          );
        },
      ),
      _QuickMenuItem(
        icon: Icons.output_rounded,
        label: "Sender",
        color: LG.accentBlue,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BugSenderPage(
                sessionKey: sessionKey,
                username: username,
                role: role,
              ),
            ),
          );
        },
      ),
      _QuickMenuItem(
        icon: Icons.build_rounded,
        label: "Tools",
        color: LG.accentPurple,
        onTap: () => _onBottomNavTapped(3),
      ),
      _QuickMenuItem(
        icon: FontAwesomeIcons.telegram,
        label: "Telegram",
        color: LG.accentBlue,
        onTap: () => _openUrl("https://t.me/kyzxkanz_md"),
      ),
      _QuickMenuItem(
        icon: FontAwesomeIcons.tiktok,
        label: "TikTok",
        color: LG.accentPink,
        onTap: () => _openUrl("https://www.tiktok.com/@vinzvip"),
      ),
      _QuickMenuItem(
        icon: Icons.history_rounded,
        label: "Riwayat",
        color: LG.accentGold,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => RiwayatPage(
                sessionKey: sessionKey,
                role: role,
              ),
            ),
          );
        },
      ),
      _QuickMenuItem(
        icon: Icons.support_agent_rounded,
        label: "Support",
        color: LG.accentWhite,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ContactPage()),
          );
        },
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.95,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        return _buildQuickMenuCard(items[index]);
      },
    );
  }

  Widget _buildQuickMenuCard(_QuickMenuItem item) {
    return GestureDetector(
      onTap: item.onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.10),
                  Colors.white.withValues(alpha: 0.03),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.12),
                width: 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.08),
                    border: Border.all(
                      color: item.color.withValues(alpha: 0.30),
                      width: 1,
                    ),
                  ),
                  child: Center(
                    child: FaIcon(
                      item.icon,
                      color: item.color,
                      size: 14,
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  item.label,
                  style: const TextStyle(
                    color: LG.textPrimary,
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  //  JADWAL SHOLAT — COMPACT
  // ═══════════════════════════════════════════════════════════
  Widget _buildPrayerCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.symmetric(
              horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.08),
                Colors.white.withValues(alpha: 0.03),
              ],
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.12),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildPrayerItem(
                  Icons.nightlight_round_outlined, "Imsak", "04:51"),
              _buildPrayerItem(Icons.wb_twilight, "Subuh", "05:01"),
              _buildPrayerItem(
                  Icons.wb_sunny_outlined, "Dzuhur", "11:56"),
              _buildPrayerItem(Icons.brightness_5, "Ashar", "15:18"),
              _buildPrayerItem(Icons.wb_sunny, "Maghrib", "17:55"),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPrayerItem(IconData icon, String name, String time) {
    return Column(
      children: [
        Icon(icon, color: LG.accentGold, size: 14),
        const SizedBox(height: 4),
        Text(
          name,
          style: const TextStyle(
            color: LG.textSecondary,
            fontSize: 8,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          time,
          style: const TextStyle(
            color: LG.textPrimary,
            fontSize: 10,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════
  //  MARKET — COMPACT
  // ═══════════════════════════════════════════════════════════
  Widget _buildMarketCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.08),
                Colors.white.withValues(alpha: 0.03),
              ],
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.12),
              width: 1,
            ),
          ),
          child: Column(
            children: [
              _buildMarketItem(
                code: "A",
                name: "Apple inc.",
                symbol: "AAPL",
                price: "\$311.34",
                change: "+0.04%",
                sparklineData: [300, 302, 301, 305, 304, 308, 311.34],
              ),
              const SizedBox(height: 10),
              _buildMarketItem(
                code: "G",
                name: "Alphabet inc.",
                symbol: "GOOGL",
                price: "\$344.39",
                change: "+3.72%",
                sparklineData: [330, 332, 331, 335, 332, 340, 344.39],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMarketItem({
    required String code,
    required String name,
    required String symbol,
    required String price,
    required String change,
    required List<double> sparklineData,
  }) {
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.12),
              width: 1,
            ),
          ),
          child: Center(
            child: Text(
              code,
              style: const TextStyle(
                color: LG.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: const TextStyle(
                color: LG.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
            Text(
              symbol,
              style: const TextStyle(
                color: LG.textSecondary,
                fontSize: 9,
              ),
            ),
          ],
        ),
        const Spacer(),
        SizedBox(
          width: 60,
          height: 22,
          child: CustomPaint(
            painter: SparklinePainter(
              data: sparklineData,
              color: LG.accentGreen,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              price,
              style: const TextStyle(
                color: LG.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
            Text(
              change,
              style: const TextStyle(
                color: LG.accentGreen,
                fontSize: 9,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════
  //  NEWS SLIDER
  // ═══════════════════════════════════════════════════════════
  Widget _buildNewsSlider() {
    return SizedBox(
      height: 140,
      child: PageView.builder(
        controller: _newsPageController,
        itemCount: newsList.length,
        itemBuilder: (context, index) {
          final item = newsList[index];
          return Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: LG.bgSurface,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.10),
                width: 1,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (item['image'] != null &&
                      item['image'].toString().isNotEmpty)
                    NewsMedia(url: item['image'])
                  else
                    Container(
                        color: Colors.white.withValues(alpha: 0.05)),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withValues(alpha: 0.85),
                          Colors.transparent,
                        ],
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 10,
                    left: 12,
                    right: 12,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['title'] ?? 'No Title',
                          style: const TextStyle(
                            color: LG.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item['desc'] ?? '',
                          style: const TextStyle(
                            color: LG.textSecondary,
                            fontSize: 10,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  //  BANNER VIDEO + PROFILE (DINAMIS + JAM + BATTERY + DEVICE)
  // ═══════════════════════════════════════════════════════════
  Widget _buildBannerWithProfile() {
    final isOwner = role.toLowerCase() == 'owner';

    // Format jam
    final hour = _now.hour.toString().padLeft(2, '0');
    final minute = _now.minute.toString().padLeft(2, '0');

    return Container(
      height: 195,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.15),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // ── BANNER VIDEO (LOOP) ──
            if (_bannerVideoController != null &&
                _bannerVideoController!.value.isInitialized)
              FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _bannerVideoController!.value.size.width,
                  height: _bannerVideoController!.value.size.height,
                  child: VideoPlayer(_bannerVideoController!),
                ),
              )
            else
              Container(color: LG.bgSurface),

            // ── GRADIENT OVERLAY ──
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.30),
                    Colors.black.withValues(alpha: 0.80),
                  ],
                ),
              ),
            ),

            // ── TOP ROW: JAM + BATTERY ──
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: Row(
                children: [
                  // JAM
                  _buildInfoPill(
                    icon: Icons.access_time_rounded,
                    label: "$hour:$minute",
                    iconColor: LG.accentGold,
                  ),
                  const SizedBox(width: 8),
                  // BATTERY
                  _buildInfoPill(
                    icon: isCharging
                        ? Icons.battery_charging_full_rounded
                        : Icons.battery_full_rounded,
                    label: "$batteryLevel%",
                    iconColor: batteryLevel > 20
                        ? LG.accentGreen
                        : LG.accentRed,
                  ),
                  const Spacer(),
                  // ROLE CHIP
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: isOwner
                          ? LG.accentGold.withValues(alpha: 0.20)
                          : Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isOwner
                            ? LG.accentGold.withValues(alpha: 0.40)
                            : Colors.white.withValues(alpha: 0.25),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isOwner) ...[
                          Icon(Icons.workspace_premium_rounded,
                              color: LG.accentGold, size: 10),
                          const SizedBox(width: 4),
                        ],
                        Text(
                          role.toUpperCase(),
                          style: TextStyle(
                            color: isOwner
                                ? LG.accentGold
                                : LG.textPrimary,
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── BOTTOM ROW: AVATAR + USERNAME + DEVICE + EXPIRED ──
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Avatar
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withValues(alpha: 0.20),
                          Colors.white.withValues(alpha: 0.06),
                        ],
                      ),
                      border: Border.all(
                        color: isOwner
                            ? LG.accentGold.withValues(alpha: 0.60)
                            : Colors.white.withValues(alpha: 0.30),
                        width: 1.5,
                      ),
                    ),
                    child: ClipOval(
                      child: _profileImage != null
                          ? Image.file(_profileImage!, fit: BoxFit.cover)
                          : Container(
                              color: Colors.white.withValues(alpha: 0.08),
                              child: Center(
                                child: Text(
                                  username.isNotEmpty
                                      ? username[0].toUpperCase()
                                      : "?",
                                  style: const TextStyle(
                                    color: LG.textPrimary,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 10),

                  // Nama + Device + Expired
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // Nama + centang biru
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                username,
                                style: TextStyle(
                                  color: LG.textPrimary,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.3,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black.withValues(
                                          alpha: 0.8),
                                      blurRadius: 6,
                                    ),
                                  ],
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (isOwner) ...[
                              const SizedBox(width: 5),
                              Container(
                                padding: const EdgeInsets.all(2),
                                decoration: const BoxDecoration(
                                  color: Color(0xFF1DA1F2),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 10,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 3),

                        // Device name
                        Row(
                          children: [
                            const Icon(Icons.phone_android_rounded,
                                color: LG.textSecondary, size: 10),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                deviceName,
                                style: TextStyle(
                                  color: LG.textSecondary,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black.withValues(
                                          alpha: 0.6),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),

                        // Expired
                        Row(
                          children: [
                            const Icon(Icons.calendar_today_rounded,
                                color: LG.textSecondary, size: 10),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                "Exp: $expiredDate",
                                style: TextStyle(
                                  color: LG.textSecondary,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black.withValues(
                                          alpha: 0.6),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoPill({
    required IconData icon,
    required String label,
    required Color iconColor,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.40),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.20),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: iconColor, size: 11),
              const SizedBox(width: 4),
              Text(
                label,
                style: const TextStyle(
                  color: LG.textPrimary,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  //  DRAWER
  // ═══════════════════════════════════════════════════════════
  Widget _buildCustomDrawer() {
    return Drawer(
      backgroundColor: LG.bgMain,
      width: MediaQuery.of(context).size.width * 0.70,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 190,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.white.withValues(alpha: 0.08),
                  Colors.white.withValues(alpha: 0.02),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              border: Border(
                bottom: BorderSide(
                  color: Colors.white.withValues(alpha: 0.10),
                  width: 1,
                ),
              ),
            ),
            child: SafeArea(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withValues(alpha: 0.18),
                          Colors.white.withValues(alpha: 0.05),
                        ],
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.22),
                        width: 1.2,
                      ),
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/logo.png',
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.person,
                          color: LG.textPrimary,
                          size: 32,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    username.toUpperCase(),
                    style: const TextStyle(
                      color: LG.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.12),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      role.toUpperCase(),
                      style: const TextStyle(
                        color: LG.textSecondary,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Container(
              color: LG.bgMain,
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 12),
                children: [
                  if (role == "reseller")
                    _buildDrawerMenuItem(
                      icon: Icons.storefront,
                      label: "Seller Page",
                      onTap: () => _onSidebarTabSelected(1),
                    ),
                  if (role == "admin")
                    _buildDrawerMenuItem(
                      icon: Icons.admin_panel_settings,
                      label: "Admin Page",
                      onTap: () => _onSidebarTabSelected(2),
                    ),
                  if (role == "partner")
                    _buildDrawerMenuItem(
                      icon: FontAwesomeIcons.handshake,
                      label: "Partner Page",
                      onTap: () => _onSidebarTabSelected(4),
                    ),
                  if (role == "moderator")
                    _buildDrawerMenuItem(
                      icon: FontAwesomeIcons.userShield,
                      label: "Moderator Page",
                      onTap: () => _onSidebarTabSelected(5),
                    ),
                  if (role == "owner")
                    _buildDrawerMenuItem(
                      icon: Icons.workspace_premium,
                      label: "Owner Page",
                      onTap: () => _onSidebarTabSelected(3),
                    ),
                  _buildDrawerMenuItem(
                    icon: Icons.history_rounded,
                    label: "Riwayat Aktivitas",
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => RiwayatPage(
                            sessionKey: sessionKey,
                            role: role,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  _buildDrawerMenuItem(
                    icon: Icons.logout,
                    label: "Log Out",
                    isLogout: true,
                    onTap: () {
                      Navigator.pop(context);
                      _logout();
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerMenuItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isLogout = false,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isLogout
              ? [
                  LG.accentRed.withValues(alpha: 0.15),
                  LG.accentRed.withValues(alpha: 0.05),
                ]
              : [
                  Colors.white.withValues(alpha: 0.08),
                  Colors.white.withValues(alpha: 0.03),
                ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isLogout
              ? LG.accentRed.withValues(alpha: 0.3)
              : Colors.white.withValues(alpha: 0.12),
          width: 1,
        ),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.08),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.12),
              width: 1,
            ),
          ),
          child: Icon(
            icon,
            color: isLogout ? LG.accentRed : LG.textPrimary,
            size: 16,
          ),
        ),
        title: Text(
          label,
          style: TextStyle(
            color: isLogout ? LG.accentRed : LG.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        onTap: onTap,
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  //  BUILD
  // ═══════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LG.bgMain,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        leading: Builder(
          builder: (context) => IconButton(
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.12),
                  width: 1,
                ),
              ),
              child: const Icon(
                Icons.grid_view_rounded,
                color: LG.textPrimary,
                size: 18,
              ),
            ),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: const Text(
          "ZERO",
          style: TextStyle(
            color: LG.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: 2,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.headset_outlined,
              color: LG.textSecondary,
              size: 20,
            ),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ContactPage()),
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.power_settings_new,
              color: LG.accentRed,
              size: 20,
            ),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProfilePage(
                  username: username,
                  password: password,
                  role: role,
                  expiredDate: expiredDate,
                  sessionKey: sessionKey,
                  uid: uid,
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      drawer: _buildCustomDrawer(),
      body: Stack(
        children: [
          // ── BACKGROUND IMAGE bg.jpg ──
          Positioned.fill(
            child: Image.asset(
              'assets/images/bg.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: LG.bgMain),
            ),
          ),

          // ── DARK OVERLAY ──
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.70),
                    Colors.black.withValues(alpha: 0.85),
                  ],
                ),
              ),
            ),
          ),

          // ── CONTENT ──
          SafeArea(
            child: FadeTransition(
              opacity: _animation,
              child: _selectedPage,
            ),
          ),
        ],
      ),
      extendBody: true,
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.fromLTRB(14, 0, 14, 12),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.12),
                Colors.white.withValues(alpha: 0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.18),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.6),
                blurRadius: 25,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(0, Icons.grid_view_rounded, "Dash"),
              _buildNavItem(1, FontAwesomeIcons.whatsapp, "WA"),
              _buildNavItem(2, Icons.notifications_none_rounded, "Info"),
              _buildNavItem(3, Icons.grid_on_rounded, "Tools"),
              _buildNavItem(4, Icons.explore_outlined, "RAT"),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    bool isSelected = _bottomNavIndex == index;
    return InkWell(
      onTap: () => _onBottomNavTapped(index),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: isSelected ? 14 : 10,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: 0.25),
                    Colors.white.withValues(alpha: 0.10),
                  ],
                )
              : null,
          color: isSelected ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? Colors.white.withValues(alpha: 0.30)
                : Colors.transparent,
            width: 1.2,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? LG.textPrimary : LG.textSecondary,
              size: isSelected ? 20 : 18,
            ),
            if (isSelected) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: LG.textPrimary,
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _bannerVideoController?.removeListener(_bannerListener);
    _bannerVideoController?.dispose();
    _newsTimer?.cancel();
    _clockTimer?.cancel();
    _newsPageController.dispose();
    try {
      channel.sink.close(status.goingAway);
    } catch (_) {}
    _controller.dispose();
    super.dispose();
  }
}

// ═══════════════════════════════════════════════════════════════
//  HELPER CLASSES
// ═══════════════════════════════════════════════════════════════
class _QuickMenuItem {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  _QuickMenuItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
}

class NewsMedia extends StatelessWidget {
  final String url;
  const NewsMedia({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    if (url.endsWith(".mp4") ||
        url.endsWith(".webm") ||
        url.endsWith(".mov")) {
      return Container(
        color: Colors.black,
        child: const Center(
          child: Icon(
            Icons.videocam_off,
            color: LG.textSecondary,
            size: 50,
          ),
        ),
      );
    }
    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        color: Colors.white.withValues(alpha: 0.05),
        child: const Center(
          child: Icon(
            Icons.broken_image,
            color: LG.textSecondary,
          ),
        ),
      ),
    );
  }
}

class SparklinePainter extends CustomPainter {
  final List<double> data;
  final Color color;

  SparklinePainter({required this.data, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    final double dx = size.width / (data.length - 1);
    final double maxVal = data.reduce((a, b) => a > b ? a : b);
    final double minVal = data.reduce((a, b) => a < b ? a : b);
    final double range = (maxVal - minVal) == 0 ? 1 : (maxVal - minVal);

    for (int i = 0; i < data.length; i++) {
      final double x = i * dx;
      final double y =
          size.height - ((data[i] - minVal) / range) * (size.height - 4) - 2;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}