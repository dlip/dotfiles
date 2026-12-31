# Applications

Own directly tracked user settings, bindings and plugins under `.config/`,
macOS layouts in `Library/`, and agent configuration in `.orca/` and
`.agents/`, including the shared dlip plugin and project policy. Preserve local overrides and existing setup markers.

Trace a binding through its actual caller. For example,
`.config/niri/config.kdl` starts `bin/niri-startup`. Agree on command
behavior with Tools and runtime dependencies with Systems. Check includes,
binding conflicts and fallback behavior without reloading a live session.

Use the application's parser when available. For Herdr configuration run
`bash .config/herdr/plugins/herdr-worktrunk/tests/config_test.sh`.
For skills, verify YAML name and description, local links, brief coverage
and Git visibility. Report the entry point, inputs, observed behavior and
any untested graphical steps. Escalate live state changes, generated files
or ambiguous ownership of a vendored plugin.
