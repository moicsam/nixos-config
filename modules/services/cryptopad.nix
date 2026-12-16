{ ... }:
let
  host = "ficus.tail78573b.ts.net";
in
{
  flake.modules.nixos.cryptpad = {
    services.cryptpad = {
      enable = true;
      settings = {
        httpUnsafeOrigin = "https://${host}";
        httpSafeOrigin = "https://${host}:8443";
        httpAddress = "127.0.0.1";
        httpPort = 3000;
        httpSafePort = 3001;
        adminKeys = [ ];
      };
    };

    # Autorise caddy à demander des certs à tailscaled
    services.tailscale.permitCertUid = "caddy";

    services.caddy = {
      enable = true;
      virtualHosts."${host}".extraConfig = ''
        reverse_proxy 127.0.0.1:3000
      '';
      virtualHosts."${host}:8443".extraConfig = ''
        reverse_proxy 127.0.0.1:3001
      '';
    };

    # Accessible uniquement via Tailscale
    networking.firewall.interfaces."tailscale0".allowedTCPPorts = [ 443 8443 ];
  };
}
