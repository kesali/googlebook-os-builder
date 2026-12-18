# Every download: official prebuilts used unchanged, and source we build because we change it
# or no suitable prebuilt exists. Read the release tag or version; the build checks the Git
# commit ID or archive SHA-256 next to it.

# Unchanged official Ruby recovery.
# SHA-256 is for the unzipped image, not its transport ZIP.
RUBY_RECOVERY_BUILD := 17068098
RUBY_RECOVERY_SHA := 8e261724a752b5d9518b0ce845ae518e90458464610ac0138630eaaeb283b869
RUBY_RECOVERY_URL := https://dl.google.com/device/recovery/ruby-user/$(RUBY_RECOVERY_BUILD)/recovery.zip
RUBY_RECOVERY_MEMBER := android-desktop_signed_recovery_image.bin

# Google's Android 17 kernel, June 2026 release 78. Built from source because the instruction
# emulator below must be compiled into it. The recovery image's kernel matches this tag and
# GKI_BUILD; the build checks that the tag still points to this commit.
KERNEL_TAG := android17-6.18-2026-06_r78
KERNEL_REV := fd96145aca6763c9b258f9cb11df19d184aae278
KERNEL_URL := https://android.googlesource.com/kernel/common

# AOSP's lpmake for disposable super-layout experiments. No suitable official standalone
# host prebuilt found. Android 16's liblp format supports this recovery image's metadata;
# commits peeled from android-16.0.0_r1. Build unchanged source with Debian host libraries.
LP_CORE_REV := 68be0c2c0006a0740d0b1809abe4717308f90d15
LP_CORE_URL := https://android.googlesource.com/platform/system/core
LP_EXTRAS_REV := 5578b78e335df1e6d19ddb5bdb26639d383cfdfb
LP_EXTRAS_URL := https://android.googlesource.com/platform/system/extras

# The USB's EFI loader is Debian's GRUB (grub-efi-amd64-bin in docker/Dockerfile), unchanged.

# Google's own build of KERNEL_TAG, the kernel in the recovery image. Its symbol list
# (CRCs) is what our rebuild must match. The compiler and pahole commits below have no
# release tags; compare them with this build's manifest, which lists every commit used:
# .../$(GKI_BUILD)/kernel_x86_64/latest/raw/manifest_$(GKI_BUILD).xml
GKI_BUILD := 16943297
GKI_SYMVERS_URL := https://ci.android.com/builds/submitted/$(GKI_BUILD)/kernel_x86_64/latest/raw/vmlinux.symvers
GKI_SYMVERS_SHA := fd73f184ad17d41b2a1168dcc08a72d25226284da42254a250abc89f59899ce6
# The exports vendor (unsigned) modules may use. Like Google's build, ours keeps only these
# and what Google's own modules use (CONFIG_TRIM_UNUSED_KSYMS).
GKI_ABI_URL := https://ci.android.com/builds/submitted/$(GKI_BUILD)/kernel_x86_64/latest/raw/abi_symbollist.raw
GKI_ABI_SHA := 75f644ab8d3208d0ee9de45664d831a1721a5a5c283c77dea3cae599884e62ed
# QEMU's virtio drivers (GPU, input, network), prebuilt by Google for this same kernel in its
# virtual-device build. Only the modules listed in android/module_ramdisk/install.list are used.
GKI_VIRT_URL := https://ci.android.com/builds/submitted/$(GKI_BUILD)/kernel_virt_x86_64/latest/raw/initramfs.img
GKI_VIRT_SHA := ca5eb24e125981feff8b34095bc3b07ab7fcc8c8d44ffd06889bb4783a00da3b

# Google's compilers for that kernel. Each repository holds many versions; we fetch
# only the *_DIR we need. Git verifies the commits.
CLANG_URL := https://android.googlesource.com/platform/prebuilts/clang/host/linux-x86
CLANG_REV := 4a7d0a5e443c27d8f68fbd46abfab464e1355a69
CLANG_DIR := clang-r584948c
RUST_URL := https://android.googlesource.com/platform/prebuilts/rust-toolchain/linux-x86
RUST_REV := 844e1621bcf67c25ceae15bdd3ddd698cbe8df7c
RUST_DIR := 1.91.1.p3
BINDGEN_URL := https://android.googlesource.com/platform/prebuilts/clang-tools
BINDGEN_REV := 4155cb466dcd9b53c6f873829c53aa6f905449dd

# pahole (writes the kernel's BTF type information), built from Google's source. Google's
# kernel build compiles this same commit (Kleaf's pahole_from_sources); the prebuilt in
# kernel/prebuilts/build-tools is an older pahole (1.27).
DWARVES_URL := https://android.googlesource.com/platform/external/dwarves
DWARVES_REV := d884153887ce06fec729061016f7a0b412f08fc6

# QEMU's softpipe fallback plus laptop RADV/Zink, ANV and Broadwell HasVK. Built from source:
# Mesa publishes no Android binaries; selected hardware recipes carry our source patches.
MESA_VERSION := 26.3.2
MESA_URL := https://archive.mesa3d.org/mesa-$(MESA_VERSION).tar.xz
MESA_SHA := a517285df253e605b5f5cb3ed600c2b2d44540e32ce46aa118d244bec89b103d
LIBDRM_VERSION := 2.4.134
LIBDRM_URL := https://dri.freedesktop.org/libdrm/libdrm-$(LIBDRM_VERSION).tar.xz
LIBDRM_SHA := ac5e74d157830eb8bee44c6a6bf3ad49774ef0dd2a72bdad74a8f20308b52a95
EXPAT_VERSION := 2.11.0
EXPAT_URL := https://github.com/libexpat/libexpat/releases/download/R_2_11_0/expat-$(EXPAT_VERSION).tar.xz
EXPAT_SHA := 61e7614b602201c28a189dafee78f5bceaee192bbde46a930752ff09cf5542fa

