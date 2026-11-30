# avahi related settings
{
  config,
  lib,
  ...
}:
let
  cfg = config.my.system.avahi;
in
{
  options.my.system.avahi = {
    enable = lib.mkEnableOption "avahi configuration";
  };

  config = lib.mkIf cfg.enable {
    services.avahi = {
      enable = true;
      nssmdns4 = true;
      nssmdns6 = true;
      settings.publish = {
        disable-publishing = false;
        disable-user-service-publishing = false;
        publish-addresses = true;
        publish-workstation = true;
      };
    };
  };
}
