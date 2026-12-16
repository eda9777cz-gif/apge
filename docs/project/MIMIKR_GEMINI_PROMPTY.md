# Mimikr (mocap z videa) – prompty pro Gemini (8 samostatných promptů)

Stav 2026-12-16 (návrh `docs/NAVRH_Mocap.md`, fáze 0 hotová). Každý prompt vlož zvlášť (klidně do nového chatu).
Obrázky ulož do `Downloads/APGE/Mimikr/` pod názvem z nadpisu (např. `mimikr_01.png`), nebo nech jméno od Gemini a
napiš, který je který. Když Gemini přidá text, kde nemá být, nebo udělá mřížku jinak, vygeneruj znovu.
Akcent nástroje: fialová **#9B7BFF** (ostatní nástroje mají zlatou, růžovou, modrou, červenou a tyrkysovou).

## 1) mimikr_01 – 24 ikon nástroje (→ mocap/icons/Mk*.png)
```
Create one square image: a 6 columns × 4 rows grid of 24 equal square cells with game-editor UI icons in this exact
order (left to right, top to bottom). Under each icon a small caption with the EXACT name (light grey, simple
sans-serif). Background: one flat solid color #1E1E1E, no grid lines, no borders, generous empty space between cells.
Style: modern flat-shaded game-UI icons with a subtle 3D feel, chunky readable silhouettes, soft top-left light, thin
dark outline, violet accent #9B7BFF used consistently, rest in natural colors, same size and line weight everywhere,
readable at 24 px. No text inside the icons.
Row 1: MkVideo (film strip with a small play triangle), MkOpen (folder with a film strip), MkCrop (dashed rectangle
around a small standing person), MkAnalyze (person silhouette with violet tracking dots on the joints and a small
magic sparkle), MkSkeleton (stick figure made of violet dots and lines), MkConfidence (three joint dots colored green,
yellow and red)
Row 2: MkRange (timeline bar with two bracket handles marking a section), MkPlay (round play button), MkPause (round
pause button), MkStepBack (arrow back to a vertical line), MkStepForward (arrow forward to a vertical line), MkLoop
(circular arrow around a walking figure)
Row 3: MkTarget (low-poly character bust with a violet crosshair), MkFps (stopwatch with small film frames), MkSmooth
(jagged line turning into a smooth curve), MkFootLock (shoe on the ground with a small padlock), MkRootInPlace (figure
standing on a dot with a circular boundary), MkRootMotion (figure with an arrow moving forward along the ground)
Row 4: MkMirror (two mirrored figures with a vertical dashed line between), MkSideBySide (video frame next to a 3D
figure), MkSendKlay (clay figure with an arrow coming in), MkSaveAnim (floppy disk with a running figure), MkDeleteVideo
(film strip with a red trash can), MkTips (camera on a tripod with a small light bulb)
```

## 2) mimikr_02 – maskot (→ mocap/art/MimikrMascot.png, logo složím sám)
```
A friendly mascot for a game-dev motion capture tool: a small cheerful low-poly PS1-style chameleon standing on its
hind legs and copying a dance pose, wearing a tiny motion-capture suit with glowing violet #9B7BFF tracking dots on
its joints, thin violet lines connecting the dots like a skeleton overlay, one hand raised as if waving. Semi-flat 3D
game-mascot style, visible flat-shaded low-poly facets, soft lighting, crisp edges, strong silhouette, centered, full
body visible with margin around it. Background: one flat solid color #1E1E1E, no gradient, no shadow on the
background. NO text, no letters.
```

## 3) mimikr_03 – ikona nástroje (→ tools_hub/icons/tool_mocap.png)
```
A square 1:1 app icon for a game-development tool that turns a video of a person into a 3D character animation: on
the left half a small video frame with a person silhouette covered by glowing violet #9B7BFF tracking dots and lines,
a curved arrow leading to the right half where a white low-poly 3D character copies the same pose, on a dark charcoal
rounded-square background with a soft violet rim light. Modern semi-flat 3D game-icon style, crisp edges, strong
silhouette readable at 32 px. NO text, no letters.
```

## 4) mimikr_04 – obálka na výšku 2:3 (→ tools_hub/covers/mocap_capsule.jpg)
```
Vertical 2:3 key art for a game-dev motion capture tool: in the lower half a person dancing in an ordinary living room
filmed by a phone on a small tripod, glowing violet #9B7BFF tracking dots and skeleton lines over the person; above
them, floating in a dark space, a low-poly PS1-style game character mirroring exactly the same dance pose, connected
to the person by thin violet light streams and small keyframe diamonds, cinematic lighting, painterly-3D game art
style, empty space in the top third. NO text, no letters, no logos.
```

