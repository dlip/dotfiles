{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  cairo,
  ffmpeg_8,
  fontconfig,
  freetype,
  fribidi,
  harfbuzz,
  libexif,
  mesa_glu,
  libglvnd,
  libpng,
  libxcb,
  libxkbcommon,
  vulkan-loader,
  wayland,
  zlib,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "bloodshot";
  version = "0.1.1";

  src = fetchurl {
    url = "https://anoma.ly/release/bloodshot/files/81e318b5fcd81b150e132d4a982801979933cabb27cb2b17d537fe5045decb1f/bloodshot-${finalAttrs.version}-linux-x64.tar.gz";
    hash = "sha256-geMYtfzYGxUOEy1KmCgBl5kzyrsnyysX1Tf+UEXeyx8=";
  };

  # The release archive contains files directly at its root.
  sourceRoot = ".";
  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];
  buildInputs = [
    stdenv.cc.cc.lib
    cairo
    ffmpeg_8
    fontconfig
    freetype
    fribidi
    harfbuzz
    libexif
    mesa_glu
    libpng
    libxcb
    libxkbcommon
    wayland
    zlib
  ];

  runtimeDependencies = [
    (lib.getLib libglvnd)
    (lib.getLib vulkan-loader)
    (lib.getLib wayland)
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 bloodshot "$out/bin/bloodshot"
    install -Dm644 -t "$out/share/doc/bloodshot" LICENSE THIRD-PARTY-NOTICES.md
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram "$out/bin/bloodshot" \
      --prefix PATH : ${lib.makeBinPath [ ffmpeg_8 ]}
  '';

  meta = {
    description = "Code-first film studio written in Blood";
    homepage = "https://github.com/anomalyco/bloodshot";
    license = lib.licenses.mit;
    mainProgram = "bloodshot";
    platforms = [ "x86_64-linux" ];
  };
})
