{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.services.matrix-bot;
  inherit (config.networking) domain;
in
{
  options.my.services.matrix-bot = {
    enable = lib.mkEnableOption "enable matrix forwarding bot";
    username = lib.mkOption {
      type = lib.types.str;
      description = "Matrix bot name.";
      example = "@bot:matrix.org";
      default = "@stunkymonkey-bot:matrix.org";
    };
    homeserverUrl = lib.mkOption {
      type = lib.types.str;
      description = "URL of the Matrix homeserver.";
      default = "https://matrix.org";
    };
    tokenFile = lib.mkOption {
      type = lib.types.path;
      description = "File containing the plain Matrix access token of the bot.";
      example = "/run/secrets/token";
    };
    secretFile = lib.mkOption {
      type = lib.types.path;
      description = "File containing the shared secret for the Alertmanager webhook.";
      example = "/run/secrets/webhook-secret";
    };
    roomId = lib.mkOption {
      type = lib.types.str;
      description = "Matrix room id.";
      example = "!abcdefghijklmnopqr:matrix.org";
      default = "!ZWnKiKLuQNBkBGMPCl:matrix.org";
    };
    port = lib.mkOption {
      type = lib.types.port;
      description = "Port the webhook listens on.";
      default = 4050;
    };
    receiver = lib.mkOption {
      type = lib.types.str;
      description = "Alertmanager receiver that is forwarded to the room.";
      default = "default";
    };
  };

  config = lib.mkIf cfg.enable {
    services.matrix-alertmanager = {
      enable = true;
      package = pkgs.matrix-alertmanager.overrideAttrs (oldAttrs: {
        patches = oldAttrs.patches or [ ] ++ [ ./matrix-alertmanager-linkfix.patch ];
      });
      inherit (cfg) port tokenFile secretFile;
      inherit (cfg) homeserverUrl;
      matrixUser = cfg.username;
      matrixRooms = [
        {
          receivers = [ cfg.receiver ];
          inherit (cfg) roomId;
        }
      ];
    };

    systemd.services.matrix-alertmanager.environment.ALERT_LINKS = lib.concatStringsSep "|" [
      "📈 Grafana:{annotations.grafana}"
      "🔥 Prometheus:{generatorURL}"
      "🔕 Silence:https://alerts.${domain}/#/silences/new?filter={labels.alertname}"
    ];
  };
}
