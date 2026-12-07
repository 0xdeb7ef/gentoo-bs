# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop xdg

DESCRIPTION="A multiplayer environment for coding with agents and reviewing what they build"
HOMEPAGE="https://delta.dev"
SRC_URI="
	amd64? ( https://releases.delta.dev/releases/stable/${PV}/${PN%-bin}-linux-x86_64.tar.gz -> ${P}-amd64.tar.gz )
	arm64? ( https://releases.delta.dev/releases/stable/${PV}/${PN%-bin}-linux-aarch64.tar.gz -> ${P}-arm64.tar.gz )
"
S="${WORKDIR}/Delta"

LICENSE="
	EULA
"
SLOT="0"
KEYWORDS="-* amd64 arm64"
RESTRICT="mirror strip bindist"

# RDEPEND="!app-editors/zed"

src_prepare() {
	default

	sed "s|^Exec=delta|Exec=env DELTA_UPDATE_EXPLANATION=\"Please use Portage to update Delta.\" delta|g" \
		"${S}/share/applications/dev.zed.Delta.desktop" \
		> "${T}/dev.zed.Delta.desktop" || die
}

src_install() {
	if use amd64 || use arm64; then
		cd "${WORKDIR}/Delta" || die
	else
		die "Delta only supports amd64 and arm64"
	fi

	insinto "/opt/${PN}"
	doins -r bin lib || die
	fperms +x "/opt/${PN}/bin/delta" "/opt/${PN}/bin/delta-app"

	dosym -r "/opt/${PN}/bin/delta" "usr/bin/delta"
	dosym -r "/opt/${PN}/bin/delta-app" "usr/bin/delta-app"


	newicon -s 32 "share/icons/hicolor/32x32/apps/dev.zed.Delta.png" dev.zed.Delta.png
	newicon -s 64 "share/icons/hicolor/64x64/apps/dev.zed.Delta.png" dev.zed.Delta.png
	newicon -s 128 "share/icons/hicolor/128x128/apps/dev.zed.Delta.png" dev.zed.Delta.png
	newicon -s 256 "share/icons/hicolor/256x256/apps/dev.zed.Delta.png" dev.zed.Delta.png
	newicon -s 512 "share/icons/hicolor/512x512/apps/dev.zed.Delta.png" dev.zed.Delta.png
	newicon -s 1024 "share/icons/hicolor/1024x1024/apps/dev.zed.Delta.png" dev.zed.Delta.png
	domenu "${T}/dev.zed.Delta.desktop"
}

pkg_postinst() {
	xdg_pkg_postinst

	elog "Note about updating:"
	elog "Prebuilt Delta binaries come with auto-update enabled."
	elog "The ebuild makes effort to disable them by setting"
	elog "DELTA_UPDATE_EXPLANATION in the .desktop file."
}
