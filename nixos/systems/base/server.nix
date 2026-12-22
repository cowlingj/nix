{ 
  pkgs, username, lib, ...
}: {
  # Bootloader
  boot.loader.systemd-boot.enable = lib.mkDefault true;
  boot.loader.efi.canTouchEfiVariables = lib.mkDefault true;

  # Networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Europe/London";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_GB.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_GB.UTF-8";
    LC_IDENTIFICATION = "en_GB.UTF-8";
    LC_MEASUREMENT = "en_GB.UTF-8";
    LC_MONETARY = "en_GB.UTF-8";
    LC_NAME = "en_GB.UTF-8";
    LC_NUMERIC = "en_GB.UTF-8";
    LC_PAPER = "en_GB.UTF-8";
    LC_TELEPHONE = "en_GB.UTF-8";
    LC_TIME = "en_GB.UTF-8";
  };

  programs.ssh.startAgent = false;

  # Configure console keymap
  console.useXkbConfig = true;
  services.xserver.enable = false;
  services.xserver.xkb = {
    layout = "gb";
    variant = "extd";
  };

  services.fwupd.enable = true;

  # https://community.frame.work/t/framework-nixos-linux-users-self-help/31426/55
  powerManagement.powertop.enable = true;
  services.fstrim.enable = true;

  programs.zsh.enable = true;
  programs.zsh.interactiveShellInit = ''
    bindkey -v
    bindkey '^R' history-incremental-search-backward
  '';
  environment.pathsToLink = [ "/share/zsh" ];

  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs; [
    git
    git-lfs
    vim
    lvm2
    findutils
    busybox
    usbutils
    gnupg
    python3
    parted
    pciutils
  ];

  nix = {
    optimise.automatic = true;
    settings = {
      auto-optimise-store = true;
      experimental-features = [ "nix-command" "flakes" ];
      flake-registry = "";
      download-buffer-size = 512 * 1024 * 1024;
    };

    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 7d --delete-older-than +3";
    };
  };

  services.avahi = {
    enable = true;
    settings.publish = {
      disable-publishing = false;
      disable-user-service-publishing = false;
      publish-domain = true;
      publish-addresses = true;
    };
  };

  services.openssh = {
    enable = true;
    ports = [ 22 ];
    settings = {
      PasswordAuthentication = false;
    };
  };

  virtualisation.podman = {
    enable = true;
    defaultNetwork.settings.dns_enabled = true;
  };

  users.groups.podman = {};

  users.groups.server = {
    gid = 1000;
    name = username;
  };
  users.users.server = {
    uid = 1000;
    name = username;
    group = username;
    isNormalUser = true;
    extraGroups = [ "networkmanager" "wheel" "podman" ];
    subUidRanges = [
      {
        count = 65536;
        startUid = 100000;
      }
    ];
    subGidRanges = [
      {
        count = 65536;
        startGid = 100000;
      }
    ];
  };

  system.autoUpgrade = {
    enable = true;
    allowReboot = true;
    dates = "05:00";
    runGarbageCollection = true;
  };
}
