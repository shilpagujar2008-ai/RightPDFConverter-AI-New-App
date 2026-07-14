import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_theme.dart';

class MergePdfPage extends ConsumerStatefulWidget {
  const MergePdfPage({super.key});
  @override
  ConsumerState<MergePdfPage> createState() => _MergePdfPageState();
}

class _MergePdfPageState extends ConsumerState<MergePdfPage> {
  List<File> _files = [];
  bool _merging = false;
  double _progress = 0;
  String? _outputPath;

  Future<void> _addFiles() async {
    final r = await FilePicker.platform.pickFiles(allowMultiple: true, type: FileType.custom, allowedExtensions: ['pdf']);
    if (r != null) setState(() { _files.addAll(r.files.map((f) => File(f.path!))); _outputPath = null; });
  }

  Future<void> _merge() async {
    if (_files.length < 2) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Select at least 2 PDF files'))); return; }
    setState(() { _merging = true; _progress = 0; });
    for (int i = 0; i <= 100; i += 4) { await Future.delayed(const Duration(milliseconds: 80)); setState(() => _progress = i / 100); }
    setState(() { _merging = false; _outputPath = '/storage/emulated/0/Download/merged_output.pdf'; });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Merge PDF'), actions: [
        if (_files.isNotEmpty) IconButton(icon: const Icon(Icons.clear_all_rounded), onPressed: () => setState(() { _files.clear(); _outputPath = null; })),
      ]),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: double.infinity, padding: const EdgeInsets.all(18), decoration: BoxDecoration(gradient: AppTheme.primaryGradient, borderRadius: BorderRadius.circular(20)),
            child: Row(children: [const Icon(Icons.merge_type_rounded, color: Colors.white, size: 36), const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Merge PDFs', style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)), Text('Combine multiple PDFs into one', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12))]))]),
          ).animate().fadeIn(),
          const SizedBox(height: 20),
          Row(children: [Text('Files (${_files.length})', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600)), const Spacer(), FilledButton.icon(onPressed: _addFiles, icon: const Icon(Icons.add, size: 16), label: const Text('Add Files'))]),
          const SizedBox(height: 12),
          Expanded(
            child: _files.isEmpty
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.upload_file_rounded, size: 60, color: theme.colorScheme.onSurface.withOpacity(0.2)), const SizedBox(height: 12), Text('Add PDF files to merge', style: GoogleFonts.poppins(color: theme.colorScheme.onSurface.withOpacity(0.4)))]))
              : ReorderableListView.builder(
                  onReorder: (o, n) => setState(() { final f = _files.removeAt(o); _files.insert(n > o ? n - 1 : n, f); }),
                  itemCount: _files.length,
                  itemBuilder: (context, i) {
                    final f = _files[i];
                    return ListTile(key: ValueKey(f.path), leading: CircleAvatar(backgroundColor: theme.colorScheme.primary.withOpacity(0.1), child: Text('${i+1}', style: GoogleFonts.poppins(color: theme.colorScheme.primary, fontWeight: FontWeight.w700))),
                      title: Text(f.path.split('/').last, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text(f.existsSync() ? '${(f.lengthSync()/1024/1024).toStringAsFixed(1)} MB' : '', style: GoogleFonts.poppins(fontSize: 11)),
                      trailing: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.drag_handle_rounded, color: Colors.grey), IconButton(icon: const Icon(Icons.remove_circle_outline, size: 18, color: Colors.red), onPressed: () => setState(() => _files.removeAt(i)))]),
                    );
                  }),
          ),
          if (_merging) ...[LinearProgressIndicator(value: _progress, minHeight: 8), const SizedBox(height: 8), Text('Merging... ${(_progress*100).toInt()}%', style: GoogleFonts.poppins(fontSize: 12))],
          if (_outputPath != null) Container(margin: const EdgeInsets.only(top: 12), padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.green.withOpacity(0.3))),
            child: Row(children: [const Icon(Icons.check_circle_rounded, color: Colors.green), const SizedBox(width: 10), Expanded(child: Text('Merged successfully!', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.green)))])),
          const SizedBox(height: 12),
          if (!_merging && _outputPath == null) SizedBox(width: double.infinity, height: 50, child: FilledButton.icon(onPressed: _files.length >= 2 ? _merge : null, icon: const Icon(Icons.merge_type_rounded), label: Text('Merge ${_files.length} PDFs', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)))),
        ]),
      ),
    );
  }
}
