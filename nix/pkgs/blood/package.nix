{
  lib,
  stdenv,
  fetchurl,
  clang,
  git,
  makeWrapper,
  patchelf,
}:
let
  platform =
    {
      x86_64-linux = {
        arch = "x86_64";
        hash = "0c5e90877eda2a174500dbe02f37b35b0c5e771a7e60919b3eb42cb517fd7e84";
      };
      aarch64-linux = {
        arch = "arm64";
        hash = "68a0dd09f4386ee8a39c4120857e015fc94afa1830ca98341bb7a0fb294b2249";
      };
    }
    .${stdenv.hostPlatform.system};
in
stdenv.mkDerivation (finalAttrs: {
  pname = "blood";
  version = "0.0.25";

  src = fetchurl {
    url = "https://github.com/anomalyco/blood/releases/download/v${finalAttrs.version}/blood-${finalAttrs.version}-linux-${platform.arch}.tar.gz";
    sha256 = platform.hash;
  };

  nativeBuildInputs = [
    makeWrapper
    patchelf
  ];
  dontUnpack = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/lib/blood" "$out/bin"
    tar -xf "$src" -C "$out/lib/blood"
    patchelf --set-interpreter "$(cat "$NIX_CC/nix-support/dynamic-linker")" "$out/lib/blood/blood"
    makeWrapper "$out/lib/blood/blood" "$out/bin/blood" \
      --set-default BLOOD_TOOLCHAIN local \
      --prefix PATH : ${
        lib.makeBinPath [
          clang
          git
        ]
      }
    runHook postInstall
  '';

  meta = {
    description = "Blood programming language compiler and standard library";
    homepage = "https://github.com/anomalyco/blood";
    license = lib.licenses.mit;
    mainProgram = "blood";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
