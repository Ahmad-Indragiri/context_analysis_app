import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final supabase = Supabase.instance.client;
  
  // Controller untuk mengelola input teks
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _institutionController = TextEditingController();
  final _departmentController = TextEditingController();
  
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // Fungsi untuk mengambil data awal dari Supabase
  void _loadUserData() {
    final user = supabase.auth.currentUser;
    if (user != null) {
      setState(() {
        // Mengambil data dari user metadata (Auth)
        _nameController.text = user.userMetadata?['full_name'] ?? '';
        _emailController.text = user.email ?? '';
        _institutionController.text = user.userMetadata?['institution'] ?? '';
        _departmentController.text = user.userMetadata?['department'] ?? '';
      });
    }
  }

  // FUNGSI UPDATE: Menyimpan ke Metadata Auth DAN Tabel 'profiles'
  Future<void> _updateProfile() async {
    setState(() => _isLoading = true);
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      // 1. Update Auth Metadata (Untuk sesi login aplikasi)
      await supabase.auth.updateUser(
        UserAttributes(
          data: {
            'full_name': _nameController.text,
            'institution': _institutionController.text,
            'department': _departmentController.text,
          },
        ),
      );

      // 2. Update Tabel 'profiles' di Database (Agar data terstruktur & bisa di-query)
      // Pastikan ID sama dengan ID User di Autentikasi
      await supabase.from('profiles').upsert({
        'id': user.id, 
        'full_name': _nameController.text,
        'institution': _institutionController.text,
        'department': _departmentController.text,
        'updated_at': DateTime.now().toIso8601String(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Profile & Database updated successfully!")),
        );
        Navigator.pop(context, true); // Kembali ke Dashboard dengan sinyal refresh
      }
    } catch (e) {
      debugPrint("Error updating profile: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Update failed: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF101822) : const Color(0xFFF6F7F8),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
          color: isDark ? Colors.white : const Color(0xFF111418),
        ),
        title: Text(
          "My Profile",
          style: GoogleFonts.lexend(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: isDark ? Colors.white : const Color(0xFF111418),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            const SizedBox(height: 16),
            // --- Avatar Section ---
            Center(
              child: Stack(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFF136DEC), width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF136DEC).withOpacity(0.3),
                          blurRadius: 20,
                        )
                      ],
                    ),
                    child: CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.grey[300],
                      backgroundImage: const NetworkImage(
                        "https://ui-avatars.com/api/?name=User&background=136dec&color=fff",
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 4,
                    right: 4,
                    child: Container(
                      height: 36,
                      width: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFF136DEC),
                        shape: BoxShape.circle,
                        border: Border.all(color: isDark ? const Color(0xFF101822) : Colors.white, width: 2),
                      ),
                      child: const Icon(Icons.photo_camera, color: Colors.white, size: 18),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _nameController.text,
              style: GoogleFonts.lexend(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text(
              _departmentController.text.isEmpty ? "Researcher" : _departmentController.text,
              style: GoogleFonts.lexend(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            // --- Badges ---
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildBadge(Icons.school, "Researcher", const Color(0xFF136DEC)),
                const SizedBox(width: 8),
                _buildBadge(Icons.verified, "Verified Account", Colors.green),
              ],
            ),
            const SizedBox(height: 32),
            
            // --- Form Cards ---
            _buildProfileCard(isDark, "Full Name", _nameController, Icons.person),
            const SizedBox(height: 16),
            _buildProfileCard(isDark, "Email Address", _emailController, Icons.mail, enabled: false),
            const SizedBox(height: 16),
            _buildProfileCard(isDark, "Institution", _institutionController, Icons.account_balance),
            const SizedBox(height: 16),
            _buildProfileCard(isDark, "Department", _departmentController, Icons.psychology),

            const SizedBox(height: 40),

            // --- Footer Actions (Update Button) ---
            Container(
              width: double.infinity,
              height: 56,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: const LinearGradient(
                  colors: [Color(0xFF136DEC), Color(0xFF4B9CFF)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF136DEC).withOpacity(0.5),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  )
                ],
              ),
              child: ElevatedButton(
                onPressed: _isLoading ? null : _updateProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                ),
                child: _isLoading 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text("Save Changes", style: GoogleFonts.lexend(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
              ),
            ),
            const SizedBox(height: 20),
            TextButton.icon(
              onPressed: () async {
                await supabase.auth.signOut();
                if (mounted) Navigator.pushReplacementNamed(context, '/login');
              },
              icon: const Icon(Icons.logout, color: Colors.redAccent, size: 18),
              label: Text("Log Out", style: GoogleFonts.lexend(color: Colors.redAccent, fontWeight: FontWeight.w600)),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // Fungsi Helper untuk membuat Badge
  Widget _buildBadge(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(label, style: GoogleFonts.lexend(fontSize: 12, color: color, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  // Fungsi Helper untuk membuat Input Card
  Widget _buildProfileCard(bool isDark, String label, TextEditingController controller, IconData icon, {bool enabled = true}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF18212B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? Colors.blue[900]!.withOpacity(0.3) : Colors.blue[100]!),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF136DEC).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: const Color(0xFF136DEC), size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label.toUpperCase(), style: GoogleFonts.lexend(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold, letterSpacing: 1)),
                TextField(
                  controller: controller,
                  enabled: enabled,
                  style: GoogleFonts.lexend(fontSize: 15, fontWeight: FontWeight.w500, color: isDark ? Colors.white : Colors.black87),
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.only(top: 4),
                    border: InputBorder.none,
                  ),
                  onChanged: (val) {
                    // Update tampilan nama di atas secara real-time saat mengetik
                    if (label == "Full Name") setState(() {});
                  },
                ),
              ],
            ),
          ),
          if (enabled) const Icon(Icons.edit, size: 18, color: Colors.blueAccent),
        ],
      ),
    );
  }
}