import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'firebase_options.dart';
import 'home_shell.dart';
import 'services/ad_mob_config.dart';
import 'services/ad_remote_config.dart';
import 'services/app_open_ad_service.dart';
import 'services/consent_service.dart';
import 'services/interstitial_ad_service.dart';
import 'theme.dart';
import 'widgets/force_update_gate.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]),
  );
  // Show the first frame right away. Firebase, Remote Config and the ads SDK
  // can take seconds (network), so they start in the background instead of
  // blocking the splash screen.
  runApp(const PdfToolkitApp());
  unawaited(_initServices());
}

Future<void> _initServices() async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await AdRemoteConfig.init();
  } catch (_) {
    // Firebase unreachable (no network, misconfigured project) -- every ad
    // placement stays off via AdRemoteConfig's defaults.
  }
  try {
    if (AdMobConfig.isSupportedPlatform) {
      if (!await ConsentService.gather()) return;
      await MobileAds.instance.initialize();
      AppOpenAdService.instance.start();
      InterstitialAdService.instance.load();
    }
  } catch (_) {
    // Ads are optional; never let them affect the app.
  } finally {
    // Ad widgets built before this point wait for it, then load.
    AdRemoteConfig.adsReady.value = true;
  }
}

class PdfToolkitApp extends StatelessWidget {
  const PdfToolkitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PDF Toolkit',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(brightness: Brightness.light),
      darkTheme: buildAppTheme(brightness: Brightness.dark),
      themeMode: ThemeMode.system,
      home: const ForceUpdateGate(child: HomeShell()),
    );
  }
}
