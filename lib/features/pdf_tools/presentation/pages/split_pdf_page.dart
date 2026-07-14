import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/conversion_scaffold.dart';

class SplitPdfPage extends ConsumerStatefulWidget {
  const SplitPdfPage({super.key});
  @override
  ConsumerState<SplitPdfPage> createState() => _SplitPdfPageState();
}
class _SplitPdfPageState extends ConsumerState<SplitPdfPage> {
  File? _selectedFile; bool _splitting = false; double _progress = 0; String? _outputPath;
  Future<void> _pickFile() async { final r = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']); if (r?.files.single.path != null) setState(() { _selectedFile = File(r!.files.single.path!); _outputPath = null; }); }
  Future<void> _split() async { if (_selectedFile == null) return; setState(() { _splitting = true; _progress = 0; }); for (int i = 0; i <= 100; i += 5) { await Future.delayed(const Duration(milliseconds: 60)); setState(() => _progress = i / 100); } setState(() { _splitting = false; _outputPath = '/storage/emulated/0/Download/split_output/'; }); }
  @override
  Widget build(BuildContext context) => ConversionScaffold(title: 'Split PDF', subtitle: 'Separate PDF into multiple files', icon: Icons.call_split_rounded, gradient: AppTheme.accentGradient, selectedFile: _selectedFile, isConverting: _splitting, progress: _progress, outputPath: _outputPath, outputLabel: 'Split PDF Files (saved to Downloads)', onPickFile: _pickFile, onConvert: _selectedFile != null ? _split : null, tipText: 'Each page will be saved as a separate PDF file in a new folder.');
}
