{
  lib,
  stdenv,
  src,
  autoPatchelfHook,
  wrapGAppsHook3,
  alsa-lib,
  fontconfig,
  glib,
  gtk3,
  libglvnd,
  libpulseaudio,
  libsoup_3,
  libx11,
  libxext,
  libxfixes,
  libxi,
  libxrandr,
  libxrender,
  libxtst,
  webkitgtk_4_1,
  zlib,
}:
stdenv.mkDerivation {
  pname = "chimahon-desktop";
  version = "2.6.1";
  inherit src;

  nativeBuildInputs = [
    autoPatchelfHook
    wrapGAppsHook3
  ];
  buildInputs = [
    stdenv.cc.cc.lib
    alsa-lib
    glib
    gtk3
    libglvnd
    libpulseaudio
    libsoup_3
    libx11
    libxext
    libxfixes
    libxi
    libxrandr
    libxrender
    libxtst
    webkitgtk_4_1
    zlib
  ];

  installPhase = ''
    runHook preInstall

    dest="$out/lib/chimahon-desktop"
    mkdir -p "$dest" "$out/bin"
    cp -r Chimahon app jre lib native res "$dest/"
    ln -s libmpv.so "$dest/native/libmpv.so.2"
    ln -s "$dest/Chimahon" "$out/bin/chimahon-desktop"

    install -Dm644 chimahon.png "$out/share/icons/hicolor/256x256/apps/chimahon.png"
    mkdir -p "$out/share/applications"
    sed -e 's/^Exec=.*/Exec=chimahon-desktop/' \
        -e 's/^Categories=.*/Categories=AudioVideo;/' \
        Chimahon.desktop > "$out/share/applications/chimahon-desktop.desktop"

    runHook postInstall
  '';

  # Skiko extracts its native library from a JAR at runtime.
  preFixup = ''
    gappsWrapperArgs+=(--prefix LD_LIBRARY_PATH : ${
      lib.makeLibraryPath [
        stdenv.cc.cc.lib
        fontconfig
        libglvnd
        libx11
      ]
    })
  '';

  meta = {
    description = "Desktop reader for manga and novels with anime playback";
    homepage = "https://github.com/Chimahon/chimahon";
    license = lib.licenses.gpl3Only;
    mainProgram = "chimahon-desktop";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = with lib.sourceTypes; [
      binaryBytecode
      binaryNativeCode
    ];
  };
}
