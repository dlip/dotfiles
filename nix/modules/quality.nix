{
  perSystem = { pkgs, ... }: {
    formatter = pkgs.writeShellApplication {
      name = "dotfiles-fmt";
      runtimeInputs = with pkgs; [
        gitMinimal
        nixfmt
        deadnix
        statix
        shfmt
        shellcheck
        ruff
      ];
      text = builtins.readFile ../format.sh;
    };
  };
}
