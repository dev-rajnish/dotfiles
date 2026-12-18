# NixOS & Home Manager Configuration Architecture

This repository lives at `~/_me/nixos-config`. It uses a plain `flake.nix` with explicit `imports` lists — no `flake-parts` and no `import-tree` auto-loading.

Custom packages (`helium`, `plain-app`, `antigravity-cli`) live in a separate NUR-compatible flake repository at `~/_me/xrsh-nixpkgs` and are pulled in via `inputs.xrsh-nixpkgs.overlays.default`.

---

## Directory Layout

```text
nixos-config/
├── flake.nix                # Inputs, settings loader, nixosConfigurations, homeConfigurations, formatter
├── settings/                # Flat TOML settings (system, features, apps, theme, ui, shell)
├── themes/                  # 15 Base16-compatible color palettes (*.toml)
├── templates.toml           # Maps templates/ sources to config/ destinations
├── templates/               # MiniJinja templates rendered by bin/render-templates
├── bin/                     # Helper scripts (installed onto PATH by modules/home/pkgs.nix)
├── config/                  # Static dotfiles + generated-* files symlinked into ~/.config/
├── assets/                  # Wallpaper (wallpaper.jpg)
└── modules/
    ├── hosts/               # common.nix, amd.nix, intel.nix
    ├── nixos/
    │   ├── default.nix      # Explicit list of NixOS modules (comment out any line to disable)
    │   └── *.nix            # system, boot, cache, audio, hardware, networking, display, desktop, theme, kanata, virtualization, pkgs
    └── home/
        ├── default.nix      # Explicit list of Home Manager modules (comment out any line to disable)
        └── *.nix            # core, theme, git, browser, services, pkgs
```

---

## How to Edit

- **Turn a NixOS module on/off**: edit [modules/nixos/default.nix](file:///home/rsh/_me/nixos-config/modules/nixos/default.nix).
- **Turn a Home Manager module on/off**: edit [modules/home/default.nix](file:///home/rsh/_me/nixos-config/modules/home/default.nix).
- **Add/remove a user package**: edit [modules/home/pkgs.nix](file:///home/rsh/_me/nixos-config/modules/home/pkgs.nix).
- **Add/update a custom app**: edit `~/_me/xrsh-nixpkgs`.
- **Change user, hostname, GPU, features, theme, or UI sizes**: edit `settings/*.toml`, then run `just render` (or `just switch` / `just home`).

---

## Common Commands

- `just render` — render all templates from `settings/*.toml` into `config/`
- `just theme [name]` — switch desktop theme and re-render color files
- `just switch` — render templates and run `nixos-rebuild switch`
- `just home` — render templates and run `home-manager switch`
- `just check` — validate `settings/*.toml` and run `nix flake check`
