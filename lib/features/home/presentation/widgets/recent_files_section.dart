import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

class RecentFilesSection extends ConsumerWidget {
  const RecentFilesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // In production, connect to recentFilesProvider
    return Column(
      children: List.generate(3, (i) => _RecentFileItem(index: i)),
    );
  }
}

class _RecentFileItem extends StatelessWidget {
  final int index;
  const _RecentFileItem({required this.index});

  static const _names = ['Annual Report 2024.pdf', 'Contract_Draft_v2.pdf', 'Invoice_March.pdf'];
  static const _dates = ['2 hours ago', 'Yesterday', '3 days ago'];
  static const _sizes = ['2.4 MB', '1.1 MB', '345 KB'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.picture_as_pdf_rounded, color: theme.colorScheme.primary, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_names[index], style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text('${_sizes[index]} · ${_dates[index]}', style: GoogleFonts.poppins(fontSize: 11, color: theme.colorScheme.onSurface.withOpacity(0.5))),
              ],
            ),
          ),
          Icon(Icons.more_vert_rounded, color: theme.iconTheme.color?.withOpacity(0.4), size: 20),
        ],
      ),
    );
  }
}
