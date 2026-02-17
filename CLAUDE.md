# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This repository contains three targets for playing the Shadowdark RPG:

- **ShadowdarkTracker** — macOS app for GMs to run combat encounters. Features a 3-pane UI (initiative list, combatant detail, combat log) with one-click dice rolling for fast combat.
- **ShadowdarkCharacter** — iOS app for players to manage their characters on iPhone/iPad. Tab-based UI (Character, Combat, Powers, Gear, History) with sheet-based dice rolling.
- **ShadowdarkKit** — Shared Swift framework used by both apps. Contains models, dice logic, coding utilities, and character import.

## Reference Material

- `Shadowdark_RPG_-_V4-9.pdf` — Shadowdark RPG rulebook (V4.9), use as reference for game rules and mechanics.
- `Shadowdark_Player_Quickstart_-_Digital.pdf` — Player quickstart guide.
- `Shadowdark_Game_Master_Quickstart_-_Digital.pdf` — GM quickstart guide.

## Build & Run

```bash
xcodegen generate        # Generate .xcodeproj from project.yml (required after adding/removing files)

# macOS encounter tracker
xcodebuild -scheme ShadowdarkTracker -configuration Debug build

# iOS character sheet
xcodebuild -scheme ShadowdarkCharacter -configuration Debug -destination 'generic/platform=iOS' build
```

Or open `ShadowdarkTracker.xcodeproj` in Xcode and build/run either scheme.

Requires: macOS 15.0+, iOS 18.0+, Swift 6, Xcode 16+, xcodegen (`brew install xcodegen`).

## Architecture

### ShadowdarkKit (shared framework)

- Cross-platform framework (macOS + iOS)
- **Models**: `PlayerCharacter`, `DiceExpression`, `Attack`, `Spell`, `Talent`, `GearItem`, `Condition`, `AbilityScores`, `RollLogEntry`, `RollMode`, etc.
- **Dice**: `DiceParser` parses notation like "2d6+3" into `DiceExpression`. `DiceRoller` handles rolls with advantage/disadvantage.
- **Coding**: `ShadowdarkCoder` for serialization.
- **Import**: `ShadowdarklingsImporter` for importing characters from external tools.
- **Concurrency**: `DiceParser.pattern` uses `nonisolated(unsafe)` for the static regex.

### ShadowdarkTracker (macOS)

- **Platform**: macOS 15+, Swift 6 with strict concurrency
- **State management**: `@Observable` pattern (not ObservableObject), injected via `.environment(manager)`
- **Layout**: `HSplitView` for 3-pane UI (not NavigationSplitView — all panes always visible)
- **Persistence**: JSON Codable files in `~/Documents/ShadowdarkTracker/` with custom extensions (.sdenc, .sdparty, .sdtemplate)
- **File dialogs**: `NSSavePanel`/`NSOpenPanel` for encounter save/load (requires `@MainActor`)
- **Combat log**: All game actions (damage, healing, conditions, turns, rolls) are logged as typed `CombatLogEvent` entries, not just dice rolls.
- **Models**: Single unified `Combatant` struct for PCs, monsters, and NPCs (distinguished by `CombatantKind`). PCs are lightweight; monsters/NPCs carry full stat blocks.
- **Toolbar**: Toolbar buttons and sheet state live in `ContentView.swift`, not in a separate toolbar struct. `EncounterToolbar.swift` only contains `AddCombatantSheet`.

### ShadowdarkCharacter (iOS)

- **Platform**: iOS 18+, Swift 6 with strict concurrency
- **State management**: `@Observable` `CharacterStore` injected via `.environment(store)`
- **Layout**: `TabView` with 5 tabs (Character, Combat, Powers, Gear, History). Character list uses `NavigationStack`.
- **Persistence**: JSON Codable files via `CharacterStore`.
- **Rolling**: Sheet-based UI via `ActiveSheet` enum. Roll results use `RollResult`/`RollDetail` (local view types), logged as `RollLogEntry`/`RollDetailEntry` (from ShadowdarkKit). Sheets support Luck Token re-rolls.
- **Sheets**: `AbilityCheckSheet`, `AttackRollSheet`, `SpellCastSheet`, `QuickRollSheet`, `RollResultSheet` — all follow the same pattern (configure, roll, show result, optional luck re-roll).

## Key Conventions

- **Fonts**: Each app has its own `AppFont` enum (`Views/Shared/AppFont.swift`) — never use Apple semantic fonts (.caption, .body, etc.) directly. Minimum size is 13pt.
- **SF Symbols**: Always use [SFSafeSymbols](https://github.com/SFSafeSymbols/SFSafeSymbols) for compile-time safety — never use raw strings like `Image(systemName: "star.fill")`. Use the typed API instead: `Image(systemSymbol: .starFill)`, `Label(_:systemSymbol:)`, `Button(_:systemSymbol:)`. For APIs without SFSafeSymbols extensions (e.g. `ContentUnavailableView`, `Tab`), use `SFSymbol.foo.rawValue` to get the string.
- **Dice**: `DiceParser` and `DiceRoller` live in ShadowdarkKit and are shared by both apps.
- **Project config**: `project.yml` (xcodegen) is the source of truth for the Xcode project. Regenerate with `xcodegen generate` after adding/removing files.
- **Concurrency**: `FileService.saveEncounter`/`loadEncounter` are `@MainActor` (they use NSSavePanel). `EncounterManager` methods calling them must also be `@MainActor`.

## Project Structure

```
shadowdark/
├── CLAUDE.md
├── README.md
├── project.yml                         # xcodegen config (source of truth)
├── ShadowdarkTracker.xcodeproj/        # Generated by xcodegen (gitignored)
├── ShadowdarkKit/                      # Shared framework (macOS + iOS)
│   ├── Models/                         # PlayerCharacter, Attack, Spell, Condition, etc.
│   ├── Dice/                           # DiceParser, DiceRoller
│   ├── Coding/                         # ShadowdarkCoder
│   └── Import/                         # ShadowdarklingsImporter
├── ShadowdarkTracker/                  # macOS encounter tracker
│   ├── ShadowdarkTrackerApp.swift
│   ├── Models/                         # Tracker-specific models (Combatant, CombatLogEntry)
│   ├── Services/                       # FileService, PartyStore, TemplateStore
│   ├── State/                          # EncounterManager (@Observable)
│   └── Views/
│       ├── ContentView.swift           # HSplitView root + toolbar
│       ├── Initiative/                 # Left pane
│       ├── Detail/                     # Center pane (PC/Monster views)
│       ├── RollLog/                    # Right pane (combat log + dice roller)
│       ├── Shared/                     # AppFont, HPBar, ConditionBadges, etc.
│       ├── Toolbar/                    # AddCombatantSheet
│       └── Library/                    # Party picker, template library/editor
├── ShadowdarkCharacter/                # iOS character sheet
│   ├── ShadowdarkCharacterApp.swift
│   ├── State/                          # CharacterStore (@Observable)
│   └── Views/
│       ├── CharacterListView.swift     # Character list
│       ├── CharacterSheetView.swift    # TabView root + ActiveSheet routing
│       ├── Sections/                   # Tab content (Identity, Combat, Talents, Spells, Gear, RollLog)
│       └── Shared/                     # AppFont, roll sheets (AbilityCheck, Attack, SpellCast, QuickRoll, RollResult)
├── ShadowdarkKitTests/                 # Unit tests for shared framework
└── Shadowdark_RPG_-_V4-9.pdf          # Reference rulebook
```
