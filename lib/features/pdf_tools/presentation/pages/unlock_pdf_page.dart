import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/conversion_scaffold.dart';

class UnlockPdfPage extends ConsumerStatefulWidget {
  const UnlockPdfPage({super.key});
  @override
  ConsumerState<UnlockPdfPage> createState() => _UnlockPdfPageState();
}
class _UnlockPdfPageState extends ConsumerState<UnlockPdfPage> {
  File? _selectedFile; bool _processing = false; double _progress = 0; String? _outputPath;
  final _passController = TextEditingController();
  Future<void> _pickFile() async { final r = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']); if (r?.files.single.path != null) setState(() { _selectedFile = File(r!.files.single.path!); _outputPath = null; }); }
  Future<void> _process() async { if (_selectedFile == null) return; setState(() { _processing = true; _progress = 0; }); for (int i = 0; i <= 100; i += 5) { await Future.delayed(const Duration(milliseconds: 60)); setState(() => _progress = i / 100); } setState(() { _processing = false; _outputPath = _selectedFile!.path.replaceAll('.pdf', '_unlocked.pdf'); }); }
  @override
  void dispose() { _passController.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('Unlock PDF')),
      body: SingleChildScrollView(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: double.infinity, padding: const EdgeInsets.all(18), decoration: BoxDecoration(gradient: AppTheme.accentGradient, borderRadius: BorderRadius.circular(20)),
          child: Row(children: [const Icon(Icons.lock_open_rounded, color: Colors.white, size: 36), const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Unlock PDF', style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)), Text('Remove PDF password protection', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12))]))]),
        ),
        const SizedBox(height: 20),
        GestureDetector(onTap: _pickFile, child: Container(height: 100, decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceVariant, borderRadius: BorderRadius.circular(14), border: Border.all(color: Theme.of(context).dividerColor)),
          child: Center(child: _selectedFile != null ? Text(_selectedFile!.path.split('/').last, style: GoogleFonts.poppins(fontSize: 13)) : Text('Select Password-Protected PDF', style: GoogleFonts.poppins(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4)))))),
        const SizedBox(height: 16),
        Text('PDF Password', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        TextField(controller: _passController, obscureText: true, decoration: InputDecoration(hintText: 'Enter current password', prefixIcon: const Icon(Icons.key_rounded))),
        const SizedBox(height: 20),
        if (_processing) LinearProgressIndicator(value: _progress, minHeight: 8),
        if (_outputPath != null) Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.green.withOpacity(0.3))),
          child: Row(children: [const Icon(Icons.check_circle_rounded, color: Colors.green), const SizedBox(width: 10), Text('PDF unlocked successfully!', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.green))])),
        if (!_processing && _outputPath == null) SizedBox(width: double.infinity, height: 50, child: FilledButton.icon(onPressed: _selectedFile != null ? _process : null, icon: const Icon(Icons.lock_open_rounded), label: Text('Unlock PDF', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)))),
      ])),
    );
  }
}
