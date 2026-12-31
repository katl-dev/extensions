# chrony

[chrony](https://chrony-project.org/) keeps a node's clock synchronised, in
place of `systemd-timesyncd`.

## Source and build

The entry in the `versions:` list of `recipe.yaml` pins the upstream release
tarball by SHA-256. Upstream signs each release; check the signature when
moving the pin.

`build.sh` compiles it for `/opt/katl/chrony`. The programs link only against
glibc. NTS needs libraries that this recipe does not bundle yet, so NTS is not
available.

## What it ships

| Path | Content |
| --- | --- |
| `/opt/katl/chrony` | `sbin/chronyd`, `bin/chronyc`, man pages and licence |
| `/usr/bin/chronyc` | command entry |
| `/etc/chrony/chrony.conf` | default configuration, which `configuration:` can replace |
| `chronyd.service` | the daemon, as a dynamic user with `CAP_SYS_TIME` |
| `chrony-wait.service` | active once the clock is synchronised; fails after 180 seconds |

## On a node

Enable `chronyd.service` and `chrony-wait.service`, and mask
`systemd-timesyncd.service` with `hostConfiguration.maskedUnits`. Do not mark
either unit required for boot health: an unreachable time server would fail the
boot.

## Licence

chrony is GPL-2.0-only. Its `COPYING` is installed under
`/opt/katl/chrony/share/licenses`, and the pinned source URL and digest
identify the corresponding source.
