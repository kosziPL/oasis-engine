# Engine backlog

## HUD refactoring

- [ ] Move health icon ownership to `Character`.
  - Let each character create and provide its own `HealthIcon` when needed. `PlayState` should consume that instance.
  - When the health bar is extracted into `ui.hud.HealthBar`, move icon layout, health-dependent frames, and beat animations there.
  - Preserve support for multiple characters, character swaps, and the `Change Icon` event. Handle icon lifetime correctly when characters are replaced or destroyed.

## Further engine refactoring

- [ ] Review `AttachedSprite` and similar helper classes for consolidation into manager APIs.
- [ ] Introduce the custom easing system in `backend.tweak.tweens`, including stepped easing for pixel-stage tweens.
- [ ] Extract story-mode song queue management into a `QueueManager` with a static song queue.
- [ ] Extend `CutsceneHandler` with a cutscene queue supporting dialogue, video and custom scripted sequences.

## 2027 development roadmap

Split the architecture changes into several updates. The order below is a proposed sequence based on the dependencies between features.

### 1. Content packages and directory layout

- [x] Connect `ContentManager` and `PackageManager` to top-level package discovery and metadata consumers.
  - Support `package.json`, legacy `pack.json` and manifest-less content folders. Refresh the registry when packages change.
  - Supply metadata to the current Mods menu, title screen, week loading and global mod resolution through the package manager.
- [ ] Introduce child packs managed by a parent package.
  - Child packs have their own content, metadata and package identity.
  - Only the parent appears in the regular Mods menu. The parent controls the availability of its children, including conditional unlocks such as completing a particular week.
  - For Oasis, this allows older mods to be included as separate unlockable content packs within the main project.
- [ ] Reorganize package directories around their content types.
  - Move song charts, instrumental and vocal tracks, song-specific scripts and other per-song files into `songs/<song>/`.
  - Use `data/` for package-level definitions and scripts, including `events/`, `scripts/`, `notetypes/`, `stages/` and `characters/`.
  - Support separate directories for song variants as described in stage 4 of the roadmap.
  - Update asset resolution, week and song discovery, editors and script registration for the new layout.
- [ ] Decouple discovery of songs, charts, scripts and gameplay content from `assets/engine/`.
  - Reserve the engine directory for engine-owned resources. Discover vanilla FNF content through its own `funkin` package.
  - Resolve package content through its owning package ID, including content belonging to child packs.
- [x] Connect global package priority to `AssetManager`.
  - Populate `modPriority` from the enabled packages in `customList.txt`, refresh it when the Mods menu changes, and use it for asset fallback before engine assets.
- [ ] Complete the category-specific content priority system in `ContentPriority` and `AssetManager`.
  - Use `priorityRegistry` to assign a preferred package for each `ContentType`.
  - Support category-specific priorities for default characters, menu music, UI, backgrounds, sounds, fonts, note skins, note splashes, countdown, ratings, combo numbers and game-over music.
  - Integrate the priority rules with asset resolution, available packages and package ownership. Define consistent fallback behavior when preferred content is unavailable and persist the user's priority settings.
- [ ] Rebuild `ModsMenuState` around the package and priority managers.
  - Provide a new menu for browsing and enabling packages, changing their priority order and selecting preferred packages for individual content categories.
  - Display parent packages in the regular list and let parents manage their child packs and unlock conditions.
  - Read package metadata and update package state through the managers.

### 2. Package scripting and event API

- [ ] Complete `ScriptManager` as a common registry and loader for Lua and HScript.
  - Allow `.lua` and `.hx` files in the same directories. Use the file extension to select the interpreter and the directory to determine the script category.
  - Support package gameplay scripts, stages, events, note types, character scripts and scripts belonging to individual songs or variants.
  - Scope package gameplay scripts to their own content. Load the selected stage, song, characters and the event and note types referenced by the chart.
  - Use package-scoped definitions and create fresh interpreter instances for each gameplay session. Resolve a script's assets using its owning package.
  - Give HScript precedence when Lua and HScript files share the same logical script name and path within a package.
- [ ] Build a shared gameplay API around `FunkinHScript` that Lua can also use.
  - Support script lifecycle callbacks such as `create`, `update`, `beatHit` and `destroy` through the script manager.
  - Move script discovery and execution management out of `PlayState`.
  - Move the temporary vanilla week behavior into the `funkin` content package as the scripting API gains the required capabilities.
- [ ] Complete `EventsManager` with package-scoped event definitions and execution.
  - Keep event metadata, descriptions and parameter definitions in the registry so the Chart Editor can discover available events through the same API as gameplay.
  - Allow each event to declare up to ten parameters using an array of `EventValueDefinition` entries. Each parameter has its own label and value type.
  - Support strings, integers, floats, booleans and selections from a declared list, with appropriate defaults, bounds and numeric increments where applicable.
  - Generate labeled input controls in the Chart Editor from each event's parameter definitions. Use the same definitions to validate and store typed values and pass them to event handlers.
  - Use the declared parameter list for the new event API and generate editor controls without event-specific parameter helpers.
  - Retain the existing `value1` and `value2` event API for Lua compatibility. Investigate how Lua could also declare and consume the extended typed parameter list while preserving existing scripts.
  - Prepare event implementations before calculating early triggers or scheduling chart events.
  - Dispatch chart events to their corresponding handlers through the manager.
