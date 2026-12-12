{ pkgs, ... }:
{
  services = {
    desktopManager.plasma6.enable = true;
    displayManager.sddm.enable = true;
    pipewire = {
      alsa.enable = true;
      pulse.enable = true;
    };
  };

  # The Artist 12 (2nd Gen) has no in-kernel driver for 28bd:094a.
  hardware.opentabletdriver.enable = true;

  programs.steam = {
    enable = true;
    extraCompatPackages = [ pkgs.proton-ge-bin ];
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
