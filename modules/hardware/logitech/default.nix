# Logitech HID++ peripheral support
{
  config,
  lib,
  ...
}:
let
  cfg = config.my.hardware.logitech;
in
{
  options.my.hardware.logitech = {
    enable = lib.mkEnableOption "logitech configuration";
  };

  config = lib.mkIf cfg.enable {
    programs.openlogi.enable = true;
  };
}
