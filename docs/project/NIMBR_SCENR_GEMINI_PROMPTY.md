# Nimbr (dříve Sky) a Scenr (dříve Cutscenes) – prompty pro Gemini (10 samostatných promptů)

Stav 2026-12-12 (ADR-460). Každý prompt vlož zvlášť (klidně do nového chatu). Obrázky ulož do
`Downloads/APGE/Nimbr/` (prompty 1–5) a `Downloads/APGE/Scenr/` (prompty 6–10) pod názvem z nadpisu
(např. `nimbr_01.png`). Když Gemini přidá text, kde nemá být, vygeneruj znovu. Náhledy předvoleb oblohy
vyrenderuje engine sám, ty negeneruj.

## 1) nimbr_01 – ikony nástroje Nimbr (→ sky/icons/Nb*.png)
```
Create one square image: a 6 columns × 4 rows grid of 24 equal square cells with game-editor UI icons in this exact
order (left to right, top to bottom). Under each icon a small caption with the EXACT name (light grey, simple
sans-serif). Background: one flat solid color #1E1E1E, no grid lines, no borders.
Style: modern flat-shaded game-UI icons with a subtle 3D feel, chunky readable silhouettes, soft top-left light, thin
dark outline, sky-blue accent #5AB4F0 used consistently, rest in natural colors, same size everywhere, readable at 24 px.
Row 1: NbPreset (three small sky thumbnails fanned out), NbOpen (folder with a cloud), NbSave (floppy disk with a cloud), NbUndo (curved arrow left), NbRedo (curved arrow right), NbBake (oven mitt holding a glowing sky sphere)
Row 2: NbApply (sky sphere with a green check), NbSun (bright sun), NbTime (sun over a clock face), NbClouds (fluffy cumulus cloud), NbAtmosphere (blue gradient dome over the horizon), NbFog (horizontal fog bands)
Row 3: NbNight (crescent moon), NbStars (cluster of stars), NbHorizon (mountain and pine tree silhouettes), NbRetro (pixelated sunset), NbOutput (picture frame with a sky panorama), NbWeather (cloud with rain drops)
Row 4: NbLayerAdd (mountain silhouette with a green plus), NbLayerDelete (mountain silhouette with a red minus), NbLookUp (eye looking up at a cloud), NbLookHorizon (eye looking at the horizon line), NbWind (wind swirl lines), NbStorm (dark cloud with lightning)
```

## 2) nimbr_02 – maskot Nimbr (→ sky/art/NimbrMascot.png, logo složím sám)
```
A cute friendly mascot for a game-dev sky and weather tool: a small round fluffy white cumulus cloud character with
big friendly eyes and a gentle smile, a tiny golden sun peeking from behind it, a few soft sky-blue #5AB4F0 sparkles
around it. Modern semi-flat 3D game-mascot style, soft lighting, crisp edges, strong silhouette, centered, full body
visible with margin around it. Background: one flat solid color #1E1E1E, no gradient, no shadow on the background.
NO text, no letters.
```

## 3) nimbr_03 – ikona nástroje (→ tools_hub/icons/tool_sky.png)
```
A square 1:1 app icon for a game-development tool about skies and weather: the same cute round fluffy cloud character
with a golden sun behind it, in front of a soft gradient sky from deep blue to warm orange horizon, on a dark charcoal
rounded-square background with a subtle sky-blue #5AB4F0 rim light. Modern semi-flat 3D game-icon style, crisp edges,
strong silhouette readable at 32 px. NO text, no letters.
```

## 4) nimbr_04 – obálka na výšku 2:3 (→ tools_hub/covers/sky_capsule.jpg)
```
Vertical 2:3 key art for a game-dev tool about skies and weather: a vast dramatic sky over a dark mountain and pine
forest silhouette, towering volumetric cumulus clouds lit by a low golden sun, on the left side the sky turns into
night with a crescent moon and stars, thin glowing sky-blue #5AB4F0 UI lines and small slider handles floating in the
air, cinematic lighting, painterly-3D game art style, empty space in the top third. NO text, no letters, no logos.
```

