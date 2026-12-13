# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{11..14} )
inherit python-single-r1

if [[ ${PV} == 9999 ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com"
else
	SRC_URI="https://github.com{PV}.tar.gz -> algic_ibus-${PV}.tar.gz"
	KEYWORDS="~amd64 ~x86 ~arm64"
	S="${WORKDIR}/algic_ibus-${PV}"
fi

DESCRIPTION="Algonquian and Algic XKB keyboard symbol maps and user layout picker"
HOMEPAGE="https://github.com/necrose99/algic_ibus"
LICENSE="GPL-2"
SLOT="0"
IUSE="dialog skel"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"

RDEPEND="
	${PYTHON_DEPS}
	x11-misc/xkeyboard-config
	dialog? ( dev-util/dialog )
"

src_install() {
	insinto /usr/share/X11/xkb/symbols
	doins xkb/symbols/*

	insinto /usr/share/algic-xkb/symbols
	doins xkb/symbols/*

	insinto /usr/share/algic-xkb/rules
	doins xkb/rules/evdev.xml.*

	exeinto /usr/share/algic-xkb
	doexe xkb/do-fragment.py xkb/xkb-algic.sh
	dosym ../share/algic-xkb/xkb-algic.sh /usr/bin/xkb-algic

	if use skel; then
		insinto /etc/skel/.config/xkb/symbols
		doins xkb/symbols/*
	fi
}

pkg_postinst() {
	local sys_evdev="${EROOT}/usr/share/X11/xkb/rules/evdev.xml"
	if [[ -f "${sys_evdev}" ]]; then
		"${PYTHON}" "${EROOT}/usr/share/algic-xkb/do-fragment.py" \
			"${sys_evdev}" "${EROOT}"/usr/share/algic-xkb/rules/evdev.xml.*
	fi

	elog "Run 'xkb-algic' as any user to pick a dialect or deploy ~/.config/xkb."
}
