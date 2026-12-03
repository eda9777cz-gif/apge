# Návrh: nástroj Materials (textury, UV, materiály, vrstvy terénu)

Stav: **návrh, neimplementováno**. Zadal uživatel 3. 12. 2026 23:23 jako cíl hned po bodu 2b (výchozí occlusion + face culling).
Před implementací: prostudovat metody (texture packing, stochastic / anti-tiling, triplanar, height blend terénu) a optimalizaci, a doptat se uživatele na nejasnosti.

## Cíl
Jedna karta „Materials“ (v knihovně Tools, přes celé okno, GDScript UI jako ostatní nástroje), kde uživatel:
1. **importuje textury** (přetažení PNG / JPG / TGA / EXR, složka, ZIP; kanály se poznají z názvu jako u Megascans: Albedo/BaseColor, Normal GL/DX, Roughness/Gloss, Metallic, AO, Height/Displacement, Emission, Opacity),
2. **nastaví materiál** (barva / tint, drsnost, kov, síla normály, AO, emise, průhlednost, oboustrannost),
3. **nastaví UV** (měřítko, posun, otočení, UV ve světových souřadnicích, triplanar, anti-repeat = stochastic tiling, detail textura, makro variace na dálku),
4. **použije materiál**: na vybraný objekt, do knihovny `res://materials`, jako **vrstvu terénu APGETerrain** (kreslení štětcem nebo nahrazení výchozích vrstev).

## Rozložení (styl ostatních karet)
- Horní lišta: logo, záložky **Library / Terrain layers**, stav, Import textures…, New material, Save.
- Vlevo: knihovna materiálů s náhledy (koule), filtry (Ground, Rock, Grass, Wood, Metal, Custom), hledání; zdrojem jsou i povrchy z Megascans (Project).
- Střed: 3D náhled (koule / plocha / krychle / **výřez terénu**), světlo (den, západ, mrak), dlaždicový pohled 3×3 pro kontrolu opakování a švů.
- Vpravo: sbalitelné sekce **Textures** (sloty kanálů s přetažením, auto-detekce, přepínač GL/DX, „generovat normálu z výšky“, „drsnost z albeda“), **Surface**, **UV**, **Depth** (napojí se na APGE Parallax z bodu 3), **Optimization** (velikost textur, komprese BC, balení ORM, mipmapy, odhad VRAM).
- Záložka **Terrain layers**: sloty vrstev vybraného APGETerrain (výchozí vrstvy + vlastní), u každé materiál, měřítko UV, pravidla (sklon, výška, šum), prolínání podle výšky (height blend), tlačítko „Paint“ (přepne do Landscape se zvolenou vrstvou), „Reset to default“.

## Technika (k ověření při studiu)
- Výstup: ORMMaterial3D / StandardMaterial3D + komprimované textury (stejná cesta jako `APGEMegascans._texture`), ORM balení v C++ (rychlé).
- Terén: zjistit současné API vrstev APGETerrain (splatmapa, počet vrstev, texture array) – vrstvy jako Texture2DArray kvůli počtu vzorkování.
- Anti-tiling: stochastic tiling (Heitz–Neyret) nebo hex tiling jako volba shaderu; triplanar jen kde je potřeba (cena 3× vzorkování).
- Náhledy materiálů přes EditorResourcePreview, knihovna v cache.

## Popis pro Gemini (grafika: obálka do knihovny Tools + logo)
Obálky v knihovně Tools: capsule 2:3 (na výšku) a hero (široká), zdroj `tools/engine_build/apge_native/cover_art/source/materials.jpg` → `gen_covers.py --overlays` + `compose_covers.py`. Logo jako SVG 16×16 (viewBox 0 0 16 16) dělá Claude.

Prompt (anglicky):
> Key art for a game-engine tool called "Materials". A dark, moody studio scene: a row of glossy material spheres floating above a sculpted terrain patch, each sphere wearing a different realistic PBR surface – wet cobblestone, mossy rock, sand with ripples, brushed metal, cracked mud, fresh grass. Behind them, translucent floating texture swatches (albedo, normal map in purple-blue, roughness in greyscale, height map) are arranged like cards, connected by thin glowing lines to the spheres, suggesting texture channels being combined. The terrain patch below shows smooth painted blends between grass, rock and soil layers. Cinematic lighting with a warm key light and cool rim light, shallow depth of field, high detail, photorealistic, deep charcoal background with a subtle teal accent glow. No text, no logos, no UI. Composition with free space in the lower third for a title. Provide a vertical 2:3 version and a wide 16:9 version.

## Rozhodnutí uživatele (4. 12. 2026 00:05)
- **Terén:** kreslení vlastních vrstev štětcem (Landscape) **i** nahrazení výchozích vrstev APGETerrain.
- **Kategorie:** jen **vlastní kategorie** (na začátku prázdné, uživatel si je tvoří); materiály z kategorií musí jít použít i v **Brikk** (zdi, podlahy, střechy…) a **Klay** (panel textur / malování).
- **UV:** anti-repeat (stochastic tiling), makro variace na dálku, detail textura zblízka. **Triplanar ne.**
- **Pomocníci textur:** bezešvá textura (make tileable), normála z výšky / albeda, drsnost a AO z albeda, jas / kontrast / barva.
- **Narovnání ze screenshotu** (jako sken dokumentu na telefonu, např. fasáda budovy): automatický návrh 4 rohů (detekce čtyřúhelníku) + ruční doladění tažením rohů, perspektivní narovnání na obdélník, pak volitelně rovnou bezešvá textura.
- **Megascans:** importované povrchy se ukážou v knihovně Materials (jdou upravit i dát na terén).
