#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
extension="$root/dist/chrome_extension"

if [[ ! -s "$extension/manifest.json" ]]; then
  echo "Extension build not found. Run ./scripts/build_extension.sh first." >&2
  exit 1
fi

printf '%s' "$extension" | pbcopy
printf 'Extension folder (copied to clipboard): %s\n' "$extension"

chrome='/Applications/Google Chrome.app'
if [[ ! -d "$chrome" ]]; then
  chrome="$HOME/Applications/Google Chrome.app"
fi
if [[ ! -d "$chrome" ]]; then
  echo 'Google Chrome was not found in /Applications or ~/Applications.' >&2
  exit 1
fi

# Recent branded Chrome builds removed --load-extension. Prefer a test build.
for browser_name in 'Google Chrome for Testing' 'Chromium'; do
  for apps in /Applications "$HOME/Applications"; do
    browser="$apps/$browser_name.app"
    if [[ -x "$browser/Contents/MacOS/$browser_name" ]]; then
      profile="$(mktemp -d "${TMPDIR:-/tmp}/qr-chrome-profile.XXXXXX")"
      if open -na "$browser" --args "--user-data-dir=$profile" \
        "--load-extension=$extension" chrome://extensions/; then
        echo "Test profile: $profile"
        echo 'If the extension is missing, enable Developer mode and use Load unpacked.'
        exit 0
      fi
    fi
  done
done

major="$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' "$chrome/Contents/Info.plist" | cut -d. -f1)"
profile="$(mktemp -d "${TMPDIR:-/tmp}/qr-chrome-profile.XXXXXX")"
if [[ "$major" =~ ^[0-9]+$ ]] && (( major < 137 )); then
  open -na "$chrome" --args "--user-data-dir=$profile" \
    "--load-extension=$extension" chrome://extensions/
else
  open -na "$chrome" --args "--user-data-dir=$profile" chrome://extensions/
  echo 'Enable Developer mode, click Load unpacked, and select the copied folder.'
fi
echo "Test profile: $profile"
