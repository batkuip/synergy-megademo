# Megademo Repo Notes

- Workspace contains multiple Atari ST demo parts as sibling folders, e.g. `Credits.ssd`, `Mainmenu.ssd`, `Rain.ssd`, `Pajaro.ssd`, `HARTBEAT.SSD`, `Crapman.ssd`, `Rapido.ssd`.
- Root currently contains `Tos_104.img`, a minimal `Brewfile`, and VS Code recommendations for `gigabates.m68k-lsp` and `gigabates.68kcounter`.
- Source files renamed to `.S` are still largely Turbo Assembler style, not generic 68k syntax.
- Repo-local converter `tools/convert_turboasm.py` rewrites the TurboAsm-flavoured `.S` files into a shared assembler syntax that `rmac` can build and the 68k LSP can parse.
- `*.original.S` files are source-of-truth inputs and must not be edited for migration/build work; required changes must be implemented in the converter or conversion pipeline, then regenerated into `*.converted.S`.
- `just convert <path/to/file.S>` writes the converted file next to the source as `<name>.converted.S`.
- Converted `incbin` paths are emitted relative to the demo part directory, so builds are expected to run from within that part's folder scope rather than from the converted file's output path.

# Credits.ssd

- Primary original source is `Credits.ssd/CREDITS2.original.S`.
- Generated build source is `Credits.ssd/CREDITS2.converted.S`.
- `Credits.ssd/CREDITS2.SRC` is binary data, not readable source.
- `CREDITS2.original.S` depends on Turbo-style directives including `PART`, `>PART`, `PATH`, `OUTPUT`, `DEFAULT`, `IFNE/ENDC`, `BASE`, `REPT`, and `IBYTES`.
- It also assumes local asset files in `Credits.ssd` such as `CHINTMP2.CA1`, `TRACK2.BIN`, `TRACK_X.BIN`, `CM2_PLAY.BIN`, `DEAD.SNG`, `TINYFONT.BIN`, and others.
- The code is written as a standalone Atari executable with supervisor-mode setup and direct hardware access, so the target output should be a TOS `.PRG`, not a raw object file.

# Toolchain Direction

- Current working toolchain is repo-local `rmac` 2.4.12, downloaded by `scripts/install_rmac.sh` into `tools/vendor/rmac/`.
- Use `python3 ./tools/convert_turboasm.py <part>/<file>.original.S` or `just convert <demo-name>` / `just convert <part>/<file>.original.S` to regenerate a converted source file.
- The converter rewrites `IFNE`/`IFEQ`/`ENDC` to `if`/`else`/`endif`, strips TurboAsm-only `PART`/`PATH` bookkeeping, lowers the `BASE` patterns used in this repo, and converts `IBYTES` to `incbin`.
- Converter changes must preserve opcode-exact output: the assembled `.PRG` from `*.converted.S` must match the original program's behavior without opcode substitutions or instruction-sequence changes.
- Do not "fix" deliberate fault-based flow control during conversion; some demos rely on address errors for branching, so faulting behavior and the instruction layout that triggers it must be preserved.
- `just convert-all` regenerates every demo's checked-in `*.converted.S`.
- Converted files are intentionally side-by-side with the original source, for example `Credits.ssd/CREDITS2.converted.S`.
- Assemble converted files from the owning demo directory so local asset references like `incbin "TRACK_X.BIN"` stay valid.
- `just build <demo>` assembles the checked-in `<demo>.converted.S` source into `build/*.PRG`.
- `just run credits` launches Hatari with `Tos_104.img` in ST/68000 mode.
- `just smoke credits` performs a non-interactive Hatari smoke run using `--benchmark --run-vbls 600`.
- Hatari ST runs should stay within the platform's 4 MB RAM limit, so shared run tooling defaults to `--memsize 4` for all demos unless a wrapper overrides it.

# Recommended Next Step

- Apply the same translator/build pattern to the next demo part before trying to generalize everything at once.
- If a future part really needs STE mode, pair it with a STE-capable TOS image; `Tos_104.img` is limited to ST mode in Hatari.
