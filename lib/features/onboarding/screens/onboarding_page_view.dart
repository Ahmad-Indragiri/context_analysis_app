import 'package:flutter/material.dart';
import 'onboarding_content.dart'; 
import '../widgets/onboarding_features_widget.dart';
import '../widgets/onboarding_steps_widget.dart';
import '../../auth/screens/login_screen.dart';

class OnboardingPageView extends StatefulWidget {
  const OnboardingPageView({super.key});

  @override
  State<OnboardingPageView> createState() => _OnboardingPageViewState();
}

class _OnboardingPageViewState extends State<OnboardingPageView> {
  // Gunakan PageController untuk melacak halaman secara pasti
  final PageController _pageController = PageController();
  int _currentPage = 0;

  void _goToLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  void _nextPage() {
    // Ambil index halaman saat ini langsung dari controller agar akurat
    final int pageIndex = _pageController.page?.round() ?? 0;
    
    if (pageIndex < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      // Jika sudah di halaman index 2 (Halaman 3), pindah ke Login
      _goToLogin();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        // Pastikan state diperbarui setiap kali halaman bergeser
        onPageChanged: (index) {
          setState(() {
            _currentPage = index;
          });
        },
        children: [
          OnboardingContent(
            title: "Apa itu Context Blindness?",
            description: "Context blindness adalah kesulitan dalam memahami makna tersembunyi di balik kata-kata atau petunjuk visual.",
            imagePath: "",
            currentIndex: 0,
            onNext: _nextPage,
            onSkip: _goToLogin, 
          ),
          OnboardingFeaturesWidget(
            currentIndex: 1,
            onNext: _nextPage,
            onSkip: _goToLogin,
          ),
          OnboardingStepsWidget(
            currentIndex: 2,
            onNext: _nextPage,
            onSkip: _goToLogin,
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}