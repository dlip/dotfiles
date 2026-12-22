{
  lib,
  stdenv,
  rustPlatform,
  src,
  clang,
  cmake,
  git,
  glslang,
  lld,
  llvm,
  nasm,
  ninja,
  pkg-config,
  python3,
  ffmpeg,
  SDL2,
  sdl3,
  vulkan-loader,
  vulkan-headers,
  spirv-headers,
  vulkan-memory-allocator,
  wayland,
  libxkbcommon,
  libx11,
  libxcursor,
  libxi,
  libxrandr,
  fontconfig,
  makeWrapper,
  makeDesktopItem,
  copyDesktopItems,
}:
let
  target = stdenv.hostPlatform.rust.rustcTarget;
in
rustPlatform.buildRustPackage {
  pname = "longshot";
  version = "0-unstable-${builtins.substring 0 8 src.lastModifiedDate}";
  inherit src;

  cargoHash = "sha256-56GTza7aMh9kgdF9Cxa72/lEld4IYHPnXl36MTUE8wg=";
  cargoBuildFlags = [
    "-p"
    "longshot-builder"
  ];
  cargoTestFlags = [
    "-p"
    "longshot-builder"
  ];
  nativeBuildInputs = [
    cmake
    git
    makeWrapper
    copyDesktopItems
    nasm
    ninja
    python3
  ];
  nativeCheckInputs = [ clang ];
  dontUseCmakeConfigure = true;
  dontUseNinjaBuild = true;
  dontUseNinjaInstall = true;
  dontUseNinjaCheck = true;
  env.LONGSHOT_GLSLANG = lib.getExe' glslang "glslang";

  postPatch = ''
    # A concurrent fork can retain the descriptor until exec. Only wait after dropping the lock.
    substituteInPlace builder/crates/longshot-builder/src/main.rs \
      --replace-fail 'assert!(build_base::lock::SaveLock::take(&pack).unwrap().is_some());' \
        'assert!(build_base::lock::SaveLock::take_within(&pack, std::time::Duration::from_secs(1)).unwrap().is_some());'
    # SDL2 inherits the store's read-only mode, so replace it instead of overwriting it.
    substituteInPlace builder/crates/build-compile/src/lib.rs \
      --replace-fail 'std::fs::copy(sdl, l.out.join("libSDL2-2.0.so.0")).at(sdl)?;' \
        'let tmp = l.out.join("libSDL2-2.0.so.0.tmp");
         std::fs::copy(sdl, &tmp).at(sdl)?;
         std::fs::rename(&tmp, l.out.join("libSDL2-2.0.so.0")).at(&tmp)?;'
    substituteInPlace builder/crates/build-driver/src/sources.rs \
      --replace-fail 'CARRIED_TREE.get().map(PathBuf::as_path)' \
        'CARRIED_TREE.get().map(PathBuf::as_path).or(Some(Path::new("${placeholder "out"}/share/longshot")))'
    substituteInPlace builder/crates/build-compile/src/packages.rs \
      --replace-fail '(Some(c), Some(l)) => Ok((c, l)),' \
        '(Some(c), Some(mut l)) => { l.push("-Wl,-rpath,${lib.getLib ffmpeg}/lib".into()); Ok((c, l)) },'
    substituteInPlace host/posix/win32_posix.c \
      --replace-fail 'snprintf(base, sizeof path - (size_t)(base - path), "%s", mapped);' 'snprintf(path, sizeof path, "%s", mapped);' \
      --replace-fail '"libSDL3.so.0"' '"${lib.getLib sdl3}/lib/libSDL3.so.0"' \
      --replace-fail '"libSDL2-2.0.so.0"' '"${lib.getLib SDL2}/lib/libSDL2-2.0.so.0"' \
      --replace-fail '"libvulkan.so.1"' '"${lib.getLib vulkan-loader}/lib/libvulkan.so.1"'
  '';

  postBuild = ''
    cargo build --frozen --target ${target} --profile game -p longshot-rs -j "$NIX_BUILD_CORES"
  '';

  installPhase = ''
    runHook preInstall
    tools=$out/share/longshot
    prebuilt=$tools/longshot-rs/prebuilt/linux-x64
    mkdir -p "$tools" "$out/bin"
    cp -r Cargo.toml Cargo.lock assets builder game gpu host longshot-rs third_party tools.lock "$tools/"
    mkdir -p "$tools/gen"
    cp -r gen/shaders "$tools/gen/"
    mkdir -p "$prebuilt"
    install -m644 target/${target}/game/liblongshot_rs.a "$prebuilt/"
    install -m755 target/${target}/release/longshot-builder "$out/bin/"
    wrapProgram "$out/bin/longshot-builder" \
      --prefix PATH : ${
        lib.makeBinPath [
          clang
          lld
          llvm
          pkg-config
        ]
      } \
      --prefix PKG_CONFIG_PATH : ${lib.makeSearchPath "lib/pkgconfig" [ (lib.getDev ffmpeg) ]} \
      --prefix LD_LIBRARY_PATH : ${
        lib.makeLibraryPath [
          wayland
          libxkbcommon
          libx11
          libxcursor
          libxi
          libxrandr
          fontconfig
          vulkan-loader
        ]
      } \
      --set-default LONGSHOT_ROOT "$tools" \
      --set LONGSHOT_NO_SELF_UPDATE 1 \
      --set LONGSHOT_VULKAN_HEADERS ${vulkan-headers} \
      --set LONGSHOT_SPIRV_HEADERS ${spirv-headers} \
      --set LONGSHOT_VMA_HEADERS ${vulkan-memory-allocator} \
      --set LONGSHOT_SDL2 ${lib.getLib SDL2}/lib/libSDL2-2.0.so.0

    cat > "$out/bin/longshot" <<'SCRIPT'
    #!${stdenv.shell}
    export LONGSHOT_BUILDS_DIR="$HOME/Games/Longshot/builds"
    export LONGSHOT_PROFILE_DIR="$HOME/Games/Longshot/profile"
    exec @builder@ "$@"
    SCRIPT
    substituteInPlace "$out/bin/longshot" --replace-fail @builder@ "$out/bin/longshot-builder"
    chmod +x "$out/bin/longshot"
    install -Dm644 assets/longshot.png "$out/share/icons/hicolor/256x256/apps/longshot.png"
    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "longshot";
      desktopName = "Longshot";
      comment = "The Legend of Zelda: Ocarina of Time, built from your copy";
      exec = "longshot";
      icon = "longshot";
      categories = [ "Game" ];
      terminal = false;
      startupWMClass = "dev.magicbean.Longshot";
    })
  ];

  meta = {
    description = "Build and run Ocarina of Time natively from your own game dump";
    homepage = "https://git.magicbean.dev/MagicBeanDev/Longshot";
    license = lib.licenses.gpl3Plus;
    platforms = [ "x86_64-linux" ];
    mainProgram = "longshot";
  };
}
