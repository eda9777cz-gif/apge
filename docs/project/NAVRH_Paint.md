# Návrh: APGE Paint – kreslení ve stylu Krity (8. 12. 2026, schváleno; P1 hotovo – ADR-391, 2026.12.75; P2 hotovo – ADR-392, 2026.12.76; P3 hotovo – ADR-393, 2026.12.77; P4 hotovo – ADR-394, 2026.12.78; P5 hotovo – ADR-395, 2026.12.79; P6 hotovo – ADR-396, 2026.12.80)

> **Pro další model:** tento dokument je samostatný. Pracuj po fázích (P1 → P8), každou fázi dokonči celou
> (kód, test, ADR v `DECISIONS.md`, build, vydání na GitHub podle `RELEASING.md`), teprve pak další. Kontext projektu:
> `AGENTS.md`, `docs/HANDBOOK.md`. Uživatel píše česky a chce stručné odpovědi; co není ověřené v GUI, označ
> „neověřeno v GUI“. Grafiku (logo, obálky, ikony) dodá uživatel z Gemini – prompty jsou v sekci 7.

## 1. Cíl a rozsah
Nástroj v knihovně Tools (karta hlavní obrazovky „Paint“, jako Pixel Studio / Klay) pro malování v plném rozlišení:
**concept art a ilustrace, 2D grafika do hry (postavy, pozadí, UI), textury pro 3D** (bezešvé kreslení s dlaždicováním,
export do Materials). Vzor: Krita (rozložení, štětce, vrstvy, filtry). Malování přímo na 3D model a animace = pozdější fáze.
Předpoklady (uživatel na otázky neodpověděl, 8. 12.): funkce štětce + tlak pera, vrstvy + masky, filtry; formát
vlastního díla OpenRaster (.ora, umí ho Krita i GIMP) + export PNG / JPG / WebP; .kra a .psd později;
vzhled = rozložení Krity v barvách a prvcích UI enginu (ADR-385).

## 2. Architektura (stejná jako Pixel Studio)
- Zdroj: `tools/engine_build/apge_native/paint/` (GDScript, `core/` + `ui/` + `icons/` + `brushes/` + `art/`), packer `gen_paint.py`
  → `module/apge_paint_files.gen.h`, plugin `module/apge_paint_studio_editor.{h,cpp}` (NE `apge_paint_editor` – to je štětec Cloth / Hair, ADR-231) (rozbalí do `res://.godot/apge/paint/<hash>/`,
  hlavní obrazovka „Paint“), záznam v `tools_hub/core/th_registry.gd` (id `paint`, kategorie `2D`, cover `paint`).
- **Výkon (stav P1):** vrstva = jeden SubViewport plátna (do 8192), otisky štětce na GPU, barvy předem vynásobené alfou,
  převody (přímá alfa, skládání) v pomocném SubViewportu; Zpět / Znovu = celý snímek vrstvy (limit 600 MB).
  **Do budoucna:** dlaždice 256 × 256 jen s obsahem (paměť u velkých pláten), Zpět / Znovu po dlaždicích, skládání
  vrstev s režimy prolnutí shaderem.
- Nativní pomoc jen kde je nutná: tlak a náklon pera (`InputEventMouseMotion.pressure / pen_inverted / tilt` – Godot je
  má; na Windows ověřit Windows Ink / WinTab, případně `display/window/tablet_driver`), dekódování .kra / .psd v C++ (P7).

