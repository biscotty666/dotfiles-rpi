{ config, pkgs, ... }:

let
  certDir = "${config.xdg.configHome}/zellij/certs";
in
{
  programs.zellij = {
    enable = true;

    settings = {
      web_server = true;
      web_sharing = "on";
      web_server_ip = "0.0.0.0";
      web_server_port = 8082;
      web_server_cert = "${certDir}/cert.pem";
      web_server_key = "${certDir}/key.pem";
    };
  };

  systemd.user.services.zellij-web = {
    Unit = {
      Description = "Zellij Web Server";
      After = [ "network-online.target" ];
      Wants = [ "network-online.target" ];
    };
    Service = {
      Type = "simple";
      ExecStart = "${pkgs.zellij}/bin/zellij web --ip 0.0.0.0 --port 8082 --cert ${certDir}/cert.pem --key ${certDir}/key.pem";
      Restart = "on-failure";
      RestartSec = 3;
    };
    Install = {
      WantedBy = [ "default.target" ];
    };
  };
}

