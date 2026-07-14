import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:hive/hive.dart';
import '../constants/app_constants.dart';
import '../constants/hive_constants.dart';

class AdService {
  static AdService? _instance;
  static AdService get instance => _instance ??= AdService._();
  AdService._();

  InterstitialAd? _interstitialAd;
  RewardedAd? _rewardedAd;

  bool get _adsEnabled {
    final box = Hive.box(HiveConstants.settingsBox);
    return !(box.get(HiveConstants.adsRemovedKey, defaultValue: false) as bool) &&
           !(box.get(HiveConstants.isPremiumKey, defaultValue: false) as bool);
  }

  Future<void> loadInterstitialAd() async {
    if (!_adsEnabled) return;
    await InterstitialAd.load(
      adUnitId: AppConstants.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) { ad.dispose(); _interstitialAd = null; },
            onAdFailedToShowFullScreenContent: (ad, _) { ad.dispose(); _interstitialAd = null; },
          );
        },
        onAdFailedToLoad: (error) => _interstitialAd = null,
      ),
    );
  }

  Future<void> showInterstitialAd() async {
    if (!_adsEnabled || _interstitialAd == null) return;
    await _interstitialAd!.show();
  }

  Future<void> loadRewardedAd() async {
    if (!_adsEnabled) return;
    await RewardedAd.load(
      adUnitId: AppConstants.rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) => _rewardedAd = ad,
        onAdFailedToLoad: (_) => _rewardedAd = null,
      ),
    );
  }

  Future<void> showRewardedAd({required Function(RewardItem reward) onRewarded}) async {
    if (!_adsEnabled || _rewardedAd == null) return;
    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) { ad.dispose(); _rewardedAd = null; },
      onAdFailedToShowFullScreenContent: (ad, _) { ad.dispose(); _rewardedAd = null; },
    );
    await _rewardedAd!.show(onUserEarnedReward: (_, reward) => onRewarded(reward));
  }
}
