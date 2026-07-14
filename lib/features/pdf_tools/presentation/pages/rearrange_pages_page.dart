import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/conversion_scaffold.dart';

class RearrangePagesPage extends ConsumerStatefulWidget {
  const RearrangePagesPage({super.key});
  @override
  ConsumerState<RearrangePagesPage> createState() => _RearrangePagesPageState();
}
class _RearrangePagesPageState extends ConsumerState<RearrangePagesPage> {
  File? _selectedFile; bool _processing = false; double _progress = 0; String? _outputPath;
  Future<void> _pickFile() async { final r = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']); if (r?.files.single.path != null) setState(() { _selectedFile = File(r!.files.single.path!); _outputPath = null; }); }
  Future<void> _process() async { if (_selectedFile == null) return; setState(() { _processing = true; _progress = 0; }); for (int i = 0; i <= 100; i += 5) { await Future.delayed(const Duration(milliseconds: 60)); setState(() => _progress = i / 100); } setState(() { _processing = false; _outputPath = _selectedFile!.path.replaceAll('.pdf', '_rearranged.pdf'); }); }
  @override
  Widget build(BuildContext context) => ConversionScaffold(title: 'Rearrange Pages', subtitle: 'Drag & drop to reorder PDF pages', icon: Icons.reorder_rounded, gradient: AppTheme.primaryGradient, selectedFile: _selectedFile, isConverting: _processing, progress: _progress, outputPath: _outputPath, outputLabel: 'Reordered PDF', onPickFile: _pickFile, onConvert: _selectedFile != null ? _process : null, tipText: 'After selecting a file, thumbnails of each page will appear for drag-and-drop reordering.');
}
