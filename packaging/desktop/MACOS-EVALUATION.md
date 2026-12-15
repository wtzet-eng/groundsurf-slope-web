# macOS evaluation build

Internal CI builds only, for Apple Silicon and Intel. Identical S0.5.6 HTML scientific payload and existing sandboxed Electron wrapper. Official Electron v45.7.0 archive digests are pinned. CI checks the payload hash, archive signature integrity and native process startup. No interactive or numerical macOS qualification yet. No public package approved.

Public distribution requires Developer ID Application signing, appropriate hardened runtime entitlements, Apple notarization and successful Gatekeeper assessment on clean macOS systems, followed by UI, local file import/export and numerical regression tests. Do not override Gatekeeper, disable OS security or strip quarantine. An ad-hoc signature is not a trusted distribution signature. Use CI artifacts only for development diagnosis. No signing secrets were listed in this repository; never commit private credentials.
