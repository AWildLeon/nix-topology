{ config, lib, ... }:
let
  inherit (lib)
    any
    attrNames
    attrValues
    concatMap
    elem
    filter
    filterAttrs
    genAttrs
    hasSuffix
    hasPrefix
    listToAttrs
    mapAttrsToList
    mkDefault
    mkEnableOption
    mkIf
    mkMerge
    mkOption
    nameValuePair
    removeSuffix
    splitString
    toList
    types
    unique
    ;

  cfg = config.topology.extractors.bridge;
  inherit (config.systemd) network;

  bridges = unique (
    map (x: x.netdevConfig.Name) (
      filter (x: (x.netdevConfig.Kind or null) == "bridge") (attrValues network.netdevs)
    )
    ++ attrNames config.networking.bridges
  );

  # Whether a name from a .network file, which may end in a wildcard, matches the interface
  matches =
    interface: pattern:
    if hasSuffix "*" pattern then
      hasPrefix (removeSuffix "*" pattern) interface
    else
      pattern == interface;
  namesOf = x: concatMap (splitString " ") (toList (x.matchConfig.Name or [ ]));
  bridgesOf = x: x.bridge ++ toList (x.networkConfig.Bridge or [ ]);

  # Virtual machines: the host's end of their interface is a member of the bridge
  tapsOf =
    bridge:
    let
      vms = mapAttrsToList (
        name: vm: if vm.flake != null then vm.flake.nixosConfigurations.${name}.config else vm.config.config
      ) config.microvm.vms;
      taps = concatMap (
        vm:
        map (i: {
          port = i.id;
          node = vm.topology.id;
          interface = i.id;
        }) (filter (i: i.type == "tap") vm.microvm.interfaces)
      ) (filter (vm: vm ? topology) vms);
      members = concatMap namesOf (filter (x: elem bridge (bridgesOf x)) (attrValues network.networks));
    in
    if config ? microvm.host && config.microvm.host.enable then
      filter (tap: any (matches tap.port) members) taps
    else
      [ ];

  # NixOS containers: nspawn connects the container's eth0 to the bridge
  containersOf =
    bridge:
    mapAttrsToList
      (name: container: {
        port = name;
        node = container._nix_topology_config.topology.id;
        interface = "eth0";
      })
      (
        filterAttrs (
          _: x:
          x.privateNetwork
          && x.hostBridge == bridge
          && x._nix_topology_config != null
          && x._nix_topology_config ? topology
        ) config.containers
      );

  switches = filter (x: x.taps ++ x.containers != [ ]) (
    map (bridge: {
      inherit bridge;
      id = "${config.topology.id}-${bridge}";
      taps = tapsOf bridge;
      containers = containersOf bridge;
    }) bridges
  );
in
{
  options.topology.extractors.bridge = {
    enable = mkEnableOption ''
      topology bridge extractor. Shows each bridge that connects guests of this host as a switch,
      which is a guest of this host itself
    '';

    bridgedTaps = mkOption {
      description = "The id of the switch for each tap interface of a guest that is connected to one.";
      internal = true;
      readOnly = true;
      type = types.attrsOf types.str;
      default =
        if cfg.enable then
          listToAttrs (concatMap (x: map (tap: nameValuePair tap.port x.id) x.taps) switches)
        else
          { };
    };
  };

  config.topology.nodes = mkIf cfg.enable (
    mkMerge (
      concatMap (switch: [
        {
          ${switch.id} = {
            name = mkDefault switch.bridge;
            deviceType = "switch";
            parent = config.topology.id;
            guestType = "bridge";
            hardware.image = mkDefault ../../icons/devices/switch.svg;
            renderer.hideInNetworkView = mkDefault true;
            interfaces = mkMerge [
              {
                ${switch.bridge}.physicalConnections = [
                  {
                    node = config.topology.id;
                    interface = switch.bridge;
                    renderer.reverse = true;
                  }
                ];
              }
              # The microvm extractor connects these
              (genAttrs (map (x: x.port) switch.taps) (_: { }))
              (listToAttrs (
                map (
                  x: nameValuePair x.port { physicalConnections = [ { inherit (x) node interface; } ]; }
                ) switch.containers
              ))
            ];
          };
          ${config.topology.id}.interfaces = mkMerge [
            { ${switch.bridge}.type = mkDefault "bridge"; }
            # Shown on the switch instead
            (genAttrs (map (x: x.port) switch.taps) (_: {
              hidden = mkDefault true;
            }))
          ];
        }
        (mkMerge (map (x: { ${x.node}.interfaces.${x.interface} = { }; }) switch.containers))
      ]) switches
    )
  );
}
