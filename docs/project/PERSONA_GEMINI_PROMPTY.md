# Persona – prompty pro Gemini (9 samostatných promptů)

Stav 2026-12-14 (ADR-466). Každý prompt vlož zvlášť (klidně do nového chatu). Obrázky ulož do
`Downloads/APGE/Persona/` pod názvem z nadpisu (např. `persona_01.png`), nebo nech jméno od Gemini a napiš mi,
který je který. Když Gemini přidá text, kde nemá být, nebo udělá mřížku jinak, vygeneruj znovu.

## 1) persona_01 – 24 ikon nástroje (→ persona/icons/Pe*.png)
```
Create one square image: a 6 columns × 4 rows grid of 24 equal square cells with game-editor UI icons in this exact
order (left to right, top to bottom). Under each icon a small caption with the EXACT name (light grey, simple
sans-serif). Background: one flat solid color #1E1E1E, no grid lines, no borders, generous empty space between cells.
Style: modern flat-shaded game-UI icons with a subtle 3D feel, chunky readable silhouettes, soft top-left light, thin
dark outline, coral-pink accent #F0567A used consistently, rest in natural colors, same size and line weight
everywhere, readable at 24 px. No text inside the icons.
Row 1: PePresets (three small character busts side by side), PeBlend (triangle with three small heads in the corners
and a pink dot inside), PeFace (low-poly human face, front view), PeBody (low-poly human figure standing, front view),
PeSkin (hand with a skin-tone color swatch), PeEyes (single eye with a colored iris)
Row 2: PeHair (short hairstyle seen from the side), PeBeard (lower face with a beard), PeBrows (two eyebrows), PeTop
(t-shirt), PeBottom (jeans), PeShoes (sneaker)
Row 3: PeAccessory (glasses and a cap), PeSkeleton (simple stick skeleton with round joints), PeAnimation (figure
walking with motion lines), PePose (figure with raised arm and a pink rotation arc), PeRandomize (two dice), PeSymmetry
(face split by a vertical dashed line with arrows to both sides)
Row 4: PeMarkers (face with small pink round drag handles), PeRegion (face with the nose area highlighted pink),
PeLook (CRT monitor with a pixelated face), PeSave (floppy disk with a small head), PeExportKlay (clay figure with an
arrow), PeAddScene (character standing on a small ground tile with a green plus)
```

## 2) persona_02 – maskot (→ persona/art/PersonaMascot.png, logo složím sám)
```
A friendly mascot for a game-dev character creator tool: a small low-poly PS1-style wooden artist mannequin
(articulated drawing doll) with a cheerful painted face, waving one hand, holding a tiny coral-pink #F0567A paint
brush, a few pink sparkles around it. Semi-flat 3D game-mascot style, visible flat-shaded low-poly facets, soft
lighting, crisp edges, strong silhouette, centered, full body visible with margin around it. Background: one flat
solid color #1E1E1E, no gradient, no shadow on the background. NO text, no letters.
```

## 3) persona_03 – ikona a obálka do Tools (→ tools_hub/icons/tool_persona.png, covers/persona_*.jpg)
```
Create one wide image (16:9) split into two parts side by side, separated by a wide gap of flat #1E1E1E.
LEFT (square): an app icon for a character creator: rounded square tile with a coral-pink #F0567A to deep purple
gradient, in the middle a white low-poly human bust (head and shoulders) with flat-shaded facets, subtle long shadow.
RIGHT (16:9 card cover): a moody promotional scene of four different low-poly PS1-style game characters standing in a
row (a man in a leather jacket, a woman in a yellow sweater, an older man in a suit, a young woman in a floral dress),
low-resolution photographic textures, slightly jittery 1998 console look, soft pink and teal rim lights, dark studio
background. NO text, no letters, no logos anywhere.
```

## 4) persona_04 – fotky obličejů, muži (→ persona/faces/*.png)
```
Create one image: a 4 columns × 2 rows grid of 8 equal square tiles on a flat #1E1E1E background with wide gaps,
no text. Each tile is a front-facing photographic face texture for a low-poly video game character: one fictional
adult man per tile, looking straight into the camera, neutral expression, mouth closed, head perfectly frontal and
centered, face filling the tile from just above the hairline to just below the chin, ears visible at the edges, even
flat studio lighting without shadows or highlights, no glasses, no jewelry, very short hair or hair pulled back so the
forehead is free, plain light-grey background inside the tile. Variety: different ages (20 to 70), skin tones and
face shapes; tile 3 has a short beard, tile 6 has stubble, tile 8 is bald. Realistic photo, but slightly
low-resolution like a 1990s game texture.
```

## 5) persona_05 – fotky obličejů, ženy (→ persona/faces/*.png)
```
Create one image: a 4 columns × 2 rows grid of 8 equal square tiles on a flat #1E1E1E background with wide gaps,
no text. Each tile is a front-facing photographic face texture for a low-poly video game character: one fictional
adult woman per tile, looking straight into the camera, neutral expression, mouth closed, head perfectly frontal and
centered, face filling the tile from just above the hairline to just below the chin, ears visible at the edges, even
flat studio lighting without shadows or highlights, no glasses, no jewelry, hair pulled back tightly so the forehead
and ears are free, light natural makeup, plain light-grey background inside the tile. Variety: different ages (18 to
70), skin tones and face shapes. Realistic photo, but slightly low-resolution like a 1990s game texture.
```

