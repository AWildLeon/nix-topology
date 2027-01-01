{ config, lib, ... }@args:
let
  inherit (lib)
    any
    attrValues
    concatMap
    concatStringsSep
    elem
    filter
    filterAttrs
    flatten
    flip
    mapAttrs
    optional
    optionalAttrs
    optionals
    setAttrByPath
    ;

  inherit (import ./lib.nix args)
    interfaceLabels
    mkDiagram
    mkEdge
    mkLabel
    mkPort
    mkRender
    pathStyleFromNetworkStyle
    ;

  # Whether the node is drawn inside of its parent
  isInside = node: node.parent != null && config.nodes.${node.parent}.renderer.guestsInside;

  # The attribute path of what the node is drawn in, either the box of its parent or the diagram
  outerPathFor = node: optionals (isInside node) (boxPathFor config.nodes.${node.parent});
  # The attribute path of the box around a node and its guests
  boxPathFor =
    node:
    outerPathFor node
    ++ [
      "children"
      "box:${node.id}"
    ];
  # The attribute path of the node in the diagram
  pathFor =
    node:
    (if node.renderer.guestsInside then boxPathFor node else outerPathFor node)
    ++ [
      "children"
      "node:${node.id}"
    ];
  # Whether the node is somewhere in the box of the other node
  isInBoxOf =
    other: node:
    isInside node && (node.parent == other.id || isInBoxOf other config.nodes.${node.parent});

  # The interfaces of a node with a box that are connected to something outside of it
  outwardInterfaces = mapAttrs (
    _: node:
    let
      outward = filter (conn: !isInBoxOf node config.nodes.${conn.node});
      own = filter (interface: outward interface.physicalConnections != [ ]) (attrValues node.interfaces);
      others = concatMap (
        other:
        optionals (other.id != node.id && !isInBoxOf node other) (
          concatMap (interface: filter (conn: conn.node == node.id) interface.physicalConnections) (
            attrValues other.interfaces
          )
        )
      ) (attrValues config.nodes);
    in
    map (interface: interface.id) own ++ map (conn: conn.interface) others
  ) (filterAttrs (_: node: node.renderer.guestsInside) config.nodes);

  # The attribute path of what an interface is attached to. Connections from outside
  # of a box end at the box, those from inside at the node.
  interfaceOwnerPathFor =
    node: interfaceId:
    if elem interfaceId (outwardInterfaces.${node.id} or [ ]) then boxPathFor node else pathFor node;
  idForInterface =
    node: interfaceId:
    concatStringsSep "." (
      interfaceOwnerPathFor node interfaceId
      ++ [
        "ports"
        "interface:${interfaceId}"
      ]
    );

  nodeInterfaceToElk =
    node: interface:
    [
      (setAttrByPath (interfaceOwnerPathFor node interface.id) {
        ports."interface:${interface.id}" = mkPort {
          properties = optionalAttrs (node.renderer.preferredType == "card") { "port.side" = "WEST"; };
          labels = interfaceLabels interface;
        };
      })
    ]
    ++ flatten (
      flip map interface.physicalConnections (
        conn:
        let
          otherInterface = config.nodes.${conn.node}.interfaces.${conn.interface};
        in
        optionalAttrs
          (
            (!any (y: y.node == node.id && y.interface == interface.id) otherInterface.physicalConnections)
            || (node.id < conn.node)
          )
          (
            optional
              (
                !otherInterface.hidden
                && !interface.renderer.hidePhysicalConnections
                && !otherInterface.renderer.hidePhysicalConnections
              )
              (
                mkEdge (idForInterface node interface.id) (idForInterface config.nodes.${conn.node} conn.interface)
                  conn.renderer.reverse
                  {
                    style = optionalAttrs (interface.network != null) (
                      pathStyleFromNetworkStyle config.networks.${interface.network}.style
                    );
                  }
              )
          )
      )
    );

  nodeToElk =
    node:
    [
      # Add node to main view
      (setAttrByPath (pathFor node) {
        svg = {
          file = config.lib.renderers.svg.node.mkPreferredRender node;
          scale = 0.8;
        }
        // optionalAttrs (node.renderer.preferredType == "card" || node.hardware.image == null) {
          background = "#101419"; # Same as the card
        };
        # The card of a node with a box is its title
        pinToTop = node.renderer.guestsInside;
        pullCloser = node.deviceType == "internet";
        properties = {
          "portLabels.placement" = "OUTSIDE";
        }
        // optionalAttrs (node.renderer.preferredType == "card") {
          # "portConstraints" = "FIXED_SIDE";
        };
      })
    ]
    ++ optional node.renderer.guestsInside (
      setAttrByPath (boxPathFor node) {
        # Darker than the cards inside
        style.fill = "#0b0e12";
        style.stroke = "#485263";
        style.rx = 10;
        layoutOptions = {
          "org.eclipse.elk.portLabels.placement" = "OUTSIDE";
          "org.eclipse.elk.nodeSize.constraints" = "[PORTS, PORT_LABELS]";
        };
      }
    )
    ++
      optional
        (
          node.parent != null && !isInside node && !config.nodes.${node.parent}.renderer.hideGuestConnections
        )
        (
          setAttrByPath (pathFor config.nodes.${node.parent}) {
            ports.guests = mkPort {
              properties."port.side" = "EAST";
              style.stroke = "#49d18d";
              style.fill = "#78dba9";
              labels."00-name" = mkLabel "guests" 1 { };
            };
          }
          //
            mkEdge "${concatStringsSep "." (pathFor config.nodes.${node.parent})}.ports.guests"
              (concatStringsSep "." (pathFor node))
              false
              {
                style.stroke-dasharray = "10,8";
                style.stroke-linecap = "round";
              }
        )
    ++ map (nodeInterfaceToElk node) (filter (x: !x.hidden) (attrValues node.interfaces));
in
rec {
  diagram = mkDiagram (
    [
      # Let connections cross the border of nodes that have guests inside
      (optionalAttrs (any isInside (attrValues config.nodes)) {
        layoutOptions."org.eclipse.elk.hierarchyHandling" = "INCLUDE_CHILDREN";
      })
      # Add legends
      {
        children.legends = {
          style.stroke = "none";
          style.fill = "none";
          layoutOptions = {
            "org.eclipse.elk.algorithm" = "layered";
            "org.eclipse.elk.direction" = "DOWN";
            "org.eclipse.elk.padding" = "[top=0,left=0,bottom=0,right=0]";
            "org.eclipse.elk.priority" = 10000; # Place first!
          };
          children =
            { }
            // optionalAttrs config.renderers.elk.overviews.services.enable {
              services-overview = {
                svg = {
                  file = config.lib.renderers.svg.services.mkOverview;
                  scale = 0.8;
                };
              };
            }
            // optionalAttrs config.renderers.elk.overviews.networks.enable {
              networks-overview = {
                svg = {
                  file = config.lib.renderers.svg.net.mkOverview;
                  scale = 0.8;
                };
              };
            };
        };
      }
      (optionalAttrs
        (config.renderers.elk.overviews.services.enable && config.renderers.elk.overviews.networks.enable)
        (
          mkEdge "children.legends.children.services-overview" "children.legends.children.networks-overview"
            false
            {
              style.stroke = "none"; # invisible
            }
        )
      )
    ]
    ++ flatten (map nodeToElk (attrValues config.nodes))
  );
  render = mkRender "main" diagram;
}