## 3. Rozložení UI (jako Krita, styl APGE)
Nahoře menu (File, Edit, View, Image, Layer, Select, Filter, Settings) a lišta voleb štětce (velikost, krytí, tok,
režim prolnutí, stabilizace, zrcadlení). Vlevo svislá lišta nástrojů (skupiny jako v Pixel Studiu ADR-383). Uprostřed
plátno (otáčení, zoom, zrcadlení pohledu, navigátor). Vpravo doky: **Barvy** (kolo / trojúhelník, HSV, historie,
palety), **Štětce** (náhledy předvoleb, štítky, oblíbené), **Vrstvy** (náhledy, oko, zámek, krytí, režim, masky,
skupiny), **Navigátor**. Dole stavový řádek (rozměr, zoom, tlak pera, paměť). Pop-up paleta na pravé tlačítko (jako
Krita: kruh oblíbených štětců + barvy). Domovská obrazovka: nové dílo (rozměry, DPI, pozadí, předvolby „Concept 1920×1080“,
„Texture 2048 tileable“, „Sprite 1024“, „UI 512“), nedávná díla s náhledy.

## 4. Fáze (každá = samostatné vydání)
| Fáze | Obsah | Hotovo, když |
|---|---|---|
| **P1 Kostra ✅ (ADR-391, 2026.12.75)** | plugin + karta Paint, domovská obrazovka, nové dílo, plátno s dlaždicemi, zoom / posun / otočení, 1 kulatý štětec s tlakem (velikost + krytí), guma, kapátko, Zpět / Znovu, uložení .ora + export PNG | test: tah přes 3 dlaždice, tlak mění šířku, .ora uloží a načte stejné pixely |
| **P2 Štětce ✅ (ADR-392, 2026.12.76)** | engine štětců: dab s tvarem (kruh, čtverec, textura), tvrdost, rozestup, rozptyl, rotace podle tahu, textura papíru, smudge (rozmazávání barvy), tok, stabilizátor (vážený průměr / lano), křivky tlaku; 25 předvoleb (tužka 2B, inkoustové pero, fix, airbrush, kulatý štětec, plochý štětec, akvarel, olej, uhel, křída, rozmazávač, blur, guma tvrdá / měkká, texturové štětce: tráva, listí, mraky, kámen, šum…); dok Štětce s náhledy tahu | každá předvolba má náhled; test dab / rozestup / tlak |
| **P3 Vrstvy ✅ (ADR-393, 2026.12.77)** | vrstvy a skupiny, krytí, režimy prolnutí (Normal…Luminosity, jako ADR-298), alfa zámek, ořezová vrstva, masky (kreslení do masky), vrstva výplně, duplikace, sloučení, zploštění | test skládání proti referenci |
| **P4 Výběry a transformace ✅ (ADR-394, 2026.12.78)** | obdélník, elipsa, laso, polygon, kouzelná hůlka, podle barvy, prolnutí okraje, pochodující mravenci; posun, měřítko, otočení, deformace (mřížka, perspektiva), zrcadlení; ořez plátna, změna velikosti | test výběr + transformace |
| **P5 Barvy a filtry ✅ (ADR-395, 2026.12.79)** | výběr barev (kolo, trojúhelník, HSV, hex), historie, palety (.gpl, sdílené s Pixel Studiem); filtry: rozmazání (Gauss, pohyb), ostření, šum, úrovně, křivky, odstín / sytost, jas / kontrast, barevné vyvážení, invertovat, posterizace, prahování; náhled živě | test filtrů na vzorovém obrázku |
| **P6 Textury a hra ✅ (ADR-396, 2026.12.80)** | režim dlaždicování (kreslení přes okraj, náhled 3 × 3 – jako Tiled mode ADR-381), export do `res://textures`, „Send to Materials“ (založí materiál), export pro 2D (PNG + Sprite2D / TextureRect), export UI (9-slice okraje) | test bezešvého okraje |
| **P7 Formáty** | Krita .kra (zip: `maindoc.xml` + vrstvy) import / export, Photoshop .psd import (vrstvy, režimy) a export, WebP / JPG s kvalitou | test: soubor z Krity → vrstvy sedí |
| **P8 Navíc** | referenční obrázky (plovoucí), zrcadlové kreslení, perspektivní pomocné čáry (1–3 úběžníky), pravítka, pop-up paleta, vlastní zkratky (jako fáze 4 Pixel Studia); později animace (časová osa, onion skin) a malování na 3D model (s Klay) |

