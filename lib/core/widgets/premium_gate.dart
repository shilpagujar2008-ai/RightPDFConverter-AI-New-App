import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/subscription_provider.dart';
import '../theme/app_theme.dart';

/// Wraps any feature that requires premium. Shows upgrade prompt if not premium.
class PremiumGate extends ConsumerWidget {
  final Widget child;
  final String featureName;

  const PremiumGate({super.key, required this.child, required this.featureName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPremium = ref.watch(isPremiumProvider);
    if (isPremium) return child;
    return _PremiumPrompt(featureName: featureName);
  }
}

class _PremiumPrompt extends StatelessWidget {
  final String featureName;
  const _PremiumPrompt({required this.featureName});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(padding: const EdgeInsets.all(20), decoration: const BoxDecoration(gradient: AppTheme.primaryGradient, shape: BoxShape.circle),
            child: const Icon(Icons.workspace_premium_rounded, color: Color(0xFFFFD700), size: 44)),
          const SizedBox(height: 20),
          Text('Premium Feature', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('$featureName requires a Premium subscription.', textAlign: TextAlign.center, style: GoogleFonts.poppins(fontSize: 14, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6))),
          const SizedBox(height: 24),
          SizedBox(width: double.infinity, height: 50, child: FilledButton(
            onPressed: () => context.go('/subscription'),
            child: Text('Upgrade to Premium', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700)),
          )),
          const SizedBox(height: 12),
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Maybe Later')),
        ]),
      ),
    );
  }
}
