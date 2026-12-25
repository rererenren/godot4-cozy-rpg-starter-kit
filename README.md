# Cozy RPG Starter Kit for Godot 4.3+

![Cozy RPG Starter Kit Preview](https://raw.githubusercontent.com/rererenren/godot4-cozy-rpg-starter-kit/main/preview_16x9.png)

A lightweight, zero-dependency, **MIT-licensed** Godot 4.3+ starter plugin providing six modular core systems for 2D Cozy RPGs, life sims, and top-down pixel-art games.

---

## Included Systems (`addons/cozy_rpg_starter/`)

| Module | Class | What It Does |
| :--- | :--- | :--- |
| **EventBus** | `CozyEventBus` | Auto-registered decoupled signal hub for dialogue, inventory, time phases, and camera shake. |
| **Dialogue Box** | `CozyDialogueBox` / `CozyDialogueLine` | BBCode-safe typewriter `PanelContainer` with skip-to-end, speaker portrait slot, pitch blip signal, and branching choice buttons. |
| **Inventory** | `CozyInventory` / `CozyItemData` | Typed stackable inventory `Resource` with slot cap, `add_item`/`remove_item`/`has_item`, and JSON-ready `to_dict()`/`from_dict()` save helpers. |
| **Pixel Camera** | `CozyPixelCamera` | Integer pixel-snapped smooth `Camera2D` with squared trauma screen shake. |
| **Day/Night Cycle** | `CozyDayNightCycle` | Smooth 24-hour Dawn / Day / Sunset / Night `CanvasModulate` tinting with `hour_changed` and `phase_changed` signals. |
| **Audio Pool** | `CozyAudioPool` | Lightweight polyphonic `AudioStreamPlayer` pool with random pitch variance for cozy UI & RPG sound effects. |

A runnable demo scene is included at `addons/cozy_rpg_starter/demo/cozy_rpg_demo.tscn`.

---

## Installation

### Option 1: Godot Asset Library (Recommended)
1. Open your **Godot 4.3+** project and click the **AssetLib** tab.
2. Search for **Cozy RPG Starter Kit** and click **Download -> Install**.
3. Enable **Cozy RPG Starter Kit** under `Project -> Project Settings -> Plugins`.

### Option 2: Manual Installation
1. Download the latest release or clone this repository.
2. Copy the `addons/cozy_rpg_starter/` folder into your project's `res://addons/` directory.
3. Enable the plugin in `Project -> Project Settings -> Plugins`.

---

## Quick Start

### 1. Triggering Typewriter Dialogue with Choices
```gdscript
var lines: Array[CozyDialogueLine] = [
    CozyDialogueLine.create(
        "Innkeeper Mira",
        "Welcome to [color=#ffd166]Maplebrook Village[/color]! Need supplies?",
        PackedStringArray(["Take 1 Healing Herb", "Just browsing"])
    ),
]
dialogue_box.start_dialogue(lines)
```

### 2. Stackable Inventory + JSON Save/Load
```gdscript
var inv := CozyInventory.new()
inv.add_item(&"healing_herb", 5)
var save_payload: Dictionary = inv.to_dict()

var loaded := CozyInventory.new()
loaded.from_dict(save_payload)
```

### 3. Pixel-Snapped Camera Trauma Shake
```gdscript
$CozyPixelCamera.add_trauma(0.5)
```

---

## Companion Books & 2D Cozy RPG Art Assets (Optional)

Want step-by-step architecture walkthroughs or matching 16x16/32x32 pixel art, 9-Slice UI, 224 RPG icons, 60 animated VFX flipbooks, and 76 WAV sound effects?

- **Book 1 (Kindle eBook — 🏆 #1 in Computer Games Programming on Amazon, FREE Dec 22–26 PST / Paperback $19.99)**:
  [Godot 4 2D Cozy RPG Development Handbook (Amazon)](https://www.amazon.com/dp/B0HX13RR53) | [6x9 Print Paperback](https://www.amazon.com/dp/B0HX4B5LY6)
- **Book 2 (+ 28 Drop-In Production GDScript 4.3+ Files)**:
  [Godot 4 2D Cozy RPG Systems Handbook: Dialogue, Quests, Save/Load & Farming (Gumroad)](https://rererenren.gumroad.com/l/godot4-cozy-rpg-systems-vol2)
- **Epic Games Fab Official Store (NOW LIVE — Unity `.unitypackage` + Raw Multi-Engine ZIP)**:
  [Cozy RPG Ultimate Bundle on itch.io (Winter Sale 2026 -35% OFF + v2.0 28-Script Pro Systems Kit!)](https://itch.io/s/238129/cozy-rpg-ultimate-asset-bundle)
- **Standalone 28-Script Pro Systems Kit (`project.godot` + Dialogue, Quests, Shops, Crafting, NPC Schedules & Save/Load)**:
  [Godot 4.3+ Cozy RPG Pro Systems Kit on Gumroad](https://rererenren.gumroad.com/l/godot4-cozy-rpg-systems-vol2)
- **Free Pixel Starter Art Pack ($0)**:
  [FREE Cozy RPG Village + Dungeon + Interiors Starter (itch.io)](https://reikasuzuki.itch.io/free-cozy-rpg-village-tileset-sample)
- **Complete 8-Pillar Cozy RPG Asset Bundle (964 Files — Tiles, Sprites, UI, 224 Icons, 60 VFX, 76 SFX)**:
  [Cozy RPG Complete 8-Pillar Bundle (itch.io)](https://itch.io/s/238129/cozy-rpg-8-pillar-bundle-tiles-sprites-ui-vfx-sfx)
- **Follow for New Free Godot 4 Releases & Sales**:
  [Subscribe on Gumroad](https://rererenren.gumroad.com/subscribe)

---

## Production Disclosure & License

- **License**: Released under the [MIT License](LICENSE) — free for personal and commercial Godot 4 projects.
- **Development Note**: Code architecture, documentation, and demo scenes were produced with AI-assisted software development and verified for Godot 4.3+ compatibility.
