# Pakistan Home HUD 0.5.9

A portrait-free broadcast score bar for ODI, T20, Test and variants using those HUD layouts. Online matches get the score bar's visual styling. Event curtains, match notices and the bowling shortcut run offline. Reviews Remaining replaces the bowler panel for up to 3.5 seconds.

Notices begin after two legal balls of selected overs. Pitch appears in the opening over of the match. Current run rate appears in overs 2, 6, 10 and so on. Reviews use overs 3, 13, 23 and so on, and show the current team abbreviations beside the counts. Weather uses overs 4, 12, 20 and so on. Chase or Test situation notices use overs 5, 9, 13 and so on when applicable. If slots overlap, the review or weather notice takes that over. The HUD skips notices whose match data is unavailable.

## Install and test

1. Close Cricket 26 and disable other score HUD replacements.
2. Import `dist/tri-series-score-hud-0.5.9.c26pack` in Extra Cover developer mode. It uses the existing feature ID to update Pakistan Home HUD in place.
3. Enable it, restart the game and load an offline ODI, T20 or Test.
4. Check batter names, runs/balls, bowler figures/overs, team ends and the native delivery dots and speed display. Test FOUR, SIX, WICKET, NO BALL, WIDE and FREE HIT curtains.
5. The vertical-position slider and bowling HUD toggle remain available. Disable the mod to restore the native interface.

## Sharper event animations

The curtain opens and closes inside the two native batter panels, moving and scaling with the score bar. The green vector lettering is drawn over a separate thinner white outline, which keeps the strokes solid in game. The delivery row uses native vector tiles with a larger centred dot-ball marker and a single-line fit for combined extras.

## Build

Run `build-event-hd.ps1`, `node build-layout.js`, `python verify-build.py`, then SDK `check`, `test`, `preview` and `build`. `python build-preview.py` plus `node render-preview.js` creates the static layout review using actual event pixels. It approximates native font metrics; the user's live match remains the final visual check.

The previous portrait implementation and its local assets are preserved under ignored `game/suspended-portraits-0.3.3/`. Older built packs remain in `dist/`. Nothing was automatically installed or published.

While bowling in a supported offline match, releasing H or D-pad Down cycles the score bar’s display mode. Both controls also retain their normal game actions. The vertical offset ranges from -50 to +120 layout units. The FREE HIT curtain lasts up to 1.5 seconds.
