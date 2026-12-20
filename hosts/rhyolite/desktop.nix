{ pkgs, ... }:
let
  frameInterface = "wlframe0";
in
{
  services = {
    desktopManager.plasma6.enable = true;
    displayManager.sddm.enable = true;
    pipewire = {
      alsa.enable = true;
      pulse.enable = true;
    };
  };

  environment.plasma6.excludePackages = [ pkgs.kdePackages.discover ];

  # The Artist 12 (2nd Gen) has no in-kernel driver for 28bd:094a.
  hardware.opentabletdriver.enable = true;

  programs.steam = {
    enable = true;
    package = pkgs.steam.override {
      # Remote Play needs portal capture on Plasma Wayland.
      extraArgs = "-pipewire";
      # Let Steam's container import the GBM backends for PipeWire capture.
      extraEnv.GBM_BACKENDS_PATH = "/run/opengl-driver/lib/gbm:/run/opengl-driver-32/lib/gbm";
    };
    extraCompatPackages = [ pkgs.proton-ge-bin ];
  };

  # Make 6 GHz available before NetworkManager initializes the Frame adapter.
  boot.extraModprobeConfig = ''
    options cfg80211 ieee80211_regdom=CA
  '';

  # Match Valve's Frame adapter regardless of USB port or randomized scan MAC.
  systemd.network.links."10-steam-frame" = {
    matchConfig = {
      Type = "wlan";
      Property = "ID_VENDOR_ID=28de ID_MODEL_ID=2432";
    };
    linkConfig.Name = frameInterface;
  };

  networking.firewall.interfaces.${frameInterface} = {
    allowedTCPPorts = [
      27036
      27037
    ];
    allowedUDPPorts = [
      10400
      10401
    ];
    allowedUDPPortRanges = [
      {
        from = 27031;
        to = 27036;
      }
    ];
  };

  # Steam recreates its connection profile. Keep power saving off for this dongle.
  environment.etc."NetworkManager/conf.d/80-steam-frame.conf".text = ''
    [connection-steam-frame]
    match-device=interface-name:${frameInterface}
    wifi.powersave=2
  '';

  # After Wi-Fi is toggled the dongle can see the headset but never associate.
  # Refresh just that device if the same network is visible across retries.
  systemd.timers.steam-frame-recover = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnBootSec = "30s";
      OnUnitInactiveSec = "30s";
      AccuracySec = "2s";
    };
  };
  systemd.services.steam-frame-recover = {
    description = "Recover stalled Steam Frame Wi-Fi association";
    after = [ "NetworkManager.service" ];
    serviceConfig = {
      Type = "oneshot";
      User = "lee";
    };
    path = [ pkgs.networkmanager ];
    script = ''
      export LC_ALL=C
      dev=${frameInterface}
      profile="Steam Frame Wireless Adapter"

      associating() {
        [[ -r /sys/class/net/$dev/operstate && $(<"/sys/class/net/$dev/operstate") == down &&
           $(nmcli -g GENERAL.STATE device show "$dev") == "50 "* &&
           $(nmcli -g GENERAL.CONNECTION device show "$dev") == "$profile" ]]
      }
      visible() {
        # NetworkManager also lists the requested hidden SSID at 0 MHz when absent.
        nmcli -g SSID,FREQ device wifi list ifname "$dev" --rescan no | grep -Eq "^$ssid:[1-9]"
      }

      associating || exit 0
      ssid=$(nmcli -g 802-11-wireless.ssid connection show "$profile")
      [[ $ssid =~ ^frame_[[:alnum:]]+$ ]] && visible || exit 0
      # One association attempt times out after 25 seconds on this host.
      sleep 31
      visible && associating || exit 0
      echo "Refreshing stalled Frame adapter on $dev"
      trap 'nmcli device set "$dev" managed yes' EXIT
      nmcli device set "$dev" managed no
      sleep 2
    '';
  };

  home-manager.users.lee = {
    imports = [ ../../home/zen.nix ];
    programs.bash.shellAliases.open = "xdg-open";
  };

  # PipeWire uses RTKit for real-time scheduling.
  security.rtkit.enable = true;

  environment.sessionVariables.NIXOS_OZONE_WL = "1";
  environment.systemPackages = with pkgs; [
    discord
    foliate
    mpv
    obsidian
    ungoogled-chromium
    wl-clipboard
  ];

  fonts.packages = with pkgs; [ nerd-fonts.jetbrains-mono ];
}
