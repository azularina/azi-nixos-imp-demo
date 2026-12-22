{ config, pkgs, lib, ... }:

let
  inherit (lib)
    mkEnableOption
    mkIf
  ;

  cfg = config.magenta.services.tailscale;
in
{
  options.magenta.services.tailscale = {
    enable = mkEnableOption "enable tailscale";
  };

  config = mkIf cfg.enable {
    services.tailscale = {
      # TODO exit node and subnet router configuration
      enable = true;
      openFirewall = true;
      useRoutingFeatures = "both";
      extraSetFlags = [ "--accept=dns=false" "--accept-routes=false" ];
    };

    systemd.services.tailscaled.serviceConfig.Environment = [ 
      "TS_DEBUG_FIREWALL_MODE=nftables" 
    ];

    networking.firewall.trustedInterfaces = [ config.services.tailscale.interfaceName ];
    networking.nftables.enable = true;
  };
}