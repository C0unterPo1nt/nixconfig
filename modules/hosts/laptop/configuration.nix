{self, ...}: {
  flake.nixosModules.laptopConfiguration = {...}: {
    imports = with self.nixosModules; [
      laptopHardware
      basicConfiguration
    ];

    networking = {
      hostName = "laptop";
      #firewall.allowedTCPPorts = [ ... ];
      firewall.allowedUDPPorts = [5353 31382];
    };

    hardware.bluetooth = {
      enable = true;
      powerOnBoot = false;
    };

    services.thermald.enable = true; # Prevents cpu overheating
    services.tlp.enable = true; # Power Management
    hardware.nvidia.prime = {
      offload.enable = true;
      intelBusId = "PCI:0@0:2:0";
      nvidiaBusId = "PCI:1@0:0:0";
    };

    # desktop
    programs.hyprland.enable = true;
    # https://github.com/NixOS/nixpkgs/pull/297434#issuecomment-2348783988
    systemd.services.display-manager.environment.XDG_CURRENT_DESKTOP = "X-NIXOS-SYSTEMD-AWARE";

    environment.sessionVariables.QT_AUTO_SCREEN_SCALE_FACTOR = "true";

    # phoenixmedia nas mount
    fileSystems = {
      "/mnt/phoenixmedia" = {
        device = "192.168.0.130:/";
        fsType = "nfs";
        options = ["x-systemd.automount" "nfsvers=4.2" "noauto"];
      };
    };
    boot.supportedFilesystems = ["nfs"];

    # DO NOT DELETE
    system.stateVersion = "25.05"; # Did you read the comment?
  };
}
