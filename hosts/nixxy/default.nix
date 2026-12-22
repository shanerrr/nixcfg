{
  imports = [
    ./hardware-configuration.nix
    ../../modules/common.nix
    ../../modules/desktop.nix
    ../../modules/nvidia.nix
  ];

  ##### Networking #####
  networking.hostName = "nixxy";   # must match nixosConfigurations.<name> in flake.nix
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

  ##### User #####
  users.users.shaner = {
    extraGroups = [ "docker" ];
    linger = true; # keep the Rex server and its sessions running after logout
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBH+LlFJ0dlC2A7scBa9Z52WYOXeazzpkEulnqxdRxm1 shane@mac"
      "ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBLMGsPql8mqIfrDUiEXfdVAhXGreugnYkj6dGjnVyqh6W+3B9Cvu+3diPsrK99NXl3pjeknspUb8pXh0a50FM1Q= rex@iPhone"
    ];
  };

  # The release you installed from. Don't change casually.
  system.stateVersion = "26.05";
}
