{
  fetchurl,
  lib,
  stdenvNoCC,
}:

let
  pname = "gemini-api";
  version = "0.7.0";
  releases = {
    x86_64-linux = {
      platform = "Linux_x86_64";
      hash = "sha256-+jKNLgEY9xzw28A7BJV3otfUftSY+snS8UYOvzHgyr0=";
    };
    aarch64-linux = {
      platform = "Linux_arm64";
      hash = "sha256-S0lujEoPiMG6OJ1x2+a8f/QXf+hV15m3loIg/V75iFY=";
    };
  };
  release = releases.${stdenvNoCC.hostPlatform.system};
in
stdenvNoCC.mkDerivation {
  inherit pname version;

  src = fetchurl {
    url = "https://github.com/google-gemini/gemini-api-cli/releases/download/v${version}/gemini-api_${release.platform}.tar.gz";
    inherit (release) hash;
  };

  sourceRoot = ".";

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 gemini-api "$out/bin/gemini-api"
    install -Dm644 LICENSE "$out/share/licenses/${pname}/LICENSE"
    install -Dm644 README.md "$out/share/doc/${pname}/README.md"
    runHook postInstall
  '';

  meta = {
    description = "CLI for the Google Gemini API";
    homepage = "https://github.com/google-gemini/gemini-api-cli";
    license = lib.licenses.asl20;
    mainProgram = "gemini-api";
    platforms = builtins.attrNames releases;
  };
}
