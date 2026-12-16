# THREAD & ART — Game Design Document (GDD)
**Version:** 1.0 (MVP — First Playable Build)  
**Platform:** Android-First (Portrait 9:16, 1080×1920 reference)  
**Engine:** Godot 4.x (GDScript, Lightweight 2D Renderer)  
**Monetization & Privacy:** Zero ads, zero analytics, offline-first, no login, no forced purchases.

---

## 1. Vision & Art Direction

**THREAD & ART** is a cozy, tactile 2D hybrid yarn-sorting and knitted-artwork unraveling puzzle game.

### Art Style
- **Knitted Yarn Artwork:** Illustrations are rendered with visible V-shaped stockinette knit stitch textures, soft yarn fibers, and warm cozy outlines.
- **Vibrant & Cozy Palette:** Warm cream wool backdrop (`#FDF6EC`), soft felt trays (`#F2E2CE`), and vibrant saturated yarn tones (Tangerine Orange, Deep Ginger Amber, Soft Cream, Cozy Teal, Rose Pink).
- **Rounded Yarn Balls:** Tactile spherical yarn balls with overlapping curved thread wraps, soft drop shadows, subtle squash-and-stretch feedback on tap, and high-contrast remaining-quantity badges.

---

## 2. Core Gameplay Loop (Unravel Artwork → Wind Yarn Balls)

Each level presents a **fully knitted, colorful illustration** divided into interconnected **artwork regions** arranged in an unraveling dependency graph (DAG), **3 temporary storage slots**, and a tray of **empty yarn spools** waiting to be wound into plump yarn balls.

1. **Tap Exposed Regions on the Artwork:** The knitted cat starts fully vibrant and colored. Regions whose outer dependencies are unraveled are **currently exposed** and highlighted with a soft glow and remaining-stitch badge.
2. **Partial Unraveling:**
   - Tapping an exposed region on the artwork unravels a configured `batch_size` (e.g., `3` stitches) with an animated flying yarn strand.
   - If the region's remaining yarn is less than `batch_size`, only the remaining amount is unraveled (`unraveled = min(batch_size, region.remaining)`).
   - Quantities never go below `0`, and the artwork visibly unravels stitch-by-stitch toward the cozy woven canvas underneath.
3. **Deterministic Winding & Storage Resolution:**
   - **Direct Winding (Valid):** If one of the active yarn spools (`active_winding_slots = 2`) matches the unraveled color, the yarn winds directly onto that spool, growing it from an empty core into a full rounded yarn ball. Completing a spool unlocks the next spool in the basket.
   - **Temporary Storage (Valid):** If no active spool currently wants that color, the unraveled yarn is placed into one of the **3 temporary storage slots** (0 lives lost), letting the player uncover deeper layers on the artwork.
   - **Storage Overflow (Invalid — Costs 1 Life):** If no active spool wants the color and all 3 storage slots are full, the move is rejected atomically without mutating state and **1 life is deducted**.
4. **Draining Storage Slots:**
   - When a matching yarn spool becomes active, the storage slot pulses with **"TAP TO USE"**. Tapping it winds the stored yarn onto the spool and frees the slot immediately.
   - Tapping a storage slot whose color has no active spool is an **invalid move** (**-1 life**).

---

## 3. Systems Specification

### 3.1 Partial Yarn Collection
- Configurable per level: `batch_size`, yarn ball list (`id`, `color`, `quantity`), and region requirements (`id`, `color`, `required`, `depends_on`).
- Every yarn ball displays its live remaining quantity.
- Depleted balls (`remaining == 0`) visually collapse/fade and ignore taps (no unfair penalty).

### 3.2 Lives System
- Every level begins with **3 lives** (`max_lives = 3`).
- Valid moves never consume lives.
- Invalid moves (storage overflow when buffering an unavailable color, tapping a locked color in strict challenge mode, or tapping an unmatchable storage slot) deduct **1 life**.
- Temporarily unavailable colors do **not** automatically cost a life unless `level_rules.strict_color_mode` is explicitly enabled.
- Reaching `0` lives triggers the **Game Over** screen with a **Restart Level** button that completely resets yarn balls, regions, storage slots, and lives.

### 3.3 Temporary Storage System (3 Slots)
- Exactly **3 slots** in the MVP.
- Each slot tracks `{ color_id, quantity, capacity }`.
- Overflow is strictly prevented before state mutation.
- A slot becomes empty/available again as soon as its stored yarn is drained into matching exposed artwork regions.
- Impossible state prevention: Invalid moves never mutate state, and direct artwork matches never require a free storage slot—so a full storage tray can always be cleared by completing exposed artwork regions first.

