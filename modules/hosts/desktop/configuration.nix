{
  self,
  lib,
  ...
}: {
  flake.nixosModules.desktopConfiguration = {pkgs, ...}: {
    imports = with self.nixosModules; [
      desktopHardware
      basicConfiguration
    ];

    networking = {
      hostName = "nixos";
      nameservers = ["192.168.0.130"];
      dhcpcd.extraConfig = "nohook resolv.conf";
      #firewall.allowedTCPPorts = [ ... ];
      firewall.allowedUDPPorts = [5353 31382];
      wireless.enable = true;
      useDHCP = lib.mkDefault true;
    };

    # desktop
    programs.hyprland.enable = true;
    # https://github.com/NixOS/nixpkgs/pull/297434#issuecomment-2348783988
    systemd.services.display-manager.environment.XDG_CURRENT_DESKTOP = "X-NIXOS-SYSTEMD-AWARE";
    xdg.portal = {
      enable = true;
      extraPortals = [pkgs.xdg-desktop-portal-gtk pkgs.xdg-desktop-portal-hyprland];
    };

    programs.kdeconnect.enable = true;

    services.sunshine = {
      enable = true;
      autoStart = true;
      capSysAdmin = true;
      openFirewall = true;
      settings = {
        output_name = "0";
        capture = "kms";
      };
    };

    environment.sessionVariables.NIXOS_OZONE_WL = "1";

    hardware.keyboard.qmk.enable = true;

    fileSystems = {
      "/mnt/phoenixmedia" = {
        device = "192.168.0.130:/";
        fsType = "nfs";
        options = ["x-systemd.automount" "nfsvers=4.2" "noauto"];
      };
    };
    boot.supportedFilesystems = ["nfs"];

    # DO NOT CHANGE
    system.stateVersion = "25.05"; # Did you read the comment?

    boot.kernelParams = [
      "nvidia.NVreg_RegistryDwords=RMIntrLockingMode=1"
      #should this be here? investigate please
      "acpi_backlight=video"
    ];
  };
}
