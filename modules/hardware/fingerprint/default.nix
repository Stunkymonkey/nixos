# Fingerprint reader support
{
  config,
  lib,
  ...
}:
let
  cfg = config.my.hardware.fingerprint;
in
{
  options.my.hardware.fingerprint = {
    enable = lib.mkEnableOption "fingerprint reader configuration";
  };

  config = lib.mkIf cfg.enable {
    services.fprintd.enable = true;

    security.pam.services = {
      # password login is needed to unlock gnome-keyring
      login.fprintAuth = false;

      swaylock.fprintAuth = true;
      sudo.fprintAuth = true;
      polkit-1.fprintAuth = true;
    };
  };
}
