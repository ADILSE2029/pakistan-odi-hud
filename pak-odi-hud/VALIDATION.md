# Validation 0.3.0

- SDK check validates against the extracted local game hooks and literal XAML anchors.
- 14 behaviour tests and 10 lifecycle checks pass. Tests cover PNG cells publishing to all three image props, strike changes, unknown IDs clearing old faces, bounded active pictures, cleanup, ODI/offline guards, vector event opening/closing, priority, free hit, hidden HUD, reload and position/toggle settings.
- 34 structural checks pass: native score/super-over/match/visibility bindings, geometric artwork, complete custom-template injection, image props, vector curtain, 128 atlas slots, unique IDs, recorded crops and PNG budgets.
- The two PNG sheets are 512x512 each: exactly 524,288 decoded pixels and fewer than 1 MB compressed. Original game images and databases are excluded from the build.
- SDK browser preview ran. Its overlay scenes contain no drawing because this version renders through native XAML. It cannot validate the custom native control's image presentation. Static layout previews at 1440x900 and 1920x1080 use actual packaged PNG crops and vector path data; contact-sheet inspection rejected a placeholder/composite source for four players and selected verified alternative variants of those same asset IDs.
- Game rendering and installation have not been automated. The actual 16:10/16:9 native layout, image bindings and correct faces in a live match remain user-test requirements. No claim of a verified in-game screenshot.

## 0.3.1 regression
15 behaviour and 10 lifecycle tests pass. The real native callback signature is now represented in portrait fixtures; the old fixture incorrectly matched the feature's omitted argument. Two tests failed with the corrected fixture before changing runtime code. A custom batter paired with native Rizwan ID1591 now publishes Rizwan's second-slot image in the regression test. SDK check/build and 34 structural checks pass. Live match confirmation remains pending.


## 0.3.2
18 behaviour tests, 10 lifecycle tests and 35 structural checks pass. The new actual-render regression failed before the repair (zero images instead of two); it passes with the restored overlay renderer. Tests also cover all five immediate scoring event types, free-hit lifetime, 16:10 positioning, slider offsets, score-only hiding, and custom-player plus Rizwan portraits. SDK preview captures actual packed event pixels with no scene errors; WICKET frame inspected. The native control-template screen preview remains unsupported (one explanatory note). Live game confirmation is pending.


## 0.3.3
19 behaviour and 10 lifecycle tests pass, with 38 structural checks. New texture-byte regression fails before the repair and passes after it: every uploaded portrait RGB channel is <= alpha and fractional alpha remains for smooth edges. This checks premultiplied representation, not a live game capture. Structural checks prove no placeholder head/body remains and all 99 crops use the revised method. Representative Rizwan/Babar/Fakhar/Saim/Madushanka crops reviewed on silver/blue. Live appearance must be confirmed by the user.


## 0.4.0
14 behaviour tests, 10 lifecycle checks and47 structural checks pass. Tests verify actual448x96 event texture halves, animation progression and reset cleanup, scoring events/free hit, hidden/score-only behaviour, 16:10 positioning, offset range and bowling toggle. Structural checks verify no portrait code/image controls/props/assets remain, compact90-unit geometry, relocated batter text, expanded bowler columns, retained native bindings and exact516096 decoded pixel usage. Static layout reviewed at1440x900; SDK event preview runs separately. Native control templates still require a live game test.

