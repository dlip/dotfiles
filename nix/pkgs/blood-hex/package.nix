{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  makeWrapper,
  alsa-lib,
  curl,
  dbus,
  fontconfig,
  freetype,
  harfbuzz,
  libpulseaudio,
  libx11,
  libxcb,
  libxkbcommon,
  libxtst,
  vulkan-loader,
  wayland,
  wl-clipboard,
  wtype,
  xdg-utils,
}:
let
  release = {
    x86_64-linux = {
      arch = "x64";
      id = "296795a927cfbf5adfd248c2a4bc7ebc7365ad45ea9a989dd4c4b38753e44593";
      hash = "sha256-KWeVqSfPv1rf0kjCpLx+vHNlrUXqmpid1MSzh1PkRZM=";
    };
    aarch64-linux = {
      arch = "arm64";
      id = "a481d40e7f33ad3ab71bc38d4b2526f675c43e824d55540b459fada9ad3ec6b1";
      hash = "sha256-pIHUDn8zrTq3G8ONSyUm9nXEPoJNVVQLRZ+tqa0+xrE=";
    };
  }.${stdenv.hostPlatform.system};
in
stdenv.mkDerivation {
  pname = "blood-hex";
  version = "4.0.0-beta.6";

  src = fetchurl {
    url = "https://anoma.ly/release/hex/files/${release.id}/Hex-linux-${release.arch}.deb";
    inherit (release) hash;
  };

  nativeBuildInputs = [
    autoPatchelfHook
    dpkg
    makeWrapper
  ];

  buildInputs = [
    stdenv.cc.cc.lib
    fontconfig
    freetype
    harfbuzz
    libxcb
    libxkbcommon
    wayland
  ];

  unpackPhase = ''
    runHook preUnpack
    dpkg-deb -x "$src" .
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out"
    cp -r opt/blood-hex/. "$out/"
    cp -r usr/share/{applications,icons} "$out/share/"
    substituteInPlace "$out/share/applications/blood-hex.desktop" \
      --replace-fail /usr/bin/blood-hex "$out/bin/blood-hex"
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram "$out/bin/blood-hex" \
      --prefix PATH : ${lib.makeBinPath [ curl wl-clipboard wtype xdg-utils ]} \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ alsa-lib dbus libpulseaudio libx11 libxtst vulkan-loader ]}
  '';

  meta = {
    description = "Local voice dictation and transcription written in Blood";
    homepage = "https://anoma.ly/hex/blood/";
    license = lib.licenses.mit;
    mainProgram = "blood-hex";
    platforms = [ "x86_64-linux" "aarch64-linux" ];
  };
}
