final: prev: {
  tagainijisho = prev.tagainijisho.overrideAttrs (old: {
    patches = old.patches ++ [ ../pkgs/tagainijisho/sqlite-bind-result.patch ];
  });

  eden = prev.eden.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      substituteInPlace src/core/memory/cheat_engine.h \
        --replace-fail $'    DmntCheatVm vm;\n    CheatProcessMetadata metadata;' \
          $'    CheatProcessMetadata metadata{};\n    DmntCheatVm vm;'
    '';
  });

  nnn = prev.nnn.overrideAttrs (oldAttrs: {
    makeFlags = oldAttrs.makeFlags ++ [ "O_NERD=1" ];
  });

  rofimoji = prev.rofimoji.overrideAttrs (_: {
    inherit (final) rofi;
  });
}
