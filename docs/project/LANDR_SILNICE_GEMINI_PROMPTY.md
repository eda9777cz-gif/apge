# Landr – panel silnic: prompty pro Gemini (2 samostatné prompty)

Stav 2026-12-12 (ADR-464). Každý prompt vlož zvlášť (klidně do nového chatu). Obrázky ulož do
`Downloads/APGE/Landr/` jako `landr_roads_01.png` a `landr_roads_02.png` (nebo nech jméno od Gemini a napiš mi,
který je který). Rozřežu je skriptem `cut_landr_roads_gemini.py`. Dokud grafika není, panel používá náhradní
ikony a náhledy typů silnic kreslí sám z profilu silnice.

## 1) landr_roads_01 – 24 ikon panelu silnic (→ landr/icons/Ln*.png)
```
Create one image: a 6 columns × 4 rows grid of 24 equal square cells with game-editor UI icons in this exact
order (left to right, top to bottom). Under each icon a small caption with the EXACT name (light grey, simple
sans-serif). Background: one flat solid color #1E1E1E, no grid lines, no borders, generous empty space between cells.
Style: must match an existing set of road-tool icons: flat slate-grey asphalt (#3A4046) roads seen from above or at a
slight isometric angle, crisp white lane lines and curbs, teal accent #2EC4B6 for the highlighted part (arrows,
handles, plus signs), red #E5484D only for delete actions, green #4CC38A only for add/confirm, thin dark outline,
soft top-left light, chunky readable silhouettes, same size and line weight everywhere, readable at 24 px. No text
inside the icons.
Row 1: LnEditRoad (curved road with three teal round drag handles on it and a small mouse cursor), LnBlocks (2×2 town
blocks: a grid of streets around four square blocks with tiny houses), LnJunctionPlus (+ crossroads of two roads seen
from above), LnJunctionT (T junction from above), LnJunctionL (L corner, two roads meeting at a right angle with a
rounded corner), LnJunctionY (Y fork, one road splitting into two)
Row 2: LnRoundabout3 (roundabout with 3 arms, teal circular arrows on the ring), LnRoundabout4 (roundabout with 4 arms,
teal circular arrows), LnConnect (two road ends meeting with a teal chain link between them), LnCloseLoop (a road
forming a closed rounded rectangle loop, teal arrow closing the gap), LnStreetCorners (road turning 90° with a tight
rounded corner and a teal arc showing the radius), LnSnap (road end with a teal magnet pulling another road end)
Row 3: LnExtend (straight road with a dashed continuation and a teal arrow at its end), LnInsertPoint (road with two
handles and a green plus between them), LnSplit (straight road cut in two by teal scissors), LnDeleteStretch (road with
one stretch highlighted red and crossed out), LnReverse (road with two teal arrows pointing in opposite directions),
LnDeleteRoad (road piece with a red trash can)
Row 4: LnApplyType (road piece with a teal paint roller over it), LnLanesAdd (road cross-section with lanes and a green
plus), LnLanesRemove (road cross-section with lanes and a red minus), LnMedian (four-lane road with a green grass median
strip in the middle), LnCrosswalk (zebra crosswalk stripes across a road), LnShapeTerrain (road lying on a hill with the
ground cut flat under it, small teal shovel)
```

## 2) landr_roads_02 – náhledy typů silnic (→ landr/art/roads/*.jpg, karty „Road type“)
```
Create one wide image (16:9): a 5 columns × 2 rows grid of 10 equal tiles, each tile 16:9, separated by wide gaps of
one flat solid color #1E1E1E (no borders, no captions, no text anywhere). Every tile is a straight road segment seen
exactly from above (orthographic top-down, the road runs horizontally across the whole tile, centered), realistic but
clean game-art style with soft lighting, light green grass on both sides, the road fills about 60–70 % of the tile
height so the widths can be compared. Same scale and same sun direction in all tiles.
Tiles in this exact order (left to right, top row first):
1 town street: 2 lanes with a dashed white center line, raised light-grey concrete sidewalks with curbs on both sides
2 country road: 2 lanes, dashed white center line, solid white edge lines, gravel shoulders
3 country road: 2 lanes, double solid yellow center line, solid white edge lines
4 highway: 4 lanes, dashed white lane lines, solid edge lines, wide shoulders
5 boulevard: 4 lanes, dashed lane lines, wide sidewalks with small trees on both sides
6 alley: 1 narrow lane of older asphalt, no lines, cracked edges
7 divided road: 4 lanes with a raised grass median with curbs in the middle
8 highway: 6 lanes with a concrete median barrier in the middle, solid edge lines
9 expressway: 4 lanes with steel guardrails along both edges
10 dirt track: a narrow packed-earth track with two tire ruts and grass between them, no asphalt
```
