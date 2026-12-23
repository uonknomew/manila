#!/bin/sh
# Builds build/Manila.app. SIGN="identity" signs it; without that it is signed for this Mac only.
set -e
cd "$(dirname "$0")"; A=build/Manila.app; rm -rf build; mkdir -p $A/Contents/MacOS $A/Contents/Resources build/o
for arch in arm64 x86_64; do T=$arch-apple-macos26.0
  clang -fobjc-arc -O2 -target $T -c Sources/Apple.m -o build/o/a-$arch.o
  swiftc -O -swift-version 5 -parse-as-library -target $T -import-objc-header Sources/Apple.h Sources/*.swift build/o/a-$arch.o -F /System/Library/PrivateFrameworks -framework CoreUI -o build/o/m-$arch; done
lipo -create build/o/m-arm64 build/o/m-x86_64 -output $A/Contents/MacOS/Manila; rm -r build/o
cp Info.plist $A/Contents/; [ -d Resources ] && cp Resources/* $A/Contents/Resources/ || true
[ -d Personal ] && cp Personal/mark* $A/Contents/Resources/ || true
codesign --force --options runtime --sign "${SIGN:--}" $A; echo built $A
