import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Terms & Conditions')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Terms & Conditions', style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w700)),
          Text('Last updated: January 1, 2025', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 20),
          ..._sections.map((s) => _TermsSection(title: s.$1, content: s.$2)),
          const SizedBox(height: 40),
        ]),
      ),
    );
  }

  static const _sections = [
    ('1. Acceptance of Terms', 'By downloading, installing, or using RightPDF AI Converter, you agree to be bound by these Terms and Conditions. If you do not agree, do not use the app.'),
    ('2. License', 'We grant you a limited, non-exclusive, non-transferable license to use RightPDF AI Converter on your Android device for personal and commercial use, subject to these terms.'),
    ('3. Permitted Use', '''You may use RightPDF AI Converter to:
• Convert, edit, and manage PDF and document files
• Use AI features for document analysis and generation
• Share processed files through standard Android sharing
• Back up files to connected cloud services

You may NOT:
• Reverse engineer or decompile the application
• Use the app to process illegal, harmful, or copyrighted content
• Attempt to circumvent subscription restrictions
• Use AI features to generate harmful, misleading, or illegal content'''),
    ('4. Subscription & Payments', '''• Free tier includes 3 conversions per day and 5 AI queries per day
• Premium subscription provides unlimited access to all features
• Subscriptions are billed through Google Play Store
• Prices are subject to change with 30-day notice
• Refunds are handled according to Google Play\'s refund policy
• You may cancel your subscription at any time; access continues until the end of the billing period'''),
    ('5. AI Features Disclaimer', '''AI-generated content (summaries, translations, analysis, etc.) is provided for informational purposes only. We do not guarantee accuracy, completeness, or fitness for any particular purpose. AI analysis is NOT a substitute for:
• Professional legal advice
• Medical diagnosis or treatment
• Financial planning advice
• Certified translations

Always verify AI-generated content with qualified professionals.'''),
    ('6. Intellectual Property', 'RightPDF AI Converter, including its code, design, and AI models, is owned by RightPDF and protected by copyright law. You retain ownership of all files you process through the app.'),
    ('7. Disclaimer of Warranties', 'THE APP IS PROVIDED "AS IS" WITHOUT WARRANTIES OF ANY KIND. WE DO NOT WARRANT THAT THE APP WILL BE ERROR-FREE OR UNINTERRUPTED.'),
    ('8. Limitation of Liability', 'TO THE MAXIMUM EXTENT PERMITTED BY LAW, WE SHALL NOT BE LIABLE FOR ANY INDIRECT, INCIDENTAL, SPECIAL, OR CONSEQUENTIAL DAMAGES ARISING FROM YOUR USE OF THE APP.'),
    ('9. Changes to Terms', 'We reserve the right to update these terms at any time. Continued use of the app after changes constitutes acceptance of the new terms.'),
    ('10. Contact', 'For questions about these terms, contact us at: legal@rightpdf.app'),
  ];
}

class _TermsSection extends StatelessWidget {
  final String title, content;
  const _TermsSection({required this.title, required this.content});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const SizedBox(height: 20),
    Text(title, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700)),
    const SizedBox(height: 8),
    Text(content, style: GoogleFonts.poppins(fontSize: 13, height: 1.7, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8))),
  ]);
}
