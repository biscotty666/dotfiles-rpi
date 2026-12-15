# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running `nixos-help`).

{ config, pkgs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      ./nixos/cachix.nix
      ./nixos/utilities.nix
      ./nixos/lsp.nix
      ./nixos/langs.nix
      ./nixos/options.nix
      ./nixos/zsh.nix
    ];

  # Use the extlinux boot loader. (NixOS wants to enable GRUB by default)
  boot.loader.grub.enable = false;
  # Enables the generation of /boot/extlinux/extlinux.conf
  boot.loader.generic-extlinux-compatible.enable = true;

  networking.hostName = "rpi"; # Define your hostname.
  # Pick only one of the below networking options.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.
  # networking.networkmanager.enable = true;  # Easiest to use and most distros use this by default.
  networking.extraHosts =
    ''
      192.168.0.150 Vostro
    '';
  # Set your time zone.
  time.timeZone = "US/Denver";


  # Enable the X11 windowing system.
  # services.xserver.enable = true;

  systemd.timers."restic-backup" = {
  wantedBy = [ "timers.target" ];
    timerConfig = {
      OnBootSec = "5m";
      OnUnitActiveSec = "24h";
      Unit = "restic-backup.service";
    };
  };

  systemd.services."restic-backup" = {
    script = ''
      set -eu
      /home/biscotty/.bin/restic-backup.sh
    '';
    serviceConfig = {
      Type = "oneshot";
      User = "biscotty";
    };
  };
 

  # Configure keymap in X11
  # services.xserver.layout = "us";
  # services.xserver.xkbOptions = "eurosign:e,caps:escape";

  # Enable CUPS to print documents.
  # services.printing.enable = true;

  # Enable sound.
  # sound.enable = true;
  # hardware.pulseaudio.enable = true;

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.nixos = {
    isNormalUser = true;
    extraGroups = [ "wheel" ]; # Enable ‘sudo’ for the user.
    packages = with pkgs; [
  #     firefox
  #     tree
    ];
  };
  users.users.biscotty = {
    isNormalUser = true;
    extraGroups = [ "wheel" "docker" ]; # Enable ‘sudo’ for the user.
    linger = true;
    packages = with pkgs; [
  #     firefox
  #     tree
    ];
  };
  
  users.users.nextcloud = {
    isNormalUser = true;
    # extraGroups = [ "wheel" "docker" ]; # Enable ‘sudo’ for the user.
    packages = with pkgs; [
  #    firefox
  #     tree
    ];
  };

  environment.sessionVariables = rec {
    RESTIC_REPOSITORY = "/home/biscotty/restic";
    RESTIC_PASSWORD_FILE="$HOME/.config/restic";
    NIXOS_OZONE_WL="1";
    PATH = [
      "$HOME/.bin"
    ];
  };

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    certbot
    gh
    wget
    nvd
    git
    alacritty
    restic
    sshfs
    pocketbase
    w3m
    helix
    vimPlugins.vim-cpp-enhanced-highlight
    fastfetch
    #redis
    #docker-compose
neovim
ripgrep
    btop
    zellij
    tack
    nix-output-monitor
    distrobox
    gh
    podman
    podman-compose
    mariadb
  ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = true;
      PermitRootLogin = "without-password";
    };
  };

  services.postgresql = {
    enable = true;
    package = pkgs.postgresql_18;
    ensureDatabases = [ "mydatabase" ];
    enableTCPIP = true;
    settings.port = 5432;
    authentication = pkgs.lib.mkForce ''
      #...
      #type 	database DBuser origin-address 	auth-method
      local	all	 all			trust
      # ipv4
      host  	all      all     127.0.0.1/32  	trust
      # ipv6
      host 	all      all     ::1/128        trust
    '';
    initialScript = pkgs.writeText "backend-initScript" ''
      CREATE ROLE nixcloud WITH LOGIN PASSWORD 'nixcloud' CREATEDB;
      CREATE DATABASE nixcloud;
      GRANT ALL PRIVILEGES ON DATABASE nixcloud TO nixcloud;
    '';
  };

  virtualisation.podman = {
    enable = true;
    defaultNetwork.settings.dns_enabled = true;
  };

  #virtualisation.docker = {
    #enable = true;
    #rootless = {
      #enable = true;
      #setSocketVariable = true;
    #};
  #};
  # Open ports in the firewall.
  networking.firewall.allowedTCPPorts = [ 8082 9000 8080 5000 5173 3000 3001 80 443 ];
  networking.firewall.allowedUDPPorts = [ 8082 9000 8080 5000 5173 3000 3001 80 443 ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;
  
  services.nginx = {
    package = pkgs.nginxStable.override { openssl = pkgs.libressl; };
    enable = true;
    virtualHosts = {
      "biscotty.net" = {
        addSSL = true;
   #    enableACME = true;
        sslCertificate = "/etc/ssl/www.biscotty4.net.crt";
        sslCertificateKey = "/etc/ssl/www.biscotty4.net.key";
        root = "/var/lib/www/biscotty.online";
        # locations."/" = {
        #   proxyPass = "http://localhost:3000";
        #   # proxyPass = "http://192.168.0.150:3000";
        #   proxyWebsockets = true;
        # };
      };
      #"nextcloud.biscotty.online" = {
      #  locations."/".proxyPass = "http://192.168.0.150:8080";
      #};
    };
  };
#  security.acme = {
#    acceptTerms = true;
#    defaults.email = "biscotty666@gmail.com";
#    certs."biscotty.online" = {
#      webroot = "/var/lib/acme/challenges-biscotty-online";
#      email = "biscotty666@gmail.com";
#      group = "nginx";
#      extraDomainNames = ["www.biscotty.online" ];
#    };
#  };

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  system.autoUpgrade = {
    enable = true;
    allowReboot = true;
  };
  nix.settings.auto-optimise-store = true;
  nix.gc = {
    automatic = true;
    dates = "daily";
    options = "--delete-older-than 10d";
  };

  nixpkgs.config.allowUnfree = true;
  nix = {
    # package = pkgs.nixFlakes;
    extraOptions = ''
      experimental-features = nix-command flakes
    '';
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It's perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "23.05"; # Did you read the comment?

}

