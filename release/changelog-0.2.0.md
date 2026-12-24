# Neon Fitting Room 0.2.0

- Added expandable, searchable cards across Photo Mode for compatible native and mod-added selectors with at least three choices. This includes Camera Preset, Aspect Ratio, Weather, and MUSE.
- Category, Pose, Facial Expression, and NPC Appearance now use the same selector discovery as other tabs. Cards follow the native option order, and panels refresh when options or visibility change.
- Opening a top-level panel closes its peers on the same tab. Nested Clothing slots retain their own accordion.
- Added a dark background to text and icon cards for better contrast over bright scenes. Mod Settings lets you adjust its opacity from 0 to 100 percent, with a default of 68 percent.
- Improved clothing slot loading with cached names, faster sorting, batched card creation, and deferred icon lookup.
- Fixed repeated NPC selector refreshes that could interrupt scrolling with NPC Clothing disabled.
