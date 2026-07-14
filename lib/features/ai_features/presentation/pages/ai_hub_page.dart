import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_theme.dart';

class AiHubPage extends StatelessWidget {
  const AiHubPage({super.key});

  static const _features = [
    _AiFeatureData('AI Document Chat', 'Chat with any PDF', Icons.chat_rounded, AppTheme.aiGradient, '/ai/chat', 'Ask questions, get answers from any PDF'),
    _AiFeatureData('AI Summary', 'Instant smart summary', Icons.summarize_rounded, AppTheme.primaryGradient, '/ai/summary', 'Get key points in seconds'),
    _AiFeatureData('AI Translate', '100+ languages', Icons.translate_rounded, AppTheme.greenGradient, '/ai/translate', 'Translate documents to any language'),
    _AiFeatureData('AI OCR', 'Image to text', Icons.document_scanner_rounded, AppTheme.accentGradient, '/ai/ocr', 'Extract text from images & scanned PDFs'),
    _AiFeatureData('AI Resume Builder', 'Build with AI', Icons.work_outline_rounded, AppTheme.aiGradient, '/ai/resume', 'Create professional resumes instantly'),
    _AiFeatureData('AI Contract Analyzer', 'Legal analysis', Icons.analytics_outlined, AppTheme.primaryGradient, '/ai/contract', 'Analyze contracts for risks & clauses'),
    _AiFeatureData('Document Scanner', 'Scan with camera', Icons.camera_alt_rounded, AppTheme.accentGradient, '/ai/scan', 'Scan physical documents to PDF'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('AI Features')),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(gradient: AppTheme.aiGradient, borderRadius: BorderRadius.circular(20)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 22)),
                  const SizedBox(width: 10),
                  Text('Powered by Gemini AI', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12)),
                ]),
                const SizedBox(height: 10),
                Text('AI-Powered\nDocument Suite', style: GoogleFonts.poppins(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700, height: 1.2)),
                const SizedBox(height: 6),
                Text('26 intelligent tools to transform how you work with documents', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12)),
              ]),
            ).animate().fadeIn().slideY(begin: -0.1),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final f = _features[i];
                  return _AiFeatureTile(feature: f, index: i);
                },
                childCount: _features.length,
              ),
            ),
          ),
          // More AI features coming soon
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('More AI Features', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: const [
                  'Grammar Correction', 'Cover Letter', 'Invoice Reader',
                  'Handwriting Recognition', 'Table Extraction',
                  'Voice Reading (TTS)', 'Document Classification',
                  'Smart Search', 'Duplicate Detection', 'Auto Rename',
                  'Email Writer', 'Notes Generator', 'Flashcards',
                  'Study Assistant', 'Legal Assistant', 'Medical Summary',
                  'Financial Summary', 'Research Assistant'
                ].map((t) => Chip(label: Text(t, style: GoogleFonts.poppins(fontSize: 11)))).toList()),
                const SizedBox(height: 80),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _AiFeatureTile extends StatelessWidget {
  final _AiFeatureData feature;
  final int index;
  const _AiFeatureTile({required this.feature, required this.index});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: () => context.go(feature.route),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: theme.dividerColor)),
        child: Row(children: [
          Container(width: 52, height: 52, decoration: BoxDecoration(gradient: feature.gradient, borderRadius: BorderRadius.circular(14)),
            child: Icon(feature.icon, color: Colors.white, size: 26)),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(feature.title, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
            Text(feature.description, style: GoogleFonts.poppins(fontSize: 11, color: theme.colorScheme.onSurface.withOpacity(0.5)), maxLines: 1, overflow: TextOverflow.ellipsis),
          ])),
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(gradient: feature.gradient, borderRadius: BorderRadius.circular(8)),
            child: Text('AI', style: GoogleFonts.poppins(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700))),
          const SizedBox(width: 8),
          Icon(Icons.arrow_forward_ios_rounded, size: 14, color: theme.colorScheme.onSurface.withOpacity(0.3)),
        ]),
      ),
    ).animate().fadeIn(delay: (80 * index).ms).slideX(begin: 0.1);
  }
}

class _AiFeatureData {
  final String title, subtitle, description, route;
  final IconData icon;
  final Gradient gradient;
  const _AiFeatureData(this.title, this.subtitle, this.icon, this.gradient, this.route, this.description);
}
