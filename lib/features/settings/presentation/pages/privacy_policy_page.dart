import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Privacy Policy', style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w700)),
          Text('Last updated: January 1, 2025', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 20),
          ..._sections.map((s) => _PolicySection(title: s.$1, content: s.$2)),
          const SizedBox(height: 40),
        ]),
      ),
    );
  }

  static const _sections = [
    ('1. Introduction', '''RightPDF AI Converter ("we", "our", or "us") respects your privacy. This Privacy Policy explains how we collect, use, and protect your personal information when you use our mobile application.

By using RightPDF AI Converter, you agree to the collection and use of information in accordance with this policy.'''),
    ('2. Information We Collect', '''• Files: We process PDF, image, and document files you select. Files are processed locally on your device or via secure API calls. We do not permanently store your documents on our servers.

• Usage Data: We collect anonymized usage statistics to improve the app (which features are used, crash reports via Firebase Crashlytics).

• Device Information: We collect device type, OS version, and app version for debugging and analytics purposes.

• In-App Purchases: Purchase data is handled by Google Play. We receive confirmation of purchases but not payment card details.'''),
    ('3. AI Features', '''When you use AI features (AI Chat, AI Summary, AI Translation, etc.), your document text may be sent to Google Gemini AI API for processing. This data is subject to Google's Privacy Policy. We do not store AI conversation history on our servers beyond your device session.'''),
    ('4. Advertising', '''We use Google AdMob to display advertisements. AdMob may use cookies and device identifiers to show relevant ads. You can opt out of personalized ads in your device settings. Premium users who have removed ads are not subject to ad tracking.'''),
    ('5. Cloud Storage', '''When you connect cloud services (Google Drive, Dropbox, OneDrive, Box), we access only the files you explicitly choose to open or save. We do not access other files in your cloud storage. Your cloud credentials are managed by the respective service providers via OAuth 2.0.'''),
    ('6. Data Security', '''We implement industry-standard security measures including:
• Local file encryption using AES-256
• Secure HTTPS connections for all API calls
• Biometric/PIN authentication options
• No storage of document content on our servers'''),
    ('7. Children\'s Privacy', '''RightPDF AI Converter is not directed to children under 13. We do not knowingly collect personal information from children under 13.'''),
    ('8. Your Rights', '''You have the right to:
• Access your personal data
• Delete your account and associated data
• Opt out of analytics collection
• Disable personalized advertising

Contact us at support@rightpdf.app to exercise these rights.'''),
    ('9. Contact Us', '''For privacy-related questions, contact us at:
Email: privacy@rightpdf.app
Website: https://rightpdf.app/privacy'''),
  ];
}

class _PolicySection extends StatelessWidget {
  final String title, content;
  const _PolicySection({required this.title, required this.content});
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 20),
      Text(title, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      Text(content, style: GoogleFonts.poppins(fontSize: 13, height: 1.7, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8))),
    ]);
  }
}
