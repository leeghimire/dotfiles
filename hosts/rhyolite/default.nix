{ inputs, pkgs, ... }:
{
  imports = [
    # Keep desktop packages out of remote-only builds.
    # ./desktop.nix
    ./hardware-configuration.nix
  ];

  system.stateVersion = "25.05";

  environment.systemPackages = [ pkgs.antigravity-cli ];

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    loader = {
      systemd-boot = {
        enable = true;
        configurationLimit = 10;
      };
      efi.canTouchEfiVariables = true;
    };
  };

  hardware = {
    bluetooth.enable = true;
    nvidia.open = true;
  };

  networking = {
    hostName = "rhyolite";
    networkmanager.enable = true;
    firewall.interfaces.tailscale0.allowedTCPPortRanges = [
      {
        from = 1;
        to = 65535;
      }
    ];
  };

  time.timeZone = "America/Toronto";

  users.users.lee = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "dialout"
      "networkmanager"
    ];
  };

  services = {
    resolved.enable = true;
    tailscale = {
      enable = true;
      openFirewall = true;
      extraSetFlags = [ "--ssh" ];
    };
    xserver.videoDrivers = [ "nvidia" ];
  };

  home-manager.users.lee = {
    imports = [ inputs.rex.homeManagerModules.default ];

    # ~/.ssh/config is hand-managed, so `rex terminfo setup` adds the guard instead.
    programs.rex.sshGuard = false;

    services.rex = {
      enable = true;
      tailscale.enable = true;
      extraListen = [ "tailnet://:7297" ];
    };
  };

  # Hermes uses a manually installed Node binary with a non-Nix ELF interpreter.
  programs.nix-ld.enable = true;

  fileSystems = {
    "/media/california" = {
      device = "/dev/disk/by-label/california";
      fsType = "btrfs";
      options = [ "nofail" ];
    };
    "/media/hawaii" = {
      device = "/dev/disk/by-label/hawaii";
      fsType = "xfs";
      options = [ "nofail" ];
    };
    "/media/nevada" = {
      device = "/dev/disk/by-label/nevada";
      fsType = "ext4";
      options = [ "nofail" ];
    };
    "/media/utah" = {
      device = "/dev/disk/by-label/utah";
      fsType = "btrfs";
      options = [
        "nofail"
        "compress=zstd:3"
      ];
    };
  };

  zramSwap.enable = true;

  # This workstation must stay awake for its server workloads.
  systemd.targets = {
    hibernate.enable = false;
    hybrid-sleep.enable = false;
    sleep.enable = false;
    suspend.enable = false;
  };
}
