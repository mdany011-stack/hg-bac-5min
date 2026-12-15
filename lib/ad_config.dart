/// AdMob IDs — v1 ships **Google test IDs**.
///
/// How to swap for production (founder AdMob account):
/// 1. Create an Android app in AdMob (declare it **not listed** on a store).
/// 2. Create a **Banner** unit (not interstitial).
/// 3. Replace [androidAppId] in `android/app/src/main/AndroidManifest.xml`
///    (`com.google.android.gms.ads.APPLICATION_ID`).
/// 4. Replace [androidBannerId] below.
/// 5. Keep ads **non-personalized** ([nonPersonalized] = true) unless legal
///    review says otherwise. Audience is 16–17 / 18+, family-friendly G/PG.
/// 6. Banner shows **only on the session-end screen**, never during recall.
///
/// Test IDs (Google): https://developers.google.com/admob/android/test-ads
class AdConfig {
  AdConfig._();

  static const bool adsEnabled = true;
  static const bool nonPersonalized = true;

  /// Test application ID.
  static const String androidAppId = 'ca-app-pub-3940256099942544~3347511713';

  /// Test banner unit.
  static const String androidBannerId = 'ca-app-pub-3940256099942544/6300978111';
}
