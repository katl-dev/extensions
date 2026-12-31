#!/bin/sh
# SOURCE_DIR is the unpacked `source` input and DESTDIR the root that the SDK
# turns into the bundle. Runs in the SDK's network-less sandbox.
set -eu

cd "${SOURCE_DIR:?}"

# NTS, stronger hashes, seccomp, libcap, privilege dropping and line editing are
# off, so that the programs need no library beyond glibc. systemd runs chronyd
# as an unprivileged user with the one capability that it needs.
./configure \
	--prefix=/opt/katl/chrony \
	--sysconfdir=/etc/chrony \
	--chronyrundir=/run/chrony \
	--chronyvardir=/var/lib/chrony \
	--with-pidfile=/run/chrony/chronyd.pid \
	--without-editline \
	--disable-nts \
	--disable-sechash \
	--without-libcap \
	--disable-privdrop \
	--without-seccomp
# Katl requires a RUNPATH to the prefix's lib on every dynamic program. It is
# given to make, because configure would expand it.
make -j"$(nproc)" LDFLAGS="-pie -Wl,-z,relro,-z,now,--enable-new-dtags,-rpath,'\$\$ORIGIN/../lib'"
make DESTDIR="${DESTDIR:?}" install

# The install creates the state and configuration directories, which systemd
# and the recipe's rootfs/ provide.
rmdir "${DESTDIR}/var/lib/chrony" "${DESTDIR}/var/lib" "${DESTDIR}/var" \
	"${DESTDIR}/etc/chrony" "${DESTDIR}/etc"

install -D -m 0644 COPYING "${DESTDIR}/opt/katl/chrony/share/licenses/COPYING"
