{ lib }:
let
  inherit (lib) concatStringsSep optional;
in
{
  name = "Kea DHCP";
  icon = "services.not-available";
  nixos = {
    path = "services.kea";
    enabled = { cfg, ... }: (cfg.dhcp4.enable or false) || (cfg.dhcp6.enable or false);
    infoFn =
      { cfg, ... }:
      concatStringsSep ", " (
        optional (cfg.dhcp4.enable or false) "DHCPv4" ++ optional (cfg.dhcp6.enable or false) "DHCPv6"
      );
  };
  test = {
    minimalConfig = {
      services.kea.dhcp4.enable = true;
    };
    config = {
      services.kea.dhcp4.enable = true;
    };
    expect = {
      name = "Kea DHCP";
      info = "DHCPv4";
    };
  };
}
