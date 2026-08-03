#!/bin/bash
# Rebuilds the prebuilt Rust xcframework that the iOS SPM package links.
# Run after any change under rust/. Requires rustup targets:
#   aarch64-apple-ios aarch64-apple-ios-sim x86_64-apple-ios
set -euo pipefail
cd "$(dirname "$0")"

export IPHONEOS_DEPLOYMENT_TARGET=13.0
LIB=libsuper_native_extensions.a
OUT=ios/super_native_extensions/super_native_extensions_rust.xcframework

(cd rust &&
  cargo build --release --target aarch64-apple-ios &&
  cargo build --release --target aarch64-apple-ios-sim &&
  cargo build --release --target x86_64-apple-ios)

TMP=$(mktemp -d)
lipo -create \
  "rust/target/aarch64-apple-ios-sim/release/$LIB" \
  "rust/target/x86_64-apple-ios/release/$LIB" \
  -output "$TMP/$LIB"

rm -rf "$OUT"
xcodebuild -create-xcframework \
  -library "rust/target/aarch64-apple-ios/release/$LIB" \
  -library "$TMP/$LIB" \
  -output "$OUT"
rm -rf "$TMP"
echo "Wrote $OUT"
