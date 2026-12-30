# Approved Pakistan Tri-Series Broadcast HUD

User approved full HUD framing preview and explicitly requested implementation and final build. Use supplied 03:55:04 screenshot for delivery tiles and team-side swap; use 03:55:52 for silver event curtain with green italic text. The screenshot directly demonstrates WICKET only; FOUR, SIX, NO BALL, WIDE and FREE HIT will use the same visual treatment as inferred variants, not falsely claimed exact broadcast references.

Separate feature ID tri-series-score-hud. Offline ODI scope, same native score/visibility/super-over bindings as successful Champions Trophy HUD. Disable the old HUD while testing because both edit the same screen. Keep whole-HUD vertical offset default0 and bowling toggle behaviour. Silver centre, two side-by-side batter panels, portraits above each panel and bowler section, dynamically coloured green Pakistan / cobalt Sri Lanka ends with native team logos. Other teams receive their own native identity colours and logos.

Use runtime game headshots through verified native functions and read-only lookups, never bundled photos. Confirm against extracted game code. Preserve graceful no-portrait appearance if a native headshot is not ready. No retained engine/game objects, no unsafe imports or game writes beyond existing native setting toggle. Native HUD owns live text and role changes. Art stays original geometric XAML / build-time event PNGs; do not embed original game assets. One feature package, no companion texture pack.

Need local SDK validation, realistic regression/lifecycle tests, preview captures and final user-playable c26pack. User performs actual in-game test; tests cannot prove native portrait API succeeds in live rendering.

## Implemented 0.1.0 clarification

Native portrait generation is not proven. The verified headshot getter is exposed only in a legacy team-management flow, so the shipped optional hook attempts it there, never claims a guaranteed live match source, and uses silhouettes by default. 3 image props on NVMEmoteHints bridge temporary texture copies into the native score template. No game object retained. Score/match text and stat updates remain native. EcInfoMode alternates existing match information and native delivery/speed controls every6seconds. A bool hides batter head overhang during the silver event curtain. Whole-HUD movement and original offline-only guards are retained.

## Second attempt / 0.2.0

User requested trying both artwork and headshots, then said continue. Extracted all4694 local Lua files. Traced live renderer, pose owner, character visual and skeleton getter. Read-only native binding inspection confirms arg8 CSkeletonModifier, arg10 optional CAnimationPose and arg13 CGpuFrameBuffer. Use an after-hook on Universe.renderSceneFull and an approved thumbnail_factory import. Strict native type guards, bounded attempts, own temporary texture cleanup, BGRA conversion and image-prop publication. No guaranteed face availability is claimed before a native game test. Original plain star replaced by the actual native badge alpha mask; fine geometric patterns and shading added. Local badge exports never ship.

## Approved PNG implementation / 0.3.0

User explicitly approved eight-team cropped PNG headshots. Replace the failed native renderer with verified native asset-ID selection from two 512x512 PNG sheets. Crop a 64x64 cell into an SDK picture only for each active role. Keep no game-owned objects. Release pictures on substitutions/reset. Unknown or unverified IDs retain silhouettes. The 120 Champions Trophy squad slots use the ICC list dated 13 February 2025; eight spare slots preserve reference-match players. Actual coverage is recorded separately, never claimed complete. Original local game exports remain ignored.

Convert the same event lettering and silver curtain to native vector paths so PNG pixels fit the SDK budget. All score, visibility, swapping, event priority and position behaviour stays native. This is a local test package; game screenshot verification is still required. No install/sign/publish step is authorized here.

## 0.3.1 callback correction
The user's live test showed silhouettes for a custom player and Rizwan. Tracing ScoreHud_State.update proves objects is native argument 6, following argument 4 and simulation at argument 5. Version 0.3.0 omitted argument 4. Correct the signature and tests to preserve all arguments. Two corrected-signature tests failed before the fix and pass after it. Add an explicit custom-first-batter/Rizwan-second-batter case and bounded role/atlas/image-publication logs. Visual design is unchanged.


## 0.3.2 event regression fix
The user reports FOUR/SIX/WICKET animations stopped after 0.3.0. Add a failing rendered-output regression, then restore the previously working canvas image curtains independently of native XAML width/string bindings. Keep the corrected native argument order and portrait code. Compact only available portrait cells (99) into 512x512 plus 512x320, retaining 64x64 crop quality. Six event designs share a 512x192 atlas, so all PNGs exactly meet the 524288-pixel cap. Native full/score-only state, hide/resume, offset and aspect-ratio placement are respected. No game objects retained. User must confirm in-game.


## 0.3.3 cutout correction
User screenshot confirms portrait lookup and image publication work, but edges show white fringes and placeholder bodies remain. Noesis requires premultiplied alpha for TextureSource: https://www.noesisengine.com/docs/Gui.Core.ImagesTutorial.html . Keep atlas PNGs in standard RGBA, premultiply RGB once only for native portrait uploads, retain alpha and do not modify canvas event pixels. Derive crop centre from the upper opaque silhouette, adding headroom instead of centring on shoulders. Remove all three placeholder head/body layers so unmapped slots are clean. Preserve 0.3.1 callback order and 0.3.2 event renderer.


## 0.4.0 approved simplification
User explicitly requests removal of all player PNGs and position adjustment, with HD event animation artwork. Archive the portrait modules, photos and tests locally under ignored game/suspended-portraits-0.3.3. No player image controls or image props remain. Compact root/template height from 140 to90, move batter name margins to38/6 and scores to38/42, move bowler stats to24 and expand their width to430. Keep the existing section boundaries506/357/357/700 so native timing, score bindings and curtain geometry remain aligned.
Draw each event directly at896x96 using vector lettering (not enlarged old bitmaps), split into448x96 halves. Twelve PNGs total516096 pixels. Preserve the established centre-opening crop animation, hold/close timing, visibility, free-hit, slider and input behaviour. Same feature ID, version0.4.0.

