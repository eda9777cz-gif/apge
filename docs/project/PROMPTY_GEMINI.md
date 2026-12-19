# Prompty pro Gemini – grafika a ikony nových nástrojů APGE

Seznam promptů pro obrázky, které nové funkce potřebují: ikony uzlů, karty šablon, ikony nástrojů a náhledy předloh.
Každý obrázek = jeden prompt (vlož do Gemini zvlášť). Obrázky ulož do `Downloads\APGE\<Nástroj>\` pod uvedeným názvem
souboru; agent je pak rozřeže skriptem a nahradí jimi dočasné ikony.

Když Gemini nedodrží mřížku, napiš: „regenerate, keep exactly the grid I asked for, icons in the listed order, nothing else“.

Společný styl ikon (stejný jako ostatní ikony editoru APGE): ploché, minimalistické ikony pro tmavé UI, jednoduchá výrazná
silueta, hlavní tvar světle šedý #D9DDE2 a jedna barva zvýraznění, jemné stínování, stejná tloušťka čar, perspektiva
a vizuální velikost ve všech buňkách, čitelné i v 16 × 16 px. Pozadí celého obrázku jedna plochá barva #1E1E1E.

Přehled:

| # | Obrázek | Soubor | Pro co | Stav |
|---|---|---|---|---|
| 1 | Ikony 2D uzlů (8) | `icons_2d_nodes.png` | APGECharacter2D, voda, rozhovory, střelba, předměty, životy, pozadí, pixel-perfect (ADR-518–534) | hotovo (ADR-542) |
| 2 | Karty 2D šablon (7) | `tpl2d_icons.png` | správce projektů › Templates (ADR-518, 527–532) | hotovo (ADR-542) |
| 3 | Ikony Material Layers v Klay (16) | `klay_layers_icons.png` | panel vrstev, generátory masek, materiálový štětec (ADR-538) | hotovo (ADR-542) |
| 4 | Náhledy chytrých materiálů (8) | `klay_smart_materials.png` | Klay › Material Layers › Smart (ADR-538) | hotovo (ADR-542) |
| 5 | Ikony nových akcí Pixel Studia (8) | `pixel_new_actions.png` | Make 2D Player, Autotile, UI theme, normálové mapy… (ADR-518–537) | hotovo (ADR-542) |
| 6 | Náhledy 2D efektů Embru (8) | `embr_2d_presets.png` | knihovna Embru › 2D & UI (ADR-522) | hotovo (ADR-542) |
| 10 | Ikony uzlů – doplněk 4 (3) | `icons_nodes_5.png` | pohyblivá plošina, bodáky, dveře do scény (ADR-570–571) | hotovo |
| 9 | Ikony uzlů – doplněk 3 (3) | `icons_nodes_4.png` | styl hry (toon), zvuková událost, dotykové ovládání (ADR-554–558) | hotovo (ADR-559) |
| 8 | Ikony uzlů – doplněk 2 (4) | `icons_nodes_3.png` | kontrolní bod, nepřítel 2D, přehled výkonu, kontrola projektu (ADR-543–551) | hotovo (ADR-552) |
| 7 | Ikony 2D uzlů – doplněk (4) | `icons_2d_nodes_2.png` | kvalita světel, ladění F3, akční animace, eventy animace (ADR-539–541) | hotovo (ADR-542) |

---

## 1. Ikony 2D uzlů – `icons_2d_nodes.png`

```
Create ONE image: an icon sprite sheet for a game engine editor, 8 icons for 2D game nodes.

Layout: a perfect 4 columns × 2 rows grid, 8 equal square cells, image 1024×512 or larger. One icon centered in each cell with 12% padding. No grid lines, no borders, no text, no letters, no numbers, no labels.
Background: one flat solid color #1E1E1E across the whole image.
Style for every icon: flat, minimal, modern dark-UI icon; simple bold geometric silhouette; main shape light grey #D9DDE2 with ONE accent color #8DA5F3 (soft blue, means "2D"); subtle soft shading; same line weight and visual size in all cells; readable at 16×16 px.

