# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8
PYTHON_COMPAT=( python3_{10..15} )
inherit autotools linux-info python-single-r1

DESCRIPTION="IPsec-based VPN"
HOMEPAGE="https://strongswan.org/"
SRC_URI="https://download.strongswan.org/strongswan-${PV}.tar.bz2"

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="~amd64 ~x86"
IUSE="cluster dhcp files ikev1 +ikev2 ldap legacy networkmanager +resolved smartcard selinux sqlite tpm"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"

DEPEND="
	acct-user/ipsec
	dev-libs/openssl
	sys-libs/libcap
	sys-libs/glibc
	net-misc/curl
	sys-apps/systemd
	ldap? ( net-nds/openldap )
	networkmanager? ( net-misc/networkmanager )
	sqlite? ( dev-db/sqlite:3 )
"
# charon runs as user "ipsec": systemd-resolved authorizes the DNS changes of
# the resolved plugin via polkit (rule installed below)
RDEPEND="
	${DEPEND}
	resolved? ( sys-auth/polkit )
"
# Python generates the config snippets and strongswan.conf(5) from conf/*.opt,
# which is needed because the patch adds conf/plugins/resolved.opt
BDEPEND="
	${PYTHON_DEPS}
	virtual/pkgconfig
"

PATCHES=(
	"${FILESDIR}/${P}-resolved-plugin.patch"
)

S="${WORKDIR}/strongswan-${PV}"
CONFIG_CHECK="XFRM_USER XFRM_MIGRATE IP_ADVANCED_ROUTER
              IP_MULTIPLE_TABLES INET_AH INET_ESP INET_IPCOMP IPV6
              INET6_AH INET6_ESP INET6_IPCOMP IPV6_MULTIPLE_TABLES
              NETFILTER NETFILTER_XTABLES NETFILTER_XT_MATCH_POLICY"

pkg_setup() {
	linux-info_pkg_setup
	python-single-r1_pkg_setup
}

src_prepare() {
	default
	# the patch changes configure.ac and Makefile.am files
	eautoreconf
}

src_configure() {
	local my_econf_args=(
		--with-capabilities=libcap
		--with-user=ipsec
		--with-group=ipsec
		--enable-counters
		--enable-farp
		--enable-lookip
		--enable-curl
		--enable-cmd
		--enable-systemd
		--enable-pkcs12
		--enable-eap-sim
		--enable-eap-sim-file
		--enable-eap-sim-pcsc
		--enable-eap-aka
		--enable-eap-aka-3gpp
		--enable-eap-aka-3gpp2
		--enable-eap-simaka-sql
		--enable-eap-simaka-pseudonym
		--enable-eap-simaka-reauth
		--enable-eap-identity
		--enable-eap-md5
		--enable-eap-gtc
		--enable-eap-mschapv2
		--enable-eap-tls
		--enable-eap-ttls
		--enable-eap-peap
		--enable-eap-tnc
		--enable-eap-dynamic
		--enable-eap-radius
		--enable-radattr
		$(use_enable cluster ha)
		$(use_enable dhcp)
		$(use_enable files)
		$(use_enable ikev1)
		$(use_enable ikev2)
		$(use_enable ldap)
		$(use_enable legacy stroke)
		$(use_enable networkmanager nm)
		# systemd-resolved plugin replaces the resolvconf based resolve plugin
		$(use_enable resolved)
		$(usex resolved --disable-resolve --enable-resolve)
		$(use_enable smartcard pkcs11)
		$(use_enable selinux)
		$(use_enable sqlite)
		$(use_enable tpm)
	)

	econf "${my_econf_args[@]}"
}

src_install() {
	default
	if use resolved; then
		# allow charon (user ipsec) to configure DNS via systemd-resolved
		insinto /usr/share/polkit-1/rules.d
		newins "${FILESDIR}"/strongswan-resolved.rules 50-strongswan-resolved.rules
	fi
}

pkg_postinst() {
	if use resolved && [[ -e ${EROOT}/etc/strongswan.d/charon/resolve.conf ]]; then
		elog "The resolve plugin is no longer built. You may remove the stale"
		elog "${EROOT}/etc/strongswan.d/charon/resolve.conf"
	fi
}
