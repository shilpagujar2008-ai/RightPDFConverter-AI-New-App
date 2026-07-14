import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../constants/app_constants.dart';
import '../constants/hive_constants.dart';

class SubscriptionService extends ChangeNotifier {
  bool _isPremium = false;
  bool _adsRemoved = false;
  final InAppPurchase _iap = InAppPurchase.instance;

  bool get isPremium => _isPremium;
  bool get adsRemoved => _adsRemoved;
  bool get hasAds => !_adsRemoved && !_isPremium;

  SubscriptionService() {
    _loadFromStorage();
    _iap.purchaseStream.listen(_handlePurchaseUpdates);
  }

  void _loadFromStorage() {
    final box = Hive.box(HiveConstants.subscriptionBox);
    _isPremium = box.get(HiveConstants.isPremiumKey, defaultValue: false);
    _adsRemoved = box.get(HiveConstants.adsRemovedKey, defaultValue: false);
    notifyListeners();
  }

  Future<void> purchasePremium({required bool isYearly}) async {
    final available = await _iap.isAvailable();
    if (!available) return;

    final skuId = isYearly
        ? AppConstants.premiumYearlySkuId
        : AppConstants.premiumMonthlySkuId;

    final response = await _iap.queryProductDetails({skuId});
    if (response.productDetails.isEmpty) return;

    final param = PurchaseParam(productDetails: response.productDetails.first);
    await _iap.buyNonConsumable(purchaseParam: param);
  }

  Future<void> purchaseRemoveAds() async {
    final available = await _iap.isAvailable();
    if (!available) return;

    final response = await _iap.queryProductDetails({AppConstants.removeAdsSku});
    if (response.productDetails.isEmpty) return;

    final param = PurchaseParam(productDetails: response.productDetails.first);
    await _iap.buyNonConsumable(purchaseParam: param);
  }

  Future<void> restorePurchases() async {
    await _iap.restorePurchases();
  }

  void _handlePurchaseUpdates(List<PurchaseDetails> purchases) {
    for (final purchase in purchases) {
      if (purchase.status == PurchaseStatus.purchased ||
          purchase.status == PurchaseStatus.restored) {
        _processPurchase(purchase);
      }
      if (purchase.pendingCompletePurchase) {
        _iap.completePurchase(purchase);
      }
    }
  }

  Future<void> _processPurchase(PurchaseDetails purchase) async {
    final box = Hive.box(HiveConstants.subscriptionBox);
    if (purchase.productID == AppConstants.premiumMonthlySkuId ||
        purchase.productID == AppConstants.premiumYearlySkuId) {
      _isPremium = true;
      await box.put(HiveConstants.isPremiumKey, true);
    } else if (purchase.productID == AppConstants.removeAdsSku) {
      _adsRemoved = true;
      await box.put(HiveConstants.adsRemovedKey, true);
    }
    notifyListeners();
  }

  bool canUseFeature() {
    if (_isPremium) return true;
    final box = Hive.box(HiveConstants.settingsBox);
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final storedDate = box.get(HiveConstants.conversionDateKey, defaultValue: '');
    int count = 0;
    if (storedDate == today) {
      count = box.get(HiveConstants.dailyConversionsKey, defaultValue: 0);
    } else {
      box.put(HiveConstants.conversionDateKey, today);
      box.put(HiveConstants.dailyConversionsKey, 0);
    }
    if (count >= AppConstants.freeConversionsPerDay) return false;
    box.put(HiveConstants.dailyConversionsKey, count + 1);
    return true;
  }
}
