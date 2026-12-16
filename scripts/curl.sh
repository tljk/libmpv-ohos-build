#!/bin/bash

set -eu

ROOT_DIR=$(cd $(dirname "$0")/..; pwd)

. $ROOT_DIR/env.sh

pushd $ROOT_DIR/libmpv/curl

if [ "$1" == "build" ]; then
	echo -e "\nBuilding curl..."
elif [ "$1" == "clean" ]; then
	rm -rf .build
	exit 0
else
	exit 1
fi

mkdir -p .build
cd .build

cmake -L \
  -DCMAKE_TOOLCHAIN_FILE=$OHOS_NDK_HOME/native/build/cmake/ohos.toolchain.cmake \
  -DBUILD_SHARED_LIBS=OFF \
  -DCMAKE_INSTALL_PREFIX=$DEST \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_SKIP_RPATH=TRUE \
  -DBUILD_CURL_EXE=OFF \
  -DBUILD_TESTING=OFF \
  -DCURL_USE_OPENSSL=OFF \
  -DCURL_USE_MBEDTLS=ON \
  -DCURL_CA_PATH=/etc/security/certificates \
  -DUSE_NGHTTP2=ON \
  -DCURL_USE_LIBPSL=OFF \
  -DMBEDTLS_INCLUDE_DIR=$DEST/include \
  -DMBEDTLS_LIBRARY=$DEST/lib/libmbedtls.a \
  -DMBEDX509_LIBRARY=$DEST/lib/libmbedx509.a \
  -DMBEDCRYPTO_LIBRARY=$DEST/lib/libmbedcrypto.a \
  -DCMAKE_REQUIRE_FIND_PACKAGE_NGHTTP2=ON \
  -DOHOS_STL=c++_shared \
  -GNinja \
  ..
ninja -j$CORES
ninja install

# OHOS provides -lz (already in Libs), but no zlib.pc.
sed -i.bak 's/^Requires: zlib,/Requires: /' $DEST/lib/pkgconfig/libcurl.pc
rm $DEST/lib/pkgconfig/libcurl.pc.bak

popd
