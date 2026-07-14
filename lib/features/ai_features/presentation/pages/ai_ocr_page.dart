import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../../../../core/theme/app_theme.dart';

class AiOcrPage extends ConsumerStatefulWidget {
  const AiOcrPage({super.key});
  @override
  ConsumerState<AiOcrPage> createState() => _AiOcrPageState();
}

class _AiOcrPageState extends ConsumerState<AiOcrPage> {
  File? _imageFile;
  String? _extractedText;
  bool _loading = false;
  final _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);

  Future<void> _pickImage({bool fromCamera = false}) async {
    File? file;
    if (fromCamera) {
      final picked = await ImagePicker().pickImage(source: ImageSource.camera);
      if (picked != null) file = File(picked.path);
    } else {
      final r = await FilePicker.platform.pickFiles(type: FileType.image);
      if (r?.files.single.path != null) file = File(r!.files.single.path!);
    }
    if (file == null) return;
    setState(() { _imageFile = file; _loading = true; _extractedText = null; });
    try {
      final inputImage = InputImage.fromFile(file);
      final recognized = await _textRecognizer.processImage(inputImage);
      setState(() => _extractedText = recognized.text.isNotEmpty ? recognized.text : 'No text found in image.');
    } catch (e) {
      setState(() => _extractedText = 'Error processing image: $e');
    }
    setState(() => _loading = false);
  }

  @override
  void dispose() { _textRecognizer.close(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('AI OCR')),
      body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(gradient: AppTheme.accentGradient, borderRadius: BorderRadius.circular(20)),
          child: Row(children: [const Icon(Icons.document_scanner_rounded, color: Colors.white, size: 36), const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('AI OCR', style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)), Text('Extract text from images instantly', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12))]))])),
        const SizedBox(height: 20),
        Row(children: [
          Expanded(child: OutlinedButton.icon(onPressed: () => _pickImage(fromCamera: true), icon: const Icon(Icons.camera_alt_rounded), label: const Text('Camera'))),
          const SizedBox(width: 12),
          Expanded(child: FilledButton.icon(onPressed: () => _pickImage(), icon: const Icon(Icons.image_outlined), label: const Text('Gallery'))),
        ]),
        if (_imageFile != null) ...[
          const SizedBox(height: 16),
          ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.file(_imageFile!, height: 200, width: double.infinity, fit: BoxFit.cover)),
        ],
        if (_loading) ...[const SizedBox(height: 16), const Center(child: CircularProgressIndicator())],
        if (_extractedText != null) ...[
          const SizedBox(height: 20),
          Row(children: [Text('Extracted Text', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600)), const Spacer(), IconButton(icon: const Icon(Icons.copy_rounded, size: 18), onPressed: () {})]),
          const SizedBox(height: 8),
          Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: theme.dividerColor)),
            child: SelectableText(_extractedText!, style: GoogleFonts.poppins(fontSize: 13, height: 1.6))),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: OutlinedButton.icon(onPressed: () {}, icon: const Icon(Icons.copy_rounded, size: 16), label: const Text('Copy All'))),
            const SizedBox(width: 12),
            Expanded(child: FilledButton.icon(onPressed: () {}, icon: const Icon(Icons.picture_as_pdf_rounded, size: 16), label: const Text('Save as PDF'))),
          ]),
        ],
      ])),
    );
  }
}
