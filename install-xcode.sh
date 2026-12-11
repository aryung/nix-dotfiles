#!/usr/bin/env bash
set -euo pipefail

# mas relies on Spotlight indexing, which can miss an installed Xcode.
if [ -x /Applications/Xcode.app/Contents/MacOS/Xcode ]; then
  exit 0
fi

if [ "$(/bin/launchctl managername)" != Aqua ]; then
  echo "Xcode setup needs a local macOS desktop session. Sign in to the App Store and rerun ./rebuild.sh there." >&2
  exit 0
fi

echo "Installing Xcode from the Mac App Store..."
if ! /run/current-system/sw/bin/mas get 497799835; then
  echo "Xcode installation failed. Check your App Store sign-in and rerun ./rebuild.sh, or install Xcode in the App Store." >&2
fi
