{ inputs, ... }:
{
  nix.settings = {
    allowed-users = [ "lee" ];
    experimental-features = [
      "nix-command"
      "flakes"
    ];
  };

  nixpkgs.overlays = [ inputs.zig-overlay.overlays.default ];
  nixpkgs.config.allowUnfree = true;

  users.users.lee.description = "Lee Ghimire";

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs; };
    users.lee = ../home;
  };
}
