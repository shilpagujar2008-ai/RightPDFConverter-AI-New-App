import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_theme.dart';

class AiScanPage extends ConsumerStatefulWidget {
  const AiScanPage({super.key});
  @override
  ConsumerState<AiScanPage> createState() => _AiScanPageState();
}

class _AiScanPageState extends ConsumerState<AiScanPage> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Document Scanner')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(padding: const EdgeInsets.all(28), decoration: BoxDecoration(gradient: AppTheme.accentGradient, shape: BoxShape.circle),
              child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 60)).animate().scale(),
            const SizedBox(height: 24),
            Text('Smart Document Scanner', style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text('Scan physical documents with your camera. AI automatically detects edges, corrects perspective, and enhances quality.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(fontSize: 13, color: theme.colorScheme.onSurface.withOpacity(0.6), height: 1.6)),
            const SizedBox(height: 32),
            SizedBox(width: double.infinity, height: 52, child: FilledButton.icon(
              onPressed: () async {
                // Integrates with cunning_document_scanner
                // final scannedImages = await CunningDocumentScanner.getPictures(noOfPages: 10, isGalleryImportAllowed: true);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Opening camera scanner...')));
              },
              icon: const Icon(Icons.camera_alt_rounded), label: Text('Open Scanner', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)))),
            const SizedBox(height: 12),
            OutlinedButton.icon(onPressed: () {}, icon: const Icon(Icons.image_outlined), label: const Text('Import from Gallery')),
            const SizedBox(height: 40),
            Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: theme.colorScheme.surfaceVariant, borderRadius: BorderRadius.circular(16)),
              child: Column(children: [
                _Feature(icon: Icons.auto_fix_high_rounded, text: 'Auto edge detection & perspective correction'),
                _Feature(icon: Icons.brightness_6_rounded, text: 'Smart brightness & contrast enhancement'),
                _Feature(icon: Icons.picture_as_pdf_rounded, text: 'Save as PDF or high-quality JPG'),
                _Feature(icon: Icons.text_snippet_rounded, text: 'Run OCR on scanned documents'),
              ])),
          ]),
        ),
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  final IconData icon; final String text;
  const _Feature({required this.icon, required this.text});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(children: [Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary), const SizedBox(width: 10), Expanded(child: Text(text, style: GoogleFonts.poppins(fontSize: 12)))]),
  );
}