## 5) nimbr_05 – obálka na šířku ~2,14:1 (→ tools_hub/covers/sky_hero.jpg)
```
Wide cinematic banner, aspect ratio about 2.14:1, for a game-dev tool about skies and weather: a panoramic sky that
changes from left to right – morning fog, bright day with big cumulus clouds, golden sunset, stormy clouds with
lightning, starry night with a moon – over one continuous dark mountain silhouette, thin sky-blue #5AB4F0 UI curves
floating in the air, painterly-3D game art style. NO text, no letters, no logos.
```

## 6) scenr_01 – ikony nástroje Scenr (→ cutscene/icons/Cut*.png)
```
Create one square image: a 6 columns × 6 rows grid of 36 equal square cells with game-editor UI icons in this exact
order (left to right, top to bottom). Under each icon a small caption with the EXACT name (light grey, simple
sans-serif). Background: one flat solid color #1E1E1E, no grid lines, no borders.
Style: modern flat-shaded game-UI icons with a subtle 3D feel, chunky readable silhouettes, soft top-left light, thin
dark outline, cinematic red accent #E5484D used consistently, rest in natural colors, same size everywhere, readable at 24 px.
Row 1: CutNew (film clapperboard with a green plus), CutOpen (folder with a film strip), CutSave (floppy disk with a film frame), CutUndo (curved arrow left), CutRedo (curved arrow right), CutDelete (red trash can)
Row 2: CutPlay (play triangle), CutPause (pause bars), CutStart (skip to start), CutEnd (skip to end), CutFrameBack (step one frame back), CutFrameFwd (step one frame forward)
Row 3: CutRecord (red record dot), CutKey (diamond keyframe), CutKeyPrev (diamond with arrow left), CutKeyNext (diamond with arrow right), CutCamera (movie camera), CutShot (camera frame with corner marks)
Row 4: CutPath (camera on a curved dashed rail), CutRoute (character walking along a dotted path), CutTarget (crosshair focus target), CutFly (camera with small wings), CutFit (four arrows to the corners), CutMap (top-down map with a camera cone)
Row 5: CutClip (film strip piece), CutDup (two overlapping film frames), CutDetails (sliders panel), CutDialogue (speech bubble), CutCharacter (actor bust), CutAudio (speaker with sound waves)
Row 6: CutEffect (sparkle fade star), CutEvent (lightning bolt flag), CutVideo (film reel with an export arrow), CutScreen (monochrome clapperboard, tab icon), CutLogo (red clapperboard with a film reel), CutSettings (gear)
```

## 7) scenr_02 – maskot Scenr (→ cutscene/art/ScenrMascot.png, logo složím sám)
```
A cute friendly mascot for a game-dev cutscene and cinematics tool: a small clapperboard character with stubby arms
and legs, big friendly eyes, a cinematic red #E5484D clapper top with white stripes, holding a tiny film reel, a soft
warm spotlight glow behind it. Modern semi-flat 3D game-mascot style, soft lighting, crisp edges, strong silhouette,
centered, full body visible with margin around it. Background: one flat solid color #1E1E1E, no gradient, no shadow
on the background. NO text, no letters.
```

## 8) scenr_03 – ikona nástroje (→ tools_hub/icons/tool_cutscene.png)
```
A square 1:1 app icon for a game-development cutscene and cinematics tool: the same cute clapperboard character with a
red #E5484D clapper top, a film strip curling behind it and a soft spotlight beam, on a dark charcoal rounded-square
background with a subtle red rim light. Modern semi-flat 3D game-icon style, crisp edges, strong silhouette readable
at 32 px. NO text, no letters.
```

## 9) scenr_04 – obálka na výšku 2:3 (→ tools_hub/covers/cutscene_capsule.jpg)
```
Vertical 2:3 key art for a game-dev cutscene tool: a dark film set at night, a cinema camera on a curved dolly rail
pointing at two lit characters talking under a street lamp, a glowing translucent timeline with red #E5484D keyframe
diamonds floating in the air, light fog and dramatic rim light, cinematic lighting, painterly-3D game art style, empty
space in the top third. NO text, no letters, no logos.
```

