import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'widgets/custom_popup.dart';

// ═══════════════════════════════════════════════════════════════
//  LIQUID GLASS PALETTE — Monochrome
// ═══════════════════════════════════════════════════════════════
class LG {
  static const bgMain       = Color(0xFF0A0A0C);
  static const bgSurface    = Color(0xFF14161A);
  static const bgInput      = Color(0xFF0D0E10);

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
  static const accentGold    = Color(0xFFFFD34D);
  static const accentRed     = Color(0xFFFF8A8A);
  static const accentBlue    = Color(0xFF8AB4FF);
  static const accentGreen   = Color(0xFF86EFAC);
  static const accentPurple  = Color(0xFFB8A0FF);
  static const accentOrange  = Color(0xFFFFB86B);
}

class OwnerPage extends StatefulWidget {
  final String sessionKey;
  final String username;

  const OwnerPage({
    super.key,
    required this.sessionKey,
    required this.username,
  });

  @override
  State<OwnerPage> createState() => _OwnerPageState();
}

class _OwnerPageState extends State<OwnerPage> {
  late String sessionKey;
  List<dynamic> fullUserList = [];
  List<dynamic> filteredList = [];

  final List<String> roleOptions = [
    'moderator',
    'partner',
    'admin',
    'reseller',
    'vip',
    'member'
  ];
  String selectedRole = 'member';

  int currentPage = 1;
  int itemsPerPage = 25;

  final createUsernameController = TextEditingController();
  final createPasswordController = TextEditingController();
  final createDayController = TextEditingController();
  final deleteController = TextEditingController();
  final editUsernameController = TextEditingController();
  final editDayController = TextEditingController();

