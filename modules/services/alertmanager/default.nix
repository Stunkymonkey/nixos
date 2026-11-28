# monitoring system services
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.services.alertmanager;
  inherit (config.networking) domain;
  matrixBot = config.my.services.matrix-bot;
in
{
  options.my.services.alertmanager = {
    enable = lib.mkEnableOption "Prometheus alertmanager for monitoring";
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = config.services.prometheus.enable;
        message = ''
          Enable alertmanager without prometheus does not work. Please enable prometheus as well.
        '';
      }
    ];

    services = {
      prometheus = {
        alertmanager = {
          enable = true;
          configuration = lib.recursiveUpdate (import ./config.nix) {
            receivers = map (
              receiver:
              receiver
              // lib.optionalAttrs (matrixBot.enable && receiver.name == matrixBot.receiver) {
                webhook_configs = [
                  {
                    url = "http://localhost:${toString matrixBot.port}/alerts";
                    send_resolved = true;
                    http_config.basic_auth = {
                      username = "alertmanager";
                      password_file = "/run/credentials/alertmanager.service/matrix-secret";
                    };
                  }
                ];
              }
            ) (import ./config.nix).receivers;
          };
          webExternalUrl = "https://alerts.${domain}";
          # fix issue: https://gitlab.com/gitlab-org/omnibus-gitlab/-/issues/4556
          extraFlags = [
            "--cluster.advertise-address 127.0.0.1:${toString config.services.prometheus.alertmanager.port}"
          ];
        };

        alertmanagers = [
          {
            static_configs = [
              { targets = [ "localhost:${toString config.services.prometheus.alertmanager.port}" ]; }
            ];
          }
        ];
        scrapeConfigs = [
          {
            job_name = "alertmanager";
            static_configs = [
              {
                targets = [ "localhost:${toString config.services.prometheus.alertmanager.port}" ];
                labels = {
                  instance = config.networking.hostName;
                };
              }
            ];
          }
        ];
      };

      grafana.provision = {
        datasources.settings.datasources = [
          {
            name = "Alertmanager";
            type = "alertmanager";
            url = "http://localhost:${toString config.services.prometheus.alertmanager.port}";
            jsonData = {
              implementation = "prometheus";
              handleGrafanaManagedAlerts = config.services.prometheus.enable;
            };
          }
        ];
      };

      grafana.provision = {
        dashboards.settings.providers = [
          {
            name = "Alertmanager";
            options.path = pkgs.grafana-dashboards.alertmanager;
            disableDeletion = true;
          }
        ];
      };
    };

    systemd.services.alertmanager.serviceConfig.LoadCredential = lib.mkIf matrixBot.enable [
      "matrix-secret:${matrixBot.secretFile}"
    ];

    my.services.prometheus.rules = {
      alerts_silences_changed = {
        condition = ''abs(delta(alertmanager_silences{state="active"}[1h])) >= 1'';
        description = "alertmanager: number of active silences has changed: {{$value}}";
      };
    };

    my.services.webserver.virtualHosts = [
      {
        subdomain = "alerts";
        inherit (config.services.prometheus.alertmanager) port;
      }
    ];

    webapps.apps = {
      alertmanager.dashboard = {
        name = "Alerting";
        category = "infra";
        icon = "bell";
        url = "https://alerts.${domain}";
        method = "get";
      };
    };
  };
}
