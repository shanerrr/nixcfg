{
  imports = [
    ./hardware-configuration.nix
    ../../modules/common.nix
    ../../modules/desktop.nix
    ../../modules/nvidia.nix
  ];

  networking.hostName = "nyx";   # must match nixosConfigurations.<name> in flake.nix
  time.timeZone = "America/Edmonton";

  # The release you installed from. Don't change casually.
  system.stateVersion = "26.05";
}
