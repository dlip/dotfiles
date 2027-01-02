{ inputs, ... }:
{
  systems = [
    "x86_64-linux"
    "aarch64-linux"
  ];
  perSystem =
    {
      lib,
      system,
      pkgs,
      ...
    }:
    {
      packages = {
        inherit (pkgs)
          blood
          blood-hex
          fusee-launcher
          gemini-api
          manatan
          nup
          pi-roam
          rom-converto
          romm
          serena
          switch-library-manager
          ;
      }
      // lib.optionalAttrs (system == "x86_64-linux") {
        inherit (pkgs)
          longshot
          nx2android
          blood-sound
          blood-sound-plugins
          bloodshot
          chimahon-desktop
          ;
      };
      _module.args.pkgs = import inputs.nixpkgs {
        inherit system;
        config = {
          allowUnfree = true;
          # Installed by groups.guiExtras on x and metabox.
          permittedInsecurePackages = [ "hakuneko-6.1.7" ];
        };
        overlays = [
          inputs.blood-nix.overlays.default
          inputs.eden.overlays.default
          inputs.storyteller.overlays.default
          inputs.nix-on-droid.overlays.default
          inputs.nixgl.overlay
          (import ../overlays/upstream.nix inputs)
          (import ../overlays/packages.nix inputs)
          (import ../overlays/fixes.nix)
        ];
      };
    };
}
