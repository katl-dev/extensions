# BIRD

Upstream: https://bird.nic.cz, release `3.4.0`, built from source for
`x86_64`. The bundle tag is `3.4.0-katl.<revision>`.

## Inputs

The entry in the `versions:` list of `recipe.yaml` pins the upstream release
tarball by SHA-256. Upstream publishes neither a checksum nor a signature for
it, so the committed digest is the trust anchor.

## Layout

BIRD is configured with the prefix `/opt/katl/bird`, so everything it ships is
there. `/usr/bin/bird` and `/usr/bin/birdc` are command entries that link to
it, and the unit names the programs under the prefix.

## Licence

BIRD is GPL-2.0-or-later; its `README` states the terms and is installed under
`/opt/katl/bird/share/licenses`. The tarball has no separate licence text. The
pinned source URL and digest identify the corresponding source.

`birdc` links GNU Readline (GPL-3.0-or-later) and ncurses statically from the
extension SDK, so that binary is distributed under GPL-3.0-or-later. Both
licence texts are installed beside BIRD's. Their corresponding source is the
Fedora source packages of the versions in the SDK image that the bundle records.

## Open items

- `build` and its `SOURCE_DIR` and `DESTDIR` contract are provisional until
  katl-dev/katl#1173 and #1175 define them.
- The recipe needs an extension SDK with `flex`, `bison`, `m4` and the readline
  and ncurses static libraries (katl-dev/katl#2226). It has been built with a
  local SDK only.
- The unit reads `/etc/bird/bird.conf`, because the ABI allows an extension's
  own configuration only under `/etc/<id>`. The legacy in-tree extension read
  `/etc/bird.conf`, so a configuration moves when an operator replaces one with
  the other.
- The unit grants `CAP_NET_ADMIN` and `CAP_NET_BIND_SERVICE` to a dynamic user,
  as the BIRD contract in katl-dev/katl lists them, and has not run.
