PKG_NAME="chromium-debs"
PKG_VERSION="67c26ca266223d08fab44e20d465109414df21eb"
PKG_SHA256="d2687db8d77c77bf80facb4536282770d0534930ce243957a4db0f1f52aeb73b"
PKG_SOURCE_DIR="${PKG_NAME}-${PKG_VERSION}*"
PKG_SITE="$GITHUB_URL/numbqq/${PKG_NAME}"
PKG_URL="$PKG_SITE/archive/$PKG_VERSION.tar.gz"
PKG_ARCH="aarch64"
PKG_LICENSE="GPL"
PKG_SHORTDESC="chromium packages"
PKG_SOURCE_NAME="${PKG_NAME}-${PKG_VERSION}.tar.gz"
PKG_NEED_BUILD="NO"


make_target() (
	local vendor_dir="$PWD/$DISTRIB_RELEASE/$DISTRIB_ARCH/${VENDOR,,}"
	local stage part deb
	local -a assembled=()
	local LC_ALL=C

	[ -f "$vendor_dir/SHA256SUMS.split" ] || exit 0
	stage=$(mktemp -d "$vendor_dir/.assemble.XXXXXX") || exit 1
	trap 'rm -rf -- "$stage"' EXIT

	for part in "$vendor_dir"/*.deb.part00; do
		[ -f "$part" ] || exit 1
		deb=${part%.part00}
		cat -- "$deb".part[0-9][0-9] > "$stage/${deb##*/}" || exit 1
		assembled+=("$stage/${deb##*/}")
	done
	for deb in "$vendor_dir"/*.deb; do
		[ -f "$deb" ] || continue
		[ -f "$stage/${deb##*/}" ] || ln -s -- "$deb" "$stage/" || exit 1
	done

	(cd "$stage" && sha256sum --check --strict "$vendor_dir/SHA256SUMS.split") || exit 1
	mv -- "${assembled[@]}" "$vendor_dir/"
)

makeinstall_target() {
	mkdir -p $BUILD_DEBS/$VERSION/$KHADAS_BOARD/${DISTRIBUTION}-${DISTRIB_RELEASE}/chromium-debs
	# Remove old debs
	rm -rf $BUILD_DEBS/$VERSION/$KHADAS_BOARD/${DISTRIBUTION}-${DISTRIB_RELEASE}/chromium-debs/*
	cp ${DISTRIB_RELEASE}/${DISTRIB_ARCH}/*.deb $BUILD_DEBS/$VERSION/$KHADAS_BOARD/${DISTRIBUTION}-${DISTRIB_RELEASE}/chromium-debs 2> /dev/null || \
	cp ${DISTRIB_RELEASE}/${DISTRIB_ARCH}/${VENDOR,,}/*.deb $BUILD_DEBS/$VERSION/$KHADAS_BOARD/${DISTRIBUTION}-${DISTRIB_RELEASE}/chromium-debs 2> /dev/null || \
	cp -rf ${DISTRIB_RELEASE}/${DISTRIB_ARCH}/${KHADAS_BOARD}/${LINUX}/* $BUILD_DEBS/$VERSION/$KHADAS_BOARD/${DISTRIBUTION}-${DISTRIB_RELEASE}/chromium-debs
}
