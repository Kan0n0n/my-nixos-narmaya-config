{ pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  # Boot loader (GRUB2 with Narmaya Wave-blur theme)
  boot.loader = {
    efi.canTouchEfiVariables = true;
    grub = {
      enable = true;
      device = "nodev";
      efiSupport = true;
      useOSProber = true;
      configurationLimit = 10;
      gfxmodeEfi = "2160x1440";
      theme = ./grub-themes/narmaya-wave-blur;
    };
  };

  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Automatic garbage collection & store optimization
  nix = {
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
    optimise.automatic = true;
  };

  #Swap
  zramSwap = {
    enable = true;
    memoryPercent = 50; 
  };

  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 4 * 1024;
    }
  ];

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    extra-substituters = [ "https://mandara.cachix.org" ];
    extra-trusted-public-keys = [
      "mandara.cachix.org-1:oOp26vScHzVwCDKAGScpvgPFE8r06UQpDyCdA5u1gh8="
    ];
  };

  # Networking
  networking = {
    hostName = "philine-on-nixos";
    networkmanager.enable = true;
    firewall = {
      allowedTCPPorts = [ 24800 ];
      allowedUDPPorts = [ 24800 ];
    };
  };

  # Time zone & locale
  time.timeZone = "Asia/Ho_Chi_Minh";

  i18n = {
    defaultLocale = "en_US.UTF-8";
    extraLocaleSettings = {
      LC_ADDRESS = "en_US.UTF-8";
      LC_IDENTIFICATION = "en_US.UTF-8";
      LC_MEASUREMENT = "en_US.UTF-8";
      LC_MONETARY = "en_US.UTF-8";
      LC_NAME = "en_US.UTF-8";
      LC_NUMERIC = "en_US.UTF-8";
      LC_PAPER = "en_US.UTF-8";
      LC_TELEPHONE = "en_US.UTF-8";
      LC_TIME = "vi_VN";
    };
  };

  # Keyboard & display manager
  services.xserver.xkb = {
    layout = "jp";
    variant = "";
  };

  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
    theme = "narmaya-plum";
    settings.Theme.ThemeDir = "/run/current-system/sw/share/sddm/themes";
  };

  security = {
    polkit.enable = true;
    pam.services.hyprlock = {};
  };

  # User account
  users.users."philine" = {
    isNormalUser = true;
    description = "Philine Sylvie";
    extraGroups = [ "networkmanager" "wheel" ];
    packages = with pkgs; [
      tree
    ];
    shell = pkgs.zsh;
  };

  # Programs & desktop environment
  programs = {
    firefox.enable = true;
    zsh.enable = true;
    hyprland = {
      enable = true;
      withUWSM = true;
      xwayland.enable = true;
    };
  };

  xdg = {
    portal = {
      enable = true;
      extraPortals = with pkgs; [ xdg-desktop-portal-hyprland ];
    };
    mime.defaultApplications = {
      "inode/directory" = "org.kde.dolphin.desktop";
    };
  };

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];

  environment.systemPackages =
    let
      sddmNarmayaTheme = pkgs.runCommand "sddm-narmaya-plum" {} ''
        mkdir -p $out/share/sddm/themes/narmaya-plum
        cp -r ${./sddm-themes/narmaya-plum}/* $out/share/sddm/themes/narmaya-plum/
      '';
    in
    with pkgs;
    [
      # Core CLI & editors
      vim
      neovim
      wget
      git
      starship
      eza
      fzf
      zoxide
      bat
      ripgrep
      fd
      fastfetch
      cava
      libnotify
      xdg-user-dirs

      # Zsh plugins
      zsh-autosuggestions
      zsh-syntax-highlighting
      zsh-completions
      zsh-fzf-tab
      zsh-history-substring-search

      # Terminals & desktop utilities (BrutalDots + Quickshell)
      alacritty
      kitty
      quickshell
      hyprsunset
      hyprpicker
      wl-clipboard
      cliphist
      grim
      slurp
      satty
      brightnessctl
      playerctl
      pavucontrol

      # Archives & media
      # xarchiver
      # unar
      p7zip
      zip
      unzip
      ffmpeg
      wf-recorder
      vlc

      # File manager & Qt/icon theming
      kdePackages.dolphin
      kdePackages.qtwayland
      kdePackages.qtsvg
      kdePackages.kio-extras
      papirus-icon-theme
      papirus-folders

      sddmNarmayaTheme
    ];

  # Keep this pinned to the NixOS release originally installed on this machine.
  system.stateVersion = "26.11";
}
