{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  versionCheckHook,
}:

let
  releaseAssets = {
    x86_64-linux = {
      name = "omo-linux-x64-baseline";
      hash = "sha256-qDCc1djUFNcTxyMbQKet8AUn7FtQchyVVNYto6e4v8g=";
    };
    aarch64-linux = {
      name = "omo-linux-arm64";
      hash = "sha256-wBkHH2tC2R/Dt+2a1L0CeOrjjHcYHyUbuz1sd+JDBlE=";
    };
  };
  asset = releaseAssets.${stdenv.hostPlatform.system};
in
stdenv.mkDerivation (finalAttrs: {
  pname = "omo";
  version = "5.1.164";

  src = fetchurl {
    url = "https://github.com/code-yeongyu/oh-my-openagent/releases/download/v${finalAttrs.version}/${asset.name}";
    inherit (asset) hash;
  };

  dontUnpack = true;
  # Bun stores the bundled application inside the executable.
  dontStrip = true;

  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [ stdenv.cc.cc.lib ];

  installPhase = ''
    runHook preInstall
    install -Dm755 "$src" "$out/bin/omo"
    runHook postInstall
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "Oh My OpenAgent, a standalone coding agent";
    homepage = "https://github.com/code-yeongyu/oh-my-openagent";
    license = lib.licenses.sustainableUse;
    mainProgram = "omo";
    platforms = builtins.attrNames releaseAssets;
  };
})
