{ config, lib, pkgs, inputs, ... }:

{
  ## Hostname ##
  networking.hostName = "conceptd";
  
  # Ядро стандартное, для совместимости с Nvidia
  boot.kernelPackages = pkgs.linuxPackages;

  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = true; # Nvidia Power Management
    powerManagement.finegrained = true; # Allows D3cold for Nvidia (sleep)
    open = false;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
    prime = {
      sync.enable = false;
      offload = {
        enable = true;
       enableOffloadCmd = true; # create nvidia-offload utilite
      };
      intelBusId = "PCI:0:2:0";
      nvidiaBusId = "PCI:1:0:0";
    };
  };
  hardware.graphics.enable = true;
  hardware.graphics.enable32Bit = true; # For Steam
  
  ## touchscreen ##
  boot.kernelParams = [
    "i2c_hid.polling_interval=0"
    "i2c_hid_acpi.quirks=0x0001" # Принудительный опрос HID-дескрипторов
  ];
  hardware.enableAllFirmware = true;
  services.xserver.wacom.enable = true; # Корректирует правила udev для Wacom/I2C
  
  ## Gnome ##
  services.desktopManager.gnome.enable = true;
  services.displayManager.gdm.enable = true;

  services.xserver.xkb = { layout = "us,ru"; options = "grp:alt_shift_toggle"; };
  services.libinput.enable = true;
 
  ## Wacom touchscreen and digitiser ##
  hardware.sensor.iio.enable = true;
  services.power-profiles-daemon.enable = true;
  
  environment.systemPackages = with pkgs; [
    blender
  ];
}
