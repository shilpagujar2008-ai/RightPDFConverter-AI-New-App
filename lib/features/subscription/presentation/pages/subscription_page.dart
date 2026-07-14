import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_theme.dart';

class SubscriptionPage extends ConsumerStatefulWidget {
  const SubscriptionPage({super.key});
  @override
  ConsumerState<SubscriptionPage> createState() => _SubscriptionPageState();
}

class _SubscriptionPageState extends ConsumerState<SubscriptionPage> {
  bool _isYearly = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Premium'), backgroundColor: Colors.transparent, elevation: 0),
      extendBodyBehindAppBar: true,
      body: SingleChildScrollView(
        child: Column(children: [
          // Hero gradient
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 100, 24, 40),
            decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
            child: Column(children: [
              Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
                child: const Icon(Icons.workspace_premium_rounded, color: Color(0xFFFFD700), size: 48)).animate().scale(),
              const SizedBox(height: 16),
              Text('RightPDF Premium', style: GoogleFonts.poppins(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800)).animate().fadeIn(delay: 100.ms),
              const SizedBox(height: 8),
              Text('Unlock unlimited AI power', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14)).animate().fadeIn(delay: 200.ms),
            ]),
          ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              // Billing toggle
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: theme.colorScheme.surfaceVariant, borderRadius: BorderRadius.circular(12)),
                child: Row(children: [
                  Expanded(child: GestureDetector(onTap: () => setState(() => _isYearly = false),
                    child: Container(padding: const EdgeInsets.symmetric(vertical: 10), decoration: BoxDecoration(color: !_isYearly ? theme.colorScheme.primary : Colors.transparent, borderRadius: BorderRadius.circular(10)),
                      child: Text('Monthly', textAlign: TextAlign.center, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: !_isYearly ? Colors.white : theme.colorScheme.onSurface.withOpacity(0.6)))))),
                  Expanded(child: GestureDetector(onTap: () => setState(() => _isYearly = true),
                    child: Container(padding: const EdgeInsets.symmetric(vertical: 10), decoration: BoxDecoration(color: _isYearly ? theme.colorScheme.primary : Colors.transparent, borderRadius: BorderRadius.circular(10)),
                      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text('Yearly', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: _isYearly ? Colors.white : theme.colorScheme.onSurface.withOpacity(0.6))),
                        const SizedBox(width: 6),
                        Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(6)),
                          child: Text('SAVE 60%', style: GoogleFonts.poppins(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.white))),
                      ])))),
                ]),
              ),

              const SizedBox(height: 20),

              // Price Card
              Container(
                width: double.infinity, padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(gradient: AppTheme.primaryGradient, borderRadius: BorderRadius.circular(20)),
                child: Column(children: [
                  Text(_isYearly ? '\$2.99' : '\$7.99', style: GoogleFonts.poppins(color: Colors.white, fontSize: 44, fontWeight: FontWeight.w900)),
                  Text(_isYearly ? 'per month · billed annually (\$35.88/yr)' : 'per month', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12)),
                  const SizedBox(height: 16),
                  SizedBox(width: double.infinity, height: 52, child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppTheme.primaryBlue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                    child: Text('Start Free 7-Day Trial', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700)),
                  )),
                  const SizedBox(height: 8),
                  Text('Cancel anytime · No commitment', style: GoogleFonts.poppins(color: Colors.white60, fontSize: 11)),
                ]),
              ).animate().fadeIn(delay: 200.ms),

              const SizedBox(height: 24),

              // Features
              Text('Everything Included', style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w700)),
              const SizedBox(height: 14),

              ...[
                ('Unlimited PDF conversions', Icons.swap_horiz_rounded),
                ('All 26 AI features', Icons.auto_awesome_rounded),
                ('Files up to 500 MB', Icons.folder_rounded),
                ('No ads', Icons.block_rounded),
                ('Priority processing', Icons.flash_on_rounded),
                ('Cloud backup (Google Drive, Dropbox, OneDrive)', Icons.cloud_rounded),
                ('Advanced OCR & Document Scanner', Icons.document_scanner_rounded),
                ('Offline mode', Icons.wifi_off_rounded),
                ('Priority support', Icons.support_agent_rounded),
              ].asMap().entries.map((e) => _FeatureRow(icon: e.value.$2, text: e.value.$1)
                  .animate().fadeIn(delay: (60 * e.key).ms).slideX(begin: 0.1)),

              const SizedBox(height: 24),

              // Remove Ads only
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: theme.cardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: theme.dividerColor)),
                child: Row(children: [
                  const Icon(Icons.block_rounded, color: Colors.orange, size: 28),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Remove Ads Only', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
                    Text('\$1.99 one-time purchase', style: GoogleFonts.poppins(fontSize: 12, color: theme.colorScheme.onSurface.withOpacity(0.5))),
                  ])),
                  FilledButton(onPressed: () {}, style: FilledButton.styleFrom(backgroundColor: Colors.orange),
                    child: Text('Buy', style: GoogleFonts.poppins(fontWeight: FontWeight.w600))),
                ]),
              ),

              const SizedBox(height: 16),
              TextButton(onPressed: () {}, child: Text('Restore Purchases', style: GoogleFonts.poppins(fontSize: 13))),
              Text('Subscription auto-renews. Cancel anytime in Play Store.', textAlign: TextAlign.center, style: GoogleFonts.poppins(fontSize: 10, color: theme.colorScheme.onSurface.withOpacity(0.4))),
              const SizedBox(height: 40),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon; final String text;
  const _FeatureRow({required this.icon, required this.text});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(children: [
      Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), shape: BoxShape.circle),
        child: Icon(Icons.check_rounded, color: Colors.green, size: 14)),
      const SizedBox(width: 12),
      Expanded(child: Text(text, style: GoogleFonts.poppins(fontSize: 13))),
    ]),
  );
}
