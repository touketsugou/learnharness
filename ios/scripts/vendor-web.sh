#!/usr/bin/env bash
# Copy the web libraries the iOS app renders with into LHRender's bundle.
# Mermaid comes from the npm registry at a pinned version: the web app now
# draws diagrams with Pele, so mermaid is no longer in node_modules. Needs
# npm and network access; run from anywhere:
#   ios/scripts/vendor-web.sh
set -euo pipefail
MERMAID_VERSION=11.17.0
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
root="$(cd "$here/../.." && pwd)"
dest="$(cd "$here/../LHKit/Sources/LHRender/Resources/web" && pwd)/mermaid.min.js"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
tarball="$(cd "$tmp" && npm pack --silent --ignore-scripts "mermaid@$MERMAID_VERSION")"
tar -xzf "$tmp/$tarball" -C "$tmp" package/dist/mermaid.min.js
cp "$tmp/package/dist/mermaid.min.js" "$dest"
echo "vendor-web: mermaid $MERMAID_VERSION → ${dest#$root/}"
