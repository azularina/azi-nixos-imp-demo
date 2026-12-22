{ config, pkgs, ... }:

{
  imports =
    [
      ./mod-hw-inctr.nix
      ./common.nix
      ./common-desktop.nix
      ./home-impermanence.nix
      ./users.nix
      ./vscode.nix
      ./firefox.nix
      ./gnome.nix
      ./tailscale.nix
    ];
}