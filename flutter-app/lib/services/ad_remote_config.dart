import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';

/// Per-placement kill switches so each ad type can be turned on from the
/// Firebase console once the install base is big enough, without shipping
/// an app update. Every flag defaults to off, so the app stays ad-free if
/// Firebase isn't configured yet, there's no network, or the console flag
/// was never set.
class AdRemoteConfig {
  AdRemoteConfig._();

  static const _keyBanner = 'show_banner_ads';
  static const _keyInterstitial = 'show_interstitial_ads';
  static const _keyNative = 'show_native_ads';
  static const _keyAppOpen = 'show_app_open_ads';

  /// While true (the default, including when Firebase can't be reached),
  /// every placement uses Google's test ad units, so no real ad can be served
  /// or counted. Set to false in the Firebase console to go live.
  static const _keyUseTestAds = 'use_test_ads';

  // Optional ad unit ID overrides (Android). A value is used only if it looks
  // like a real AdMob unit ID; otherwise the ID compiled into the app is used.
  static const keyAndroidBannerUnit = 'android_banner_unit_id';
  static const keyAndroidInterstitialUnit = 'android_interstitial_unit_id';
  static const keyAndroidToolNativeUnit = 'android_tool_native_unit_id';
  static const keyAndroidSavedNativeUnit = 'android_saved_native_unit_id';
  static const keyAndroidAppOpenUnit = 'android_app_open_unit_id';
  static const _unitKeys = [
    keyAndroidBannerUnit,
    keyAndroidInterstitialUnit,
    keyAndroidToolNativeUnit,
    keyAndroidSavedNativeUnit,
    keyAndroidAppOpenUnit,
  ];
  static final _unitIdPattern = RegExp(r'^ca-app-pub-\d{16}/\d{10}$');
  static final Map<String, String> _unitIds = {};

  /// The remote override for [key], or null to use the compiled-in ID.
  static String? unitIdOverride(String key) => _unitIds[key];

  /// Flips to true once startup has finished loading the flags and the ads
  /// SDK (or given up). Startup runs in the background after the first frame,
  /// so ad widgets that are built earlier wait for this before loading.
  static final ValueNotifier<bool> adsReady = ValueNotifier(false);

  static bool _bannerAds = false;
  static bool _interstitialAds = false;
  static bool _nativeAds = false;
  static bool _appOpenAds = false;
  static bool _useTestAds = true;

  static bool get bannerAdsEnabled => _bannerAds;
  static bool get interstitialAdsEnabled => _interstitialAds;
  static bool get nativeAdsEnabled => _nativeAds;
  static bool get appOpenAdsEnabled => _appOpenAds;
  static bool get useTestAds => _useTestAds;

  /// Fetches the flags once at startup. Any failure (Firebase not set up,
  /// no network, console not configured) is swallowed and simply leaves
  /// every placement at its off-by-default value.
  static Future<void> init() async {
    try {
      final remoteConfig = FirebaseRemoteConfig.instance;
      await remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: const Duration(hours: 1),
        ),
      );
      await remoteConfig.setDefaults(const {
        _keyBanner: false,
        _keyInterstitial: false,
        _keyNative: false,
        _keyAppOpen: false,
        _keyUseTestAds: true,
      });
      await remoteConfig.fetchAndActivate();
      _bannerAds = remoteConfig.getBool(_keyBanner);
      _interstitialAds = remoteConfig.getBool(_keyInterstitial);
      _nativeAds = remoteConfig.getBool(_keyNative);
      _appOpenAds = remoteConfig.getBool(_keyAppOpen);
      _useTestAds = remoteConfig.getBool(_keyUseTestAds);
      for (final key in _unitKeys) {
        final value = remoteConfig.getString(key).trim();
        if (_unitIdPattern.hasMatch(value)) _unitIds[key] = value;
      }
    } catch (_) {
      // Keep the all-off defaults.
    }
  }
}