## 4b. Úplná shoda s Kritou (požadavek uživatele 8. 12.: „komplet všechny funkce Krity“)
Kontrolní seznam funkcí Krity 5 rozdělený do fází (kromě P1–P8 výše přibývají P9–P12). Každý bod = funkce, kterou
nástroj musí mít; při práci odškrtávat zde.
- **Štětcové enginy (P2, P9):** Pixel (dab), Color Smudge (míchání barev, smudge length, color rate), Bristle (štětiny),
  Shape, Spray (částice), Hatching (šrafování), Grid, Curve, Dyna (dynamika), Sketch, Particle, Clone, Filter (štětec
  filtru), Deform (posun / zvětšení / rotace pixelů), Tangent Normal (malování normálových map), Quick, MyPaint (.myb);
  editor štětců: tvar (auto / predefined / text / clipboard), maska štětce, textura, rozptyl, dynamika senzorů (tlak,
  náklon X/Y, rotace pera, rychlost, vzdálenost, náhoda, fade, čas), křivky senzorů, režimy prolnutí tahu,
  „wash / build-up“, maskovací štětec, štítky a sady štětců, import .kpp / .bundle / .abr (Photoshop) / .gbr / .gih.
- **Stabilizace tahu (P2):** ✅ None, Basic, Weighted, Stabilizer (lano + dotažení) – ADR-392; Pixel art (P9 pixel-perfect).
- **Hotovo v P2 (ADR-392):** enginy Pixel (dab), Color Smudge (režim smearing: délka + color rate), Blur; tvar auto (kruh / čtverec + tvrdost, poměr, úhel), 12 předdefinovaných tvarů, vlastní z obrázku, rozptyl, náhoda (úhel, velikost, krytí), otáčení podle tahu, textura (zrno papíru), tlak → velikost / krytí / tok s křivkou, prolnutí add (záře), import .gbr, editor štětců s náhledem. **Zbývá na P9:** wash / build-up, dulling smudge, Bristle / Shape / Spray / Hatching / Grid / Curve / Dyna / Sketch / Particle / Clone / Filter / Deform / Tangent Normal / MyPaint enginy, senzory náklonu / rychlosti / vzdálenosti / fade, text / clipboard tvar, štítky a sady, .kpp / .bundle / .abr / .gih.
- **Hotovo (ADR-403):** čára, obdélník, elipsa, mnohoúhelník, lomená čára (rastr, obrys štětcem + výplň), výplň (souvislá / podobná / výběr), přechod (lineární, bilineární, radiální, čtvercový, kuželový ×2, spirála ×2, opakování), lupa, multištětec (symetrie, zrcadlo, sněhová vločka), zrcadlové kreslení H / V, pop-up paleta, jen plátno (Tab), celá obrazovka, zkratky Krity + vlastní zkratky. **Zbývá:** dynamický štětec, smart patch, vzorek ve výplni, přechod podle tvaru, kapátko s průměrem, measure, text, kaligrafie, cage / liquify / mesh, mřížka / perspektiva, profily zkratek Photoshop / SAI.
- **Nástroje (P4, P9):** štětec, čára, obdélník, elipsa, polyline, polygon, Bézierova křivka, freehand path, dynamický
  štětec, vícenásobný štětec (symetrie, zrcadlo, překlad, snowflake, kopie), smart patch, výplň (flood, podle barvy,
  přes výběr, vzorek), přechod (lineární, radiální, kuželový, spirála, tvar…), kapátko (vrstva / sloučené, průměr),
  pomocníci (assistant tool), měřítko (measure), referenční obrázky, text (vektorový, SVG), vektorové tvary a úprava uzlů
  (shape edit / select), kaligrafie, transformace (volná, perspektiva, warp, cage, liquify, mesh), posun, ořez,
  mřížka / perspektiva (grid tool), lupa, posun pohledu.
