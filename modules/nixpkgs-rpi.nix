{ nixos-raspberrypi, ... }:

{
  nixpkgs.overlays = [
    (final: prev: {
      rpi = import nixos-raspberrypi.inputs.nixpkgs {
        inherit (prev.stdenv.hostPlatform) system;
        # Only the unfree settings the system's config has: a missing
        # allowUnfreePredicate passed on anyway throws when it's read, and
        # the imported nixpkgs' check-meta.nix (26.11+) reads it for every
        # package.
        config = builtins.intersectAttrs {
          allowUnfree = null;
          allowUnfreePredicate = null;
          allowUnfreePackages = null;
        } prev.config;

        overlays = [
          nixos-raspberrypi.overlays.bootloader

          nixos-raspberrypi.overlays.pkgs

          nixos-raspberrypi.overlays.vendor-pkgs

          nixos-raspberrypi.overlays.vendor-firmware
          nixos-raspberrypi.overlays.vendor-kernel

          nixos-raspberrypi.overlays.kernel-and-firmware
        ];
      };
    })
  ];
}
