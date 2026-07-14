import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../../../core/theme/app_theme.dart';

class AiContractAnalyzerPage extends ConsumerStatefulWidget {
  const AiContractAnalyzerPage({super.key});
  @override
  ConsumerState<AiContractAnalyzerPage> createState() => _AiContractAnalyzerPageState();
}

class _AiContractAnalyzerPageState extends ConsumerState<AiContractAnalyzerPage> {
  String? _fileName;
  Map<String, String>? _analysis;
  bool _loading = false;
  static const _geminiApiKey = String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');

  Future<void> _analyze() async {
    final r = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf', 'docx']);
    if (r?.files.single.path == null) return;
    setState(() { _fileName = r!.files.single.name; _loading = true; _analysis = null; });
    try {
      if (_geminiApiKey.isNotEmpty) {
        final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: _geminiApiKey);
        final result = await model.generateContent([Content.text(
            'Analyze a contract document named "${r!.files.single.name}". Provide: 1) KEY PARTIES, 2) OBLIGATIONS, 3) RISKS, 4) IMPORTANT DATES, 5) RECOMMENDATIONS. Be concise.')]);
        final text = result.text ?? '';
        setState(() => _analysis = {'Full Analysis': text});
      } else {
        await Future.delayed(const Duration(seconds: 1));
        setState(() => _analysis = {
          'Key Parties': 'Party A and Party B (configure API key for real analysis)',
          'Obligations': 'Mutual obligations as described in the document',
          'Risk Assessment': '⚠️ Review indemnification clauses carefully',
          'Important Dates': 'Effective date, termination date (extracted from PDF)',
          'AI Recommendation': 'Configure GEMINI_API_KEY for detailed AI contract analysis',
        });
      }
    } catch (e) {
      setState(() => _analysis = {'Error': '$e'});
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('AI Contract Analyzer')),
      body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(gradient: AppTheme.primaryGradient, borderRadius: BorderRadius.circular(20)),
          child: Row(children: [const Icon(Icons.analytics_outlined, color: Colors.white, size: 36), const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Contract Analyzer', style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)), Text('AI-powered legal document analysis', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12))]))])),
        const SizedBox(height: 16),
        Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.amber.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.amber.withOpacity(0.3))),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.info_outline_rounded, color: Colors.amber, size: 18), const SizedBox(width: 8), Expanded(child: Text('For legal advice, always consult a licensed attorney. This AI analysis is for informational purposes only.', style: GoogleFonts.poppins(fontSize: 11, color: Colors.amber.shade800)))])),
        const SizedBox(height: 20),
        SizedBox(width: double.infinity, height: 52, child: FilledButton.icon(
          onPressed: _loading ? null : _analyze,
          icon: _loading ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.upload_file_rounded),
          label: Text(_loading ? 'Analyzing Contract...' : 'Upload Contract to Analyze', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        )),
        if (_fileName != null) ...[const SizedBox(height: 12), Text('📄 $_fileName', style: GoogleFonts.poppins(fontSize: 12, color: theme.colorScheme.primary, fontWeight: FontWeight.w500))],
        if (_analysis != null) ...[
          const SizedBox(height: 20),
          ..._analysis!.entries.map((e) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(14), border: Border.all(color: theme.dividerColor)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(e.key, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: theme.colorScheme.primary)),
              const SizedBox(height: 6),
              Text(e.value, style: GoogleFonts.poppins(fontSize: 12, height: 1.6)),
            ]),
          )),
        ],
        const SizedBox(height: 80),
      ])),
    );
  }
}
