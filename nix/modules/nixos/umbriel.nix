{ inputs, ... }:
{
  flake.modules.nixos.umbriel =
    { pkgs, ... }:
    {
      imports = [ inputs.umbriel.nixosModules.default ];

      programs.umbriel.enable = true;
      services.displayManager.noctalia-greeter.enable = true;
      services.xserver.desktopManager.runXdgAutostartIfNone = true;
      services.gvfs.enable = true;
      services.tumbler.enable = true;
      i18n.inputMethod.fcitx5.waylandFrontend = true;
      environment.sessionVariables.QS_DISABLE_CRASH_HANDLER = "1";

      environment.systemPackages = with pkgs; [
        inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default
        adwaita-icon-theme
        libnotify
        luciole
        playerctl
        udiskie # Started by umbriel-startup.
        wl-clipboard # Used by cpy and pst.
      ];

      nix.settings = {
        extra-substituters = [ "https://umbriel.cachix.org" ];
        extra-trusted-public-keys = [
          "umbriel.cachix.org-1:JfNq/2yg2S6D6z4Z2dVSZrZlDPQTKtexB6GAVLD98nw="
        ];
      };
    };
}