# AMD's runtime firmware, unchanged from linux-firmware's official release.
# SHA-256: https://cdn.kernel.org/pub/linux/kernel/firmware/sha256sums.asc
FIRMWARE_VERSION := 20261124
FIRMWARE_URL := https://cdn.kernel.org/pub/linux/kernel/firmware/linux-firmware-$(FIRMWARE_VERSION).tar.xz
FIRMWARE_SHA := 2cabe10253005f55bf4bbc0ebb25c0964d66f7c4121ffa47853ff1e70ea1aa54

# LineageOS's upstream minigbm includes its Mesa GBM backend. There is no matching Android
# prebuilt, and Google's allocator lacks AMD support. lineage-23.2's current commit; the
# archive SHA was calculated from this upstream HTTPS URL (the project has no release tags).
MINIGBM_REV := 51b97430ef97474b386bc958d67e5171a86d0d76
MINIGBM_URL := https://codeload.github.com/LineageOS/android_external_minigbm-upstream/tar.gz/$(MINIGBM_REV)
MINIGBM_SHA := e73e16a4d9ae15a49faf299ad14be928bed96004dfb26decd6135d33b75db7f0

# Platform headers for minigbm, not a platform build. These are the peeled commits of
# android-17.0.0_r2 in the named AOSP repositories; git-fetch.sh verifies every file.
ANDROID_HEADERS_TAG := android-17.0.0_r2
ANDROID_CORE_REV := f27a8b52f9bf2b6c185c244ea0d7373df6ecfd8a
ANDROID_LOGGING_REV := c9c510f8657ae7a57295409d3c24301122c4105b
ANDROID_HARDWARE_REV := 702e817de0374fffa5ba6d5edf4a6389cbe54d59
ANDROID_NATIVE_REV := 593e3052380a5890d9c5fcefcda1e7275f6a2c01
ANDROID_DMABUF_REV := 2b24eeb3ee79c84007d9801df4a8ef94a8a7a289
ANDROID_BASE_REV := fb6ac5c11eca32643491c8132575f33418d7f545
ANDROID_INTERFACES_REV := ad6c3f901a7d9bcd7129c59c6b2bd59348c8e356

# Only the official AIDL compiler is used. SHA-256 calculated after checking Google's
# published SHA-1 (repository2-3.xml): 70954e99f4c3d9d46ee70fa32624672fe7cd6ebe.
ANDROID_BUILDTOOLS_VERSION := 37
ANDROID_BUILDTOOLS_URL := https://dl.google.com/android/repository/build-tools_r$(ANDROID_BUILDTOOLS_VERSION)_linux.zip
ANDROID_BUILDTOOLS_SHA := 01af179347cbcd9c208b7f8171f7b21f6dd1d2f85bcd15e88caa51d5d7b86060

# NDK r30's SHA-256 was calculated after checking Google's published SHA-1:
# 5107f898313790e449e87eee2183d9a20602dee9 (developer.android.com/ndk/downloads).
NDK_URL := https://dl.google.com/android/repository/android-ndk-r30-linux.zip
NDK_SHA := 753611f410d002cfcd3f3dc2ef49aad532089d3180b436c060a90bf0fcb64df2

# Only software KeyMint/Gatekeeper and their missing dependencies are taken from here.
# Google's published SHA-1: a266cfbcf4d6c769b166c0af4d68eff0e4f4a5e3.
ANDROID_EMU_URL := https://dl.google.com/android/repository/sys-img/google_apis/x86_64-37.0_r08.zip
ANDROID_EMU_SHA := 75ed072b88f9bb7edde0e3d22427deddbdad8be168b058a79269b55de40f6f25

# Google's platform crypto uses SHA-NI without runtime dispatch. Always use this
# ABI-checked runtime-dispatched build on supported CPUs. The pinned emulator
# lacks required exports. Churro identifies this commit by its recovery export window
# (SSL_get_signature_algorithm_used, no CBS_get_u48).
BORINGSSL_REV := e2da59b2d9e85f20a87d4b9116bc4a3de3525603
BORINGSSL_URL := https://codeload.github.com/google/boringssl/tar.gz/$(BORINGSSL_REV)
BORINGSSL_SHA := d9d20cb1df6a717908eda2340bd222f547d2fe6e3fc46900449da6d214c5bf5d
# Official host Go runs upstream's FIPS integrity-hash injector, not target Android code.
# SHA-256 verified against https://go.dev/dl/?mode=json&include=all.
BORINGSSL_GO_VERSION := 1.27.5
BORINGSSL_GO_URL := https://go.dev/dl/go$(BORINGSSL_GO_VERSION).linux-amd64.tar.gz
BORINGSSL_GO_SHA := 174b28eaedab04ef98bf14ee72d24122d14f66fcde618c76028b61d9f88fff91

# HttpEngine 150.0.7871.41 has a different BoringSSL/C++ ABI from platform crypto.
# Pin verified against chromium/src's 150.0.7871.41 DEPS, not inferred from exported symbols.
# No compatible official prebuilt; restore upstream CPU dispatch without patching its source.
HTTPENGINE_VERSION := 150.0.7871.41
HTTPENGINE_CRYPTO_REV := 3a9254f16eda7a4c5d2260039ff23456a0a34de4
HTTPENGINE_CRYPTO_URL := https://codeload.github.com/google/boringssl/tar.gz/$(HTTPENGINE_CRYPTO_REV)
HTTPENGINE_CRYPTO_SHA := d5e7a5068527ac857c0b84f816c439cca7a8d63659393a54d540f33b12d2747d
