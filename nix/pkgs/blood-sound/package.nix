{
  lib,
  stdenv,
  src,
  compilerSrc,
  blood,
  lld,
  coreutils,
  writeShellApplication,
}:
let
  # Blood Hex still uses the system compiler. This workspace pins its own.
  compiler = blood.overrideAttrs {
    version = "0.0.29";
    src = compilerSrc;
  };
  launcher = writeShellApplication {
    name = "sounds";
    runtimeInputs = [
      compiler
      lld
      coreutils
    ];
    text = ''
      # The controller builds additional tools and examples inside its workspace.
      export BLOOD_SOUND_ROOT="''${XDG_CACHE_HOME:-$HOME/.cache}/blood-sound/@cacheKey@"
      export BLOOD_BIN=${lib.getExe compiler} BLOOD_SOUND_SILENT=1
      if [[ ! -d "$BLOOD_SOUND_ROOT" ]]; then
        mkdir -p "$(dirname "$BLOOD_SOUND_ROOT")"
        tmp=$(mktemp -d "$BLOOD_SOUND_ROOT.XXXXXXXX")
        trap 'if [[ -d "$tmp" ]]; then rm -r -- "$tmp"; fi' EXIT
        cp -R --preserve=timestamps @out@/share/blood-sound/. "$tmp/"
        chmod -R u+w "$tmp"
        mv -nT "$tmp" "$BLOOD_SOUND_ROOT"
        if [[ -d "$tmp" ]]; then rm -r -- "$tmp"; fi
      fi
      exec @out@/libexec/sounds-ctl "$@"
    '';
  };
in
stdenv.mkDerivation {
  pname = "blood-sound";
  version = "0.1.1";
  inherit src;
  nativeBuildInputs = [
    compiler
    lld
  ];

  postPatch = ''
    substituteInPlace studio/cli.blood --replace-fail './studio/web' "$out/share/blood-sound/studio/web"
    substituteInPlace tools/sounds_ctl/main.blood tools/sounds_ctl/host.blood \
      --replace-fail './scripts/sounds' 'sounds'
  '';

  buildPhase = ''
    runHook preBuild
    export HOME="$TMPDIR" BLOOD_CACHE_DIR="$TMPDIR/blood-cache"
    mkdir -p target
    blood load .
    blood build sounds_ctl.main -o target/sounds-ctl
    blood build sounds_studio.main -o target/sounds-studio
    blood build --opt 3 sounds_cli.lab.main -o target/lab
    echo 3 > target/lab.opt3
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    root="$out/share/blood-sound"
    mkdir -p "$out/bin" "$root/target"
    cp -R workspace.blood blood-lint.json cli examples labs live pkg studio tools LICENSE THIRD-PARTY-NOTICES.md "$root/"
    cp target/{sounds-studio,lab,lab.opt3} "$root/target/"
    install -Dm755 target/sounds-ctl "$out/libexec/sounds-ctl"
    substitute ${launcher}/bin/sounds "$out/bin/sounds" \
      --replace-fail '@out@' "$out" --replace-fail '@cacheKey@' "$(basename "$out")"
    chmod +x "$out/bin/sounds"
    ln -s sounds "$out/bin/blood-sound"
    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    export XDG_CACHE_HOME="$TMPDIR/cache"
    "$out/bin/sounds" instruments --json > /dev/null
    "$out/bin/blood-sound" studio list --json > /dev/null
    runHook postInstallCheck
  '';

  meta = {
    description = "Code-first sound studio written in Blood";
    homepage = "https://github.com/anomalyco/blood-sound";
    license = lib.licenses.mit;
    mainProgram = "sounds";
    platforms = [ "x86_64-linux" ];
  };
}
