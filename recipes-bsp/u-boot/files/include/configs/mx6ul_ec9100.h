/* SPDX-License-Identifier: GPL-2.0+ */
/*
 * Copyright (C) 2016 Embest Technology
 * Author: Joe Stewart <joe@joestewart.com>
 *
 * Configuration settings for the Embest SBC-EC9100 board.
 */
#ifndef __MX6UL_EC9100_CONFIG_H
#define __MX6UL_EC9100_CONFIG_H

#include <asm/arch/imx-regs.h>
#include <linux/sizes.h>
#include <linux/stringify.h>
#include "mx6_common.h"
#include <asm/mach-imx/gpio.h>

/* UART3 - ttymxc2 - schematic sheet 7 */
#define CFG_MXC_UART_BASE		UART3_BASE

/* MMC - SD on USDHC1, eMMC on USDHC2 - schematic sheet 8 */
#ifdef CONFIG_FSL_USDHC
#define CFG_SYS_FSL_ESDHC_ADDR		USDHC1_BASE_ADDR
#define CFG_SYS_FSL_USDHC_NUM		2
#endif

/* Physical Memory Map */
#define PHYS_SDRAM			MMDC0_ARB_BASE_ADDR
#define CFG_SYS_SDRAM_BASE		PHYS_SDRAM
#define CFG_SYS_INIT_RAM_ADDR		IRAM_BASE_ADDR
#define CFG_SYS_INIT_RAM_SIZE		IRAM_SIZE

/* Ethernet - ENET1, KSZ8081 at PHY addr 2 - schematic sheet 10 */
#ifdef CONFIG_CMD_NET
#define CFG_FEC_ENET_DEV		0
#define CFG_FEC_MXC_PHYADDR		0x2
#endif

#endif
