#!/bin/bash
set -e

# --- Configuration ---
BUILD_ROOT=$(pwd)/ffmpeg_build
INSTALL_DIR_X86_64=${BUILD_ROOT}/install_x86_64
INSTALL_DIR_ARM64=${BUILD_ROOT}/install_arm64
UNIVERSAL_DIR=$(pwd)/ffmpeg_universal_bin
DEPLOYMENT_TARGET="11.0"
LIB_PATH_X86_64="/usr/local/lib"
LIB_PATH_ARM64="/opt/homebrew/lib"

# --- Build Flags ---
COMMON_FLAGS="--disable-protocols \
  --enable-protocol=file,pipe \
  --enable-gpl \
  --enable-libvorbis \
  --disable-shared \
  --enable-static \
  --disable-ffplay \
  --disable-ffprobe \
  --disable-doc \
  --disable-htmlpages \
  --disable-manpages \
  --disable-podpages \
  --disable-txtpages \
  --disable-avdevice \
  --disable-swscale \
  --disable-hwaccels \
  --disable-bsfs \
  --disable-encoders \
  --enable-encoder=libvorbis \
  --disable-muxers \
  --enable-muxer=ogg \
  --disable-xlib \
  --disable-filters \
  --enable-filter=aresample"

# --- Main Script ---

echo "Universal build script started."
echo "Build artifacts will be in: ${BUILD_ROOT}"
echo "Final universal binaries will be in: ${UNIVERSAL_DIR}"

# Set a trap to restore all dynamic libraries on script exit (success or failure)
trap 'echo "--- Restoring all dynamic libraries ---";
# Restore Vorbis
sudo mv /usr/local/opt/libvorbis/lib/libvorbis.0.dylib.hidden /usr/local/opt/libvorbis/lib/libvorbis.0.dylib 2>/dev/null || true;
sudo mv /usr/local/opt/libvorbis/lib/libvorbisenc.2.dylib.hidden /usr/local/opt/libvorbis/lib/libvorbisenc.2.dylib 2>/dev/null || true;
sudo mv /usr/local/lib/libvorbis.dylib.hidden /usr/local/lib/libvorbis.dylib 2>/dev/null || true;
sudo mv /usr/local/lib/libvorbisenc.dylib.hidden /usr/local/lib/libvorbisenc.dylib 2>/dev/null || true;
sudo mv /opt/homebrew/lib/libvorbis.dylib.hidden /opt/homebrew/lib/libvorbis.dylib 2>/dev/null || true;
sudo mv /opt/homebrew/lib/libvorbisenc.dylib.hidden /opt/homebrew/lib/libvorbisenc.dylib 2>/dev/null || true;
sudo mv /opt/homebrew/opt/libvorbis/lib/libvorbis.0.dylib.hidden /opt/homebrew/opt/libvorbis/lib/libvorbis.0.dylib 2>/dev/null || true;
sudo mv /opt/homebrew/opt/libvorbis/lib/libvorbisenc.2.dylib.hidden /opt/homebrew/opt/libvorbis/lib/libvorbisenc.2.dylib 2>/dev/null || true;
# Restore Ogg (Added)
sudo mv /usr/local/opt/libogg/lib/libogg.0.dylib.hidden /usr/local/opt/libogg/lib/libogg.0.dylib 2>/dev/null || true;
sudo mv /usr/local/lib/libogg.dylib.hidden /usr/local/lib/libogg.dylib 2>/dev/null || true;
sudo mv /opt/homebrew/lib/libogg.dylib.hidden /opt/homebrew/lib/libogg.dylib 2>/dev/null || true;
sudo mv /opt/homebrew/opt/libogg/lib/libogg.0.dylib.hidden /opt/homebrew/opt/libogg/lib/libogg.0.dylib 2>/dev/null || true;
echo "Cleanup complete."' EXIT

echo "--- Cleaning up previous build directories ---"
# Clean source tree but don't fail if it's the first run
make distclean 2>/dev/null || true
rm -rf "${BUILD_ROOT}"
rm -rf "${UNIVERSAL_DIR}"
mkdir -p "${INSTALL_DIR_X86_64}/bin"
mkdir -p "${INSTALL_DIR_ARM64}/bin"
mkdir -p "${UNIVERSAL_DIR}"

# Temporarily hide all potentially conflicting dynamic libraries to ensure static linking.
# The trap at the top will ensure they are restored.
echo "--- Hiding all dynamic vorbis/ogg libraries to ensure static linking ---"

