# Katl extensions

System extensions for KatlOS that Katl publishes, built against the external
extension ABI `katl-extension-1` (ADR-020 in
[katl-dev/katl](https://github.com/katl-dev/katl)).

## Status

Nothing here builds or publishes yet. The recipes, source pins and licence
notes are in place. Everything that runs them waits on Katl code that has not
merged:

| Needed | Tracked in |
| --- | --- |
| `katlctl system-extension` build, check and publish | katl-dev/katl#1158 |
| Attested SDK image | katl-dev/katl#1159 |
| Locking and fetching build inputs | katl-dev/katl#1160 |
| Reusable build workflow | katl-dev/katl#1161 |
| Immutable publication | katl-dev/katl#1162 |
| Source builds and SDK packages, for BIRD | katl-dev/katl#1173, #1175 |

The recipe and workspace schemas follow the design for those entries and may
change before they merge. `.github/workflows/build.yml` is a placeholder that
grants no permissions and publishes nothing. Operators cannot select any
bundle from this repository.

| Extension | Upstream | Issue |
| --- | --- | --- |
| [gvisor](extensions/gvisor) | 20261123.2 | #2 |
| [bird](extensions/bird) | 3.4.0 | #3 |

## Layout

```text
katl-extensions.yaml            workspace: SDK version, registry, test targets
extensions/<name>/
  recipe.yaml                   what goes into the bundle
  versions/<version>.yaml       one published version: revision and pinned sources
  rootfs/                       files copied into the bundle: usr/ to the sysext, etc/ to the confext
```

The repository holds no build logic. A recipe's own `build` script is part of
that recipe. Building, checking, attesting and publishing belong to Katl's
reusable workflow, called from one workflow file at a pinned workflow tag.

Every external input is a URL with a SHA-256 in a version file. Upstream
digests are computed when a pin is added, from the bytes upstream served, and
checked against the checksum upstream publishes when it publishes one.

## Workflow permissions and rulesets

The reusable workflow publishes to GHCR and attests with Sigstore, so the
caller job needs `contents: read`, `packages: write`, `id-token: write` and
`attestations: write`, and nothing else. The workflow's default token
permission is read-only. A push to the default branch that changes no recipe
publishes nothing.

Repository settings the workflow needs, applied by an organisation owner:

- Actions: allow `katl-dev/katl/.github/workflows/*` reusable workflows only,
  with workflow token permissions defaulting to read-only.
- Default branch ruleset: pull request required, no force pushes or deletion,
  and the `build` workflow's checks required.
- Packages: each published package is public and linked to this repository,
  so the attested source repository matches the OCI repository.

The settings are recorded here so the repository can be recreated from this
file; changing them is not part of a recipe change.
