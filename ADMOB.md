# AdMob — test IDs and how to swap

v1 ships **Google’s official test IDs**. Ads are a **banner on the session-end screen only**. Non-personalized (`npa=1`). Max content rating PG. No interstitial.

## Current (test)

| Slot | Value |
|---|---|
| Android app ID | `ca-app-pub-3940256099942544~3347511713` |
| Banner unit | `ca-app-pub-3940256099942544/6300978111` |

Sources:

- `android/app/src/main/AndroidManifest.xml` → `com.google.android.gms.ads.APPLICATION_ID`
- `lib/ad_config.dart` → `androidAppId` / `androidBannerId`

## Swap to the founder’s AdMob account

1. Create an AdMob app. Declare it **not listed** on a supported store (sideload).
2. Audience: 16–17 and 18+, not children under 13. Family-friendly G/PG.
3. Create one **Banner** ad unit.
4. Put the **app ID** in the Android manifest meta-data.
5. Put the **banner unit ID** in `lib/ad_config.dart`.
6. Keep `nonPersonalized = true` until legal review.
7. Rebuild the APK and publish a new GitHub Release.

If AdMob fill is empty (offline, policy, or test device), the session still ends normally — the banner is optional.

Sideload + AdMob is allowed to *try*; Google may limit the account. The app stays free without ads.
