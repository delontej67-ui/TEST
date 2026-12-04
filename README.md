# Test RQ

A tiny macOS app for sending test HTTP requests.

## Get the DMG
- **Any push to `main`**: open the **Actions** tab → latest run → download the `TestRQ-dmg` artifact.
- **Release**: push a tag like `v1.0` (`git tag v1.0 && git push --tags`) and the DMG is attached to a GitHub Release.

## First launch
The app is ad-hoc signed, not notarized. On first open: right-click the app → **Open** → **Open**.

## Build locally (on a Mac with Xcode command line tools)
    ./build.sh
