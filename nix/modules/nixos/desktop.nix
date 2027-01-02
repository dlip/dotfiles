{
  flake.modules.nixos = {
    desktop = { pkgs, lib, ... }: {
      security.polkit.enable = true;
      fonts.packages = with pkgs; [
        font-awesome
        hachimarupop
        hanazono
        nerd-fonts.droid-sans-mono
        nerd-fonts.fira-code
        nerd-fonts.roboto-mono
        nerd-fonts.sauce-code-pro
        noto-fonts
        noto-fonts-cjk-sans
        noto-fonts-color-emoji
      ];
      programs.seahorse.enable = true;
      services = {
        # keyring
        gnome.gnome-keyring.enable = true;
        upower.enable = true;
        localtimed.enable = true;
        geoclue2.enable = true;

        gvfs = {
          enable = true;
          package = lib.mkForce pkgs.gnome.gvfs;
        };
      };
      programs.nm-applet.enable = true;
      environment = {
        systemPackages = with pkgs; [
          hunspell
          hunspellDicts.en_US-large
          hunspellDicts.en_AU-large
        ];

        pathsToLink = [
          "share/hunspell"
          "share/myspell"
          "share/hyphen"
        ];
        variables.DICPATH = "/run/current-system/sw/share/hunspell:/run/current-system/sw/share/hyphen";
      };
    };

    japanese = { pkgs, ... }: {
      i18n.inputMethod = {
        enable = true;
        type = "fcitx5";
        fcitx5.addons = with pkgs; [ fcitx5-mozc ];
      };
    };

    printing = { pkgs, ... }: {
      services.printing.enable = true;
      services.printing.drivers = with pkgs; [
        brgenml1lpr
        brgenml1cupswrapper
      ];
    };

    audio = { pkgs, ... }: {
      # Pipewire sound
      security.rtkit.enable = true;
      services.pipewire = {
        enable = true;
        alsa.enable = true;
        alsa.support32Bit = true;
        pulse.enable = true;
        # If you want to use JACK applications, uncomment this
        #jack.enable = true;
        wireplumber.configPackages = [
          (pkgs.writeTextDir "share/wireplumber/bluetooth.lua.d/51-bluez-config.lua" ''
            bluez_monitor.properties = {
              ["bluez5.enable-sbc-xq"] = true,
              ["bluez5.enable-msbc"] = true,
              ["bluez5.enable-hw-volume"] = true,
              ["bluez5.headset-roles"] = "[ hsp_hs hsp_ag hfp_hf hfp_ag ]",
              ["bluez5.autoswitch-profile"] = true
            }
          '')
        ];
      };

      hardware.bluetooth.enable = true;
      environment.systemPackages = [ pkgs.pulseaudio ];
    };

    virtual-camera = { config, ... }: {
      # Enable OBS virtual camera
      boot.extraModulePackages = with config.boot.kernelPackages; [
        v4l2loopback
      ];
      boot.extraModprobeConfig = ''
        options v4l2loopback devices=1 video_nr=21 card_label="OBS Cam" exclusive_caps=1
      '';
    };

    usb-tools = { pkgs, ... }: {
      hardware.ledger.enable = true;
      services.udev.packages = with pkgs; [
        ns-usbloader
      ];
    };

    laptop = {
      # disable suspend on lid closed
      services.logind.settings.Login.HandleLidSwitch = "ignore";
    };

    docker.virtualisation.docker.enable = true;
  };
}
