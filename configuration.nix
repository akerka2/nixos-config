{config, lib, pkgs, inputs, ...}:
{
  ## ОПРЕДЕЛЕНИЕ ПОЛЬЗОВАТЕЛЕЙ ## Don't forget to set a password with ‘passwd’.
  users.users.akerka = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "docker"
      "video"
      "render"
    ]; # wheel enables ‘sudo’ for the user. docker, video and render needed by Docker
    hashedPassword = "$6$wNwTFr2lCALC4NbF$jDsQGztIeRC1Pe9GZhDdqWKg4y43Ke4JYu9km5td2EMreoX4rIqhKLNkkwYgtJvwbfm6lgmjC/5E6QV.FitI5.";
    shell = pkgs.zsh;
  };
  users.users.root.hashedPassword = "!"; # To prevent login under root

  ## ОПЦИИ ЗАГРУЗЧИКА ##
  boot.loader.systemd-boot.enable = true; # Use the systemd-boot EFI boot loader.
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.systemd-boot.configurationLimit = 3; # Limit number of kernels
  boot.loader.systemd-boot.consoleMode = "max"; # maximal resolution during boot-time
  boot.loader.timeout = 6; # Skip boot menu
  #boot.consoleLogLevel = 3; # Set kernel boot-time verbose level. 3-errors, 4-warnings
  boot.kernelParams = [
    "quiet"
    "splash"
  #  "intremap=on"
  #  "boot.shell_on_fall"
  #  "udev.log_priority=3"
  #  "rd.systemd.show_status=auto"
  ];
  boot.plymouth.enable = true; # Use plymout for bootscreen
  boot.plymouth.themePackages = [ (pkgs.catppuccin-plymouth.override { variant = "mocha"; }) ]; # Bundle theme-package into initrd
  boot.plymouth.theme = "catppuccin-mocha";
  boot.plymouth.logo = pkgs.runCommand "empty.png" { buildInputs = [ pkgs.imagemagick ]; } ''
    convert -size 1x1 xc:transparent $out
  ''; # Create empty png to supress nix-logo injection

  # Крупный шрифт от этапа включения
  console = {
    earlySetup = true;
    packages = with pkgs; [ terminus_font ];
    font = "ter-v18n";
  };

  ## GUI ##
  services.xserver.enable = true; # Включаем xserver (нужен даже для Wayland-сессии Cinnamon — так устроен модуль)

  ## NETWORK ##
  networking.networkmanager.enable = true; # Configure network connections interactively with nmcli or nmtui.

  ## SOUND ##
  services.pipewire.enable = true;
  services.pipewire.pulse.enable = true;

  ### REGION ###
  time.timeZone = "Asia/Jerusalem";

  services.xserver.xkb = {
    layout = "us,ru";
    options = "grp:alt_shift_toggle";
  };

  ## SNAPPER SUBVOLUMES INITIALIZATION ##
  systemd.tmpfiles.settings = {
    "snapper-snapshots" = {
      "/home/akerka/Documents/Actual/.snapshots" = {
        v = {
          user = "root";
          group = "root";
          mode = "0700";
        };
      };
    };
  };

  # === SNAPPER ===
  services.snapper.configs = {
    documents-actual = {
      SUBVOLUME = "/home/akerka/Documents/Actual";
      ALLOW_USERS = [ "akerka" ];
      NUMBER_LIMIT = "7";
      NUMBER_LIMIT_IMPORTANT = "4";
      TIMELINE_CREATE = true;
      TIMELINE_CLEANUP = true;
      TIMELINE_HOURLY = "0";
      TIMELINE_DAILY = "7";
      TIMELINE_WEEKLY = "4";
      TIMELINE_MONTHLY = "0";
      TIMELINE_YEARLY = "0";
    };
  };

  ### ПАКЕТЫ ПРОГРАММ И ШРИФТОВ ###
  nixpkgs.config.allowUnfree = true; # Allow unfree software

  environment.systemPackages = with pkgs; [
    autoPatchelfHook # Патчить бинарные файлы для работы в условиях nixos
    cage # Run gui-apps in tty by: cage _programname_
    direnv # For vs code nixos edits
    dracut # Provides lsinitrd
    ffmpeg
    ffmpegthumbnailer
    git
    gnome-system-monitor
    htop
    inotify-tools # For inotifywait - file monotor
    kdePackages.breeze # Cursor theme
    libreoffice
    lshw
    mint-l-icons
    nano
    nemo-preview
    nvd
    patchelf # Патчить бинарные файлы для работы в условиях nixos
    protonup-qt # Proton-GE
    pciutils # Provide lspci
    poppler-utils # Provide pdftoppm
    (python3.withPackages (ps: [ ps.openpyxl ]))
    qbittorrent
    qimgv
    rclone
    signal-desktop
    snapper # Для стека бэкапа
    syncthing
    wget
    yt-dlp
    ntfsprogs-plus
    brave
    gamescope
    xkb-switch
    kitty
  ];

  # ПАКЕТЫ, ДЛЯ КОТОРЫХ В NixOS ЕСТЬ МОДУЛИ
  programs.appimage = {
    enable = true;
    binfmt = true;
  };
  programs.dconf.enable = true; # Enables extensions support
  programs.firefox.enable = true;
  programs.gamemode.enable = true; # Сервис GameMode используется Steam для оптимизации игр

  # Возможность запускать .appimage
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [ gtk3 glib cairo pango gdk-pixbuf atk libx11 zlib stdenv.cc.cc ];

  # Enable Steam
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
    extraCompatPackages = with pkgs; [ proton-ge-bin ];
  };

  programs.zsh = {
    enable = true;
    autosuggestions.enable = true;
    syntaxHighlighting.enable = true;
  };

  services.syncthing = {
    enable = true;
    user = "akerka";
    dataDir = "/home/akerka/Clouds/Syncthing";
    configDir = "/home/akerka/.config/syncthing";
    openDefaultPorts = true; # opens port 22000 in firewall
  };

  # УБЕРЕМ ЛИШНИЕ ПРОГРАММЫ
  environment.cinnamon.excludePackages = with pkgs; [
    celluloid
    warpinator
  ];
  services.speechd.enable = false; # база сырых голосов слишком велика 600МБ
  services.orca.enable = false; # orca (экранный диктор) тянет speechd

  # ШРИФТЫ
  fonts = {
    enableDefaultPackages = false;

    packages = with pkgs; [
      nerd-fonts.jetbrains-mono
      nerd-fonts.meslo-lg
      inter
      noto-fonts-color-emoji
      ibm-plex
    ];

    fontconfig = {
      enable = true;
      defaultFonts = {
        serif = [ "Noto Serif" ];
        sansSerif = [ "Noto Sans" ];
        monospace = [
          "JetBrainsMono Nerd Font"
          "IBM Plex Mono"
        ];
        emoji = [ "Noto Color Emoji" ];
      };
    };
  };

  ### ВКЛЮЧИМ Flake, HomeManager И НАСТРОИМ ###
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  home-manager.backupFileExtension = "backup";

  system.stateVersion = "25.11"; # Initial OS version
  system.autoUpgrade = {
    enable = true; # Enable auto update
    flake = "/etc/nixos";
    dates = "weekly";
    persistent = true;
  };

  # Garbage collector
  nix.gc = {
    automatic = true;
    dates = "weekly";
    persistent = true;
    options = "--delete-older-than 30d";

  };
  # И оптимизация store (дедупликация)
  nix.settings.auto-optimise-store = true;
  
  nix.settings = {
    extra-substituters = [
      "https://noctalia.cachix.org"
      "https://umbriel.cachix.org"
    ];
    extra-trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      "umbriel.cachix.org-1:JfNq/2yg2S6D6z4Z2dVSZrZlDPQTKtexB6GAVLD98nw="
    ];
  };
}
