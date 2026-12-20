{ pkgs, ... }:
let
  originDir = "/media/hawaii/origin";
in
{
  programs.git = {
    enable = true;
    config.safe.directory = "${originDir}/*";
  };

  users.groups.git = { };

  users.users.git = {
    isSystemUser = true;
    group = "git";
    home = originDir;
    shell = "${pkgs.git}/bin/git-shell";
    description = "Git repository hosting";
  };

  users.users.lee.extraGroups = [ "git" ];

  # Keep /media/hawaii/origin group-writable with setgid so repos created by
  # either lee or git stay accessible to both.
  systemd.tmpfiles.rules = [
    "d ${originDir} 2775 lee git -"
  ];
}
