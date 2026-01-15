import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class OnboardingFeaturesWidget extends StatelessWidget {
  final int currentIndex;
  final VoidCallback onNext;
  final VoidCallback onSkip;

  const OnboardingFeaturesWidget({
    super.key,
    required this.currentIndex,
    required this.onNext,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF101822) : const Color(0xFFF6F7F8),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: onSkip,
            child: Text("Lewati", style: GoogleFonts.lexend(color: Colors.grey, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Bagaimana Aplikasi Ini Membantu Anda?",
              style: GoogleFonts.lexend(
                fontSize: 32, fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "AI kami menganalisis berbagai lapisan komunikasi untuk membantu pemahaman.",
              style: GoogleFonts.lexend(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 32),
            _buildFeatureItem(isDark, Icons.text_snippet, "Analisis Konteks Teks", "Evaluasi nuansa dan nada dalam bahasa tulisan."),
            _buildFeatureItem(isDark, Icons.image_search, "Interpretasi Gambar", "Menguraikan petunjuk visual, ekspresi wajah, dan skenario."),
            _buildFeatureItem(isDark, Icons.query_stats, "Skoring Konteks Gabungan", "Skor holistik yang menggabungkan seluruh data untuk pemahaman yang menyeluruh."),
            const Spacer(),
            // Indicator & Button
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (index) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                height: 8, width: index == currentIndex ? 24 : 8,
                decoration: BoxDecoration(
                  color: index == currentIndex ? const Color(0xFF136DEC) : Colors.grey[300],
                  borderRadius: BorderRadius.circular(4),
                ),
              )),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: onNext,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF136DEC),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text("Lanjutkan", style: GoogleFonts.lexend(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem(bool isDark, IconData icon, String title, String desc) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A2634) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFF136DEC).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: const Color(0xFF136DEC)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.lexend(fontWeight: FontWeight.bold, fontSize: 16)),
                Text(desc, style: GoogleFonts.lexend(fontSize: 13, color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}