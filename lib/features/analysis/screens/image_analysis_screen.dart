import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

class ImageAnalysisScreen extends StatefulWidget {
  const ImageAnalysisScreen({super.key});

  @override
  State<ImageAnalysisScreen> createState() => _ImageAnalysisScreenState();
}

class _ImageAnalysisScreenState extends State<ImageAnalysisScreen> {
  File? _selectedImage;
  bool _isAnalyzing = false;
  bool _showResults = false;
  final ImagePicker _picker = ImagePicker();

  // Data Hasil Simulasi
  final double _confidenceScore = 0.87;
  final String _interpretation = 
      "The subject appears to be reacting to an unexpected event in a public setting. "
      "Facial cues suggest surprise rather than fear, indicated by the raised eyebrows and open posture.";

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 80, 
      );

      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
          _showResults = false; 
        });
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }

  Future<void> _analyzeContext() async {
    if (_selectedImage == null) return;

    setState(() {
      _isAnalyzing = true;
    });

    try {
      final user = Supabase.instance.client.auth.currentUser;
      
      // Simulasi proses delay AI
      await Future.delayed(const Duration(seconds: 2));

      // Simpan ke Tabel History di Supabase
      await Supabase.instance.client.from('analysis_history').insert({
        'user_id': user!.id,
        'analysis_type': 'image',
        'input_data': 'image_file_analyzed', 
        'result_text': _interpretation,
        'clarity_score': _confidenceScore * 100,
      });

      setState(() {
        _isAnalyzing = false;
        _showResults = true;
      });
    } catch (e) {
      setState(() => _isAnalyzing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Analysis failed: $e"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF101822) : const Color(0xFFF6F7F8),
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1A2633) : Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Visual Context Detector",
          style: GoogleFonts.lexend(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildPreviewSection(isDark),
            const SizedBox(height: 24),
            _buildAnalyzeButton(),
            const SizedBox(height: 24),
            if (_showResults) _buildResultsSection(isDark),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewSection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("IMAGE PREVIEW", 
              style: GoogleFonts.lexend(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
            if (_selectedImage != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF136DEC).withValues(alpha: 0.1), 
                  borderRadius: BorderRadius.circular(20)
                ),
                child: const Text("Ready to analyze", 
                  style: TextStyle(color: Color(0xFF136DEC), fontSize: 10, fontWeight: FontWeight.bold)),
              ),
          ],
        ),
        const SizedBox(height: 12),
        
        // PERBAIKAN ERROR: Menggunakan widget AspectRatio sebagai pembungkus
        AspectRatio(
          aspectRatio: 4 / 3,
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1A2633) : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: isDark ? const Color(0xFF2A3B4D) : const Color(0xFFDBE0E6)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: _selectedImage != null
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.file(_selectedImage!, fit: BoxFit.cover),
                        Positioned(
                          top: 12,
                          right: 12,
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedImage = null),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                              child: const Icon(Icons.close, color: Colors.white, size: 20),
                            ),
                          ),
                        )
                      ],
                    )
                  : const Center(child: Icon(Icons.image_outlined, size: 48, color: Colors.grey)),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _buildInputModeButton(Icons.photo_camera, "Camera", () => _pickImage(ImageSource.camera), isDark),
            const SizedBox(width: 12),
            _buildInputModeButton(Icons.image, "Gallery", () => _pickImage(ImageSource.gallery), isDark),
          ],
        ),
      ],
    );
  }

  Widget _buildInputModeButton(IconData icon, String label, VoidCallback onTap, bool isDark) {
    return Expanded(
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 20, color: const Color(0xFF136DEC)),
        label: Text(label, style: GoogleFonts.lexend(color: isDark ? Colors.white : Colors.black, fontSize: 14)),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          backgroundColor: isDark ? const Color(0xFF1A2633) : Colors.white,
        ),
      ),
    );
  }

  Widget _buildAnalyzeButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: _selectedImage == null || _isAnalyzing ? null : _analyzeContext,
        icon: _isAnalyzing ? const SizedBox.shrink() : const Icon(Icons.analytics),
        label: _isAnalyzing 
            ? const CircularProgressIndicator(color: Colors.white)
            : const Text("Analyze Context"),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF136DEC),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: GoogleFonts.lexend(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildResultsSection(bool isDark) {
    return Column(
      children: [
        Row(
          children: [
            const Icon(Icons.school, color: Color(0xFF136DEC), size: 20),
            const SizedBox(width: 8),
            Text("ANALYSIS RESULTS", style: GoogleFonts.lexend(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1A2633) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isDark ? const Color(0xFF2A3B4D) : const Color(0xFFDBE0E6)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("INTERPRETATION", style: GoogleFonts.lexend(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
              const SizedBox(height: 8),
              RichText(
                text: TextSpan(
                  style: GoogleFonts.notoSans(color: isDark ? Colors.white : Colors.black, height: 1.5),
                  children: [
                    const TextSpan(text: "The subject appears to be reacting to an unexpected event in a public setting. Facial cues suggest "),
                    WidgetSpan(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF136DEC).withValues(alpha: 0.1), 
                          borderRadius: BorderRadius.circular(4)
                        ),
                        child: const Text("surprise", style: TextStyle(color: Color(0xFF136DEC), fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const TextSpan(text: " rather than fear, indicated by the raised eyebrows and open posture."),
                  ],
                ),
              ),
              const Divider(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("CONFIDENCE SCORE", style: GoogleFonts.lexend(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                      const Text("Based on facial micro-expressions", style: TextStyle(fontSize: 10, color: Colors.grey)),
                    ],
                  ),
                  const Text("87%", style: TextStyle(color: Color(0xFF136DEC), fontSize: 24, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: 0.87,
                minHeight: 12,
                borderRadius: BorderRadius.circular(10),
                backgroundColor: isDark ? Colors.black26 : const Color(0xFFF6F7F8),
                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF136DEC)),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  _buildBadge(Icons.check_circle, "High Certainty", Colors.green),
                  const SizedBox(width: 8),
                  _buildBadge(Icons.schedule, "0.8s Processing", Colors.grey),
                ],
              )
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBadge(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}