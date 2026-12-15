# GroundSurf macOS trusted distribution gate

Status: internal qualification only. No Apple signing credentials are stored in this branch.

## Release sequence
1. Freeze and verify the exact source revision, runtime, third-party notices and scientific benchmark outputs for each architecture. Preserve the internally qualified archive and its checksum.
2. Use an authorized Developer ID Application identity, held in a private, approved release environment. Sign embedded executable code in the appropriate inside-out order, enable hardened runtime and secure timestamps, review app-specific entitlements (including Electron JIT requirements), and sign the outer app last. Never disable Gatekeeper or renderer sandboxing. Do not copy signing keys into source code, workflow logs or chat.
3. Re-run scientific and application regression tests after signing. Signing changes Mach-O bytes, so refresh executable hash manifests from the final signed payload and verify immutable scientific data separately. Where an executable checksum is embedded in the app, finalize it before signing the outer app.
4. Submit the archive to Apple using notarytool; require Accepted, retain submission evidence, staple the ticket to the app, and verify.
5. Extract the final public archive into a fresh path. Run verify-trusted-app.sh with the expected team and architecture. Perform fresh-machine launch and scientific checks. For the Seismic command-line/service edition, establish its appropriate signed and notarized distribution container separately; the .app gate does not certify it.
6. Only publish the final verified archive, SHA-256, release manifest and notices. Confirm the public links before modifying the download page.

Internal ad-hoc signing is not Developer ID signing. Negative-control tests prove rejection, not acceptance of a real notarized app. Actual trusted signing and positive tests remain blocked until an authorized Apple Developer identity is provided. Review licence and redistribution obligations for GCC runtimes (including quadmath), Python and bundled dependencies before publication.

Official Apple reference: https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution/
