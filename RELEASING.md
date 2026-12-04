# Releasing MaxNits

MaxNits ships as a universal (Apple Silicon + Intel) `MaxNits-<version>.zip` on GitHub Releases, installed with the Homebrew cask in `yogeshvar/homebrew-tap` (`Casks/maxnits.rb`).

## Cut a release

1. Bump `CFBundleShortVersionString` (and `CFBundleVersion`) in `Resources/Info.plist`. The zip name and tag derive from it.
2. Build the zip:

   ```sh
   make release
   ```

   This builds a universal release binary, bundles `dist/MaxNits.app` with the icon, ad-hoc signs and verifies it, and writes `release/MaxNits-<version>.zip`, printing its size and SHA-256.
3. Smoke-test the zip outside `/Applications`:

   ```sh
   rm -rf /private/tmp/mn && mkdir /private/tmp/mn && ditto -x -k release/MaxNits-X.Y.Z.zip /private/tmp/mn
   codesign --verify --deep --strict /private/tmp/mn/MaxNits.app
   open /private/tmp/mn/MaxNits.app          # the sun appears in the menu bar
   M=/private/tmp/mn/MaxNits.app/Contents/MacOS/MaxNits
   $M status; $M set 40; $M off; $M guard off; $M guard on; $M quit
   ```

   To test Battery Guard on a plugged-in Mac, start it with `MAXNITS_FAKE_BATTERY=15 $M daemon` (paused) or `=60` (capped).
4. Create the release and attach the zip:

   ```sh
   gh release create vX.Y.Z release/MaxNits-X.Y.Z.zip --title "MaxNits X.Y.Z" --notes "..."
   ```
5. In `yogeshvar/homebrew-tap`, set `version` and `sha256` in `Casks/maxnits.rb` (check the hash against the uploaded asset with `shasum -a 256`), then:

   ```sh
   brew style --cask yogeshvar/tap/maxnits
   brew install --cask yogeshvar/tap/maxnits && maxnits status
   brew uninstall --cask --zap maxnits
   ```
6. Add the release to `docs/changelog.html` and bump the version shown on the site (`docs/index.html`, `docs/download.html`).

## Signing and notarization

There is no Apple Developer ID, so the app is **ad-hoc signed only** (`codesign --sign -`) and **not notarized**:

- Gatekeeper blocks the first launch of a downloaded copy ("Open Anyway" in Privacy & Security on macOS 15+, right-click → Open on 13–14, or `xattr -dr com.apple.quarantine /Applications/MaxNits.app`). The cask caveats, README and site say so.
- The official `homebrew/cask` tap would reject it; a third-party tap is fine.

With a Developer ID later: sign with `codesign --force --options runtime --sign "Developer ID Application: …" dist/MaxNits.app`, notarize the zip with `xcrun notarytool submit … --wait`, `xcrun stapler staple dist/MaxNits.app`, re-zip, and drop the quarantine instructions.
