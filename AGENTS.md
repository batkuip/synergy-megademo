# Megademo Repo Notes

- Workspace contains multiple Atari ST demo parts as sibling folders, e.g. `Credits.ssd`, `Mainmenu.ssd`, `Rain.ssd`, `Pajaro.ssd`, `HARTBEAT.SSD`, `Crapman.ssd`, `Rapido.ssd`.
- Root currently contains `Tos_104.img`, a minimal `Brewfile`, and VS Code recommendations for `gigabates.m68k-lsp` and `gigabates.68kcounter`.
- Source files renamed to `.S` are still largely Turbo Assembler style, not generic 68k syntax.

# Credits.ssd

- Primary file is `Credits.ssd/CREDITS2.S`.
- `Credits.ssd/CREDITS2.SRC` is binary data, not readable source.
- `CREDITS2.S` depends on Turbo-style directives including `PART`, `>PART`, `PATH`, `OUTPUT`, `DEFAULT`, `IFNE/ENDC`, `BASE`, `REPT`, and `IBYTES`.
- It also assumes local asset files in `Credits.ssd` such as `CHINTMP2.CA1`, `TRACK2.BIN`, `TRACK_X.BIN`, `CM2_PLAY.BIN`, `DEAD.SNG`, `TINYFONT.BIN`, and others.
- The code is written as a standalone Atari executable with supervisor-mode setup and direct hardware access, so the target output should be a TOS `.PRG`, not a raw object file.

# Toolchain Direction

- Current working toolchain is repo-local `rmac` 2.4.12, downloaded by `scripts/install_rmac.sh` into `tools/vendor/rmac/`.
- `Credits.ssd/CREDITS2.S` has been updated into directly assembleable `rmac` syntax for the current toolchain.
- `just build-credits` assembles `Credits.ssd/CREDITS2.S` directly into `build/credits/CREDITS.PRG`.
- `just run-credits` launches Hatari with `Tos_104.img` in ST/68000 mode.
- `just smoke-credits` performs a non-interactive Hatari smoke run using `--benchmark --run-vbls 600`.
- Although the source comment documents a 4 MB-era `base_adr`, this `Credits.ssd` build bus-errors at the 4 MB boundary in Hatari and runs cleanly with 8 MB RAM, so the run wrapper defaults to `--memsize 8`.

# Recommended Next Step

- Apply the same translator/build pattern to the next demo part before trying to generalize everything at once.
- If a future part really needs STE mode, pair it with a STE-capable TOS image; `Tos_104.img` is limited to ST mode in Hatari.
