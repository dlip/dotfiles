{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  ripgrep,
  alsa-lib,
  libpulseaudio,
  libxcb,
  wayland,
}:

let
  artifact =
    {
      x86_64-linux = {
        arch = "x64";
        hash = "sha256-Zsk5UFovAxJK++RyUBvkGasSxBRYVjrgmTLIvGqlBy4=";
      };
      aarch64-linux = {
        arch = "arm64";
        hash = "sha256-UDuWc+8tOP8KySUziLnrUaI519Ea8vyDiNmHLgpnu6I=";
      };
    }
    .${stdenv.hostPlatform.system};
in
stdenv.mkDerivation (finalAttrs: {
  pname = "opencode";
  version = "2.6.6";

  # Unlike the nixpkgs headless build, the upstream CLI embeds the web UI.
  src = fetchurl {
    url = "https://opencode.ai/files/bin/${finalAttrs.version}/opencode-linux-${artifact.arch}.tar.gz";
    inherit (artifact) hash;
  };
  sourceRoot = ".";
  dontBuild = true;
  dontStrip = true;

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];
  buildInputs = [ stdenv.cc.cc.lib ];

  installPhase = ''
    runHook preInstall
    install -Dm755 opencode "$out/bin/opencode"
    wrapProgram "$out/bin/opencode" \
      --set OPENCODE_DISABLE_AUTOUPDATE true \
      --suffix PATH : ${lib.makeBinPath [ ripgrep ]} \
      --prefix LD_LIBRARY_PATH : ${
        lib.makeLibraryPath [
          stdenv.cc.cc.lib
          alsa-lib
          libpulseaudio
          libxcb
          wayland
        ]
      }
    runHook postInstall
  '';

  meta = {
    description = "OpenCode CLI and web server";
    homepage = "https://opencode.ai/";
    license = lib.licenses.mit;
    mainProgram = "opencode";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
