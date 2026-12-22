{ pkgs, inputs, ... }:

{
  imports = [
    ./git
    ./niri
    ./rex
    ./neovim
    ./ghostty
    ./rofi
    ./waybar
    ./zsh
    inputs.zen-browser.homeModules.twilight-official
  ];

  home.username = "shaner";
  home.homeDirectory = "/home/shaner";

  programs.zen-browser = {
    enable = true;
    setAsDefaultBrowser = true;
  };

  # Per-user packages go here
  home.packages = with pkgs; [
    fastfetch
    lazygit
    swaybg
    playerctl    # niri media keys
    superfile    # niri Mod+E
    wl-clipboard
    claude-code
    antigravity-cli
    discord
    bun
    spotify
    flyctl
    cloudflared
    openssl
    pnpm
    herdr
    python3      # herdr's Claude Code hook exits silently without it
    chromium
  ];

  home.sessionVariables = {
    PLAYWRIGHT_BROWSERS_PATH = "${pkgs.playwright-driver.browsers}";
    PLAYWRIGHT_SKIP_VALIDATE_HOST_REQUIREMENTS = "true";
  };

  # Per-project toolchains via shell.nix + `use nix` in .envrc
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.gh = {
    enable = true;
    gitCredentialHelper.enable = true;
  };

  programs.jq.enable = true;

  # what release you want to pull pkgs from
  home.stateVersion = "26.05";
}
