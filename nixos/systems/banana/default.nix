{ lib, ...}:
{
  imports = [
    ./hardware-configuration.nix
  ];

  networking.hostName = "banana";

  system.autoUpgrade.flake = "github:cowlingj/nix#banana";

  users.users.server.openssh.authorizedKeys.keys = let key = import ./public-key.nix; in [
    key
  ];

  virtualisation.oci-containers.containers.dumb = {
    image = "docker.io/iampuid0/dumb:latest";
    ports = [ 
      "3005:3005"
      "5055:5055"
      "7878:7878"
      "8096:8096"
      "8282:8282"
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
  systemd.services.podman-dumb.serviceConfig.User = lib.mkForce "server";

  virtualisation.oci-containers.containers.hello = {
    image = "docker.io/crccheck/hello-world:latest";
    ports = [ 
      "8000:8000"
    ];
  };
  systemd.services.podman-hello.serviceConfig.User = lib.mkForce "server";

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