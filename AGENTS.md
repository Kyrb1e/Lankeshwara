# Repository guide for coding agents

## Project shape

The repository root contains the project documentation and build script. The Lankeshwara UCI chess engine and its build files are in `engine/`. The engine is derived from Patricia; preserve the upstream license and attribution in `LICENSE` when changing or redistributing inherited code. The engine is mostly a single C++ translation unit (`engine/src/patricia.cpp`) assembled from headers. Syzygy probing is the C source `engine/src/fathom/src/tbprobe.c`.

Read `README.md` for the user-facing overview and `LANKESHWARA.md` for build details and the current list of Lankeshwara-specific changes. Keep those documents aligned when public behavior, options, supported builds, or documented commands change.

## Where to make changes

- UCI commands, options, and input parsing: `engine/src/uci.h`.
- Board representation, FEN setup, move application, legality, and UCI move formatting: `position.h` and `defs.h`.
- Legal and pseudo-legal move generation: `movegen.h` and `bitboard.h`.
- Search, evaluation terms, draw handling, and search heuristics: `search.h`.
- Move ordering: `movepick.h`.
- Search limits and timing: `tm.h` and the `go` handling in `uci.h`.
- NNUE loading, incremental accumulator updates, and inference: `nnue.h`; network binaries are in `engine/nets/` and are embedded by the assembler include in the build.
- Shared per-thread state, transposition table, and synchronization: `utils.h`.
- Tablebase implementation: `engine/src/fathom/` (upstream component; see its README and license).
- Startup, `bench`, and `perft` entry points: `patricia.cpp` and `uci.h`.

Headers define functions and globals directly and are included into one translation unit. Avoid adding a second translation unit that includes these definitions without first addressing linkage/ODR implications. The Makefile compiles Fathom separately as C.

## Implementation practices

- Follow the existing C++20 style and keep changes focused on the requested behavior.
- Preserve the UCI protocol: protocol output goes to stdout; diagnostics belong on stderr. Do not add startup banners or unsolicited output.
- Keep UCI option names, defaults, bounds, and descriptions consistent between the parser and the `uci` response.
- Position and move changes must keep board arrays, bitboards, hashes, material, castling/en-passant state, and NNUE state consistent. Inspect make/unmake and incremental update paths before changing position data.
- Search changes should account for root and interior nodes, both colors, terminal positions, repetition/50-move draws, stop requests, and multi-threaded search where relevant.
- Treat the embedded NNUE files and upstream Fathom code as data/vendor inputs. Do not regenerate, replace, or reformat them as part of unrelated work.
- Do not claim a chess-strength improvement without reproducible match or benchmark evidence. Explain what was measured and under which settings.
- Update documentation when behavior, UCI options, build requirements, or user-facing commands change. Do not keep stale feature claims in `LANKESHWARA.md`.

## Build and verification

Run build commands from `engine/` unless a command explicitly says otherwise. The Makefile expects network files under `nets/` relative to that working directory.

- Build: `make` (default AVX2/BMI2), or choose `ARCH=native`, `ARCH=avx512`, or `ARCH=popcnt` for the target CPU.
- Windows helper: run `build_windows.bat` from Windows; it uses MSYS2/MinGW and builds the AVX2 target by default. Pass `popcnt` for older CPUs without AVX2/BMI2.
- Perft smoke check: `./Lankeshwara perft 4` (Windows: `Lankeshwara.exe perft 4`). The standard initial-position depth-4 total should be 197281; the current command prints per-root-move counts, so sum them or use an available UCI `perft 4` command and inspect its total.
- UCI smoke check: run the executable and send `uci`, `isready`, `position startpos`, `go depth 5`, then `quit`; confirm `uciok`, `readyok`, and a final `bestmove`.
- Search benchmark: `./Lankeshwara bench` runs the built-in fixed-position benchmark. Compare node counts/NPS only with the same build flags, machine, and settings.

Do not run tests or benchmarks unless the task asks for verification or making that evidence is necessary to complete the requested change. If a compiler or platform is unavailable, state that instead of implying the build passed. Include the exact command and outcome in the handoff for any checks you do run.

## Change handoff

When finishing an implementation, report:

1. The behavior changed and the files that contain it.
2. Any assumptions or user-visible behavior changes, including UCI option effects.
3. Commands run and their results; distinguish builds, protocol checks, perft, and strength tests.
4. Any known limitations or follow-up work that affects safe use.
