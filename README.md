# nixos-config

Personal NixOS configuration: flakes + home-manager + niri (Wayland), tracking `nixos-unstable`.

## Structure

    <repo>/                    # clone anywhere, owned by your user (not root)
    ├── flake.nix              # inputs: nixos-unstable, home-manager, niri-flake, zen, rex, nvim-config
    ├── flake.lock
    ├── hosts/
    │   ├── nixxy/             # one dir per machine: default.nix + hardware-configuration.nix
    │   └── nyx/
    ├── modules/
    │   ├── common.nix         # every host: nix settings + GC, boot, locale, unfree list, user
    │   ├── desktop.nix        # desktop stack: niri, greetd/tuigreet, portals, pipewire, steam
    │   └── nvidia.nix         # open NVIDIA driver
    ├── pkgs/                  # bun, claude-code + antigravity-cli manifests newer than nixpkgs (update.sh)
    └── home/                  # home-manager (per-user dotfiles) — NOT the /home filesystem path
        ├── default.nix        # entrypoint; imports the subdirs below
        ├── git/
        ├── ghostty/
        ├── niri/              # niri keybinds + session config
        ├── neovim/            # installs neovim + toolchain; config comes from github:shanerrr/nvim
        ├── rex/               # Rex server + ssh client
        ├── rofi/
        ├── waybar/
        └── zsh/               # prompt + update/upgrade/clean aliases

Rule: machine-specific config → `hosts/`, anything shared → `modules/`, per-user dotfiles → `home/`.
A `.nix` file does nothing unless it's in an `imports` list up the chain.

## Hosts

- `nixxy` — primary
- `nyx` — secondary

Substitute `<host>` below with whichever you're building.

## Fresh install on a new machine

Follow this [guide](https://www.tonybtw.com/tutorial/nixos-from-scratch/)

1. Boot the NixOS installer. Partition the disk (UEFI: ESP FAT32 + root), then mount:

       mount /dev/nvme0n1p2 /mnt
       mkdir -p /mnt/boot
       mount /dev/nvme0n1p1 /mnt/boot

2. Clone the repo and generate the hardware config:

       nix-shell -p git
       git clone https://github.com/shanerrr/nixxy /mnt/etc/nixos
       nixos-generate-config --root /mnt
       cp /mnt/etc/nixos/hardware-configuration.nix /mnt/etc/nixos/hosts/<host>/

   Commit `hardware-configuration.nix` — flakes only see git-tracked files; the UUIDs are not secrets.

3. Install (use `nixos-install`, **not** `nixos-rebuild switch` — rebuild targets the live USB and fails the bootloader check):

       nixos-install --flake /mnt/etc/nixos#<host>

       ## type your password
       nixos-enter --root /mnt -c 'passwd shaner'
       reboot

   Set the root/user password when prompted, then reboot.

4. **Fix ownership immediately after first boot.** The repo was cloned as root; claim it before doing anything else:

       sudo chown -R shaner:users /etc/nixos

   A root-owned repo causes git "dubious ownership" errors and home-manager failures. Never run `sudo git` in this repo.

## GitHub SSH

    ssh-keygen -t ed25519 -C "your_email@example.com"
    cat ~/.ssh/id_ed25519.pub

Paste the output at https://github.com/settings/keys (Authentication Key).

## Ongoing rebuilds

Run from the repo root and stage new files first:

    git add -A
    update     # rebuild + switch
    upgrade    # refresh pkgs/ and flake inputs, then switch
    clean      # drop ALL old generations now (a weekly GC already removes those older than 14 days)

After a kernel or NVIDIA driver bump, reboot: new NVIDIA userspace can't talk to the old loaded module.

`nixos-generate-config` will drop a `configuration.nix` and `hardware-configuration.nix` at the repo root if you ever re-run it — those are ignored by `.gitignore` since the real per-host files live in `hosts/<host>/`.

## Notes

- Flakes only read **git-tracked** files. Run `git add -A` before every rebuild or new files will appear "missing".
- `home/` (repo folder) ≠ `/home` (filesystem). Config goes in `<repo>/home/`, not `/home/`.
- niri keybinds replace **all** defaults — define every bind you need. VT switching (Ctrl+Alt+F2) is native, not a bind. Recovery if locked out: Ctrl+Alt+F2 → TTY.
- Use `pkgs.tuigreet`, not `pkgs.greetd.tuigreet` (moved to top-level).
- Don't put rofi/ghostty in `systemPackages` — the home-manager modules install them.
- Let lazy.nvim manage plugins (don't use `programs.neovim.plugins`). Commit `lazy-lock.json` in the nvim repo.
