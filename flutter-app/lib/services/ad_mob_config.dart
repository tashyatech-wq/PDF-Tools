import 'package:flutter/foundation.dart';

import 'ad_remote_config.dart';

class AdMobConfig {
  const AdMobConfig._();

  static const androidAppId = 'ca-app-pub-2679914640959698~7190404810';

  static const _androidProductionBannerAdUnitId =
      'ca-app-pub-2679914640959698/1597673491';
  static const _androidTestBannerAdUnitId =
      'ca-app-pub-3940256099942544/6300978111';
  static const _androidProductionInterstitialAdUnitId =
      'ca-app-pub-2679914640959698/1175660808';
  static const _androidTestInterstitialAdUnitId =
      'ca-app-pub-3940256099942544/1033173712';
  static const _androidProductionToolNativeAdUnitId =
      'ca-app-pub-2679914640959698/9792517420';
  static const _androidProductionSavedFilesNativeAdUnitId =
      'ca-app-pub-2679914640959698/5344191864';
  static const _androidTestNativeAdUnitId =
      'ca-app-pub-3940256099942544/2247696110';
  static const _androidProductionAppOpenAdUnitId =
      'ca-app-pub-2679914640959698/3822005444';
  static const _androidTestAppOpenAdUnitId =
      'ca-app-pub-3940256099942544/9257395921';

  /// Remote Config override if set and valid, else the compiled-in ID.
  static String _remoteOr(String key, String fallback) =>
      AdRemoteConfig.unitIdOverride(key) ?? fallback;

  /// Real ad units only in release builds AND once Remote Config's
  /// `use_test_ads` has been switched off; otherwise Google's test units.
  static bool get _useProduction => kReleaseMode && !AdRemoteConfig.useTestAds;

  static bool get isSupportedPlatform {
    if (kIsWeb) return false;
    // Android only for now. Add iOS app/unit IDs here and re-enable iOS
    // when the iOS app is created in AdMob.
    return defaultTargetPlatform == TargetPlatform.android;
  }

  static String? get bannerAdUnitId {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return _useProduction
          ? _remoteOr(
              AdRemoteConfig.keyAndroidBannerUnit,
              _androidProductionBannerAdUnitId,
            )
          : _androidTestBannerAdUnitId;
    }
    return null;
  }

  static String? get interstitialAdUnitId {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return _useProduction
          ? _remoteOr(
              AdRemoteConfig.keyAndroidInterstitialUnit,
              _androidProductionInterstitialAdUnitId,
            )
          : _androidTestInterstitialAdUnitId;
    }
    return null;
  }

  static String? get toolNativeAdUnitId {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return _useProduction
          ? _remoteOr(
              AdRemoteConfig.keyAndroidToolNativeUnit,
              _androidProductionToolNativeAdUnitId,
            )
          : _androidTestNativeAdUnitId;
    }
    return null;
  }

  static String? get savedFilesNativeAdUnitId {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return _useProduction
          ? _remoteOr(
              AdRemoteConfig.keyAndroidSavedNativeUnit,
              _androidProductionSavedFilesNativeAdUnitId,
            )
          : _androidTestNativeAdUnitId;
    }
    return null;
  }

  static String? get appOpenAdUnitId {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return _useProduction
          ? _remoteOr(
              AdRemoteConfig.keyAndroidAppOpenUnit,
              _androidProductionAppOpenAdUnitId,
            )
          : _androidTestAppOpenAdUnitId;
    }
    return null;
  }
}
