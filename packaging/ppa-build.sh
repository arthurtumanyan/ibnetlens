#!/bin/sh
# Signed source packages for the Launchpad PPA, one per Ubuntu series:
#   packaging/ppa-build.sh VERSION KEY OUTDIR SERIES...
# The source is the tree of tag vVERSION; debian/ is a native package, so each
# series gets the version VERSION~SERIES1, which sorts below VERSION itself.
# Needs git, dpkg-dev, debhelper and gpg with the secret part of KEY.
set -eu
version=${1:?version}; key=${2:?signing key}; out=${3:?output directory}; shift 3
[ $# -gt 0 ] || { echo "no Ubuntu series given" >&2; exit 2; }
src=$(cd "$(dirname "$0")/.." && pwd)
mkdir -p "$out"; out=$(cd "$out" && pwd)
for series in "$@"; do
    work=$(mktemp -d)
    git -C "$src" archive --prefix="ibnetlens-$version/" "v$version" | tar x -C "$work"
    {
        cat <<EOT
ibnetlens ($version~${series}1) $series; urgency=medium

  * Release $version for $series.

 -- Arthur Tumanyan <arthurtumanyan@gmail.com>  $(date -R)

EOT
        cat "$work/ibnetlens-$version/debian/changelog"
    } > "$work/changelog"
    mv "$work/changelog" "$work/ibnetlens-$version/debian/changelog"
    (cd "$work/ibnetlens-$version" &&
        dpkg-buildpackage -S -d -sa --sign-key="$key" >/dev/null)
    cp "$work"/*.dsc "$work"/*.tar.* "$work"/*_source.changes "$work"/*_source.buildinfo "$out/"
    rm -rf "$work"
done
ls "$out"
