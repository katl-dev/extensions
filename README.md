# Katl extensions

System extensions for KatlOS that Katl publishes, built against the external
extension ABI `katl-extension-1` (ADR-020 in
[katl-dev/katl](https://github.com/katl-dev/katl)).

The repository's recipes, workflows and scripts are MIT licensed (see
[LICENSE](LICENSE)), and each built extension also carries the licenses of the
upstream software it packages.

## Status

Nothing here is published yet, and operators cannot select any bundle from
this repository. The recipes, source pins and licence notes are in place. The
rest waits on:

| Needed | Tracked in |
| --- | --- |
| A KatlOS release or candidate that ships `katl-extension` and its SDK, to set `sdk:` | katl-dev/katl#1983 |
| The reusable build workflow and its first release | katl-dev/katl#1161, #1162 |
| A release that advertises `katl-extension-1`, to set `targets:` | katl-dev/katl#1170 |

Until the workflow is released, `.github/workflows/build.yml` is a placeholder
that grants no permissions and publishes nothing.

| Extension | Upstream | Issue |
| --- | --- | --- |
| [gvisor](extensions/gvisor) | 20261123.2 | #2 |
| [bird](extensions/bird) | 3.4.0 | #3 |
| [chrony](extensions/chrony) | 4.9 | [katl-dev/katl#2026](https://github.com/katl-dev/katl/issues/2026) |

## Layout

```text
katl-extensions.yaml            workspace: sdk: and targets:
extensions/<name>/
  recipe.yaml                   what goes into the bundle, and its versions: list
  rootfs/                       files copied into the bundle: usr/ and opt/ to the sysext, etc/ to the confext
```

An extension keeps its programs, libraries, data and licence texts under its
private prefix, `/opt/katl/<name>`. A command, or a containerd shim, is also
linked from `/usr/bin` by a relative link in `rootfs/`. A unit names programs
by their paths under the prefix.

The repository holds no build logic. A recipe's own `build` script is part of
that recipe. Building, checking, attesting and publishing belong to Katl's
reusable workflow, called from one workflow file at a pinned workflow tag.

Every external input is a URL with a SHA-256 in an entry of the recipe's
`versions:` list. Upstream digests are computed when a pin is added, from the
bytes upstream served, and checked against the checksum upstream publishes
when it publishes one.

## Build and check a recipe

Install `katl-extension` as the
[command reference](https://github.com/katl-dev/katl/blob/main/docs/reference/katl-extension.md#install)
describes: download the binary and its checksum from a KatlOS release, and
verify both before installing it. It needs rootless podman or docker.

`katl-extensions.yaml` names the SDK that builds the recipes as
`sdk: VERSION`, a KatlOS release or candidate. It has none yet, so add the
version of your `katl-extension`, then run `katl-extension fetch` to record
the digest. Then:

```sh
katl-extension build NAME
katl-extension test NAME --target katlos-install-VERSION-x86_64.squashfs
```

`targets:` names the `oldest` and the `newest` KatlOS release that the recipes
are tested against. Add it when a release advertises `katl-extension-1`.
Without it, `build` refuses content that only a target's facts can judge, such
as gVisor's containerd configuration.

`katl-extension pin NAME VERSION` writes the SHA-256 of each source of one
entry into its recipe.

## Versions

An extension's `recipe.yaml` ends with a `versions:` list. Each entry is one
supported line of the extension, with its `version`, `revision` and `sources`,
and has a `# renovate:` annotation on the line above it that lets Renovate
update that entry. Starting a new line, or keeping an old one, is a manual
edit: Renovate never adds a line.

## Workflow permissions and rulesets

The one caller of Katl's reusable workflow is a job named `build` in
`.github/workflows/build.yml`, pinned at `extension-workflow/vVERSION`, the
version in `sdk:`. The job grants `actions: read`, `contents: read`,
`packages: write`, `id-token: write` and `attestations: write`, and nothing
else. A push to the default branch that changes no recipe publishes nothing.

The workflow publishes only from the default branch or a tag that a branch
rule or ruleset protects. Any rule counts as protection, so the workflow cannot
tell what the rules prevent. Repository settings it needs, applied by an
organisation owner:

- Actions: allow GitHub's own actions and
  `katl-dev/katl/.github/workflows/*` reusable workflows only, with workflow
  token permissions defaulting to read-only.
- Default branch ruleset: pull request required, no force pushes or deletion,
  and `build / Result` required.
- Tag rulesets: every one must **restrict creation** (and updates and
  deletions), with only those who may publish in its bypass list. A ruleset
  that only blocks deletion makes a tag protected while anyone with write
  access can create it, on any commit with any workflow file, and publish.
  This applies although `build.yml` does not run on tags.
- Packages: each published package is public and linked to this repository,
  so the attested source repository matches the OCI repository.

The settings are recorded here so the repository can be recreated from this
file; changing them is not part of a recipe change.
