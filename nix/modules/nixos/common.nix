let
  # nixConfig must be literal in flake.nix. Reuse it for the system daemon.
  inherit (import ../../../flake.nix) nixConfig;
in
{
  flake.modules.nixos.common = { hostname, pkgs, ... }: {
    nix = {
      # package = pkgs.nixUnstable;
      extraOptions = ''
        experimental-features = nix-command flakes
      '';
      daemonCPUSchedPolicy = "idle";
      daemonIOSchedClass = "idle";
      # Optional: set an explicit I/O priority (0-7, 7 is lowest)
      daemonIOSchedPriority = 7;

      settings = {
        auto-optimise-store = true;
        substituters = nixConfig.extra-substituters;
        trusted-public-keys = nixConfig.extra-trusted-public-keys;
      };
    };

    # Use the systemd-boot EFI boot loader.
    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;
    system.autoUpgrade = {
      enable = false;
      flake = "github:dlip/nixconfig";
      flags = [ "--no-write-lock-file" ];
    };
    networking = {
      hostName = hostname;
      useDHCP = false;
      networkmanager.enable = true;
      extraHosts = ''
        10.10.0.123 dex.local
      '';
      enableIPv6 = false;
      firewall.enable = true;
    };
    i18n = {
      defaultLocale = "en_AU.UTF-8";
      extraLocaleSettings = {
        LC_ALL = "en_AU.UTF-8";
      };
    };
    console = {
      font = "Lat2-Terminus16";
      keyMap = "us";
    };

    zramSwap = {
      enable = true;
      memoryPercent = 100;
    };
    programs.zsh.enable = true;
    users.defaultUserShell = pkgs.zsh;

    environment.sessionVariables = {
      GOPATH = "$HOME/go";
      PATH = "$HOME/code/nixconfig/bin:$HOME/bin:$HOME/.local/bin:$GOPATH/bin:$HOME/.cargo/bin:/etc/profiles/per-user/$USER/bin:/opt/homebrew/bin:$PATH";
      EDITOR = "nvim";
      LANG = "en_AU.UTF-8";
      LC_ALL = "en_AU.UTF-8";
      STEAM_EXTRA_COMPAT_TOOLS_PATHS = "$HOME/.steam/root/compatibilitytools.d";
      # STEEL_HOME = "${pkgs.steel}/lib";
      DOTNET_SYSTEM_GLOBALIZATION_INVARIANT = "1"; # Fixes libicu error in osu!
      NH_OS_FLAKE = "$HOME";
    };
    services.avahi = {
      enable = true;
      openFirewall = true;
      nssmdns4 = true;
      settings.publish = {
        disable-publishing = false;
        publish-addresses = true;
        publish-workstation = true;
      };
    };
    hardware.enableAllFirmware = true;
    services.locate.enable = true;
    programs.nh.enable = true;
  };
}
