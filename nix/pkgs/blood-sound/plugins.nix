{
  lib,
  stdenv,
  src,
  unzip,
  autoPatchelfHook,
}:
stdenv.mkDerivation {
  pname = "blood-sound-plugins";
  version = "0.2.0";
  inherit src;

  nativeBuildInputs = [
    autoPatchelfHook
    unzip
  ];
  buildInputs = [ stdenv.cc.cc.lib ];

  unpackPhase = ''
    runHook preUnpack
    unzip -q "$src"
    cd blood-sound-plugins-linux-x86_64
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 BloodSound.clap "$out/lib/clap/BloodSound.clap"
    mkdir -p "$out/lib/vst3" "$out/lib/lv2"
    cp -R BloodSound.vst3 "$out/lib/vst3/"
    cp -R BloodSound.lv2 "$out/lib/lv2/"
    install -Dm644 -t "$out/share/doc/blood-sound-plugins" LICENSE THIRD-PARTY-NOTICES.md PLUGIN-LICENSES.txt
    runHook postInstall
  '';

  meta = {
    description = "Blood Sound instruments and effects for CLAP, VST3, and LV2 hosts";
    homepage = "https://github.com/anomalyco/blood-sound";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
