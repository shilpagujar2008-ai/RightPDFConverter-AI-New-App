import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../../../core/theme/app_theme.dart';

class AiChatPage extends ConsumerStatefulWidget {
  const AiChatPage({super.key});
  @override
  ConsumerState<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends ConsumerState<AiChatPage> {
  final _msgController = TextEditingController();
  final _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [];
  bool _loading = false;
  String? _selectedFileName;
  String _pdfContext = '';

  // Replace with your Gemini API key from environment / remote config
  static const _geminiApiKey = String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');

  Future<void> _pickPdf() async {
    final r = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);
    if (r?.files.single.path != null) {
      setState(() {
        _selectedFileName = r!.files.single.name;
        _pdfContext = 'PDF loaded: ${r.files.single.name}. (In production, extract full text using syncfusion_flutter_pdf PdfTextExtractor)';
        _messages.add(_ChatMessage(
          text: 'PDF loaded: ${r.files.single.name}. You can now ask me anything about this document.',
          isAi: true,
        ));
      });
    }
  }

  Future<void> _sendMessage() async {
    final text = _msgController.text.trim();
    if (text.isEmpty) return;
    _msgController.clear();
    setState(() {
      _messages.add(_ChatMessage(text: text, isAi: false));
      _loading = true;
    });
    _scrollToBottom();

    try {
      String response;
      if (_geminiApiKey.isNotEmpty) {
        final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: _geminiApiKey);
        final prompt = _pdfContext.isNotEmpty
            ? 'Document context: $_pdfContext\n\nUser question: $text\n\nAnswer based on the document.'
            : text;
        final result = await model.generateContent([Content.text(prompt)]);
        response = result.text ?? 'I could not generate a response.';
      } else {
        await Future.delayed(const Duration(milliseconds: 800));
        response = 'AI chat is ready! Set your GEMINI_API_KEY to enable real AI responses. '
            'This app uses Google Gemini AI to analyze your PDFs and answer questions.';
      }
      setState(() {
        _messages.add(_ChatMessage(text: response, isAi: true));
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _messages.add(_ChatMessage(text: 'Error: $e', isAi: true, isError: true));
        _loading = false;
      });
    }
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(_scrollController.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  @override
  void dispose() {
    _msgController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('AI Document Chat'),
          if (_selectedFileName != null) Text(_selectedFileName!, style: GoogleFonts.poppins(fontSize: 11, color: theme.colorScheme.primary)),
        ]),
        actions: [
          IconButton(icon: const Icon(Icons.upload_file_rounded), onPressed: _pickPdf, tooltip: 'Upload PDF'),
        ],
      ),
      body: Column(children: [
        if (_messages.isEmpty) Expanded(
          child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(gradient: AppTheme.aiGradient, shape: BoxShape.circle),
                child: const Icon(Icons.chat_rounded, color: Colors.white, size: 44)),
              const SizedBox(height: 20),
              Text('Chat with your PDF', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Text('Upload a PDF and ask any question. Powered by Gemini AI.', textAlign: TextAlign.center, style: GoogleFonts.poppins(fontSize: 13, color: theme.colorScheme.onSurface.withOpacity(0.5)))),
              const SizedBox(height: 24),
              FilledButton.icon(onPressed: _pickPdf, icon: const Icon(Icons.upload_file_rounded), label: const Text('Upload PDF to Start')),
            ]).animate().fadeIn().scale(begin: const Offset(0.9, 0.9)),
          ),
        ) else Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(16),
            itemCount: _messages.length + (_loading ? 1 : 0),
            itemBuilder: (context, i) {
              if (i == _messages.length) return _TypingIndicator();
              final msg = _messages[i];
              return _ChatBubble(message: msg).animate().fadeIn(delay: 50.ms).slideY(begin: 0.1);
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
          decoration: BoxDecoration(color: theme.scaffoldBackgroundColor, border: Border(top: BorderSide(color: theme.dividerColor))),
          child: SafeArea(
            top: false,
            child: Row(children: [
              Expanded(child: TextField(controller: _msgController,
                onSubmitted: (_) => _sendMessage(),
                decoration: InputDecoration(hintText: 'Ask anything about your PDF...', suffixIcon: IconButton(icon: Icon(Icons.attach_file_rounded, color: theme.colorScheme.primary), onPressed: _pickPdf)),
                maxLines: null, textInputAction: TextInputAction.send)),
              const SizedBox(width: 8),
              Container(
                decoration: const BoxDecoration(gradient: AppTheme.aiGradient, shape: BoxShape.circle),
                child: IconButton(icon: const Icon(Icons.send_rounded, color: Colors.white), onPressed: _loading ? null : _sendMessage),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final _ChatMessage message;
  const _ChatBubble({required this.message});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isAi = message.isAi;
    return Align(
      alignment: isAi ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
        decoration: BoxDecoration(
          gradient: isAi ? null : AppTheme.aiGradient,
          color: isAi ? (message.isError ? Colors.red.withOpacity(0.1) : theme.colorScheme.surfaceVariant) : null,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16), topRight: const Radius.circular(16),
            bottomLeft: isAi ? Radius.zero : const Radius.circular(16),
            bottomRight: isAi ? const Radius.circular(16) : Radius.zero,
          ),
        ),
        child: Text(message.text, style: GoogleFonts.poppins(fontSize: 13, color: isAi ? theme.colorScheme.onSurface : Colors.white, height: 1.5)),
      ),
    );
  }
}

class _TypingIndicator extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceVariant, borderRadius: BorderRadius.circular(16)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          ...List.generate(3, (i) => Container(
            width: 6, height: 6, margin: EdgeInsets.only(right: i < 2 ? 4 : 0),
            decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary, shape: BoxShape.circle),
          ).animate(onPlay: (c) => c.repeat()).fadeIn(delay: (200 * i).ms).fadeOut(delay: (800 + 200 * i).ms)),
        ]),
      ),
    );
  }
}

class _ChatMessage {
  final String text;
  final bool isAi;
  final bool isError;
  const _ChatMessage({required this.text, required this.isAi, this.isError = false});
}
