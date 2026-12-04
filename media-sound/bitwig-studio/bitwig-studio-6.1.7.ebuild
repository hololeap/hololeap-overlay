# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

# This ebuild was generated in part by Claude Code

EAPI=8

inherit desktop unpacker xdg

DESCRIPTION="Music production and performance system"
HOMEPAGE="https://www.bitwig.com"
# Redirects to a short-lived signed URL on downloads-secure.bitwig.com.
SRC_URI="https://www.bitwig.com/dl/Bitwig%20Studio/${PV}/installer_linux/ -> ${P}.deb"
S="${WORKDIR}"

LICENSE="Bitwig-EULA"
SLOT="0"
KEYWORDS="-* ~amd64"
IUSE="abi_x86_32 cpu_flags_x86_avx2 +jack +pipewire"
# The audio engine and plugin hosts only come in AVX2 builds.
REQUIRED_USE="cpu_flags_x86_avx2"
RESTRICT="bindist mirror strip"

# Libraries taken from the NEEDED entries of the bundled ELF objects, plus
# what the control file lists. The engine dlopen()s libjack. The 32-bit
# plugin host also needs the 32-bit gcc runtime (libstdc++, libatomic).
RDEPEND="
	app-accessibility/at-spi2-core:2
	dev-libs/expat
	dev-libs/glib:2
	media-libs/alsa-lib
	media-libs/fontconfig
	media-libs/freetype
	media-libs/harfbuzz
	media-libs/libglvnd[X]
	media-libs/vulkan-loader
	virtual/libudev
	virtual/zlib
	x11-libs/cairo[X,glib]
	x11-libs/gdk-pixbuf:2
	x11-libs/gtk+:3[X]
	x11-libs/libX11
	x11-libs/libXcursor
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXi
	x11-libs/libXrender
	x11-libs/libXtst
	x11-libs/libxcb
	x11-libs/libxkbcommon[X]
	x11-libs/pango
	x11-libs/pixman
	x11-libs/xcb-util
	x11-libs/xcb-util-wm
	x11-misc/xdg-utils
	abi_x86_32? (
		x11-libs/libX11[abi_x86_32]
		x11-libs/libxcb[abi_x86_32]
		x11-libs/libxkbcommon[abi_x86_32]
		x11-libs/xcb-util[abi_x86_32]
		x11-libs/xcb-util-wm[abi_x86_32]
	)
	jack? ( virtual/jack )
	pipewire? ( media-video/pipewire )
"

QA_PREBUILT="opt/${PN}/*"

src_install() {
	local app=opt/${PN}

	if ! use abi_x86_32; then
		rm "${app}"/bin/BitwigPluginHost-X86-AVX2 || die
	fi
	if ! use pipewire; then
		rm "${app}"/lib/audio-host-api-plugins/PipeWireAudioHostApiPlugin.so || die
	fi

	# Upstream's launcher and /usr/bin symlink hardcode /opt/bitwig-studio.
	# Use cp rather than doins so the executable bits are preserved.
	mkdir -p "${ED}"/opt || die
	cp -r "${app}" "${ED}"/opt || die

	dosym -r /${app}/${PN} /usr/bin/${PN}

	domenu usr/share/applications/com.bitwig.BitwigStudio.desktop

	local size
	for size in 48 128; do
		doicon -s ${size} usr/share/icons/hicolor/${size}x${size}/apps/com.bitwig.BitwigStudio.png
	done
	doicon -s scalable usr/share/icons/hicolor/scalable/apps/com.bitwig.BitwigStudio.svg
	doicon -s scalable -c mimetypes usr/share/icons/hicolor/scalable/mimetypes/*.svg

	insinto /usr/share/mime/packages
	doins usr/share/mime/packages/com.bitwig.BitwigStudio.xml

	insinto /usr/share/metainfo
	doins usr/share/metainfo/com.bitwig.BitwigStudio.appdata.xml
}
