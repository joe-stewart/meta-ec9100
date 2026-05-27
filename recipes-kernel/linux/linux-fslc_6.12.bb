# Copyright (C) 2016 Embest Technology
# Author: Joe Stewart <joe@joestewart.com>
# Released under the MIT license (see COPYING.MIT for the terms)

SUMMARY = "Linux kernel for Embest SBC-EC9100"

require recipes-kernel/linux/linux-imx.inc

FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI = "git://github.com/Freescale/linux-fslc.git;branch=${KBRANCH};protocol=https \
    file://0001-ARM-dts-imx6ul-Add-Embest-SBC-EC9100-board-support.patch \
"

LINUX_VERSION = "6.12.20"
KBRANCH = "6.12.x+fslc"
SRCREV = "844aa3471b97053b0a59f68d36dc6f796338b562"

KBUILD_DEFCONFIG = "imx_v6_v7_defconfig"

LOCALVERSION = "-fslc"

COMPATIBLE_MACHINE = "ec9100"
