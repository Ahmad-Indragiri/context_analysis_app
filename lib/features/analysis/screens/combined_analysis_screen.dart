import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

class CombinedAnalysisScreen extends StatefulWidget {
  const CombinedAnalysisScreen({super.key});

  @override
  State<CombinedAnalysisScreen> createState() => _CombinedAnalysisScreenState();
}

class _CombinedAnalysisScreenState extends State<CombinedAnalysisScreen> {
  final _textController = TextEditingController();
  File? _selectedImage;
  bool _isLoading = false;
  bool _showResults = false;
  final ImagePicker _picker = ImagePicker();

  // Data Hasil Simulasi
  final double _score = 87.0;
  final String _analysisText = 
      "The textual claim aligns significantly with the visual features extracted. "
      "Specifically, the object identified in the upper quadrant matches the description provided in the abstract notes.";

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _selectedImage = File(pickedFile.path));
    }
  }

  Future<void> _runAnalysis() async {
    if (_textController.text.isEmpty || _selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please provide both text and image")),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _showResults = false;
    });

    try {
      final user = Supabase.instance.client.auth.currentUser;
      
      // Simulasi delay proses AI multi-modal
      await Future.delayed(const Duration(seconds: 2));

      // Simpan ke Supabase History
      await Supabase.instance.client.from('analysis_history').insert({
        'user_id': user!.id,
        'analysis_type': 'combined',
        'input_data': _textController.text,
        'result_text': _analysisText,
        'clarity_score': _score,
      });

      if (mounted) {
        setState(() {
          _isLoading = false;
          _showResults = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF101622) : const Color(0xFFF6F6F8),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
          color: isDark ? Colors.white : Colors.black,
        ),
        title: Text(
          "Analysis",
          style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 18, color: isDark ? Colors.white : Colors.black),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Text Input Section
            _buildSectionHeader(Icons.description, "Text Data"),
            const SizedBox(height: 12),
            TextField(
              controller: _textController,
              maxLines: 5,
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
              decoration: InputDecoration(
                hintText: "Paste abstract or research observation notes here...",
                filled: true,
                fillColor: isDark ? const Color(0xFF0F172A) : Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: isDark ? Colors.white10 : Colors.black12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF135BEC)),
                ),
              ),
            ),
            
            const SizedBox(height: 24),

            // Image Input Section
            _buildSectionHeader(Icons.image, "Visual Evidence"),
            const SizedBox(height: 12),
            _buildUploadZone(isDark),

            const SizedBox(height: 32),

            // Action Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _runAnalysis,
                icon: const Icon(Icons.analytics_outlined),
                label: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Run Analysis", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF135BEC),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),

            if (_showResults) ...[
              const SizedBox(height: 32),
              _buildResultsReport(isDark),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF135BEC), size: 20),
        const SizedBox(width: 8),
        Text(title, style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 16)),
      ],
    );
  }

  Widget _buildUploadZone(bool isDark) {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 32),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0F172A).withOpacity(0.5) : Colors.white.withOpacity(0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isDark ? Colors.white10 : Colors.black12, width: 2),
        ),
        child: Column(
          children: [
            if (_selectedImage == null) ...[
              const Icon(Icons.cloud_upload_outlined, color: Color(0xFF135BEC), size: 40),
              const SizedBox(height: 12),
              const Text("Upload Image", style: TextStyle(fontWeight: FontWeight.bold)),
              const Text("PNG, JPG up to 10MB", style: TextStyle(color: Colors.grey, fontSize: 12)),
            ] else ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(_selectedImage!, height: 120, fit: BoxFit.cover),
              ),
              const SizedBox(height: 12),
              const Text("Image Selected", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildResultsReport(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text("Analysis Report", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
              child: const Row(
                children: [
                  CircleAvatar(radius: 3, backgroundColor: Colors.green),
                  SizedBox(width: 6),
                  Text("Complete", style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
            )
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B).withOpacity(0.8) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isDark ? Colors.white10 : Colors.black12),
          ),
          child: Column(
            children: [
              // Score Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("CONTEXT SCORE", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                        Text("${_score.toInt()}%", style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF135BEC))),
                      ],
                    ),
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 56,
                          height: 56,
                          child: CircularProgressIndicator(
                            value: _score / 100,
                            strokeWidth: 6,
                            backgroundColor: isDark ? Colors.white10 : Colors.black12,
                            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF135BEC)),
                            strokeCap: StrokeCap.round,
                          ),
                        ),
                        const Icon(Icons.check, color: Color(0xFF135BEC)),
                      ],
                    )
                  ],
                ),
              ),
              const Divider(height: 1),
              // Explanation Body
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Alignment Analysis", style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(_analysisText, style: TextStyle(fontSize: 14, color: isDark ? Colors.white70 : Colors.black54, height: 1.5)),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _buildTag("#VisualMatch", isDark),
                        const SizedBox(width: 8),
                        _buildTag("#HighConfidence", isDark),
                      ],
                    )
                  ],
                ),
              )
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTag(String label, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Colors.grey)),
    );
  }
}