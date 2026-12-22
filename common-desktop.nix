{ config, pkgs, lib, ... }:

{
  config = {
    environment.systemPackages = with pkgs; [
      keepassxc
    ];
    
    programs._1password.enable = true;

    programs._1password-gui.enable = true;
    
    magenta.users.homeManagerConfig = { lib, ...}: {
      xdg.configFile."user-dirs.dirs".force = true;
      xdg.userDirs.enable = true;
      xdg.userDirs.createDirectories = true;
      xdg.userDirs = {
        desktop = null;
      };
    };

    magenta.home-impermanence.persist = {
      roaming.directories = [
        ".config/1Password"
        ".config/keepassxc"
      ];
      local.directories = [
        ".config/1Password/Cache"
        ".config/1Password/Code Cache"
      ];
    };
  };
}