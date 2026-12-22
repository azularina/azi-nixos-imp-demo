{ config, pkgs, lib, ... }:

{
  config = {
    nixpkgs.config.allowUnfree = true;

    environment.systemPackages = with pkgs; [ vscode ];

    magenta.users.homeManagerConfig = { lib, ...}: {
      programs.vscode.enable = true;
      programs.vscode.profiles."default" = {
        userSettings = {
          "editor.tabSize" = 2;
        };
      };
    };

    magenta.home-impermanence.persist = {
      roaming.directories = [
        ".config/Code/User"
      ];
      local.directories = [
        ".config/Code"
      ];
    };
  };
}