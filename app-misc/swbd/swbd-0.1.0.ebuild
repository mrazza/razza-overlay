# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DOTNET_PKG_COMPAT="10.0"
NUGETS="
	microsoft.extensions.configuration.abstractions@11.0.1
	microsoft.extensions.configuration.binder@11.0.1
	microsoft.extensions.configuration@11.0.1
	microsoft.extensions.dependencyinjection.abstractions@11.0.1
	microsoft.extensions.dependencyinjection@11.0.1
	microsoft.extensions.logging.abstractions@11.0.1
	microsoft.extensions.logging.configuration@11.0.1
	microsoft.extensions.logging.console@11.0.1
	microsoft.extensions.logging@11.0.1
	microsoft.extensions.options.configurationextensions@11.0.1
	microsoft.extensions.options@11.0.1
	microsoft.extensions.primitives@11.0.1
	system.commandline@3.0.1
	system.diagnostics.diagnosticsource@11.0.1
	system.io.pipelines@11.0.1
	system.text.encodings.web@11.0.1
	system.text.json@11.0.1
"

inherit dotnet-pkg

DESCRIPTION="Plugin-driven global hotkey daemon for Linux (Wayland/X11 via evdev)"
HOMEPAGE="https://github.com/mrazza/swbd"
SRC_URI="https://github.com/mrazza/${PN}/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz
	${NUGET_URIS}"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64"
IUSE="+exec +ts6"
RESTRICT="test"

DOTNET_PKG_PROJECTS=( "src/Switchboard.Daemon/Switchboard.Daemon.csproj" )
DOCS=( README.md docs/config.example.json )

src_prepare() {
	dotnet-pkg_src_prepare

	local csproj="src/Switchboard.Daemon/Switchboard.Daemon.csproj"

	# StagePluginsAfterBuild/Publish copy unrelated outputs into plugins/ when
	# dotnet build --output is used; we stage enabled plugins in src_install.
	sed -i '/<Target Name="StagePluginsAfterBuild"/,/<\/Target>/d' "${csproj}" || die
	sed -i '/<Target Name="StagePluginsAfterPublish"/,/<\/Target>/d' "${csproj}" || die

	use exec || sed -i '/Switchboard\.Plugins\.Exec\.csproj/d' "${csproj}" || die
	use ts6 || sed -i '/Switchboard\.Plugins\.Ts6\.csproj/d' "${csproj}" || die
}

src_configure() {
	dotnet-pkg-base_info

	# Restore only the daemon project (transitively restores plugins and libs)
	# so Switchboard.Tests is not restored offline via Switchboard.sln.
	dotnet-pkg_foreach-project \
		dotnet-pkg-base_restore "${DOTNET_PKG_RESTORE_EXTRA_ARGS[@]}"
}

src_install() {
	local plugin
	for plugin in exec ts6; do
		if use "${plugin}"; then
			local dir="${DOTNET_PKG_OUTPUT}/plugins/${plugin}"
			local asm="Switchboard.Plugins.${plugin^}"
			mkdir -p "${dir}" || die
			mv "${DOTNET_PKG_OUTPUT}/${asm}.dll" "${DOTNET_PKG_OUTPUT}/${asm}.deps.json" "${dir}/" || die
		fi
	done

	dotnet-pkg-base_install
	dotnet-pkg-base_dolauncher "/usr/share/${P}/${PN}" "${PN}"

	einstalldocs
	docinto udev
	dodoc docs/udev/99-switchboard-uinput.rules
	docinto systemd
	dodoc docs/systemd/switchboard.service
	docinto openrc
	dodoc docs/openrc/switchboard
	docinto openrc/user
	dodoc docs/openrc/user/switchboard
}

pkg_postinst() {
	elog "To monitor global input events, add your user to the 'input' group:"
	elog "  usermod -aG input <user>"
	elog "An example configuration is available at:"
	elog "  /usr/share/doc/${PF}/config.example.json"
	elog ""
	elog "udev rules and service files are not installed automatically."
	elog "Reference templates are provided under /usr/share/doc/${PF}/:"
	elog "  udev:        udev/99-switchboard-uinput.rules (optional, for key swallowing)"
	elog "  systemd:     systemd/switchboard.service (update ExecStart to /usr/bin/swbd)"
	elog "  OpenRC:      openrc/switchboard (update command to /usr/bin/swbd)"
	elog "  OpenRC user: openrc/user/switchboard"
}
