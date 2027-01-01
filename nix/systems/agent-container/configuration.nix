{
  hostPkgs,
  graphics,
  view,
  nvidia,
}:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  swayConfig = pkgs.writeText "agent-sway.conf" ''
    output HEADLESS-1 mode 1600x900
    xwayland enable
    default_border pixel 1
    bindsym Mod1+Return exec foot
    bindsym Mod1+o exec orca-ide --ozone-platform=wayland
    bindsym Mod1+Shift+q kill
    bindsym Mod1+f fullscreen toggle
    bindsym Mod1+Tab focus next
    exec wayvnc --unix-socket ${view}/desktop.sock
    exec orca-ide --ozone-platform=wayland
  '';
in
{
  nixpkgs.pkgs = hostPkgs;
  system.stateVersion = "26.11";
  nix.enable = false;
  security.sudo.enable = false;
  networking = {
    useHostResolvConf = false;
    nameservers = [
      "1.1.1.1"
      "9.9.9.9"
    ];
    enableIPv6 = false;
    # The host enforces both ingress and egress outside this namespace.
    firewall.enable = false;
    localCommands = ''
      ${pkgs.iproute2}/bin/ip route replace default via 10.200.0.1 dev ve-agent onlink
    '';
  };

  users.mutableUsers = false;
  # No interactive root login. Administration is via the host.
  users.allowNoPasswordLogin = true;
  users.users.root.hashedPassword = "!";
  users.users.agent = {
    uid = 1000;
    isNormalUser = true;
    linger = true;
    extraGroups = [ "render" ];
  };

  # Use exactly the drivers that match the running host kernel.
  hardware.graphics = {
    enable = true;
    inherit (graphics) package extraPackages;
  };
  fonts.enableDefaultPackages = true;
  services.dbus.enable = true;
  programs.firefox.enable = true;
  environment.systemPackages =
    with pkgs;
    [
      llmAgents.orca
      llmAgents.codex
      sway-unwrapped
      wayvnc
      foot
      xwayland
      xdg-utils
      wl-clipboard
      grim
      git
      git-lfs
      gh
      openssh
      curl
      jq
      ripgrep
      fd
      unzip
      python3
      nodejs
      godot
      cargo
      rustc
      gcc
      gnumake
      pkg-config
      lld
      vulkan-tools
      mesa-demos
    ]
    ++ lib.optional nvidia (
      pkgs.writeShellScriptBin "nvidia-offload" ''
        export __NV_PRIME_RENDER_OFFLOAD=1
        export __GLX_VENDOR_LIBRARY_NAME=nvidia
        export VK_DRIVER_FILES=/run/opengl-driver/share/vulkan/icd.d/nvidia_icd.json
        exec "$@"
      ''
    );

  environment.sessionVariables = {
    PKG_CONFIG_PATH = lib.makeSearchPath "lib/pkgconfig" [
      pkgs.alsa-lib.dev
      pkgs.udev.dev
    ];
    LD_LIBRARY_PATH = lib.makeLibraryPath (
      with pkgs;
      [
        vulkan-loader
        wayland
        libxkbcommon
        libx11
        libxcursor
        libxi
        libxrandr
      ]
    );
  };

  systemd.user.services.agent-desktop = {
    description = "Isolated Orca desktop";
    wantedBy = [ "default.target" ];
    unitConfig.ConditionUser = "agent";
    path = [ config.system.path ];
    environment = {
      XDG_SESSION_TYPE = "wayland";
      XDG_CURRENT_DESKTOP = "sway";
      WLR_BACKENDS = "headless";
      WLR_LIBINPUT_NO_DEVICES = "1";
      WLR_RENDER_DRM_DEVICE = "/dev/dri/renderD128";
      WLR_RENDERER = "gles2";
      BROWSER = "firefox";
    };
    serviceConfig = {
      Restart = "always";
      RestartSec = "5s";
      WorkingDirectory = "%h";
    };
    script = ''
      mkdir -p "$HOME/code"
      # Migrate the old random machine ID once, inside this container's private home.
      # Orca handles stale locks itself once the machine ID is stable.
      lock="$HOME/.config/orca/orcad.lock"
      if [[ -f "$lock" && ! -L "$lock" && ! -e "$lock.before-stable-id" ]] &&
        jq -e --arg machine "$(cat /etc/machine-id)" --arg boot "$(cat /proc/sys/kernel/random/boot_id)" '
          .host == "agent-container" and .role == "desktop" and .identity == "1000" and
          (.machineIdentity | type == "string" and length == 32) and .machineIdentity != $machine and
          (.bootId | type == "string" and length == 36) and .bootId != $boot
        ' "$lock" >/dev/null; then
        mv -nT "$lock" "$lock.before-stable-id"
      fi
      if [[ -S ${view}/desktop.sock ]]; then
        rm -- ${view}/desktop.sock
      fi
      if ! sway --unsupported-gpu -c ${swayConfig}; then
        echo "Hardware compositor failed. Retrying with software compositing." >&2
        export WLR_RENDERER=pixman
        exec sway --unsupported-gpu -c ${swayConfig}
      fi
    '';
  };
}
