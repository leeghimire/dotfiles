{ ... }:
{
  system.stateVersion = 6;

  system.primaryUser = "lee";

  home-manager.users.lee.imports = [ ../../home/zen.nix ];

  users.users.lee = {
    home = "/Users/lee";
    shell = "/bin/zsh";
  };

  system.defaults = {
    dock = {
      autohide = true;
      autohide-delay = 0.0;
      show-recents = false;
      tilesize = 32;
    };
    finder = {
      AppleShowAllExtensions = true;
      AppleShowAllFiles = true;
      FXDefaultSearchScope = "SCcf";
      FXPreferredViewStyle = "Nlsv";
      ShowPathbar = true;
      ShowStatusBar = true;
    };
    NSGlobalDomain = {
      AppleShowAllExtensions = true;
      InitialKeyRepeat = 10;
      KeyRepeat = 1;
      "com.apple.sound.beep.feedback" = 0;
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
