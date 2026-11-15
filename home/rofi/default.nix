{ pkgs, ... }:

{
  programs.rofi = {
    enable = true;
    theme = ./theme.rasi;
    settings = {
      font = "JetBrainsMono Nerd Font 12";
      terminal = "${pkgs.ghostty}/bin/ghostty";
      modi = "drun,run,window";
      show-icons = true;
      drun-display-format = "{name}";
      display-drun = "Apps";
      display-run = "Run";
      display-window = "Window";
      sidebar-mode = false;
    };
  };
}
