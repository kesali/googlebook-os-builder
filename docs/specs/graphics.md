# Graphics

**Status:** partial — native Vulkan profiles and RADV's HWUI queue emulation are unverified;
QEMU retains its softpipe fallback.
**Last verified:** 2026-12-18 — `JOBS=8 make mesa`, `JOBS=8 make minigbm boringssl` and
`JOBS=8 make qemu-check` pass with Mesa 26.3.2 and Android 17 r2 headers. The screenshot in
`out/qemu/screen.png` reaches SetupWizard welcome with softpipe; input was not checked.

## Goal
Provide a software fallback and best-effort native graphics across more x86-64-v3 laptops,
keeping model-specific behavior separate from GPU-family selection.

## Current state
The pinned Google vendor image includes the ANV HAL at `lib64/hw/vulkan.intel.so`; keep it
unchanged. The Mesa 26.3.2 build uses Expat 2.11.0 and provides RADV/Zink, Broadwell HasVK
and softpipe. A post-fs-data selector maps bound amdgpu to RADV/Zink, i915/Xe to Google's
ANV, and known Intel PCI ID `8086:1616` to Mesa HasVK; unknown drivers use softpipe. It
prefers the GPU marked `boot_vga`.
Mesa 26.3.2 has built successfully, and minigbm compiles against the Android 17 r2 headers.
The updated image passes bounded QEMU smoke; its screenshot reaches SetupWizard welcome with
softpipe. Input and native physical graphics remain unverified.
The pinned drivers expose no stable graphics-generation sysfs attribute, so other i915 devices
try ANV even if they predate its Gfx9 support. Device quirks now use a separate boot property,
though GRUB still identifies the two known models by their existing GPU IDs. The image build
preserved Google's ANV HAL byte-for-byte and installed Mesa HasVK. The selector completes
synchronously at `post-fs-data`; the selected profile runs at `load-bpf-programs`, before
Zygote and SurfaceFlinger. This ordering was verified with softpipe in QEMU, not on physical
GPUs. HasVK's ELF SONAME is `libvulkan_intel_hasvk.so`, while its HAL filename is
`vulkan.intel_hasvk.so`; loader acceptance, physical-device selector timing and binding,
multi-GPU behavior, and graphics on other physical devices remain unverified.

AMD, ANV and HasVK profiles select Vulkan for HWUI and RenderEngine. RADV exposes a
second, emulated graphics queue to Android HWUI using Mesa's common queue runtime; both
queues share the same hardware queue. HasVK uses its upstream queue-count override, which
requires the kernel's engine query. Neither queue setup nor the native Vulkan profiles
have been verified on physical hardware. Google's ANV queue count is also unverified.
The softpipe profile is selected for QEMU and unknown GPUs, not automatically after a
native Vulkan failure.

The owner reports the MSI display works; earlier logs show RADV and an initial
SurfaceFlinger failure before the AMD profile was applied. The latest recovered MSI logs
are incomplete and cannot verify startup ordering. They show a detected USB camera and
provider crashes during hardware JPEG initialization; the cause remains unverified.
The owner reports Lenovo graphics working; diagnostic logs show i915 and Mesa Intel HD
Graphics 5500 rendering. Its property-only HasVK profile action ran after Zygote and
SurfaceFlinger started, so that boot did not use the new startup ordering. No SurfaceFlinger
crash was found in the retained logs. The generic i915 module-load alias passed GKI and image
checks. Google's Xe module remains included; binding and display on another device remain
untested.

## Decisions
- Keep softpipe as the verified QEMU fallback. Build Mesa without LLVM; RADV uses ACO.
- Use experimental runtime driver-family selection. Keep the known Broadwell HasVK profile
  for `8086:1616`; unclassified i915/Xe devices try ANV. Unknown drivers use softpipe.
- Keep device quirks on a separate property. GRUB still maps the known MSI/Lenovo GPU IDs
  to their device profiles; replacing those proxies with verified model identification remains
  future work.
- Use Vulkan HWUI and RenderEngine on native AMD and Intel profiles; retain software GL
  for QEMU and unrecognized GPUs.