  String newUserRole = 'member';
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    sessionKey = widget.sessionKey;
    _fetchUsers();
  }

  Future<void> _fetchUsers() async {
    setState(() => isLoading = true);
    try {
      final res = await http.get(Uri.parse(
          'http://panel.pterodactyl.cloud:4569/listUsers?key=$sessionKey'));
      final data = jsonDecode(res.body);
      if (data['valid'] == true && data['authorized'] == true) {
        fullUserList = data['users'] ?? [];
        _filterAndPaginate();
      } else {
        _alert("Info", data['message'] ?? 'Gagal memuat user.');
      }
    } catch (_) {
      _alert("Error", "Gagal terhubung ke server.");
    }
    if (mounted) setState(() => isLoading = false);
  }

  void _filterAndPaginate() {
    setState(() {
      currentPage = 1;
      filteredList =
          fullUserList.where((u) => u['role'] == selectedRole).toList();
    });
  }

  List<dynamic> _getCurrentPageData() {
    final start = (currentPage - 1) * itemsPerPage;
    final end = (start + itemsPerPage);
    return filteredList.sublist(
        start, end > filteredList.length ? filteredList.length : end);
  }

  int get totalPages => (filteredList.length / itemsPerPage).ceil();

  Future<void> _deleteUser() async {
    final username = deleteController.text.trim();
    if (username.isEmpty) {
      _alert("Peringatan", "Masukkan username yang ingin dihapus.");
      return;
    }
    setState(() => isLoading = true);
    try {
      final res = await http.get(Uri.parse(
          'http://panel.pterodactyl.cloud:4569/deleteUser?key=$sessionKey&username=$username'));
      final data = jsonDecode(res.body);
      if (data['deleted'] == true) {
        _alert("Sukses", "User berhasil dihapus.");
        deleteController.clear();
        _fetchUsers();
      } else {
        _alert("Gagal", data['message'] ?? 'Gagal menghapus user.');
      }
    } catch (_) {
      _alert("Error", "Gagal menghubungi server.");
    }
    if (mounted) setState(() => isLoading = false);
  }

  Future<void> _createAccount() async {
    final u = createUsernameController.text.trim();
    final p = createPasswordController.text.trim();
    final d = createDayController.text.trim();
    if (u.isEmpty || p.isEmpty || d.isEmpty) {
      _alert("Peringatan", "Semua field wajib diisi.");
      return;
    }
    setState(() => isLoading = true);
    try {
      final url = Uri.parse(
          'http://panel.pterodactyl.cloud:4569/userAdd?key=$sessionKey&username=$u&password=$p&day=$d&role=$newUserRole');
      final res = await http.get(url);
      final data = jsonDecode(res.body);
      if (data['created'] == true) {
        _alert("Sukses",
            "Akun berhasil dibuat sebagai ${newUserRole.toUpperCase()}.");
        createUsernameController.clear();
        createPasswordController.clear();
        createDayController.clear();
        newUserRole = 'member';
        _fetchUsers();
      } else {
        _alert("Gagal", data['message'] ?? 'Gagal membuat akun.');
      }
    } catch (_) {
      _alert("Error", "Gagal menghubungi server.");
    }
    if (mounted) setState(() => isLoading = false);
  }

  Future<void> _editUser() async {
    final u = editUsernameController.text.trim();
    final d = editDayController.text.trim();
    if (u.isEmpty || d.isEmpty) {
      _alert("Peringatan", "Semua field wajib diisi.");
      return;
    }
    setState(() => isLoading = true);
    try {
      final url = Uri.parse(
          'http://panel.pterodactyl.cloud:4569/editUser?key=$sessionKey&username=$u&addDays=$d');
      final res = await http.get(url);
      final data = jsonDecode(res.body);
      if (data['edited'] == true) {
        _alert("Sukses", "Durasi berhasil diperbarui.");
        editUsernameController.clear();
        editDayController.clear();
        _fetchUsers();
      } else {
        _alert("Gagal", data['message'] ?? 'Gagal mengubah durasi.');
      }
    } catch (_) {
      _alert("Error", "Gagal menghubungi server.");
    }
    if (mounted) setState(() => isLoading = false);
  }

  void _alert(String title, String message) {
    CustomPopup.show(
      context,
      title: title,
      message: message,
      icon: title.toLowerCase().contains("sukses")
          ? Icons.check_circle_outline
          : Icons.info_outline,
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //  ROLE STYLE (tetap ada warna, tapi subtle)
  // ═══════════════════════════════════════════════════════════════
  Color _roleColor(String role) {
    switch (role.toLowerCase()) {
      case 'moderator':
        return LG.accentPurple;
      case 'partner':
        return LG.accentOrange;
      case 'admin':
        return LG.accentRed;
      case 'reseller':
        return LG.accentBlue;
      case 'vip':
        return LG.accentGold;
      case 'member':
      default:
        return LG.accentGreen;
    }
  }

  IconData _roleIcon(String role) {
    switch (role.toLowerCase()) {
      case 'moderator':
        return FontAwesomeIcons.shieldHalved;
      case 'partner':
        return FontAwesomeIcons.handshake;
      case 'admin':
        return FontAwesomeIcons.userShield;
      case 'reseller':
        return FontAwesomeIcons.store;
      case 'vip':
        return FontAwesomeIcons.crown;
      case 'member':
      default:
        return FontAwesomeIcons.user;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  //  GLASS INPUT FIELD
  // ═══════════════════════════════════════════════════════════════
  Widget _buildInput({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    TextInputType type = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: ClipRRect(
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
              controller: controller,
              keyboardType: type,
              style: const TextStyle(
                color: LG.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              cursorColor: LG.textPrimary,
              decoration: InputDecoration(
                labelText: label,
                labelStyle: const TextStyle(
                  color: LG.textSecondary,
                  fontSize: 13,
                ),
                prefixIcon:
                    Icon(icon, color: LG.textSecondary, size: 18),
                filled: false,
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
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //  BASE POPUP — LIQUID GLASS
  // ═══════════════════════════════════════════════════════════════
  Widget _buildPopup({
    required IconData icon,
    required Color iconColor,
    required String title,
    required List<Widget> children,
    required VoidCallback onConfirm,
    required String confirmLabel,
  }) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
      child: Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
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
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.6),
                    blurRadius: 40,
                    offset: const Offset(0, 15),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Icon glass circle
                    Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.white.withValues(alpha: 0.15),
                            Colors.white.withValues(alpha: 0.05),
                          ],
                        ),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.20),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: iconColor.withValues(alpha: 0.15),
                            blurRadius: 25,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Icon(icon, color: iconColor, size: 28),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: LG.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ...children,
                    const SizedBox(height: 8),
                    // Glass button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: BackdropFilter(
                          filter:
                              ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child: ElevatedButton(
                            onPressed: onConfirm,
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.12),
                              foregroundColor: LG.textPrimary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                                side: BorderSide(
                                  color: Colors.white
                                      .withValues(alpha: 0.25),
                                  width: 1.2,
                                ),
                              ),
                              elevation: 0,
                            ),
                            child: Text(
                              confirmLabel,
                              style: const TextStyle(
                                color: LG.textPrimary,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.5,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //  POPUP: CREATE ACCOUNT
  // ═══════════════════════════════════════════════════════════════
  void _showCreateAccountPopup() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          return _buildPopup(
            icon: FontAwesomeIcons.userPlus,
            iconColor: LG.accentGreen,
            title: "CREATE ACCOUNT",
            onConfirm: () {
              Navigator.pop(context);
              _createAccount();
            },
            confirmLabel: "CREATE",
            children: [
              _buildInput(
                  label: "Username",
                  controller: createUsernameController,
                  icon: FontAwesomeIcons.user),
              _buildInput(
                  label: "Password",
                  controller: createPasswordController,
                  icon: FontAwesomeIcons.lock),
              _buildInput(
                  label: "Durasi (Hari)",
                  controller: createDayController,
                  icon: FontAwesomeIcons.calendarDay,
                  type: TextInputType.number),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.12),
                    width: 1,
                  ),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: newUserRole,
                    dropdownColor: LG.bgSurface,
                    isExpanded: true,
                    style: const TextStyle(
                      color: LG.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    icon: const Icon(Icons.keyboard_arrow_down,
                        color: LG.textSecondary),
                    items: roleOptions.map((role) {
                      return DropdownMenuItem(
                        value: role,
                        child: Row(
                          children: [
                            Icon(_roleIcon(role),
                                color: _roleColor(role), size: 14),
                            const SizedBox(width: 10),
                            Text(role.toUpperCase()),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (val) =>
                        setModalState(() => newUserRole = val ?? 'member'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //  POPUP: EXTEND DURATION
  // ═══════════════════════════════════════════════════════════════
  void _showExtendDurationPopup() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (ctx) => _buildPopup(
        icon: FontAwesomeIcons.clock,
        iconColor: LG.accentBlue,
        title: "ADD DURATION",
        onConfirm: () {
          Navigator.pop(context);
          _editUser();
        },
        confirmLabel: "ADD DAYS",
        children: [
          _buildInput(
              label: "Username Target",
              controller: editUsernameController,
              icon: FontAwesomeIcons.userPen),
          _buildInput(
              label: "Tambah Hari",
              controller: editDayController,
              icon: FontAwesomeIcons.calendarPlus,
              type: TextInputType.number),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //  POPUP: DELETE ACCOUNT
  // ═══════════════════════════════════════════════════════════════
  void _showDeleteAccountPopup() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (ctx) => _buildPopup(
        icon: FontAwesomeIcons.userSlash,
        iconColor: LG.accentRed,
        title: "DELETE ACCOUNT",
        onConfirm: () {
          Navigator.pop(context);
          _deleteUser();
        },
        confirmLabel: "DELETE",
        children: [
          _buildInput(
              label: "Username Target",
              controller: deleteController,
              icon: FontAwesomeIcons.user),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //  TOP BUTTON — GLASS
  // ═══════════════════════════════════════════════════════════════
  Widget _buildTopButton({
    required String title,
    required IconData icon,
    required Color accent,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(18),
              child: Container(
                height: 105,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: 0.12),
                      Colors.white.withValues(alpha: 0.04),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.15),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.10),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.20),
                          width: 1,
                        ),
                      ),
                      child: Icon(icon, color: accent, size: 20),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: LG.textPrimary,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //  USER ITEM — GLASS
  // ═══════════════════════════════════════════════════════════════
  Widget _buildUserItem(Map user) {
    final role = user['role'].toString();
    final roleUpper = role.toUpperCase();
    final roleColor = _roleColor(role);
    final roleIcon = _roleIcon(role);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.08),
                  Colors.white.withValues(alpha: 0.03),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.12),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                // Role icon glass circle
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: roleColor.withValues(alpha: 0.12),
                    border: Border.all(
                      color: roleColor.withValues(alpha: 0.30),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: roleColor.withValues(alpha: 0.15),
                        blurRadius: 15,
                      ),
                    ],
                  ),
                  child: Icon(roleIcon, color: roleColor, size: 18),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user['username'],
                        style: const TextStyle(
                          color: LG.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: roleColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(
                                color: roleColor.withValues(alpha: 0.30),
                                width: 0.8,
                              ),
                            ),
                            child: Text(
                              roleUpper,
                              style: TextStyle(
                                color: roleColor,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              user['expiredDate'] ?? '-',
                              style: const TextStyle(
                                color: LG.textSecondary,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Delete button glass
                GestureDetector(
                  onTap: () {
                    deleteController.text = user['username'];
                    _showDeleteAccountPopup();
                  },
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.08),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.15),
                        width: 1,
                      ),
                    ),
                    child: Icon(
                      Icons.delete_outline,
                      color: LG.accentRed,
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //  PAGINATION — GLASS
  // ═══════════════════════════════════════════════════════════════
  Widget _buildPagination() {
    if (totalPages <= 1) return const SizedBox.shrink();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: List.generate(totalPages, (index) {
        final page = index + 1;
        final isSelected = currentPage == page;
        return GestureDetector(
          onTap: () => setState(() => currentPage = page),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            decoration: BoxDecoration(
              gradient: isSelected
                  ? LinearGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0.25),
                        Colors.white.withValues(alpha: 0.10),
                      ],
                    )
                  : null,
              color: isSelected ? null : Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.30)
                    : Colors.white.withValues(alpha: 0.10),
                width: 1,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: Colors.white.withValues(alpha: 0.10),
                        blurRadius: 15,
                      ),
                    ]
                  : [],
            ),
            child: Text(
              "$page",
              style: TextStyle(
                color: isSelected ? LG.textPrimary : LG.textSecondary,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ),
        );
      }),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //  BUILD
  // ═══════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LG.bgMain,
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
            child: isLoading && fullUserList.isEmpty
                ? const Center(
                    child: CircularProgressIndicator(
                      color: LG.textPrimary,
                      strokeWidth: 2.5,
                    ),
                  )
                : SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // ── HEADER ──
                        _buildHeader(),
                        const SizedBox(height: 26),

                        // ── 3 BUTTONS ──
                        Row(
                          children: [
                            _buildTopButton(
                              title: "BUAT\nAKUN",
                              icon: FontAwesomeIcons.userPlus,
                              accent: LG.accentGreen,
                              onTap: _showCreateAccountPopup,
                            ),
                            const SizedBox(width: 10),
                            _buildTopButton(
                              title: "ADD\nDURASI",
                              icon: FontAwesomeIcons.clock,
                              accent: LG.accentBlue,
                              onTap: _showExtendDurationPopup,
                            ),
                            const SizedBox(width: 10),
                            _buildTopButton(
                              title: "HAPUS\nAKUN",
                              icon: FontAwesomeIcons.userSlash,
                              accent: LG.accentRed,
                              onTap: _showDeleteAccountPopup,
                            ),
                          ],
                        ),
                        const SizedBox(height: 26),

                        // ── SECTION HEADER ──
                        Row(
                          children: [
                            Container(
                              width: 3,
                              height: 22,
                              decoration: BoxDecoration(
                                color: LG.textPrimary,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Text(
                              "USER DIRECTORY",
                              style: TextStyle(
                                color: LG.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const Spacer(),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(
                                    sigmaX: 10, sigmaY: 10),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color:
                                        Colors.white.withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: Colors.white
                                          .withValues(alpha: 0.15),
                                      width: 1,
                                    ),
                                  ),
                                  child: Text(
                                    "${filteredList.length}",
                                    style: const TextStyle(
                                      color: LG.textPrimary,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // ── ROLE FILTER ──
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: BackdropFilter(
                            filter:
                                ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.06),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color:
                                      Colors.white.withValues(alpha: 0.12),
                                  width: 1,
                                ),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: selectedRole,
                                  dropdownColor: LG.bgSurface,
                                  isExpanded: true,
                                  style: const TextStyle(
                                    color: LG.textPrimary,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  icon: const Icon(
                                      Icons.keyboard_arrow_down,
                                      color: LG.textSecondary),
                                  items: roleOptions.map((role) {
                                    return DropdownMenuItem(
                                      value: role,
                                      child: Row(
                                        children: [
                                          Icon(_roleIcon(role),
                                              color: _roleColor(role),
                                              size: 14),
                                          const SizedBox(width: 10),
                                          Text(role.toUpperCase()),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (val) {
                                    if (val != null) {
                                      setState(() {
                                        selectedRole = val;
                                        _filterAndPaginate();
                                      });
                                    }
                                  },
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),

                        if (isLoading && fullUserList.isNotEmpty)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(20),
                              child: CircularProgressIndicator(
                                color: LG.textPrimary,
                                strokeWidth: 2.5,
                              ),
                            ),
                          ),

                        if (filteredList.isEmpty && !isLoading)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(
                                  sigmaX: 15, sigmaY: 15),
                              child: Container(
                                margin: const EdgeInsets.symmetric(
                                    vertical: 40),
                                padding: const EdgeInsets.all(28),
                                decoration: BoxDecoration(
                                  color:
                                      Colors.white.withValues(alpha: 0.04),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Colors.white
                                        .withValues(alpha: 0.10),
                                    width: 1,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.inbox_rounded,
                                      color: LG.textDim,
                                      size: 42,
                                    ),
                                    const SizedBox(height: 12),
                                    const Text(
                                      "Belum ada user di kategori ini.",
                                      style: TextStyle(
                                        color: LG.textSecondary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                        ..._getCurrentPageData()
                            .map((u) => _buildUserItem(u)),

                        const SizedBox(height: 20),
                        Center(child: _buildPagination()),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //  HEADER — GLASS dengan crown gold
  // ═══════════════════════════════════════════════════════════════
  Widget _buildHeader() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.10),
                Colors.white.withValues(alpha: 0.03),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.15),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.4),
                blurRadius: 30,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Row(
            children: [
              // Glass crown circle
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: 0.18),
                      Colors.white.withValues(alpha: 0.06),
                    ],
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.22),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: LG.accentGold.withValues(alpha: 0.15),
                      blurRadius: 20,
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(
                    FontAwesomeIcons.crown,
                    color: LG.accentGold,
                    size: 22,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "OWNER PANEL",
                      style: TextStyle(
                        color: LG.textPrimary,
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.12),
                          width: 1,
                        ),
                      ),
                      child: const Text(
                        "FULL ACCESS CONTROL",
                        style: TextStyle(
                          color: LG.textSecondary,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.5,
                        ),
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
}