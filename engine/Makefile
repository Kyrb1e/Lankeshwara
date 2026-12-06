# Lankeshwara chess engine (derived from Patricia) -- build file.
#
#   make                 -> optimised AVX2+BMI2 build (portable to any modern x86-64 PC)
#   make ARCH=native     -> tuned for the build machine (-march=native)
#   make ARCH=avx512     -> AVX-512 build
#   make ARCH=popcnt     -> legacy build without AVX2/BMI2
#
# On Windows (MinGW-w64 / MSYS2 UCRT or MINGW64 shell):  mingw32-make   (or make)
# The result is ONE fully static executable (Lankeshwara.exe) with all three
# NNUE networks embedded through incbin -- nothing external has to be loaded.
#
# NOTE: run `make` from inside the `engine/` directory: the .incbin paths
# ("nets/*.nnue") are resolved relative to the working directory.

.PHONY: build default datagen clean check-nets aarch64 cross-aarch64 cross-aarch64-clang

EXE  := Lankeshwara
ARCH ?= avx2

CXX ?= g++
CC  ?= gcc
# make's built-in default for CXX/CC is "g++"/"cc"; keep GCC unless the user overrides.
ifeq ($(origin CXX), default)
  CXX := g++
endif
ifeq ($(origin CC), default)
  CC := gcc
endif

ifeq ($(ARCH),native)
  ARCHFLAGS := -march=native
else ifeq ($(ARCH),avx512)
  ARCHFLAGS := -mavx512f -mavx512bw -mavx512vl -mbmi2 -mpopcnt
else ifeq ($(ARCH),popcnt)
  ARCHFLAGS := -mpopcnt
else
  ARCHFLAGS := -mavx2 -mbmi -mbmi2 -mpopcnt -mfma
endif

COMMON    := -O3 $(ARCHFLAGS) -ffast-math -fno-finite-math-only -pipe -DNDEBUG
CXXFLAGS  := $(COMMON) -std=c++20 -pthread
CFLAGS    := $(COMMON) -std=gnu11
LDFLAGS   := -pthread -s

CXX_SRC := src/patricia.cpp
C_SRC   := src/fathom/src/tbprobe.c
OBJ_DIR := obj
OBJS    := $(OBJ_DIR)/patricia.o $(OBJ_DIR)/tbprobe.o

NETS := nets/fingolfin.nnue nets/finarfin.nnue nets/feanor.nnue

ifeq ($(OS), Windows_NT)
  SUFFIX  := .exe
  # Fully static: no libstdc++/libgcc/winpthread DLLs needed next to the exe.
  # (whole-archive winpthread is the usual fix for std::thread crashing in
  #  static MinGW builds)
  LDFLAGS += -static -static-libgcc -static-libstdc++ \
             -Wl,--whole-archive -lpthread -Wl,--no-whole-archive
  LDLIBS  :=
else
  SUFFIX  :=
  LDFLAGS += -static-libgcc -static-libstdc++
  ifneq ($(STATIC),0)
    LDFLAGS += -static
  endif
  LDLIBS  := -lm
endif

OUT := $(EXE)$(SUFFIX)

build: check-nets $(OUT)
default: build

check-nets:
	@for f in $(NETS); do \
	  if [ ! -f $$f ]; then echo "ERROR: missing network file $$f (run make from engine/)"; exit 1; fi; \
	done

$(OUT): $(OBJS)
	$(CXX) $(OBJS) $(LDFLAGS) -o $@ $(LDLIBS)

# patricia.cpp is a single translation unit; it must be rebuilt when any header
# or embedded network changes (incbin only reads the file at assemble time).
$(OBJ_DIR)/patricia.o: $(CXX_SRC) $(wildcard src/*.h) $(NETS) | $(OBJ_DIR)
	$(CXX) $(CXXFLAGS) -c $< -o $@

# g++ would compile .c files as C++, so the Fathom tablebase code goes through $(CC).
$(OBJ_DIR)/tbprobe.o: $(C_SRC) $(wildcard src/fathom/src/*.h) | $(OBJ_DIR)
	$(CC) $(CFLAGS) -c $< -o $@

$(OBJ_DIR):
	mkdir -p $(OBJ_DIR)

datagen: datagen/datagen.cpp
	$(CXX) $^ $(CXXFLAGS) -o data $(LDLIBS)

clean:
	rm -rf $(OBJ_DIR) $(OUT) $(EXE) data

# --- AArch64 targets kept from upstream Patricia ---------------------------
aarch64: CXX := clang++
aarch64: CXXFLAGS := -O3 -std=c++20 -ffast-math -mcpu=native -pthread -static-libstdc++ -static-libgcc
aarch64: $(CXX_SRC) $(C_SRC)
	$(CXX) $(CXXFLAGS) $(CXX_SRC) $(C_SRC) -o $(EXE)_aarch64$(SUFFIX) -lm

cross-aarch64: CROSS ?= aarch64-linux-gnu
cross-aarch64: $(CXX_SRC) $(C_SRC)
	$(CROSS)-g++ -O3 -std=c++20 -ffast-math -march=armv8-a -pthread -static -static-libstdc++ -static-libgcc $(CXX_SRC) -o $(EXE)_aarch64
