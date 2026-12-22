import 'package:flutter/material.dart';

import 'manage_server.dart';
import 'wifi_internal.dart';
import 'wifi_external.dart';
import 'ddos_panel.dart';
import 'nik_check.dart';
import 'tiktok_page.dart';
import 'instagram_page.dart';
import 'qr_gen.dart';
import 'domain_page.dart';
import 'spam_ngl.dart';
import 'anime.dart';
import 'hentai_page.dart' as hentai;

// ═══════════════════════════════════════════════════════════════
//  ZERO PALETTE
// ═══════════════════════════════════════════════════════════════
class LG {
  static const bgMain = Color(0xFF0A0A0C);
  static const bgSurface = Color(0xFF14161A);
  static const borderSoft = Color(0x1AFFFFFF);
  static const textPrimary = Color(0xFFF5F5F7);
  static const textSecondary = Color(0xFF9A9AA0);
  static const textDim = Color(0xFF5A5A62);

  static const accentWhite = Color(0xFFFFFFFF);
  static const accentGold = Color(0xFFFFD34D);
  static const accentRed = Color(0xFFFF8A8A);
  static const accentBlue = Color(0xFF8AB4FF);
  static const accentGreen = Color(0xFF86EFAC);
  static const accentPurple = Color(0xFFB8A0FF);
  static const accentOrange = Color(0xFFFFB86B);
  static const accentPink = Color(0xFFFFA8C8);
}

class ToolsPage extends StatelessWidget {
  final String sessionKey;
  final String userRole;
  final List<Map<String, dynamic>> listDoos;

  const ToolsPage({
    super.key,
    required this.sessionKey,
    required this.userRole,
    required this.listDoos,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LG.bgMain,
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 40),
          children: [
            _buildHeader(),
            const SizedBox(height: 22),
            _buildSection(
              title: 'DDOS TOOLS',
              tools: [
                _Tool(
                  icon: Icons.flash_on_rounded,
                  color: LG.accentRed,
                  label: 'Attack Panel',
                  onTap: () => _push(
                    context,
                    AttackPanel(sessionKey: sessionKey, listDoos: listDoos),
                  ),
                ),
                _Tool(
                  icon: Icons.dns_rounded,
                  color: LG.accentBlue,
                  label: 'Manage Server',
                  onTap: () => _push(
                    context,
                    ManageServerPage(keyToken: sessionKey),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _buildSection(
              title: 'NETWORK',
              tools: [
                _Tool(
                  icon: Icons.newspaper_rounded,
                  color: LG.accentGreen,
                  label: 'Spam NGL',
                  onTap: () => _push(context, const NglPage()),
                ),
                _Tool(
                  icon: Icons.wifi_off_rounded,
                  color: LG.accentOrange,
                  label: 'WiFi Killer',
                  onTap: () => _push(context, const WifiKillerPage()),
                ),
                if (userRole == 'owner')
                  _Tool(
                    icon: Icons.router_rounded,
                    color: LG.accentPurple,
                    label: 'WiFi External',
                    onTap: () => _push(
                      context,
                      WifiInternalPage(sessionKey: sessionKey),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            _buildSection(
              title: 'OSINT',
              tools: [
                _Tool(
                  icon: Icons.badge_rounded,
                  color: LG.accentGreen,
                  label: 'NIK Detail',
                  onTap: () => _push(context, const NikCheckerPage()),
                ),
                _Tool(
                  icon: Icons.domain_rounded,
                  color: LG.accentBlue,
                  label: 'Domain OSINT',
                  onTap: () => _push(context, const DomainOsintPage()),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _buildSection(
              title: 'DOWNLOADER',
              tools: [
                _Tool(
                  icon: Icons.video_library_rounded,
                  color: LG.accentOrange,
                  label: 'TikTok',
                  onTap: () => _push(context, const TiktokDownloaderPage()),
                ),
                _Tool(
                  icon: Icons.camera_alt_rounded,
                  color: LG.accentPink,
                  label: 'Instagram',
                  onTap: () => _push(context, const InstagramDownloaderPage()),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _buildSection(
              title: 'UTILITIES',
              tools: [
                _Tool(
                  icon: Icons.qr_code_rounded,
                  color: LG.accentPurple,
                  label: 'QR Generator',
                  onTap: () => _push(context, const QrGeneratorPage()),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _buildSection(
              title: 'WATCH',
              tools: [
                _Tool(
                  icon: Icons.live_tv_rounded,
                  color: LG.accentBlue,
                  label: 'Anime',
                  onTap: () => _push(context, const HomeAnimePage()),
                ),
                _Tool(
                  icon: Icons.local_fire_department_rounded,
                  color: LG.accentRed,
                  label: 'Hentai',
                  onTap: () => _push(context, const hentai.HomeScreen()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: LG.borderSoft),
          ),
          child: const Icon(
            Icons.grid_view_rounded,
            color: LG.textPrimary,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'TOOLS CENTER',
                style: TextStyle(
                  color: LG.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
              SizedBox(height: 3),
              Text(
                'Semua fitur ZERO dalam satu tempat.',
                style: TextStyle(
                  color: LG.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSection({
    required String title,
    required List<_Tool> tools,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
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
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: tools.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            mainAxisExtent: 66,
          ),
          itemBuilder: (context, index) => _buildToolCard(tools[index]),
        ),
      ],
    );
  }

  Widget _buildToolCard(_Tool tool) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Material(
        color: LG.bgSurface,
        child: InkWell(
          onTap: tool.onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: LG.borderSoft),
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.05),
                    border: Border.all(
                      color: tool.color.withValues(alpha: 0.30),
                    ),
                  ),
                  child: Icon(tool.icon, color: tool.color, size: 16),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    tool.label,
                    style: const TextStyle(
                      color: LG.textPrimary,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _push(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }
}

class _Tool {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  const _Tool({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });
}