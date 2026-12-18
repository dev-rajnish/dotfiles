# =============================================================================
#  NixOS & Home Manager Task Runner (justfile)
# =============================================================================

hostname := `sed -n 's/^[[:space:]]*hostname[[:space:]]*=[[:space:]]*"\([^"]*\)".*/\1/p' settings/system.toml 2>/dev/null | head -n 1`
username := `sed -n 's/^[[:space:]]*username[[:space:]]*=[[:space:]]*"\([^"]*\)".*/\1/p' settings/system.toml 2>/dev/null | head -n 1`

default:
    @just --list

# Render all templates into config/
bootstrap:
    ./bin/render-templates
    @echo "✔ Config dotfiles rendered successfully"

# -----------------------------------------------------------------------------
# Templates & Themes
# -----------------------------------------------------------------------------

# Render all MiniJinja templates into config/
render:
    ./bin/render-templates

# Switch desktop theme interactively or by name (e.g. `just theme tokyo-night`)
theme name="":
    #!/usr/bin/env bash
    if [ -z "{{name}}" ]; then
        bin/theme-switcher
    else
        bin/theme-switcher --set "{{name}}"
    fi

# List all available desktop themes
themes:
    bin/theme-switcher --list

# Set active wallpaper image (e.g. `just wallpaper assets/wallpaper.jpg`)
wallpaper image="":
    #!/usr/bin/env bash
    if [ -z "{{image}}" ]; then
        bin/wallpaper assets/wallpaper.jpg
    else
        bin/wallpaper "{{image}}"
    fi

# -----------------------------------------------------------------------------
# NixOS System
# -----------------------------------------------------------------------------

switch: render
    sudo nixos-rebuild switch --flake .#{{hostname}}

test: render
    sudo nixos-rebuild test --flake .#{{hostname}}

boot:
    sudo nixos-rebuild boot --flake .#{{hostname}}

build:
    nix build .#nixosConfigurations.{{hostname}}.config.system.build.toplevel

diff:
    @echo "Building NixOS toplevel and calculating closure diff..."
    @nix build .#nixosConfigurations.{{hostname}}.config.system.build.toplevel --no-link
    @nix store diff-closures /run/current-system $(nix path-info .#nixosConfigurations.{{hostname}}.config.system.build.toplevel)

vm:
    nixos-rebuild build-vm --flake .#{{hostname}}

# -----------------------------------------------------------------------------
# Home Manager
# -----------------------------------------------------------------------------

home: render
    home-manager switch --flake .#{{username}}

home-build:
    nix build .#homeConfigurations.{{username}}.activationPackage

sync: render
    sudo nixos-rebuild switch --flake .#{{hostname}}
    home-manager switch --flake .#{{username}}

# -----------------------------------------------------------------------------
# Formatting & Checks
# -----------------------------------------------------------------------------

fmt:
    nix fmt

check:
    python3 -c "import tomllib, glob; [tomllib.load(open(f, 'rb')) for f in glob.glob('settings/*.toml')]; print('✔ All settings TOML files valid')"
    nix flake check

update input="":
    #!/usr/bin/env bash
    if [ -z "{{input}}" ]; then
        nix flake update
    else
        nix flake update {{input}}
    fi

clean:
    rm -rf result result-*
    echo "✔ Temporary build artifacts and result links cleaned"

gc:
    nix-collect-garbage --delete-older-than 7d
    nix store optimise
    echo "✔ Nix store garbage collected and optimized"

clean-symlinks:
    find ~/.config -xtype l -delete
    @echo "✔ Pruned broken symlinks from ~/.config"

clean-backups:
    find ~/.config -maxdepth 1 \( -name "*.hm.backup-*" -o -name "*.backup" -o -name "*-bak" \) -exec rm -rf {} +
    @echo "✔ Cleaned stale backup files from ~/.config"

# -----------------------------------------------------------------------------
# Quick Edit & Validation
# -----------------------------------------------------------------------------

edit target="":
    #!/usr/bin/env bash
    ED="${EDITOR:-nvim}"
    case "{{target}}" in
        apps|app)       $ED settings/apps.toml && ./bin/render-templates ;;
        keys|keybinds)  $ED settings/keybinds.toml && ./bin/render-templates ;;
        theme|colors)   $ED settings/theme.toml && ./bin/render-templates --theme ;;
        ui|font|fonts)  $ED settings/ui.toml && ./bin/render-templates --appearance ;;
        features|feat)  $ED settings/features.toml ;;
        sys|system)     $ED settings/system.toml ;;
        env)            $ED settings/env.toml && ./bin/render-templates --shell ;;
        path|paths)     $ED settings/path.toml && ./bin/render-templates --shell ;;
        alias|aliases)  $ED settings/alias.toml && ./bin/render-templates --shell ;;
        layout)         $ED settings/layout-and-window.toml && ./bin/render-templates --appearance ;;
        *)              $ED settings/ ;;
    esac

validate-niri:
    niri validate --config config/niri/config.kdl
