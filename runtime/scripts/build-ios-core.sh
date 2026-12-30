#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
fex_source="$root/runtime/sources/fexcore-darwin"
fex_build="$root/runtime/build/fexcore-ios"
core_build="$root/runtime/build/shadps4-ios"
sdk="$(xcrun --sdk iphoneos --show-sdk-path)"

command -v cmake >/dev/null
command -v ninja >/dev/null
test -f "$fex_source/CMakeLists.txt"

ios_options=(
  -G Ninja
  -DCMAKE_SYSTEM_NAME=iOS
  -DCMAKE_SYSTEM_PROCESSOR=arm64
  "-DCMAKE_OSX_SYSROOT=$sdk"
  -DCMAKE_OSX_ARCHITECTURES=arm64
  -DCMAKE_OSX_DEPLOYMENT_TARGET=17.4
  -DCMAKE_TRY_COMPILE_TARGET_TYPE=STATIC_LIBRARY
  -DCMAKE_BUILD_TYPE=Release
)

cmake -S "$fex_source" -B "$fex_build" "${ios_options[@]}" \
  -DBUILD_FEXCORE_ONLY=ON -DBUILD_FEXCORE_SMOKE=OFF \
  -DBUILD_TESTING=OFF -DBUILD_THUNKS=OFF -DBUILD_FEXCONFIG=OFF \
  -DENABLE_LTO=OFF -DENABLE_JEMALLOC_GLIBC_ALLOC=OFF \
  -DENABLE_FEX_ALLOCATOR=ON -DENABLE_CCACHE=OFF -DTUNE_CPU=none
cmake --build "$fex_build" --target FEXCore Common CommonTools JemallocLibs --parallel 4

cmake -S "$root" -B "$core_build" "${ios_options[@]}" \
  -DENABLE_SHADPS4_IOS_LIB=ON -DENABLE_FEX_GUEST_CPU=ON \
  -DENABLE_DISCORD_RPC=OFF -DENABLE_UPDATER=OFF \
  "-DFEXCORE_GUEST_CPU_SOURCE_DIR=$fex_source" \
  "-DFEXCORE_GUEST_CPU_BUILD_DIR=$fex_build"
cmake --build "$core_build" --target shadps4_ios --parallel 4

# The Xcode project references these archives in a single staging directory.
mkdir -p "$core_build/fexcore-ios-libs"
fex_archives=(
  FEXCore/Source/libFEXCore.a
  FEXCore/Source/libFEXCore_Base.a
  FEXCore/Source/libJemallocLibs.a
  Source/Common/libCommon.a
  Source/Tools/CommonTools/libCommonTools.a
  Source/Common/cpp-optparse/libcpp-optparse.a
  External/tiny-json/libtiny-json.a
  External/fmt/libfmt.a
  External/xxhash/cmake_unofficial/libxxhash.a
  External/cephes/libcephes_128bit.a
  External/SoftFloat-3e/libsoftfloat_3e.a
  External/rpmalloc/librpmalloc.a
)
for archive in "${fex_archives[@]}"; do
  test -f "$fex_build/$archive" || { echo "Missing $fex_build/$archive" >&2; exit 1; }
  cp "$fex_build/$archive" "$core_build/fexcore-ios-libs/"
done
test -f "$core_build/libshadps4_ios.a"
