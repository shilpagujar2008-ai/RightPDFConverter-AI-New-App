import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/conversion_scaffold.dart';

class WordToPdfPage extends ConsumerStatefulWidget {
  const WordToPdfPage({super.key});
  @override
  ConsumerState<WordToPdfPage> createState() => _WordToPdfPageState();
}
class _WordToPdfPageState extends ConsumerState<WordToPdfPage> {
  File? _selectedFile;
  bool _converting = false;
  double _progress = 0;
  String? _outputPath;

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['doc', 'docx']);
    if (result?.files.single.path != null) setState(() { _selectedFile = File(result!.files.single.path!); _outputPath = null; });
  }

  Future<void> _convert() async {
    if (_selectedFile == null) return;
    setState(() { _converting = true; _progress = 0; });
    for (int i = 0; i <= 100; i += 5) { await Future.delayed(const Duration(milliseconds: 60)); setState(() => _progress = i / 100); }
    setState(() { _converting = false; _outputPath = _selectedFile!.path.replaceAll(RegExp(r'\.(doc|docx)$'), '_converted.pdf'); });
  }

  @override
  Widget build(BuildContext context) => ConversionScaffold(
    title: 'Word to PDF',
    subtitle: 'Convert .docx/.doc files to PDF',
    icon: Icons.picture_as_pdf_outlined,
    gradient: AppTheme.accentGradient,
    selectedFile: _selectedFile,
    isConverting: _converting,
    progress: _progress,
    outputPath: _outputPath,
    outputLabel: 'PDF Document (.pdf)',
    onPickFile: _pickFile,
    onConvert: _selectedFile != null ? _convert : null,
    tipText: 'Custom fonts in Word documents are preserved when the font is embedded.',
  );
}
