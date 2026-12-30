# Pakistan Tri-Series Broadcast HUD 0.4.0

Portrait-free offline ODI HUD. Player photos, lookup code, image props and placeholder bodies are removed. Batter names/scores now use the freed space, the bowler stats area is wider, and the HUD is a compact 90-unit strip without a headshot overhang.

## Install and test

1. Close Cricket 26 and disable other score HUD replacements.
2. Import `dist/tri-series-score-hud-0.4.0.c26pack` in Extra Cover developer mode, replacing the previous version.
3. Enable it, restart the game and load an offline ODI.
4. Check batter names, runs/balls, bowler figures/overs, team ends and the delivery/match-info cycle. Test FOUR, SIX, WICKET, NO BALL, WIDE and FREE HIT curtains.
5. The vertical-position slider and bowling HUD toggle remain available. Disable the mod to restore the native interface.

## Sharper event animations

Each event design is freshly drawn at **896x96**, compared with 256x64 in the previous atlas. It is split into two 448x96 PNGs to respect the SDK's per-image cap. Twelve halves total 516,096 decoded pixels, within the 524,288-pixel limit. They animate from the centre using the existing working overlay renderer and timing; no native vector curtain is reintroduced.

Event files load once per match and are released on reset. Native score updates, team colours/logos, super-over bindings, hidden/score-only states, free-hit behaviour and 16:10 placement remain supported. Player photographs and game databases are not in the package.

## Build

Run `build-event-hd.ps1`, `node build-layout.js`, `python verify-build.py`, then SDK `check`, `test`, `preview` and `build`. `python build-preview.py` plus `node render-preview.js` creates the static layout review using actual event pixels. It approximates native font metrics; the user's live match remains the final visual check.

The previous portrait implementation and its local assets are preserved under ignored `game/suspended-portraits-0.3.3/`. Older built packs remain in `dist/`. Nothing was automatically installed or published.
