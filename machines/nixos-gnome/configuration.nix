{ modulesPath, ... }:

{
  imports = [
    # Include the default incus configuration.
    "${modulesPath}/virtualisation/lxc-container.nix"
    /shared/work/magenta/toplevel-gnome.nix
  ];

  networking.hostName = "nixos-gnome";

  networking = {
    dhcpcd.enable = false;
    useDHCP = false;
    useHostResolvConf = false;
  };

  systemd.network = {
    enable = true;
    networks."50-eth0" = {
      matchConfig.Name = "eth0";
      networkConfig = {
        DHCP = "ipv4";
        IPv6AcceptRA = true;
      };
      linkConfig.RequiredForOnline = "routable";
    };
  };

  system.stateVersion = "26.05"; # Did you read the comment?

  magenta.users.managedUsers = {
    "user1" = {};
    "user2" = { nfsPersistence = true; };
  };
  magenta.home-impermanence.enable = true;
  magenta.desktop.gnome.profiles.base.enable = true;
  magenta.programs.firefox.installDefaultExtensions = true;
}
