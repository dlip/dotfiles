# Tools

Own shell initialization in `.profile`, `.zshrc` and `.shell/`, executables
in `bin/`, Homebrew declarations in `Brewfile` and container scripts under
`docker/`. Keep bootstrap and command behavior consistent across platforms.

Agree with Applications on command names, flags, environment, output and
exit codes. Confirm package availability with Systems. Trace callers before
changing a command such as `bin/save-screenshot`, used by Hyprland bindings.

Check executable bits and shebangs. Use the matching interpreter, for
example `bash -n bin/save-screenshot` or `zsh -n .zshrc`. Exercise success
and failure with temporary inputs and stub side effects. Report command,
exit code, outputs and untouched user state. Escalate live installs, home
overwrites or privileged wrappers such as `bin/nixosconfig` before execution.
