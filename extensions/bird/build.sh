#!/bin/sh
# Provisional build contract: SOURCE_DIR is the unpacked `source` input and
# DESTDIR the root the SDK turns into the bundle. Runs in the SDK's network-less
# sandbox.
set -eu

cd "${SOURCE_DIR:?}"

# libssh only serves RPKI over SSH, which would add a dependency for a feature
# the supported routing journeys do not use.
# Make expands $$ to $, so the linker gets $ORIGIN.
./configure \
	LDFLAGS="-Wl,--enable-new-dtags,-rpath,'\$\$ORIGIN/../lib'" \
	--prefix=/opt/katl/bird \
	--sbindir=/opt/katl/bird/bin \
	--sysconfdir=/etc/bird \
	--runstatedir=/run \
	--disable-libssh
# birdc takes readline and terminfo from the SDK's static archives: neither
# library is part of the node ABI.
make -j"$(nproc)" CLIENT_LIBS="-l:libreadline.a -l:libtinfo.a"
make DESTDIR="${DESTDIR:?}" install

# The tarball has no separate licence file; README states the terms.
install -D -m 0644 README "${DESTDIR}/opt/katl/bird/share/licenses/README"
# The licences of what birdc links statically.
install -m 0644 /usr/share/licenses/readline/COPYING \
	"${DESTDIR}/opt/katl/bird/share/licenses/readline-COPYING"
install -m 0644 /usr/share/licenses/ncurses-base/COPYING \
	"${DESTDIR}/opt/katl/bird/share/licenses/ncurses-COPYING"

# make install also creates the run state directory and an example
# configuration, which is not the extension's to ship.
rm -r "${DESTDIR}/run" "${DESTDIR}/etc"
