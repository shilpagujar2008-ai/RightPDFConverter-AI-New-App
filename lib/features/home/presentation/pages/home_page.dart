import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../widgets/home_tool_card.dart';
import '../widgets/home_ai_card.dart';
import '../widgets/recent_files_section.dart';
import '../widgets/banner_ad_widget.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Hero Header
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            elevation: 0,
            backgroundColor: theme.scaffoldBackgroundColor,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'RightPDF AI',
                                  style: GoogleFonts.poppins(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ).animate().fadeIn(delay: 100.ms).slideX(begin: -0.2),
                                Text(
                                  'Your AI-powered PDF suite',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    color: Colors.white70,
                                  ),
                                ).animate().fadeIn(delay: 200.ms),
                              ],
                            ),
                            Row(
                              children: [
                                IconButton(
                                  onPressed: () => context.go('/settings'),
                                  icon: const Icon(Icons.notifications_outlined, color: Colors.white),
                                ),
                                GestureDetector(
                                  onTap: () => context.go('/subscription'),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: Colors.white38),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.workspace_premium, color: Color(0xFFFFD700), size: 16),
                                        const SizedBox(width: 4),
                                        Text('Pro', style: GoogleFonts.poppins(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Search bar
                        GestureDetector(
                          onTap: () {},
                          child: Container(
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white30),
                            ),
                            child: Row(
                              children: [
                                const SizedBox(width: 12),
                                const Icon(Icons.search_rounded, color: Colors.white70, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  'Search tools, files, AI features...',
                                  style: GoogleFonts.poppins(color: Colors.white60, fontSize: 13),
                                ),
                              ],
                            ),
                          ).animate().fadeIn(delay: 300.ms),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Quick Actions
                  _SectionTitle(title: 'Quick Convert', onSeeAll: () => context.go('/tools')),
                  const SizedBox(height: 12),
                  _QuickActionsGrid(),

                  const SizedBox(height: 24),

                  // AI Features
                  _SectionTitle(
                    title: '✨ AI Features',
                    onSeeAll: () => context.go('/ai'),
                    badge: 'NEW',
                  ),
                  const SizedBox(height: 12),
                  _AiFeaturesScroll(),

                  const SizedBox(height: 24),

                  // PDF Tools
                  _SectionTitle(title: 'PDF Tools', onSeeAll: () => context.go('/tools')),
                  const SizedBox(height: 12),
                  _PdfToolsGrid(),

                  const SizedBox(height: 24),

                  // Recent Files
                  _SectionTitle(title: 'Recent Files', onSeeAll: () => context.go('/files')),
                  const SizedBox(height: 12),
                  const RecentFilesSection(),

                  const SizedBox(height: 16),

                  // Banner Ad
                  const BannerAdWidget(),

                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;
  final String? badge;

  const _SectionTitle({required this.title, this.onSeeAll, this.badge});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Text(
              title,
              style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            if (badge != null) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  gradient: AppTheme.aiGradient,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  badge!,
                  style: GoogleFonts.poppins(fontSize: 9, fontWeight: FontWeight.w700, color: Colors.white),
                ),
              ),
            ],
          ],
        ),
        if (onSeeAll != null)
          TextButton(
            onPressed: onSeeAll,
            child: Text('See all', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500)),
          ),
      ],
    );
  }
}

class _QuickActionsGrid extends StatelessWidget {
  final List<_QuickAction> actions = const [
    _QuickAction('PDF → Word', Icons.description_outlined, AppTheme.primaryGradient, '/tools/pdf-to-word'),
    _QuickAction('Word → PDF', Icons.picture_as_pdf_outlined, AppTheme.accentGradient, '/tools/word-to-pdf'),
    _QuickAction('PDF → JPG', Icons.image_outlined, AppTheme.greenGradient, '/tools/pdf-to-jpg'),
    _QuickAction('JPG → PDF', Icons.picture_as_pdf_rounded, AppTheme.aiGradient, '/tools/jpg-to-pdf'),
  ];

