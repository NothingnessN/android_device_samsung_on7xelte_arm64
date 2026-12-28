#!/bin/bash
# Run from the Android source root before building on7xelte.
set -eu
patches=$(cd "$(dirname "$0")" && pwd)

apply_once() {
    local repo=$1 patch="$patches/$2"
    if git -C "$repo" apply --reverse --check "$patch" 2>/dev/null; then
        echo "$repo: already patched"
    else
        git -C "$repo" apply --check "$patch"
        git -C "$repo" apply "$patch"
        echo "$repo: applied $2"
    fi
}

# The Samsung GPS and RIL blobs shipped on both variants are ARM32 only.
apply_once hardware/ril hardware_ril-rild-32bit.patch
apply_once hardware/interfaces hardware_interfaces-gnss-32bit.patch
