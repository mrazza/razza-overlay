# Copyright 2027 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop xdg

MY_P="Godot_v${PV}-stable_mono_linux_x86_64"

DESCRIPTION="Multi-platform 2D and 3D game engine with .NET (C#) support (prebuilt binary)"
HOMEPAGE="https://godotengine.org/"
SRC_URI="https://github.com/godotengine/godot-builds/releases/download/${PV}-stable/${MY_P}.zip"
S="${WORKDIR}/${MY_P}"

LICENSE="MIT Apache-2.0 BSD Boost-1.0 CC0-1.0 Unlicense ZLIB CC-BY-4.0 OFL-1.1"
SLOT="0"
KEYWORDS="~amd64"
IUSE="alsa +dbus +fontconfig pulseaudio speech +udev +vulkan wayland"

RESTRICT="strip"

# Official upstream Linux builds statically link C++ and thirdparty libs,
# and dlopen system libraries at runtime (via sowrap).
RDEPEND="
	!dev-games/godot
	!dev-games/godot-dotnet
	app-misc/ca-certificates
	media-libs/libglvnd
	virtual/dotnet-sdk:10.0
	x11-libs/libX11
	x11-libs/libXcursor
	x11-libs/libXext
	x11-libs/libXi
	x11-libs/libXinerama
	x11-libs/libXrandr
	x11-libs/libXrender
	x11-libs/libxkbcommon
	alsa? ( media-libs/alsa-lib )
	dbus? ( sys-apps/dbus )
	fontconfig? ( media-libs/fontconfig )
	pulseaudio? ( media-libs/libpulse )
	speech? ( app-accessibility/speech-dispatcher )
	udev? ( virtual/udev )
	vulkan? ( media-libs/vulkan-loader[X,wayland?] )
	wayland? (
		dev-libs/wayland
		gui-libs/libdecor
	)
"
BDEPEND="app-arch/unzip"

QA_PREBUILT="*"

src_install() {
	local instdir="/opt/${PN}"

	exeinto "${instdir}"
	newexe "Godot_v${PV}-stable_mono_linux.x86_64" godot

	insinto "${instdir}"
	doins -r GodotSharp

	dosym -r "${instdir}/godot" /usr/bin/godot

	make_desktop_entry --eapi9 godot \
		-a "%f" \
		-d "org.godotengine.Godot" \
		-n "Godot Engine" \
		-i "godot" \
		-c "Development;IDE" \
		-e "GenericName=Libre game engine" \
		-e "Keywords=game development;development;IDE;game engine;" \
		-e "MimeType=application/x-godot-project;" \
		-e "StartupWMClass=Godot"
}
