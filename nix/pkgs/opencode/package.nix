{
  lib,
  runCommand,
  makeWrapper,
  opencode2,
  alsa-lib,
  libpulseaudio,
}:

# Numtide installs the v2 binary as opencode2. Keep the name used by our
# existing integrations and preserve the audio libraries for its voice features.
runCommand "opencode-${opencode2.version}"
  {
    pname = "opencode";
    inherit (opencode2) version;
    nativeBuildInputs = [ makeWrapper ];
    meta = opencode2.meta // {
      mainProgram = "opencode";
    };
  }
  ''
    makeWrapper ${lib.getExe opencode2} "$out/bin/opencode" \
      --prefix LD_LIBRARY_PATH : ${
        lib.makeLibraryPath [
          alsa-lib
          libpulseaudio
        ]
      }
  ''
