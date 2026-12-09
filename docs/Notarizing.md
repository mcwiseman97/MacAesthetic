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
./build.sh --notarize --share --dmg
```

This builds, signs with Developer ID, the hardened runtime and a secure timestamp, sends the app to
Apple's notary service and waits (usually a few minutes), staples the ticket to the app, checks it with
Gatekeeper, and writes `dist/Mac Aesthetic.zip` with a read-me that no longer mentions Open Anyway.
With `--dmg` it also writes `dist/Mac Aesthetic.dmg`: a styled installer window (the background from
`tools/make_dmg_background.swift`, the app and an Applications shortcut, the app icon as the disk's icon),
then signs, notarizes and staples the disk image too. Finder lays out that window, so the first `--dmg` run
asks to let your terminal control Finder. The app carries `LICENSE.txt` in its Resources, since the DMG
shows only the app.
If Apple rejects it, the script prints Apple's log. Use another profile name with `NOTARY_PROFILE=name`.

## If Xcode won't create the certificate

Xcode can refuse with "This operation can only be performed by the Account Holder", even on an individual
membership. The website works instead:

1. Make a key and signing request (one request per certificate; Apple refuses a reused one):
   `/usr/bin/openssl req -new -newkey rsa:2048 -nodes -keyout application.key -out application.csr -subj "/CN=Your Name/C=US"`
2. developer.apple.com › Certificates › + › **Developer ID Application** (not Installer) › upload the request ›
   download `developerID_application.cer`.
3. Join the key and certificate and import them, using macOS's LibreSSL (`/usr/bin/openssl`): a PKCS#12
   from OpenSSL 3 or later fails to import with "MAC verification failed".
   ```bash
   /usr/bin/openssl x509 -inform der -in developerID_application.cer -out app.pem
   /usr/bin/openssl pkcs12 -export -inkey application.key -in app.pem -out app.p12 -passout pass:temp
   security import app.p12 -k ~/Library/Keychains/login.keychain-db -P temp -T /usr/bin/codesign
   ```
4. Check with `security find-identity -v -p codesigning`, then delete the key, `.pem` and `.p12` files.
   Back up the identity from Keychain Access as a password-protected `.p12`.
