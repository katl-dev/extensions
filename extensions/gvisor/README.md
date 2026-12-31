# gVisor

Upstream: https://github.com/google/gvisor, release `20261123.2`, `x86_64`.
The extension version is the upstream release date and number; the bundle tag
is `20261123.2-katl.<revision>`.

## Inputs

The entry in the `versions:` list of `recipe.yaml` pins the upstream release
tarball and the `LICENSE` file at the release tag, each by SHA-256. Upstream
publishes only a SHA-512, which the pin's comment records and which matches the tarball.
Upstream does not sign the release, so the committed digest is the trust
anchor.

The tarball holds static executables only (`runsc`,
`containerd-shim-runsc-v1` and the `gvisor-bin` sidecars), so the recipe
needs no `build` step and no library closure.

## Layout

Everything gVisor ships is under `/opt/katl/gvisor`. The one name outside it
is the command entry `/usr/bin/containerd-shim-runsc-v1`, a link to the shim.
containerd resolves the shim of a running container by name when it restarts,
so the handler cannot reach it through a path alone.

## Licence

gVisor is Apache-2.0, and the bundle carries that `LICENSE`. The binaries
statically include Go dependencies under their own licences; upstream's
release tarball ships no notice file for them, so the bundle carries none.

## Open items

- This release needs sidecar binaries beside `runsc`. `runsc` reports that
  sandboxes cannot start without `gvisor_sentry`, and reads sidecars from
  `gvisor-bin` next to itself or from `GVISOR_SIDECAR_BINARIES_DIR`. The
  recipe therefore installs `runsc` and all seven sidecars under
  `/opt/katl/gvisor/bin` and points `runsc.toml` at that `runsc`, instead of
  the two binaries in `/usr/bin` that katl-dev/katl#1140 and the design assume.
  This was read from the binary's strings and not run: confirm it in Katl's
  VM tests, and drop any sidecar they show to be unneeded.
- `gvisor-ready.service` creates a CRI sandbox with the `runsc` handler
  through `crictl`, as katl-dev/extensions#2 requires. It assumes `crictl` is
  on the node when the unit runs and that the sandbox image is available
  without network access. Neither is verified.