- **Hotovo v P4 (ADR-394):** výběry obdélník, elipsa, polygon, laso, souvislá oblast (hůlka), podobná barva, přidat / ubrat / průnik, prolnutí, zvětšit / zmenšit, ohraničení, vyhlazení, inverze, podle alfy, mravenci, ořez tahů výběrem; nástroje posun (Move), transformace volná / perspektiva / warp (mřížka 4 × 4), zrcadlení, otočení, ořez (Crop); Image: změna velikosti obrazu a plátna, ořez na výběr / obsah, otočení, zrcadlení; schránka (vyjmout, kopírovat, kopírovat sloučené, vložit jako vrstvu). **Zbývá (P9 / P10):** Bézierův a magnetický výběr, výběrová maska malováním, globální výběrová maska, převod výběru na vektor, transformace cage / liquify / mesh s více body, transformační maska, transformace více vrstev naráz.
- **Výběry (P4):** obdélník, elipsa, polygon, laso, souvislá oblast (hůlka), podobná barva, Bézier, magnetický,
  přidat / ubrat / průnik, prolnutí, zvětšit / zmenšit, ohraničení, vyhladit, inverze, výběrová maska (malování
  výběru), globální výběrová maska, převod výběru na vektor.
- **Hotovo (ADR-399):** vektorové vrstvy a tvary – obdélník (zaoblení), elipsa, čára, Bézierovo pero, volná ruka, výběr a transformace tvarů, úprava uzlů (roh / hladký), výplň / čára, pořadí, ostré při jakémkoli přiblížení, .ora (PNG + JSON), export SVG, převod na pixely. **Zbývá:** vektorový text, import SVG, booleovské operace, přechody ve výplni, převod výběru na vektor.
- **Chytré nástroje – hotovo v ADR-413:** Smart select (obdélník / kliknutí / Select Subject), Remove (výplň podle obsahu – výběr i tah štětcem), Cut Out Object to New Layer. **Zbývá:** štětec Quick Selection (tahem přidávat / ubírat), Refine Edge (vlasy), Content-Aware Move, Healing brush.
- **Chování štětců – hotovo v ADR-411:** hustota vzoru (počet otisků, rozptyl napříč i podél), pevný / náhodný rozestup, náhodná kulatost a zrcadlení, náhodný odstín / sytost / jas / míchání s pozadím (i jednou za tah), náběh a vyhasnutí tahu, rychlost → velikost / krytí, nejmenší velikost při tlaku; editor se záložkami. **Zbývá (P9):** senzory jako křivky pro každou vlastnost (tlak / rychlost / vzdálenost / náklon / čas), wet edges, textura vzoru per otisk, enginy spray / sketch / hatching / deform, import .kpp / .abr.
- **Pomocníci pohledu – hotovo v ADR-406:** mřížka + přichytávání, pravítka, vodítka (z pravítek, zámek, přichytávání), perspektivní pomocníci (pravítka, úběžník, perspektiva, elipsy) s přichytáváním tahů, referenční obrázky, přehled. **Zbývá:** fish-eye, spline, 3bodová perspektiva, víc pohledů, pracovní prostory.
- **Formáty – hotovo v ADR-405:** .kra a .psd čtení i zápis (vrstvy, skupiny, pass-through, režimy, masky, ořez, zámky; z Krity klon / filtr / soubor / SVG vektor jako pixely), filtrové vrstvy (bodové filtry), automatické ukládání + obnova, export vrstev do PNG. **Zbývá:** .kra animace, vektorové vrstvy Krity jako vektory, PSD úpravové / textové vrstvy a styly, 16 / 32 bitů, CMYK, filtrové masky, sousedské filtry ve filtrové vrstvě (blur…).
- **Vrstvy – hotovo v ADR-404:** Zpět / Znovu pro strukturu, průchozí skupiny, zámek vrstvy, klonová vrstva, 28 režimů (+ Linear Burn / Light, Vivid / Pin Light, Hard Mix, Divide, Darker / Lighter Color, Grain Extract / Merge), styly vrstvy (stín, vnější záře, obrys), vlastnosti F3. **Zbývá:** filtrová / transformační / colorize maska a filtrová vrstva (P11), souborová vrstva (P7), vnitřní stín / bevel, rozdělení podle barev.
- **Vrstvy – hotovo v P3 (ADR-393):** malířská, skupina (izolovaná), výplňová (barva), průhlednostní maska, ořez (clip), zámek alfy, 18 režimů W3C, duplikace, sloučení, zploštění, .ora. **Zbývá (P10):** pass-through skupin, klonová / vektorová / filtrová / souborová vrstva, výplň vzorem / generátorem, filtrová / transformační / výběrová / colorize maska, dědění alfy, zámek vrstvy, 30+ režimů Krity, vrstvové styly, rozdělení podle barev, Zpět pro strukturu vrstev.
- **Vrstvy (P3, P10) – původní seznam:** malířská, skupina, klonová, vektorová, filtrová, výplňová (barva / vzor / generátor),
  souborová (link na soubor), průhlednostní maska, filtrová maska, transformační maska, výběrová maska, colorize maska
  (barvení line artu); ořezové skupiny, alfa zámek, dědění alfy, zámek, náhled vlastností, 30+ režimů prolnutí (Krita),
  vrstvové styly (stín, záře, obrys – jako PSD), sloučení, zploštění, rozdělení vrstvy podle barev.
