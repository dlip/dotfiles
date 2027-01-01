{ inputs, ... }:
{
  systems = [
    "x86_64-linux"
    "aarch64-linux"
  ];
  perSystem =
    { lib, system, pkgs, ... }:
    {
      packages = {
        blood = pkgs.blood;
        blood-hex = pkgs.blood-hex;
        fusee-launcher = pkgs.fusee-launcher;
        gemini-api = pkgs.gemini-api;
        longshot = pkgs.longshot;
        manatan = pkgs.manatan;
        nx2android = pkgs.nx2android;
        nup = pkgs.nup;
        omo = pkgs.omo;
        pi-roam = pkgs.pi-roam;
        rom-converto = pkgs.rom-converto;
        romm = pkgs.romm;
        serena = pkgs.serena;
        switch-library-manager = pkgs.switch-library-manager;
      } // lib.optionalAttrs (system == "x86_64-linux") {
        blood-sound = pkgs.blood-sound;
        blood-sound-plugins = pkgs.blood-sound-plugins;
        bloodshot = pkgs.bloodshot;
        chimahon-desktop = pkgs.chimahon-desktop;
      };
      _module.args.pkgs = import inputs.nixpkgs {
        inherit system;
        config = {
          allowUnfree = true;
          permittedInsecurePackages = [
            # opentabletdriver
            "dotnet-runtime-6.0.36"
            "dotnet-sdk-wrapped-6.0.428"
            "dotnet-sdk-6.0.428"
            "libsoup-2.74.3"
            "ventoy-1.1.12"
            "pnpm-9.15.9"
            "hakuneko-6.1.7"
          ];
        };
        overlays = [
          inputs.blood-nix.overlays.default
          inputs.eden.overlays.default
          inputs.storyteller.overlays.default
          inputs.nix-on-droid.overlays.default
          inputs.nixgl.overlay
          # helix.overlays.default
          # poetry2nix.overlay
          # packages
          (
            final: prev:
            let
              # LiteLLM 1.97.0 has two regressions relevant here: it imports
              # get_flat_dependant from FastAPI and its chatgpt/* bridge breaks
              # non-streaming chat completions. Keep the known-good 1.89.5
              # release and its FastAPI stack on 0.140.1.
              fastapiOlder = final.python314Packages.fastapi.overrideAttrs (_: {
                version = "0.140.1";
                src = final.fetchPypi {
                  pname = "fastapi";
                  version = "0.140.1";
                  hash = "sha256-jBD3XPF8RvnSfFEqb5vMNkP/7yApqayVb4v4Ie9Hzuo=";
                };
              });
              fastapiSsoOlder = final.python314Packages.fastapi-sso.overridePythonAttrs (old: {
                dependencies = map (
                  dep: if (dep.pname or null) == "fastapi" then fastapiOlder else dep
                ) old.dependencies;
              });
              # litellmOlder = prev.litellm.overridePythonAttrs (old: {
              #   version = "1.89.5";
              #   src = final.fetchFromGitHub {
              #     owner = "BerriAI";
              #     repo = "litellm";
              #     tag = "v1.89.5";
              #     hash = "sha256-qRoRxoSvJh+0KD74JRzhA3YsAQa6X8qiyPvPfUuBdhY=";
              #   };
              #   cargoRoot = null;
              #   cargoDeps = null;
              #   nativeBuildInputs =
              #     builtins.filter (
              #       input:
              #       !builtins.elem (input.pname or "") [
              #         "cargo-setup-hook.sh"
              #         "maturin-build-hook.sh"
              #       ]
              #     ) old.nativeBuildInputs
              #     ++ [ final.python314Packages.uv-build ];
              #   postPatch = ''
              #     substituteInPlace pyproject.toml \
              #       --replace-fail "uv_build==0.11.8" "uv_build==${final.python314Packages.uv-build.version}"
              #   '';
              # });
            in
            {
              tagainijisho = prev.tagainijisho.overrideAttrs (old: {
                patches = old.patches ++ [ ../pkgs/tagainijisho/sqlite-bind-result.patch ];
              });

              llmAgents = inputs.llm-agents.packages.${system};
              mokuro-reader = inputs.mokuro-reader.packages.${final.stdenv.hostPlatform.system}.default;
              luciole = inputs.luciole.packages.${final.stdenv.hostPlatform.system}.default;
              blood-hex = final.callPackage ../pkgs/blood-hex/package.nix {
                src = inputs.blood-hex-src;
                blood = final.bloodReleases."0.0.30";
                transcribeSrc = inputs.blood-hex-transcribe;
              };
              blood-sound = final.callPackage ../pkgs/blood-sound/package.nix {
                src = inputs.blood-sound;
                compiler = final.bloodReleases."0.0.29";
              };
              blood-sound-plugins = final.callPackage ../pkgs/blood-sound/plugins.nix {
                src = inputs.blood-sound-plugins;
              };
              bloodshot = final.callPackage ../pkgs/bloodshot/package.nix { };
              chimahon-desktop = final.callPackage ../pkgs/chimahon-desktop/package.nix {
                src = inputs.chimahon-desktop;
              };
              longshot = final.callPackage ../pkgs/longshot/package.nix {
                src = inputs.longshot;
                inherit (final.llvmPackages_23) clang lld llvm;
              };
              manatan = final.callPackage ../pkgs/manatan/package.nix {
                src = inputs.manatan;
              };
              nx2android = final.callPackage ../pkgs/nx2android/package.nix {
                src = inputs.nx2android;
              };
              nup = final.callPackage ../pkgs/nup/package.nix {
                src = inputs.nup;
              };
              serena = inputs.serena.packages.${system}.default;
              omo = final.callPackage ../pkgs/omo/package.nix { };
              pi-roam = final.callPackage ../pkgs/pi-roam/package.nix {
                src = inputs.pi-roam;
              };
              plex-desktop = final.callPackage ../pkgs/plex-desktop/package.nix {
                inherit (prev) plex-desktop;
              };
              plexamp = final.callPackage ../pkgs/plexamp/package.nix { };
              rom-converto = final.callPackage ../pkgs/rom-converto/package.nix { };
              romm = final.callPackage ../pkgs/romm/package.nix { romm = prev.romm; };
              rommix = final.callPackage ../pkgs/rommix/package.nix { };
              switch-library-manager = final.callPackage ../pkgs/switch-library-manager/package.nix {
                src = inputs.switch-library-manager;
              };
              # bottles = (prev.bottles.override { removeWarningPopup = true; });
              eden = prev.eden.overrideAttrs (old: {
                postPatch = (old.postPatch or "") + ''
                  substituteInPlace src/core/memory/cheat_engine.h \
                    --replace-fail $'    DmntCheatVm vm;\n    CheatProcessMetadata metadata;' \
                      $'    CheatProcessMetadata metadata{};\n    DmntCheatVm vm;'
                '';
              });

              # litellm = litellmOlder.overridePythonAttrs (old: {
              #   dependencies = map (
              #     dep:
              #     if (dep.pname or null) == "fastapi" then
              #       fastapiOlder
              #     else if (dep.pname or null) == "fastapi-sso" then
              #       fastapiSsoOlder
              #     else
              #       dep
              #   ) old.dependencies;
              # });
              #
              # codex = prev.codex.overrideAttrs (
              #   finalAttrs: _: {
              #     version = "0.177.1";
              #     buildCommit = "68bee04c62461278e97c4b88a9b04770aaa8539b";
              #     src = final.fetchFromGitHub {
              #       owner = "openai";
              #       repo = "codex";
              #       rev = finalAttrs.buildCommit;
              #       hash = "sha256-n6pZ7ZZAmWEpQPSavk2SpHnJ85xKPnItNott/hgXn3A=";
              #     };
              #     cargoHash = "sha256-VhI0Y14sF+WoMW8TF6tJe1/Km1qcJ0P582tU1Z3zsqs=";
              #   }
              # );

              ebook2audiobook = inputs.ebook2audiobook.packages.${pkgs.stdenv.hostPlatform.system}.default;
              emoji-menu = final.writeShellScriptBin "emoji-menu" (
                builtins.readFile "${inputs.emoji-menu}/bin/emoji-menu"
              );

              fusee-launcher = final.callPackage ../pkgs/fusee-launcher/package.nix {
                src = inputs.fusee-launcher;
              };
              gemini-api = final.callPackage ../pkgs/gemini-api/package.nix { };
              groups = final.callPackage ../pkgs/groups.nix { };
              # hyprland = hyprland.packages.${final.stdenv.hostPlatform.system}.hyprland;
              # hyprcursor-catppuccin = hyprcursor-catppuccin.packages.${final.stdenv.hostPlatform.system}.hyprcursor-catppuccin;
              hermes-agent = inputs.hermes-agent.packages.${final.stdenv.hostPlatform.system}.default.override {
                extraPythonPackages = with final; [ python312Packages.python-telegram-bot ];
              };
              hermes-desktop = inputs.hermes-agent.packages.${final.stdenv.hostPlatform.system}.desktop;
              power-menu = final.writeShellScriptBin "power-menu" (
                builtins.readFile "${inputs.power-menu}/rofi-power-menu"
              );
              nnn = prev.nnn.overrideAttrs (oldAttrs: {
                makeFlags = oldAttrs.makeFlags ++ [ "O_NERD=1" ];
              });

              retroarchWithCores = (
                final.retroarch.withCores (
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
                )
              );
              rofimoji = prev.rofimoji.overrideAttrs (oldAttrs: {
                rofi = final.rofi;
              });
              # helix = helix.packages.${final.stdenv.hostPlatform.system}.default;

              skyscraper = final.callPackage ../pkgs/skyscraper { };
              # Stock upstream build: CPU-only and cheap, because GPU decoding is
              # done by whisper-cpp via the asr-sidecar backend rather than by
              # whisrs's own vendored whisper.cpp.
              whisrs = inputs.whisrs.packages.${final.stdenv.hostPlatform.system}.default;
              whisper-ggml-model = final.callPackage ../pkgs/whisper-ggml-model { };
              # inherit (final.callPackages "${openvpn-aws}/derivations/openvpn.nix" { }) openvpn_aws;
              # freecad fix https://github.com/NixOS/nixpkgs/issues/429237
              # coin3d = prev.coin3d.overrideAttrs {
              #   src = final.fetchFromGitHub {
              #     owner = "coin3d";
              #     repo = "coin";
              #     rev = "v4.0.3";
              #     hash = "sha256-dUFmcUOdNc3ZFtr+Hnh3Q3OY/JA/WxmiRJiU2RFSSus=";
              #   };
              # };
            }
          )
          # Repos with no build step
          (final: prev: prev.lib.filterAttrs (k: v: prev.lib.hasPrefix "repo" k) inputs)
          # vim plugins
          (final: prev: {
            vimPlugins =
              prev.vimPlugins
              // builtins.listToAttrs (
                map (
                  input:
                  let
                    name = final.lib.removePrefix "vimplugin-" input;
                  in
                  {
                    inherit name;
                    value = final.vimUtils.buildVimPlugin {
                      inherit name;
                      pname = name;
                      src = builtins.getAttr input inputs;
                    };
                  }
                ) (builtins.attrNames (final.lib.filterAttrs (k: v: final.lib.hasPrefix "vimplugin" k) inputs))
              );
          })
        ];
      };
    };
}
