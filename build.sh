#!/bin/bash
#
# Build script for synex-zfsbootmenu package
#

set -e

# Always run from this script directory.
cd "$(dirname "$0")"

PACKAGE_NAME="synex-zfsbootmenu"
VERSION="$(dpkg-parsechangelog -S Version)"
ARCHITECTURE="amd64"

SOURCE_TARBALL="../${PACKAGE_NAME}_${VERSION}.tar.gz"
DEB_FILE="../${PACKAGE_NAME}_${VERSION}_${ARCHITECTURE}.deb"

echo "========================================="
echo " Building ${PACKAGE_NAME} ${VERSION}"
echo "========================================="
echo ""

echo "[1/6] Validating source tree..."

if [ "$(dpkg --print-architecture)" != "${ARCHITECTURE}" ]; then
    echo "ERROR: ${PACKAGE_NAME} must be built on ${ARCHITECTURE}."
    exit 1
fi

if find . \
    -type f \
    \( -iname '*.efi' -o -iname '*.efi.signed' \) \
    -print \
    | grep -q .
then
    echo "ERROR: EFI binary found inside the source tree."
    echo "The Synex package must not redistribute the upstream ZFSBootMenu EFI image."
    exit 1
fi

sh -n debian/preinst
sh -n debian/postinst
sh -n debian/postrm

dpkg-parsechangelog >/dev/null

echo "[2/6] Cleaning previous builds..."

rm -rf \
    debian/.debhelper \
    debian/${PACKAGE_NAME} \
    debian/tmp \
    debian/files \
    debian/*.debhelper* \
    debian/*.substvars

rm -f \
    "../${PACKAGE_NAME}_${VERSION}_${ARCHITECTURE}.deb" \
    "../${PACKAGE_NAME}_${VERSION}_${ARCHITECTURE}.buildinfo" \
    "../${PACKAGE_NAME}_${VERSION}_${ARCHITECTURE}.changes" \
    "../${PACKAGE_NAME}_${VERSION}.dsc" \
    "../${PACKAGE_NAME}_${VERSION}.tar.gz" \
    "../${PACKAGE_NAME}_${VERSION}.tar.xz"

echo "[3/6] Setting execution permissions..."

chmod 0755 build.sh
chmod 0755 debian/rules
chmod 0755 debian/preinst
chmod 0755 debian/postinst
chmod 0755 debian/postrm

echo "[4/6] Creating source tarball..."

tar \
    --exclude-vcs \
    --exclude='./debian/.debhelper' \
    --exclude="./debian/${PACKAGE_NAME}" \
    --exclude='./debian/tmp' \
    --exclude='./debian/files' \
    --exclude='./debian/*.substvars' \
    --exclude='./debian/*.debhelper*' \
    --transform "s#^\.#${PACKAGE_NAME}-${VERSION}#" \
    -czf "${SOURCE_TARBALL}" \
    .

echo "Source created: ${SOURCE_TARBALL}"
ls -lh "${SOURCE_TARBALL}"

echo ""
echo "[5/6] Building Debian package..."

dpkg-buildpackage \
    -b \
    -us \
    -uc

echo ""
echo "[6/6] Validating completed package..."
echo ""

if [ ! -f "${DEB_FILE}" ]; then
    echo "ERROR: Package file not found:"
    echo "  ${DEB_FILE}"
    exit 1
fi

if dpkg-deb -c "${DEB_FILE}" \
    | grep -qi 'VMLINUZ\.EFI'
then
    echo "ERROR: The completed Debian package contains a ZFSBootMenu EFI image."
    exit 1
fi

echo "Confirmed: no ZFSBootMenu EFI image is embedded in the package."
echo ""

echo "Package created:"
echo "  ${DEB_FILE}"
echo ""

ls -lh \
    "${DEB_FILE}" \
    "${SOURCE_TARBALL}"

echo ""
echo "Package contents:"
dpkg-deb -c "${DEB_FILE}"

echo ""
echo "Package metadata:"
dpkg-deb -I "${DEB_FILE}" \
    | sed -n '1,50p'

echo ""
echo "To install:"
echo "  sudo apt install ./${DEB_FILE}"
echo ""
echo "To reinstall:"
echo "  sudo apt install --reinstall ./${DEB_FILE}"
echo ""