## 10) scenr_05 – obálka na šířku ~2,14:1 (→ tools_hub/covers/cutscene_hero.jpg)
```
Wide cinematic banner, aspect ratio about 2.14:1, for a game-dev cutscene tool: on the left a cinema camera on a
curved dolly rail, in the middle a floating translucent timeline with film strips, red #E5484D keyframe diamonds and
a speech bubble, on the right a dramatic movie scene with two characters in silhouette against a sunset, dark
charcoal background with warm cinematic light, painterly-3D game art style. NO text, no letters, no logos.
```

## 11) nimbr_06 – návrh okna Nimbr (→ podklad pro úpravu rozložení)
```
A high-fidelity UI mockup screenshot of a desktop game-engine tool window called "Nimbr – Sky Studio", 16:9, dark
graphite theme (#0F1318 background, #151A20 panels, #1C232B cards), sky-blue accent #5AB4F0, clean modern sans-serif,
like a polished Unreal Engine 5 / Figma-quality editor. Layout:
- Top bar: small logo with a cute cloud mascot and the word NIMBR, a text field "my_sky", buttons Open, Undo, Redo,
  on the right a filled blue "Bake" button and an "Apply to scene" button.
- Left: a narrow vertical rail of section buttons with colorful icons and small labels: Presets, Sun & time, Clouds,
  Atmosphere, Night, Horizon, Retro look, Output (Clouds is selected with a blue left edge).
- Center: a large live 3D sky preview with dramatic volumetric cumulus clouds at golden hour over a dark mountain
  silhouette; floating at the bottom of the preview a rounded pill toolbar: Live / Baked toggle, three small view
  buttons (sun, horizon, up) and a "sun height" slider with "12°".
- Under the preview a thin strip "BAKED PANORAMA" with a wide 2:1 panorama thumbnail.
- Right: properties panel with header "Clouds" + one-line description, then rows with labels, sliders and number
  fields: Coverage, Type (dropdown "Cumulus"), Thickness, Puffiness, Cloud color, a small section title "SHAPE & HEIGHT",
  Size, Height, Depth, Storm towers.
- Bottom status bar: "Preset: Golden Hour – tune it, then Bake." and a thin blue progress bar.
Readable English UI text, realistic proportions, no lorem ipsum, no browser chrome.
```

## 12) scenr_06 – návrh okna Scenr (→ podklad pro úpravu rozložení)
```
A high-fidelity UI mockup screenshot of a desktop game-engine cutscene editor called "Scenr – Cinematics", 16:9, dark
graphite theme (#0E1013 background, #15181C panels, #22272D cards), cinematic red accent #E5484D, clean modern
sans-serif, like Unreal Engine 5 Sequencer but friendlier. Layout:
- Top bar: small logo with a clapperboard mascot and the word SCENR, a dropdown "intro_cutscene", buttons New,
  Duplicate, Delete, a title field "The Arrival", Undo, Redo, a filled red "Play in game" button and "Export video".
- Under it a tool strip: Free camera, Key, Record (red dot), Draw route, Path, Top view, and on the right "+ Shot".
- Center left: a large camera preview of a moody night street with two characters under a street lamp, a thin camera
  path drawn as a curve with small diamond keyframes, a "CUTSCENE CAMERA" label in the corner and letterbox bars.
- Center right of the preview: a smaller "Top view" map panel showing the camera path from above with a camera cone.
- Under the preview a transport bar: go to start, previous key, frame back, big play, frame forward, next key, go to
  end, timecode "00:04.20 / 00:12.00".
- Right: "Details" panel with collapsible sections (Shot 2 – Camera path, Timing, Camera motion, Focus) with fields.
- Bottom: a sequencer timeline with a time ruler and a red playhead, tracks with colored icons and clips: Camera
  (teal shot clips with diamond keys), Dialogue (yellow clip "Hey, wait!"), Characters, Sound & music (waveform),
  Effects (fade), Events.
- Bottom status bar with a short hint.
Readable English UI text, realistic proportions, no lorem ipsum, no browser chrome.
```
