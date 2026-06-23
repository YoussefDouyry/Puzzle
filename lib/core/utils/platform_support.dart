import 'package:flutter/foundation.dart';

/// AdMob is only supported on Android and iOS.
bool get supportsMobileAds {
  if (kIsWeb) return false;
  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
    case TargetPlatform.iOS:
      return true;
    default:
      return false;
  }
}
