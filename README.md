# Synergy Megademo Workspace

This repository collects source and tooling for the Synergy Megademo demo parts, along with a small conversion pipeline that turns Turbo Assembler-flavoured sources into a form that `rmac` can assemble.

The current workflow keeps the original source files and the generated converted files side by side:

- `*.original.S` are the authoritative Turbo Assembler inputs.
- `*.converted.S` are generated build inputs for `rmac` and editor tooling.
- For migration or build-compatibility work, fix the converter and regenerate the converted files instead of patching the originals to satisfy the new assembler.

## Source Provenance

The sources in this repository are a snapshot from shortly before the original demo release. The final released demo may differ slightly, because some last-minute tuning and fixes were made on a different Atari and were not synced back into this source tree.

## Repo Layout

The workspace contains multiple demo parts as sibling folders, including:

- `Credits.ssd`
- `Mainmenu.ssd`
- `Pajaro.ssd`
- `Rain.ssd`
- `Crapman.ssd`
- `HARTBEAT.SSD`
- `Rapido.ssd/Himom`
- `Rapido.ssd/Logs`
- `Rapido.ssd/Polygon`

Build output goes to `build/`.

## Prerequisites

The repo currently expects:

- `python3`
- [`just`](https://github.com/casey/just)
- [`hatari`](https://hatari.tuxfamily.org/)
- `curl`
- `unzip`

On macOS, you can install the main host tools with [Homebrew](https://brew.sh/):

```sh
brew bundle
```

The assembler itself is bootstrapped into `tools/vendor/rmac/` by `scripts/install_rmac.sh`. The downloader currently targets macOS `arm64` and `x86_64`.

TOS ROM images are not included with the repo. Place your local ROM images in the repo root before running Hatari:

- `Tos_104.img` for normal ST runs
- `TOS_162.img` or `Tos_162.img` for the `polygon` STE run path

## Quick Start

If `just`, `hatari`, and a suitable TOS image are already in place, the shortest path is:

```sh
just run credits
```

`just run <demo>` builds the demo first if the output program is missing, and it also bootstraps the repo-local `rmac` binary on demand. You usually do not need to run the converter manually for a first run.

If you want to prefetch the repo-local assembler without launching Hatari, run:

```sh
just deps
```

Use `just build <demo>` if you only want the output program without launching Hatari:

```sh
just build credits
```

## Supported Demo Names

These names are accepted by the `just` commands and the helper scripts:

- `credits`
- `mainmenu`
- `pajaro`
- `rain`
- `crapman`
- `hartbeat`
- `himom`
- `logs`
- `polygon`

You can also pass an explicit source path to `just convert`, for example:

```sh
just convert Credits.ssd/CREDITS2.original.S
```

## Conversion Workflow

The converter lives at [`tools/convert_turboasm.py`](tools/convert_turboasm.py). It rewrites the Turbo Assembler syntax used in this repo into a shared syntax that `rmac` can assemble and the 68k language server can parse.

Important repo rules:

- Converted files are generated next to their originals as `<name>.converted.S`.
- Converted `incbin` paths stay relative to the owning demo directory.
- Assemble from the demo part directory context; the build scripts already do this.
- Preserve opcode-exact behaviour when changing the converter.
- Do not "fix" deliberate fault-based control flow during conversion.

Regenerate every checked-in converted source:

```sh
just convert-all
```

Run the converter directly:

```sh
python3 ./tools/convert_turboasm.py Credits.ssd/CREDITS2.original.S
```

## Build Commands

Build one demo:

```sh
just build credits
```

Build all demos:

```sh
just build-all
```

Build a raw `.SYN` image instead of a TOS `.PRG`:

```sh
just build credits 0
```

The `build` recipe forwards the second argument as the system mode:

- `1`: build a `.PRG` executable
- `0`: build a `.SYN` output

If `RMAC_WITH_SYMBOLS=1` is set, the build script uses `rmac -ps` for symbol output on `.PRG` builds.

## Running In Hatari

Normal runs use:

- `Tos_104.img`
- ST machine mode
- `--memsize 4`

Example:

```sh
just run credits
```

`polygon` is the special case:

- it switches Hatari to `ste`
- it prefers `TOS_162.img` or `Tos_162.img` when available

You can override the runtime with environment variables such as:

- `HATARI_TOS_IMAGE`
- `HATARI_MACHINE`
- `HATARI_MEMSIZE`
- `HATARI_EXTRA_ARGS`

Example:

```sh
HATARI_EXTRA_ARGS="--trace cpu_pairing" just run credits
```

## Current Status

- `crapman` is currently missing required files, so expect build or run failures until those assets are restored.
- `polygon` currently builds and starts, but it crashes partway through execution.

## Files Worth Knowing

- [`justfile`](justfile): top-level entry points
- [`scripts/install_rmac.sh`](scripts/install_rmac.sh): repo-local `rmac` bootstrap
- [`scripts/resolve_demo.sh`](scripts/resolve_demo.sh): maps demo names to source files and output names
- [`scripts/build_demo.sh`](scripts/build_demo.sh): conversion-aware assembler wrapper
- [`scripts/run_demo.sh`](scripts/run_demo.sh): Hatari launcher
- [`tools/test_convert_turboasm.py`](tools/test_convert_turboasm.py): converter regression tests
