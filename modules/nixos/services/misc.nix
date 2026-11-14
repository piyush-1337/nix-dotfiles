{ pkgs, ... }:

{
  services.upower.enable = true;

  services.udisks2.enable = true;
  services.gvfs.enable = true;

  systemd.services."home-manager-push".environment.GVFS_DISABLE_FUSE = "1";
  systemd.services."home-manager-piyush".environment.GVFS_DISABLE_FUSE = "1";
}
