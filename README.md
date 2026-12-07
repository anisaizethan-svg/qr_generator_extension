# QR Code Chrome Extension

A Flutter Web extension for Google Chrome. Its 320 × 400 Material 2 popup
generates a QR code as you type or paste text and URLs. It also accepts
Unicode text, including Russian and Kazakh. An empty field shows a sample
code for `https://google.com`. If the text exceeds QR capacity, the popup
shows a message and resumes generation when the text fits again.

The app uses `qr_flutter` to encode and render QR symbols. SharedPreferences
saves each edit under `qrText` in the extension's browser-local storage and
restores it when the popup reopens. Storage belongs to the extension and the
Chrome profile where it is installed.

## Project structure

| Path | Purpose |
| --- | --- |
| `lib/main.dart` | Flutter popup, QR rendering and persistence |
| `web/index.html`, `web/popup.css` | Popup entry point and dimensions |
| `web/flutter_bootstrap.js` | Flutter loader configured for local CanvasKit |
| `web/manifest.json`, `web/icons/` | Manifest V3 and extension icons |
| `test/widget_test.dart` | Widget tests for generation, edits and persistence |
| `scripts/build_extension.sh` | Dependency setup, verification and packaging |
| `scripts/open_extension.sh` | Chrome test profile launcher and path copy |
| `dist/` | Generated unpacked extension and ZIP archive |

## Build

Use Flutter 3.47.2 (Dart 3.13.2) or a compatible newer SDK with `flutter` and
`dart` on PATH. On macOS, run:

```sh
./scripts/build_extension.sh
```

The script resolves packages, formats Dart files, runs analysis and widget
tests, and builds and packages the release. It prints the absolute paths to
`dist/chrome_extension` and `dist/chrome_extension.zip`. The ZIP contains
the extension files at its root.

For a raw Flutter Web build, run:

```sh
flutter pub get
flutter build web --release --csp --no-web-resources-cdn --base-href /
```

The Manifest V3 policy allows extension-local scripts and WebAssembly for
CanvasKit. The build ships the Flutter loader, CanvasKit, Wasm and Roboto
locally. The popup works offline and requests zero Chrome permissions.

## Install in Chrome

1. Open `chrome://extensions/` and enable **Developer mode**.
2. Select **Load unpacked** and choose `dist/chrome_extension` (or the
   extracted ZIP folder containing `manifest.json`).
3. Open Chrome's Extensions menu and click **qr_code_chrome_extension**.

On macOS, `./scripts/open_extension.sh` copies the folder path to the clipboard
and opens a separate test profile. When a compatible Chromium or Chrome for
Testing installation is available, the script tries to load the extension
automatically. Current branded Chrome requires the **Load unpacked** step.

## Test

```sh
flutter analyze
flutter test
```

In Chrome, open the toolbar popup and try a URL, Cyrillic text, and a long
string. Close and reopen the popup to check that the text and QR code return.
Repeat with the network disconnected to verify the packaged assets. The
extension's **Errors** section and the popup's DevTools console show runtime
failures, if any.
