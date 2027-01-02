{ self, ... }:
{
  perSystem =
    {
      config,
      lib,
      pkgs,
      system,
      ...
    }:
    let
      native =
        prefix: outputs:
        lib.mapAttrs' (name: lib.nameValuePair "${prefix}-${name}") (
          lib.filterAttrs (_: drv: drv.system == system) outputs
        );
    in
    {
      checks =
        native "nixos" (lib.mapAttrs (_: host: host.config.system.build.toplevel) self.nixosConfigurations)
        // native "home" (lib.mapAttrs (_: home: home.activationPackage) self.homeConfigurations)
        // lib.mapAttrs' (name: lib.nameValuePair "package-${name}") config.packages
        // lib.optionalAttrs (system == "x86_64-linux") {
          monitoring-loopback = import ../tests/monitoring.nix {
            inherit pkgs;
            inherit (self.modules.nixos) monitoring;
          };
        };
    };
}
