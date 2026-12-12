# Lootr a inventář – prompty pro Gemini (11 samostatných promptů)

Stav 2026-12-12 (ADR-453–456). Každý prompt vlož zvlášť (klidně do nového chatu). Obrázek ulož do
`Downloads/APGE/Lootr/` pod názvem z nadpisu (např. `icons_39.png`). Když Gemini přidá text, kde nemá být, vygeneruj znovu.

## 1) icons_39 – ikony nových uzlů (→ icons_apge/editor)
```
Create one square image: a 6 columns × 6 rows grid of equal cells, only the first 10 cells used (left to right, top to
bottom), the rest empty. Under each icon a small caption with the EXACT name below (light grey, simple sans-serif).
Background: one flat solid color #1E1E1E, no gradient, no grid lines, no borders.
Icon style: like Unreal Engine 5 editor icons – flat, minimal dark-UI icons, simple bold geometric silhouettes, main
shape light grey #D9DDE2 with ONE accent color (in brackets), subtle soft shading, same line weight and size
everywhere, readable at 16×16 px.
1. APGE Item [#F2C94C] – a small gem/cube with a price tag
2. APGE Item Database [#F2C94C] – a book with a 2×2 grid of item tiles
3. APGE Inventory [#D9DDE2] – a backpack
4. APGE Inventory UI [#8EEF97] – a window with a grid of slots, one slot highlighted
5. APGE Inventory Skin [#C5A3FF] – a grid of slots with a paint brush
6. APGE Item Pickup [#FC7F7F] – an item floating above a round shadow on the ground
7. APGE Held Item [#FC7F7F] – a hand holding an item
8. APGE Item Icon Baker [#BDBDBD] – a camera photographing a cube
9. Lootr Screen [#BDBDBD] – a monochrome treasure chest (tab icon)
10. Lootr Logo [#F2C94C] – a treasure chest with golden bands
```

## 2) lootr_01 – ikony nástroje Lootr (→ lootr/icons/Lt*.png)
```
Create one image: a 6 columns × 4 rows grid of 24 equal square cells with game-editor UI icons in this exact order
(left to right, top to bottom). Under each icon a small caption with the EXACT name (light grey, simple sans-serif).
Background: one flat solid color #1E1E1E, no grid lines, no borders.
Style: modern flat-shaded game-UI icons with a subtle 3D feel, chunky readable silhouettes, soft top-left light, thin
dark outline, warm golden accent #E8B04A used consistently, rest in natural colors, same size everywhere, readable at 24 px.
Row 1: LtItems (2×2 grid of item tiles), LtLook (painter's palette), LtSetup (character wearing a backpack), LtNew (green plus on a card), LtRender (camera above a 3D cube), LtPlayer (character and an arrow into a backpack)
Row 2: LtPickup (item floating above a round shadow), LtChest (open wooden treasure chest), LtHand (hand holding a sword), LtStack (stack of stones with a number badge), LtWeight (iron weight), LtSearch (magnifying glass)
Row 3: LtCatBlock (grass dirt voxel block), LtCatWeapon (steel sword), LtCatTool (pickaxe), LtCatFood (red apple), LtCatMedicine (first-aid kit), LtCatAmmo (three brass bullets)
Row 4: LtCatKey (old brass key), LtCatResource (wood logs and an iron ingot), LtCatClothing (jacket), LtCatNote (paper scroll), LtCatMisc (cardboard box with a question mark), LtCatContainer (canvas backpack)
```

## 3) lootr_02 – náhledy 5 stylů inventáře (→ lootr/icons/LtStyle*.png)
```
Create one image: a 3 columns × 2 rows sheet with 5 square thumbnails of original video-game inventory screens (sixth
cell empty), each in its own rounded square card, on a flat dark background #121315, even spacing. NO text, no
letters, no logos, not copied from any existing game.
1) Blocky: light grey pixel-art panel with bevelled square slots in a 9-column grid and a hotbar row at the bottom,
a few pixel-art items (sword, apple, stone block).
2) Survival list: two side-by-side dark brown-grey panels with rows of small item icons and thin weight bars, muted
gritty tones.
3) Retro horror: PS1-era survival horror item screen – black background, two columns of big dark slots with a red
selection frame on the left, a large low-poly handgun on the right, film grain, dim light.
4) Case grid: an open brown leather briefcase with a dark green grid inside, items of different sizes (rifle 4×2,
pistol 2×2, grenades 1×2, herbs 1×1) fitted like a puzzle.
5) Modern: dark glassy rounded panel, rounded slots with colored rarity borders (green, blue, purple, gold), a detail
panel on the right with a big item render.
```

