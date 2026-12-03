{ config, lib, pkgs, inputs, ... }:
{
  ## Hostname ##
  networking.hostName = "yggdrasil";
  
  # Ядро последней актуальной версии
  boot.kernelPackages = pkgs.linuxPackages_latest;
  
  ## AMD Radeon GPU ##
  boot.initrd.kernelModules = [ "amdgpu" ];
  services.xserver.videoDrivers = [ "amdgpu" ];
  hardware.graphics.enable = true; # For Steam and ROCM
  hardware.graphics.enable32Bit = true; # For Steam and ROCM
  hardware.amdgpu.opencl.enable = true;# ROCm / HIP для Blender

  hardware.graphics.extraPackages = [ pkgs.rocmPackages.clr.icd ];
  
  nixpkgs.config.rocmSupport = true; # Big package for blender with HIP support
    
  systemd.tmpfiles.rules = let
    rocmEnv = pkgs.symlinkJoin {
      name = "rocm-combined";
      paths = with pkgs.rocmPackages; [ clr rocblas hipblas rocm-device-libs ];
    };
  in [
    "L+ /opt/rocm - - - - ${rocmEnv}"
  ];

  # LightDM and its greeter
  services.xserver.displayManager.lightdm = { 
    enable = false;
    background = "${../backgrounds/field.jpg}";
    greeters.slick = {
  		enable = true;
  		theme.name = "Mint-Y-Aqua";
  		iconTheme.name = "Mint-Y-Blue";
  		cursorTheme.name = "breeze_cursors";
  	};
  };
  
  # Noctalia-greeter
  services.displayManager.noctalia-greeter = {
    enable = true;
    settings = {
      cursor = {
        theme = "breeze_cursors";
        size = 24;
        path = pkgs.kdePackages.breeze;
      };
      appearance = {
        hide_logo = true;
        wallpaper.path = "${../backgrounds/field.jpg}";
      };
      keyboard.numlock = true;
    };
  };
  services.xserver.exportConfiguration = true; # Чтобы работал ввод в xorg сессиях Cinnamon

  #Cinnamon Desktop
  services.xserver.desktopManager.cinnamon.enable = true;
 
  ### ПАКЕТЫ ПРОГРАММ И ШРИФТОВ ###
  environment.systemPackages = with pkgs; [
    pkgsRocm.blender # Blender with HIP support
    mangohud #hsud for games
    rawtherapee
    davinci-resolve
    handbrake
    xinit # Для запуска xor сессии Cinnamon
  ];
  
  
  programs.umbriel.enable = true;
  
  #hardware.bluetooth.enable = true;
  #services.power-profiles-daemon.enable or services.tuned.enable = true;
  #services.upower.enable = true;
}