Icons, left to right, top to bottom:
Row 1:
1. 2D player character – a small running side-view figure with a short motion line.
2. Layered parallax background – three stacked horizontal landscape strips (mountains, hills, clouds) slightly offset.
3. 2D water – a rectangle of water with a wavy surface line and one bubble.
4. Talk / interact – a speech bubble with three dots above a small exclamation mark.
Row 2:
5. Shooter – a small pistol pointing right with two short bullet dashes.
6. Pickup item – a coin with a small sparkle.
7. Health – a heart with a small plus sign.
8. Pixel-perfect – a square made of a 4×4 pixel grid with one highlighted pixel.
```

## 2. Karty 2D šablon – `tpl2d_icons.png`

```
Create ONE image: 7 app icons for the project templates of a game engine, laid out in a perfect grid of 4 columns × 2 rows (8 equal square cells, the last cell stays empty). Square image, 1024×1024 or larger. One icon centered in each cell with 10% padding. No text, no letters, no numbers, no labels, no grid lines.
Background of the whole image: one flat solid color #1E1E1E.

Style for every icon (match exactly): a rounded-square light grey card (#E6E8EC, subtle soft shading, thin darker border) with a dashed light-blue grid hint in the background, and on it a small, crisp PIXEL-ART scene (chunky pixels, limited palette, dark outlines) – like a tiny game screenshot. Same card size, corner radius, perspective (flat, front view) and visual weight in all cells. Readable at 32×32 px.

Icons, left to right, top to bottom:
Row 1:
1. Platformer – a pixel hero mid-jump above grass-topped dirt blocks, a floating wooden plank platform, small blue pond.
2. Top-down – view from above: pixel hero on green floor tiles surrounded by grey stone brick walls.
3. RPG – view from above: pixel hero facing a pink-haired villager with a white speech bubble (three dots), a wooden signpost.
4. Twin-stick shooter – view from above: pixel hero in the center shooting small yellow bullets toward two red enemies, a crosshair cursor, three small red hearts in a corner.
Row 2:
5. Puzzle (pushing crates) – grid of floor tiles with two wooden crates, yellow ring target marks, one crate sitting on a mark, hero pushing.
6. Metroidvania – side view: tall grass cliff, pixel hero double-jumping (small dust puffs under feet), glowing blue boots item, a cyan gem on the cliff top.
7. Isometric – isometric diamond grass tiles with grey stone cube blocks and a tiny pixel hero, clear depth.
(8th cell empty – only background.)
```

## 3. Ikony Material Layers v Klay – `klay_layers_icons.png`

```
Create ONE image: an icon sprite sheet for the texture painting panel of a 3D modeling tool, 16 icons.

Layout: a perfect 4 columns × 4 rows grid, 16 equal square cells, square image 1024×1024 or larger. One icon centered in each cell with 12% padding. No grid lines, no borders, no text, no letters, no numbers, no labels.
Background: one flat solid color #1E1E1E across the whole image.
Style for every icon: flat, minimal, modern dark-UI icon; simple bold geometric silhouette; main shape light grey #D9DDE2 with ONE accent color #4AB5C4 (teal); subtle soft shading; same line weight and visual size in all cells; readable at 16×16 px.

Icons, left to right, top to bottom:
Row 1:
1. Paint layer – a stack of two thin layer sheets with a small brush on top.
2. Fill layer – a stack of two thin layer sheets with a paint bucket on top.
3. Base layer – a single thick sheet with a small lock.
4. Smart material – a shaded material ball with a small magic sparkle.
Row 2:
5. Bake – layer sheets merging downward into one sheet with a down arrow.
6. Material brush – a round brush tip with three small dots (color, roughness, metal).
7. Mask – a square with a black-and-white split (half filled).
8. Invert mask – the same split square with two curved swap arrows.
Row 3:
9. Edge wear generator – a cube with its edges highlighted in the accent color.
10. Cavity generator – a cube sitting on another cube with a dark shaded crease between them.
11. Top surfaces generator – a cube with its top face highlighted and small falling dust dots.
12. Bottom grime generator – a cube with a dark gradient rising from its bottom.
Row 4:
13. Noise patches generator – a square filled with soft organic blobs.
14. Layer up – a layer sheet with an up arrow.
15. Layer down – a layer sheet with a down arrow.
16. Clear painted mask – a mask square with a small eraser.
```

## 4. Náhledy chytrých materiálů – `klay_smart_materials.png`

```
Create ONE image: 8 material preview thumbnails for a 3D texturing tool, laid out in a perfect grid of 4 columns × 2 rows (8 equal square cells). Image 1024×512 or larger. No text, no letters, no numbers, no labels, no grid lines.
Background: one flat solid color #1E1E1E across the whole image.
In each cell: one material preview ball (sphere) resting on a tiny rounded cube base, lit by one soft key light from the upper left, with the SAME camera, size and lighting in every cell. Stylized but readable materials, slightly chunky texture detail (they are used on low-poly models).

Cells, left to right, top to bottom:
Row 1:
1. Worn painted metal – red paint, bright bare metal showing on the edges, a bit of dirt in creases.
2. Rusty iron – grey iron with orange-brown rust patches and rust in the creases, shiny worn edges.
3. Gold – polished gold with darker tarnish in the creases.
4. Dusty – a neutral grey surface with light beige dust settled only on the top.
Row 2:
5. Dirt and grime – a neutral surface with dark grime rising from the bottom and dirt in the creases.
6. Mossy stone – grey stone with darker spots and green moss growing on the top.
7. Old wood – brown wood with grain variation and lighter worn edges.
8. Glowing tech – a dark blue-grey metal panel with glowing cyan lines along the edges.
```

## 5. Ikony nových akcí Pixel Studia – `pixel_new_actions.png`

```
Create ONE image: an icon sprite sheet for a pixel-art editor, 8 icons.

Layout: a perfect 4 columns × 2 rows grid, 8 equal square cells, image 1024×512 or larger. One icon centered in each cell with 12% padding. No grid lines, no borders, no text, no letters, no numbers, no labels.
Background: one flat solid color #1E1E1E across the whole image.
Style for every icon: flat, minimal, modern dark-UI icon; simple bold geometric silhouette; main shape light grey #D9DDE2 with ONE accent color #FFC857 (warm yellow); subtle soft shading; same line weight and visual size in all cells; readable at 16×16 px. Small pixel-art details are welcome inside the icons.

Icons, left to right, top to bottom:
Row 1:
1. Make 2D player – a tiny pixel character with a small plus sign.
2. Make autotile – one tile turning into a 4×4 grid of tiles with framed edges.
3. Autotile with corners – an L-shaped group of tiles with a highlighted inner corner.
4. Pixel-perfect project – a monitor showing a big chunky pixel grid.
Row 2:
5. Export UI theme – a button and a panel drawn with a nine-slice frame (corner marks).
6. Normal map – a sphere shaded in purple-blue normal-map colors with a small light bulb.
7. Tileset collisions – a tile with a dashed collision outline.
8. Tileset shadows – a wall tile with a light bulb on one side and a shadow on the other.
```

## 6. Náhledy 2D efektů Embru – `embr_2d_presets.png`

```
Create ONE image: 8 preview thumbnails of 2D particle effects for a pixel-art game, laid out in a perfect grid of 4 columns × 2 rows (8 equal square cells). Image 1024×512 or larger. No text, no letters, no numbers, no labels, no grid lines.
Background of every cell: flat dark blue-grey #2A3140. Every effect is drawn in crisp pixel art (chunky pixels, limited palette), centered in its cell, same scale in all cells.

Cells, left to right, top to bottom:
Row 1:
1. Landing dust – small beige dust puffs spreading sideways from the ground under a pair of tiny feet.
2. Hit sparks – a burst of short white-yellow spark lines from one point.
3. Pixel explosion – a round orange-yellow fireball turning into grey smoke.
4. Smoke puff – a soft grey cloud puff.
Row 2:
5. Rain – thin light-blue slanted rain streaks over the whole cell.
6. Snow – white snowflakes of different sizes drifting down.
7. Falling leaves – orange and yellow leaves tumbling down.
8. Level up – cyan and white stars rising upward from a small glowing ring.
```

## 7. Ikony 2D uzlů – doplněk – `icons_2d_nodes_2.png`

```
Create ONE image: an icon sprite sheet for a game engine editor, 4 icons for 2D game nodes.

Layout: a perfect 4 columns × 1 row grid, 4 equal square cells, image 1024×256 or larger. One icon centered in each cell with 12% padding. No grid lines, no borders, no text, no letters, no numbers, no labels.
Background: one flat solid color #1E1E1E across the whole image.
Style for every icon: flat, minimal, modern dark-UI icon; simple bold geometric silhouette; main shape light grey #D9DDE2 with ONE accent color #8DA5F3 (soft blue, means "2D"); subtle soft shading; same line weight and visual size in all cells; readable at 16×16 px. Same style as a previous 8-icon sheet of 2D node icons.

Icons, left to right:
1. 2D light quality – a small light bulb casting a soft gradient shadow behind a square block, with three tiny bars (low / medium / high) in the corner.
2. 2D physics debug view – a rectangle outline and a capsule outline drawn with thin dashed lines, one straight ray line ending in a small dot.
3. Action animation – a small side-view figure in a sword-swing pose with a curved swoosh arc.
4. Animation event – a horizontal film strip of four frames with a small lightning-bolt marker above the third frame.
```

## 8. Ikony uzlů – doplněk 2 – `icons_nodes_3.png`

```
Create ONE image: an icon sprite sheet for a game engine editor, 4 icons. Layout: a perfect 4 columns × 1 row grid, 4 equal square cells, image 1024×256 or larger. One icon centered in each cell with 12% padding. No grid lines, no borders, no text, no letters, no numbers, no labels. Background: one flat solid color #1E1E1E across the whole image. Style for every icon: flat, minimal, modern dark-UI icon; simple bold geometric silhouette; main shape light grey #D9DDE2 with ONE accent color #8DA5F3 (soft blue); subtle soft shading; same line weight and visual size in all cells; readable at 16×16 px.

Icons, left to right:
1. Checkpoint – a small flag on a pole standing on a short ground line, the flag in the accent color.
2. 2D enemy – a small round slime-like creature with two eyes and a tiny angry brow, walking with a short motion line.
3. Performance overlay – a small rectangle panel with three horizontal bars of different lengths and a tiny speedometer needle.
4. Project check – a folder with a magnifying glass over it and a small check mark.
```

## 9. Ikony uzlů – doplněk 3 – `icons_nodes_4.png`

```
Create ONE image: an icon sprite sheet for a game engine editor, 3 icons. Layout: a perfect 3 columns × 1 row grid, 3 equal square cells, image 768×256 or larger. One icon centered in each cell with 12% padding. No grid lines, no borders, no text, no letters, no numbers, no labels. Background: one flat solid color #1E1E1E across the whole image. Style for every icon: flat, minimal, modern dark-UI icon; simple bold geometric silhouette; main shape light grey #D9DDE2 with ONE accent color #8DA5F3 (soft blue); subtle soft shading; same line weight and visual size in all cells; readable at 16×16 px.

Icons, left to right:
1. Game style (toon) – a sphere shaded in two hard bands (light and accent-colored shadow) with a thick dark outline and a small paintbrush.
2. Audio event – a loudspeaker with sound waves and a small six-sided die in the corner.
3. Touch controls – a phone outline with a round virtual joystick on the left and two round buttons on the right.
```

## 10. Ikony uzlů – doplněk 4 – `icons_nodes_5.png`

```
Create ONE image: an icon sprite sheet for a game engine editor, 3 icons for 2D game nodes. Layout: a perfect 3 columns × 1 row grid, 3 equal square cells, image 768×256 or larger. One icon centered in each cell with 12% padding. No grid lines, no borders, no cell backgrounds, no text, no letters, no numbers, no labels. Background: one flat solid color #1E1E1E across the whole image. Style for every icon: flat, minimal, modern dark-UI icon; simple bold geometric silhouette; main shape light grey #D9DDE2 with ONE accent color #8DA5F3 (soft blue); subtle soft shading; same line weight and visual size in all cells; readable at 16×16 px.

Icons, left to right:
1. Moving platform – a horizontal plank with two small arrows pointing left and right under it.
2. Hazard spikes – a row of three sharp triangular spikes on a ground line, one spike tip in the accent color.
3. Door to another scene – an open doorway with a small arrow going through it.
```
