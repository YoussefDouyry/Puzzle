class AdUnitIds {
  AdUnitIds._();

  static const String androidBannerTest =
      'ca-app-pub-3940256099942544/6300978111';
  static const String androidInterstitialTest =
      'ca-app-pub-3940256099942544/1033173712';
  static const String androidRewardedTest =
      'ca-app-pub-3940256099942544/5224354917';

  // TODO: Replace with real AdMob IDs before production.
  static const String androidBannerProd = '';
  static const String androidInterstitialProd = '';
  static const String androidRewardedProd = '';

  static const bool useTestAds = true;

  static String get bannerId =>
      useTestAds ? androidBannerTest : androidBannerProd;

  static String get interstitialId =>
      useTestAds ? androidInterstitialTest : androidInterstitialProd;

  static String get rewardedId =>
      useTestAds ? androidRewardedTest : androidRewardedProd;
}
