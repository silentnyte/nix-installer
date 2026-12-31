# nix-installer

[![built with nix](https://img.shields.io/static/v1?logo=nixos&logoColor=white&label=&message=Built%20with%20Nix&color=41439a)](https://builtwithnix.org)
[![CI](https://github.com/silentnyte/nix-installer/actions/workflows/ci.yaml/badge.svg)](https://github.com/silentnyte/nix-installer/actions/workflows/ci.yaml)
[![Renovate](https://img.shields.io/badge/renovate-enabled-brightgreen.svg)](https://renovatebot.com)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

Declarative, bootable NixOS minimal installer ISO images pre-configured with admin SSH keys for headless deployments with [`nixos-anywhere`](https://github.com/nix-community/nixos-anywhere).

## Features

- **Root SSH Access**: Pre-authorizes administrator SSH public keys for `root` and `nixos` users.
- **nixos-anywhere Ready**: Password authentication is disabled; root login via SSH key is enabled out of the box.
- **Fast ISO Generation**: Uses `zstd` compression level 6 for rapid ISO squashfs creation.
- **Multi-Architecture**:
    - `x86_64-linux`: Standard PC, server, and virtual machine (Proxmox, VMware, QEMU) UEFI/BIOS boots.
    - `aarch64-linux`: Standards-compliant UEFI ARM platforms and ARM virtual machines (Proxmox / QEMU with EDK2/OVMF).
- **Diagnostics Included**: Bundles `pciutils`, `usbutils`, `nvme-cli`, `btrfs-progs`, `jq`, `curl`, and modern Nix Flake tooling.

---

## Building the ISO

### Build for Current Host Architecture

```bash
nix build .#iso
```

The resulting ISO image will be placed in:

```bash
./result/iso/nixos-minimal-*.iso
```

### Build Explicit Target Architectures

```bash
# x86_64 (Intel / AMD)
nix build .#nixosConfigurations.iso-x86_64.config.system.build.isoImage

# aarch64 (ARM64 UEFI)
nix build .#nixosConfigurations.iso-aarch64.config.system.build.isoImage
```

---

## Deploying Systems with `nixos-anywhere`

1. **Boot the target machine** with the generated ISO (via USB drive, Ventoy, or Proxmox ISO storage).
2. Ensure the machine is connected to the network (DHCP is active on all interfaces by default).
3. Identify the target IP (or check via console / router DHCP leases).
4. Run `nixos-anywhere` from your workstation:
    ```bash
    nixos-anywhere --flake /persist/storage/nix-platform/nix-systems#<systemName> root@<TARGET_IP>
    ```

---

## Managing SSH Keys

Public SSH keys embedded into the installer images are defined in [`keys.nix`](./keys.nix). To add or update authorized keys, modify that file and rebuild the ISO:

---

## Note on ARM Single Board Computers (SBCs)

- **UEFI ARM** (e.g. ARM VMs on Proxmox, Ampere Altra servers, Apple Silicon with UEFI) can boot the `iso-aarch64` ISO directly.
- **ARM SBCs** (such as ODROID-M1S or Raspberry Pi) do not use standard PC UEFI/BIOS and typically cannot boot ISO-9660 images directly. For the ODROID-M1S, see [`nix-odroid-m1s`](https://github.com/silentnyte/nix-odroid-m1s) to produce bootable SD/eMMC images or use Hardkernel's `EMMC2UMS` utility.
