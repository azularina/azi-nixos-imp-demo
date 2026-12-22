{ config, pkgs, lib, ... }:

let
  weakForce = 60;
in
{
  hardware.bluetooth.enable = false;

  # needs mkforce to disable if networkmanager is (or may be) enabled
  networking.wireless.enable = lib.mkOverride weakForce false;

  networking.networkmanager.enable = lib.mkOverride weakForce false;

  powerManagement.enable = false;
}