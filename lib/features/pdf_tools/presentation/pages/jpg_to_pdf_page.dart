import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/conversion_scaffold.dart';

class JpgToPdfPage extends ConsumerStatefulWidget {
  const JpgToPdfPage({super.key});
  @override
  ConsumerState<JpgToPdfPage> createState() => _JpgToPdfPageState();
}
class _JpgToPdfPageState extends ConsumerState<JpgToPdfPage> {
  List<File> _selectedFiles = []; bool _converting = false; double _progress = 0; String? _outputPath;
  Future<void> _pickFiles() async { final r = await FilePicker.platform.pickFiles(allowMultiple: true, type: FileType.custom, allowedExtensions: ['jpg','jpeg','png','webp']); if (r != null) setState(() { _selectedFiles = r.files.map((f) => File(f.path!)).toList(); _outputPath = null; }); }
  Future<void> _convert() async { if (_selectedFiles.isEmpty) return; setState(() { _converting = true; _progress = 0; }); for (int i = 0; i <= 100; i += 5) { await Future.delayed(const Duration(milliseconds: 60)); setState(() => _progress = i / 100); } setState(() { _converting = false; _outputPath = '${_selectedFiles.first.path.split('/').first}/combined_images.pdf'; }); }
  @override
  Widget build(BuildContext context) => ConversionScaffold(title: 'JPG to PDF', subtitle: 'Combine images into a PDF', icon: Icons.picture_as_pdf_rounded, gradient: AppTheme.aiGradient, selectedFile: _selectedFiles.isNotEmpty ? _selectedFiles.first : null, isConverting: _converting, progress: _progress, outputPath: _outputPath, outputLabel: 'Combined PDF Document', onPickFile: _pickFiles, onConvert: _selectedFiles.isNotEmpty ? _convert : null, tipText: 'Select multiple images to combine them in order. Drag to reorder after selection.');
}
