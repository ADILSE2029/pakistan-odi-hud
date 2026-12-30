# 0.3.0 PNG headshot build

Approved task: keep the artwork and implement PNG headshots across eight teams.

Implemented two local PNG atlases with 92 verified squad portraits and seven extras. Full squads: Pakistan, Australia, England. Other squads have documented missing/unverified identities. Runtime selects only by native assetId, releases inactive pictures and falls back safely. No runtime name matching or invented faces.

Removed the native renderer import, Universe render hook, team-management fallback and experimental portrait setting. No retained game objects. Converted six event banners to vector paths and native curtain clipping; native HUD positioning and visibility now apply to both events and images. Added framing palettes for the eight CT teams while preserving Pakistan/Sri Lanka reference colours.

Built as a local developer-mode test package. No automatic installation, signing request, upload or Git push. The screenshot preview renders the actual packaged crop pixels but cannot prove native Noesis binding behaviour. User must test the imported pack in an offline ODI.

## 0.3.1
Fixed omitted native update argument which prevented all asset lookups. New package tri-series-score-hud-0.3.1.c26pack. Diagnostic log reports role IDs, atlas failures and image publication. Verified regression tests; user must confirm live image display.


## 0.3.2
Restored the working overlay curtain path for scoring animations. Removed the unverified native vector event grid. Preserved 0.3.1 portrait callback correction. All 99 portrait images remain at 64x64. One event atlas and two compact portrait sheets fit exactly within the decoded-image budget. No automatic installation.


## 0.3.3
Native portrait upload now premultiplies alpha for Noesis, all crops recentered with headroom, and placeholder silhouette layers removed. Both preceding fixes retained. Same 99 photos, same 64x64 resolution, same total pixel budget. Local tests pass; no automatic installation.


## 0.4.0 current build
Player photos removed at user's request, including all portrait runtime modules, props, textures and controls. Layout compacted and text repositioned. Event artwork upgraded from256x64 to896x96 using freshly rendered split halves. Previous implementation retained locally in ignored game/suspended-portraits-0.3.3. No automatic installation or publication.