# Hide Vorbis
sudo mv /usr/local/opt/libvorbis/lib/libvorbis.0.dylib /usr/local/opt/libvorbis/lib/libvorbis.0.dylib.hidden 2>/dev/null || true
sudo mv /usr/local/opt/libvorbis/lib/libvorbisenc.2.dylib /usr/local/opt/libvorbis/lib/libvorbisenc.2.dylib.hidden 2>/dev/null || true
sudo mv /usr/local/lib/libvorbis.dylib /usr/local/lib/libvorbis.dylib.hidden 2>/dev/null || true
sudo mv /usr/local/lib/libvorbisenc.dylib /usr/local/lib/libvorbisenc.dylib.hidden 2>/dev/null || true
sudo mv /opt/homebrew/lib/libvorbis.dylib /opt/homebrew/lib/libvorbis.dylib.hidden 2>/dev/null || true
sudo mv /opt/homebrew/lib/libvorbisenc.dylib /opt/homebrew/lib/libvorbisenc.dylib.hidden 2>/dev/null || true
sudo mv /opt/homebrew/opt/libvorbis/lib/libvorbis.0.dylib /opt/homebrew/opt/libvorbis/lib/libvorbis.0.dylib.hidden 2>/dev/null || true
sudo mv /opt/homebrew/opt/libvorbis/lib/libvorbisenc.2.dylib /opt/homebrew/opt/libvorbis/lib/libvorbisenc.2.dylib.hidden 2>/dev/null || true

# Hide Ogg (Added)
sudo mv /usr/local/opt/libogg/lib/libogg.0.dylib /usr/local/opt/libogg/lib/libogg.0.dylib.hidden 2>/dev/null || true
sudo mv /usr/local/lib/libogg.dylib /usr/local/lib/libogg.dylib.hidden 2>/dev/null || true
sudo mv /opt/homebrew/lib/libogg.dylib /opt/homebrew/lib/libogg.dylib.hidden 2>/dev/null || true
sudo mv /opt/homebrew/opt/libogg/lib/libogg.0.dylib /opt/homebrew/opt/libogg/lib/libogg.0.dylib.hidden 2>/dev/null || true

echo "-------------------------------------"
echo "Starting build for x86_64..."
echo "-------------------------------------"

PKG_CONFIG_PATH="/usr/local/lib/pkgconfig" arch -x86_64 ./configure \
  --prefix="${INSTALL_DIR_X86_64}" \
  --enable-cross-compile \
  --arch=x86_64 \
  --cc='clang -arch x86_64' \
  --extra-cflags="-arch x86_64 -mmacosx-version-min=${DEPLOYMENT_TARGET}" \
  --extra-ldflags="-arch x86_64 -mmacosx-version-min=${DEPLOYMENT_TARGET}" \
  --extra-libs="-L${LIB_PATH_X86_64} -lvorbisenc -lvorbis -logg" \
  ${COMMON_FLAGS} --enable-ffprobe

echo "Building for x86_64..."
make -j$(sysctl -n hw.ncpu)

echo "Installing for x86_64..."
make install

echo "Checking x86_64 binary dependencies:"
otool -L "${INSTALL_DIR_X86_64}/bin/ffmpeg"
otool -L "${INSTALL_DIR_X86_64}/bin/ffprobe"

# IMPORTANT: Do not run 'make distclean' here, it will wipe the source tree
# needed for the ARM64 build.

echo "-------------------------------------"
echo "Starting build for ARM64..."
echo "-------------------------------------"

# Need to clean previous build objects before re-configuring for new arch
make clean

PKG_CONFIG_PATH="/opt/homebrew/lib/pkgconfig" arch -arm64 ./configure \
  --prefix="${INSTALL_DIR_ARM64}" \
  --enable-cross-compile \
  --arch=arm64 \
  --cc='clang -arch arm64' \
  --extra-cflags="-arch arm64 -mmacosx-version-min=${DEPLOYMENT_TARGET}" \
  --extra-ldflags="-arch arm64 -mmacosx-version-min=${DEPLOYMENT_TARGET}" \
  --extra-libs="-L${LIB_PATH_ARM64} -lvorbisenc -lvorbis -logg" \
  ${COMMON_FLAGS} --enable-ffprobe

echo "Building for ARM64..."
make -j$(sysctl -n hw.ncpu)

echo "Installing for ARM64..."
make install

echo "Checking ARM64 binary dependencies:"
otool -L "${INSTALL_DIR_ARM64}/bin/ffmpeg"
otool -L "${INSTALL_DIR_ARM64}/bin/ffprobe"

echo "-------------------------------------"
echo "Creating Universal Binaries..."
echo "-------------------------------------"

lipo -create -output "${UNIVERSAL_DIR}/ffmpeg" \
  "${INSTALL_DIR_X86_64}/bin/ffmpeg" \
  "${INSTALL_DIR_ARM64}/bin/ffmpeg"

lipo -create -output "${UNIVERSAL_DIR}/ffprobe" \
  "${INSTALL_DIR_X86_64}/bin/ffprobe" \
  "${INSTALL_DIR_ARM64}/bin/ffprobe"

echo "Universal binaries created in ${UNIVERSAL_DIR}"
echo "Verifying universal binaries..."

echo "--- ffmpeg ---"
lipo -info "${UNIVERSAL_DIR}/ffmpeg"
file "${UNIVERSAL_DIR}/ffmpeg"

echo "--- ffprobe ---"
lipo -info "${UNIVERSAL_DIR}/ffprobe"
file "${UNIVERSAL_DIR}/ffprobe"

echo "-------------------------------------"
echo "Build successful!"
echo "-------------------------------------"

# The trap will automatically run on exit to restore libraries.
# Final cleanup of the source tree.
make distclean 2>/dev/null || true
