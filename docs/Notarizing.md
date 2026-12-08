# Signing and notarizing Mac Aesthetic

A notarized app opens on anyone's Mac with no "Open Anyway" step. It takes two one-time setup steps,
then one command for each release.

## One-time setup

1. **Developer ID Application certificate.** Xcode > Settings > Accounts, select your Apple ID, select
   the team "Michael Wiseman", click Manage Certificates…, click +, choose **Developer ID Application**.
   It goes into your login keychain. `security find-identity -v -p codesigning` should now list
   "Developer ID Application: Michael Wiseman (UHNE73C76E)".

2. **Notary credentials in the keychain**, under the profile name `notary` (the Xcode Companion
   `ship` window uses the same name). Make an app-specific password at account.apple.com >
   Sign-In and Security > App-Specific Passwords, then run this in Terminal and paste the password
   when asked:

   ```bash
   xcrun notarytool store-credentials notary --apple-id YOUR_APPLE_ID --team-id UHNE73C76E
   ```

   An App Store Connect API key works too:
   `xcrun notarytool store-credentials notary --key AuthKey_XXXX.p8 --key-id XXXX --issuer ISSUER_ID`.

## Each release

```bash
./build.sh --notarize --share
```

This builds, signs with Developer ID, the hardened runtime and a secure timestamp, sends the app to
Apple's notary service and waits (usually a few minutes), staples the ticket to the app, checks it with
Gatekeeper, and writes `dist/Mac Aesthetic.zip` with a read-me that no longer mentions Open Anyway.
If Apple rejects it, the script prints Apple's log. Use another profile name with `NOTARY_PROFILE=name`.
