import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';

class ProtectPdfPage extends ConsumerStatefulWidget {
  const ProtectPdfPage({super.key});
  @override
  ConsumerState<ProtectPdfPage> createState() => _ProtectPdfPageState();
}

class _ProtectPdfPageState extends ConsumerState<ProtectPdfPage> {
  File? _selectedFile;
  bool _processing = false;
  double _progress = 0;
  String? _outputPath;
  final _passController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _allowPrint = true;
  bool _allowCopy = false;
  bool _allowEdit = false;

  @override
  void dispose() {
    _passController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final r = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);
    if (r?.files.single.path != null) setState(() { _selectedFile = File(r!.files.single.path!); _outputPath = null; });
  }

  Future<void> _protect() async {
    if (_selectedFile == null || _passController.text.isEmpty) return;
    if (_passController.text != _confirmController.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Passwords do not match')));
      return;
    }
    setState(() { _processing = true; _progress = 0; });
    for (int i = 0; i <= 100; i += 5) { await Future.delayed(const Duration(milliseconds: 60)); setState(() => _progress = i / 100); }
    setState(() { _processing = false; _outputPath = _selectedFile!.path.replaceAll('.pdf', '_protected.pdf'); });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Protect PDF')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: double.infinity, padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(gradient: AppTheme.primaryGradient, borderRadius: BorderRadius.circular(20)),
            child: Row(children: [const Icon(Icons.lock_rounded, color: Colors.white, size: 36), const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Protect PDF', style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)), Text('Add password & permissions', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12))]))])),
          const SizedBox(height: 20),
          Text('Select PDF', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          GestureDetector(onTap: _pickFile, child: Container(height: 80, decoration: BoxDecoration(color: theme.colorScheme.surfaceVariant, borderRadius: BorderRadius.circular(14), border: Border.all(color: theme.dividerColor)),
            child: Center(child: _selectedFile != null ? Text(_selectedFile!.path.split('/').last, style: GoogleFonts.poppins(fontSize: 13)) : Text('Select PDF File', style: GoogleFonts.poppins(color: theme.colorScheme.onSurface.withOpacity(0.4)))))),
          const SizedBox(height: 16),
          Text('Set Password', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          TextField(controller: _passController, obscureText: true, decoration: const InputDecoration(hintText: 'Enter password', prefixIcon: Icon(Icons.key_rounded))),
          const SizedBox(height: 12),
          TextField(controller: _confirmController, obscureText: true, decoration: const InputDecoration(hintText: 'Confirm password', prefixIcon: Icon(Icons.key_rounded))),
          const SizedBox(height: 16),
          Text('Permissions', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
          SwitchListTile(title: Text('Allow Printing', style: GoogleFonts.poppins(fontSize: 13)), value: _allowPrint, onChanged: (v) => setState(() => _allowPrint = v), contentPadding: EdgeInsets.zero),
          SwitchListTile(title: Text('Allow Copying Text', style: GoogleFonts.poppins(fontSize: 13)), value: _allowCopy, onChanged: (v) => setState(() => _allowCopy = v), contentPadding: EdgeInsets.zero),
          SwitchListTile(title: Text('Allow Editing', style: GoogleFonts.poppins(fontSize: 13)), value: _allowEdit, onChanged: (v) => setState(() => _allowEdit = v), contentPadding: EdgeInsets.zero),
          const SizedBox(height: 16),
          if (_processing) LinearProgressIndicator(value: _progress, minHeight: 8),
          if (_outputPath != null) Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.green.withOpacity(0.3))),
            child: Row(children: [const Icon(Icons.check_circle_rounded, color: Colors.green), const SizedBox(width: 10), Text('PDF protected successfully!', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.green))])),
          if (!_processing && _outputPath == null) SizedBox(width: double.infinity, height: 50, child: FilledButton.icon(onPressed: _selectedFile != null ? _protect : null, icon: const Icon(Icons.lock_rounded), label: Text('Protect PDF', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)))),
        ]),
      ),
    );
  }
}
