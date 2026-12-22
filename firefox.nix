{ config, pkgs, lib, ... }:

let
  cfg = config.magenta.programs.firefox;
in
{
  options.magenta.programs.firefox = {
    installDefaultExtensions = lib.mkEnableOption "Automatically install select Firefox extensions";
  };

  config = {
    programs.firefox.enable = true;
  
    programs.firefox.policies = lib.mkMerge [{
      OverrideFirstRunPage = "";
      OverridePostUpdatePage =  "";
      SkipTermsOfUse = true;
      }
      (lib.mkIf cfg.installDefaultExtensions {
        ExtensionSettings = {
          "uBlock0@raymondhill.net" = {
            installation_mode = "normal_installed";
          };
        };
      })
    ];

    magenta.users.homeManagerConfig = { lib, ...}: {
      programs.firefox.enable = true;
      programs.firefox.profiles."default" = {
        search = {
          force           = true;
          default         = "ddg";
          privateDefault  = "ddg";
        };
      };
      home.file.".config/mozilla/firefox/profiles.ini".force = true;
    };

    magenta.home-impermanence.persist = {
      roaming.directories = [
        ".config/mozilla"
      ];
      cache.directories = [
        ".cache/mozilla"
      ];
    };
  };
}