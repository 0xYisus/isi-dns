# ISI DNS for iOS: privacy

Last updated: 1 January 2027

ISI DNS for iPhone installs an encrypted DNS configuration on the device. It can also check a link you paste or share. This note covers the iOS app, the Share Extension, and the widget.

## What we do not do

- No analytics, telemetry, advertising, or tracking SDKs
- No accounts
- No data sold or shared with the developer
- No collection of browsing history by the developer

The privacy manifests declare no collected data types and no tracking.

## What stays on the device

The App Group `group.com.p3n4.isidns` stores the selected resolver, the widget snapshot, and the Private Relay setting. The first launch flag stays in the app defaults. None of this is uploaded.

## Network requests

The developer does not receive these requests.

1. **Protection.** After you select ISI DNS in Settings, iOS sends DNS lookups to the resolver you chose, over DNS over HTTPS. That resolver sees the domain names and the phone IP address, under its own privacy policy.
2. **Verify.** The app asks the chosen resolver about `example.com` and that provider's fixed test names. If the resolver says a test name does not exist, the app asks DNS.SB, then Google DNS, to tell a block from a missing name. It then asks the system resolver for the same names.
3. **Check a link and Share.** The app extracts the hostname on the device and does not open the page. It asks the chosen resolver about that hostname. If the answer is that the name does not exist, it asks DNS.SB, then Google DNS, whether the name exists.

## Children

Family mode is an adult content filter at DNS level. It is not a parental lock. The app is not directed at children under 13.

## Contact

jesus@p3n4.com
