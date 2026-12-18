{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: let
  cfg = config.slay.secure-boot;
in {
  imports = [
    inputs.lanzaboote.nixosModules.lanzaboote
  ];

  options.slay.secure-boot = {
    enable = lib.mkEnableOption "Secure Boot using Lanzaboote";

    installTools = lib.mkEnableOption "Secure Boot and UEFI boot management tools";
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.installTools {
      environment.systemPackages = with pkgs; [
        sbctl
        efibootmgr
      ];
    })

    (lib.mkIf cfg.enable {
      # Lanzaboote installs and signs its own systemd-boot compatible entries.
      boot.loader.systemd-boot.enable = lib.mkForce false;
      boot.loader.grub.enable = lib.mkForce false;

      boot.lanzaboote = {
        enable = true;
        pkiBundle = "/var/lib/sbctl";
      };
    })
  ];
}
