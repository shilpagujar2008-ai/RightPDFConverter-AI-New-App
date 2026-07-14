import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/theme/app_theme.dart';

class PdfToolsPage extends StatelessWidget {
  const PdfToolsPage({super.key});

  static const _categories = [
    _ToolCategory(
      title: 'Convert',
      icon: Icons.swap_horiz_rounded,
      color: Color(0xFF1565C0),
      tools: [
        _Tool('PDF to Word', Icons.description_outlined, '/tools/pdf-to-word', 'Export PDF as editable .docx'),
        _Tool('Word to PDF', Icons.picture_as_pdf_outlined, '/tools/word-to-pdf', 'Convert .docx files to PDF'),
        _Tool('PDF to JPG', Icons.image_outlined, '/tools/pdf-to-jpg', 'Extract pages as images'),
        _Tool('JPG to PDF', Icons.picture_as_pdf_rounded, '/tools/jpg-to-pdf', 'Combine images into PDF'),
      ],
    ),
    _ToolCategory(
      title: 'Organize',
      icon: Icons.reorder_rounded,
      color: Color(0xFF7C3AED),
      tools: [
        _Tool('Merge PDF', Icons.merge_type_rounded, '/tools/merge-pdf', 'Combine multiple PDFs'),
        _Tool('Split PDF', Icons.call_split_rounded, '/tools/split-pdf', 'Separate PDF pages'),
        _Tool('Delete Pages', Icons.delete_outline_rounded, '/tools/delete-pages', 'Remove specific pages'),
        _Tool('Rearrange Pages', Icons.reorder_rounded, '/tools/rearrange-pages', 'Drag & drop reorder'),
      ],
    ),
    _ToolCategory(
      title: 'Edit',
      icon: Icons.edit_rounded,
      color: Color(0xFF00C853),
      tools: [
        _Tool('Rotate PDF', Icons.rotate_right_rounded, '/tools/rotate-pdf', 'Rotate pages any angle'),
        _Tool('Watermark', Icons.water_rounded, '/tools/watermark', 'Add text or image watermark'),
        _Tool('Digital Signature', Icons.draw_rounded, '/tools/signature', 'Sign PDF documents'),
        _Tool('Compress PDF', Icons.compress_rounded, '/tools/compress-pdf', 'Reduce file size'),
      ],
    ),
    _ToolCategory(
      title: 'Security',
      icon: Icons.security_rounded,
      color: Color(0xFFFF6D00),
      tools: [
        _Tool('Protect PDF', Icons.lock_rounded, '/tools/protect-pdf', 'Add password protection'),
        _Tool('Unlock PDF', Icons.lock_open_rounded, '/tools/unlock-pdf', 'Remove PDF password'),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PDF Tools'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _categories.length,
        itemBuilder: (context, i) {
          final cat = _categories[i];
          return _CategorySection(category: cat, index: i);
        },
      ),
    );
  }
}

class _CategorySection extends StatelessWidget {
  final _ToolCategory category;
  final int index;

  const _CategorySection({required this.category, required this.index});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (index > 0) const SizedBox(height: 24),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: category.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(category.icon, color: category.color, size: 18),
            ),
            const SizedBox(width: 10),
            Text(category.title, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
          ],
        ).animate().fadeIn(delay: (100 * index).ms),
        const SizedBox(height: 12),
        ...category.tools.asMap().entries.map((entry) {
          final tool = entry.value;
          final j = entry.key;
          return _ToolListItem(tool: tool, color: category.color)
              .animate()
              .fadeIn(delay: (50 * (index * 4 + j) + 100).ms)
              .slideX(begin: 0.1);
        }),
      ],
    );
  }
}

class _ToolListItem extends StatelessWidget {
  final _Tool tool;
  final Color color;

  const _ToolListItem({required this.tool, required this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: () => context.go(tool.route),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: theme.dividerColor),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(tool.icon, color: color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tool.title, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
                  Text(tool.subtitle, style: GoogleFonts.poppins(fontSize: 12, color: theme.colorScheme.onSurface.withOpacity(0.5))),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, size: 14, color: theme.colorScheme.onSurface.withOpacity(0.3)),
          ],
        ),
      ),
    );
  }
}

class _ToolCategory {
  final String title;
  final IconData icon;
  final Color color;
  final List<_Tool> tools;
  const _ToolCategory({required this.title, required this.icon, required this.color, required this.tools});
}

class _Tool {
  final String title;
  final IconData icon;
  final String route;
  final String subtitle;
  const _Tool(this.title, this.icon, this.route, this.subtitle);
}
