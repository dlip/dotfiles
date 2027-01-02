{ inputs, ... }:
{
  flake.modules.nixos.umbriel =
    { pkgs, ... }:
    let
      inherit (pkgs.stdenv.hostPlatform) system;
      pollen = inputs.pollen.packages.${system};
    in
    {
      programs.umbriel = {
        enable = true;
        package = pollen.umbriel;
        portalPackage = pollen.xdg-desktop-portal-umbriel;
      };

      # Keep standalone Umbriel with Noctalia alongside the Pollen session.
      services.displayManager = {
        noctalia-greeter.enable = true;
        defaultSession = "umbriel";
        sessionPackages = [ pollen.pollen-session ];
      };
      systemd.packages = [ pollen.pollen-session ];
      xdg.portal = {
        configPackages = [ pollen.pollen-session ];
        extraPortals = [
          pkgs.xdg-desktop-portal-gtk
          pollen.pollen-desktop
          pollen.luciole
        ];
      };
      services.xserver.desktopManager.runXdgAutostartIfNone = true;
      services.gvfs.enable = true;
      services.udisks2.enable = true;
      services.tumbler.enable = true;
      i18n.inputMethod.fcitx5.waylandFrontend = true;
      environment.sessionVariables.QS_DISABLE_CRASH_HANDLER = "1";

      environment.systemPackages = [
        inputs.noctalia.packages.${system}.default
        pollen.pollen-session
        pollen.pollen-desktop
        pollen.pollen-settings
        pollen.pollen-greeter
        pollen.pollen-calc
        pollen.luciole
        pkgs.adwaita-icon-theme
        pkgs.libnotify
        pkgs.playerctl
        pkgs.udiskie # Started by umbriel-startup.
        pkgs.wl-clipboard # Used by cpy and pst.
      ];
    };
}
