inputs: final: prev:
let
  inherit (prev) lib;
  root = ../pkgs;
  packages = lib.filterAttrs (
    name: type: type == "directory" && builtins.pathExists (root + "/${name}/package.nix")
  ) (builtins.readDir root);
  overrides = {
    blood-hex = {
      src = inputs.blood-hex-src;
      blood = final.bloodReleases."0.0.30";
      transcribeSrc = inputs.blood-hex-transcribe;
    };
    blood-sound.compiler = final.bloodReleases."0.0.29";
    longshot = { inherit (final.llvmPackages_23) clang lld llvm; };
    plex-desktop = { inherit (prev) plex-desktop; };
    romm = { inherit (prev) romm; };
  };
  # Source-only inputs normally share the package's directory name.
  load =
    name: _:
    let
      file = root + "/${name}/package.nix";
      args = builtins.functionArgs (import file);
      source = lib.optionalAttrs (args ? src && inputs ? ${name}) { src = inputs.${name}; };
    in
    final.callPackage file (source // (overrides.${name} or { }));
in
lib.mapAttrs load packages
// {
  blood-sound-plugins = final.callPackage ../pkgs/blood-sound/plugins.nix {
    src = inputs.blood-sound-plugins;
  };
  groups = final.callPackage ../pkgs/groups.nix { };
  retroarchWithCores = final.retroarch.withCores (
    cores: with cores; [
      dosbox-pure
      fbneo
      freeintv
      gambatte
      genesis-plus-gx
      mame
      melonds
      mesen
      mgba
      mupen64plus
      picodrive
      ppsspp
      snes9x
      stella
      swanstation
    ]
  );
  skyscraper = final.callPackage ../pkgs/skyscraper { };
  whisper-ggml-model = final.callPackage ../pkgs/whisper-ggml-model { };
}
