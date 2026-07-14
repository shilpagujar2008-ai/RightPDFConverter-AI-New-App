import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/home/presentation/pages/home_page.dart';
import '../../features/pdf_tools/presentation/pages/pdf_tools_page.dart';
import '../../features/pdf_tools/presentation/pages/pdf_to_word_page.dart';
import '../../features/pdf_tools/presentation/pages/word_to_pdf_page.dart';
import '../../features/pdf_tools/presentation/pages/pdf_to_jpg_page.dart';
import '../../features/pdf_tools/presentation/pages/jpg_to_pdf_page.dart';
import '../../features/pdf_tools/presentation/pages/merge_pdf_page.dart';
import '../../features/pdf_tools/presentation/pages/split_pdf_page.dart';
import '../../features/pdf_tools/presentation/pages/compress_pdf_page.dart';
import '../../features/pdf_tools/presentation/pages/rotate_pdf_page.dart';
import '../../features/pdf_tools/presentation/pages/delete_pages_page.dart';
import '../../features/pdf_tools/presentation/pages/rearrange_pages_page.dart';
import '../../features/pdf_tools/presentation/pages/watermark_pdf_page.dart';
import '../../features/pdf_tools/presentation/pages/unlock_pdf_page.dart';
import '../../features/pdf_tools/presentation/pages/protect_pdf_page.dart';
import '../../features/pdf_tools/presentation/pages/digital_signature_page.dart';
import '../../features/ai_features/presentation/pages/ai_hub_page.dart';
import '../../features/ai_features/presentation/pages/ai_chat_page.dart';
import '../../features/ai_features/presentation/pages/ai_summary_page.dart';
import '../../features/ai_features/presentation/pages/ai_translation_page.dart';
import '../../features/ai_features/presentation/pages/ai_ocr_page.dart';
import '../../features/ai_features/presentation/pages/ai_resume_builder_page.dart';
import '../../features/ai_features/presentation/pages/ai_contract_analyzer_page.dart';
import '../../features/ai_features/presentation/pages/ai_scan_page.dart';
import '../../features/file_manager/presentation/pages/file_manager_page.dart';
import '../../features/cloud/presentation/pages/cloud_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/subscription/presentation/pages/subscription_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/settings/presentation/pages/privacy_policy_page.dart';
import '../../features/settings/presentation/pages/terms_page.dart';
import '../widgets/main_shell.dart';

part 'app_router.g.dart';

@riverpod
GoRouter router(RouterRef ref) {
  return GoRouter(
    initialLocation: '/home',
    debugLogDiagnostics: false,
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingPage(),
      ),
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomePage(),
          ),
          GoRoute(
            path: '/tools',
            builder: (context, state) => const PdfToolsPage(),
          ),
          GoRoute(
            path: '/ai',
            builder: (context, state) => const AiHubPage(),
          ),
          GoRoute(
            path: '/files',
            builder: (context, state) => const FileManagerPage(),
          ),
          GoRoute(
            path: '/cloud',
            builder: (context, state) => const CloudPage(),
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsPage(),
          ),
        ],
      ),
      // PDF Tools routes
      GoRoute(path: '/tools/pdf-to-word', builder: (c, s) => const PdfToWordPage()),
      GoRoute(path: '/tools/word-to-pdf', builder: (c, s) => const WordToPdfPage()),
      GoRoute(path: '/tools/pdf-to-jpg', builder: (c, s) => const PdfToJpgPage()),
      GoRoute(path: '/tools/jpg-to-pdf', builder: (c, s) => const JpgToPdfPage()),
      GoRoute(path: '/tools/merge-pdf', builder: (c, s) => const MergePdfPage()),
      GoRoute(path: '/tools/split-pdf', builder: (c, s) => const SplitPdfPage()),
      GoRoute(path: '/tools/compress-pdf', builder: (c, s) => const CompressPdfPage()),
      GoRoute(path: '/tools/rotate-pdf', builder: (c, s) => const RotatePdfPage()),
      GoRoute(path: '/tools/delete-pages', builder: (c, s) => const DeletePagesPage()),
      GoRoute(path: '/tools/rearrange-pages', builder: (c, s) => const RearrangePagesPage()),
      GoRoute(path: '/tools/watermark', builder: (c, s) => const WatermarkPdfPage()),
      GoRoute(path: '/tools/unlock-pdf', builder: (c, s) => const UnlockPdfPage()),
      GoRoute(path: '/tools/protect-pdf', builder: (c, s) => const ProtectPdfPage()),
      GoRoute(path: '/tools/signature', builder: (c, s) => const DigitalSignaturePage()),
      // AI routes
      GoRoute(path: '/ai/chat', builder: (c, s) => const AiChatPage()),
      GoRoute(path: '/ai/summary', builder: (c, s) => const AiSummaryPage()),
      GoRoute(path: '/ai/translate', builder: (c, s) => const AiTranslationPage()),
      GoRoute(path: '/ai/ocr', builder: (c, s) => const AiOcrPage()),
      GoRoute(path: '/ai/resume', builder: (c, s) => const AiResumeBuilderPage()),
      GoRoute(path: '/ai/contract', builder: (c, s) => const AiContractAnalyzerPage()),
      GoRoute(path: '/ai/scan', builder: (c, s) => const AiScanPage()),
      // Info
      GoRoute(path: '/subscription', builder: (c, s) => const SubscriptionPage()),
      GoRoute(path: '/privacy-policy', builder: (c, s) => const PrivacyPolicyPage()),
      GoRoute(path: '/terms', builder: (c, s) => const TermsPage()),
    ],
  );
}
