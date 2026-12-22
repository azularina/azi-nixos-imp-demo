{ config, pkgs, lib, ... }:

let
  inherit (lib)
    getAttr
    mapAttrs
    mkEnableOption
    mkMerge
    mkOption
    types
  ;

  cfg = config.magenta.users;
  cfgmu = config.magenta.users.managedUsers;

  managedUserOptions =
    { name, ... }:
    {
      options = {
        nfsPersistence = mkEnableOption "store roaming persistent data on NFS, if available";
        # transientHome = mkEnableOption "store home directory such that non-persisted contents are discarded each boot";
        homeManagerConfig = mkOption {
          default = { };
          type = types.anything;
          description = "Home Manager config to apply to this user; overriding the global magenta.users.HomeManagerConfig";
        };
      };
    };
in
{
  options.magenta.users = {
    # TODO add options for common and per-user nixos users.users.<username> options

    managedUsers = mkOption {
      default = { };
      type = types.attrsOf (types.submodule managedUserOptions);
    };
    homeManagerConfig = mkOption {
      type = types.anything;
      description = "default Home Manager configs to apply to all managed users";
    };
  };

  config = mkMerge [
    { home-manager.users = mapAttrs (n: v: cfg.homeManagerConfig) cfgmu; }
    { home-manager.users = mapAttrs (n: v: (getAttr n cfgmu).homeManagerConfig) cfgmu; }
  ];
}