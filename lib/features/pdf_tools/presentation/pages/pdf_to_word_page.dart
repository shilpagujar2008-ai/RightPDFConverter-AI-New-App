import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/conversion_scaffold.dart';

class PdfToWordPage extends ConsumerStatefulWidget {
  const PdfToWordPage({super.key});
  @override
  ConsumerState<PdfToWordPage> createState() => _PdfToWordPageState();
}

class _PdfToWordPageState extends ConsumerState<PdfToWordPage> {
  File? _selectedFile;
  bool _converting = false;
  double _progress = 0;
  String? _outputPath;

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedFile = File(result.files.single.path!);
        _outputPath = null;
      });
    }
  }

  Future<void> _convert() async {
    if (_selectedFile == null) return;
    setState(() { _converting = true; _progress = 0; });

    // Simulate conversion progress (replace with real syncfusion/ilovepdf API call)
    for (int i = 0; i <= 100; i += 5) {
      await Future.delayed(const Duration(milliseconds: 60));
      setState(() => _progress = i / 100);
    }

    // TODO: Integrate Syncfusion PDF-to-DOCX or backend API
    setState(() {
      _converting = false;
      _outputPath = _selectedFile!.path.replaceAll('.pdf', '_converted.docx');
    });
  }

  @override
  Widget build(BuildContext context) {
    return ConversionScaffold(
      title: 'PDF to Word',
      subtitle: 'Convert PDF to editable .docx',
      icon: Icons.description_outlined,
      gradient: AppTheme.primaryGradient,
      selectedFile: _selectedFile,
      isConverting: _converting,
      progress: _progress,
      outputPath: _outputPath,
      outputLabel: 'Word Document (.docx)',
      onPickFile: _pickFile,
      onConvert: _selectedFile != null ? _convert : null,
      tipText: 'For best results, use text-based PDFs rather than scanned images. Use AI OCR for scanned documents.',
    );
  }
}
