import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_theme.dart';

class CloudPage extends ConsumerStatefulWidget {
  const CloudPage({super.key});
  @override
  ConsumerState<CloudPage> createState() => _CloudPageState();
}

class _CloudPageState extends ConsumerState<CloudPage> {
  final _providers = [
    _CloudProvider('Google Drive', Icons.add_to_drive_rounded, Color(0xFF4285F4), false),
    _CloudProvider('OneDrive', Icons.cloud_rounded, Color(0xFF0078D4), false),
    _CloudProvider('Dropbox', Icons.cloud_download_rounded, Color(0xFF0061FF), false),
    _CloudProvider('Box', Icons.inventory_2_rounded, Color(0xFF0061D5), false),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Cloud Storage')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Header
          Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(gradient: AppTheme.aiGradient, borderRadius: BorderRadius.circular(20)),
            child: Row(children: [
              const Icon(Icons.cloud_rounded, color: Colors.white, size: 36),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Cloud Backup', style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                Text('Connect your cloud accounts', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12)),
              ])),
            ])).animate().fadeIn(),
          const SizedBox(height: 24),

          Text('Connect a Service', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          ..._providers.asMap().entries.map((e) {
            final p = e.value;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(14), border: Border.all(color: theme.dividerColor)),
              child: Row(children: [
                Container(width: 48, height: 48, decoration: BoxDecoration(color: p.color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                  child: Icon(p.icon, color: p.color, size: 26)),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p.name, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
                  Text(p.connected ? 'Connected' : 'Not connected', style: GoogleFonts.poppins(fontSize: 12, color: p.connected ? Colors.green : theme.colorScheme.onSurface.withOpacity(0.5))),
                ])),
                p.connected
                  ? TextButton(onPressed: () => setState(() => p.connected = false), child: Text('Disconnect', style: GoogleFonts.poppins(color: Colors.red, fontSize: 12)))
                  : FilledButton(onPressed: () => setState(() => p.connected = true), style: FilledButton.styleFrom(backgroundColor: p.color, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8)),
                      child: Text('Connect', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600))),
              ]),
            ).animate().fadeIn(delay: (80 * e.key).ms).slideX(begin: 0.1);
          }),

          const SizedBox(height: 24),
          Text('Auto Backup', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(14), border: Border.all(color: theme.dividerColor)),
            child: Column(children: [
              SwitchListTile(title: Text('Auto Backup', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)), subtitle: Text('Backup files automatically', style: GoogleFonts.poppins(fontSize: 12)), value: false, onChanged: (_) {}, contentPadding: EdgeInsets.zero),
              const Divider(),
              SwitchListTile(title: Text('Wi-Fi Only', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)), subtitle: Text('Only backup on Wi-Fi', style: GoogleFonts.poppins(fontSize: 12)), value: true, onChanged: (_) {}, contentPadding: EdgeInsets.zero),
            ])),
          const SizedBox(height: 80),
        ]),
      ),
    );
  }
}

class _CloudProvider {
  final String name; final IconData icon; final Color color; bool connected;
  _CloudProvider(this.name, this.icon, this.color, this.connected);
}
