top@{ self, ... }:
{
  config,
  lib,
  pkgs,
  ...
}:
{

  programs.remote-touchpad.enable = true;

  imports = [
    ./hardware-configuration.nix
    self.modules.nixos.common
    self.modules.nixos.desktop
    self.modules.nixos.audio
    self.modules.nixos.japanese
    self.modules.nixos.printing
    self.modules.nixos.virtual-camera
    self.modules.nixos.usb-tools
    self.modules.nixos.laptop
    self.modules.nixos.docker
    self.modules.nixos.remote-touchpad
    self.modules.nixos.xfce
  ];

  environment.systemPackages =
    with pkgs;
    groups.gui
    ++ [

    ];

  networking.wireless.enable = true;
  users.users.dane = {
    isNormalUser = true;
    initialPassword = "password";
    extraGroups = [ "wheel" ];
  };

  services.openssh.enable = true;

  system.stateVersion = "25.05";
}
