import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'widgets/custom_popup.dart';

// ═══════════════════════════════════════════════════════════════
//  ZERO PALETTE
// ═══════════════════════════════════════════════════════════════
class KZ {
  static const bgMain       = Color(0xFF070708);
  static const bgSurface    = Color(0xFF141518);
  static const bgInput      = Color(0xFF0D0E10);
  static const bgCard       = Color(0xFF16181D);
  static const borderColor  = Color(0xFF32353E);
  static const borderLight  = Color(0xFF22252C);
  static const primaryText  = Colors.white;
  static const secondaryText = Color(0xFF8A8F9B);
  static const accentGreen  = Color(0xFF22C55E);
  static const accentBlue   = Color(0xFF3B82F6);
  static const accentRed    = Color(0xFFEF4444);
  static const accentOrange = Color(0xFFF59E0B);
}

class AdminPage extends StatefulWidget {
  final String sessionKey;

  const AdminPage({
    super.key,
    required this.sessionKey,
  });

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  late String sessionKey;
  List<dynamic> fullUserList = [];
  List<dynamic> filteredList = [];

  final List<String> roleOptions = ['reseller', 'member'];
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
    setState(() => isLoading = false);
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
    setState(() => isLoading = false);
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
    setState(() => isLoading = false);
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
    setState(() => isLoading = false);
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
  //  INPUT FIELD
  // ═══════════════════════════════════════════════════════════════
  Widget _buildInput({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    TextInputType type = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        keyboardType: type,
        style: const TextStyle(
          color: KZ.primaryText,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        cursorColor: KZ.accentGreen,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(
            color: KZ.secondaryText,
            fontSize: 13,
          ),
          prefixIcon: Icon(icon, color: KZ.accentGreen, size: 18),
          filled: true,
          fillColor: KZ.bgInput,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: KZ.borderColor, width: 1.2),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: KZ.borderColor, width: 1.2),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: KZ.accentGreen, width: 1.5),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //  BASE POPUP
  // ═══════════════════════════════════════════════════════════════
  Widget _buildPopup({
    required IconData icon,
    required Color iconColor,
    required String title,
    required List<Widget> children,
    required VoidCallback onConfirm,
    required String confirmLabel,
    Color? confirmColor,
  }) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
      child: Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: KZ.bgSurface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: KZ.borderColor, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 30,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon circle dengan glow
                Container(
                  width: 66,
                  height: 66,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: iconColor.withValues(alpha: 0.15),
                    border: Border.all(
                      color: iconColor.withValues(alpha: 0.4),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: iconColor.withValues(alpha: 0.2),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Icon(icon, color: iconColor, size: 28),
                  ),
                ),
                const SizedBox(height: 16),

