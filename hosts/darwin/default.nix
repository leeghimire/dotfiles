{ pkgs, ... }:
{
  system.stateVersion = 6;

  system.primaryUser = "lee";

  home-manager.users.lee.imports = [ ../../home/zen.nix ];

  programs.fish = {
    enable = true;
    useBabelfish = true;
  };
  environment.shells = [ pkgs.fish ];

  users.knownUsers = [ "lee" ];
  users.users.lee = {
    uid = 501;
    home = "/Users/lee";
    shell = pkgs.fish;
  };

  fonts.packages = with pkgs; [ nerd-fonts.jetbrains-mono ];

  system.defaults = {
    dock.show-recents = false;
    finder.AppleShowAllFiles = true;
    NSGlobalDomain = {
      ApplePressAndHoldEnabled = false;
      AppleShowAllExtensions = true;
      InitialKeyRepeat = 10;
      KeyRepeat = 1;
    };
  };

  homebrew = {
    enable = true;
    global.autoUpdate = false;
    casks = [
      "anki"
      "fl-studio"
      "iina"
      "little-snitch"
      "netnewswire"
      "tailscale-app"
      "zen"
    ];
    masApps = {
      "uBlock Origin Lite" = 6745342698;
      Xcode = 497799835;
    };
  };
}
