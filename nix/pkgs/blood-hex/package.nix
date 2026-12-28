{
  lib,
  stdenv,
  src,
  bloodPackages,
  transcribeSrc,
  fetchurl,
  bash,
  clang,
  cmake,
  ninja,
  pkg-config,
  patchelf,
  unzip,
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
  toolchain =
    {
      x86_64-linux = {
        compilerArch = "x86_64";
        wgpuArch = "x86_64";
        compilerHash = "0c5e90877eda2a174500dbe02f37b35b0c5e771a7e60919b3eb42cb517fd7e84";
        wgpuHash = "95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a";
      };
      aarch64-linux = {
        compilerArch = "arm64";
        wgpuArch = "aarch64";
        compilerHash = "68a0dd09f4386ee8a39c4120857e015fc94afa1830ca98341bb7a0fb294b2249";
        wgpuHash = "015fcdf1dbae82e614a783cc38017e5399ae0927a889fe9b69c9b664bc61b47a";
      };
    }
    .${stdenv.hostPlatform.system};
  compilerVersion = "0.0.25";
  wgpuVersion = "v29.0.1.1";
  compiler = fetchurl {
    url = "https://github.com/anomalyco/blood/releases/download/v${compilerVersion}/blood-${compilerVersion}-linux-${toolchain.compilerArch}.tar.gz";
    sha256 = toolchain.compilerHash;
  };
  wgpu = fetchurl {
    url = "https://github.com/gfx-rs/wgpu-native/releases/download/${wgpuVersion}/wgpu-linux-${toolchain.wgpuArch}-release.zip";
    sha256 = toolchain.wgpuHash;
  };
  transcribe = stdenv.mkDerivation {
    pname = "blood-hex-transcribe";
    version = transcribeSrc.shortRev;
    inherit src;
    nativeBuildInputs = [
      cmake
      ninja
    ];
    dontUseCmakeConfigure = true;
    buildPhase = ''
      runHook preBuild
      export CMAKE_GENERATOR=Ninja
      bash scripts/build-transcribe.sh linux-${toolchain.compilerArch} \
        --src ${transcribeSrc} --ref ${transcribeSrc.rev} --jobs "$NIX_BUILD_CORES" --install
      runHook postBuild
    '';
    installPhase = ''
      runHook preInstall
      cp -r libs/hex_host/vendor/transcribe "$out"
      runHook postInstall
    '';
    # The Hex build verifies the original archive against the generated stamp.
    dontStrip = true;
  };
in
stdenv.mkDerivation {
  pname = "blood-hex";
  version = "4.0.0-beta.6-unstable-${src.shortRev}";
  inherit src;

  nativeBuildInputs = [
    clang
    pkg-config
    patchelf
    unzip
    autoPatchelfHook
    makeWrapper
  ];
  buildInputs = [
    stdenv.cc.cc.lib
    fontconfig
    freetype
    harfbuzz
    libxcb
    libxkbcommon
    vulkan-loader
    wayland
  ];

  dontUseCmakeConfigure = true;

  postPatch = ''
    patchShebangs scripts
    substituteInPlace scripts/lib.sh --replace-fail '#!/bin/sh' '#!${bash}/bin/bash'
    substituteInPlace scripts/bootstrap.sh --replace-fail 'cp -RL' 'cp -RL --no-preserve=mode'
    substituteInPlace scripts/build.sh \
      --replace-fail 'unset BLOOD_CC' 'export BLOOD_CC=${clang}/bin/clang'
    substituteInPlace src/live/settings.blood \
      --replace-fail 'cli_hotkey: Option<HotkeyBinding>) -> HotkeyBinding needs { std.sys.Fs }' \
      'cli_hotkey: Option<HotkeyBinding>) -> HotkeyBinding needs { std.sys.Fs, std.sys.Env }' \
      --replace-fail '.None => HotkeyBinding.default()' \
      '.None => HotkeyBinding.from_preset(env_or("BLOOD_HEX_DEFAULT_HOTKEY", "")) ?? HotkeyBinding.default()'
    substituteInPlace src/cli_cmd.blood \
      --replace-fail 'option-auto (default)' 'custom:ctrl+opt+cmd (Nix default) | option-auto'
  '';

  buildPhase = ''
    runHook preBuild
    export HOME="$TMPDIR/home"
    export BLOOD_CACHE_DIR="$TMPDIR/blood-cache"
    export BLOOD_TOOLCHAIN=local
    export NIX_CFLAGS_COMPILE="$NIX_CFLAGS_COMPILE $(pkg-config --cflags fontconfig freetype2 harfbuzz)"
    mkdir -p "$HOME" "$BLOOD_CACHE_DIR" .toolchain/compiler
    tar -xf ${compiler} -C .toolchain/compiler
    patchelf --set-interpreter "$(cat "$NIX_CC/nix-support/dynamic-linker")" .toolchain/compiler/blood
    unzip -q ${wgpu} -d .toolchain/wgpu-native-${wgpuVersion}

    export BLOOD_HEX_COMPILER="$PWD/.toolchain/compiler/blood"
    export BLOOD_HEX_BLOOD="$BLOOD_HEX_COMPILER"
    export BLOOD_PKG_SRC="${bloodPackages}/pkg"
    export BLOOD_PKG_REF="${bloodPackages.rev}"
    mkdir -p libs/hex_host/vendor
    cp -r ${transcribe} libs/hex_host/vendor/transcribe
    bash scripts/bootstrap.sh
    bash scripts/build.sh --release --fast
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    PREFIX="$out" bash scripts/install.sh
    install -Dm644 resources/icons/ruby.png "$out/share/icons/hicolor/512x512/apps/blood-hex.png"
    mkdir -p "$out/share/applications"
    cat > "$out/share/applications/blood-hex.desktop" <<DESKTOP
    [Desktop Entry]
    Type=Application
    Name=Blood Hex
    Comment=Local voice dictation and transcription
    Exec=$out/bin/blood-hex
    Icon=blood-hex
    Terminal=false
    Categories=Utility;Accessibility;
    StartupNotify=true
    StartupWMClass=blood-hex
    X-KDE-Wayland-Interfaces=org_kde_plasma_window_management
    DESKTOP
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram "$out/bin/blood-hex" \
      --set-default BLOOD_HEX_DEFAULT_HOTKEY custom:ctrl+opt+cmd \
      --prefix PATH : ${
        lib.makeBinPath [
          curl
          wl-clipboard
          wtype
          xdg-utils
        ]
      } \
      --prefix LD_LIBRARY_PATH : ${
        lib.makeLibraryPath [
          alsa-lib
          dbus
          libpulseaudio
          libx11
          libxtst
          vulkan-loader
        ]
      }
  '';

  meta = {
    description = "Local voice dictation and transcription written in Blood";
    homepage = "https://anoma.ly/hex/blood/";
    license = lib.licenses.mit;
    mainProgram = "blood-hex";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
}
