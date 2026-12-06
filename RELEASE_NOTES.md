# CashBook v2.1.1 (Build 101)

**Release date:** 6 December 2026
**Download:** `CashBook-v2.1.1-build101.apk`

CashBook v2.1.1 fixes the in-app updater's GitHub Releases fallback so direct APK downloads work reliably even when the GitHub REST API is rate-limited. Updating over an existing install keeps your data and Google Sign-In intact.

## Fixed
- **In-App Updater Atom Fallback:** Extracts the exact release tag (e.g. `v2.1.1+101`) from the release link instead of parsing the human-readable release title (`CashBook v2.1.1 (Build 101)`), eliminating `HTTP 404` download URLs.
- **Version Parsing:** Added case-insensitive `(Build N)` parsing in `AppUpdateService.parseVersion`.

## Quality & Verification
- **118 automated tests pass** across all 7 pre-flight audit gates (`flutter analyze --no-fatal-infos` clean).
- Signed locally with the permanent release keystore (`SHA-1: 01:D1:FE:DE:79:81:2C:DA:86:24:16:40:77:41:FD:9C:8F:D3:7E:A8`).
