import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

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
  static const accentPurple  = Color(0xFFB8A0FF);
  static const accentGold    = Color(0xFFFFD34D);
}

class NikCheckerPage extends StatefulWidget {
  const NikCheckerPage({super.key});

  @override
  State<NikCheckerPage> createState() => _NikCheckerPageState();
}

class _NikCheckerPageState extends State<NikCheckerPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _nikController = TextEditingController();
  bool _isLoading = false;
  Map<String, dynamic>? _data;
  String? _errorMessage;

  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _fadeAnimation =
        CurvedAnimation(parent: _animController, curve: Curves.easeIn);
  }

  @override
  void dispose() {
    _nikController.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _checkNik() async {
    final nik = _nikController.text.trim();
    if (nik.isEmpty) {
      setState(() {
        _errorMessage = "NIK tidak boleh kosong.";
        _data = null;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _data = null;
    });

    final url = Uri.parse(
        "https://api.siputzx.my.id/api/tools/nik-checker?nik=$nik");

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['status'] == true && json['data'] != null) {
          if (mounted) {
            setState(() {
              _data = json['data'];
              _errorMessage = null;
            });
            _animController.forward(from: 0);
          }
        } else {
          if (mounted) {
            setState(() {
              _errorMessage = "Data tidak ditemukan atau NIK tidak valid.";
            });
          }
        }
      } else {
        if (mounted) {
          setState(() {
            _errorMessage = "Gagal mengambil data dari server.";
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = "Terjadi kesalahan: $e";
        });
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ═══════════════════════════════════════════════════════════
  //  CATEGORY CARD — GLASS
  // ═══════════════════════════════════════════════════════════
  Widget _buildCategoryCard({
    required String title,
    required IconData icon,
    required Color accent,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.08),
                  Colors.white.withValues(alpha: 0.03),
                ],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.12),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    border: Border(
                      bottom: BorderSide(
                        color: Colors.white.withValues(alpha: 0.10),
                        width: 1,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.08),
                          border: Border.all(
                            color: accent.withValues(alpha: 0.30),
                            width: 1,
                          ),
                        ),
                        child: Icon(icon, color: accent, size: 16),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        title,
                        style: const TextStyle(
                          color: LG.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
                // Content
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(children: children),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  //  INFO ROW — GLASS
  // ═══════════════════════════════════════════════════════════
  Widget _buildInteractiveInfoRow({
    required String label,
    required String? value,
    IconData copyIcon = Icons.copy_rounded,
    VoidCallback? onCopy,
  }) {
    if (value == null || value.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.08),
                width: 1,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          color: LG.textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        value,
                        style: const TextStyle(
                          color: LG.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onCopy != null) ...[
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: onCopy,
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.08),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.15),
                          width: 1,
                        ),
                      ),
                      child: Icon(copyIcon,
                          color: LG.textSecondary, size: 14),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$label disalin',
          style: const TextStyle(
            color: LG.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: LG.bgSurface,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: LG.accentGreen.withValues(alpha: 0.4),
            width: 1,
          ),
        ),
        duration: const Duration(seconds: 2),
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
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
      body: Stack(
        children: [
          // Ambient blobs
          Positioned(
            top: -100,
            right: -80,
            child: Container(
              width: 300,
              height: 300,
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
          Positioned(
            bottom: -100,
            left: -100,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.white.withValues(alpha: 0.03),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // ─── INPUT SECTION ───
                  _buildInputSection(),
                  const SizedBox(height: 16),

                  // ─── ERROR ───
                  if (_errorMessage != null) ...[
                    _buildErrorCard(_errorMessage!),
                    const SizedBox(height: 16),
                  ],

                  // ─── RESULT ───
                  if (_data != null)
                    Expanded(
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              _buildCategoryCard(
                                title: "IDENTITAS DIRI",
                                icon: Icons.person_outline_rounded,
                                accent: LG.accentBlue,
                                children: [
                                  _buildInteractiveInfoRow(
                                    label: "NIK",
                                    value: _data!["nik"]?.toString(),
                                    onCopy: () => _copyToClipboard(
                                        _data!["nik"]?.toString() ?? "",
                                        "NIK"),
                                  ),
                                  _buildInteractiveInfoRow(
                                    label: "NAMA LENGKAP",
                                    value:
                                        _data!["data"]["nama"]?.toString(),
                                    onCopy: () => _copyToClipboard(
                                        _data!["data"]["nama"]?.toString() ??
                                            "",
                                        "Nama"),
                                  ),
                                  _buildInteractiveInfoRow(
                                    label: "JENIS KELAMIN",
                                    value: _data!["data"]["kelamin"]
                                        ?.toString(),
                                  ),
                                  _buildInteractiveInfoRow(
                                    label: "TEMPAT LAHIR",
                                    value: _data!["data"]["tempat_lahir"]
                                        ?.toString(),
                                    onCopy: () => _copyToClipboard(
                                        _data!["data"]["tempat_lahir"]
                                                ?.toString() ??
                                            "",
                                        "Tempat Lahir"),
                                  ),
                                  _buildInteractiveInfoRow(
                                    label: "USIA",
                                    value:
                                        _data!["data"]["usia"]?.toString(),
                                  ),
                                ],
                              ),
                              _buildCategoryCard(
                                title: "DATA DOMISILI",
                                icon: Icons.location_on_outlined,
                                accent: LG.accentGreen,
                                children: [
                                  _buildInteractiveInfoRow(
                                    label: "PROVINSI",
                                    value: _data!["data"]["provinsi"]
                                        ?.toString(),
                                  ),
                                  _buildInteractiveInfoRow(
                                    label: "KABUPATEN/KOTA",
                                    value: _data!["data"]["kabupaten"]
                                        ?.toString(),
                                  ),
                                  _buildInteractiveInfoRow(
                                    label: "KECAMATAN",
                                    value: _data!["data"]["kecamatan"]
                                        ?.toString(),
                                  ),
                                  _buildInteractiveInfoRow(
                                    label: "KELURAHAN/DESA",
                                    value: _data!["data"]["kelurahan"]
                                        ?.toString(),
                                  ),
                                  _buildInteractiveInfoRow(
                                    label: "ALAMAT LENGKAP",
                                    value: _data!["data"]["alamat"]
                                        ?.toString(),
                                    onCopy: () => _copyToClipboard(
                                        _data!["data"]["alamat"]
                                                ?.toString() ??
                                            "",
                                        "Alamat"),
                                  ),
                                  _buildInteractiveInfoRow(
                                    label: "TPS",
                                    value: _data!["data"]["tps"]?.toString(),
                                  ),
                                ],
                              ),
                              _buildCategoryCard(
                                title: "INFORMASI TAMBAHAN",
                                icon: Icons.info_outline_rounded,
                                accent: LG.accentPurple,
                                children: [
                                  _buildInteractiveInfoRow(
                                    label: "ZODIAK",
                                    value:
                                        _data!["data"]["zodiak"]?.toString(),
                                  ),
                                  _buildInteractiveInfoRow(
                                    label: "ULTAH MENDATANG",
                                    value: _data!["data"]["ultah_mendatang"]
                                        ?.toString(),
                                  ),
                                  _buildInteractiveInfoRow(
                                    label: "PASARAN",
                                    value:
                                        _data!["data"]["pasaran"]?.toString(),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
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
  //  APP BAR
  // ═══════════════════════════════════════════════════════════
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.15),
                width: 1,
              ),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: LG.textPrimary,
              size: 16,
            ),
          ),
        ),
      ),
      leadingWidth: 60,
      centerTitle: true,
      title: const Text(
        "NIK CHECKER",
        style: TextStyle(
          color: LG.textPrimary,
          fontWeight: FontWeight.w800,
          fontSize: 15,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  //  INPUT SECTION — GLASS
  // ═══════════════════════════════════════════════════════════
  Widget _buildInputSection() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.10),
                Colors.white.withValues(alpha: 0.03),
              ],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.15),
              width: 1,
            ),
          ),
          child: Column(
            children: [
              // Input field
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.12),
                        width: 1,
                      ),
                    ),
                    child: TextField(
                      controller: _nikController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(
                        color: LG.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                      cursorColor: LG.textPrimary,
                      onSubmitted: (_) => _checkNik(),
                      decoration: InputDecoration(
                        labelText: 'Masukkan NIK',
                        labelStyle: const TextStyle(
                          color: LG.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                        hintText: 'Contoh: 5206085405880001',
                        hintStyle: const TextStyle(
                          color: LG.textDim,
                          fontSize: 12,
                        ),
                        floatingLabelStyle: const TextStyle(
                          color: LG.textPrimary,
                          fontSize: 12,
                        ),
                        suffixIcon: _isLoading
                            ? const Padding(
                                padding: EdgeInsets.all(14),
                                child: SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    color: LG.textPrimary,
                                    strokeWidth: 2,
                                  ),
                                ),
                              )
                            : null,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 16),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Check button
              GestureDetector(
                onTap: _isLoading ? null : _checkNik,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: double.infinity,
                  height: 54,
                  decoration: BoxDecoration(
                    color: Colors.white
                        .withValues(alpha: _isLoading ? 0.05 : 0.15),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _isLoading
                          ? Colors.white.withValues(alpha: 0.10)
                          : LG.accentPurple.withValues(alpha: 0.40),
                      width: 1.2,
                    ),
                    boxShadow: _isLoading
                        ? []
                        : [
                            BoxShadow(
                              color:
                                  LG.accentPurple.withValues(alpha: 0.15),
                              blurRadius: 20,
                            ),
                          ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _isLoading
                            ? Icons.hourglass_top_rounded
                            : Icons.search_rounded,
                        color:
                            _isLoading ? LG.textDim : LG.accentPurple,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        _isLoading ? 'MEMPROSES...' : 'CEK DATA NIK',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                          color: _isLoading
                              ? LG.textDim
                              : LG.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  //  ERROR CARD
  // ═══════════════════════════════════════════════════════════
  Widget _buildErrorCard(String message) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                LG.accentRed.withValues(alpha: 0.10),
                Colors.white.withValues(alpha: 0.03),
              ],
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: LG.accentRed.withValues(alpha: 0.30),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Icon(Icons.error_outline_rounded,
                  color: LG.accentRed, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: LG.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}