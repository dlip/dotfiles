inputs: final: prev:
let
  inherit (final.stdenv.hostPlatform) system;
  inherit (prev) lib;
  plugins = lib.filterAttrs (name: _: lib.hasPrefix "vimplugin-" name) inputs;
in
lib.filterAttrs (name: _: lib.hasPrefix "repo-" name) inputs
// {
  vimPlugins =
    prev.vimPlugins
    // lib.mapAttrs' (
      key: src:
      let
        name = lib.removePrefix "vimplugin-" key;
      in
      lib.nameValuePair name (
        final.vimUtils.buildVimPlugin {
          inherit name src;
          pname = name;
        }
      )
    ) plugins;
  llmAgents = inputs.llm-agents.packages.${system};
  mokuro-reader = inputs.mokuro-reader.packages.${system}.default;
  luciole = inputs.luciole.packages.${system}.default;
  serena = inputs.serena.packages.${system}.default;
  ebook2audiobook = inputs.ebook2audiobook.packages.${system}.default;
  emoji-menu = final.writeShellScriptBin "emoji-menu" (
    builtins.readFile "${inputs.emoji-menu}/bin/emoji-menu"
  );
  hermes-agent = inputs.hermes-agent.packages.${system}.default.override {
    extraPythonPackages = with final; [ python312Packages.python-telegram-bot ];
  };
  hermes-desktop = inputs.hermes-agent.packages.${system}.desktop;
  power-menu = final.writeShellScriptBin "power-menu" (
    builtins.readFile "${inputs.power-menu}/rofi-power-menu"
  );
  # Stock upstream build: CPU-only and cheap, because GPU decoding is
  # done by whisper-cpp via the asr-sidecar backend rather than by
  # whisrs's own vendored whisper.cpp.
  whisrs = inputs.whisrs.packages.${system}.default;
}
