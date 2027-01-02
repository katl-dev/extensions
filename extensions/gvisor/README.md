# gVisor

Upstream: https://github.com/google/gvisor, release `20261123.2`, `x86_64`.
The extension version is the upstream release date and number; the bundle tag
is `20261123.2-katl.<revision>`.

## Inputs

The entry in the `versions:` list of `recipe.yaml` pins the upstream release
tarball and the `LICENSE` file at the release tag, each by SHA-256. Upstream
publishes only a SHA-512, which the pin's comment records and which matches the
tarball. Upstream does not sign the release, so the committed digest is the
trust anchor.

The tarball holds `runsc`, `containerd-shim-runsc-v1` and the `gvisor-bin`
sidecars, all static executables, so the recipe needs no
`build` step and no library closure.

## Layout

Everything gVisor ships is under `/opt/katl/gvisor`. The one name outside it
is the command entry `/usr/bin/containerd-shim-runsc-v1`, a link to the shim.
containerd resolves the shim of a running container by name when it restarts,
so the handler cannot reach it through a path alone.

`runsc` cannot start a sandbox without the sidecars, which it finds in
`gvisor-bin` beside itself, so all of them are installed and `runsc.toml` names
that `runsc`.

## On a node

Select the bundle, and have the node's boot health depend on the readiness
unit:

```yaml
systemExtensions:
  - bundle: ghcr.io/katl-dev/extensions/gvisor:20261123.2-katl.1
    units:
      - name: gvisor-ready.service
        enable: true
        requiredForBootHealth: true
```

The containerd handler is `runsc`. A cluster administrator creates the
RuntimeClass that names it:

```yaml
apiVersion: node.k8s.io/v1
kind: RuntimeClass
metadata:
  name: gvisor
handler: runsc
```

## Readiness

`gvisor-ready.service` starts a sandbox with `runsc do` and runs `true` in it.
It proves that the systrap platform, the sidecars and the node's kernel work
together, and it needs no network, image or Kubernetes, so it also passes on a
node that has not joined a cluster.

It does not go through containerd or the shim. The KatlOS runtime has no client
that can start a containerd task: `ctr` is not shipped, and `crictl` comes with
the Kubernetes payload and needs the sandbox image to be pulled. Check the shim
path with a pod that uses the RuntimeClass.

## Licence

gVisor is Apache-2.0, and the bundle carries its `LICENSE`. The binaries also
link the Go runtime and Go modules under their own licences, whose texts are in
`/opt/katl/gvisor/share/licenses/THIRD_PARTY_NOTICES`.

After moving the pin, regenerate that file from the unpacked tarball and commit
it:

```sh
./notices.sh path/to/unpacked
```
