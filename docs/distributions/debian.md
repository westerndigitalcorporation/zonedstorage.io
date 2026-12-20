---
id: debian
title: Debian
sidebar_label: Debian
---

import {
KernelTableHeader,
FileSystemsDeviceMapperTableHeader,
KernelTabledata,
FileSystemDevicMapperTabledata
} from '/src/components/Distro';

# Debian

*<a href="https://www.debian.org" target="_blank">Debian</a>* is one of
the earliest Unix-like operating systems based on the Linux kernel.
*Debian* can be shipped with different operating system kernels, such as
Linux, *kFreeBSD* or *GNU Hurd*.

## Supported Zoned Block Devices

The table below shows the supported types of zoned block devices for the
most recent distribution releases.

<div>
    <table class="table-dist">
        <KernelTableHeader></KernelTableHeader>
        <KernelTabledata></KernelTabledata>
    </table>
</div>

## Supported File Systems and Device Mapper Targets

All supported Debian releases offer support for all kernel components currently
supporting zoned block devices.

<div>
    <table class="table-dist">
        <FileSystemsDeviceMapperTableHeader>
        </FileSystemsDeviceMapperTableHeader>
        <FileSystemDevicMapperTabledata>
        </FileSystemDevicMapperTabledata>
    </table>
</div>

## Available Pre-Compiled Packages

Since Debian release 13 (trixie), a comprehensive set of pre-compiled
application and library packages support zoned block devices.

Available packages are:

* System utilities packages:
    - *util-linux* (*blkzone* utility)
    - *nvme-cli*
    - *sg3-utils*

* Libraries related packages:
    - *libblkid1* (and *libblkid-dev*)
    - *libnvme1t64* (and *libnvme-dev*, the library *nvme-cli* is built on)
    - *libzbd2t64* (and *libzbd-dev*)
    - *zbd-utils* (includes both command line and graphical tools)

* File systems related packages:
    - *zonefs-tools*
    - *btrfs-progs*
    - *f2fs-tools*

* Device Mapper related packages:
    - *dm-zoned-tools*
