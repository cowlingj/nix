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
    image = "dumb:upstream";
    imageFile = pkgs.dockerTools.buildImage {
      name = "dumb";
      tag = "local";
      fromImage = pkgs.dockerTools.pullImage {
        imageName = "docker.io/iampuid0/dumb:latest";
        finalImageTag = "upstream";
        imageDigest = "sha256:ce8c80775b0955cf5b89ab6e488b54cadaa0387929850aa77c5b404f88132dc8";
        hash = "sha256-HPTs4qoN0K/HkWd9Kfyqwgw9YGMfsceBTU0mFG7iRiQ=";
      };
      runAsRoot = ''
        mkdir -p /backend/riven
        chown 1000:1000 /backend/riven
      '';
    };
    ports = [ 
      "3000:3000"
      "3005:3005"
      "5055:5055"
      "5432:5432"
      "7878:7878"
      "8096:8096"
      "8989:8989"
      "9696:9696"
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