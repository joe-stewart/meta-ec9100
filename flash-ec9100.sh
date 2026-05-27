#!/bin/bash
# flash-ec9100.sh — Flash ec9100 image to SD card, preserving vendor U-Boot
#
# Usage: ./flash-ec9100.sh <vendor-image> <wic.gz> <sd-device>
#
# Example:
#   ./flash-ec9100.sh SBC-EC9100-SSH-TF ec9100-image-ec9100.rootfs.wic.gz /dev/sda
#
# The vendor image is used to extract the raw U-Boot sectors (before partition 1).
# These are preserved after flashing the new rootfs image.

set -e

VENDOR_IMAGE="$1"
WIC_GZ="$2"
SD_DEV="$3"

if [ -z "$VENDOR_IMAGE" ] || [ -z "$WIC_GZ" ] || [ -z "$SD_DEV" ]; then
    echo "Usage: $0 <vendor-image> <wic.gz> <sd-device>"
    echo "  vendor-image : vendor SD image (SBC-EC9100-SSH-TF)"
    echo "  wic.gz       : Yocto build output (ec9100-image-ec9100.rootfs.wic.gz)"
    echo "  sd-device    : target SD card device (e.g. /dev/sda)"
    exit 1
fi

if [ ! -f "$VENDOR_IMAGE" ]; then
    echo "ERROR: vendor image not found: $VENDOR_IMAGE"
    exit 1
fi

if [ ! -f "$WIC_GZ" ]; then
    echo "ERROR: wic image not found: $WIC_GZ"
    exit 1
fi

if [ ! -b "$SD_DEV" ]; then
    echo "ERROR: not a block device: $SD_DEV"
    exit 1
fi

# Confirm before proceeding
echo "WARNING: This will overwrite $SD_DEV"
echo "  Vendor image : $VENDOR_IMAGE"
echo "  Yocto image  : $WIC_GZ"
read -p "Continue? [y/N] " confirm
if [ "$confirm" != "y" ] && [ "$confirm" != "Y" ]; then
    echo "Aborted."
    exit 0
fi

UBOOT_TMP=$(mktemp /tmp/uboot-sectors.XXXXXX)

echo "--- Extracting vendor U-Boot sectors..."
# i.MX6 U-Boot lives in raw sectors before partition 1 (starts at sector 20480)
# Copy everything before the first partition
sudo dd if="$VENDOR_IMAGE" of="$UBOOT_TMP" bs=512 count=20480 status=progress

echo "--- Flashing Yocto rootfs image..."
LOOP_FILE=$(mktemp /tmp/ec9100-wic.XXXXXX)
gunzip -c "$WIC_GZ" > "$LOOP_FILE"
sudo losetup -fP "$LOOP_FILE"
LOOP_DEV=$(sudo losetup -l | grep "$LOOP_FILE" | awk '{print $1}')
echo "Loop device: $LOOP_DEV"

echo "--- Writing rootfs partition..."
sudo dd if="${LOOP_DEV}p2" of="${SD_DEV}2" bs=4M status=progress
sync

echo "--- Restoring vendor U-Boot sectors..."
sudo dd if="$UBOOT_TMP" of="$SD_DEV" bs=512 count=20480 status=progress
sync

echo "--- Updating boot partition (kernel + DTB)..."
BOOT_MNT=$(mktemp -d /tmp/bootfs.XXXXXX)
sudo mount "${SD_DEV}1" "$BOOT_MNT"

DEPLOY_DIR=$(dirname "$WIC_GZ")
sudo cp "$DEPLOY_DIR/imx6ul-ec9100.dtb" "$BOOT_MNT/"
sudo cp "$DEPLOY_DIR/zImage-ec9100.bin" "$BOOT_MNT/zImage"
sync
sudo umount "$BOOT_MNT"

echo "--- Cleaning up..."
sudo losetup -d "$LOOP_DEV"
rm -f "$UBOOT_TMP" "$LOOP_FILE"
rmdir "$BOOT_MNT"

echo "--- Done. SD card is ready."
