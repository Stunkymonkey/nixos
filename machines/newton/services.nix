# Deployed services
{ config, ... }:
let
  inherit (config.sops) secrets;
in
{
  sops.secrets = {
    "acme/inwx" = { };
    "borgbackup/password" = { };
    "borgbackup/ssh_key" = { };
    "sso/auth-key" = { };
    "sso/felix/password-hash" = { };
    "sso/felix/totp-secret" = { };
    "paperless/password" = { };
    "headscale/cookie" = {
      owner = config.users.users.headscale.name;
    };
    "git/password" = {
      owner = config.users.users.forgejo.name;
    };
    "forgejo/runner" = { };
    "nextcloud-exporter/password" = {
      owner = config.users.users.nextcloud-exporter.name;
    };
    "freshrss/password" = {
      owner = config.users.users.freshrss.name;
    };
    "photos/secrets" = { };
    "grafana/password" = {
      owner = config.users.users.grafana.name;
    };
    "grafana/secret_key" = {
      owner = config.users.users.grafana.name;
    };
    "matrix-bot/token" = { };
    "matrix-bot/webhook-secret" = { };
  };

  # List services that you want to enable:
  my.services = {
    backup = {
      enable = true;
      onFailureMail = "server@buehler.rocks";
      passwordFile = secrets."borgbackup/password".path;
      sshKeyFile = secrets."borgbackup/ssh_key".path;
      paths = [ "/" ];
    };
    # My own personal homepage
    homepage = {
      enable = true;
    };
    # Dashboard
    homer = {
      enable = true;
    };
    # PDF toolkit
    pdf-toolkit = {
      enable = true;
    };
    # remote build
    remote-build.enable = true;
    # RSS provider for websites that do not provide any feeds
    rss-bridge = {
      enable = true;
    };
    # voice-chat server
    mumble-server = {
      enable = true;
    };
    # sandbox video game
    # minecraft-server = {
    #   enable = true;
    # };
    # music streaming server
    navidrome = {
      enable = true;
      musicFolder = "/data/music";
    };
    # self-hosted cloud
    nextcloud = {
      enable = true;
      exporterPasswordFile = secrets."nextcloud-exporter/password".path;
    };
    # document management system
    paperless = {
      enable = true;
      passwordFile = secrets."paperless/password".path;
      settings.PAPERLESS_ADMIN_USER = "felix";
      mediaDir = "/data/docs";
    };
    # RSS aggregator and reader
    freshrss = {
      enable = true;
      defaultUser = "felix";
      passwordFile = secrets."freshrss/password".path;
    };
    # self-hosted git server
    git = {
      enable = true;
      passwordFile = secrets."git/password".path;
      runner = {
        enable = true;
        uuid = "ebec0b33-1c67-4eca-bc58-64ec4cd8dc00";
        tokenFile = secrets."forgejo/runner".path;
      };
    };
    # collaborative markdown editor
    hedgedoc = {
      enable = true;
    };
    # a password-generator using the marokov model
    passworts = {
      enable = true;
    };
    # self-hosted photo gallery
    photos = {
      enable = true;
      secretsFile = secrets."photos/secrets".path;
    };
    ssh-server = {
      enable = true;
    };
    initrd-ssh = {
      enable = true;
    };
    # self-hosted recipe manager
    tandoor-recipes = {
      enable = true;
    };

    prometheus = {
      enable = true;
    };
    alertmanager = {
      enable = true;
    };
    matrix-bot = {
      enable = true;
      tokenFile = secrets."matrix-bot/token".path;
      secretFile = secrets."matrix-bot/webhook-secret".path;
    };
    grafana = {
      enable = true;
      passwordFile = secrets."grafana/password".path;
      secretKeyFile = secrets."grafana/secret_key".path;
    };
    loki = {
      enable = true;
    };
    otel = {
      enable = true;
    };
    blackbox = {
      enable = true;
    };
    webserver = {
      enable = true;
    };
    acme = {
      enable = true;
      environmentFile = secrets."acme/inwx".path;
    };
    vpn = {
      enable = true;
      isMaster = true;
      webInterface = {
        enable = true;
        cookieSecretFile = secrets."headscale/cookie".path;
      };
    };
  };
}
