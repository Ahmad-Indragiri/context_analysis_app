import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class OnboardingStepsWidget extends StatelessWidget {
  final int currentIndex;
  final VoidCallback onNext;
  final VoidCallback onSkip;

  const OnboardingStepsWidget({
    super.key,
    required this.currentIndex,
    required this.onNext,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF111821) : const Color(0xFFF6F7F8),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          TextButton(onPressed: onSkip, child: Text("Lewati", style: GoogleFonts.spaceGrotesk(color: Colors.grey, fontWeight: FontWeight.bold))),
          const SizedBox(width: 16),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Bagaimana Cara Kerjanya", style: GoogleFonts.spaceGrotesk(fontSize: 32, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text("AI kami membantu Anda mengungkap petunjuk sosial tersembunyi dalam hitungan detik.", style: GoogleFonts.spaceGrotesk(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 32),
            _buildStep(Icons.add_photo_alternate, "Masukkan Data", "Unggah tangkapan layar atau tempel teks.", true, isDark),
            _buildStep(Icons.psychology, "Analisis Konteks", "Model kami memindai nada bicara dan makna tersirat.", true, isDark),
            _buildStep(Icons.speed, "Dapatkan Skor Kejelasan", "Dapatkan penilaian titik buta secara mendetail.", false, isDark),
            const Spacer(),
            // Button Continue
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: onNext,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2070DF),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text("Lanjutkan", style: GoogleFonts.spaceGrotesk(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildStep(IconData icon, String title, String desc, bool showLine, bool isDark) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: const Color(0xFF2070DF).withValues(alpha: 0.1), shape: BoxShape.circle),
                child: Icon(icon, color: const Color(0xFF2070DF)),
              ),
              if (showLine) Expanded(child: Container(width: 2, color: Colors.grey[300], margin: const EdgeInsets.symmetric(vertical: 8))),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                Text(title, style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.bold, fontSize: 18)),
                Text(desc, style: GoogleFonts.spaceGrotesk(fontSize: 14, color: Colors.grey)),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}