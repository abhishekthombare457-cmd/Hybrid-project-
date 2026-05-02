# Hybrid Inventory Manager

A console-based inventory manager where the **data layer is written in C** (structs + binary file I/O) and the **UI/logic layer is written in C++** (class, STL).  Data persists across restarts in `inventory.dat`.

---

## Project Structure

```
HybridInventoryManager/
├── include/
│   ├── inventory.h          # C struct + C function declarations (shared header)
│   └── InventoryManager.h   # C++ class declaration
├── src/
│   ├── inventory.c          # C backend  – fread/fwrite/fseek binary I/O
│   ├── InventoryManager.cpp # C++ layer  – menu, input validation, STL
│   └── main.cpp             # Entry point
├── Makefile
├── CMakeLists.txt
└── README.md
```

---

## Build & Run

### Option A – Make (recommended on Linux / macOS)

```bash
# Build
make

# Run
./inventory_manager

# Build + run in one step
make run

# Clean artefacts (including inventory.dat)
make clean
```

### Option B – CMake

```bash
mkdir build && cd build
cmake ..
cmake --build .
./inventory_manager
```

### Requirements

| Tool | Minimum version |
|------|----------------|
| gcc  | 7+ (C11)       |
| g++  | 7+ (C++17)     |
| make | 3.81+          |
| cmake| 3.14+ *(optional)* |

---

## Features

| # | Menu Option | Description |
|---|-------------|-------------|
| 1 | Add item    | Insert a new record with a unique positive ID |
| 2 | View item   | Look up one record by ID |
| 3 | Update item | Overwrite name / qty / price of an existing record |
| 4 | Delete item | Soft-delete (marks `is_deleted=1`; record stays in file) |
| 5 | List all    | Show all active records sorted by ID (uses `std::sort`) |
| 6 | Exit        | Quit the program |

---

## Input Validation Rules

- **ID** – must be a positive integer (> 0); duplicates are rejected at insert time.
- **Quantity** – must be ≥ 0.
- **Price** – must be ≥ 0.0.
- **Name** – must not be blank (leading/trailing whitespace is stripped).
- On invalid input the program shows an error message and re-prompts (no crash, no undefined behaviour).

---

## Design Notes

### C backend (`inventory.c`)
- Uses a **fixed-size binary file** (`inventory.dat`).  Each record is exactly `sizeof(Item)` bytes.
- `add_item`   → scans for duplicate ID, then `fwrite` appends.
- `get_item`   → sequential scan with `fread`, skips deleted records.
- `update_item`→ locates the record with `fseek`, rewrites it in place.
- `delete_item`→ locates the record, sets `is_deleted = 1`, rewrites in place.
- `list_items` → fills a caller-supplied buffer with active records; returns count.

### C++ layer (`InventoryManager.cpp`)
- `InventoryManager` class wraps all five C functions.
- **STL #1** – `std::vector<Item>` holds the temporary listing buffer returned by `list_items`.
- **STL #2** – `std::sort` sorts the vector by `id` before printing.
- Input helpers loop until valid data is entered, preventing `std::cin` failures from propagating.

---

## Test Cases

1. **Persistence after restart**
   - Added items 1 (Widget, qty 10, $2.99), 2 (Gadget, qty 5, $14.50), 3 (Doohickey, qty 0, $0.99).  
   - Exited the program. Re-launched. Chose *List all* → all three items appeared correctly.

2. **Duplicate ID rejected**
   - Tried to add item with ID 1 while item 1 already existed.  
   - Program printed `[✗] Failed – ID 1 may already exist.` and did not overwrite.

3. **Update survives restart**
   - Updated item 2 (Gadget) to qty 20, price $19.99.  
   - Exited, re-launched, viewed item 2 → new values were shown.

4. **Soft delete hides item**
   - Deleted item 3 (Doohickey).  
   - *List all* showed only items 1 and 2.  
   - *View item 3* printed `not found or deleted`.

5. **Invalid input handling**
   - Entered `-5` for ID → re-prompted.  
   - Entered blank name → re-prompted.  
   - Entered `-1` for quantity → re-prompted.  
   - Program never crashed; accepted correct values on subsequent attempts.
