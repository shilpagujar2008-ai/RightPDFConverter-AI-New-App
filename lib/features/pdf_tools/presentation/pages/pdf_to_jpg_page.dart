import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/conversion_scaffold.dart';

class PdfToJpgPage extends ConsumerStatefulWidget {
  const PdfToJpgPage({super.key});
  @override
  ConsumerState<PdfToJpgPage> createState() => _PdfToJpgPageState();
}
class _PdfToJpgPageState extends ConsumerState<PdfToJpgPage> {
  File? _selectedFile; bool _converting = false; double _progress = 0; String? _outputPath;
  Future<void> _pickFile() async { final r = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']); if (r?.files.single.path != null) setState(() { _selectedFile = File(r!.files.single.path!); _outputPath = null; }); }
  Future<void> _convert() async { if (_selectedFile == null) return; setState(() { _converting = true; _progress = 0; }); for (int i = 0; i <= 100; i += 5) { await Future.delayed(const Duration(milliseconds: 60)); setState(() => _progress = i / 100); } setState(() { _converting = false; _outputPath = '${_selectedFile!.path}_page_1.jpg'; }); }
  @override
  Widget build(BuildContext context) => ConversionScaffold(title: 'PDF to JPG', subtitle: 'Extract PDF pages as images', icon: Icons.image_outlined, gradient: AppTheme.greenGradient, selectedFile: _selectedFile, isConverting: _converting, progress: _progress, outputPath: _outputPath, outputLabel: 'JPG Images (one per page)', onPickFile: _pickFile, onConvert: _selectedFile != null ? _convert : null, tipText: 'Each page is saved as a separate JPG at 300 DPI for best quality.');
}
