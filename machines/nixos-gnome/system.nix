{
  system ? builtins.currentSystem,
  specialArgs ? { },
}:

let
  inputs = import ../../nix/tamal { inherit system; };
  myMachineConfigDir = "/shared/work/magenta/machines/nixos-gnome";
in
import "${inputs.nixpkgs}/nixos" {
  inherit system;

  configuration = {
    imports = [
      (import "${inputs.home-manager}/nixos")
      (import "${inputs.impermanence}/nixos.nix")
      (import "${inputs.nixtamal}/nix/module/nixos.nix")
      ./configuration.nix
    ];
    nixpkgs.overlays = [
      (import "${inputs.nixtamal}/nix/overlay")
    ];
    nix.channel.enable = false;
    # To get a nice nixos-rebuild experience from anywhere
    # https://discourse.nixos.org/t/curious-about-system-nix/77977/9
    nix.nixPath = [
      "nixos-config=${myMachineConfigDir}/configuration.nix"
      # "nixos-config=${./configuration.nix}"
      "nixos-system=${myMachineConfigDir}/system.nix"
      # "nixos-system=${./system.nix}"
      "nixpkgs=/run/current-system/nixpkgs"
    ];
    system.systemBuilderCommands = ''ln -s "${inputs.nixpkgs}" "$out/nixpkgs"'';
   };
}