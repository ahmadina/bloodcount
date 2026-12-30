#!/bin/sh
# Builds bloodcount for the machine this runs on, and packs it for a release:
#   scripts/package.sh          writes dist/bloodcount-<version>-<system>.tar.gz
set -eu

cd "$(dirname "$0")/.."

version=$(sed -n 's/^ *version: "\(.*\)"$/\1/p' package.blood)
[ -n "$version" ] || { echo "package.sh: no version in package.blood" >&2; exit 1; }

case "$(uname -s) $(uname -m)" in
  "Darwin arm64") system=macos-arm64 ;;
  "Linux x86_64") system=linux-x86_64 ;;
  "Linux aarch64") system=linux-arm64 ;;
  *) echo "package.sh: Blood does not run on $(uname -s) $(uname -m)" >&2; exit 1 ;;
esac

# Parts of Blood's standard library end up in the program, so its licenses have to travel along.
# They lie beside the compiler, in the version that package.blood pins.
toolchain="${BLOOD_HOME:-$HOME/.blood}/toolchains/v$(sed -n 's/^ *toolchain: "\(.*\)"$/\1/p' package.blood)"
blood="$toolchain/blood"
[ -x "$blood" ] || { echo "package.sh: no compiler at $blood" >&2; exit 1; }

name="bloodcount-$version-$system"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/$name/licenses" dist

"$blood" build bloodcount.main --release -o "$work/$name/bloodcount"

built=$("$work/$name/bloodcount" --version)
[ "$built" = "$version" ] || {
  echo "package.sh: package.blood says $version, but the program says: $built" >&2
  exit 1
}

cp LICENSE "$work/$name/"
cp "$toolchain/LICENSE" "$work/$name/licenses/BLOOD-LICENSE"
cp "$toolchain/THIRD-PARTY-NOTICES.md" "$toolchain/UNICODE-LICENSE.txt" "$work/$name/licenses/"

# Nobody needs to know who packed it. GNU tar and the one on macOS spell that differently.
chmod -R u=rwX,go=rX "$work/$name"
if tar --version | grep -q GNU; then
  set -- --owner=0 --group=0 --numeric-owner
else
  set -- --uid 0 --gid 0 --numeric-owner
fi
# Without COPYFILE_DISABLE, macOS adds a `._` file for every file with extended attributes.
COPYFILE_DISABLE=1 tar "$@" -czf "dist/$name.tar.gz" -C "$work" "$name"
echo "dist/$name.tar.gz"
