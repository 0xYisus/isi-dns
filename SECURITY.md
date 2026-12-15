# Security policy

ISI DNS sees which sites you open while Mask is on, so security reports get priority over everything else.

## Reporting a vulnerability

Email **jesus@p3n4.com** with the subject `ISI DNS security`. Please include:

- the version (`chrome://extensions` → ISI DNS → Details),
- what an attacker could do and what they would need,
- steps to reproduce.

Please don't open a public GitHub issue for security problems.

## What to expect

| Step | Target |
|---|---|
| Acknowledgement | within 3 working days |
| First assessment | within 7 days |
| Fix released to the Chrome Web Store | as fast as review allows; critical issues first |

Fixed issues are credited in `CHANGELOG.md` unless you'd rather stay anonymous. There is no paid bug bounty.

## Scope

In scope: the extension code in this repository (background service worker, Mask rules, Verify, extension pages).

Out of scope: the third-party DNS providers themselves, Chrome bugs, and attacks that need someone who already controls your computer.

## Design commitments

- No analytics, telemetry, ads or affiliate code. `scripts/check-no-telemetry.mjs` enforces this on every commit.
- Hostnames leave the device only to the DNS provider you chose and, for typo confirmation, Cloudflare DoH, and only while Mask or Verify is used. See the privacy policy.
- No remote code: everything that runs is in this repository and reviewed by the Chrome Web Store.
