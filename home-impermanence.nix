{ config, pkgs, lib, ... }:

with lib;
let
  inherit (types)
    enum
    str
    listOf
  ;

  cfg = config.magenta.home-impermanence;
  cfgmu = config.magenta.users.managedUsers;

  userdataLocalDir = config.magenta.home-impermanence.userdataBaseDir + "/local";
  userdataRoamingDir = userName: if (getAttr userName cfgmu).nfsPersistence
    then config.magenta.home-impermanence.userdataBaseDir + "/roaming-nfs"
    else config.magenta.home-impermanence.userdataBaseDir + "/roaming";
  # TODO consider moving to /var/usercache
  userdataCacheDir = config.magenta.home-impermanence.userdataBaseDir + "/cache";

  commonConfig = {
    hideMounts = true;
  };
in
{
  options.magenta.home-impermanence = {
      enable = mkEnableOption "enable home impermanence";
      # backend = mkOption {
      #   type = enum [ "tmpfs" "zfs" ];
      # };
      userdataBaseDir = mkOption {
        type = str;
        default = "/var/userdata";
      };
      persist.roaming.files = mkOption {
        type = listOf types.anything;
        default = [];
      };
      persist.roaming.directories = mkOption {
        type = listOf types.anything;
        default = [];
      };
      persist.local.files = mkOption {
        type = listOf types.anything;
        default = [];
      };
      persist.local.directories = mkOption {
        type = listOf types.anything;
        default = [];
      };
      persist.cache.files = mkOption {
        type = listOf types.anything;
        default = [];
      };
      persist.cache.directories = mkOption {
        type = listOf types.anything;
        default = [];
      };
    };

  config = lib.mkIf cfg.enable {
    magenta.home-impermanence.persist = {
      roaming.directories = [
        "Downloads"
        "Documents"
        "work"
        "tmp"
        ".config/dconf"
        ".config/gtk-3.0"
        { directory = ".ssh"; mode = "0700"; }
        { directory = ".local/share/keyrings"; mode = "0700"; } # oo7
      ];
      roaming.files = [
        ".bash_history"
        ".fonts.conf"
      ];
      local.directories = [
        ".local/share/containers" # podman
      ];
    };
  
    home-manager.users = mapAttrs (n: v: { 
      home.persistence.${(userdataRoamingDir n)} = commonConfig // {
        directories = cfg.persist.roaming.directories;
        files = cfg.persist.roaming.files;
        };
      home.persistence.${userdataLocalDir} = commonConfig // {
        directories = cfg.persist.local.directories;
        files = cfg.persist.local.files;
        };
      home.persistence.${userdataCacheDir} = commonConfig // {
        directories = cfg.persist.cache.directories;
        files = cfg.persist.cache.files;  
        };
      }) cfgmu;
  };
}