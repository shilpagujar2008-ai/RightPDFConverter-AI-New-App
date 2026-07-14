import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_theme.dart';

class AiResumeBuilderPage extends ConsumerStatefulWidget {
  const AiResumeBuilderPage({super.key});
  @override
  ConsumerState<AiResumeBuilderPage> createState() => _AiResumeBuilderPageState();
}

class _AiResumeBuilderPageState extends ConsumerState<AiResumeBuilderPage> {
  final _nameController = TextEditingController();
  final _titleController = TextEditingController();
  final _skillsController = TextEditingController();
  final _experienceController = TextEditingController();
  final _educationController = TextEditingController();
  String? _generatedResume;
  bool _loading = false;
  static const _geminiApiKey = String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');

  Future<void> _generateResume() async {
    if (_nameController.text.isEmpty || _titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill in Name and Job Title')));
      return;
    }
    setState(() { _loading = true; _generatedResume = null; });
    try {
      if (_geminiApiKey.isNotEmpty) {
        final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: _geminiApiKey);
        final prompt = '''Create a professional resume for:
Name: ${_nameController.text}
Job Title: ${_titleController.text}
Skills: ${_skillsController.text}
Experience: ${_experienceController.text}
Education: ${_educationController.text}

Generate a complete, ATS-friendly resume with proper sections.''';
        final result = await model.generateContent([Content.text(prompt)]);
        setState(() => _generatedResume = result.text);
      } else {
        await Future.delayed(const Duration(seconds: 1));
        setState(() => _generatedResume = '''${_nameController.text.toUpperCase()}
${_titleController.text}
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

PROFESSIONAL SUMMARY
Experienced ${_titleController.text} with strong expertise and proven track record of delivering results.

SKILLS
${_skillsController.text.split(',').map((s) => '• ${s.trim()}').join('\n')}

EXPERIENCE
${_experienceController.text}

EDUCATION
${_educationController.text}

[Configure GEMINI_API_KEY for AI-generated professional content]''');
      }
    } catch (e) {
      setState(() => _generatedResume = 'Error: $e');
    }
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _nameController.dispose(); _titleController.dispose(); _skillsController.dispose();
    _experienceController.dispose(); _educationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('AI Resume Builder')),
      body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(gradient: AppTheme.aiGradient, borderRadius: BorderRadius.circular(20)),
          child: Row(children: [const Icon(Icons.work_outline_rounded, color: Colors.white, size: 36), const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('AI Resume Builder', style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)), Text('Create professional resumes with AI', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12))]))]).animate().fadeIn(),
        ),
        const SizedBox(height: 20),
        _field('Full Name', _nameController, Icons.person_rounded),
        _field('Job Title / Role', _titleController, Icons.work_rounded),
        _field('Skills (comma separated)', _skillsController, Icons.star_rounded, maxLines: 2),
        _field('Work Experience', _experienceController, Icons.history_rounded, maxLines: 4),
        _field('Education', _educationController, Icons.school_rounded, maxLines: 2),
        const SizedBox(height: 16),
        SizedBox(width: double.infinity, height: 52, child: FilledButton.icon(
          onPressed: _loading ? null : _generateResume,
          icon: _loading ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.auto_awesome_rounded),
          label: Text(_loading ? 'Generating...' : 'Generate Resume with AI', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        )),
        if (_generatedResume != null) ...[
          const SizedBox(height: 24),
          Row(children: [Text('Generated Resume', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600)), const Spacer(),
            FilledButton.icon(onPressed: () {}, icon: const Icon(Icons.picture_as_pdf_rounded, size: 16), label: const Text('Export PDF'))]),
          const SizedBox(height: 8),
          Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: theme.dividerColor)),
            child: SelectableText(_generatedResume!, style: GoogleFonts.poppins(fontSize: 12, height: 1.7))).animate().fadeIn().slideY(begin: 0.1),
        ],
        const SizedBox(height: 80),
      ])),
    );
  }

  Widget _field(String label, TextEditingController ctrl, IconData icon, {int maxLines = 1}) {
    return Padding(padding: const EdgeInsets.only(bottom: 12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500)),
      const SizedBox(height: 6),
      TextField(controller: ctrl, maxLines: maxLines, decoration: InputDecoration(prefixIcon: Icon(icon))),
    ]));
  }
}
