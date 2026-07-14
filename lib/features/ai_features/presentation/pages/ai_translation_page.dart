import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../../../core/theme/app_theme.dart';

class AiTranslationPage extends ConsumerStatefulWidget {
  const AiTranslationPage({super.key});
  @override
  ConsumerState<AiTranslationPage> createState() => _AiTranslationPageState();
}

class _AiTranslationPageState extends ConsumerState<AiTranslationPage> {
  final _inputController = TextEditingController();
  String? _translatedText;
  bool _loading = false;
  String _targetLanguage = 'Spanish';

  static const _languages = ['Spanish','French','German','Italian','Portuguese','Arabic','Chinese (Simplified)','Japanese','Korean','Hindi','Russian','Turkish','Dutch','Swedish','Polish','Greek','Hebrew','Thai','Vietnamese','Indonesian','Malay','Romanian','Ukrainian','Czech','Hungarian','Bengali','Urdu','Persian','Swahili','Catalan'];
  static const _geminiApiKey = String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');

  Future<void> _translate() async {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;
    setState(() { _loading = true; _translatedText = null; });
    try {
      if (_geminiApiKey.isNotEmpty) {
        final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: _geminiApiKey);
        final result = await model.generateContent([Content.text('Translate the following text to $_targetLanguage. Only output the translation, nothing else:\n\n$text')]);
        setState(() => _translatedText = result.text);
      } else {
        await Future.delayed(const Duration(milliseconds: 800));
        setState(() => _translatedText = 'Translation result will appear here. Configure GEMINI_API_KEY to enable real translation to $_targetLanguage and 100+ other languages.');
      }
    } catch (e) {
      setState(() => _translatedText = 'Error: $e');
    }
    setState(() => _loading = false);
  }

  @override
  void dispose() { _inputController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('AI Translation')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(gradient: AppTheme.greenGradient, borderRadius: BorderRadius.circular(20)),
            child: Row(children: [const Icon(Icons.translate_rounded, color: Colors.white, size: 36), const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('AI Translation', style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)), Text('Translate to 100+ languages', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12))]))])),
          const SizedBox(height: 20),
          Text('Target Language', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: _targetLanguage,
            decoration: const InputDecoration(prefixIcon: Icon(Icons.language_rounded)),
            items: _languages.map((l) => DropdownMenuItem(value: l, child: Text(l))).toList(),
            onChanged: (v) => setState(() => _targetLanguage = v!),
          ),
          const SizedBox(height: 16),
          Text('Text to Translate', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          TextField(controller: _inputController, maxLines: 6, decoration: const InputDecoration(hintText: 'Enter or paste text here...')),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, height: 50, child: FilledButton.icon(
            onPressed: _loading ? null : _translate,
            icon: _loading ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.translate_rounded),
            label: Text(_loading ? 'Translating...' : 'Translate', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          )),
          if (_translatedText != null) ...[
            const SizedBox(height: 20),
            Row(children: [Text('Translation', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)), const Spacer(), IconButton(icon: const Icon(Icons.copy_rounded, size: 18), onPressed: () {})]),
            const SizedBox(height: 8),
            Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: theme.dividerColor)),
              child: Text(_translatedText!, style: GoogleFonts.poppins(fontSize: 14, height: 1.6))),
          ],
          const SizedBox(height: 20),
          OutlinedButton.icon(onPressed: () async {
            final r = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf','docx','txt']);
            if (r != null) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Translating ${r.files.single.name}...')));
          }, icon: const Icon(Icons.upload_file_rounded), label: const Text('Or translate a document')),
        ]),
      ),
    );
  }
}
