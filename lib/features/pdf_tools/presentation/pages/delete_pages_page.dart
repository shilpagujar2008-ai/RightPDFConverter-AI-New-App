import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/conversion_scaffold.dart';

class DeletePagesPage extends ConsumerStatefulWidget {
  const DeletePagesPage({super.key});
  @override
  ConsumerState<DeletePagesPage> createState() => _DeletePagesPageState();
}
class _DeletePagesPageState extends ConsumerState<DeletePagesPage> {
  File? _selectedFile; bool _processing = false; double _progress = 0; String? _outputPath;
  Future<void> _pickFile() async { final r = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']); if (r?.files.single.path != null) setState(() { _selectedFile = File(r!.files.single.path!); _outputPath = null; }); }
  Future<void> _process() async { if (_selectedFile == null) return; setState(() { _processing = true; _progress = 0; }); for (int i = 0; i <= 100; i += 5) { await Future.delayed(const Duration(milliseconds: 60)); setState(() => _progress = i / 100); } setState(() { _processing = false; _outputPath = _selectedFile!.path.replaceAll('.pdf', '_pages_deleted.pdf'); }); }
  @override
  Widget build(BuildContext context) => ConversionScaffold(title: 'Delete Pages', subtitle: 'Remove specific pages from PDF', icon: Icons.delete_outline_rounded, gradient: AppTheme.accentGradient, selectedFile: _selectedFile, isConverting: _processing, progress: _progress, outputPath: _outputPath, outputLabel: 'PDF with pages removed', onPickFile: _pickFile, onConvert: _selectedFile != null ? _process : null, tipText: 'Enter page numbers or ranges (e.g. 1, 3-5, 7) to delete.');
}
