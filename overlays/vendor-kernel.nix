let
  # the latter value is retained when can't be merged
  recursiveMerge =
    pkgs:
    with pkgs.lib;
    attrList:
    let
      f =
        attrPath:
        zipAttrsWith (
          n: values:
          if tail values == [ ] then
            head values
          else if all isList values then
            unique (concatLists values)
          else if all isAttrs values then
            f (attrPath ++ [ n ]) values
          else
            last values
        );
    in
    f [ ] attrList;

  mkLinuxFor =
    pkgs: version: models:
    let
      argsFor = (import ../pkgs/linux-rpi/kernels.nix { inherit pkgs; })."v${version}";
      # Backport of upstream 10a47fb67340, vendored because nixpkgs 26.11
      # doesn't provide kernelPatches.tools_128bit_types
      # (see https://github.com/NixOS/nixpkgs/pull/581990).
      # Stable picked it up in these releases, where it no longer applies.
      u128FixedIn = {
        "6.1" = "6.1.193";
        "6.6" = "6.6.163";
        "6.12" = "6.12.119";
        "6.18" = "6.18.65";
      };
      needsU128Backport = pkgs.lib.versionOlder argsFor.modDirVersion (
        u128FixedIn.${pkgs.lib.versions.majorMinor argsFor.modDirVersion} or "7.3"
      );
      linuxVersionForModel = rpiModel: {
        # in nixpkgs this is also in pkgs.linuxKernel.packages.<...>
        # see also https://github.com/NixOS/nixos-hardware/pull/927
        # linux_rpi4_v6_6_28 = pkgs.linux_rpi4.override {
        #   argsOverride = linux_v6_6_28_argsOverride pkgs;
        # };

        # as in https://github.com/NixOS/nixpkgs/blob/master/pkgs/top-level/linux-kernels.nix#L91
        "linux_rpi${rpiModel}_v${version}" = pkgs.callPackage ../pkgs/linux-rpi/package.nix (
          recursiveMerge pkgs [
            {
              # argsOverride = argsFor.argsOverride;
              kernelPatches =
                with pkgs.kernelPatches;
                [
                  bridge_stp_helper
                  request_key_helper
                ]
                # linux-headers >= 7.3 use __u128 in arm64 UAPI headers, older
                # kernel trees lack the matching typedef in tools/ and fail to
                # build tools/bpf/resolve_btfids natively on aarch64.
                ++ pkgs.lib.optional needsU128Backport {
                  name = "tools-linux-types-add-128-bit-integer-types";
                  patch = ../pkgs/linux-rpi/patches/tools-linux-types-add-128-bit-integer-types.patch;
                };
              inherit rpiModel;
            }
            argsFor
          ]
        );

        # https://github.com/NixOS/nixpkgs/blob/master/pkgs/os-specific/linux/kernel/linux-rpi.nix
        # overriding other override like this doesn't work
        # linux_rpi5 = final.linux_rpi4.override {
        #   rpiVersion = 5;
        #   argsOverride.defconfig = "bcm2712_defconfig";
        # };
        # linux_rpi5_v6_6_28 = final.linux_rpi4_v6_6_28.override {
        #   rpiVersion = 5;
        #   argsOverride = (linux_v6_6_28_argsOverride pkgs) // {
        #     defconfig = "bcm2712_defconfig";
        #   };
        # };
      };
    in
    map linuxVersionForModel models;

in
final: prev:
prev.lib.mergeAttrsList (
  builtins.concatLists [
    (mkLinuxFor final "6_18_64" [
      "02"
      "3"
      "4"
      "5"
    ])
    (mkLinuxFor final "6_18_59" [
      "02"
      "3"
      "4"
      "5"
    ])
    (mkLinuxFor final "6_18_52" [
      "02"
      "3"
      "4"
      "5"
    ])
    (mkLinuxFor final "6_18_42" [
      "02"
      "3"
      "4"
      "5"
    ])
    (mkLinuxFor final "6_18_39" [
      "02"
      "3"
      "4"
      "5"
    ])
    (mkLinuxFor final "6_18_34" [
      "02"
      "3"
      "4"
      "5"
    ])
    (mkLinuxFor final "6_18_33" [
      "02"
      "3"
      "4"
      "5"
    ])
    (mkLinuxFor final "6_12_87" [
      "02"
      "3"
      "4"
      "5"
    ])
    (mkLinuxFor final "6_12_85" [
      "02"
      "3"
      "4"
      "5"
    ])
    (mkLinuxFor final "6_12_75" [
      "02"
      "3"
      "4"
      "5"
    ])
    (mkLinuxFor final "6_12_47" [
      "02"
      "3"
      "4"
      "5"
    ])
    (mkLinuxFor final "6_12_44" [
      "02"
      "3"
      "4"
      "5"
    ])
    (mkLinuxFor final "6_12_34" [
      "02"
      "3"
      "4"
      "5"
    ])
    (mkLinuxFor final "6_12_25" [
      "02"
      "3"
      "4"
      "5"
    ])
    (mkLinuxFor final "6_6_74" [
      "02"
      "4"
      "5"
    ])
    (mkLinuxFor final "6_6_51" [
      "02"
      "4"
      "5"
    ])
    (mkLinuxFor final "6_6_31" [
      "4"
      "5"
    ])
    (mkLinuxFor final "6_6_28" [
      "4"
      "5"
    ])
    (mkLinuxFor final "6_1_73" [
      "4"
      "5"
    ])
    (mkLinuxFor final "6_1_63" [
      "4"
      "5"
    ])
  ]
)