### 3.4 Puzzle Solvability Validation
- Level 1 is hand-crafted (no random generation).
- `PuzzleSolver.validate_level_solvability(level_data)` performs:
  1. **Color Conservation Check:** Total yarn ball quantity per color equals total artwork region requirement per color.
  2. **DAG Acyclicity Check:** Verifies region `depends_on` graph has no cycles or missing references.
  3. **Deterministic State-Space Search:** Simulates valid moves (direct unraveling + storage buffering/draining) to confirm a guaranteed winning path exists without losing a life.

### 3.5 Mixed Difficulty Architecture (Future-Ready)
Level JSON files declare a `level_type` and `modifiers` block:
- **`designed` (Standard Levels):** Hand-configured levels with known solutions and gradually increasing region depth, color count, and batch sizes.
- **`special_challenge` (Future Expansion):** Supports optional rule hooks already modeled in `LevelManager` and `PuzzleSolver`:
  - `move_limit` (integer, `0` = unlimited)
  - `strict_color_mode` (boolean, tapping unavailable color directly costs a life)
  - `locked_slots` (number of initially locked storage slots)
  - `special_yarn_mechanics` (array of tags for future multi-color/frozen yarn)

---

## 4. First Playable Level — "Cozy Orange Cat" (Level 1)

- **Artwork:** Original cute, vibrant knitted orange tabby cat sitting upright with teal collar, rose nose & inner ears, cream paws/muzzle/belly, amber stripes, and orange body/head/tail.
- **Colors (5):** `orange`, `cream`, `amber`, `teal`, `rose`.
- **Yarn Balls (7):** Multiple balls including `orange` (9 + 9), `cream` (6 + 5), `teal` (6), `rose` (5), `amber` (6). Total = 46 stitches.
- **Batch Size:** `3` (quantities of `5` on `rose` and `cream` naturally showcase partial collection: `3` then `2`).
- **Storage Slots:** `3` (capacity `6` each).
- **Lives:** `3`.

---

## 5. Scene Hierarchy & Modular Architecture

### Scene Hierarchy
```text
Main.tscn (Control — Root responsive container)
├── Background (ColorRect + KnittedPattern)
├── SafeAreaMargin (MarginContainer — Android safe margins)
│   └── RootVBox (VBoxContainer)
│       ├── TopBar (HBoxContainer)
│       │   ├── LevelLabel (Label)
│       │   ├── ProgressBar + ProgressLabel
│       │   ├── LivesContainer (HBoxContainer — 3 Heart Icons)
│       │   └── PauseButton (Button — large touch target)
│       ├── ArtworkStage (PanelContainer — expands)
│       │   ├── ArtworkRenderer (Control — custom knitted cat renderer)
│       │   └── FeedbackToast (Label — animated move feedback)
│       ├── StorageSection (PanelContainer)
│       │   └── StorageSlotsRow (HBoxContainer — 3 StorageSlot buttons)
│       └── YarnTraySection (PanelContainer)
│           └── YarnBallsGrid (GridContainer / HFlowContainer — YarnBall buttons)
├── PauseOverlay (CanvasLayer / Panel — Resume & Restart)
├── GameOverScreen (Control — Clear failure message + Restart Level button)
└── LevelCompleteScreen (Control — Completed Cat Preview, 3-Star Rating, Gallery Reward, Next Level / Replay)
```

### Modular GDScript Classes (`scripts/`)
- `core/game_manager.gd` (`GameManager`)
- `core/level_manager.gd` (`LevelManager`)
- `core/yarn_manager.gd` (`YarnManager`)
- `core/puzzle_solver.gd` (`PuzzleSolver`)
- `core/storage_manager.gd` (`StorageManager`)
- `core/life_manager.gd` (`LifeManager`)
- `core/save_manager.gd` (`SaveManager`)
- `artwork/artwork_renderer.gd` (`ArtworkRenderer`)
- `ui/yarn_ball_button.gd` (`YarnBallButton`)
- `ui/storage_slot_view.gd` (`StorageSlotView`)
- `ui/main_controller.gd` (`MainController`)
- `ui/game_over_screen.gd` (`GameOverScreen`)
- `ui/level_complete_screen.gd` (`LevelCompleteScreen`)
- `ui/pause_overlay.gd` (`PauseOverlay`)
