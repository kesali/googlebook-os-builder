#!/usr/bin/env bash
# Read: Google's module ramdisk, its change directory, Google's QEMU driver ramdisk and our
# signed QEMU PCI modules.
# Write: the merged first-stage module ramdisk.
# Usage: android-modules.sh GOOGLE CHANGES VIRT_INITRAMFS QEMU_MODULES OUTPUT (under fakeroot)
set -euo pipefail
google=$(realpath "$1") changes=$2 virt_initramfs=$(realpath "$3")
qemu_modules=$(realpath "$4") output=$(realpath -m "$5")
scripts=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$(dirname "$output")"
work=$(mktemp -d "$output.partial.XXXXXX")
trap 'rm -rf "$work"' EXIT
mkdir "$work/root" "$work/virt"
lz4 -dc "$google/vendor_boot/vendor_ramdisk02" | (cd "$work/root" && cpio -idm --quiet --no-preserve-owner)
lz4 -dc "$virt_initramfs" | (cd "$work/virt" && cpio -idm --quiet --no-preserve-owner 'lib/modules/*')
# Google built the QEMU drivers for exactly this kernel release; vermagic must match it.
release=$(sed -nE 's/^Linux version ([^ ]+) .*/\1/p' "$google/kernel/version.txt")
virt=$work/virt/lib/modules/$release
if [ ! -d "$virt" ]; then
    echo "No modules for kernel $release in $virt_initramfs" >&2
    exit 1
fi
bash "$scripts/android-overlay.sh" "$changes" "$work/root" virt="$virt" \
    qemu="$qemu_modules" hardware="$scripts/../hardware"
python3 "$scripts/../tools/hardware_recipes.py" "$changes/install.list" > "$work/install.list"

# The patch lists dependencies from Google's prebuilt and our source-built modules.
kernel_deps=$(sed -E 's#[^ :]*/([^/ :]+\.ko)#/lib/modules/\1#g' "$virt/modules.dep")
while read -r path _ _ _ source; do
    [[ -z "$path" || "$path" == \#* ]] && continue
    module=/lib/modules/${path##*/}
    if [[ "$source" == qemu/* ]]; then
        dependencies=$(modinfo -F depends "$qemu_modules/${source#qemu/}")
        expected="$module:"
        if [ -n "$dependencies" ]; then
            IFS=, read -r -a dependency_names <<< "$dependencies"
            for dependency in "${dependency_names[@]}"; do
                expected+=" /lib/modules/$dependency.ko"
            done
        fi
    else
        expected=$(awk -F: -v module="$module" '$1 == module' <<< "$kernel_deps")
    fi
    if [ -z "$expected" ] || ! grep -qxF "$expected" "$work/root/lib/modules/modules.dep" \
            || ! grep -qxF "${path##*/}" "$work/root/lib/modules/modules.load"; then
        echo "modules.patch must load ${path##*/} with: ${expected:-a module in the QEMU driver ramdisk}" >&2
        exit 1
    fi
done < "$work/install.list"

find "$work/root" -exec touch -h -d @0 {} +
(cd "$work/root" && find . -print0 | LC_ALL=C sort -z | cpio --null -o -H newc --owner=0:0 --reproducible) \
    | lz4 -l -12 -q > "$work/modules"
mv "$work/modules" "$output"
