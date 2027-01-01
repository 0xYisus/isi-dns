# App Privacy answers for ISI DNS 1.0

Use **Data Not Collected**.

ISI DNS does not collect data from the app, the Share Extension, or the widget. Nothing is sent to the developer.

## Why Data Not Collected is accurate

- No analytics, crash reporter, advertising, or tracking SDK is linked. The Xcode targets contain only app code and Apple frameworks.
- `PrivacyInfo.xcprivacy` in the app, the Share Extension, and the widget declares `NSPrivacyTracking` false, an empty tracking domain list, and an empty collected data type list.
- There is no account, no login, and no developer server.
- The selected resolver, the protection snapshot, and the Private Relay setting are stored in `group.com.p3n4.isidns` on the device. `ProtectionStore` and `ResolverCatalog` read and write that App Group only.
- After the user selects ISI DNS in Settings, iOS sends DNS lookups to the chosen provider. Those lookups are the provider's traffic, not data collected by ISI DNS.
- Verify my protection asks the chosen resolver, and if needed DNS.SB or Google DNS, about fixed test names such as `example.com` and the provider canary. The developer does not receive those queries.
- Check a link and the Share Extension extract the hostname on the device and send a DNS over HTTPS query to the chosen resolver. If that resolver returns NXDOMAIN, the app asks DNS.SB, then Google DNS, whether the name exists. The developer does not receive the hostname.
- The widget and Live Activity read the on device App Group snapshot.

## Tracking

Answer **No**. The app does not track users across apps or websites, and it does not use the advertising identifier.

## Privacy policy URL

https://isidns.p3n4.com/privacy/

## Required reason APIs

The privacy manifests declare `NSPrivacyAccessedAPICategoryUserDefaults` with reasons `CA92.1` (app and extension defaults) and `1C8F.1` (App Group defaults shared by the app, widget, and Share Extension).
