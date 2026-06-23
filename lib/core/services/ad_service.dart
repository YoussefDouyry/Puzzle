import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../constants/ad_unit_ids.dart';
import '../utils/platform_support.dart';
import 'storage_service.dart';

class AdService extends ChangeNotifier {
  AdService(this._storage);

  final StorageService _storage;

  static const int interstitialEveryNLevels = 3;
  static const int minInterstitialIntervalSeconds = 90;

  bool _initialized = false;
  InterstitialAd? _interstitialAd;
  RewardedAd? _rewardedAd;
  bool _isInterstitialLoading = false;
  bool _isRewardedLoading = false;

  bool get isInitialized => _initialized;

  Future<void> initialize() async {
    if (_initialized) return;
    if (!supportsMobileAds) {
      _initialized = true;
      return;
    }
    try {
      await MobileAds.instance.initialize();
      _initialized = true;
      _loadInterstitial();
      _loadRewarded();
    } catch (e) {
      debugPrint('AdMob init failed: $e');
    }
  }

  BannerAd? createBannerAd({required void Function(Ad ad) onAdLoaded}) {
    if (!supportsMobileAds) return null;
    final banner = BannerAd(
      adUnitId: AdUnitIds.bannerId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: onAdLoaded,
        onAdFailedToLoad: (ad, error) {
          debugPrint('Banner failed: $error');
          ad.dispose();
        },
      ),
    );
    banner.load();
    return banner;
  }

  void _loadInterstitial() {
    if (!supportsMobileAds) return;
    if (_isInterstitialLoading || _interstitialAd != null) return;
    _isInterstitialLoading = true;
    InterstitialAd.load(
      adUnitId: AdUnitIds.interstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isInterstitialLoading = false;
        },
        onAdFailedToLoad: (error) {
          debugPrint('Interstitial failed: $error');
          _isInterstitialLoading = false;
        },
      ),
    );
  }

  void _loadRewarded() {
    if (!supportsMobileAds) return;
    if (_isRewardedLoading || _rewardedAd != null) return;
    _isRewardedLoading = true;
    RewardedAd.load(
      adUnitId: AdUnitIds.rewardedId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _isRewardedLoading = false;
        },
        onAdFailedToLoad: (error) {
          debugPrint('Rewarded failed: $error');
          _isRewardedLoading = false;
        },
      ),
    );
  }

  Future<bool> maybeShowInterstitialAfterLevelComplete() async {
    if (!supportsMobileAds) return false;
    if (_storage.levelsCompletedSinceAd < interstitialEveryNLevels) {
      return false;
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    final last = _storage.lastInterstitialTime;
    if (last > 0 &&
        (now - last) < minInterstitialIntervalSeconds * 1000) {
      return false;
    }

    final shown = await _showInterstitial();
    if (shown) {
      await _storage.resetLevelsCompletedSinceAd();
      await _storage.setLastInterstitialTime(now);
    }
    return shown;
  }

  Future<bool> _showInterstitial() async {
    final ad = _interstitialAd;
    if (ad == null) {
      _loadInterstitial();
      return false;
    }

    final completer = Completer<bool>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _interstitialAd = null;
        _loadInterstitial();
        if (!completer.isCompleted) completer.complete(true);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _interstitialAd = null;
        _loadInterstitial();
        if (!completer.isCompleted) completer.complete(false);
      },
    );
    ad.show();
    return completer.future.timeout(
      const Duration(seconds: 30),
      onTimeout: () => false,
    );
  }

  Future<bool> showRewardedAd({required VoidCallback onReward}) async {
    if (!supportsMobileAds) return false;
    final ad = _rewardedAd;
    if (ad == null) {
      _loadRewarded();
      return false;
    }

    final completer = Completer<bool>();
    var rewarded = false;

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _rewardedAd = null;
        _loadRewarded();
        if (!completer.isCompleted) completer.complete(rewarded);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _rewardedAd = null;
        _loadRewarded();
        if (!completer.isCompleted) completer.complete(false);
      },
    );

    ad.show(
      onUserEarnedReward: (ad, reward) {
        rewarded = true;
        onReward();
      },
    );

    return completer.future.timeout(
      const Duration(seconds: 60),
      onTimeout: () => false,
    );
  }

  @override
  void dispose() {
    _interstitialAd?.dispose();
    _rewardedAd?.dispose();
    super.dispose();
  }
}
