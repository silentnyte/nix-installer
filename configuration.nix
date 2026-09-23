{
  lib,
  pkgs,
  modulesPath,
  ...
}:
with lib; let
  authorizedKeys = import ./keys.nix;
in {
  imports = [
    "${modulesPath}/installer/cd-dvd/installation-cd-minimal.nix"
  ];

  # Fast squashfs compression for faster ISO builds
  isoImage.squashfsCompression = "zstd -Xcompression-level 6";

  # OpenSSH server with root login via authorized SSH keys for nixos-anywhere
  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "yes";
      PasswordAuthentication = false;
    };
  };

  # Embed admin public keys into root and nixos users
  users.users = {
    root.openssh.authorizedKeys.keys = authorizedKeys;
    nixos.openssh.authorizedKeys.keys = authorizedKeys;
  };

  # Enable modern Nix CLI features
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
      "pipe-operators"
    ];
    warn-dirty = false;
  };

  networking.hostName = "nixos-installer";

  # Useful diagnostic & recovery tools
  environment.systemPackages = with pkgs; [
    curl
    wget
    gitMinimal
    jq
    pciutils
    usbutils
    nvme-cli
    btrfs-progs
    efibootmgr
  ];
}
