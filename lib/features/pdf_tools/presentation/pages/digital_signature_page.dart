import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hand_signature/signature.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_theme.dart';

class DigitalSignaturePage extends ConsumerStatefulWidget {
  const DigitalSignaturePage({super.key});
  @override
  ConsumerState<DigitalSignaturePage> createState() => _DigitalSignaturePageState();
}

class _DigitalSignaturePageState extends ConsumerState<DigitalSignaturePage> {
  final _control = HandSignatureControl(
    threshold: 3.0,
    smoothRatio: 0.65,
    velocityRange: 2.0,
  );
  bool _hasSigned = false;
  bool _saving = false;

  @override
  void dispose() {
    _control.dispose();
    super.dispose();
  }

  Future<void> _saveSignature() async {
    if (!_control.hasActivePath) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please draw your signature first')));
      return;
    }
    setState(() => _saving = true);
    await Future.delayed(const Duration(milliseconds: 800));
    setState(() => _saving = false);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Signature saved! Apply it to any PDF.')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Digital Signature'),
        actions: [
          TextButton(onPressed: () { _control.clear(); setState(() => _hasSigned = false); }, child: const Text('Clear')),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: double.infinity, padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(gradient: AppTheme.primaryGradient, borderRadius: BorderRadius.circular(20)),
            child: Row(children: [const Icon(Icons.draw_rounded, color: Colors.white, size: 36), const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Create Signature', style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)), Text('Draw your signature to apply to PDFs', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12))]))]),
          ).animate().fadeIn(),
          const SizedBox(height: 24),
          Text('Draw Signature', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text('Use your finger or stylus to sign below', style: GoogleFonts.poppins(fontSize: 12, color: theme.colorScheme.onSurface.withOpacity(0.5))),
          const SizedBox(height: 12),
          Container(
            height: 200,
            decoration: BoxDecoration(
              color: theme.brightness == Brightness.dark ? const Color(0xFF1C2128) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: theme.dividerColor, width: 2),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Stack(children: [
                HandSignature(
                  control: _control,
                  color: theme.colorScheme.primary,
                  width: 1.5,
                  maxWidth: 4.0,
                  type: SignatureDrawType.shape,
                  onPointerDown: () => setState(() => _hasSigned = true),
                ),
                if (!_hasSigned) Center(child: Text('Sign here', style: GoogleFonts.poppins(color: theme.colorScheme.onSurface.withOpacity(0.2), fontSize: 16))),
              ]),
            ),
          ).animate().fadeIn(delay: 100.ms),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: OutlinedButton.icon(
              onPressed: () { _control.clear(); setState(() => _hasSigned = false); },
              icon: const Icon(Icons.refresh_rounded, size: 18), label: const Text('Clear'),
            )),
            const SizedBox(width: 12),
            Expanded(child: FilledButton.icon(
              onPressed: _saving ? null : _saveSignature,
              icon: _saving ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.check_rounded, size: 18),
              label: Text(_saving ? 'Saving...' : 'Save Signature', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
            )),
          ]),
          const SizedBox(height: 24),
          Text('Saved Signatures', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Container(height: 80, decoration: BoxDecoration(color: theme.colorScheme.surfaceVariant, borderRadius: BorderRadius.circular(12)),
            child: Center(child: Text('No signatures saved yet', style: GoogleFonts.poppins(fontSize: 13, color: theme.colorScheme.onSurface.withOpacity(0.4))))),
        ]),
      ),
    );
  }
}
