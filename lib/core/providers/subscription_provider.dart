import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/subscription_service.dart';

final subscriptionServiceProvider = ChangeNotifierProvider<SubscriptionService>((ref) {
  return SubscriptionService();
});

final isPremiumProvider = Provider<bool>((ref) {
  return ref.watch(subscriptionServiceProvider).isPremium;
});

final hasAdsProvider = Provider<bool>((ref) {
  return ref.watch(subscriptionServiceProvider).hasAds;
});
