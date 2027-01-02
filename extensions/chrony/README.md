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
| `/etc/chrony/chrony.conf` | settings without time servers, which `configuration:` replaces |
| `chronyd.service` | the daemon, started with `-s` as a dynamic user with `CAP_SYS_TIME` |
| `chrony-wait.service` | pulled in by `chronyd.service`; holds `time-sync.target` until the clock is synchronised, and fails after 180 seconds |

The recipe declares `replacesUnits: [systemd-timesyncd.service]`, so KatlOS
masks that service while the extension is selected.

## On a node

The extension names no time servers. Select the bundle, give it your servers and
name its daemon as the time provider, on the node or in `spec.defaults`:

```yaml
systemExtensions:
  - bundle: ghcr.io/katl-dev/extensions/chrony:4.9-katl.1
    configuration:
      files:
        - path: /etc/chrony/chrony.conf
          content: |
            server ntp1.example.net iburst
            server ntp2.example.net iburst
            driftfile /var/lib/chrony/drift
            makestep 1.0 3
            rtcsync
            cmdport 0
timeSync:
  provider: chronyd.service
```

Without a `server`, `pool`, `peer`, `refclock`, `sourcedir` or `local` line,
counting included files, `chronyd.service` fails to start and logs what to add.
`katlctl cluster apply` then fails and keeps the previous selection. A node
installed or upgraded with such a selection still boots, without time
synchronisation, and `katlctl node status` warns that `chronyd.service` has
failed; `katlctl system-extension status` shows the logged line.

`timeSync.provider` needs a KatlOS release that has it
([katl-dev/katl#2123](https://github.com/katl-dev/katl/issues/2123)). No
`enabledUnits` or `maskedUnits` entry is needed. If the configuration masks
`systemd-timesyncd.service` for an earlier chrony bundle, remove that entry
when you select this one.

Do not mark either unit required for boot health: an unreachable time server
would fail the boot.

## Drift file and clock floor

The default `chrony.conf` sets `driftfile /var/lib/chrony/drift`, in the
unit's `StateDirectory`, which persists across reboots. A `chrony.conf`
supplied through `configuration:` must keep that line. The file holds two
things that `chronyd` uses at its next start:

- The frequency correction. A node that forgets it at every boot can drift
  past a clock skew limit, such as Ceph's 50 ms, while `chronyd` measures it
  again.
- A clock floor. With `-s`, `chronyd` moves a clock that is behind the file's
  modification time forward to it, which covers a node whose real-time clock
  is missing or wrong.

`chronyd` writes the file when it stops, and at most once an hour while it
updates the clock. After a power loss the floor is therefore the last hourly
write. `rtcsync`, which has the kernel copy the synchronised time to the
real-time clock, works alongside both.

The unit gives `chronyd` no access to the real-time clock device, so `-s`
relies on the drift file.

## Licence

chrony is GPL-2.0-only. Its `COPYING` is installed under
`/opt/katl/chrony/share/licenses`, and the pinned source URL and digest
identify the corresponding source.
