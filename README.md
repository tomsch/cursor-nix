# Grok Build for NixOS

Unofficial Nix packages for the [Grok Build desktop editor](https://grok.com/product/build) (formerly Cursor) and the Cursor Agent CLI on x86_64 Linux.

| Flake package | Commands | Purpose |
| --- | --- | --- |
| `grok-build` (default, also `cursor`) | `grok-build`, `cursor` | Open the desktop editor |
| `grok-build-cli` (also `cursor-cli`) | `cursor-agent`, `agent` | Run the Cursor Agent CLI |

Existing flake references and overlays can keep using `cursor` and `cursor-cli`. The Nix package names used in unfree allowlists, the `cursor://` URL scheme and the editor's configuration paths stay the same. The separate [Grok Build terminal UI](https://docs.grok.com/build/overview) provides its own `grok` command.

## Install on NixOS

```nix
{
  inputs.grokBuild.url = "github:tomsch/cursor-nix";

  outputs = { self, nixpkgs, grokBuild, ... }: {
    nixosConfigurations.myhost = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [{
        nixpkgs.config.allowUnfree = true;
        environment.systemPackages = [
          grokBuild.packages.x86_64-linux.grok-build
          grokBuild.packages.x86_64-linux.grok-build-cli
        ];
      }];
    };
  };
}
```

## Run directly

```bash
nix run github:tomsch/cursor-nix#grok-build
nix run github:tomsch/cursor-nix#grok-build-cli
```

## Install in a Nix profile

```bash
nix profile add github:tomsch/cursor-nix#grok-build
nix profile add github:tomsch/cursor-nix#grok-build-cli
```

## Editor discovery and Wayland

Both `grok-build --version` and `cursor --version` use the bundled editor CLI. Tools such as T3 Code can detect the editor without opening a window. The short form `-v` works too.

The desktop launcher enables Wayland support when `NIXOS_OZONE_WL=1` and `WAYLAND_DISPLAY` are set.

## Update and test

Run `./update.sh` to refresh both package versions. Run `nix flake check` to build both packages. The desktop build checks both version flags under both command names without a display server.

## License

The Nix packaging is MIT licensed. Grok Build is proprietary software.

## Links

- [Grok Build](https://grok.com/product/build)
- [Release notes](https://grok.com/product/build/changelog)
- [Cursor is now Grok Build](https://forum.cursor.com/t/cursor-is-now-grok-build/179623)
