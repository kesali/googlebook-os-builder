# Pinned versions vs. newer upstream releases

Upstream review dated 2026-12-18; the verified image baseline includes firmware, Expat,
Ruby recovery 17068098 and matching GKI 16943297. Mesa 26.3.2, Go 1.27.5, Android 17 r2
and API 37 r08 component/image checks pass, including bounded QEMU smoke. Input and physical
hardware behavior remain unverified.

## Summary
Previously updated: linux-firmware 20261124, Expat 2.11.0, Ruby recovery 17068098 and its matching
GKI kernel build 16943297. This review advances Mesa to 26.3.2, host Go to 1.27.5 and Android 17
headers to r2; their component builds and updated image/QEMU smoke pass. The API 37.0 emulator
image r08 passes the bounded smoke with stable software security services.
libdrm 2.4.134, NDK r30 and stable build-tools r37 remain current.

## Inventory and status
| Group | Pin (`sources.mk`) | Upstream as of 2026-12-18 | Status |
|---|---|---|---|
| Recovery image | `RUBY_RECOVERY_BUILD 17068098`, SHA `8e261724…` | [Official Ruby recovery](https://dl.google.com/device/recovery/ruby-user/17068098/recovery.zip); image hash and fingerprint verified locally | **Verified; QEMU smoke passes** |
| Kernel | `KERNEL_TAG android17-6.18-2026-06_r78`, rev `fd96145…`; `GKI_BUILD 16943297` | [Google CI manifest](https://ci.android.com/builds/submitted/16943297/kernel_x86_64/latest/raw/manifest_16943297.xml) maps the build to this commit; the recovery image reports the matching release | **Matched to recovery; source build and 4,508-export kABI checks pass** |
| Kernel ABI inputs | `GKI_BUILD 16943297` + SHA-256 pins (L35-47) | [symvers](https://ci.android.com/builds/submitted/16943297/kernel_x86_64/latest/raw/vmlinux.symvers), [ABI list](https://ci.android.com/builds/submitted/16943297/kernel_x86_64/latest/raw/abi_symbollist.raw) and [QEMU modules](https://ci.android.com/builds/submitted/16943297/kernel_virt_x86_64/latest/raw/initramfs.img) downloaded and hashed | **Verified artifacts; image and QEMU checks pass** |
| Compilers | `CLANG_DIR clang-r584948c`, `RUST_DIR 1.91.1.p3`, bindgen/dwarves revs (L54-70) | The [16943297 manifest](https://ci.android.com/builds/submitted/16943297/kernel_x86_64/latest/raw/manifest_16943297.xml) lists the pinned toolchain commits | **Verified** |
| Android 16 lpmake | `LP_*_REV` from android-16.0.0_r1 (L24-27) | [`platform/system/core` tags](https://android.googlesource.com/platform/system/core/+refs): `android-16.0.0_r2…r4` exist | Newer tags (not needed unless liblp changes) |
| Android 17 headers | `android-17.0.0_r2` + 7 REVs | [`android-17.0.0_r2`](https://android.googlesource.com/platform/system/core/+/refs/tags/android-17.0.0_r2); changed headers occur in consumed core, native, libdmabufheap and libbase paths | Updated; minigbm and image/QEMU smoke pass |
| Mesa | 26.3.2 | [Mesa 26.3.2 release notes](https://docs.mesa3d.org/relnotes/26.3.2.html), dated 2026-12-09; official archive lists 26.3.2 | Updated; build and softpipe QEMU smoke pass |
| libdrm | 2.4.134 (L77) | 2.4.134 highest in [libdrm releases](https://dri.freedesktop.org/libdrm/) | Current |
| Expat | 2.11.0 (was 2.10.0; L70-73) | [libexpat release `R_2_11_0`](https://github.com/libexpat/libexpat/releases/tag/R_2_11_0), published 2026-11-23 | Updated; image build and QEMU pass |
| Firmware | 20261124 (was 20261019; L77-79) | [linux-firmware-20261124](https://cdn.kernel.org/pub/linux/kernel/firmware/linux-firmware-20261124.tar.xz) in the [official directory](https://cdn.kernel.org/pub/linux/kernel/firmware/) | Updated; physical behavior unverified |
| minigbm | `51b9743…` = `lineage-23.2` head (L93) | [`lineage-23.2` head](https://github.com/LineageOS/android_external_minigbm-upstream/tree/lineage-23.2) unchanged; `lineage-24.0` is a different branch (`0111c9e…`) | Current for its branch |
| build-tools | r37 (L116) | [repository2-3.xml](https://dl.google.com/android/repository/repository2-3.xml): r37 final; r38-rc2 is pre-release | Current (stable) |
| NDK | r30 (L121) | [repository2-3.xml](https://dl.google.com/android/repository/repository2-3.xml) and [NDK downloads](https://developer.android.com/ndk/downloads): r30 highest | Current |
| Emulator sys-img | `x86_64-37.0_r08` | [sys-img2-3.xml](https://dl.google.com/android/repository/sys-img/google_apis/sys-img2-3.xml) lists r08 as the latest API 37.0 x86_64 Google APIs image | QEMU smoke passes with stable software security services; input unverified |
| BoringSSL (platform) | `e2da59b…` (L133) | [`main`](https://github.com/google/boringssl/commits/main) = `28b35f3…` | Deliberately pinned by export window (L129-131) |
| Go (BoringSSL FIPS tool) | 1.27.5 | [go.dev/dl](https://go.dev/dl/?mode=json): 1.27.5 is newest stable | Updated; BoringSSL rebuild/ABI checks and QEMU smoke pass |
| HttpEngine / its BoringSSL | 150.0.7871.41 / `3a9254f…` (L141-143) | [Chrome stable (Linux)](https://versionhistory.googleapis.com/v1/chrome/platforms/linux/channels/stable/versions/all/releases?pageSize=1&order_by=version%20desc) 158.0.8127.107 | Newer, but pin is DEPS-derived |
| Debian builder | `debian:trixie-slim` (docker/Dockerfile L3); apt package versions are not pinned | `apt-get update` resolves current Trixie package versions when the builder is built | Refreshed base rebuilt; `make test` passes (332 tests); no individual version pins to bump |

## Upgrade assessment (evidence-based)
- **linux-firmware 20261019 → 20261124** (Linux *runtime* device firmware blobs, e.g. AMD GPU/Wi-Fi, loaded by the kernel; this is **not** laptop BIOS/UEFI firmware, which the repo does not pin and this report does not cover): updated URL and SHA from
  the [official checksum list](https://cdn.kernel.org/pub/linux/kernel/firmware/sha256sums.asc).
  Image build and QEMU check pass; physical device behavior remains unverified.
- **Expat 2.10.0 → 2.11.0**: updated URL to the `R_2_11_0` release and SHA from its
  [official release metadata](https://api.github.com/repos/libexpat/libexpat/releases/tags/R_2_11_0).
  Mesa and image build and QEMU checks pass; this does not verify physical graphics behavior.
- **Kernel/recovery update**: recovery build 16833189 / r64 / GKI 16560873 was replaced together by
  recovery build 17068098 / r78 / GKI 16943297. Google's manifest maps the new build to the pinned
  kernel commit; Clang, bindgen and dwarves are unchanged, while Rust's source revision is updated
  at the same `1.91.1.p3` version. The ABI export-list hash is unchanged; symvers and QEMU-module
  hashes were updated. The kernel build preserved all 4,508 Google exports; the image and bounded
  QEMU boot pass. The native-bridge and vendor build-property patches needed context updates for
  the recovery's new Berberis version string and December security-patch values. The QEMU PCI
  transport modules are built from source and signed with this kernel's key because earlier
  system_dlkm modules failed protected-symbol checks; the tested
  `virtio_pci_modern_dev.ko` signature did not verify against the available kernel certificates.
  Physical device behavior remains unverified.
- **Mesa 26.3.1 → 26.3.2**: upstream's [26.3.2 release notes](https://docs.mesa3d.org/relnotes/26.3.2.html)
  identify a bug-fix release. The SHA-256 was calculated from the official archive and the pin is
  updated; Mesa build and softpipe QEMU smoke pass. This does not verify physical graphics.
- **Go 1.27.4 → 1.27.5**: [official Go download metadata](https://go.dev/dl/?mode=json&include=all)
  identifies 1.27.5 as the latest stable release and supplies its SHA-256. The pin is updated;
  the BoringSSL rebuild and ABI checks pass; bounded QEMU smoke also passes.
- **Android 17 headers r1 → r2** ([tags](https://android.googlesource.com/platform/system/core/+refs)):
  all seven source repositories have r2 tags and their peeled commits are pinned. The consumed
  headers changed in `libcutils/include`, `frameworks/native` buffer/window headers,
  `libdmabufheap/include`, and `system/libbase/include`; minigbm compiles against r2 and the
  updated image passes bounded QEMU smoke.
- **sys-img r06 → r08**: Google's repository metadata identifies r08 as the latest API 37.0 x86_64
  Google APIs image. Its downloaded archive matched Google's published SHA-1; its computed SHA-256 is
  `75ed072b88f9bb7edde0e3d22427deddbdad8be168b058a79269b55de40f6f25`. The source pin selects r08.
  Against the exact 17068098 recovery image, bounded QEMU smoke confirms stable software
  KeyMint/Gatekeeper, enforcing SELinux and a SetupWizard welcome screenshot; input was not checked.
- **Chromium 150 → 158 (HttpEngine)**: pin is tied to the platform's HttpEngine, which comes from the recovery
  image, not an independent choice (comment L139-141). Do not bump without a matching image.
- **libdrm, NDK and build-tools**: no action; libdrm 2.4.134 is the latest listed release,
  NDK r30 is Google's latest LTS, and build-tools r37 is the latest stable package (r38 is still
  pre-release). The container's apt package versions are intentionally unpinned and resolved from
  Debian Trixie when the builder image is built.

## Android 17 QPR2 and the recovery image
A QPR release, or a new AOSP tag such as `android-17.0.0_r2`, does not by itself imply changing the recovery
image. The recovery pin (`sources.mk` L8) is a separate Google-distributed build (fingerprint
`CL3B.260622.301.R2/17068098`, per `docs/research/kernel-vs-ruby-image.md`), and the `android-17.0.0_r2` pins are
only minigbm headers (`sources.mk` L97-98). No claim is made that QPR2 requires this image change.
Any future recovery update needs its own verified SHA-256 (`config.mk` L4-5) and, via the kernel CRC rule
above, a re-check of the matching kernel pin.

## Gaps
- [cros.tech lists Ruby recovery builds](https://cros.tech/googlebook/ruby/); this build was
  verified from Google's direct recovery URL.
- Physical device rollback behavior and laptop hardware compatibility remain unverified.
- The current Mesa, Go, header and API 37 r08 image passes bounded QEMU smoke; input, physical
  hardware and rollback behavior remain unverified.
- `docs/research/` is the existing research location; this file follows its dated "Researched …" convention.

## Sources
go.dev/dl/?mode=json; archive.mesa3d.org; gitlab.freedesktop.org/mesa/mesa tags; dri.freedesktop.org/libdrm/;
api.github.com/repos/libexpat/libexpat/releases/latest; cdn.kernel.org/pub/linux/kernel/firmware/;
android.googlesource.com (kernel/common, platform/system/core tags); dl.google.com/android/repository/
(repository2-3.xml, sys-img/google_apis/sys-img2-3.xml); github.com/LineageOS/android_external_minigbm-upstream;
github.com/google/boringssl; versionhistory.googleapis.com (Chrome stable).
