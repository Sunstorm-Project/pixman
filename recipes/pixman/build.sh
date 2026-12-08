PKG_CODE="SSTpixm"
VERSION="0.46.4"
URL="https://cairographics.org/releases/pixman-${VERSION}.tar.gz"
SHA256="d09c44ebc3bd5bee7021c79f922fe8fb2fb57f7320f55e97ff9914d2346a591c"

build_pixman() {
    banner "Building: pixman ${VERSION}"
    local staging_destination="${STAGING}/pixman"
    local source_directory="${WORK}/pixman-${VERSION}"
    rm -rf "$staging_destination" "${source_directory}"

    download "${URL}" "${SOURCES}/pixman-${VERSION}.tar.gz"
    verify_sha256 "${SOURCES}/pixman-${VERSION}.tar.gz" "${SHA256}"
    cd "$WORK" && tar xf "${SOURCES}/pixman-${VERSION}.tar.gz"

    # pixman 0.44+ is meson-only. std_meson_build handles the
    # SPARC Solaris 7 cross-file, -Dc_args/-Dcpp_args/-Dc_link_args
    # for COMMON_CFLAGS + COMMON_LDFLAGS, and ninja build/install.
    # Option translation:
    #   --disable-static → -Ddefault_library=shared (already default)
    #   --disable-gtk    → -Dgtk=disabled
    # pixman has various CPU-optimization feature flags; leave at
    # auto so meson picks SPARC-appropriate ones (probably none).
    # Note: std_meson_build already passes --default-library=shared,
    # so we must not also pass -Ddefault_library=shared (meson errors
    # on the duplicate).
    std_meson_build pixman "${source_directory}" "$staging_destination" \
        -Dgtk=disabled \
        -Dtests=disabled \
        -Ddemos=disabled

    # Stage for downstream (cairo needs pixman)
    cp -rP "${staging_destination}${PREFIX}/lib"/libpixman*.so* "${SYSROOT}${PREFIX}/lib/" 2>/dev/null || true
    cp -r  "${staging_destination}${PREFIX}/include"/* "${SYSROOT}${PREFIX}/include/" 2>/dev/null || true
    mkdir -p "${SYSROOT}${PREFIX}/lib/pkgconfig"
    cp "${staging_destination}${PREFIX}/lib/pkgconfig"/pixman*.pc \
        "${SYSROOT}${PREFIX}/lib/pkgconfig/" 2>/dev/null || true

    pkg_staging "${PKG_CODE}" "${VERSION}" "${staging_destination}" "${PACKAGES_DIR}/pixman"
}
