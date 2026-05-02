cmake_minimum_required(VERSION 3.14)
project(HybridInventoryManager LANGUAGES C CXX)

# Language standards
set(CMAKE_C_STANDARD   11)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_C_STANDARD_REQUIRED   ON)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Strict warnings
if(MSVC)
    add_compile_options(/W4)
else()
    add_compile_options(-Wall -Wextra -pedantic)
endif()

# Include directory
include_directories(include)

# ── C backend (compiled as C) ─────────────────────────────────────────────────
add_library(inventory_c STATIC src/inventory.c)
target_include_directories(inventory_c PUBLIC include)
set_target_properties(inventory_c PROPERTIES LINKER_LANGUAGE C)

# ── C++ frontend + main (compiled as C++) ─────────────────────────────────────
add_executable(inventory_manager
    src/InventoryManager.cpp
    src/main.cpp
)
target_include_directories(inventory_manager PRIVATE include)
target_link_libraries(inventory_manager PRIVATE inventory_c)

# ── Install rule (optional) ───────────────────────────────────────────────────
install(TARGETS inventory_manager DESTINATION bin)
