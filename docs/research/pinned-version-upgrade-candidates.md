# Pinned versions vs. newer upstream releases

Upstream review dated 2026-12-05; pins below reflect the completed firmware, Expat and coordinated
Ruby recovery/GKI updates. Image and QEMU validation pass; physical hardware behavior remains
unverified.

## Summary
Updated: linux-firmware 20261124, Expat 2.11.0, Ruby recovery 16833189 and its matching GKI
kernel build 16560873. Other newer releases exist for Android 17 headers, emulator sys-img and
Chromium (HttpEngine). Mesa, libdrm, host Go, NDK and stable build-tools r37 are current.

## Inventory and status
| Group | Pin (`sources.mk`) | Upstream as of 2026-12-05 | Status |
|---|---|---|---|
| Recovery image | `RUBY_RECOVERY_BUILD 16833189`, SHA `a70a5aed…` | [Official Ruby recovery](https://dl.google.com/device/recovery/ruby-user/16833189/recovery.zip); image hash and fingerprint verified locally | **Verified** |
| Kernel | `KERNEL_TAG android17-6.18-2026-06_r64`, rev `0e2640c…`; `GKI_BUILD 16560873` | [Google CI manifest](https://ci.android.com/builds/submitted/16560873/kernel_x86_64/latest/raw/manifest_16560873.xml) maps the build to this commit; the recovery image reports the matching release | **Matched to recovery; source build and kABI checks pass** |
| Kernel ABI inputs | `GKI_BUILD 16560873` + SHA-256 pins (L35-47) | [symvers](https://ci.android.com/builds/submitted/16560873/kernel_x86_64/latest/raw/vmlinux.symvers), [ABI list](https://ci.android.com/builds/submitted/16560873/kernel_x86_64/latest/raw/abi_symbollist.raw) and [QEMU modules](https://ci.android.com/builds/submitted/16560873/kernel_virt_x86_64/latest/raw/initramfs.img) downloaded and hashed | **Verified artifacts; image and QEMU checks pass** |
| Compilers | `CLANG_DIR clang-r584948c`, `RUST_DIR 1.91.1.p3`, bindgen/dwarves revs (L54-70) | The [16560873 manifest](https://ci.android.com/builds/submitted/16560873/kernel_x86_64/latest/raw/manifest_16560873.xml) lists the same pinned toolchain commits | **Verified** |
| Android 16 lpmake | `LP_*_REV` from android-16.0.0_r1 (L24-27) | [`platform/system/core` tags](https://android.googlesource.com/platform/system/core/+refs): `android-16.0.0_r2…r4` exist | Newer tags (not needed unless liblp changes) |
| Android 17 headers | `android-17.0.0_r1` + 7 REVs (L100-108) | [`android-17.0.0_r2`](https://android.googlesource.com/platform/system/core/+/refs/tags/android-17.0.0_r2) exists (pin: [r1](https://android.googlesource.com/platform/system/core/+/refs/tags/android-17.0.0_r1)) | **Newer** |
| Mesa | 26.3.1 (L74) | [archive.mesa3d.org](https://archive.mesa3d.org/) and [tag `mesa-26.3.1`](https://gitlab.freedesktop.org/mesa/mesa/-/tags/mesa-26.3.1): 26.3.1 is highest | Current |
| libdrm | 2.4.134 (L77) | 2.4.134 highest in [libdrm releases](https://dri.freedesktop.org/libdrm/) | Current |
| Expat | 2.11.0 (was 2.10.0; L70-73) | [libexpat release `R_2_11_0`](https://github.com/libexpat/libexpat/releases/tag/R_2_11_0), published 2026-11-23 | Updated; image build and QEMU pass |
| Firmware | 20261124 (was 20261019; L77-79) | [linux-firmware-20261124](https://cdn.kernel.org/pub/linux/kernel/firmware/linux-firmware-20261124.tar.xz) in the [official directory](https://cdn.kernel.org/pub/linux/kernel/firmware/) | Updated; physical behavior unverified |
| minigbm | `51b9743…` = `lineage-23.2` head (L93) | [`lineage-23.2` head](https://github.com/LineageOS/android_external_minigbm-upstream/tree/lineage-23.2) unchanged; `lineage-24.0` is a different branch (`0111c9e…`) | Current for its branch |
| build-tools | r37 (L116) | [repository2-3.xml](https://dl.google.com/android/repository/repository2-3.xml): r37 final; only r38-rc1 beyond | Current (stable) |
| NDK | r30 (L121) | [repository2-3.xml](https://dl.google.com/android/repository/repository2-3.xml) and [NDK downloads](https://developer.android.com/ndk/downloads): r30 highest | Current |
| Emulator sys-img | `x86_64-37.0_r06` (L125) | [sys-img2-3.xml](https://dl.google.com/android/repository/sys-img/google_apis/sys-img2-3.xml) lists [`x86_64-37.0_r08`](https://dl.google.com/android/repository/sys-img/google_apis/x86_64-37.0_r08.zip) | **Newer** |
| BoringSSL (platform) | `e2da59b…` (L133) | [`main`](https://github.com/google/boringssl/commits/main) = `28b35f3…` | Deliberately pinned by export window (L129-131) |
| Go (BoringSSL FIPS tool) | 1.27.4 (L137) | [go.dev/dl](https://go.dev/dl/?mode=json): 1.27.4 is newest stable | Current |
| HttpEngine / its BoringSSL | 150.0.7871.41 / `3a9254f…` (L141-143) | [Chrome stable (Linux)](https://versionhistory.googleapis.com/v1/chrome/platforms/linux/channels/stable/versions/all/releases?pageSize=1&order_by=version%20desc) 158.0.8127.107 | Newer, but pin is DEPS-derived |
| Debian base | `debian:trixie-slim` (docker/Dockerfile L3) | not checked | Out of scope (not in sources.mk) |

## Upgrade assessment (evidence-based)
- **linux-firmware 20261019 → 20261124** (Linux *runtime* device firmware blobs, e.g. AMD GPU/Wi-Fi, loaded by the kernel; this is **not** laptop BIOS/UEFI firmware, which the repo does not pin and this report does not cover): updated URL and SHA from
  the [official checksum list](https://cdn.kernel.org/pub/linux/kernel/firmware/sha256sums.asc).
  Image build and QEMU check pass; physical device behavior remains unverified.
- **Expat 2.10.0 → 2.11.0**: updated URL to the `R_2_11_0` release and SHA from its
  [official release metadata](https://api.github.com/repos/libexpat/libexpat/releases/tags/R_2_11_0).
  Mesa and image build and QEMU checks pass; this does not verify physical graphics behavior.
- **Kernel/recovery update**: r52 / GKI 16302624 was replaced together with the recovery image by r64 /
  GKI 16560873 and recovery build 16833189. Google's manifest maps the new build to the pinned kernel
  commit and confirms the existing compiler pins. The ABI export-list hash is unchanged; symvers and
  QEMU-module hashes were updated. The kernel build preserved all 4,503 Google exports; the updated
  image and bounded QEMU boot pass. The QEMU PCI transport modules are built from source and signed
  with this kernel's key because the system_dlkm modules failed protected-symbol checks; the tested
  `virtio_pci_modern_dev.ko` signature did not verify against the available kernel certificates.
  Physical device behavior remains unverified.
- **Android 17 headers r1 → r2** ([tags](https://android.googlesource.com/platform/system/core/+refs)): headers only for minigbm; all seven REVs must be re-peeled from r2 and
  re-verified by `git-fetch.sh`. Whether r2 changes the headers minigbm uses: unverified.
- **sys-img r06 → r08**: spec says emulator binaries are pinned and copied unmodified with required libraries
  (`docs/specs/security.md` L21); the BoringSSL comment (L127-133) says the pinned emulator lacks exports, so
  a new image could change that ABI window. Needs re-check; unverified.
- **Chromium 150 → 158 (HttpEngine)**: pin is tied to the platform's HttpEngine, which comes from the recovery
  image, not an independent choice (comment L139-141). Do not bump without a matching image.
- **Go, Mesa, libdrm, NDK, build-tools**: no action; already newest stable. Mesa 26.3.1 is the version
  graphics spec documents (`docs/specs/graphics.md` L6,15), and laptop-hardware.md L18 notes not all hardware was
  retested on 26.3.0.

## Android 17 QPR2 and the recovery image
A QPR release, or a new AOSP tag such as `android-17.0.0_r2`, does not by itself imply changing the recovery
image. The recovery pin (`sources.mk` L8) is a separate Google-distributed build (fingerprint
`CL3B.260622.286.R2/16833189`, per `docs/research/kernel-vs-ruby-image.md`), and the `android-17.0.0_r1` pins are
only minigbm headers (`sources.mk` L97-98). No claim is made that QPR2 requires this image change.
Any future recovery update needs its own verified SHA-256 (`config.mk` L4-5) and, via the kernel CRC rule
above, a re-check of the matching kernel pin.

## Gaps
- No public index of Ruby recovery builds was found; this build was verified from Google's direct recovery URL.
- Physical device rollback behavior and laptop hardware compatibility remain unverified.
- Recovery/GKI image, ABI and QEMU validation pass; physical device and rollback behavior remain
  unverified.
- `docs/research/` is the existing research location; this file follows its dated "Researched …" convention.

## Sources
go.dev/dl/?mode=json; archive.mesa3d.org; gitlab.freedesktop.org/mesa/mesa tags; dri.freedesktop.org/libdrm/;
api.github.com/repos/libexpat/libexpat/releases/latest; cdn.kernel.org/pub/linux/kernel/firmware/;
android.googlesource.com (kernel/common, platform/system/core tags); dl.google.com/android/repository/
(repository2-3.xml, sys-img/google_apis/sys-img2-3.xml); github.com/LineageOS/android_external_minigbm-upstream;
github.com/google/boringssl; versionhistory.googleapis.com (Chrome stable).