## 5) mimikr_05 – obálka na šířku ~2,14:1 (→ tools_hub/covers/mocap_hero.jpg)
```
Wide cinematic banner, aspect ratio about 2.14:1, for a game-dev motion capture tool: from left to right a sequence
that tells the process – a phone on a tripod recording a person running, the same person shown as a video frame with
glowing violet #9B7BFF tracking dots and skeleton lines, a clean violet stick skeleton in mid-run, and finally a
low-poly PS1-style game character running in the same pose on a small patch of ground, all on one continuous dark
background with thin violet motion trails and small keyframe diamonds, painterly-3D game art style. NO text, no
letters, no logos.
```

## 6) mimikr_06 – návrh okna Mimikr (→ podklad pro rozložení UI)
```
A high-fidelity UI mockup screenshot of a desktop game-engine tool window called "Mimikr – Video Mocap", 16:9, dark
graphite theme (#0F1116 background, #161920 panels, #1E222B cards), violet accent #9B7BFF, clean modern sans-serif,
like a polished Unreal Engine 5 / Figma-quality editor. Layout:
- Top bar: small logo with a cute chameleon mascot and the word MIMIKR, a text field "walk_cycle", buttons Open video,
  Undo, Redo, on the right a filled violet "Analyze" button and a "Send to Klay" button.
- Left large panel "VIDEO": a video frame of a young man walking from the side in a bright room, his body covered by a
  skeleton overlay of dots and lines colored by confidence (mostly green, the far leg yellow), a dashed violet
  rectangle around him; under it a timeline with a thumbnail strip, two bracket handles marking the used section and a
  violet playhead, timecode "00:03.12 / 00:08.40".
- Right large panel "CHARACTER": a 3D viewport with a low-poly PS1-style character in the same walking pose on a grid
  floor, small foot contact markers glowing under the planted foot, a pill toolbar with Play, Loop, Mirror, View front
  / side.
- Between the panels a thin violet sync line.
- Far right: a narrow settings panel with collapsible sections and real fields: TARGET (dropdown "Persona – Mark"),
  CAPTURE (FPS dropdown "30", Range "1.2 s – 6.8 s"), CLEANUP (Smoothing slider, Foot lock toggle on, Joint limits
  toggle on), MOTION (Root: segmented "In place | With motion", Loop toggle), OUTPUT (Key reduction slider, Animation
  name field "walk", checkbox "Delete video from project after saving").
- Bottom status bar: "312 frames analyzed in 3.4 s – check the far leg, then Send to Klay." and a thin violet progress bar.
Readable English UI text, realistic proportions, no lorem ipsum, no browser chrome.
```

## 7) mimikr_07 – jak natáčet: 6 obrázků do nápovědy (→ mocap/art/tip_*.png)
```
Create one image: a 3 columns × 2 rows grid of 6 equal square illustrations on a flat #1E1E1E background with wide
gaps. Each shows a phone on a small tripod filming a person, in a clean semi-flat 3D style with violet #9B7BFF accents.
Top-right corner of each tile: a small round badge – green with a white check mark for good, red with a white cross
for bad. NO text, no letters anywhere.
1) GOOD: whole body in the frame, filmed from the side, person walking, bright even light, plain wall behind.
2) GOOD: whole body in the frame, filmed from a 3/4 front angle, person doing a punch, bright light.
3) GOOD: phone steady on the tripod, person standing in the middle with free space around, floor visible.
4) BAD: legs cut off by the bottom of the frame.
5) BAD: camera moving (motion blur and curved arrows around the phone held in a hand).
6) BAD: dark room, person in black clothes in front of a black wall, plus a second person walking through the frame.
```

## 8) mimikr_08 – prázdný stav „přetáhni video“ (→ mocap/art/empty_drop.png)
```
An empty-state illustration for a desktop tool where the user drops a video file to start: a large rounded dashed
violet #9B7BFF drop zone outline, inside it a floating film strip card with a play triangle and a small person
silhouette with violet tracking dots, a soft downward arrow above it, a few small sparkles. Semi-flat 3D style, soft
lighting, centered, generous empty space. Background: one flat solid color #161920. NO text, no letters.
```
