{ ... }:

{
  # Configure network connections interactively with nmcli or nmtui.
  networking.networkmanager.enable = true;
  # networking.networkmanager.dns = "systemd-resolved";
  networking.firewall.checkReversePath = false;

  services.avahi = {
    enable = true;
    nssmdns4 = true;
    settings.publish = {
      disable-publishing = false;
      publish-addresses = true;
      publish-workstation = true;
    };
  };

  # services.resolved.enable = true;
  systemd.services.NetworkManager-wait-online.enable = false;
}
