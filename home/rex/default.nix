{ inputs, ... }:

{
  imports = [ inputs.rex.homeModules.default ];

  services.rex.enable = true;

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
  };
}