  const _QuickActionsGrid();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: actions.asMap().entries.map((entry) {
        final action = entry.value;
        final i = entry.key;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: i < actions.length - 1 ? 8 : 0,
            ),
            child: HomeToolCard(
              title: action.title,
              icon: action.icon,
              gradient: action.gradient,
              onTap: () => context.go(action.route),
            ).animate().fadeIn(delay: (100 * i).ms).slideY(begin: 0.3, end: 0),
          ),
        );
      }).toList(),
    );
  }
}

class _QuickAction {
  final String title;
  final IconData icon;
  final Gradient gradient;
  final String route;
  const _QuickAction(this.title, this.icon, this.gradient, this.route);
}

class _AiFeaturesScroll extends StatelessWidget {
  final List<_AiFeature> features = const [
    _AiFeature('AI Chat', 'Chat with any PDF', Icons.chat_rounded, AppTheme.aiGradient, '/ai/chat'),
    _AiFeature('AI Summary', 'Instant summaries', Icons.summarize_rounded, AppTheme.primaryGradient, '/ai/summary'),
    _AiFeature('Translate', '100+ languages', Icons.translate_rounded, AppTheme.greenGradient, '/ai/translate'),
    _AiFeature('OCR', 'Extract text', Icons.document_scanner_rounded, AppTheme.accentGradient, '/ai/ocr'),
    _AiFeature('Resume', 'Build with AI', Icons.work_outline_rounded, AppTheme.aiGradient, '/ai/resume'),
    _AiFeature('Analyze', 'Contract AI', Icons.analytics_outlined, AppTheme.primaryGradient, '/ai/contract'),
  ];

  const _AiFeaturesScroll();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: features.length,
        itemBuilder: (context, i) {
          final feature = features[i];
          return Padding(
            padding: EdgeInsets.only(right: i < features.length - 1 ? 12 : 0),
            child: HomeAiCard(
              title: feature.title,
              subtitle: feature.subtitle,
              icon: feature.icon,
              gradient: feature.gradient,
              onTap: () => context.go(feature.route),
            ).animate().fadeIn(delay: (80 * i).ms).slideX(begin: 0.2),
          );
        },
      ),
    );
  }
}

class _AiFeature {
  final String title;
  final String subtitle;
  final IconData icon;
  final Gradient gradient;
  final String route;
  const _AiFeature(this.title, this.subtitle, this.icon, this.gradient, this.route);
}

class _PdfToolsGrid extends StatelessWidget {
  static const tools = [
    ('Merge PDF', Icons.merge_type_rounded, '/tools/merge-pdf'),
    ('Split PDF', Icons.call_split_rounded, '/tools/split-pdf'),
    ('Compress', Icons.compress_rounded, '/tools/compress-pdf'),
    ('Rotate', Icons.rotate_right_rounded, '/tools/rotate-pdf'),
    ('Watermark', Icons.water_rounded, '/tools/watermark'),
    ('Protect', Icons.lock_rounded, '/tools/protect-pdf'),
    ('Unlock', Icons.lock_open_rounded, '/tools/unlock-pdf'),
    ('Signature', Icons.draw_rounded, '/tools/signature'),
    ('Delete Pages', Icons.delete_outline_rounded, '/tools/delete-pages'),
    ('Rearrange', Icons.reorder_rounded, '/tools/rearrange-pages'),
  ];

  const _PdfToolsGrid();

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        crossAxisSpacing: 8,
        mainAxisSpacing: 12,
        childAspectRatio: 0.8,
      ),
      itemCount: tools.length,
      itemBuilder: (context, i) {
        final tool = tools[i];
        return GestureDetector(
          onTap: () => context.go(tool.$3),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  tool.$2,
                  color: Theme.of(context).colorScheme.primary,
                  size: 24,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                tool.$1,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w500),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ).animate().fadeIn(delay: (50 * i).ms).scale(begin: const Offset(0.8, 0.8));
      },
    );
  }
}
