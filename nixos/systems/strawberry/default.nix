{
  imports = [
    ./hardware-configuration.nix
  ];

  networking.hostName = "strawberry";

  system.autoUpgrade.flake = "github:cowlingj/nix#strawberry";

  users.users.server.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEcTckP+C3TbrnSCuSQbwD6miHAjpZrSs2jbGFUFfFIs"
  ];

  virtualisation.oci-containers.containers.dumb = {
    image = "docker.io/iampuid0/dumb:2.26.0";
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