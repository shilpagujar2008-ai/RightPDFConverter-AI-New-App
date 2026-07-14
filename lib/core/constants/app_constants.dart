class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'RightPDF AI Converter';
  static const String appVersion = '1.0.0';
  static const String packageName = 'com.rightpdf.converter';
  static const String privacyPolicyUrl = 'https://rightpdf.app/privacy';
  static const String termsUrl = 'https://rightpdf.app/terms';
  static const String supportEmail = 'support@rightpdf.app';

  // AdMob IDs (replace with real IDs before publishing)
  static const String admobAppId = 'ca-app-pub-XXXXXXXXXXXXXXXX~XXXXXXXXXX';
  static const String bannerAdUnitId = 'ca-app-pub-3940256099942544/6300978111'; // Test
  static const String interstitialAdUnitId = 'ca-app-pub-3940256099942544/1033173712'; // Test
  static const String rewardedAdUnitId = 'ca-app-pub-3940256099942544/5224354917'; // Test

  // AI API Keys (set via secure storage / remote config)
  static const String geminiApiKeyName = 'GEMINI_API_KEY';
  static const String openAiApiKeyName = 'OPENAI_API_KEY';

  // Subscription SKUs
  static const String premiumMonthlySkuId = 'rightpdf_premium_monthly';
  static const String premiumYearlySkuId = 'rightpdf_premium_yearly';
  static const String removeAdsSku = 'rightpdf_remove_ads';

  // Limits (free tier)
  static const int freeConversionsPerDay = 3;
  static const int freeAiQueriesPerDay = 5;
  static const int maxFileSizeMbFree = 10;
  static const int maxFileSizeMbPremium = 500;

  // File types
  static const List<String> pdfExtensions = ['pdf'];
  static const List<String> imageExtensions = ['jpg', 'jpeg', 'png', 'webp', 'bmp', 'tiff'];
  static const List<String> wordExtensions = ['doc', 'docx'];
  static const List<String> allSupportedExtensions = ['pdf', 'jpg', 'jpeg', 'png', 'doc', 'docx', 'txt'];

  // Animation durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 350);
  static const Duration longAnimation = Duration(milliseconds: 600);

  // Cloud storage
  static const String googleDriveScope = 'https://www.googleapis.com/auth/drive.file';
  static const String oneDriveScope = 'Files.ReadWrite';
  static const String dropboxScope = 'files.content.write files.content.read';
}
