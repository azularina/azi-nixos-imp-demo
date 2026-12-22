{ config, pkgs, lib, ... }:

let
  mkWeakForce = val: lib.mkOverride 60 val; # just barely loses to mkForce
  mkStrongDefault = val: lib.mkOverride 900 val; # just barely wins over mkDefault

  cfg = config.magenta.desktop.gnome;
in
{
  options.magenta.desktop.gnome = {
    enableExcludedCoreApps = lib.mkEnableOption "enable select generally excluded core apps";
    profiles = {
      base.enable = lib.mkEnableOption "GNOME base apps and services";
      extra.enable = lib.mkEnableOption "add select extra GNOME apps and/or accessories";
      office.enable = lib.mkEnableOption "TODO desc";
    };
  };

  config = lib.mkMerge [
    {
      services.desktopManager.gnome.enable = true;
      services.displayManager.gdm.enable = true;
      services.gnome.gnome-remote-desktop.enable = true;

      systemd.services.gnome-remote-desktop = { 
        wantedBy = [ "graphical.target" ]; # for starting the unit automatically at boot
      };

      networking.firewall.allowedTCPPorts = [
        3389 # RDP
      ];
      # 2026-12-14
      # awaiting nixos picking up gnome-remote-desktop >=51.1
      # related: (gdm issue): https://github.com/NixOS/nixpkgs/pull/594382
      # related: https://github.com/NixOS/nixpkgs/pull/600515
      security.polkit.extraConfig = ''
        polkit.addRule(function (action, subject) {
          if (action.id === "org.gnome.displaymanager.displayfactory.manage-user-displays" &&
            subject.user === "gnome-remote-desktop" &&
            subject.system_unit === "gnome-remote-desktop.service")
            return polkit.Result.YES;
        });
      '';
    }
    {
      environment.systemPackages = with pkgs; [
        gnome-tweaks
        refine
      ];
      services.oo7.enable = true;
      # TODO
      # security.pam.services.gdm-password.oo7.enable = true;
      # security.pam.services.sshd.oo7.enable = true;
    }
    { ## GNOME core-os-services
      i18n.inputMethod.enable = false; # re. super-<period> shortcut and paperwm, TODO fix

      hardware.bluetooth.enable = mkStrongDefault false;
      services.dleyna.enable = mkStrongDefault false; # TODO
      services.power-profiles-daemon.enable = config.powerManagement.enable;
      services.gnome.evolution-data-server.enable = mkStrongDefault cfg.profiles.office.enable;
      services.gnome.gnome-keyring.enable = false;
      services.gnome.gcr-ssh-agent.enable = false;
      services.gnome.gnome-online-accounts.enable = mkStrongDefault cfg.profiles.office.enable;
      services.gnome.localsearch.enable = mkStrongDefault cfg.profiles.base.enable;
      services.gnome.tinysparql.enable = mkStrongDefault cfg.profiles.base.enable;
      services.hardware.bolt.enable = mkStrongDefault false;

      networking.networkmanager.enable = mkStrongDefault false;
    }
    { ## GNOME core-shell
      services.colord.enable = mkStrongDefault cfg.profiles.base.enable;
      services.gnome.gnome-initial-setup.enable = false;
      services.gnome.gnome-user-share.enable = mkStrongDefault false;
      # UPnP media server
      services.gnome.rygel.enable = mkStrongDefault false; # TODO
      services.geoclue2.enable = mkStrongDefault cfg.profiles.base.enable;

      environment.gnome.excludePackages = with pkgs; [
        orca
        gnome-tour
      ] ++ lib.optionals (!config.hardware.bluetooth.enable) [ gnome-bluetooth ]
      ++ lib.optionals (!cfg.profiles.base.enable) [
        gnome-color-manager
        gnome-tecla # keyboard layout viewer # TODO move to extra?
        gnome-user-docs
        gst-thumbnailers
      ];
    }
    { ## GNOME core-apps
      environment.gnome.excludePackages = with pkgs; 
        lib.optionals (!cfg.enableExcludedCoreApps) [
          epiphany # web browser (GNOME Web)
          snapshot # camera app
          gnome-music # jukebox
          decibels # audio player
          showtime # video player
          gnome-maps
          gnome-contacts
          gnome-weather
        ] ++ lib.optionals (!cfg.profiles.base.enable) [
          gnome-text-editor
          gnome-calculator
          gnome-clocks
          gnome-system-monitor
          loupe # image viewer
          papers # document viewer
          seahorse # secrets manager
          sushi # file previewer
        ] ++ lib.optionals (!cfg.profiles.extra.enable) [
          baobab # disk usage analyzer
          gnome-font-viewer
          gnome-logs
          gnome-disk-utility
          yelp # help viewer
        ] ++ lib.optionals (!cfg.profiles.office.enable) [
          gnome-calendar
          gnome-characters # character map
          simple-scan
        ];
    }
    {
      magenta.users.homeManagerConfig = { lib, ... }: {
        programs.gnome-shell.enable = true;
        programs.gnome-shell.extensions = let
          # latest paperwm version with compat for gnome 51 isn't on extensions.gnome.org yet
          # so use this snippet to grab it directly from github.com/paperwm/PaperWM
          # see https://github.com/paperwm/PaperWM/issues/1212
          # source: https://github.com/eljamm/nixos/commit/46acca5c45003eb1eae6703d502e5702d70c071f#diff-25f64dc5b424538c9847dcf6b1b17b2b08f7439cd96a1f3500896a9cade93c08R6-R16
          paperwm = pkgs.gnomeExtensions.paperwm.overrideAttrs (_: rec {
            version = "51.0.0";
            src = pkgs.fetchFromGitHub {
              owner = "paperwm";
              repo = "PaperWM";
              tag = "v${version}";
              hash = "sha256-m01roFOC/iGHWlKer6X/Qn+MWDl6NJ1YG0KPz3IiqH4=";
            };
          });
        in [
          { package = pkgs.gnomeExtensions.dash-to-dock; }
          { package = pkgs.gnomeExtensions.appindicator; }
          { package = pkgs.gnomeExtensions.alphabetical-app-grid; }
          { package = pkgs.gnomeExtensions.just-perfection; }
          { package = paperwm; }
        ];

        dconf.settings = {
          # TODO (if we end up needing it)
          # gsettings set org.gnome.shell always-show-log-out true

          # disable automatic screen blanking
          "org/gnome/desktop/session" = {
            idle-delay = lib.hm.gvariant.mkUint32 0;
          };
          "org/gnome/desktop/interface" = {
            text-scaling-factor = 0.95;
          };
          "org/gnome/shell" = {
            favorite-apps = [
              "org.gnome.Nautilus.desktop"
              "firefox.desktop"
              "code.desktop"
              "org.gnome.Console.desktop"
            ];
          };
          "org/gnome/nautilus/preferences" = {
            default-folder-viewer = "list-view";
          };
          "org/gnome/nautilus/list-view" = {
            use-tree-view = true;
          };
          "org/gnome/shell/extensions/dash-to-dock" = {
            show-trash = false;
            dock-position = "LEFT";
            dock-fixed = true;
          };
          "org/gnome/shell/extensions/just-perfection" = {
            support-notifier-type = 0;
          };
          "org/gnome/shell/extensions/paperwm" = {
            vertical-margin = 10;
            vertical-margin-bottom = 10;
            show-workspace-indicator = false;
          };
        };
        xdg.desktopEntries."htop" = {
          name = "Htop";
          noDisplay = true;
        };
      };
    }
  ];
}