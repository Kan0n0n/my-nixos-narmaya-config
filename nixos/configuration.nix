# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, pkgs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  # Use the systemd-boot EFI boot loader.
  # boot.loader.systemd-boot.enable = true;
 boot.loader = { 
    efi.canTouchEfiVariables =true;
    grub = { 
      enable = true;
      device = "nodev";
      efiSupport = true;
      useOSProber = true;
      gfxmodeEfi = "2160x1440";
      theme = ./grub-themes/narmaya-wave-blur;
    };
  };

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  boot.loader.grub.configurationLimit = 10;

  nix.optimise.automatic = true;

  networking.hostName = "philine-on-nixos"; # Define your hostname.
  networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;
  networking.firewall = {
    allowedTCPPorts = [ 24800 ];
    allowedUDPPorts = [ 24800 ];
  };

  # Set your time zone.
  time.timeZone = "Asia/Ho_Chi_Minh";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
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

  # Configure keymap in X11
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

  security.polkit.enable = true;
  security.pam.services.hyprlock = {};

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."philine" = {
    isNormalUser = true;
    description = "Philine Sylvie";
    extraGroups = [ "networkmanager" "wheel" ];
    packages = with pkgs; [
	tree
    ];
    shell = pkgs.zsh;
  };


  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  programs.firefox.enable = true;
  programs.zsh.enable = true;

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [ xdg-desktop-portal-hyprland ];
  };

  xdg.mime.defaultApplications = {
    "inode/directory" = "org.kde.dolphin.desktop";
  };

  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = true;
  };

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];
   
  environment.systemPackages = with pkgs; [
    vim
    wget
    neovim
    git
    alacritty
    kitty
    rofi
    waybar
    hyprpolkitagent
    hyprpaper
    mako
    wl-clipboard
    starship
    zsh-autosuggestions
    zsh-syntax-highlighting
    zsh-completions
    zsh-fzf-tab
    zsh-history-substring-search
    eza
    fzf
    zoxide
    bat
    ripgrep
    fd
    xdg-user-dirs
    grim
    slurp
    satty
    cliphist
    brightnessctl
    playerctl
    hyprlock
    hypridle
    networkmanagerapplet
    pavucontrol
    hyprpicker
    libnotify
    xarchiver
    unar
    p7zip
    zip
    unzip
    cava
    mpvpaper
    fastfetch
    kdePackages.dolphin
    kdePackages.qtwayland   
    kdePackages.qtsvg      
    kdePackages.kio-extras
    papirus-icon-theme
    papirus-folders
    ffmpeg
    wf-recorder
    pkgs.hyprlandPlugins.hyprbars
    (pkgs.runCommand "sddm-narmaya-plum" {} ''
      mkdir -p $out/share/sddm/themes/narmaya-plum
      cp -r ${./sddm-themes/narmaya-plum}/* $out/share/sddm/themes/narmaya-plum/
    '')
];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.11"; # Did you read the comment?

}
