# Lankeshwara (derived from Patricia)

Author: Mas Zahi — based on Patricia by Adam Kulju (see LICENSE).

## Build (one static executable, NNUE embedded)

Run from the `engine/` directory (the embedded nets are found relative to it):

    make                 # AVX2 + BMI2, portable to any modern x86-64 CPU
    make ARCH=native     # tuned for your own CPU
    make ARCH=avx512     # AVX-512 machines
    make ARCH=popcnt     # very old CPUs without AVX2

Windows: install MSYS2 (MINGW64 or UCRT64 shell) with `pacman -S mingw-w64-x86_64-gcc make`,
then run `make` in `engine/`. Output: `Lankeshwara.exe`, statically linked
(`-static`, libgcc/libstdc++/winpthread) with all three NNUE nets embedded via incbin.
Add `Lankeshwara.exe` to Arena via Engines > Install New Engine (UCI).

## UCI

    id name Lankeshwara
    id author Mas Zahi

Options: Hash, Threads, SyzygyPath, MultiPV, Skill_Level (1-21), Move_Overhead, UCI_Chess960,
**Contempt** (default 50, -100..150), **PawnStorm** (default 100, 0..200 %).

## Changes (all in engine/src)

search.h
- `pawn_storm()`  : bonus for our pawns on the files of / next to a *castled* enemy king
  (g/h file or a/b/c file on its first two ranks, no castling rights left), progressive on
  rank 4/5/6; extra for a pawn lever (can capture a shield pawn) or a ram (blocked by a
  shield pawn); extra for rooks/queens on semi-open/open files aimed at the king. Capped at 150 cp,
  scaled by remaining material and the `PawnStorm` option.
- `shield_compensation()` : asymmetric pawn shield — when our storm is strong (>=20 cp) and we are
  not worse than -100 cp, advanced pawns in front of our own king get a small offset (<=24 cp).
- `aggression_terms()` : combines the above (engine's own storm weighted 100 %, opponent's 60 %) and a
  small anti-simplification term: penalty for the engine per traded piece / queen trade, zero at
  full material, faded out when eval < -150 cp or > +150..300 cp. Scaled by `Contempt`.
- `contempt_draw_score()` : repetition and 50-move draws are no longer 0. For the engine they score
  -Contempt (x1.2 when ahead, tapering to 60 % in endgames, fading to 0 and then to a mild
  "accept the draw" (+20) when more than 150..300 cp of material down). Insufficient-material draws keep
  the original behaviour.

uci.h
- identity, new options, `setoption` parser that supports names/values with spaces (Windows paths),
  robust `position` (short FENs, illegal move guard), `quit` stops a running search first,
  `go infinite` / `go depth N` no longer overflow the time calculation, banner line removed.

engine/Makefile : GCC/MinGW friendly, static, AVX2/BMI2 default, tbprobe.c built with the C compiler.
