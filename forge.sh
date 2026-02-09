#!/bin/bash
# forge.sh <package_name>
# handles -march= / -mtune= architecture-specific distribution
# TODO set -euxo nounset -o pipefail
PACKAGE=$1
ARCH=$(uname -m)
PROFILE="/profiles/golden/$ARCH/$PACKAGE.afdo"

if [ ! -f "$PROFILE" ]; then
    echo "❌ No golden profile found for $PACKAGE at $PROFILE"
    exit 1
fi

echo "🔨 Forging Optimized $PACKAGE..."

# 1. Get Source
apt-get update
apt-get source "$PACKAGE"
cd "${PACKAGE}-"* # 2. Inject the AutoFDO flags into the Debian build system
export DEB_CFLAGS_APPEND="-fauto-profile=$PROFILE -fprofile-correction"
export DEB_CXXFLAGS_APPEND="-fauto-profile=$PROFILE -fprofile-correction"

# 3. Build the package
# -us -uc skips GPG signing (we do that in the PPA repo later)
# -b is binary-only
dpkg-buildpackage -us -uc -b

# 4. Move result to staging
mv ../*.deb /staging/
echo "✅ $PACKAGE forged successfully."
