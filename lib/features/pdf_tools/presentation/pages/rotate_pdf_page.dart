import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/conversion_scaffold.dart';

class RotatePdfPage extends ConsumerStatefulWidget {
  const RotatePdfPage({super.key});
  @override
  ConsumerState<RotatePdfPage> createState() => _RotatePdfPageState();
}
class _RotatePdfPageState extends ConsumerState<RotatePdfPage> {
  File? _selectedFile; bool _rotating = false; double _progress = 0; String? _outputPath;
  Future<void> _pickFile() async { final r = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']); if (r?.files.single.path != null) setState(() { _selectedFile = File(r!.files.single.path!); _outputPath = null; }); }
  Future<void> _rotate() async { if (_selectedFile == null) return; setState(() { _rotating = true; _progress = 0; }); for (int i = 0; i <= 100; i += 5) { await Future.delayed(const Duration(milliseconds: 60)); setState(() => _progress = i / 100); } setState(() { _rotating = false; _outputPath = _selectedFile!.path.replaceAll('.pdf', '_rotated.pdf'); }); }
  @override
  Widget build(BuildContext context) => ConversionScaffold(title: 'Rotate PDF', subtitle: 'Rotate all or selected pages', icon: Icons.rotate_right_rounded, gradient: AppTheme.aiGradient, selectedFile: _selectedFile, isConverting: _rotating, progress: _progress, outputPath: _outputPath, outputLabel: 'Rotated PDF', onPickFile: _pickFile, onConvert: _selectedFile != null ? _rotate : null, tipText: 'You can rotate all pages or select specific pages to rotate.');
}
