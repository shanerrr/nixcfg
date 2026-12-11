{ lib, config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/desktop.nix
  ];

  #### Nvidia (latest open drivers) #####
  hardware.graphics.enable = true;
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = false;
    open = true;

    nvidiaSettings = true;
    nvidiaPersistenced = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  # Cap NVIDIA's free buffer pool so niri/Wayland doesn't leak VRAM.
  environment.etc."nvidia/nvidia-application-profiles-rc.d/50-limit-free-buffer-pool-in-wayland-compositors.json".text = ''
    {
      "rules": [ { "pattern": [], "profile": "Limit Free Buffer Pool" } ],
      "profiles": [
        {
          "name": "Limit Free Buffer Pool",
          "settings": [ { "key": "GLVidHeapReuseRatio", "value": 0 } ]
        }
      ]
    }
  '';

  # enable unfree for only certain packages
  nixpkgs.config.allowUnfreePredicate = pkg:
    builtins.elem (lib.getName pkg) [ "claude-code" "antigravity-cli" "discord" "discord-unwrapped" "nvidia-x11" "nvidia-settings" "nvidia-persistenced" "nvidia-kernel-modules" "spotify" "steam" "steam-unwrapped" "steam-original" "steam-run"];

  ##### Flakes #####
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  ##### Boot (UEFI) #####
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  ##### Networking #####
  networking.hostName = "nixxy";   # must match nixosConfigurations.<name> in flake.nix
  networking.networkmanager.enable = true;
  ## for dev servers
  networking.firewall.allowedTCPPorts = [ 4321 ];

  ##### SSH (key logins only; used by the Rex iOS app) #####
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
      # NixOS defaults plus plain hmac-sha2, which the Rex iOS app needs.
      Macs = [
        "hmac-sha2-512-etm@openssh.com"
        "hmac-sha2-256-etm@openssh.com"
        "umac-128-etm@openssh.com"
        "hmac-sha2-512"
        "hmac-sha2-256"
      ];
    };
  };

  # Private network so the phone can reach SSH from anywhere; sign in once with `sudo tailscale up`.
  services.tailscale.enable = true;
  virtualisation.docker.enable = true;

  time.timeZone = "America/Toronto";
  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "us";

  ##### User #####
  users.users.shaner = {
    isNormalUser = true;
    description = "shaner";
    extraGroups = [ "wheel" "networkmanager" "docker" ]; # wheel = sudo
    initialPassword = "changeme";               # change with `passwd`
    linger = true; # keep the Rex server and its sessions running after logout
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBH+LlFJ0dlC2A7scBa9Z52WYOXeazzpkEulnqxdRxm1 shane@mac"
      "ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBLMGsPql8mqIfrDUiEXfdVAhXGreugnYkj6dGjnVyqh6W+3B9Cvu+3diPsrK99NXl3pjeknspUb8pXh0a50FM1Q= rex@iPhone"
    ];
  };

  # The release you installed from. Don't change casually.
  system.stateVersion = "26.05";
}
