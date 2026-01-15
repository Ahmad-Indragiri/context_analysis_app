import 'package:context_analysis_app/features/settings/screens/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:context_analysis_app/features/analysis/screens/text_analysis_screen.dart';
import 'package:context_analysis_app/features/analysis/screens/image_analysis_screen.dart';
import 'package:context_analysis_app/features/analysis/screens/combined_analysis_screen.dart';
import 'package:context_analysis_app/features/history/screens/history_screen.dart';
import 'package:context_analysis_app/features/settings/screens/profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final User? user = Supabase.instance.client.auth.currentUser;
  int _selectedIndex = 0;

  // FUNGSI UPDATE: Memperbarui nama profil di metadata Supabase
  Future<void> _updateProfileName() async {
    final TextEditingController nameController = TextEditingController(
      text: user?.userMetadata?['full_name'] ?? ''
    );

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Update Profile Name"),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(hintText: "Enter your full name"),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              await Supabase.instance.client.auth.updateUser(
                UserAttributes(data: {'full_name': nameController.text})
              );
              if (mounted) {
                setState(() {}); // Segarkan UI dashboard
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Profile updated successfully")),
                );
              }
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  // FUNGSI NOTIFIKASI
  void _showNotifications() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Notifications", style: GoogleFonts.lexend(fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(),
            const ListTile(
              leading: Icon(Icons.info_outline, color: Color(0xFF136DEC)),
              title: Text("Welcome to Cognitive Context AI!"),
              subtitle: Text("Start your first analysis from the home screen."),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    // PERBAIKAN: Definisikan list halaman di dalam build agar fungsi update terpanggil
    final List<Widget> pages = [
      _buildDashboardHome(), 
      const HistoryScreen(),  
      const SettingsScreen(), 
    ];

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF101822) : const Color(0xFFF6F7F8),
      body: pages[_selectedIndex], // Menggunakan variabel lokal pages
      bottomNavigationBar: _buildBottomNav(isDark),
    );
  }

  Widget _buildDashboardHome() {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    // Mengambil nama terbaru dari metadata
    final String displayName = Supabase.instance.client.auth.currentUser?.userMetadata?['full_name'] ?? 'Researcher';

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverAppBar(
          pinned: true,
          floating: true,
          backgroundColor: isDark
              ? const Color(0xFF1A2634).withOpacity(0.9)
              : Colors.white.withOpacity(0.9),
          elevation: 0,
          centerTitle: false,
          title: Row(
            children: [
              // AKTIFKAN KLIK PROFIL
              GestureDetector(
                onTap: () {
        // PERBAIKAN: Jangan panggil _updateProfileName, tapi pindah halaman
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ProfileScreen()),
        );
      },
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: const Color(0xFF136DEC).withOpacity(0.1),
                      child: const Icon(Icons.person, color: Color(0xFF136DEC), size: 20),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        height: 12,
                        width: 12,
                        decoration: BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isDark ? const Color(0xFF1A2634) : Colors.white,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("Welcome back,", style: GoogleFonts.lexend(fontSize: 10, color: Colors.grey)),
                  Text(displayName, style: GoogleFonts.lexend(fontSize: 14, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black)),
                ],
              ),
            ],
          ),
          actions: [
            IconButton(
              onPressed: _showNotifications, // AKTIFKAN NOTIFIKASI
              icon: const Icon(Icons.notifications_none_outlined),
              color: isDark ? Colors.white70 : Colors.black54,
            ),
            const SizedBox(width: 8),
          ],
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Start Analysis", style: GoogleFonts.lexend(fontSize: 24, fontWeight: FontWeight.bold)),
                Text("Select a mode to detect context blindness.", style: GoogleFonts.lexend(fontSize: 14, color: Colors.grey)),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _buildActionCard(
                        isDark: isDark,
                        title: "Analyze\nText",
                        icon: Icons.description_outlined,
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const TextAnalysisScreen())),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildActionCard(
                        isDark: isDark,
                        title: "Analyze\nImage",
                        icon: Icons.image_search_rounded,
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ImageAnalysisScreen())),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildCombinedCard(isDark),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Recent Analysis History", style: GoogleFonts.lexend(fontSize: 18, fontWeight: FontWeight.bold)),
                    TextButton(
                      onPressed: () => setState(() => _selectedIndex = 1), 
                      child: const Text("View All", style: TextStyle(color: Color(0xFF136DEC))),
                    ),
                  ],
                ),
                _buildHistoryItem(isDark, "Email_thread_v2.txt", "2 mins ago", "92% CLARITY", Colors.green, Icons.description),
                const SizedBox(height: 12),
                _buildHistoryItem(isDark, "social_post_screen.png", "1 hour ago", "AMBIGUOUS", Colors.amber, Icons.image),
                const SizedBox(height: 12),
                _buildHistoryItem(isDark, "Lecture_notes_ch4.pdf", "Yesterday", "MISSING CTX", Colors.red, Icons.article),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ... (Gunakan fungsi _buildActionCard, _buildCombinedCard, _buildHistoryItem, dan _buildBottomNav dari kode asli Anda)
  
  Widget _buildActionCard({required bool isDark, required String title, required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1A2634) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isDark ? Colors.white10 : Colors.black12),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black.withOpacity(0.6)],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
                      child: Icon(icon, color: Colors.white, size: 20),
                    ),
                    const SizedBox(height: 8),
                    Text(title, style: GoogleFonts.lexend(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18, height: 1.1)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCombinedCard(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A2634) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? Colors.white10 : Colors.black12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          Container(
            height: 100,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFF136DEC).withOpacity(0.1),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Stack(
              children: [
                const Center(child: Icon(Icons.hub_outlined, color: Color(0xFF136DEC), size: 40)),
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: const Color(0xFF136DEC), borderRadius: BorderRadius.circular(4)),
                    child: Text("RECOMMENDED", style: GoogleFonts.lexend(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.hub, color: Color(0xFF136DEC), size: 20),
                    const SizedBox(width: 8),
                    Text("Combined Analysis", style: GoogleFonts.lexend(fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 8),
                Text("Run multi-modal analysis for deeper context detection.", style: GoogleFonts.lexend(fontSize: 13, color: Colors.grey)),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CombinedAnalysisScreen())),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF136DEC),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    elevation: 0,
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [Text("Start Combined Scan"), SizedBox(width: 8), Icon(Icons.arrow_forward, size: 16)],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryItem(bool isDark, String title, String time, String status, Color statusColor, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A2634) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: statusColor, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.lexend(fontWeight: FontWeight.bold, fontSize: 14), overflow: TextOverflow.ellipsis),
                Text(time, style: GoogleFonts.lexend(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                child: Text(status, style: GoogleFonts.lexend(fontSize: 10, fontWeight: FontWeight.bold, color: statusColor)),
              ),
              const SizedBox(height: 4),
              Text(icon == Icons.image ? "Image Scan" : "Text Scan", style: GoogleFonts.lexend(fontSize: 10, color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav(bool isDark) {
    return Container(
      decoration: BoxDecoration(border: Border(top: BorderSide(color: isDark ? Colors.white10 : Colors.black12))),
      child: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index), 
        backgroundColor: isDark ? const Color(0xFF1A2634) : Colors.white,
        selectedItemColor: const Color(0xFF136DEC),
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: GoogleFonts.lexend(fontSize: 10, fontWeight: FontWeight.w500),
        unselectedLabelStyle: GoogleFonts.lexend(fontSize: 10, fontWeight: FontWeight.w500),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.history_rounded), label: "History"),
          BottomNavigationBarItem(icon: Icon(Icons.settings_rounded), label: "Settings"),
        ],
      ),
    );
  }
}