{
  lib,
  src,
  stdenv,
  buildNpmPackage,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  nodejs_26,
}:

let
  releaseUrl = "https://dl.earendil.com/pi-roam/stable/files";
  nodeAssets = {
    x86_64-linux = {
      file = "node-v26.15.1-esbuild-0.28.2-linux-x64-atomic-5d56a4356945d72d0279f4c3.tar.gz";
      hash = "sha256-XVakNWlF1y0CefTDY5EDo5PdfRl1C92wAzI54ppUyL8=";
    };
    aarch64-linux = {
      file = "node-v26.15.1-esbuild-0.28.2-linux-arm64-atomic-8af50749802af8f85daf9e88.tar.gz";
      hash = "sha256-ivUHSYAq+Phdr56I/b0OIZ5eoc6zQhzdrI65qMXAonc=";
    };
  };
  nodeAsset = nodeAssets.${stdenv.hostPlatform.system};

  # The locked Nixpkgs Node is older than Pi Roam's minimum of 26.15.1.
  nodeRuntime = stdenv.mkDerivation {
    pname = "pi-roam-node";
    version = "26.15.1";
    src = fetchurl {
      url = "${releaseUrl}/${nodeAsset.file}";
      inherit (nodeAsset) hash;
    };
    sourceRoot = ".";
    dontBuild = true;
    nativeBuildInputs = [ autoPatchelfHook ];
    buildInputs = [ stdenv.cc.cc.lib ];
    installPhase = ''
      runHook preInstall
      mkdir -p "$out"
      cp -a bin lib LICENSE* "$out/"
      runHook postInstall
    '';
  };

  # The server uses these daemons for both local sessions and deployment over SSH.
  piEnvBuild = "1.10.0-build.202612211633";
  piEnvHashes = {
    android-arm64 = "sha256-gOWn1NCHd8p6R2fPVMEr/hDYxJwLFJYZmUEa1Wktq98=";
    android-x64 = "sha256-qcYQtHpBaVtziMWhHL+KXeqwWvq1E9lRtlI/C5IBoa0=";
    darwin-arm64 = "sha256-aC6hHW55nTidcG7bR9M2Nv3IIPIzTMWTJH23tTP8hFg=";
    darwin-x64 = "sha256-WmfemWAipgj55uT9wsyDSOpGgtpq8aAOGLyIV/KdCR8=";
    linux-arm64 = "sha256-N2XqK4CchHJ7/aC+H/poifhHllNwY+1ImUCWqDu9WW0=";
    linux-x64 = "sha256-4rAAGpxpMm/cYtz7v0G9gUeSgJEYUmO+HXSV2UV5G1s=";
    windows-arm64 = "sha256-Y5FGjq6qgIY/CHV4ZpcmRxt/392y4zsqHn/HTbkBmSI=";
    windows-x64 = "sha256-HlgI1zpr+Zd1txW9ZDwnX25x6quXE+soVz0pcosU4/0=";
  };
in
buildNpmPackage {
  pname = "pi-roam";
  version = "1.11.0-unstable-2026-12-24";
  inherit src;
  nodejs = nodejs_26;
  npmDepsFetcherVersion = 2;
  npmDepsHash = "sha256-tjRMJnD4i+wYxu4LuFRbjkHhiUJjjnaup89kPIpoN0U=";
  npmFlags = [ "--ignore-scripts" ];

  # The generated model catalog is omitted from the Git checkout.
  modelCatalog = fetchurl {
    url = "https://registry.npmjs.org/@earendil-works/pi-ai/-/pi-ai-1.11.0.tgz";
    hash = "sha256-sczS9723h+2NfuclXnNUppH5oKYQit28ZjfvdRRT7gE=";
  };
  piEnvArchives = lib.mapAttrsToList (
    platform: hash:
    fetchurl {
      url = "${releaseUrl}/pi-env-${piEnvBuild}-${platform}.tar.gz";
      inherit hash;
    }
  ) piEnvHashes;

  # Keep the upstream daemons unchanged so they can run on remote hosts.
  dontStrip = true;
  nativeBuildInputs = [ makeWrapper ];
  makeCacheWritable = true;

  buildPhase = ''
    runHook preBuild

    mkdir -p packages/ai/src/providers/data packages/env/bin
    tar -xf "$modelCatalog" --strip-components=4 -C packages/ai/src/providers/data \
      --wildcards 'package/dist/providers/data/*'
    for archive in $piEnvArchives; do
      tar -xf "$archive" -C packages/env/bin
    done

    export PATH="${nodeRuntime}/bin:$PATH"
    node apps/roam/scripts/release-local.ts --out "$TMPDIR/roam-release" --skip-test

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/lib/pi-roam"
    cp -a "$TMPDIR/roam-release/install/node_modules" "$out/lib/pi-roam/"
    makeWrapper "${nodeRuntime}/bin/node" "$out/bin/pi-roam" \
      --add-flags "$out/lib/pi-roam/node_modules/@earendil-works/pi-roam/dist/pi-roam.js" \
      --suffix PATH : ${lib.makeBinPath [ nodejs_26 ]}
    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    "$out/bin/pi-roam" --help | grep -F -- --public-host
    runHook postInstallCheck
  '';

  meta = {
    description = "Self-hosted Pi Roam coding agent server with a browser interface";
    homepage = "https://pi.dev/roam";
    license = lib.licenses.mit;
    mainProgram = "pi-roam";
    platforms = builtins.attrNames nodeAssets;
  };
}
