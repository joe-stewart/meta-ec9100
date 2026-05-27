# meta-ec9100

Yocto BSP layer for the Embest SBC-EC9100 (NXP i.MX6UL).

The EC9100 is an i.MX6UL-based single board computer. This layer provides the
kernel, device tree, and image recipe for the EC9100. It is intentionally
minimal — a stable, reproducible base to build on rather than a full-featured
distribution.

## Current Status

The board boots, SSH is accessible, and the PFUZE3001 PMIC probes correctly.

## ⚠ Security Warning

This image is built with `debug-tweaks` and `EXTRA_IMAGE_FEATURES += "debug-tweaks"` enabled. This means:

- Root login is enabled with no password
- SSH root access is open
- The image is **not suitable for any network-exposed or production use** in this state

Before deploying outside a trusted development environment, remove `debug-tweaks`
from the image recipe, set a root password, and restrict SSH access.

## U-Boot

The vendor U-Boot is retained as-is on the SD card boot partition. We do not
build or replace it. The vendor U-Boot handles SPL, DDR initialization, and boot
loading correctly for this board and there is no reason to disturb it right now.

The intent is to migrate to a mainline or FSLC U-Boot built through Yocto
(meta-freescale provides `u-boot-fslc`). The main motivation for doing this
eventually is to own the DDR calibration and initialization rather than depending
on the vendor binary.

Vendor BSP source is available from the
[EMTOP-TECH GitHub](https://github.com/EMTOP-TECH/SBC-EC9100).

## Layer Dependencies

- [poky](https://git.yoctoproject.org/poky) — branch: scarthgap
- [meta-openembedded](https://github.com/openembedded/meta-openembedded) — branch: scarthgap
- [meta-freescale](https://github.com/Freescale/meta-freescale) — branch: scarthgap

## PFUZE3001 — The Only Real Difference From Vendor DTS

The device tree was derived from the vendor DTS with one functional difference:
the removal of `regulator-ramp-delay` from the PFUZE3001 SW1 regulator node.

The vendor DTS was written targeting a PFUZE3000 PMIC, which supports
configurable ramp delay on SW1. The EC9100 board uses a PFUZE3001. The kernel
driver (`drivers/regulator/pfuze100-regulator.c`) explicitly does not support
ramp delay for the PFUZE3001:

```c
case PFUZE3001:
    /* no dynamic voltage scaling for PF3001 */
    reg_has_ramp_delay = false;
    break;
```

When `regulator-ramp-delay` is present in the DTS for a PFUZE3001, the driver
returns `-EACCES` when registering SW1, causing the entire PFUZE probe to fail:

```
pfuze100-regulator 0-0008: register regulatorSW1 failed
pfuze100-regulator 0-0008: probe with driver pfuze100-regulator failed with error -13
```

With the line removed, the PFUZE3001 probes cleanly:

```
pfuze100-regulator 0-0008: pfuze3001 found.
```

This is the only meaningful functional difference between the vendor DTS and ours.

## Device Tree

The DTS is added to the kernel source tree via a patch. The patch is the source
of truth. Anyone needing to modify the DTS should work from the vendor DTS and
the kernel source directly — the ramp-delay issue documented above is the only
deviation from the vendor DTS worth noting.

## Build

```bash
cd <your-build-dir>
source <path-to-poky>/oe-init-build-env <build-dir>
bitbake ec9100-image
```

For a clean build:

```bash
rm -rf tmp sstate-cache && bitbake ec9100-image
```

## Flash Procedure

A flash script is provided that handles the full procedure — extracting the
vendor U-Boot, flashing the new image, restoring U-Boot, and updating the kernel
and DTB.

You will need:

- The vendor SD image (`SBC-EC9100-SSH-TF`) from the
  [EMTOP-TECH GitHub](https://github.com/EMTOP-TECH/SBC-EC9100)
- The Yocto build output (`ec9100-image-ec9100.rootfs.wic.gz`)
- The target SD card device (e.g. `/dev/sda`)

```bash
sudo ./flash-ec9100.sh <vendor-image> <wic.gz> <sd-device>
```

Example:

```bash
sudo ./flash-ec9100.sh ~/Downloads/SBC-EC9100-SSH-TF \
    tmp/deploy/images/ec9100/ec9100-image-ec9100.rootfs.wic.gz \
    /dev/sda
```

The script will confirm before writing anything.
