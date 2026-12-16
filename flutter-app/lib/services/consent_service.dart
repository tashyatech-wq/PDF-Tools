import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Google UMP consent. Shows the EEA/UK/CH consent form when Google's
/// consent rules require one (configure the message in AdMob > Privacy &
/// messaging). Returns whether ads may be requested.
class ConsentService {
  const ConsentService._();

  static Future<bool> gather() async {
    final done = Completer<void>();
    void finish() {
      if (!done.isCompleted) done.complete();
    }

    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () => ConsentForm.loadAndShowConsentFormIfRequired((_) => finish()),
      (_) => finish(),
    );
    await done.future;
    return ConsentInformation.instance.canRequestAds();
  }
}

/// True when Google requires a "Privacy options" entry point for this user.
Future<bool> privacyOptionsRequired() async =>
    await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() ==
    PrivacyOptionsRequirementStatus.required;

Future<void> showPrivacyOptions() =>
    ConsentForm.showPrivacyOptionsForm((_) {});
