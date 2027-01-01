# ISI DNS for iOS

Native SwiftUI app that installs a system wide DNS over HTTPS configuration on iPhone. After you turn it on, Mail, Messages, Safari, and other apps use the filtering resolver you chose, on Wi-Fi and cellular.

This folder is independent of the Chrome and Edge extension. Minimum iOS 16.

Default resolver: Quad9 (`https://dns.quad9.net/dns-query`). Family mode uses AdGuard Family. Cloudflare is not the default.

## Signing and App Store Connect

These values are already set in the project:

- Team ID: `VYBUGG5A9M` (individual team Jesus Pena Garcia)
- Signing: Automatic
- Version: `1.0`
- Build: `12`
- App bundle ID: `com.p3n4.isidns` (Network Extensions, App Groups)
- Share Extension bundle ID: `com.p3n4.isidns.share` (App Groups)
- Widget Extension bundle ID: `com.p3n4.isidns.widget` (App Groups, DNS Settings)
- App Group: `group.com.p3n4.isidns`
- App Store Connect name: ISI DNS
- Apple ID: `6854370829`
- SKU: `isidns-ios-001`
- API Key ID: `NRH684N883`
- Issuer ID: `9dddd04b-c7be-4626-b893-86dd4a8a7c10`

Keep the `.p8` file outside the repo. Never commit it.

## What the app does

1. **Turn on** saves a DNS settings configuration with `NEDNSSettingsManager`. iOS then requires one manual step: Settings > General > VPN & Device Management > DNS, and select ISI DNS. Open Settings starts a Live Activity with that path.
2. After that first selection, changing provider or turning ISI DNS off and on updates the same configuration. Off keeps the profile installed and applies an on demand disconnect rule.
3. The main screen reads `isEnabled` and the on demand rules, then shows **Protected** or **Not protected**.
4. **Check** asks the chosen resolver which harmless test name it blocks, confirms the phone is online, then asks the system resolver for that name.
5. The Share Extension compares the shared hostname on the filtering resolver with an unfiltered answer.
6. The main screen has a Check a link card. Paste a URL to see whether the chosen resolver blocks it. The same check stays in the menu.
7. Allow iCloud Private Relay is off by default. When it is on, ISI DNS leaves `mask.icloud.com` and `mask-h2.icloud.com` outside the filter so Private Relay can start. Safari lookups then go through Apple.

## Limits

- The first enable still needs the user to select ISI DNS in Settings. After that, the app and the widget toggle protection with on demand rules and leave the profile installed.
- The Settings button opens this app's Settings page with `UIApplication.openSettingsURLString`. A Live Activity then shows General, VPN and Device Management, DNS, and ISI DNS on the Lock Screen and Dynamic Island.
- A VPN can replace DNS while it is connected.
- iCloud Private Relay can change how some Safari traffic is resolved.
- Apps that hardcode IP addresses skip DNS.
- DNS filtering blocks whole names. It is not an antivirus and not a parental lock.
- The iOS Simulator often cannot save DNS settings. Use a real device to test activation.

## Open and run

```bash
cd ios
xcodegen generate   # only if you change project.yml
open ISIDNS.xcodeproj
```

The generated `ISIDNS.xcodeproj` is committed. `Config/ISIDNS.xcconfig` sets `DEVELOPMENT_TEAM = VYBUGG5A9M`.

Simulator build:

```bash
xcodebuild -project ios/ISIDNS.xcodeproj -scheme ISIDNS \
  -destination 'platform=iOS Simulator,name=iPhone 27.2' \
  -configuration Debug build
```

Unit tests:

```bash
xcodebuild -project ios/ISIDNS.xcodeproj -scheme ISIDNS \
  -destination 'platform=iOS Simulator,name=iPhone 27.2' \
  test
```

App Store drafts, including the subtitle, description, review notes, and iPhone 6.9 inch screenshots, are in `ios/AppStore/`. The app is iPhone only.

