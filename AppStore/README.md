# Shipping PetSitter to the App Store

## Already done in the project

| Requirement | Where |
|---|---|
| App icon (light, dark and tinted variants, 1024 px, opaque) | `PetSitter/Assets.xcassets/AppIcon.appiconset`, regenerate with `swift Tools/make_icon.swift PetSitter/Assets.xcassets/AppIcon.appiconset` |
| Accent color and launch screen color (light and dark) | `AccentColor`, `LaunchBackground` in the asset catalog; `Config/PetSitter-Info.plist` |
| Privacy manifest (no tracking, no data collected) | `PetSitter/PrivacyInfo.xcprivacy` |
| Export compliance (`ITSAppUsesNonExemptEncryption = NO`) | target build settings |
| Permission messages for the camera and Face ID | target build settings |
| App category (Lifestyle) | target build settings |
| Deployment target lowered to iOS 26.0 (was 27.2) | project build settings |
| iPhone portrait-only; iPad all orientations with a readable-width layout | target build settings and views |
| Data safety: older saved data loads after future updates; unreadable files are moved to `Recovery/` instead of being overwritten | `Models.swift` (bottom), `PetStore.read` |
| Memory-safe image cache | `PhotoStore` |
| VoiceOver labels on the key custom controls | pet cards, Today rows, share options |
| Unit tests (11) for data compatibility, schedule, exports and French | `PetSitterTests/PetSitterTests.swift` |
| French localization: app, exported PDF/image/text, permission prompts | `PetSitter/Localizable.xcstrings`, `PetSitter/InfoPlist.xcstrings` |
| Screenshots for iPhone 6.9" and iPad 13" | `AppStore/Screenshots/` |
| Listing copy, keywords, review notes, privacy answers (English and French) | `AppStore/Listing.md` |
| French screenshots | `AppStore/Screenshots/fr/` |
| Privacy policy and support pages in English and French, live on GitHub Pages | `AppStore/privacy-policy.html`, `AppStore/support.html`, `AppStore/fr/` |
| Support requests through GitHub Issues (no email address needed) | `.github/ISSUE_TEMPLATE/` |

## What only you can do

1. **Apple Developer Program**: the membership ($99/year) must be active for team `GHPTN49PB4`.
2. **Watch for support requests.** Users reach you through GitHub Issues on this repo; GitHub notifies you by email when one is opened. The App Review contact in App Store Connect still needs an email, but only Apple sees it.
3. **Create the app record.** In App Store Connect → Apps → "+" → New App: platform iOS, name, primary language English, bundle ID `com.lato.PetSitter`, SKU `PETSITTER-IOS-001`.
4. **Test on a real iPhone.** The simulator can't test the camera or Face ID. Try "Take Photo", the Face ID lock, and Export backup / Restore from backup.
5. **Archive and upload.** In Xcode, select the scheme destination "Any iOS Device (arm64)", then Product → Archive. In the Organizer, choose Distribute App → App Store Connect → Upload.
6. **TestFlight (recommended).** Install the build on your phone through TestFlight before submitting.
7. **Fill in the listing.** Copy everything from `Listing.md`, upload the screenshots, answer App Privacy with "Data Not Collected", set the age rating (all "None" → 4+), and add the review notes.
8. **Submit for review.**

## Retaking screenshots

Release builds contain no sample pets. Debug builds accept two launch arguments for screenshots (both compiled out of Release builds):

- `-demo` seeds the sample pets, an owner profile, a sitting session and a few completed tasks (only when the app is empty).
- `-tab pets|today|sessions|settings` opens that tab.

```bash
xcrun simctl status_bar booted override --time 9:41 --batteryState charged --batteryLevel 100 --wifiBars 3 --cellularBars 4
xcrun simctl launch booted com.lato.PetSitter -demo -tab pets
xcrun simctl io booted screenshot shot.png
```

For French, add `-AppleLanguages "(fr)" -AppleLocale fr_CA` to the launch command, on a fresh install so the sample pets are created in French.

Use the **iPhone 18 Pro Max** simulator for 6.9" (1320 × 2868) and **iPad Pro 13-inch** for 13" (2064 × 2752). Convert to JPEG before uploading, because App Store Connect can reject PNGs with an alpha channel: `sips -s format jpeg shot.png --out shot.jpg`.

## Adding or changing text

All user-facing text goes through the String Catalog. Xcode adds new strings to `PetSitter/Localizable.xcstrings` when you build. Then add the French version, either in Xcode's catalog editor or in `Tools/translations_fr.py`, and run:

```bash
python3 Tools/translations_fr.py PetSitter/Localizable.xcstrings
```

The script lists any string that is still missing a French translation.

To check the app in French without changing the simulator's language, launch it with `-AppleLanguages "(fr)" -AppleLocale fr_CA`. In Xcode: Product → Scheme → Edit Scheme → Run → Options → App Language → French.

## Ideas for version 1.1

- Choose the language of the exported documents separately from the app's language
- Care reminders with local notifications
- Real photos in the App Store screenshots
