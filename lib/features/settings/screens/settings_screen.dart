import 'package:context_analysis_app/theme_manager.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:context_analysis_app/features/settings/screens/profile_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _detailedExplainer = true;
  bool _showConfidence = true;
  bool _saveHistory = true;

  final supabase = Supabase.instance.client;

  // FUNGSI DELETE: Menghapus riwayat dari database Supabase
  Future<void> _clearAnalysisHistory() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      // Menampilkan dialog konfirmasi
      bool confirm =
          await showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text("Clear History?"),
              content: const Text(
                "This action will delete all your analysis records permanently from the database.",
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text("Cancel"),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text(
                    "Delete All",
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ],
            ),
          ) ??
          false;

      if (confirm) {
        // Melakukan DELETE berdasarkan user_id
        await supabase.from('analysis_history').delete().eq('user_id', user.id);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("All history has been deleted successfully"),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint("Error deleting history: $e");
    }
  }

  Future<void> _handleLogout() async {
    await supabase.auth.signOut();
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF101822)
          : const Color(0xFFF6F7F8),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        // TOMBOL KEMBALI DIHAPUS sesuai permintaan
        automaticallyImplyLeading: false,
        title: Text(
          "Settings",
          style: GoogleFonts.inter(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: isDark ? Colors.white : const Color(0xFF111418),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 24),

            // --- General Settings ---
            _buildSectionTitle("General Settings"),
            _buildSettingsContainer(isDark, [
              _buildNavigationTile(
                icon: Icons.person_outline,
                title: "My Profile",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ProfileScreen(),
                    ),
                  );
                },
              ),
              _buildToggleTile(
                icon: Icons.dark_mode_outlined,
                title: "Dark Mode",
                value: ThemeManager.themeNotifier.value == ThemeMode.dark,
                onChanged: (val) {
                  ThemeManager.toggleTheme(val);
                  setState(() {});
                },
              ),
              _buildNavigationTile(
                icon: Icons.language,
                title: "Language",
                trailingText: "English",
              ),
              _buildNavigationTile(
                icon: Icons.format_size,
                title: "Text Size",
                trailingText: "Default",
              ),
            ]),

            const SizedBox(height: 24),

            // --- Analysis Preferences ---
            _buildSectionTitle("Analysis Preferences"),
            _buildSettingsContainer(isDark, [
              _buildToggleTile(
                title: "Detailed Explanations",
                value: _detailedExplainer,
                onChanged: (val) => setState(() => _detailedExplainer = val),
              ),
              _buildToggleTile(
                title: "Show Confidence Score",
                value: _showConfidence,
                onChanged: (val) => setState(() => _showConfidence = val),
              ),
              _buildToggleTile(
                title: "Save Analysis History",
                value: _saveHistory,
                onChanged: (val) => setState(() => _saveHistory = val),
              ),
            ]),

            const SizedBox(height: 24),

            // --- Data & Privacy (Fitur DELETE CRUD) ---
            _buildSectionTitle("Data & Privacy"),
            _buildSettingsContainer(isDark, [
              ListTile(
                title: Text(
                  "Clear Analysis History from Database",
                  style: GoogleFonts.inter(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                onTap: _clearAnalysisHistory, // Menjalankan fungsi delete
              ),
            ]),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Text(
                "No personal data is collected or stored on our servers. All analysis is performed locally or anonymized before processing.",
                style: TextStyle(color: Colors.grey, fontSize: 11, height: 1.5),
              ),
            ),

            const SizedBox(height: 24),

            // --- About ---
            _buildSectionTitle("About Application"),
            _buildSettingsContainer(isDark, [
              _buildNavigationTile(
                icon: Icons.info_outline,
                title: "About Project",
              ),
              _buildNavigationTile(
                icon: Icons.gavel_outlined,
                title: "Academic Disclaimer",
              ),
            ]),

            const SizedBox(height: 32),

            // --- Logout Button ---
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton.icon(
                onPressed: _handleLogout,
                icon: const Icon(Icons.logout, color: Colors.red),
                label: Text(
                  "Logout",
                  style: GoogleFonts.inter(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.redAccent),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40),

            // --- Version Footer ---
            Center(
              child: Column(
                children: [
                  const Text(
                    "Version 1.0.0 (Build 24)",
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: 4,
                    width: 4,
                    decoration: const BoxDecoration(
                      color: Colors.grey,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "ACADEMIC RESEARCH TOOL",
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 10,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // --- Helper Widgets ---

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
        ),
      ),
    );
  }

  Widget _buildSettingsContainer(bool isDark, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C2632) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05),
        ),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildToggleTile({
    IconData? icon,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      leading: icon != null ? Icon(icon, color: Colors.grey) : null,
      title: Text(
        title,
        style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w500),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: const Color(0xFF136DEC),
      ),
    );
  }

  Widget _buildNavigationTile({
    required IconData icon,
    required String title,
    String? trailingText,
    VoidCallback? onTap, // TAMBAHKAN PARAMETER INI
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey),
      title: Text(
        title,
        style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w500),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText != null)
            Text(trailingText, style: const TextStyle(color: Colors.grey)),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
      onTap: onTap, // PASANG DI SINI
    );
  }
}
