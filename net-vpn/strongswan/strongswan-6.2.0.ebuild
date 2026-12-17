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
IUSE="cluster dhcp files ikev1 +ikev2 ldap legacy networkmanager smartcard selinux sqlite tpm"

DEPEND="
	acct-user/ipsec
	dev-libs/openssl
	sys-libs/libcap
	sys-libs/glibc
	net-misc/curl
	sys-apps/systemd
	sys-libs/libcap
	ldap? ( net-nds/openldap )
	networkmanager? ( net-misc/networkmanager )
	sqlite? ( dev-db/sqlite:3 )
"
RDEPEND="${DEPEND}"
BDEPEND=""

S="${WORKDIR}/strongswan-${PV}"
CONFIG_CHECK="XFRM_USER XFRM_MIGRATE IP_ADVANCED_ROUTER
              IP_MULTIPLE_TABLES INET_AH INET_ESP INET_IPCOMP IPV6
              INET6_AH INET6_ESP INET6_IPCOMP IPV6_MULTIPLE_TABLES
              NETFILTER NETFILTER_XTABLES NETFILTER_XT_MATCH_POLICY"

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
		$(use_enable smartcard pkcs11)
		$(use_enable selinux)
		$(use_enable sqlite)
		$(use_enable tpm)
	)

	econf "${my_econf_args[@]}"
}