- **Barvy (P5):** selektory (kolo, trojúhelník, čtverec, Advanced, Artistic, Digital Mixer, MyPaint), palety (.kpl,
  .gpl, .aco), historie, pop-up paleta, správa barev (sRGB / lineární, profily ICC), hloubky 8 / 16 / 32-bit float
  (HDR), soft-proofing, filtry barev.
- **Hotovo v P5 (ADR-395):** filtry Gauss, pohyb, maska rozostření, medián, přidat šum, úrovně, křivky, odstín / sytost / světlost (+ colorize), jas / kontrast, vyvážení barev, desaturace, inverze, auto kontrast, posterizace, práh, mapa přechodu, hrany, reliéf, pixelizace, půltón; živý náhled, opakování Ctrl+F; barvy: popředí / pozadí, kolo / čtverec / kruh / OK HSL, posuvníky, historie, palety .gpl / .pal / .hex / .png (vlastní sdílené). **Zbývá (P11):** Kuwahara, objektiv, olejomalba, raindrops, small tiles, palettize / index colors, filtr jako vrstva / maska, selektory Advanced / Artistic / Digital Mixer / MyPaint, .kpl / .aco, ICC, 16 / 32bit, soft-proofing.
- **Filtry (P5, P11):** rozmazání (Gauss, pohyb, objektiv, Kuwahara), ostření (unsharp), detekce hran, emboss,
  šum (přidat, odstranit, median), úpravy (úrovně, křivky, HSV, barevné vyvážení, jas / kontrast, desaturace,
  posterizace, prahování, gradient map, palettize, inverze, auto-kontrast), umělecké (halftone, index colors,
  pixelize, oil paint, raindrops, small tiles), mapování (gradient, palette), G'MIC ekvivalenty dle potřeby;
  filtr jako vrstva / maska, náhled živě, opakování posledního filtru.