## 4) lootr_03 – ikona nástroje / logo (→ tools_hub/icons/tool_lootr.png)
```
A square 1:1 app icon for a game-development tool about items and inventories: a stylized open wooden treasure chest
with golden metal bands, warm golden light spilling out, a sword, an apple and a potion floating above it, on a dark
charcoal rounded-square background with a soft warm vignette. Modern semi-flat 3D game-icon style, crisp edges, strong
silhouette readable at 32 px. NO text, no letters.
```

## 5) lootr_04 – obálka na výšku 2:3 (→ tools_hub/covers/lootr_capsule.jpg)
```
Vertical 2:3 key art for a game-dev tool about items and inventories: a dark cosy dungeon storeroom, an open treasure
chest in the center glowing with golden light, floating rounded inventory slots around it holding a sword, a pickaxe,
an apple, a potion, a key and ammo, subtle UI grid lines in the air, warm gold #E8B04A and deep charcoal palette,
cinematic lighting, painterly-3D game art style, empty space in the top third. NO text, no letters, no logos.
```

## 6) lootr_05 – obálka na šířku ~2,14:1 (→ tools_hub/covers/lootr_hero.jpg)
```
Wide cinematic banner, aspect ratio about 2.14:1, for a game-dev tool about items and inventories: on the left an
open glowing treasure chest, in the middle a floating translucent inventory grid with item icons (sword, apple,
potion, key, pickaxe, ammo), on the right a first-person hand holding a sword, dark charcoal background with warm
golden light #E8B04A, painterly-3D game art style. NO text, no letters, no logos.
```

## 7) lootr_06 – sloty stylu Blocky (→ lootr/skins/blocky)
```
A 2×2 sheet of four square pixel-art game-UI tiles on a solid magenta background #FF00FF, even spacing, NO text.
Crisp hard pixels, no anti-aliasing, 16×16-pixel look scaled up. Order:
1) inventory slot: dark grey inset square with a 2-pixel bevel (dark top-left edge, light bottom-right edge);
2) the same slot with a thick white pixel selection frame;
3) window panel for 9-slice: light grey raised panel with a pixel bevel and 1-pixel black outline, plain flat center;
4) hotbar slot: translucent dark square with a thin grey pixel frame.
```

## 8) lootr_07 – sloty stylu Survival List (→ lootr/skins/survival)
```
A 2×2 sheet of four square game-UI tiles on a solid magenta background #FF00FF, even spacing, NO text. Gritty,
muted, desaturated survival-game look. Order:
1) slot: dark worn charcoal square with a thin brownish-grey border;
2) the same slot with a muted gold border;
3) window panel for 9-slice: dark semi-transparent panel with a thin worn brass border and slightly scratched corners,
plain flat center;
4) hotbar slot: small dark square with a faint border.
```

## 9) lootr_08 – sloty stylu Retro Horror (→ lootr/skins/horror)
```
A 2×2 sheet of four square low-resolution PS1-era survival horror UI tiles on a solid magenta background #FF00FF, even
spacing, NO text. Dithered, 1997 console look. Order:
1) slot: black square with a thin cold grey metal frame;
2) the same slot with a deep blood-red frame;
3) window panel for 9-slice: black panel with a thin grey double-line frame and dithered noise, plain flat center;
4) hotbar slot: dark square with a faint green-grey frame.
```

## 10) lootr_09 – sloty stylu Case Grid (→ lootr/skins/case)
```
A 2×2 sheet of four square game-UI tiles on a solid magenta background #FF00FF, even spacing, NO text. Attaché case
look. Order:
1) slot: dark green felt grid cell with a thin darker line border;
2) the same cell with a bright green glowing border;
3) window panel for 9-slice: brown leather briefcase panel with stitched edges and brass corners, plain flat center;
4) hotbar slot: dark leather square with stitching.
```

## 11) lootr_10 – sloty stylu Modern (→ lootr/skins/modern)
```
A 2×2 sheet of four square modern game-UI tiles on a solid magenta background #FF00FF, even spacing, NO text. Order:
1) slot: rounded translucent dark glass square with a thin light border;
2) the same slot with a glowing cyan #59C7FF border;
3) window panel for 9-slice: large rounded dark glass panel with a 1-pixel light border and soft inner gradient, plain
flat center;
4) hotbar slot: smaller rounded glass square.
```
