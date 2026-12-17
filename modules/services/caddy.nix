{ ... }:
{
  flake.modules.nixos.caddy = { config, lib, ... }: {
    services.caddy.enable = true;

    # Permet à Caddy de récupérer les certificats TLS Tailscale (*.ts.net)
    services.tailscale.permitCertUid = lib.mkIf config.services.tailscale.enable "caddy";

    networking.firewall.interfaces."tailscale0".allowedTCPPorts =
      lib.mkIf config.services.tailscale.enable [ 443 ];
  };
}
