{ ... }:

{
  programs.ghostty = {
    enable = true;

    settings = {
      font-family = "JetBrainsMono Nerd Font";
      font-size = 12;
      window-padding-x = 6;
      window-padding-y = 8;
      window-decoration = "none";
      confirm-close-surface = false;
      theme = "custom-dark";
    };

    themes.custom-dark = {
      background = "#0a0c18";
      foreground = "#c6cae0";
      cursor-color = "#f7f7f7";
      cursor-text = "#0a0c18";
      selection-background = "#424153";
      selection-foreground = "#eef0fa";
      palette = [
        "0=#15172a"
        "1=#c95f6b"
        "2=#74b09a"
        "3=#d8b46c"
        "4=#3b82d9"
        "5=#8c7bd6"
        "6=#2bb0d6"
        "7=#c6cae0"
        "8=#4a4d64"
        "9=#e08490"
        "10=#8fc6b0"
        "11=#ecca8a"
        "12=#6fa3e6"
        "13=#a99ae6"
        "14=#5cc6e6"
        "15=#eef0fa"
      ];
    };
  };
}
