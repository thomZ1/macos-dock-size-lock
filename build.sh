#!/bin/zsh
set -euo pipefail
cd "${0:A:h}"
app=".build/DockLock.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" .build/modules
plutil -lint Info.plist
cp Info.plist "$app/Contents/"
cp DockLock.icns "$app/Contents/Resources/"
for arch in arm64 x86_64; do
  xcrun swiftc -O -target "$arch-apple-macosx12.0" -module-cache-path .build/modules \
    main.swift -o ".build/DockLock-$arch"
done
bin="$app/Contents/MacOS/DockLock"
lipo -create .build/DockLock-arm64 .build/DockLock-x86_64 -output "$bin"
lipo "$bin" -verify_arch arm64 x86_64
codesign --force --sign - --timestamp=none "$app"
codesign --verify --strict --all-architectures "$app"
echo "Built $app"