## 6) persona_06 – látky (→ persona/fabrics/*.png)
```
Create one square image: a 4 columns × 4 rows grid of 16 equal square tiles separated by thin gaps of flat #1E1E1E,
no text, no borders. Each tile is a flat, evenly lit, seamless tileable fabric texture seen straight on (no folds,
no shadows, no perspective), slightly low-resolution like a 1990s game texture. In this exact order:
Row 1: blue denim, black leather, white cotton jersey, grey melange sweatshirt fleece
Row 2: red-black flannel check, dark wool suit fabric with fine pinstripes, bright orange prison jumpsuit cotton,
olive military canvas
Row 3: woodland camouflage, white fabric with small pink roses, yellow ribbed knit, navy tracksuit nylon
Row 4: brown corduroy, khaki chino twill, black-white houndstooth, white lace
```

## 7) persona_07 – přední díly oblečení (→ persona/garments/*.png)
```
Create one image: a 4 columns × 3 rows grid of 12 equal square tiles separated by wide gaps of flat #1E1E1E,
no text. Each tile shows ONE clothing item laid perfectly flat, front view, centered, filling the tile, evenly lit,
no shadows, no person, no hanger, plain light-grey background, slightly low-resolution like a 1990s game texture.
In this exact order:
Row 1: white t-shirt with a small grey chest logo shape, black zip hoodie with drawstrings, brown leather jacket
open with an orange hoodie inside, light-blue button-up shirt
Row 2: grey suit jacket with white shirt and dark tie, yellow ribbed sweater, white summer dress with small pink
roses, orange jumpsuit with chest pocket
Row 3: blue jeans, denim knee-length shorts, navy track pants with white side stripes, olive cargo trousers
```

## 8) persona_08 – vlasy a vousy (→ persona/hair/*.png)
```
Create one image: a 4 columns × 2 rows grid of 8 equal square tiles separated by wide gaps of flat #1E1E1E, no text.
Each tile is a flat, evenly lit, seamless tileable hair texture for low-poly game hair cards, strands running from top
to bottom, slightly low-resolution like a 1990s game texture, no background visible inside the tile.
In this exact order: short black hair, medium brown wavy hair, long straight dark-brown hair, blond hair, red hair,
grey hair, tight black curly hair, short beard stubble on skin
```

## 9) persona_09 – boty a doplňky (→ persona/accessories/*.png)
```
Create one image: a 4 columns × 2 rows grid of 8 equal square tiles separated by wide gaps of flat #1E1E1E,
no text, no brand logos. Each tile shows ONE item, flat and evenly lit, plain light-grey background, slightly
low-resolution like a 1990s game texture. In this exact order: white sneaker side view with one simple dark
side stripe, black leather boot side view, brown loafer side view, red canvas high-top side view, black sneaker top view,
black rectangular glasses front view, navy baseball cap side view, silver wristwatch top view
```

## 10) persona_10 – hlava ze 4 stran (opakuj s jinými lidmi; → persona/heads/<id>_front|right|left|back.png)
Za [PERSON 1] a [PERSON 2] dosaď popis (např. „man, 30s, European, square jaw“).
```
Create one wide image: a reference turnaround sheet of TWO different fictional people, one person per row (2 rows × 4 columns of equal panels, wide gaps of flat #1E1E1E between panels, no text, no labels). Columns in this exact order: 1 FRONT view, 2 RIGHT side profile (person looks to the left of the image), 3 LEFT side profile (person looks to the right of the image), 4 BACK view. Row 1: [PERSON 1]. Row 2: [PERSON 2]. Rules for every panel: the SAME person in all four views of a row; completely shaved bald head, clean-shaven face, natural eyebrows; neutral expression, mouth closed, eyes open looking straight ahead; head perfectly upright, orthographic camera at eye height, no perspective distortion; the head and neck fill the panel from the top of the skull (touching the top edge) down to the base of the neck, the eyes exactly at the vertical middle of the panel, ears fully visible; flat, even, shadowless studio lighting; plain light grey background #D0D0D0 inside each panel; bare shoulders cut off at the bottom edge; realistic photo, slightly low-resolution like a 1990s video game texture.
```

## 11) persona_11 – vousy (→ persona/overlays/beard_*.png)
Viz odpověď v chatu 2026-12-14 (8 druhů na purpurovém pozadí #FF00FF).

## 12) persona_12 – obočí a duhovky (→ overlays/brow_*.png, iris_*.png)
## 13) persona_13 – kůže těla, 8 tónů (→ persona/skin/*.png)
## 14) persona_14 – vrásky 40 / 60 / 80 let (→ overlays/age_*.png)
Rozřezání: `cut_persona_gemini.py` (mapa FILES a HEAD_SHEETS – nový list hlav přidat do HEAD_SHEETS).

## 15–20) Oblečení jako střihy (ADR-468, nahrazují 6, 7 a boty z 9)
Bílé kusy (barva a vzor se násobí), tyrkysové #00C8FF lemy (vlastní barva), purpurové #FF00FF pozadí; u každého kusu
předek, záda a rukáv. Rozřezání: `cut_persona_kits.py <Downloads/APGE/Persona> <apge_native>` (mapa SHEETS – kusy se
hledají podle obrysu, pořadí řádek → sloupec; nový list přidat do SHEETS) → `persona/kits/<id>_<front|back|sleeve|side|top>.png`;
látky `cut_persona_fabrics.py <obrázek> <apge_native>` → `persona/fabrics/*.png` (šedé, opakovatelné).
15 trička a mikiny (tshirt, longsleeve, tank, hoodie), 16 košile / svetr / bunda / sako, 17 šaty / kombinéza / sukně,
18 kalhoty (jeans, trousers, track, cargo, shorts, hotpants), 19 boty (bok, shora, zezadu), 20 látky 4×4 šedé.
Plné znění promptů: odpověď v chatu 2026-12-15. Vlastní kus: bílý kus + tyrkysové lemy na purpurovém / průhledném
pozadí, v Personě Clothing › Replace… (uloží se do `res://persona_lib/kits/`).
