{
  flake.modules.nixos.remote-touchpad =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      options.programs.remote-touchpad.enable = lib.mkEnableOption "Remote Touchpad and its inbound TCP port";
      config = lib.mkIf config.programs.remote-touchpad.enable {
        environment.systemPackages = [ pkgs.remote-touchpad ];
        networking.firewall.allowedTCPPorts = [ 33455 ];
      };
    };
}