- **Hotovo v P6 (ADR-396):** wrap-around režim (W, náhled 3 × 3, kreslení i filtry přes okraj), Image › Offset, kontrola švu, export textury / materiálu (Materials, normála + drsnost) / 2D sprite / UI 9-slice. **Zbývá (P8):** pracovní prostory, víc pohledů, overview, mřížky a vodítka, pravítka, assistants, snapping.
- **Pohled a plátno (P6, P8):** wrap-around režim (bezešvé), zrcadlení, otočení, plátno jen pro kreslení (Tab),
  pracovní prostory (uložení rozložení doků), několik pohledů na jeden dokument, navigátor, overview, mřížky
  a vodítka, pravítka, assistants (perspektiva 1/2/3 body, elipsa, koncentrické elipsy, fish-eye, spline,
  vanishing point, paralelní pravítko, infinite ruler), snapping.
- **Animace (P12):** časová osa, snímky a klíče, onion skin, krytí / transformace v čase (animační křivky),
  storyboard docker, audio stopa, export do SpriteFrames / PNG sekvence / GIF / videa (FFmpeg, kde dostupné).
- **Soubory (P7):** .kra (plně), .ora, .psd (vrstvy, masky, režimy, styly), PNG / JPG / WebP / TIFF / EXR / HEIF
  (dle podpory Godotu), import PDF / SVG, export layers, batch export, šablony dokumentů, autosave a obnova.
- **Hotovo mimo fáze (ADR-397):** tablet tester, nastavení křivky tlaku (globální, sdílené s Klay a Landscape), výběr ovladače, senzory náklonu → úhel / velikost.
- **Ostatní (P8, P11):** recorder (záznam postupu), session / autosave, skripty (GDScript místo Pythonu),
  vlastní zkratky a profily (Krita / Photoshop / Paint Tool SAI), tablet tester, nastavení křivky tlaku,
  dokovací panely (Brush Presets, Layers, Tool Options, Advanced Color, History, Snapshot, Overview, Reference,
  Palette, Pattern, Gradient, Small Color, Task Sets, Touch, Log viewer), malování na 3D model (s Klay).

## 5. Klávesové zkratky (jako Krita) – hotovo ADR-403 (úplná tabulka v `ui/pt_shortcuts.gd`, úprava v Settings › Keyboard Shortcuts)
B štětec, E přepínač guma, P kapátko (Ctrl+klik), [ ] velikost, Shift+tah velikost, M zrcadlení pohledu,
4 / 6 otočení, 5 reset otočení, Ctrl+Z / Ctrl+Shift+Z, Ctrl+T transformace, Ctrl+Shift+N nová vrstva, Ins nová vrstva,
Tab skrýt doky, pravé tlačítko pop-up paleta, mezerník posun, Ctrl+mezerník zoom.

## 5b. Vlastní štětce (hotovo v P1, ADR-391)
Panel Štětce › „+“: uložit aktuální štětec jako předvolbu, nový štětec z obrázku (tmavé = barví, max. 256 px),
smazat vybraný vlastní štětec. Ukládá se do `<editor config>/apge_paint_brushes/brushes.json` + `tip_*.png` (sdílené
mezi projekty). P2 (ADR-392): ukládá se celé nastavení štětce (`PtBrush.to_dict`), editor štětců F5, import .gbr. Import .kpp / .abr v P9.

## 6. Testy (vzor Pixel Studio `tests/pixel/`)
`tests/paint/`: tahy a tlak, dlaždice, Zpět / Znovu, vrstvy a prolnutí, výběry, filtry, .ora / .kra / .psd,
dlaždicování; snímky obrazovky přes xvfb (lavapipe). Každá fáze přidá svůj test.

## 7. Grafika z Gemini (dodá uživatel; prompty v chatu 8. 12. 2026)
1. Návrh obrazovky (16:9). 2. Logo „PAINT“ + ikona karty + obálky (capsule 2 : 3, hero) pro Tools Library.
3. List ikon nástrojů a akcí (6 × 6). 4. List náhledů štětců (5 × 5, tah štětce). Rozřezání: jako ikony Pixel Studia
(ADR-382, `/home/claude/pxicons/cut_px.py`) a nástrojů (ADR-389).
