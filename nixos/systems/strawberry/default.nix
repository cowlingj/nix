{ pkgs, ... }: {
  imports = [
    ./hardware-configuration.nix
  ];

  networking.hostName = "strawberry";

  boot.loader.efi.canTouchEfiVariables = false;
  boot.loader.systemd-boot.enable = false;

  system.autoUpgrade.flake = "github:cowlingj/nix#strawberry";

  users.users.server.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEcTckP+C3TbrnSCuSQbwD6miHAjpZrSs2jbGFUFfFIs"
  ];

  virtualisation.oci-containers.containers.dumb = {
    image = "dumb:local";
    imageFile = pkgs.dockerTools.buildLayeredImage {
      name = "dumb";
      tag = "local";
      fromImage = pkgs.dockerTools.pullImage {
        imageName = "docker.io/iampuid0/dumb";
        finalImageTag = "upstream";
        imageDigest = "sha256:ce8c80775b0955cf5b89ab6e488b54cadaa0387929850aa77c5b404f88132dc8";
        hash = "sha256-B7ssc61o3HyHAmrjhgX2TNyCw0s3eznhriDJ5+gLX24=";
      };
      config.Entrypoint = ["/usr/bin/tini" "-s" "--" "python" "/main.py"];
      enableFakechroot = true;
      fakeRootCommands = ''
        mkdir -p /mnt/debrid/decypharr_downloads/radarr:Debrid /mnt/debrid/decypharr_downloads/sonarr:Debrid
        chown 1000:1000 /mnt/debrid/decypharr_downloads/radarr:Debrid /mnt/debrid/decypharr_downloads/sonarr:Debrid
      '';
    };
    ports = [ 
      "3005:3005" # dumb frontend
      "5055:5055" # seerr
      "7878:7878" # radarr
      "8088:8088" # altmount
      "8096:8096" # jellyfin
      "8282:8282" # decypharr
      "8989:8989" # sonarr
      "9696:9696" # prowlarr
    ];
    volumes = [
      "config:/config"
      "log:/log"
      "data:/data"
    ];
    environment = {
      TZ = "Europe/London";
      PUID = "1000";
      PGID = "1000";
    };
    devices = [
      "/dev/dri:/dev/dri"
      "/dev/fuse:/dev/fuse:rwm"
    ];
    capabilities = {
      SYS_ADMIN = true;
    };
  };

  # networking.firewall.allowedTCPPorts = [
  #   22
  #   3005
  #   5055
  #   7878
  #   8096
  #   8282
  #   8989
  #   9696
  # ];
  system.stateVersion = "26.11";
}