#!/bin/sh
# 编一个没签名的安装包：build/AweLike.ipa
# 需要 Xcode 27 以上和 xcodegen（本地：brew install xcodegen；云端见 .github/workflows/build.yml）
set -e
cd "$(dirname "$0")/.."
xcodegen generate -q
xcodebuild -project AweLike.xcodeproj -scheme AweLike -configuration Release -destination "generic/platform=iOS" \
  -derivedDataPath build/derived CODE_SIGNING_ALLOWED=NO COMPILER_INDEX_STORE_ENABLE=NO -quiet build
rm -rf build/Payload build/AweLike.ipa
mkdir build/Payload
cp -R build/derived/Build/Products/Release-iphoneos/AweLike.app build/Payload/
(cd build && zip -qry AweLike.ipa Payload && rm -r Payload)
echo "build/AweLike.ipa"
# 2026-12-30 重跑触发：上次 runner 没抢到
