# Engine backlog

## HUD refactoring

- [ ] Move health icon ownership to `Character`.
  - Let each character create and provide its own `HealthIcon` when needed. `PlayState` should consume that instance.
  - When the health bar is extracted into `ui.hud.HealthBar`, move icon layout, health-dependent frames, and beat animations there.
  - Preserve support for multiple characters, character swaps, and the `Change Icon` event. Handle icon lifetime correctly when characters are replaced or destroyed.
