#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"

for tool in flutter dart zip; do
  if ! command -v "$tool" >/dev/null; then
    echo "Required tool not found: $tool" >&2
    exit 1
  fi
done

flutter pub get
dart format lib test
flutter analyze --no-pub
flutter test --no-pub
flutter build web --release --no-pub --csp --no-web-resources-cdn --base-href /

mkdir -p dist
stage="$(mktemp -d "$root/dist/.build.XXXXXX")"
trap 'rm -rf "$stage"' EXIT
mkdir "$stage/chrome_extension"
extension="$stage/chrome_extension"

cp build/web/{index.html,popup.css,flutter_bootstrap.js,main.dart.js,manifest.json} "$extension/"
cp -R build/web/assets "$extension/"
mkdir "$extension/canvaskit" "$extension/icons"
cp build/web/canvaskit/{canvaskit.js,canvaskit.wasm} "$extension/canvaskit/"
cp build/web/icons/qr-{16,32,48,128}.png "$extension/icons/"

for file in index.html popup.css manifest.json flutter_bootstrap.js main.dart.js \
  canvaskit/canvaskit.js canvaskit/canvaskit.wasm assets/FontManifest.json \
  icons/qr-{16,32,48,128}.png; do
  if [[ ! -s "$extension/$file" ]]; then
    echo "Build is missing $file" >&2
    exit 1
  fi
done
if ! grep -q '<base href="/">' "$extension/index.html" ||
   ! grep -Eq '"manifest_version":[[:space:]]*3' "$extension/manifest.json"; then
  echo 'Invalid base URL or extension manifest' >&2
  exit 1
fi

(cd "$extension" && zip -X -qr "$stage/chrome_extension.zip" .)
# Replace only generated artifacts after a successful build and packaging.
rm -rf "$root/dist/chrome_extension"
mv "$extension" "$root/dist/chrome_extension"
mv -f "$stage/chrome_extension.zip" "$root/dist/chrome_extension.zip"
printf 'Extension folder: %s\nZIP archive: %s\n' \
  "$root/dist/chrome_extension" "$root/dist/chrome_extension.zip"
