{ config, pkgs, lib, ... }:

{
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  environment.systemPackages = with pkgs; [
    wget
  ];

  programs.nixtamal.enable = true;

  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;

  virtualisation.podman.enable = true;
  virtualisation.podman.dockerCompat = true;

  users.users.user1 = {
    isNormalUser = true;
    hashedPassword = "$y$j9T$u6CgGmHKEhk6aVV1g1e/c.$iMghkZ8s.AqbJRyFJWu6zIg0Ian1nWt6aelSrTOyS7."; # 'user'
    extraGroups = [ "wheel" ]; # Enable ‘sudo’ for the user.
  };

  users.users.user2 = {
    isNormalUser = true;
    hashedPassword = "$y$j9T$u6CgGmHKEhk6aVV1g1e/c.$iMghkZ8s.AqbJRyFJWu6zIg0Ian1nWt6aelSrTOyS7."; # 'user'
    extraGroups = [ "wheel" ]; # Enable ‘sudo’ for the user.
  };

  magenta.users.homeManagerConfig = { lib, ... }: {
    home.stateVersion = "26.05";

    programs.bash.enable = true;

    home.file.".my.magenta-hm-sentinel-3".text = "hello, world, from magenta config! (3)";
  };
}