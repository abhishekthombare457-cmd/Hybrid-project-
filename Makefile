# ─────────────────────────────────────────────────────────────────────────────
#  Hybrid Inventory Manager – Makefile
#
#  Rules:
#    make          – build the executable
#    make clean    – remove build artefacts
#    make run      – build and run
#
#  Compilation model:
#    inventory.c       → compiled as C   (CC  / CFLAGS)
#    InventoryManager.cpp, main.cpp → compiled as C++ (CXX / CXXFLAGS)
#    All object files  → linked by the C++ linker (CXX)
# ─────────────────────────────────────────────────────────────────────────────

CC      := gcc
CXX     := g++
CFLAGS  := -std=c11   -Wall -Wextra -pedantic -Iinclude
CXXFLAGS:= -std=c++17 -Wall -Wextra -pedantic -Iinclude

TARGET  := inventory_manager
BUILDDIR:= build

# Source files
C_SRCS   := src/inventory.c
CXX_SRCS := src/InventoryManager.cpp src/main.cpp

# Object files (placed in build/)
C_OBJS   := $(patsubst src/%.c,   $(BUILDDIR)/%.o, $(C_SRCS))
CXX_OBJS := $(patsubst src/%.cpp, $(BUILDDIR)/%.o, $(CXX_SRCS))
ALL_OBJS := $(C_OBJS) $(CXX_OBJS)

# ── Default target ────────────────────────────────────────────────────────────
.PHONY: all clean run

all: $(BUILDDIR) $(TARGET)

$(BUILDDIR):
	mkdir -p $(BUILDDIR)

# Link – use g++ so the C++ runtime is pulled in automatically
$(TARGET): $(ALL_OBJS)
	$(CXX) $(CXXFLAGS) -o $@ $^
	@echo "Build successful → ./$(TARGET)"

# Compile C sources
$(BUILDDIR)/%.o: src/%.c | $(BUILDDIR)
	$(CC) $(CFLAGS) -c $< -o $@

# Compile C++ sources
$(BUILDDIR)/%.o: src/%.cpp | $(BUILDDIR)
	$(CXX) $(CXXFLAGS) -c $< -o $@

clean:
	rm -rf $(BUILDDIR) $(TARGET) inventory.dat

run: all
	./$(TARGET)
