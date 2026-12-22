#!/bin/zsh
set -euo pipefail
cd "${0:A:h}"
./build.sh
version=$(plutil -extract CFBundleShortVersionString raw Info.plist)
archive="DockLock-$version-universal.zip"
mkdir -p dist
ditto -c -k --keepParent --norsrc --noextattr .build/DockLock.app "dist/$archive"
(cd dist && shasum -a 256 "$archive" > SHA256SUMS && shasum -a 256 -c SHA256SUMS)
