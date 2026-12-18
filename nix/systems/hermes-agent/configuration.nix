{
  settings,
  mcpServers ? { },
}:
{ self, inputs, ... }:
{
  pkgs,
  config,
  ...
}:
let
  hermes-services = import ./services.nix;
in
{
  imports = [
    self.inputs.hermes-agent.nixosModules.default
  ];

  # https://github.com/NousResearch/hermes-agent/issues/12195
  system.activationScripts.binbash = {
    deps = [ "binsh" ];
    text = ''
      ln -sfn /run/current-system/sw/bin/bash /bin/bash
    '';
  };

  environment.systemPackages =
    with pkgs;
    groups.default
    ++ [
      go
      python3
      devenv # agent manages own tool deps via ~/.hermes/devenv.nix
      nodejs
    ];

  # Mirror the host's nix experimental-features so any agent-driven nix
  # invocations behave identically to the rest of the dotfiles.
  nix.extraOptions = ''
    experimental-features = nix-command flakes
  '';

  # The host's 127.0.0.53 stub is not reachable from private-network
  # containers.
  networking.useHostResolvConf = false;
  networking.nameservers = [
    "1.1.1.1"
    "8.8.8.8"
    "8.8.4.4"
  ];

  # The container has its own firewall. Disabled because the only inbound
  # consumer is the host (over the private veth) and we don't currently
  # expose any agent-side port; flip on + open ports if that changes.
  networking.firewall.enable = false;

  # The decrypted env file is bind-mounted in from the host's sops-rendered
  # path. See `bindMounts` in dex/configuration.nix.
  services.hermes-agent = {
    enable = true;
    environmentFiles = [ "/run/secrets/hermes-env" ];
    group = "hermes";
    addToSystemPackages = true;
    extraDependencyGroups = [
      "messaging"
      "voice"
      "web"
      "fal"
    ];
    settings = pkgs.lib.recursiveUpdate {
      webapp = {
        enabled = true;
        host = "0.0.0.0";
        port = hermes-services.webapp;
      };
    } settings;
    inherit mcpServers;
  };

  system.stateVersion = "25.05";
}