                // Title
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 20),

                // Content
                ...children,
                const SizedBox(height: 8),

                // Confirm button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: onConfirm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: confirmColor ?? KZ.accentGreen,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      confirmLabel,
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                        fontSize: 13,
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
  }

  // ═══════════════════════════════════════════════════════════════
  //  POPUP: CREATE ACCOUNT
  // ═══════════════════════════════════════════════════════════════
  void _showCreateAccountPopup() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          return _buildPopup(
            icon: FontAwesomeIcons.userPlus,
            iconColor: KZ.accentGreen,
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
                  color: KZ.bgInput,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: KZ.borderColor, width: 1.2),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: newUserRole,
                    dropdownColor: KZ.bgSurface,
                    style: const TextStyle(
                      color: KZ.primaryText,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    icon: const Icon(Icons.keyboard_arrow_down,
                        color: KZ.accentGreen),
                    items: roleOptions.map((role) {
                      return DropdownMenuItem(
                          value: role, child: Text(role.toUpperCase()));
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
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (ctx) => _buildPopup(
        icon: FontAwesomeIcons.clock,
        iconColor: KZ.accentBlue,
        title: "ADD DURATION",
        onConfirm: () {
          Navigator.pop(context);
          _editUser();
        },
        confirmLabel: "ADD DAYS",
        confirmColor: KZ.accentBlue,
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
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (ctx) => _buildPopup(
        icon: FontAwesomeIcons.userSlash,
        iconColor: KZ.accentRed,
        title: "DELETE ACCOUNT",
        onConfirm: () {
          Navigator.pop(context);
          _deleteUser();
        },
        confirmLabel: "DELETE",
        confirmColor: KZ.accentRed,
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
  //  TOP BUTTON
  // ═══════════════════════════════════════════════════════════════
  Widget _buildTopButton({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 100,
          decoration: BoxDecoration(
            color: KZ.bgSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: color.withValues(alpha: 0.35),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.08),
                blurRadius: 15,
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.15),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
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
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //  USER ITEM
  // ═══════════════════════════════════════════════════════════════
  Widget _buildUserItem(Map user) {
    final role = user['role'].toString().toUpperCase();
    final isReseller = role == 'RESELLER';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: KZ.bgSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: KZ.borderLight, width: 1.2),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: (isReseller ? KZ.accentBlue : KZ.accentGreen)
                  .withValues(alpha: 0.15),
              border: Border.all(
                color: (isReseller ? KZ.accentBlue : KZ.accentGreen)
                    .withValues(alpha: 0.4),
                width: 1.5,
              ),
            ),
            child: Icon(
              isReseller ? FontAwesomeIcons.store : FontAwesomeIcons.user,
              color: isReseller ? KZ.accentBlue : KZ.accentGreen,
              size: 18,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user['username'],
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: (isReseller ? KZ.accentBlue : KZ.accentGreen)
                            .withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: (isReseller ? KZ.accentBlue : KZ.accentGreen)
                              .withValues(alpha: 0.4),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        role,
                        style: TextStyle(
                          color: isReseller ? KZ.accentBlue : KZ.accentGreen,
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
                          color: KZ.secondaryText,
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
          IconButton(
            icon: const Icon(Icons.delete_outline, color: KZ.accentRed),
            iconSize: 20,
            onPressed: () {
              deleteController.text = user['username'];
              _showDeleteAccountPopup();
            },
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //  PAGINATION
  // ═══════════════════════════════════════════════════════════════
  Widget _buildPagination() {
    if (totalPages <= 1) return const SizedBox.shrink();
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      alignment: WrapAlignment.center,
      children: List.generate(totalPages, (index) {
        final page = index + 1;
        final isSelected = currentPage == page;
        return GestureDetector(
          onTap: () => setState(() => currentPage = page),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? KZ.accentGreen : KZ.bgSurface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected
                    ? KZ.accentGreen
                    : KZ.borderColor,
                width: 1.2,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: KZ.accentGreen.withValues(alpha: 0.3),
                        blurRadius: 12,
                      ),
                    ]
                  : [],
            ),
            child: Text(
              "$page",
              style: TextStyle(
                color: isSelected ? Colors.black : KZ.secondaryText,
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
      backgroundColor: KZ.bgMain,
      body: SafeArea(
        child: isLoading && fullUserList.isEmpty
            ? const Center(
                child: CircularProgressIndicator(
                  color: KZ.accentGreen,
                  strokeWidth: 3,
                ),
              )
            : SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ── HEADER ──
                    Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: KZ.accentGreen.withValues(alpha: 0.15),
                            border: Border.all(
                              color: KZ.accentGreen.withValues(alpha: 0.4),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: KZ.accentGreen.withValues(alpha: 0.15),
                                blurRadius: 20,
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Icon(Icons.admin_panel_settings,
                                color: KZ.accentGreen, size: 26),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "ADMIN PANEL",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: KZ.bgSurface,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                    color: KZ.borderColor, width: 1),
                              ),
                              child: const Text(
                                "MANAGEMENT DASHBOARD",
                                style: TextStyle(
                                  color: KZ.secondaryText,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 26),

                    // ── 3 BUTTONS ──
                    Row(
                      children: [
                        _buildTopButton(
                          title: "BUAT\nAKUN",
                          icon: FontAwesomeIcons.userPlus,
                          color: KZ.accentGreen,
                          onTap: _showCreateAccountPopup,
                        ),
                        const SizedBox(width: 10),
                        _buildTopButton(
                          title: "ADD\nDURASI",
                          icon: FontAwesomeIcons.clock,
                          color: KZ.accentBlue,
                          onTap: _showExtendDurationPopup,
                        ),
                        const SizedBox(width: 10),
                        _buildTopButton(
                          title: "HAPUS\nAKUN",
                          icon: FontAwesomeIcons.userSlash,
                          color: KZ.accentRed,
                          onTap: _showDeleteAccountPopup,
                        ),
                      ],
                    ),
                    const SizedBox(height: 26),

                    // ── SECTION: USER DIRECTORY ──
                    Row(
                      children: [
                        Container(width: 5, height: 18, color: KZ.accentGreen),
                        const SizedBox(width: 10),
                        const Text(
                          "USER DIRECTORY",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: KZ.accentGreen.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: KZ.accentGreen.withValues(alpha: 0.4)),
                          ),
                          child: Text(
                            "${filteredList.length}",
                            style: const TextStyle(
                              color: KZ.accentGreen,
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // ── ROLE FILTER ──
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      decoration: BoxDecoration(
                        color: KZ.bgSurface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: KZ.borderColor, width: 1.2),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedRole,
                          dropdownColor: KZ.bgSurface,
                          isExpanded: true,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                          icon: const Icon(Icons.keyboard_arrow_down,
                              color: KZ.accentGreen),
                          items: roleOptions.map((role) {
                            return DropdownMenuItem(
                                value: role, child: Text(role.toUpperCase()));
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
                    const SizedBox(height: 18),

                    if (isLoading && fullUserList.isNotEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: CircularProgressIndicator(
                            color: KZ.accentGreen,
                            strokeWidth: 2.5,
                          ),
                        ),
                      ),

                    if (filteredList.isEmpty && !isLoading)
                      Container(
                        margin: const EdgeInsets.symmetric(vertical: 40),
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: KZ.bgSurface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: KZ.borderColor),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.inbox_rounded,
                              color: KZ.secondaryText.withValues(alpha: 0.5),
                              size: 42,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              "Belum ada user di kategori ini.",
                              style: TextStyle(
                                color: KZ.secondaryText,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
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
    );
  }
}