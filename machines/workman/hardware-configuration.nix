{
  pkgs,
  ...
}:
{
  services = {
    power-profiles-daemon.enable = true;
    tlp.enable = false;

    # power button is also the fingerprint reader
    logind.settings.Login.HandlePowerKey = "suspend";
  };

  systemd.services.audio-off = {
    description = "Mute audio before suspend";
    wantedBy = [ "sleep.target" ];
    serviceConfig = {
      Type = "oneshot";
      Environment = "XDG_RUNTIME_DIR=/run/user/1000";
      User = "felix";
      RemainAfterExit = "yes";
      ExecStart = "${pkgs.pamixer}/bin/pamixer --mute";
    };
  };

  my.hardware = {
    action-on-low-power.enable = true;
    auto-brightness = {
      enable = true;
      onBatteryOnly = true;
    };
    bluetooth.enable = true;
    debug.enable = true;
    drive-monitor.enable = true;
    fingerprint.enable = true;
    firmware = {
      enable = true;
      cpuFlavor = "amd";
    };
    graphics = {
      enable = true;
      gpuFlavor = "amd";
    };
    id-card.enable = true;
    logitech.enable = true;
    monitor.enable = true;
    sound.enable = true;
    thunderbolt.enable = true;
    yubikey.enable = true;
  };
}
