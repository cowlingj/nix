{ pkgs, config, ... }:
{
  services.flatpak.enable = true;
  services.flatpak.packages = [
    "com.usebottles.bottles"
    "com.github.tchx84.Flatseal"
    "com.bambulab.BambuStudio"
    "com.icons8.Lunacy"
  ];
  services.flatpak.uninstallUnmanaged = true;
  services.podman.enable = true;
  systemd.user.targets.podman = {
    Install.WantedBy = ["default.target"];
    Unit = {
      Wants = ["podman.service"];
    };
  };
  programs.zsh.enable = true;
  programs.zsh.initContent = ''
    bindkey -v
    bindkey '^R' history-incremental-search-backward
  '';
  programs.zsh.dotDir = "${config.xdg.configHome}/zsh";
  programs.vim = {
    enable = true;
    defaultEditor = true;
  };

  programs.firefox.enable = true;
  programs.firefox.configPath = "${config.xdg.configHome}/mozilla/firefox";

  xdg.desktopEntries.gocryptmount = {
    name = "Gocryptmount - Private";
    genericName = "Mount Directory";
    exec = "${pkgs.gocryptmount}/bin/gocryptmount ${config.home.homeDirectory}/.Private ${config.home.homeDirectory}/Private";
    terminal = false;
  };

  home.packages = with pkgs; [
    # communcation
    discord
    discover-overlay

    # utility
    dconf-editor
    google-chrome
    obsidian
    unar
    p7zip-rar
    unrar
    xarchiver
    curl
    pkgs.unstable.proton-vpn
    libwacom
    showtime
    ventoy-full-gtk

    # privacy
    bitwarden-desktop
    bitwarden-cli
    gocryptfs
    gocryptmount
    gnupg

    # development
    vscode
    bruno
    bruno-cli
    podman-desktop
    pkgs.unstable.podman-compose
    valentina

    # emulation
    pcsx2

    # design
    krita
    openscad
    godot_4
    blender
    pixelorama
    freecad
    inkscape
    rpi-imager
    seamly2d

    # games
    prismlauncher
    foundryvtt-wrapper
  ];
}