- Use upstream `android-strict=false` for native RADV/ANV/HasVK capabilities. This affects
  all RADV clients, so do not claim CTS or app compatibility without testing.
- Do not ship the separate RadeonSI VA-API camera driver or shared AMD helper. Camera
  operation after their removal is not established.
- Retain the source patches for DRM-master release, RADV YV12/AHB queries and aligned
  planar pitches. Preserve Google's allocator/composer ABI checks.
- Use minigbm's upstream property-based Mesa selection. Do not add host-GPU passthrough.

## Files
- [sources.mk](../../sources.mk) — pinned Mesa, libdrm and Expat.
- [scripts/mesa.sh](../../scripts/mesa.sh) and
  [scripts/minigbm.sh](../../scripts/minigbm.sh) — graphics builds.
- [hardware/drivers/drm-handoff/mesa-drm-master.patch](../../hardware/drivers/drm-handoff/mesa-drm-master.patch) —
  composer/display handoff.
- [hardware/drivers/amdgpu/mesa-radv-yv12.patch](../../hardware/drivers/amdgpu/mesa-radv-yv12.patch)
  and [minigbm-yuv-pitch.patch](../../hardware/drivers/amdgpu/minigbm-yuv-pitch.patch) —
  video buffer compatibility.
- [mesa-radv-hwui-queues.patch](../../hardware/drivers/amdgpu/mesa-radv-hwui-queues.patch) —
  Android HWUI queue emulation.
- [android/system_ext/graphics-select.sh](../../android/system_ext/graphics-select.sh) —
  early runtime driver-family selection.
- [hardware/drivers/i915/system_ext/graphics-intel-anv.rc](../../hardware/drivers/i915/system_ext/graphics-intel-anv.rc)
  and [hardware/drivers/i915/system_ext/graphics-intel-hasvk.rc](../../hardware/drivers/i915/system_ext/graphics-intel-hasvk.rc) —
  Intel Vulkan profiles.
- [hardware/drivers/amdgpu/system_ext/graphics-amd.rc](../../hardware/drivers/amdgpu/system_ext/graphics-amd.rc) —
  shared AMD profile; [hardware/msi-modern-15-b7m/system_ext/display-msi.rc](../../hardware/msi-modern-15-b7m/system_ext/display-msi.rc)
  retains the MSI panel quirk.
- [docs/research/mesa-anv-android-feasibility.md](../research/mesa-anv-android-feasibility.md) —
  upstream ANV build findings and remaining limits.

## Verify
Run `make test`, `make android-image` and `make qemu-check`; inspect the screenshot and
confirm softpipe. This does not prove native GPU or camera behavior. On hardware, check the
selected profile, native display, and SurfaceFlinger/HWUI renderer logs.

## Pitfalls
- Missing labels on GPU `uevent`, vendor, device or subsystem files can make libdrm skip
  the GPU and cause SurfaceFlinger to fail.
- RADV GFX9 linear YUV planes require 256-byte pitch alignment; keep the minigbm
  alignment and regression tests.
- Native Vulkan HWUI requires two graphics queues; a missing queue or incompatible
  gralloc can prevent applications or the desktop from starting.
- Meson uses `meson.options`; use `--wrap-mode=nofallback` to avoid its bundled Expat.
- Publish only changed build outputs; otherwise skipped Meson install targets can still
  rewrite timestamps.

## Actions
- [ ] Verify native Vulkan rendering on AMD and Intel — done when HWUI and RenderEngine
  start, queue synchronization works, and display and input work on both laptops.
- [ ] Verify Intel Vulkan HAL loading — done when ANV works on Gfx9+ and HasVK works on
  Broadwell without loader errors.
- [ ] Verify the new startup ordering on laptops — done when selected profiles precede the
  first Zygote and SurfaceFlinger starts without an initial graphics crash.
- [ ] Diagnose the camera — done when the cause of the provider's hardware JPEG failure is
  established.

### Ideas (not approved)
- Accelerated QEMU rendering; compare virgl/Venus options before implementation.