## Archive and upload with Xcode

1. Open `ios/ISIDNS.xcodeproj`.
2. Select the ISIDNS target, Signing & Capabilities, and confirm team `VYBUGG5A9M`, App Group `group.com.p3n4.isidns`, and DNS Settings.
3. Select the ISIDNSShare target and confirm the same team and App Group.
4. Select the ISIDNSWidget target and confirm team `VYBUGG5A9M`, App Group `group.com.p3n4.isidns`, and DNS Settings. Automatic signing with `-allowProvisioningUpdates` should create `com.p3n4.isidns.widget`. If Xcode cannot add DNS Settings to that widget App ID, enable Network Extensions and App Groups for it in the developer portal.
5. Choose Any iOS Device (arm64).
6. Product > Archive.
7. In the Organizer, select the archive, Distribute App, App Store Connect, Upload.
8. In App Store Connect, wait for processing, then add the build to TestFlight for ISI DNS (Apple ID 6854370829).

## Archive and upload with xcodebuild and an API key

Save the key outside the repo, for example `$HOME/private_keys/AuthKey_NRH684N883.p8`.

```bash
export KEY_ID=NRH684N883
export ISSUER_ID=9dddd04b-c7be-4626-b893-86dd4a8a7c10
export KEY_PATH="$HOME/private_keys/AuthKey_${KEY_ID}.p8"

xcodebuild -project ios/ISIDNS.xcodeproj -scheme ISIDNS \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  -archivePath /tmp/ISIDNS.xcarchive \
  -allowProvisioningUpdates \
  -authenticationKeyPath "$KEY_PATH" \
  -authenticationKeyID "$KEY_ID" \
  -authenticationKeyIssuerID "$ISSUER_ID" \
  DEVELOPMENT_TEAM=VYBUGG5A9M \
  archive

xcodebuild -exportArchive \
  -archivePath /tmp/ISIDNS.xcarchive \
  -exportPath /tmp/ISIDNS-export \
  -exportOptionsPlist ios/ExportOptions.plist \
  -allowProvisioningUpdates \
  -authenticationKeyPath "$KEY_PATH" \
  -authenticationKeyID "$KEY_ID" \
  -authenticationKeyIssuerID "$ISSUER_ID"
```

Upload with altool:

```bash
xcrun altool --upload-app \
  --type ios \
  --file /tmp/ISIDNS-export/ISIDNS.ipa \
  --apiKey "$KEY_ID" \
  --apiIssuer "$ISSUER_ID"
```

`altool` reads `AuthKey_NRH684N883.p8` from `./private_keys`, `~/private_keys`, `~/.private_keys`, or `~/.appstoreconnect/private_keys`.

`notarytool` is for Mac notarization. It is not used for iPhone TestFlight uploads.

Transporter also works:

```bash
xcrun iTMSTransporter -m upload \
  -assetFile /tmp/ISIDNS-export/ISIDNS.ipa \
  -apiKey "$KEY_ID" \
  -apiIssuer "$ISSUER_ID" \
  -v informational
```

## Fastlane

```ruby
# ios/fastlane/Fastfile, optional
default_platform(:ios)
platform :ios do
  desc "Archive and upload to TestFlight"
  lane :beta do
    api_key = app_store_connect_api_key(
      key_id: "NRH684N883",
      issuer_id: "9dddd04b-c7be-4626-b893-86dd4a8a7c10",
      key_filepath: ENV["KEY_PATH"]
    )
    build_app(
      project: "ISIDNS.xcodeproj",
      scheme: "ISIDNS",
      export_method: "app-store"
    )
    upload_to_testflight(api_key: api_key, skip_waiting_for_build_processing: true)
  end
end
```

```bash
cd ios
KEY_PATH="$HOME/private_keys/AuthKey_NRH684N883.p8" fastlane beta
```

## Privacy

See [PRIVACY.md](PRIVACY.md). No analytics, no accounts, no third party SDKs.
