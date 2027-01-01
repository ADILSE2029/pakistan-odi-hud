# Pakistan Home HUD 0.5.6

A portrait-free broadcast HUD for offline ODI, T20 and Test matches. The notice appears after two legal balls in selected overs and expires after 3.5 seconds. The delivery row sits midway beneath the bowler's figures, with a line below it for match information when available. A reviews notice temporarily uses the full bowler panel.

Notices begin after two legal balls of selected overs. Pitch appears in the opening over of the match. Current run rate appears in overs 2, 6, 10 and so on. Reviews use overs 3, 13, 23 and so on, and show the current team abbreviations beside the counts. Weather uses overs 4, 12, 20 and so on. Chase or Test situation notices use overs 5, 9, 13 and so on when applicable. If slots overlap, the review or weather notice takes that over. The HUD skips notices whose match data is unavailable.

## Install and test

1. Close Cricket 26 and disable other score HUD replacements.
2. Import `dist/tri-series-score-hud-0.5.6.c26pack` in Extra Cover developer mode. It uses the existing feature ID to upgrade the Tri-Series HUD in place.
3. Enable it, restart the game and load an offline ODI, T20 or Test.
4. Check batter names, runs/balls, bowler figures/overs, team ends and the native delivery dots and speed display. Test FOUR, SIX, WICKET, NO BALL, WIDE and FREE HIT curtains.
5. The vertical-position slider and bowling HUD toggle remain available. Disable the mod to restore the native interface.

## Sharper event animations

Each event design is freshly drawn at **896x96**, compared with 256x64 in the previous atlas. It is split into two 448x96 PNGs to respect the SDK's per-image cap. Twelve halves total 516,096 decoded pixels, within the 524,288-pixel limit. They animate from the centre using the existing working overlay renderer and timing; no native vector curtain is reintroduced.

Event files load once per match and are released on reset. Native score updates, team colours/logos, super-over bindings, hidden/score-only states, short free-hit reminders and 16:10 placement remain supported. Player photographs and game databases are not in the package.

## Build

Run `build-event-hd.ps1`, `node build-layout.js`, `python verify-build.py`, then SDK `check`, `test`, `preview` and `build`. `python build-preview.py` plus `node render-preview.js` creates the static layout review using actual event pixels. It approximates native font metrics; the user's live match remains the final visual check.

The previous portrait implementation and its local assets are preserved under ignored `game/suspended-portraits-0.3.3/`. Older built packs remain in `dist/`. Nothing was automatically installed or published.

While bowling in a supported offline match, H or D-pad Down cycles the score bar’s display mode. The vertical offset ranges from -50 to +120 layout units. The FREE HIT curtain covers the batter panels for up to 1.5 seconds when the game awards a free hit.
