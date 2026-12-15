# GroundSurf Microsoft Store distribution plan

The existing Windows EXE, Ubuntu, general Linux and portable releases remain available. macOS remains experimental. The Microsoft Store is an additional Windows-only distribution channel, not a replacement for the existing website.

## Pilot and scope

| Product | Proposed Store name (availability not verified) | Packaging focus |
| --- | --- | --- |
| GPR | GroundSurf GPR | Existing self-contained x64 Electron scientific workspace; first MSIX pilot |
| Studio | GroundSurf Studio | Native project opening, saving, existing user data, scientific modules |
| Thermal | GroundSurf Thermal | Existing J1 screening scope; do not imply advanced Python solver is bundled |
| Slope | GroundSurf Slope Stability | Native scientific workspace and examples |
| Hydro | GroundSurf Hydro | Offline Python/Tk/MODFLOW 6.8.2, benchmark models, writable project locations |
| Seismic | GroundSurf Seismic | Native SU/Python and local browser workspace; first qualify the actual packaged launcher and session isolation |

Site Intelligence remains web-first; Connector remains a QGIS plugin.

## Account and identity
Reserve each distinct product name in Partner Center after account verification. Obtain each product's exact Package/Identity/Name, Package/Identity/Publisher and Package/Properties/PublisherDisplayName. Never substitute a guessed identity. The QA package uses a deliberately separate test identity and placeholder artwork. Do not submit or distribute it. Never request passwords, ID scans, recovery codes or signing keys in chat.

## Release gate
- Pin original scientific payload and preserve third-party notices and redistribution rights.
- Use the exact Store product identity and version with final component zero. Use approved branding.
- Ensure no runtime writes to installed package directories, no independent installer or self-updater, and appropriate handling of user projects during update/removal.
- Justify restricted runFullTrust capability for the desktop runtime; keep renderer sandboxing enabled.
- Check normal installation, activation, updates, removal, data preservation, scientific workflows and offline operation. Run Windows App Certification Kit on a supported test machine.
- Prepare accurate descriptions, screenshots, support/privacy links, age-rating questionnaire, market availability, free pricing and any required trader-status declarations; confirm with account owner.
- Submit one pilot and obtain certification before scaling to the rest. Microsoft signs eligible MSIX packages for Store distribution after certification; direct website EXEs remain separate and unsigned unless separately signed.
- Do not publish placeholder packages, claim Store certification in advance or weaken security settings.

References:
https://learn.microsoft.com/windows/apps/package-and-deploy/code-signing-options
https://learn.microsoft.com/en-us/windows/apps/publish/store-readiness-checklist
https://learn.microsoft.com/en-us/windows/apps/publish/publish-your-app/package-version-numbering
