#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C

if [[ $# != 2 || ! $1 =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "Usage: $0 vVERSION PATH_TO_OFFICIAL_DEB" >&2
    exit 2
fi

tag=$1
version=${tag#v}
repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
output_dir=${RPM_OUTPUT_DIR:-$repo_dir/dist}
topdir=$(mktemp -d)
trap 'rm -rf -- "$topdir"' EXIT

mkdir -p -- "$topdir/SOURCES" "$output_dir"
cp -- "$2" "$topdir/SOURCES/vidbee_${version}_amd64.deb"
cp -- "$repo_dir/LICENSE" "$topdir/SOURCES/"

rpmbuild -bb --target x86_64 \
    --define "_topdir $topdir" \
    --define "_tmppath $topdir" \
    --define "upstream_version $version" \
    "$repo_dir/vidbee.spec"

rpms=("$topdir/RPMS/x86_64/"*.rpm)
if [[ ${#rpms[@]} != 1 || ! -f ${rpms[0]} ]]; then
    echo "Expected exactly one x86_64 RPM." >&2
    exit 1
fi

rpm_name=${rpms[0]##*/}
install -m 0644 -- "${rpms[0]}" "$output_dir/$rpm_name"
cd -- "$output_dir"
sha256sum "$rpm_name" > "$rpm_name.sha256"
