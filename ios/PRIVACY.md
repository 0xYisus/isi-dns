# ISI DNS for iOS: privacy

Last updated: 30 December 2026

ISI DNS for iPhone is a standalone app. It installs an encrypted DNS configuration on the device and can check a link you share with it. This note covers the iOS app only.

## What we do not do

- No analytics, telemetry, advertising, or tracking SDKs
- No accounts
- No data sold or shared with the developer
- No collection of browsing history by the developer

The App Privacy manifest (`PrivacyInfo.xcprivacy`) declares no collected data types and no tracking.

## What stays on the device

The selected resolver is stored in an App Group so the Share Extension can use the same choice. That value stays on the phone.

## Network requests

The app talks only to DNS resolvers, and only for these jobs:

1. **Turn on.** iOS sends later DNS lookups to the resolver you chose, over DNS over HTTPS. The resolver sees the domain names the phone looks up, under that resolver's own privacy policy.
2. **Check.** The app asks the chosen resolver, and if needed the unfiltered resolver DNS.SB, about fixed test names such as `malware.wicar.org` and `example.com`. Those names are not about you.
3. **Share a link.** The Share Extension sends the hostname of the link you shared to the chosen filtering resolver and, when needed, to DNS.SB to tell a missing name from a block.

The developer does not receive those queries.

## Children

Family mode is an adult content filter at DNS level. It is not a parental lock. The app is not directed at children under 13.

## Contact

jesus@p3n4.com
