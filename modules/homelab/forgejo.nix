{
  config,
  lib,
  ...
}:
let
  cfg = config.homelab.forgejo;
  hl = config.homelab;
  url = "https://forgejo.${config.baseDomain}";
  port = 3078;
  sshPort = 2222;
in
{
  options.homelab.forgejo = {
    enable = lib.mkEnableOption "Enable Forgejo";
    stateDir = lib.mkOption {
      type = lib.types.str;
      default = "/mnt/media/backup/forgejo";
    };
    category = lib.mkOption {
      type = lib.types.str;
      default = "Services";
    };
    homepage = lib.mkOption {
      type = lib.types.attrs;
      default = {
        name = "Forgejo";
        icon = "forgejo.svg";
        description = "Git forge";
        href = url;
        siteMonitor = url;
      };
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.services.forgejo.unitConfig.RequiresMountsFor = [ cfg.stateDir ];
    networking.firewall.allowedTCPPorts = [ sshPort ];
    services.forgejo = {
      enable = true;
      user = hl.user;
      group = hl.group;
      stateDir = cfg.stateDir;
      lfs.enable = true; # Large file support
      dump.enable = true; # Daily dumps to <stateDir>/dump
      settings = {
        server = {
          HTTP_PORT = port;
          ROOT_URL = url;
          # Forgejo's own SSH server: uses the keys added in the web UI.
          START_SSH_SERVER = true;
          SSH_DOMAIN = "forgejo.${config.baseDomain}";
          SSH_PORT = sshPort;
          SSH_LISTEN_PORT = sshPort;
          BUILTIN_SSH_SERVER_USER = "git";
        };
        repository.ENABLE_PUSH_CREATE_USER = true;
        actions = {
          ENABLED = true;
          DEFAULT_ACTIONS_URL = "github";
        };
      };
    };
    services.caddy.virtualHosts."${url}" = {
      useACMEHost = config.baseDomain;
      extraConfig = ''
        reverse_proxy http://127.0.0.1:${toString port}
      '';
    };
  };
}
