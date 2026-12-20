# nix-python-starter

A Nix flake template for Python projects: a dev shell with the newest stable CPython in nixpkgs and [uv](https://docs.astral.sh/uv/), loaded automatically by [direnv](https://direnv.net/).

## Usage

New project:

```sh
nix flake new -t github:Slop-Kingdom/nix-python-starter my-project
cd my-project
git init && git add .
direnv allow
```

Existing project:

```sh
nix flake init -t github:Slop-Kingdom/nix-python-starter
git add flake.nix .envrc .gitignore
direnv allow
```

Then work with uv as usual:

```sh
uv init --bare
uv add requests
uv run python
```

Flakes only see files tracked by git, so `git add` the template files before the first `direnv allow`.

## What you get

| File | Purpose |
|---|---|
| `flake.nix` | `devShells.default` with Python and uv |
| `.envrc` | loads the dev shell, creates `.venv` from the Nix Python, activates it |
| `.gitignore` | ignores `.venv/`, `.direnv/`, build output |

- **Latest stable Python.** The flake picks the highest `python3XX` in nixpkgs whose version is a final release, skipping alphas, betas and release candidates. `nix flake update` moves you to a newer Python as soon as nixpkgs ships it.
- **uv uses the Nix interpreter.** `UV_PYTHON_PREFERENCE=only-system` and `UV_PYTHON_DOWNLOADS=never` stop uv from downloading its own Python builds, which do not run on NixOS without nix-ld.
- **Self-healing venv.** `.venv` is created on first load and rebuilt automatically when the Python in the dev shell changes (after `nix flake update`, or if the old interpreter was garbage-collected). Otherwise it is left alone.
- **Native wheels on Linux.** `LD_LIBRARY_PATH` exposes `libstdc++` and `zlib`, so wheels such as numpy work on NixOS.

## Customising

Pin a specific Python instead of the newest one:

```nix
python = pkgs.python313;
```

Add tools to the shell:

```nix
packages = [
  python
  pkgs.uv
  pkgs.ruff
];
```

Expose more native libraries for wheels that need them:

```nix
LD_LIBRARY_PATH = lib.makeLibraryPath [
  pkgs.stdenv.cc.cc.lib
  pkgs.zlib
  pkgs.libGL
];
```

Python libraries belong in `pyproject.toml` via `uv add`, not in the flake.

## Requirements

- Nix with flakes enabled
- direnv, ideally with [nix-direnv](https://github.com/nix-community/nix-direnv) for caching and GC roots

Without direnv: `nix develop`, then `uv venv && source .venv/bin/activate`.
