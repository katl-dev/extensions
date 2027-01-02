#!/bin/sh
# Writes THIRD_PARTY_NOTICES for the Go code that is linked into the binaries of
# a gVisor release. Run it after moving the pin in recipe.yaml, with the
# unpacked upstream tarball as the argument, and commit the result. It needs go
# and downloads the modules that the binaries record.
set -eu

release=${1:?usage: notices.sh UNPACKED_TARBALL}
out=$(cd "$(dirname "$0")" && pwd)/rootfs/opt/katl/gvisor/share/licenses/THIRD_PARTY_NOTICES
work=$(mktemp -d)
trap 'chmod -R u+w "$work"; rm -rf "$work"' EXIT
export LC_ALL=C GOFLAGS=-modcacherw GOMODCACHE="$work/mod" GOPATH="$work/go"

# Only the Go binaries record modules; the other sidecars are tiny ELF stubs.
find "$release" -type f | sort | while read -r binary; do
	go version -m "$binary" 2>/dev/null || true
done >"$work/buildinfo"
awk '$1 == "dep" { print $2 "@" $3 }' "$work/buildinfo" | sort -u >"$work/modules"
[ -s "$work/modules" ]
goversion=$(awk '$2 ~ /^go[0-9]/ { print $2 }' "$work/buildinfo" | sort -u)
[ "$(printf '%s\n' "$goversion" | wc -l)" = 1 ]

# add LABEL FILE files each distinct text once, under every name that carries it.
mkdir "$work/texts"
add() {
	sum=$(sha256sum <"$2" | cut -d' ' -f1)
	cp -f "$2" "$work/texts/$sum"
	printf '%s\n' "$1" >>"$work/texts/$sum.names"
}

# The Go standard library and runtime.
(cd "$work" && GOTOOLCHAIN="$goversion" go version >/dev/null)
goroot=$(cd "$work" && GOTOOLCHAIN="$goversion" go env GOROOT)
add "Go $goversion: LICENSE" "$goroot/LICENSE"

(cd "$work" && go mod init notices >/dev/null 2>&1)
while read -r module; do
	dir=$(cd "$work" && go mod download -json "$module" | sed -n 's/^\t"Dir": "\(.*\)",$/\1/p')
	found=
	for file in "$dir"/LICENSE* "$dir"/LICENCE* "$dir"/COPYING* "$dir"/NOTICE* "$dir"/PATENTS*; do
		[ -f "$file" ] || continue
		add "$module: ${file##*/}" "$file"
		case ${file##*/} in NOTICE* | PATENTS*) ;; *) found=1 ;; esac
	done
	if [ -z "$found" ]; then
		echo "notices.sh: $module has no license file" >&2
		exit 1
	fi
done <"$work/modules"

mkdir -p "$(dirname "$out")"
{
	echo "Notices for the Go code linked into the gVisor binaries of this extension."
	for names in "$work"/texts/*.names; do
		printf '%s %s\n' "$(sort "$names" | head -n1)" "${names%.names}"
	done | sort | while read -r line; do
		text=${line##* }
		printf '\n%s\n' "================================================================================"
		sort "$text.names"
		printf '%s\n\n' "--------------------------------------------------------------------------------"
		cat "$text"
	done
} >"$out"
