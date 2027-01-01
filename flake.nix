{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    chimahon-desktop = {
      url = "tarball+https://github.com/Chimahon/chimahon/releases/download/desktop-v2.6.1/chimahon-desktop-linux-x64.tar.gz";
      flake = false;
    };
    eden = {
      url = "github:Daaboulex/eden-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    longshot = {
      url = "git+https://git.magicbean.dev/MagicBeanDev/Longshot.git?ref=main&shallow=1";
      flake = false;
    };
    manatan = {
      url = "github:KolbyML/Manatan";
      flake = false;
    };
    nx2android = {
      url = "github:shirai91/nx2android";
      flake = false;
    };
    nup = {
      url = "github:a55uka/nup";
      flake = false;
    };
    pi-roam = {
      url = "github:earendil-works/pi/4c332f6e99c2febf056bd10ff0d6ee85084337f3";
      flake = false;
    };
    fusee-launcher = {
      url = "github:soup6020/fusee-launcher";
      flake = false;
    };
    switch-library-manager = {
      url = "github:trembon/switch-library-manager";
      flake = false;
    };
    llm-agents.url = "github:numtide/llm-agents.nix";
    serena = {
      url = "github:oraios/serena/v2.1.0";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-utils.follows = "flake-utils";
    };
    flake-utils = {
      url = "github:numtide/flake-utils";
    };
    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:vic/import-tree";
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    blood-hex-src = {
      url = "github:anomalyco/hex/blood";
      flake = false;
    };
    blood = {
      url = "github:anomalyco/blood/427981f4d5a53da52eaa1f70b75170bd23c2de46";
      flake = false;
    };
    blood-hex-transcribe = {
      url = "github:anomalyco/transcribe.cpp/7e3eca579c05792b37a693c322866ef3a4f097a3";
      flake = false;
    };
    blood-sound = {
      url = "github:anomalyco/blood-sound/v0.1.1";
      flake = false;
    };
    blood-sound-compiler = {
      url = "file+https://github.com/anomalyco/blood/releases/download/v0.0.29/blood-0.0.29-linux-x86_64.tar.gz";
      flake = false;
    };
    hex = {
      url = "github:anomalyco/hex";
      inputs.home-manager.follows = "home-manager";
    };
    hermes-agent.url = "github:NousResearch/hermes-agent/v1.0.6";
    ebook2audiobook.url = "github:DrewThomasson/ebook2audiobook";
    storyteller.url = "git+https://gitlab.com/dlip/storyteller?ref=feat/nixos-module";
    # nix-darwin = {
    #   url = "github:LnL7/nix-darwin/master";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };
    # hyprland = {
    #   url = "git+https://github.com/hyprwm/Hyprland?submodules=1";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };
    # hyprcursor-catppuccin = {
    #   url = "github:NotAShelf/hyprcursor-catppuccin";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };
    nix-on-droid = {
      url = "github:nix-community/nix-on-droid/release-24.05";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    emoji-menu = {
      url = "github:jchook/emoji-menu";
      flake = false;
    };
    # dgop = {
    #   url = "github:AvengeMedia/dgop";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };
    # dms = {
    #   url = "github:AvengeMedia/DankMaterialShell";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };
    noctalia = {
      url = "github:noctalia-dev/noctalia/cachix";
    };
    umbriel = {
      url = "github:noctalia-dev/umbriel/cachix";
    };
    luciole = {
      url = "github:noctalia-dev/luciole";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mokuro-reader = {
      url = "github:dlip/mokuro-reader";
    };
    power-menu = {
      url = "github:jluttine/rofi-power-menu";
      flake = false;
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # helix = {
    #   url = "github:mattwparas/helix/steel-event-system";
    # };
    # vimplugin-telescope-gitsigns = {
    #   url = "github:radyz/telescope-gitsigns";
    #   flake = false;
    # };
    # vimplugin-one-small-step-for-vimkind = {
    #   url = "github:jbyuki/one-small-step-for-vimkind";
    #   flake = false;
    # };
    # vimplugin-nu = {
    #   url = "github:LhKipp/nvim-nu";
    #   flake = false;
    # };
    # repo-nnn = {
    #   url = "github:jarun/nnn";
    #   flake = false;
    # };
    # repo-tmux-catppuccin = {
    #   url = "github:catppuccin/tmux";
    #   flake = false;
    # };
    # repo-catppuccin-zsh-syntax-highlighting = {
    #   url = "github:catppuccin/zsh-syntax-highlighting";
    #   flake = false;
    # };
    whisrs = {
      url = "github:y0sif/whisrs";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-utils.follows = "flake-utils";
    };
    nixgl.url = "github:nix-community/nixGL";
    tududi.url = "github:dlip/tududi/feature/nixos-module";
    sparkyfitness.url = "github:CodeWithCJ/SparkyFitness/v1.13.2";
  };

  outputs =
    inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./nix/modules);

  nixConfig = {
    extra-substituters = [
      "https://cache.nixos.org"
      "https://nix-community.cachix.org"
      "https://nixpkgs-wayland.cachix.org"
      "https://cache.nixos-cuda.org"
      "https://noctalia.cachix.org"
      "https://cache.numtide.com"
    ];
    extra-trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "nixpkgs-wayland.cachix.org-1:3lwxaILxMRkVhehr5StQprHdEo4IrE8sRho9R9HOLYA="
      "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };
}
