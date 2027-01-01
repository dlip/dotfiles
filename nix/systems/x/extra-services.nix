{ self, inputs, ... }:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  backlog = pkgs.llmAgents.backlog-md.overrideAttrs (old: {
    # bun2nix drops patchedDependencies. Apply Backlog's own js-yaml 4
    # compatibility patch if it is missing from the dependency cache.
    preBuild =
      (old.preBuild or "")
      + lib.optionalString (old.version == "2.1.1") ''
        if grep -q 'yaml.safeLoad' node_modules/gray-matter/lib/engines.js; then
          patch -d node_modules/gray-matter -p1 < patches/gray-matter@4.0.3.patch
        fi
      '';

    doInstallCheck = true;
    installCheckPhase = ''
      runHook preInstallCheck
      mkdir -p "$TMPDIR/board"
      cd "$TMPDIR/board"
      "$out/bin/backlog" init Test --defaults --no-git --no-agent-instructions > /dev/null
      "$out/bin/backlog" task create "Read YAML" --ac "Reload the task"
      test "$("$out/bin/backlog" task list --ready --count)" = 1
      runHook postInstallCheck
    '';
  });
in
{
  imports = [
    inputs.eden.nixosModules.default
    # inputs.hex.nixosModules.hex
    self.modules.nixos.agent-container
    ./agent-container.nix
    self.modules.nixos.private-proxy
    ./private-proxy.nix
    self.modules.nixos.pi-roam
    self.modules.nixos.whisrs
  ];

  options.x.extraServices.enable = lib.mkEnableOption "x's optional desktop apps, workstation tools, and extra services";

  config = lib.mkIf config.x.extraServices.enable {
    # programs.eden.enable = true;
    # programs.hex.enable = true;

    systemd.user.services.backlog = lib.mkIf config.services.private-proxy.enable {
      description = "Backlog.md workspace";
      wantedBy = [ "default.target" ];
      unitConfig.ConditionUser = "dane";
      path = [
        backlog
        pkgs.git
      ];
      serviceConfig = {
        WorkingDirectory = "%h/code";
        Restart = "on-failure";
        RestartSec = "5s";
      };
      script = ''
        projects=()
        for dir in ./*; do
          [[ -d "$dir" && ! -L "$dir" ]] || continue
          if [[ -f "$dir/backlog/config.yml" || -f "$dir/.backlog/config.yml" || -f "$dir/backlog.config.yml" ]]; then
            projects+=("$dir")
          fi
        done
        if (( ''${#projects[@]} )); then
          backlog workspace add "''${projects[@]}"
        else
          echo "No Backlog projects found in $PWD"
          exit 0
        fi
        exec backlog browser --no-open --host 127.0.0.1 --port ${toString config.services.private-proxy.services.backlog.port}
      '';
    };

    services.pi-roam = {
      enable = false;
      user = "dane";
      host = "0.0.0.0";
    };

    services.whisrs = {
      enable = false;
      user = "dane";
      cuda = true;
      # GPU decoding makes a larger model than base.en affordable.
      model = "small.en";
      modelHash = "sha256-xhONbVjsyDIgl+D5h8MvG+i7ChhTKj+I9zTRu/nEHl0=";
    };

    programs.virt-manager.enable = true;
    users.groups.libvirtd.members = [ "dane" ];
    virtualisation.libvirtd.enable = true;
    virtualisation.spiceUSBRedirection.enable = true;
    virtualisation.waydroid = {
      enable = true;
      package = pkgs.waydroid-nftables;
    };
    environment.systemPackages =
      with pkgs;
      groups.guiExtras
      ++ groups.gaming
      ++ [
        llmAgents.antigravity-cli
        antigravity-acp
        backlog
        blood-hex
        blood-sound
        bloodshot
        chimahon-desktop
        llmAgents.codex
        # ebook2audiobook
        godot
        # hermes-desktop
        ldtk
        longshot
        # manatan
        nup
        # nx2android
        # omo
        llmAgents.pi
        plex-desktop
        serena
        tea
      ]
      ++ [
        llmAgents.orca
        llmAgents.t3code
        llmAgents.t3code-desktop
      ];

    users.users.dane.extraGroups = [ "adbusers" ];
    services.flatpak.enable = true;
    networking.firewall.allowedTCPPorts = [
      3773 # t3code
    ];

    services.triggerhappy =
      let
        gamescopeShortcut = pkgs.writeShellScript "gamescope-shortcut" ''
          for steam_pid in $(${pkgs.procps}/bin/pgrep --euid "$UID" --exact steam); do
             unset DISPLAY WAYLAND_DISPLAY XAUTHORITY DBUS_SESSION_BUS_ADDRESS XDG_RUNTIME_DIR XDG_SESSION_ID XDG_CURRENT_DESKTOP
            while IFS= read -r -d "" variable; do
              case "$variable" in
                 DISPLAY=*|XAUTHORITY=*|DBUS_SESSION_BUS_ADDRESS=*|XDG_RUNTIME_DIR=*|XDG_SESSION_ID=*|XDG_CURRENT_DESKTOP=*)
                  declare -x "$variable"
                  ;;
              esac
            done < "/proc/$steam_pid/environ"
            [[ -n "''${XDG_SESSION_ID:-}" ]] || continue
             # greetd can leave logind's Desktop property empty.
             [[ "''${XDG_CURRENT_DESKTOP:-}" == gamescope ]] || continue
            [[ $(${pkgs.systemd}/bin/loginctl show-session "$XDG_SESSION_ID" --property=Active --value) == yes ]] || continue
            case "$1" in
              volume-up)
                exec ${pkgs.wireplumber}/bin/wpctl set-volume --limit 1 @DEFAULT_AUDIO_SINK@ 5%+
                ;;
              volume-down)
                exec ${pkgs.wireplumber}/bin/wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-
                ;;
              mute)
                exec ${pkgs.wireplumber}/bin/wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle
                ;;
              mic-mute)
                exec ${pkgs.wireplumber}/bin/wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle
                ;;
              suspend)
                exec ${pkgs.systemd}/bin/systemctl suspend
                ;;
              quit)
                exec ${pkgs.systemd}/bin/loginctl terminate-session "$XDG_SESSION_ID"
                ;;
              kill-app)
                window=$(${pkgs.xdotool}/bin/xdotool getwindowfocus) || exit 1
                [[ "$window" =~ ^[0-9]+$ && "$window" -gt 1 ]] || exit 0
                exec ${pkgs.xdotool}/bin/xdotool windowkill "$window"
                ;;
              cycle)
                read -r _ _ focusable < <(${pkgs.xprop}/bin/xprop -root -notype GAMESCOPE_FOCUSABLE_WINDOWS)
                IFS=', ' read -r -a entries <<< "$focusable"
                windows=()
                # Gamescope publishes [window, app ID, PID] triplets in focus-priority order.
                for ((i = 0; i < ''${#entries[@]}; i += 3)); do
                  windows+=("''${entries[i]}")
                done
                # Apps launched outside Steam need a game tag before Gamescope can focus them.
                for candidate in $(${pkgs.xdotool}/bin/xdotool search --onlyvisible --class .); do
                  # Gamescope can discover a Steam app ID without a STEAM_GAME property.
                  [[ " ''${windows[*]} " == *" $candidate "* ]] && continue
                  properties=$(${pkgs.xprop}/bin/xprop -id "$candidate" -notype \
                    STEAM_GAME STEAM_OVERLAY GAMESCOPE_EXTERNAL_OVERLAY \
                    WM_TRANSIENT_FOR _NET_WM_WINDOW_TYPE _NET_WM_STATE) || continue
                  case "$properties" in
                    *"STEAM_GAME = "[1-9]*|*"STEAM_OVERLAY = "[1-9]*|*"GAMESCOPE_EXTERNAL_OVERLAY = "[1-9]*|*"WM_TRANSIENT_FOR = "*|*"_NET_WM_STATE_SKIP_TASKBAR"*)
                      continue
                      ;;
                  esac
                  if [[ "$properties" == *"_NET_WM_WINDOW_TYPE = "* && "$properties" != *"_NET_WM_WINDOW_TYPE_NORMAL"* ]]; then
                    continue
                  fi
                  ${pkgs.xprop}/bin/xprop -id "$candidate" -f STEAM_GAME 32c -set STEAM_GAME 2147483648 || continue
                  windows+=("$candidate")
                done
                (( ''${#windows[@]} > 1 )) || exit 0
                # Stable window order lets repeated Alt+Tab reach every app, not just the last two.
                mapfile -t windows < <(printf '%s\n' "''${windows[@]}" | ${pkgs.coreutils}/bin/sort -nu)
                read -r _ _ focused < <(${pkgs.xprop}/bin/xprop -root -notype GAMESCOPE_FOCUSED_WINDOW)
                next="''${windows[0]}"
                for ((i = 0; i < ''${#windows[@]}; i++)); do
                  if [[ "''${windows[i]}" == "$focused" ]]; then
                    next="''${windows[(i + 1) % ''${#windows[@]}]}"
                    break
                  fi
                done
                exec ${pkgs.xprop}/bin/xprop -root -f GAMESCOPECTRL_BASELAYER_WINDOW 32c -set GAMESCOPECTRL_BASELAYER_WINDOW "$next"
                ;;
              terminal|bluetooth)
                [[ -n "''${DISPLAY:-}" ]] || continue
                export HOME=/home/dane USER=dane LOGNAME=dane
                app_pid=
                window=
                if [[ "$1" == bluetooth ]]; then
                  window=$(${pkgs.xdotool}/bin/xdotool search --onlyvisible --limit 1 --class blueman-manager) || window=
                  if [[ -z "$window" ]]; then
                    GDK_BACKEND=x11 XDG_DATA_DIRS="${pkgs.blueman}/share:''${XDG_DATA_DIRS:-/run/current-system/sw/share}" \
                      ${pkgs.dbus}/bin/dbus-run-session -- ${pkgs.blueman}/bin/blueman-manager &
                    app_pid=$!
                  fi
                  search_args=(--class blueman-manager)
                else
                  ${pkgs.kitty}/bin/kitty --override linux_display_server=x11 --directory "$HOME" &
                  app_pid=$!
                  search_args=(--pid "$app_pid")
                fi
                if [[ -z "$window" ]] && ! window=$(${pkgs.coreutils}/bin/timeout 10s ${pkgs.xdotool}/bin/xdotool search --sync --onlyvisible --limit 1 "''${search_args[@]}"); then
                  echo "$1 did not create an X11 window" >&2
                  if [[ -n "$app_pid" ]]; then
                    kill "$app_pid" 2>/dev/null || true
                    wait "$app_pid" || true
                  fi
                  exit 1
                fi
                read -r _ _ previous_focus < <(${pkgs.xprop}/bin/xprop -root -notype GAMESCOPECTRL_BASELAYER_WINDOW)
                # Steam mode ignores untagged windows; identify the launched app as non-Steam.
                ${pkgs.xprop}/bin/xprop -id "$window" -f STEAM_GAME 32c -set STEAM_GAME 2147483648
                ${pkgs.xprop}/bin/xprop -root -f GAMESCOPECTRL_BASELAYER_WINDOW 32c -set GAMESCOPECTRL_BASELAYER_WINDOW "$window"
                [[ -n "$app_pid" ]] || exit 0
                wait "$app_pid"
                status=$?
                if read -r _ _ current_focus < <(${pkgs.xprop}/bin/xprop -root -notype GAMESCOPECTRL_BASELAYER_WINDOW); then
                  if [[ "$current_focus" == "$window" ]]; then
                    ${pkgs.xprop}/bin/xprop -root -f GAMESCOPECTRL_BASELAYER_WINDOW 32c -set GAMESCOPECTRL_BASELAYER_WINDOW "$previous_focus"
                  fi
                fi
                exit "$status"
                ;;
            esac
          done
        '';
      in
      {
        enable = true;
        user = "dane";
        bindings =
          builtins.concatMap
            (
              super:
              [
                {
                  keys = [
                    "Q"
                    super
                  ];
                  cmd = "${gamescopeShortcut} kill-app";
                }
                {
                  keys = [
                    "T"
                    super
                  ];
                  cmd = "${gamescopeShortcut} terminal";
                }
                {
                  keys = [
                    "B"
                    super
                  ];
                  cmd = "${gamescopeShortcut} bluetooth";
                }
              ]
              ++
                builtins.concatMap
                  (shift: [
                    {
                      keys = [
                        "Q"
                        super
                        shift
                      ];
                      cmd = "${gamescopeShortcut} quit";
                    }
                    {
                      keys = [
                        "S"
                        super
                        shift
                      ];
                      cmd = "${gamescopeShortcut} suspend";
                    }
                  ])
                  [
                    "LEFTSHIFT"
                    "RIGHTSHIFT"
                  ]
            )
            [
              "LEFTMETA"
              "RIGHTMETA"
            ]
          ++
            builtins.map
              (alt: {
                keys = [
                  "TAB"
                  alt
                ];
                cmd = "${gamescopeShortcut} cycle";
              })
              [
                "LEFTALT"
                "RIGHTALT"
              ]
          ++
            builtins.concatMap
              (event: [
                {
                  keys = [ "VOLUMEUP" ];
                  inherit event;
                  cmd = "${gamescopeShortcut} volume-up";
                }
                {
                  keys = [ "VOLUMEDOWN" ];
                  inherit event;
                  cmd = "${gamescopeShortcut} volume-down";
                }
              ])
              [
                "press"
                "hold"
              ]
          ++ [
            {
              keys = [ "MUTE" ];
              cmd = "${gamescopeShortcut} mute";
            }
            {
              keys = [ "MICMUTE" ];
              cmd = "${gamescopeShortcut} mic-mute";
            }
          ];
      };

    programs.steam =
      let
        steamDesktop = pkgs.writeShellScript "steam-desktop" ''
          set -e
          /usr/bin/steam steam://close/bigpicture
          /usr/bin/steam steam://open/main
          for ((attempt = 0; attempt < 100; attempt++)); do
            for window in $(${pkgs.xdotool}/bin/xdotool search --onlyvisible --class '^steam$'); do
              [[ $(${pkgs.xdotool}/bin/xdotool getwindowname "$window") == Steam ]] || continue
              ${pkgs.xprop}/bin/xprop -root -f GAMESCOPECTRL_BASELAYER_WINDOW 32c \
                -set GAMESCOPECTRL_BASELAYER_WINDOW "$window"
              exit 0
            done
            ${pkgs.coreutils}/bin/sleep 0.1
          done
          echo "Steam did not show its desktop window" >&2
          exit 1
        '';
        sessionSelect = pkgs.writeShellScriptBin "steamos-session-select" ''
          [[ "''${1:-}" == plasma ]] || exit 2
          # Steam waits for this hook; deliver its UI request after returning.
          exec ${pkgs.util-linux}/bin/setsid --fork ${steamDesktop} \
            </dev/null >"$XDG_RUNTIME_DIR/steam-desktop.log" 2>&1
        '';
        sessionSteam = config.programs.steam.package.override (previous: {
          extraPkgs = p: (previous.extraPkgs p) ++ [ sessionSelect ];
        });
      in
      {
        enable = true;
        gamescopeSession = {
          enable = true;
          env.PATH = "${sessionSteam}/bin:$PATH";
          steamArgs = [
            "-tenfoot"
            "-pipewire-dmabuf"
            "-steamos3"
          ];
        };
        remotePlay.openFirewall = true; # Open ports in the firewall for Steam Remote Play
        dedicatedServer.openFirewall = true; # Open ports in the firewall for Source Dedicated Server
        localNetworkGameTransfers.openFirewall = true; # Open ports in the firewall for Steam Local Network Game Transfers
      };
    hardware.steam-hardware.enable = true;

    programs.obs-studio = {
      enable = true;
      plugins = [ pkgs.obs-studio-plugins.droidcam-obs ];
      enableVirtualCamera = true;
      package = pkgs.obs-studio.override { cudaSupport = true; };
    };
  };
}
