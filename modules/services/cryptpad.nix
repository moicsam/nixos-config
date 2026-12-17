{ ... }:
let
  host = "ficus.tail78573b.ts.net";
  proxyConfig = ''
    handle /cryptpad_websocket* {
      reverse_proxy 127.0.0.1:3003
    }
    handle {
      reverse_proxy 127.0.0.1:3000
    }
  '';
in
{
  flake.modules.nixos.cryptpad = { config, lib, ... }: {
    services.cryptpad = {
      enable = true;
      settings = {
        httpUnsafeOrigin = "https://${host}";
        httpSafeOrigin = "https://${host}:8443";
        httpAddress = "127.0.0.1";
        httpPort = 3000;
        websocketPort = 3003;
        adminKeys = [ ];
      };
    };

    services.caddy.virtualHosts = lib.mkIf config.services.caddy.enable {
      "${host}".extraConfig = proxyConfig;
      "${host}:8443".extraConfig = proxyConfig;
    };

    networking.firewall.interfaces."tailscale0".allowedTCPPorts = [ 8443 ];
  };
}
