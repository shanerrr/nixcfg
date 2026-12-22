{ lib, ... }:

{
  ##### Nix #####
  nix = {
    settings.experimental-features = [ "nix-command" "flakes" ];
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
    optimise.automatic = true;
  };

  # enable unfree for only certain packages
  nixpkgs.config.allowUnfreePredicate = pkg:
    builtins.elem (lib.getName pkg) [
      "claude-code"
      "antigravity-cli"
      "discord"
      "discord-unwrapped"
      "nvidia-x11"
      "nvidia-settings"
      "nvidia-persistenced"
      "nvidia-kernel-modules"
      "spotify"
      "steam"
      "steam-unwrapped"
      "steam-original"
      "steam-run"
    ];

  ##### Boot (UEFI) #####
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.networkmanager.enable = true;
  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "us";

  ##### User #####
  users.users.shaner = {
    isNormalUser = true;
    description = "shaner";
    extraGroups = [ "wheel" "networkmanager" ]; # wheel = sudo
    initialPassword = "changeme";               # change with `passwd`
  };
}
