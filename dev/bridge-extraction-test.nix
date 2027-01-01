{
  self,
  pkgs,
  system,
}:
let
  inherit (pkgs) lib;
  nixosSystem = import "${pkgs.path}/nixos/lib/eval-config.nix";

  mkHost =
    enable:
    nixosSystem {
      inherit system;
      modules = [
        self.nixosModules.topology
        {
          networking.hostName = "host";
          fileSystems."/" = {
            device = "/dev/null";
            fsType = "ext4";
          };
          boot.loader.grub.device = "/dev/null";
          topology.extractors.bridge.enable = enable;
          systemd.network = {
            enable = true;
            netdevs = lib.genAttrs [ "br0" "unused" ] (name: {
              netdevConfig = {
                Name = name;
                Kind = "bridge";
              };
            });
          };
          containers.guest = {
            privateNetwork = true;
            hostBridge = "br0";
            config = {
              imports = [ self.nixosModules.topology ];
              networking.hostName = "guest";
            };
          };
        }
      ];
    };

  evalNodes =
    enable:
    let
      inherit
        ((import self {
          inherit pkgs;
          modules = [ { nixosConfigurations.host = mkHost enable; } ];
        }).config
        )
        nodes
        assertions
        ;
    in
    {
      inherit nodes;
      failed = map (x: x.message) (lib.filter (x: !x.assertion) assertions);
    };
  enabled = evalNodes true;
  connections = map (x: "${x.node}.${x.interface}");

  checks = {
    "no failed topology assertions" = enabled.failed == [ ];
    "switch is a guest of the host" = enabled.nodes.host-br0.parent == "host";
    "container is connected to the switch" =
      connections enabled.nodes.host-br0.interfaces.guest.physicalConnections == [ "guest.eth0" ];
    "host is connected to the switch" =
      connections enabled.nodes.host-br0.interfaces.br0.physicalConnections == [ "host.br0" ];
    "bridge without guests is not shown" = !(enabled.nodes ? host-unused);
    "disabled by default" = !((evalNodes false).nodes ? host-br0);
  };
  failed = lib.attrNames (lib.filterAttrs (_: x: !x) checks);
in
if failed != [ ] then
  throw "Bridge extraction test failed: ${lib.concatStringsSep ", " failed}"
else
  pkgs.runCommandLocal "bridge-extraction-test" { } "echo ok > $out"
