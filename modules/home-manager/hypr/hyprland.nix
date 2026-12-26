{ config, inputs, pkgs, ... }:

let
  system = pkgs.stdenv.hostPlatform.system;
  hyprPkgs = inputs.hyprland.packages.${system};
  hyprConfigDir = "/etc/nixos-dotfiles/modules/home-manager/hypr/hypr";
in
{
  home.packages = [
    hyprPkgs.hyprland
  ];

  xdg.configFile."hypr" = {
    source = config.lib.file.mkOutOfStoreSymlink hyprConfigDir;
  };
  
  xdg.configFile."hypr-stubs" = {
    source = "${hyprPkgs.hyprland}/share/hypr/stubs";
  };

  systemd.user.targets.hyprland-session = {
    Unit = {
      Description = "Hyprland compositor session";
      BindsTo = [ "graphical-session.target" ];
      Wants = [ "graphical-session-pre.target" ];
      After = [ "graphical-session-pre.target" ];
    };
  };
}
