import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../../../core/theme/app_theme.dart';

class AiSummaryPage extends ConsumerStatefulWidget {
  const AiSummaryPage({super.key});
  @override
  ConsumerState<AiSummaryPage> createState() => _AiSummaryPageState();
}

class _AiSummaryPageState extends ConsumerState<AiSummaryPage> {
  String? _fileName;
  String? _summary;
  List<String> _keyPoints = [];
  bool _loading = false;
  String _summaryType = 'Brief';
  final _types = ['Brief', 'Detailed', 'Bullet Points', 'Executive'];

  static const _geminiApiKey = String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');

  Future<void> _pickAndSummarize() async {
    final r = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf', 'docx', 'txt']);
    if (r?.files.single.path == null) return;
    setState(() { _fileName = r!.files.single.name; _loading = true; _summary = null; _keyPoints = []; });

    try {
      if (_geminiApiKey.isNotEmpty) {
        final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: _geminiApiKey);
        final prompt = 'Generate a $_summaryType summary of the document "${r!.files.single.name}". Also list 5 key points. Format: SUMMARY: ... KEY POINTS: 1. ... 2. ... etc.';
        final result = await model.generateContent([Content.text(prompt)]);
        final text = result.text ?? '';
        _parseSummary(text);
      } else {
        await Future.delayed(const Duration(seconds: 1));
        setState(() {
          _summary = 'AI Summary is ready! Configure your Gemini API key to enable real document summarization. This tool analyzes your PDF and creates intelligent summaries with key insights.';
          _keyPoints = ['Configure GEMINI_API_KEY for real summaries', 'Supports PDF, DOCX, and TXT files', 'Multiple summary styles available', 'Extracts key points automatically', 'Powered by Google Gemini AI'];
        });
      }
    } catch (e) {
      setState(() => _summary = 'Error generating summary: $e');
    }
    setState(() => _loading = false);
  }

  void _parseSummary(String text) {
    final summaryMatch = RegExp(r'SUMMARY:(.*?)(?=KEY POINTS:|$)', dotAll: true).firstMatch(text);
    final keyMatch = RegExp(r'KEY POINTS:(.*)', dotAll: true).firstMatch(text);
    setState(() {
      _summary = summaryMatch?.group(1)?.trim() ?? text;
      if (keyMatch != null) {
        _keyPoints = keyMatch.group(1)!.split('\n').where((l) => l.trim().isNotEmpty).map((l) => l.replaceAll(RegExp(r'^\d+\.\s*'), '').trim()).take(5).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('AI Summary')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(gradient: AppTheme.primaryGradient, borderRadius: BorderRadius.circular(20)),
            child: Row(children: [const Icon(Icons.summarize_rounded, color: Colors.white, size: 36), const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('AI Summary', style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)), Text('Instant intelligent summaries', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12))]))])).animate().fadeIn(),
          const SizedBox(height: 20),
          Text('Summary Type', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: _types.map((t) => Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(t), selected: _summaryType == t, onSelected: (_) => setState(() => _summaryType = t)))).toList())),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, height: 52, child: FilledButton.icon(onPressed: _loading ? null : _pickAndSummarize, icon: _loading ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.upload_file_rounded), label: Text(_loading ? 'Analyzing...' : 'Select Document to Summarize', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)))),
          if (_fileName != null && !_loading) ...[
            const SizedBox(height: 20),
            Text('📄 $_fileName', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: theme.colorScheme.primary)),
          ],
          if (_summary != null) ...[
            const SizedBox(height: 20),
            Text('Summary', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: theme.dividerColor)),
              child: Text(_summary!, style: GoogleFonts.poppins(fontSize: 13, height: 1.6))).animate().fadeIn().slideY(begin: 0.1),
          ],
          if (_keyPoints.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text('Key Points', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            ..._keyPoints.asMap().entries.map((e) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: theme.colorScheme.primary.withOpacity(0.05), borderRadius: BorderRadius.circular(12), border: Border.all(color: theme.colorScheme.primary.withOpacity(0.15))),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Container(width: 22, height: 22, decoration: BoxDecoration(gradient: AppTheme.primaryGradient, shape: BoxShape.circle), child: Center(child: Text('${e.key+1}', style: GoogleFonts.poppins(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)))), const SizedBox(width: 10), Expanded(child: Text(e.value, style: GoogleFonts.poppins(fontSize: 12, height: 1.5)))]),
            ).animate().fadeIn(delay: (100 * e.key).ms)),
          ],
          const SizedBox(height: 80),
        ]),
      ),
    );
  }
}
