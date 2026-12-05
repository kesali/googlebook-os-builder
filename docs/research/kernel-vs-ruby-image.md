# Does the pinned kernel match the Ruby image's kernel?

Verified 2026-12-05 against Google's official recovery image and CI manifest. The recovery
image hash was checked and its metadata extracted with `make unpack`; no physical media touched.

## What "Ruby image" is
- `sources.mk` (RUBY_RECOVERY_*): Google's official `ruby-user` recovery, build **16833189**,
  `https://dl.google.com/device/recovery/ruby-user/16833189/recovery.zip`, pinned by SHA-256
  `a70a5aed786f31fcd5077f477bdb7c688ee81425afec59054618f5316859d91d`.
  `config.mk` lines 6-7 make it the default `RECOVERY_IMAGE`.
- Unpacked metadata (`out/google/inventory.txt`, from `make unpack`): fingerprint
  `Android/desktop_system/desktop:17/CL3B.260622.286.R2/16833189:user/release-keys`,
  Android 17 / SDK 37, security patch `2026-11-01`.
- The [build guide](../build-guide.md) calls it the Lenovo Googlebook 15 (`ruby`). That device
  label is repo prose, not a Google source; the Google URL only proves the codename `ruby`.
  Not identified: other Ruby builds/revisions; only 16833189 is examined.

## Primary link: GKI_BUILD 16560873 -> source commit
Google's CI manifest for the build (`GKI_BUILD` in `sources.mk`),
<https://ci.android.com/builds/submitted/16560873/kernel_x86_64/latest/raw/manifest_16560873.xml>
contains:
- `<superproject name="kernel/superproject" remote="aosp" revision="common-android17-6.18-2026-06" />`
- `<project path="common" name="kernel/common" revision="0e2640c903c113b5f9389a9bb6a20c930ae4fce4" upstream="android17-6.18-2026-06" dest-branch="android17-6.18-2026-06" />`

So Google's build 16560873 was built from kernel/common commit
`0e2640c903c113b5f9389a9bb6a20c930ae4fce4`, which is `KERNEL_REV` in `sources.mk`. The tag
`android17-6.18-2026-06_r64` on android.googlesource.com/kernel/common resolves to the same
commit. "June" is the release-branch/tag name, not the commit date. The manifest's clang, Rust,
bindgen and dwarves commits match the existing `sources.mk` pins.

## Source/release match
| Item | Local inspection of the image (`out/google/kernel/version.txt`, from `make unpack`) | This repo |
|---|---|---|
| Release | `6.18.21-android17-5-g0e2640c903c1-ab16560873` | Matches the pinned source and GKI build |
| Commit | `g0e2640c903c1` | `KERNEL_REV 0e2640c903c113b5f9389a9bb6a20c930ae4fce4` (`sources.mk`) |
| Google build | `ab16560873` | `GKI_BUILD := 16560873` |
| Compiler | clang r584948c (22.0.1) | `CLANG_DIR := clang-r584948c` |

The extracted image metadata is inspection evidence only; the authoritative source link is the
manifest above. The recovery fingerprint CL3B.260622 is the system build, a separate component.
The GKI build verified the release string and tag/commit relationship.

## Not binary/config identity
Matching source and release string does not mean the built kernel is identical to Google's:
this project deliberately changes the config and patches the instruction emulator.

## Config differences
`make android-image` passed the config checks and preserved all 4,503 Google exports and CRCs.
The QEMU PCI transport modules are built from this pinned source and signed with the local
kernel build key; module-signature protection and the ABI checks remain enabled.

## ABI/module compatibility
The pinned Google artifacts are `vmlinux.symvers` SHA-256
`5dd5ec3cc7bba44d3e8d67b13dac2bac48b692936cd9a7c635502022870366c8`,
`abi_symbollist.raw` SHA-256
`75f644ab8d3208d0ee9de45664d831a1721a5a5c283c77dea3cae599884e62ed`, and QEMU
`initramfs.img` SHA-256
`41cbab92f2d8045c8d38410eb40dee73971a292e4806d9a8c80941a8e682815a`. The ABI-list hash
is unchanged from the prior GKI build; the other two changed. The source build passed its
CRC comparison. QEMU's system_dlkm virtio PCI modules failed protected-symbol checks with
this kernel. The signature on `virtio_pci_modern_dev.ko` did not verify against either the
recovery-kernel certificate or the public `kernel_x86_64` vmlinux certificate. The project
now packages source-built, locally signed PCI transport modules in the first-stage ramdisk.
`make qemu-check` passed, and its inspected screenshot shows the Android welcome screen.
