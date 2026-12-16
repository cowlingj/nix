{ pkgs, ... }: {
  imports = [
    ./hardware-configuration.nix
  ];

  networking.hostName = "banana";

  system.autoUpgrade.flake = "github:cowlingj/nix#banana";

  users.users.server.openssh.authorizedKeys.keys = let key = import ./public-key.nix; in [
    key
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
        hash = "sha256-CYFZ4MGgA2/ZPfgzt7825AGG863Dd6Lkc40YozXTQbQ=";
      };
      config.Entrypoint = ["/usr/bin/tini" "-s" "--" "python" "/main.py"];
      enableFakechroot = true;
      fakeRootCommands = ''
        set -e
        mkdir -p /backend/riven
        touch /backend/riven/test.txt
        chown 1000:1000 /backend/riven
      '';
    };
    ports = [ 
      "3000:3000" # ???
      "3005:3005" # dumb frontend
      "5055:5055" # seerr
      "5432:5432" # ???
      "7878:7878" # radarr
      "8096:8096" # jellyfin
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

  networking.firewall.allowedTCPPorts = [
    22
    3005
    5055
    7878
    8096
    8282
    8989
    9696
  ];
  system.stateVersion = "26.11";
}