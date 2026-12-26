{ pkgs, ... }:
with pkgs;
let
  lsp = [
    bash-language-server
    deadnix
    delve
    python3Packages.debugpy
    eslint_d
    gofumpt
    gopls
    gotools
    # hadolint
    lua-language-server
    markdownlint-cli2
    marksman
    nil
    nixd
    nixfmt
    ruff
    shellcheck
    sqlfluff
    rust-analyzer
    shfmt
    stylua
    taplo
    tree-sitter
    typescript-language-server
    vscode-js-debug
    vscode-langservers-extracted
    yamllint
    yaml-language-server
  ];
  default = lsp ++ [
    bash
    bat
    bc
    curl
    delta
    dig
    direnv
    entr
    fastfetch
    fd
    findutils
    fontconfig
    fzf
    gcc
    gemini-api
    gh
    gh-markdown-preview
    git
    git-lfs
    gnugrep
    gnumake
    gnused
    gotop
    htop
    iconv
    jq
    killall
    lazygit
    lsd
    ncdu
    ncurses
    neovim
    nettools
    nmap
    opencode
    openssh_gssapi
    p7zip
    pciutils
    prettier
    pyright
    ripgrep
    sops
    speedread
    sqlite
    sshfs
    stack
    starship
    tcpdump
    tmux
    tree
    tree-sitter
    unzip
    util-linux
    uv
    visidata
    vim
    wget
    wireguard-tools
    yazi
    zip
    zoxide
    zsh
  ];
  extra = default ++ extraPackages;
  extraPackages = [
    (lua.withPackages (ps: with ps; [ luacheck ]))
    (python3.withPackages (
      ps: with ps; [
        pyusb
        tkinter
      ]
    ))
    acpi
    age
    air
    android-tools
    ansifilter
    appimage-run
    archivemount
    autoreconfHook
    avrdude
    binutils
    blisp
    btop
    btop
    bun
    cargo
    cargo-wasi
    cheat
    clang-tools
    delve
    deno
    devenv
    difftastic
    dive
    docker-buildx
    docker-compose
    eksctl
    evtest
    exiv2
    f3
    ffmpeg
    file
    fluxcd
    fusee-launcher
    ghc
    glow
    gnupg
    gnuplot
    go
    gotypist
    gptfdisk
    graphviz
    hdparm
    herdr
    hexdino
    hottext
    hunk
    imagemagick
    iotop
    iputils
    jc
    jdk11
    k9s
    kaf
    kanata
    kind
    kmonad
    kubectl
    kubectx
    kubernetes-helm
    kubetail
    lldb
    lsof
    manga-tui
    massren
    mdbook
    mdl
    mecab
    mkvtoolnix-cli
    niv
    nix-du
    nix-index
    nix-init
    nodejs
    notify
    notify-desktop
    nushell
    openssl
    openvpn
    pandoc
    patchelf
    php
    pinentry-curses
    postgresql
    pulseaudio
    pwgen
    qmk
    rclone
    # renameutils
    sd
    skopeo
    speedread
    ssh-to-age
    stern
    strace
    tesseract
    texliveMedium
    tio
    tiramisu
    tldr
    traceroute
    ttyper
    typioca
    unrar
    usbutils
    valkey
    vegeta
    # ventoy
    wasmtime
    wireshark-cli
    xdotool
    xhost # add root to xsession: xhost si:localuser:root
    yarn
    yq
    yt-dlp
    zoxide
  ];
  guiBase = default ++ [
    google-chrome
    kitty
  ];
  gui = guiBase ++ guiExtras;
  guiExtras = extraPackages ++ [
    # calibre # Test /get ... /nix/store/ncv68hjnidcd2bm5abkhklrijhn0cgn6-stdenv-linux/setup: line 1721: 20786 Segmentation fault      (core dumped) python setup.py test ${EXCLUDED_FLAGS[@]}
    # kicad-unstable
    # memento
    # obs-studio # sudo modprobe v4l2loopback devices=1 video_nr=21 card_label="OBS Cam" exclusive_caps=1
    # orca-slicer
    # plexamp
    # plover-dev
    # postman not found error
    # super-slicer-latest
    anki
    arandr
    audacity
    blender
    brightnessctl
    cheese
    dbeaver-bin
    discord
    dragon-drop
    drawio
    droidcam
    easyeda2kicad
    easyeffects
    emoji-menu
    f3d
    feh
    firefox
    freecad
    fstl
    ghostty
    gimp
    gparted
    gramps
    hakuneko
    inkscape
    karere # whatsapp-for-linux
    # kdePackages.kdenlive
    keyd
    kooha
    krename
    krita
    libreoffice
    mlt
    mpv
    neovide
    ns-usbloader
    obsidian
    openscad
    pavucontrol
    plexamp
    plex-mpv-shim
    power-menu
    prusa-slicer
    pulsemixer
    qalculate-gtk
    remote-touchpad
    screenkey
    slack
    tagainijisho
    telegram-desktop
    thorium-reader
    usbimager
    v4l-utils
    via
    vial
    vlc
    warpd
    xclip
    xmodmap
    yacreader
    zathura
    zgrviewer
    zoom-us
  ];
  gaming = [
    # chiaki-ng
    # gamescope
    # minecraft
    # sidequest
    # wine64
    # (emulationstation-de { retroarch = retroarchWithCores; })
    # alvr
    bottles
    cdecrypt
    # cemu
    gamemode
    heroic
    igir
    # lutris
    mame-tools
    mangohud
    maxcso
    mesa-demos
    moonlight-qt
    # protontricks
    # protonup-ng
    retool
    retroarchWithCores
    rommix
    # ryubing
    # skyscraper
    vulkan-tools
    wine
    winetricks
    # xemu
    # xenia-canary
  ];
in
{
  inherit
    default
    extra
    gui
    guiBase
    guiExtras
    gaming
    ;
}
