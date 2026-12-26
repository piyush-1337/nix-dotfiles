{ ... }:

{
  home.username = "piyush";
  home.homeDirectory = "/home/piyush";
  home.stateVersion = "25.11";

  imports = [
    ../../modules/home-manager/common.nix
    ../../modules/home-manager/terminal/kitty.nix
    # ../../modules/home-manager/desktop/quickshell.nix
  ];
}
