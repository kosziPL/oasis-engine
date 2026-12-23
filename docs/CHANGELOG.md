# 🌴 Oasis Engine - Changelog for v0.3
**Released on:** 
---

# Technical debt repayment update

## Yoyoyo. That's another update of this peak engine! After last time I realized that agentic coding isn't that cruel. If you're actually using this with any percent of your brain it can't only make a actual slop code, but yeah, u need to be specific and giving something more than just 'make mee some code no mistakes'. So, in this update I locked into make this shit work better, make some new API, make refactor of source code classes and more. Something more u can read below.

### Added

- Added pixelized ease effect into rates and combo in pixel stages
- You can now set a negative offset in `Adjust Delay And Combo` menu.

### Changed

- Moved and segregated files in packages
- Started repaying this technical debt. I mean I'm trying to separate ton of logic into backend.
- Creating and applying backend's managers logic. These managers are API-driven with callbacks and such cool stuff which UI will just collect instead of being manager and data displayer at one time
- Brought back into global mod priority asset loading system instead of priority.json system because it was a big mistake

### Fixed

- Week 7 cutscene desync and sprite... offsets
- Background girls on `Roses` now displays correct (mad) expression

### Known Issues

- Because of global mod asset loading, assets what are overriding (for example boyfriend skin or icon) and becoming from mods that are higher on list, may be shown in songs from other packs. I'm working on the priority system, so it might be outdated for some time. 

# There's much, much more things across me to do... So, this update couldn't be such a feature-packed update, but there I'm working on the very foundations of Psych Engine trying to do everything less painful, easier, and architectional more sensible.