- [ ] Move achievements and credits to package-driven registries.
  - Provide a HScript `makeAchievement()` API with an ID, display name, icon, locked visibility and an unlock condition. Associate the definition with its package and resolve the icon from that package.
  - Evaluate achievement conditions through the gameplay API. Achievement and credits states consume their definitions from the respective managers.

### 3. Step-oriented chart format and musical timing

- [ ] Replace separate difficulty chart files with a single JSON chart for each song variant.
  - Store all difficulty charts together, with difficulty-specific notes and scroll speed.
  - Keep tempo, section definitions and global chart events shared across difficulties. Absorb the separate `events.json` into the chart's global event map.
  - Let the Chart Editor edit and switch between difficulties within one session. Discover available difficulties directly from the chart.
  - Plan migration of existing difficulty charts and event files to the new format, including conversion of note times from milliseconds to steps.
- [ ] Make steps the primary timing unit for chart notes and events.
  - Allow floating-point step positions for notes placed between grid lines. Store sustain durations in musical units so they can be resolved across tempo changes.
  - Define BPM changes at integer step positions. Derive playback times from the tempo map.
  - Use the same step-based timing when scheduling gameplay events and camera transitions.
- [ ] Integrate `DynamicStreamLoader` into the general chart-processing system.
  - Make incremental chart loading configurable through `ClientPrefs.streamChartLoading` and revisit the streaming strategy for the new step-oriented chart format.
- [ ] Retain sections as note groups with explicit time signatures.
  - Support numerator and denominator values and proper beat and measure counting for meters such as 3/4.
  - Allow explicitly shortened or extended sections independently of the musical meter. A custom 12-step section and a measure in 3/4 carry their own timing semantics.
  - Use sections to organize and identify notes in the editor while their positions are expressed in steps.
- [ ] Introduce section-local note IDs.
  - Assign a new local ID to each note placed in an editing session.
  - Recalculate IDs in a new editor session, ordered by step position and then by lane within the same row.
  - Use the section identity and local note ID together when identifying notes in gameplay. Let `PlayState` handle the runtime representation.
- [ ] Introduce `Timeculator` as a component of `Conductor` in `backend.core`.
  - Centralize musical time calculations using the active BPM and meter maps.
  - Provide bidirectional conversions between milliseconds and steps, beats and sections, retaining fractional positions where applicable.
  - Calculate the elapsed time between musical positions and the duration of a requested number of steps, beats or sections from a given starting position, including changes in tempo and meter along the interval.
  - Expose durations in seconds suitable for `FlxTween`, and make the conversion API available to gameplay, editors and scripts.
  - Use the common calculations throughout chart loading, note timing, beat tracking and event scheduling.

### 4. Local and linked song variants

- [ ] Introduce song variants as selectable versions of the same Freeplay entry.
  - Define local variants in separate song directories such as `songs/cocoa/normal/` and `songs/cocoa/erect/`.
  - Each variant has its own audio, chart, available difficulties, scripts and other song-specific resources. Support two or more variants.
  - Allow switching between available variants in Freeplay by double-tapping Tab.
- [ ] Support linked variants that reference songs or variants in child packs.
  - Let the parent song declare a reference to the source package, song and variant, with an optional unlock condition.
  - Make linked content selectable through the same Freeplay variant mechanism as local variants.
  - Resolve the linked variant's audio, charts, difficulties, scripts and other resources from the source package.
  - Support progression-based unlocks so a week completion can unlock a child pack or an individual linked variant. Preserve the unlocked state across sessions.

### 5. Camera management and musical tweens

- [ ] Extract camera management from `PlayState` into `CameraManager`.
  - Move character tracking, focus changes, camera offsets, zoom, split-screen cameras and camera transitions into the manager.
  - Give camera events and the Camera Editor a shared camera-control API, also accessible from HScript.
- [ ] Rebuild the entire Camera Editor.
  - Redesign the interface, timeline navigation, transition editing controls and playback preview around the new step-oriented charting system.
  - Use `CameraManager` to preview and edit camera movements, focus changes, zoom and easing. Keep the editor's camera behavior consistent with gameplay.
  - Provide a migration path for existing camera tracks.
- [ ] Integrate camera transitions with the `Timeculator` component of `Conductor`.
  - Let the Camera Editor express transition duration in steps, beats or sections.
  - Calculate tween duration at the transition's starting musical position, taking BPM changes and section meter into account.
  - Use the same timing and camera-control implementation in the editor preview, gameplay and scripts.
