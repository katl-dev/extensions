#!/bin/sh
# Provisional build contract: SOURCE_DIR is the unpacked `source` input and
# DESTDIR the root the SDK turns into the bundle. Runs in the SDK's network-less
# sandbox.
set -eu

cd "${SOURCE_DIR:?}"

# libssh only serves RPKI over SSH, which would add a dependency for a feature
# the supported routing journeys do not use.
./configure \
	--prefix=/opt/katl/bird \
	--sbindir=/opt/katl/bird/bin \
	--sysconfdir=/etc/bird \
	--runstatedir=/run \
	--disable-libssh
make -j"$(nproc)"
make DESTDIR="${DESTDIR:?}" install

# The tarball has no separate licence file; README states the terms.
install -D -m 0644 README "${DESTDIR}/opt/katl/bird/share/licenses/README"
