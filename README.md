# synex-zfsbootmenu

Synex integration for the official prebuilt ZFSBootMenu EFI image, used by Synex Server 13 for ZFS installs on UEFI.

## What it does

- Downloads the pinned upstream image (ZFSBootMenu v3.1.0, `zfsbootmenu-release-x86_64-v3.1.0-linux6.12.EFI`) from the ZFSBootMenu GitHub releases during package configuration, and accepts it only if its SHA256 matches the value in `debian/postinst`. The image is never fetched as "latest".
- Keeps a verified master copy in `/var/lib/synex-zfsbootmenu/VMLINUZ.EFI` and deploys it to `/boot/efi/EFI/ZBM/VMLINUZ.EFI`.
- Creates or reuses a `ZFSBootMenu` UEFI firmware entry, placed first in BootOrder. Other firmware entries, including Synex GRUB, are preserved as fallback.

It does not build a local image, install `generate-zbm` or dracut, change the pool `bootfs` property or set `org.zfsbootmenu` properties.

## Requirements

- amd64, UEFI, with the EFI System Partition mounted at `/boot/efi`
- A ZFS root filesystem
- Network access the first time the package is configured, unless a verified local master is already present

Secure Boot is not configured for the upstream image.

## Licensing

This repository contains only the Synex packaging, under GPL-3.0-or-later (see `LICENSE`). The ZFSBootMenu EFI image is not included or redistributed: it is downloaded from the upstream project and remains under the terms of ZFSBootMenu and the software it contains.

## Documentation

See [`debian/README.Debian`](debian/README.Debian) for recovery, removal and firmware details.

## Build

    ./build.sh