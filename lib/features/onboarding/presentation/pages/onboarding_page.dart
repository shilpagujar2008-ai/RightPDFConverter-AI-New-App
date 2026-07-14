import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:hive/hive.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/hive_constants.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});
  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _controller = PageController();
  int _currentPage = 0;

  static const _pages = [
    _OnboardPage('Welcome to RightPDF AI', 'The most powerful PDF & AI document suite in your pocket.', Icons.auto_awesome_rounded, AppTheme.primaryGradient),
    _OnboardPage('25+ PDF Tools', 'Convert, merge, split, compress, watermark, sign — everything in one app.', Icons.picture_as_pdf_rounded, AppTheme.accentGradient),
    _OnboardPage('AI-Powered Intelligence', 'Chat with PDFs, get instant summaries, translate documents, and extract data with AI.', Icons.psychology_rounded, AppTheme.aiGradient),
    _OnboardPage('Cloud & Secure', 'Connect Google Drive, Dropbox, OneDrive. Your files stay protected with encryption.', Icons.cloud_done_rounded, AppTheme.greenGradient),
  ];

  void _next() {
    if (_currentPage < _pages.length - 1) {
      _controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    await Hive.box(HiveConstants.settingsBox).put(HiveConstants.onboardingDoneKey, true);
    if (mounted) context.go('/home');
  }

  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        PageView.builder(
          controller: _controller,
          onPageChanged: (i) => setState(() => _currentPage = i),
          itemCount: _pages.length,
          itemBuilder: (context, i) => _OnboardingSlide(page: _pages[i]),
        ),
        Positioned(bottom: 60, left: 24, right: 24, child: Column(children: [
          // Dots
          Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(_pages.length, (i) => AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: _currentPage == i ? 24 : 8, height: 8,
            decoration: BoxDecoration(color: _currentPage == i ? Colors.white : Colors.white38, borderRadius: BorderRadius.circular(4)),
          ))),
          const SizedBox(height: 24),
          Row(children: [
            if (_currentPage < _pages.length - 1)
              Expanded(child: TextButton(onPressed: _finish, child: Text('Skip', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 15)))),
            Expanded(flex: _currentPage < _pages.length - 1 ? 2 : 1, child: ElevatedButton(
              onPressed: _next,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppTheme.primaryBlue, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              child: Text(_currentPage == _pages.length - 1 ? 'Get Started' : 'Next', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700)),
            )),
          ]),
        ])),
      ]),
    );
  }
}

class _OnboardingSlide extends StatelessWidget {
  final _OnboardPage page;
  const _OnboardingSlide({required this.page});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(gradient: page.gradient),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(padding: const EdgeInsets.all(32), decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), shape: BoxShape.circle),
              child: Icon(page.icon, color: Colors.white, size: 72)).animate().scale(delay: 100.ms).then().animate(onPlay: (c) => c.repeat(reverse: true)).moveY(begin: 0, end: -10, duration: 2000.ms, curve: Curves.easeInOut),
            const SizedBox(height: 48),
            Text(page.title, textAlign: TextAlign.center, style: GoogleFonts.poppins(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800, height: 1.2)).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2),
            const SizedBox(height: 16),
            Text(page.subtitle, textAlign: TextAlign.center, style: GoogleFonts.poppins(color: Colors.white70, fontSize: 15, height: 1.6)).animate().fadeIn(delay: 300.ms),
          ]),
        ),
      ),
    );
  }
}

class _OnboardPage {
  final String title, subtitle;
  final IconData icon;
  final Gradient gradient;
  const _OnboardPage(this.title, this.subtitle, this.icon, this.gradient);
}
