# Does the pinned kernel match the Ruby image's kernel?

Verified 2026-12-18 against Google's official recovery image and CI manifest. The recovery
image hash was checked and its metadata extracted with `make unpack`; no physical media touched.

## What "Ruby image" is
- `sources.mk` (RUBY_RECOVERY_*): Google's official `ruby-user` recovery, build **17068098**,
  `https://dl.google.com/device/recovery/ruby-user/17068098/recovery.zip`, pinned by SHA-256
  `8e261724a752b5d9518b0ce845ae518e90458464610ac0138630eaaeb283b869`.
  `config.mk` lines 6-7 make it the default `RECOVERY_IMAGE`.
- Unpacked metadata (`out/google-17068098/inventory.txt`, from `make unpack`): fingerprint
  `Android/desktop_system/desktop:17/CL3B.260622.301.R2/17068098:user/release-keys`,
  Android 17 / SDK 37, security patch `2026-12-01`.
- The [build guide](../build-guide.md) calls it the Lenovo Googlebook 15 (`ruby`). That device
  label is repo prose, not a Google source; the Google URL only proves the codename `ruby`.
  The [cros.tech listing](https://cros.tech/googlebook/ruby/) points to the same official
  recovery URL; the pinned image itself was checked against Google's download and local metadata.

## Primary link: GKI_BUILD 16943297 -> source commit
Google's CI manifest for the build (`GKI_BUILD` in `sources.mk`),
<https://ci.android.com/builds/submitted/16943297/kernel_x86_64/latest/raw/manifest_16943297.xml>
contains:
- `<superproject name="kernel/superproject" remote="aosp" revision="common-android17-6.18-2026-06" />`
- `<project path="common" name="kernel/common" revision="fd96145aca6763c9b258f9cb11df19d184aae278" upstream="android17-6.18-2026-06" dest-branch="android17-6.18-2026-06" />`

So Google's build 16943297 was built from kernel/common commit
`fd96145aca6763c9b258f9cb11df19d184aae278`, which is `KERNEL_REV` in `sources.mk`. The tag
`android17-6.18-2026-06_r78` on android.googlesource.com/kernel/common resolves to the same
commit. "June" is the release-branch/tag name, not the commit date. The manifest confirms the
existing clang, bindgen and dwarves pins; Rust remains `1.91.1.p3` at its updated source revision.

## Source/release match
| Item | Local inspection of the image (`out/google-17068098/kernel/version.txt`, from `make unpack`) | This repo |
|---|---|---|
| Release | `6.18.21-android17-5-gfd96145aca67-ab16943297` | Matches the pinned source and GKI build |
| Commit | `gfd96145aca67` | `KERNEL_REV fd96145aca6763c9b258f9cb11df19d184aae278` (`sources.mk`) |
| Google build | `ab16943297` | `GKI_BUILD := 16943297` |
| Compiler | clang r584948c (22.0.1) | `CLANG_DIR := clang-r584948c` |

The extracted image metadata is inspection evidence only; the authoritative source link is the
manifest above. The recovery fingerprint CL3B.260622 is the system build, a separate component.
The GKI build verified the release string and tag/commit relationship.

## Not binary/config identity
Matching source and release string does not mean the built kernel is identical to Google's:
this project deliberately changes the config and patches the instruction emulator.

## Config differences
`make android-image` passed the config checks and preserved all 4,508 Google exports and CRCs.
The QEMU PCI transport modules are built from this pinned source and signed with the local
kernel build key; module-signature protection and the ABI checks remain enabled.

## ABI/module compatibility
The pinned Google artifacts are `vmlinux.symvers` SHA-256
`fd73f184ad17d41b2a1168dcc08a72d25226284da42254a250abc89f59899ce6`,
`abi_symbollist.raw` SHA-256
`75f644ab8d3208d0ee9de45664d831a1721a5a5c283c77dea3cae599884e62ed`, and QEMU
`initramfs.img` SHA-256
`ca5eb24e125981feff8b34095bc3b07ab7fcc8c8d44ffd06889bb4783a00da3b`. The ABI-list hash
is unchanged from the prior GKI build; the other two changed. The source build passed its
CRC comparison with all 4,508 exports. An earlier QEMU test found Google's system_dlkm virtio
PCI modules failed protected-symbol checks, and the `virtio_pci_modern_dev.ko` signature did not
verify against either the recovery-kernel certificate or the public `kernel_x86_64` vmlinux
certificate. The project therefore packages source-built, locally signed PCI transport modules
in the first-stage ramdisk; the candidate QEMU log confirms that the module loaded.
`make qemu-check` passed for Ruby 17068098; its inspected screenshot shows the Android welcome
screen. A repeat `make android-image` reported no partition or boot-file writes. Input and
physical hardware remain unverified.
