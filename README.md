<p align="center">
  <img src="docs/images/logo.png" alt="APGE – Arnie Production Game Engine" width="420">
</p>

<p align="center">
  <b>Herní engine pro velké otevřené světy s vestavěnými studii na modely, budovy, pixel art, malování a filmové scény.</b><br>
  Postavený na upraveném Godotu 4.7.2 (Vulkan) – jeden soubor <code>APGE.exe</code>, nic dalšího se neinstaluje.
</p>

<p align="center">
  <a href="https://github.com/eda9777cz-gif/apge/releases/latest"><b>⬇ Stáhnout nejnovější verzi</b></a> ·
  <a href="#funkce">Funkce</a> ·
  <a href="#nástroje">Nástroje</a> ·
  <a href="#instalace">Instalace</a> ·
  <a href="#dokumentace">Dokumentace</a>
</p>

![APGE](docs/images/splash.jpg)

## Snímky

| Knihovna nástrojů | Paint – malování ve stylu Krity |
|---|---|
| ![Tools Library](docs/images/tools-library.jpg) | ![Paint](docs/images/paint.jpg) |
| **Pixel Studio – pixel art jako Aseprite** | **Správce projektů** |
| ![Pixel Studio](docs/images/pixel-studio.jpg) | ![Project Manager](docs/images/project-manager.jpg) |

![Editor](docs/images/editor.jpg)

**Paint – předvolby štětců** (tužka, pero, fix, airbrush, štětce, akvarel, olej, uhel, křída, rozmazání a blur přes barevné pruhy, tráva, listí, mraky, kámen, šum, kapky, šrafy, tečky, štětiny, textura):

![Paint – štětce](docs/images/paint-brushes.jpg)

**Paint – vrstvy** (skupina, režimy Multiply / Soft Light, maska, vrstva výplně):

![Paint – vrstvy](docs/images/paint-layers.jpg)

**Paint – výběry a transformace** (výběr elipsou, perspektiva vybraných pixelů):

![Paint – výběry](docs/images/paint-selection.jpg)

**Paint – filtry a barvy** (okno Levels s histogramem a živým náhledem, popředí / pozadí, historie, palety):

![Paint – filtry](docs/images/paint-filters.jpg)

**Paint – bezešvé textury** (Wrap Around: kreslení přes okraj s náhledem 3 × 3):

![Paint – dlaždicování](docs/images/paint-tiling.jpg)

**Tablet Settings** (křivka tlaku pera sdílená Paintem, Klay a Landscape, výběr ovladače, tester):

![Paint – tablet](docs/images/paint-tablet.jpg)

**Paint – úvodní obrazovka** (nové dílo z karet, nedávná díla s náhledy):

![Paint – úvod](docs/images/paint-home.jpg)

**Paint – vektory** (obdélník, elipsa, Bézierovo pero, volná ruka; ostré při jakémkoli přiblížení, export SVG):

![Paint – vektory](docs/images/paint-vector.jpg)

**Paint – pomocníci pohledu** (pravítka, vodítka, mřížka, perspektivní pomocník s přichytáváním tahů, referenční obrázek):

![Paint – pomocníci](docs/images/paint-view.jpg)

**Paint – editor štětců** (předvolby po skupinách, kreslení do náhledu, hustota vzoru a rozptyl, barevná náhoda, průběh tahu, tvary hrotu, křivka tlaku):

![Paint – editor štětců](docs/images/paint-brush-editor.jpg)

**Klay – nový vzhled** (lišta nástrojů se skupinami, segmentový přepínač režimů, Outliner, panel textur):

![Klay](docs/images/klay.jpg)

**Materials – nový vzhled** (knihovna s kategoriemi, náhled s tvary a světly, pruh kanálů textur, sekce vlastností):

![Materials](docs/images/materials.jpg)

**Nimbr** (dříve Sky) – návrh a zapečení oblohy, galerie předvoleb:

![Nimbr](docs/images/nimbr.jpg)

**Scenr** (dříve Cutscenes) – cutscény s kamerami a sekvencerem:

![Scenr](docs/images/scenr.jpg)

## Funkce

**Editor**
- Moderní tmavý vzhled ve stylu Unreal Engine 5, vlastní ikony, přehledné panely a karty.
- **Prohlížeč obsahu** místo FileSystemu: strom složek, oblíbené, kolekce, filtry, náhledy modelů a textur, Content Drawer (Ctrl+Space) a příkazový řádek Cmd.
- **Správce projektů**: karty projektů, filtry All / Recent / Favorites, detail projektu, šablony (3D, 2D, Mobile, Web).
- Hra se spouští v samostatném okně, aktualizace enginu jedním klikem (Tools → Check for updates).

**Svět a vykreslování**
- Obří otevřené světy: terén s malováním a sochařením (Landscape), mapa světa, streamování oblastí.
- Generátor světa: biomy, porost, počasí a barva vody podle biomu, létající ostrovy a jeskyně.
- Silnice s pruhy, čarami, chodníky, obrubníky a značením.
- AAA vizuál na Vulkanu: DDGI (globální osvětlení paprsky), Bake Lighting (lightmapy + sondy odrazů), paralaxní mapování (POM) se stíny reliéfu, podpovrchový rozptyl a lom světla, interiéry za okny, decaly, vítr ve vegetaci a tráva, occlusion culling, rychlé paralelní načítání scén.

## Nástroje

Všechny nástroje jsou zabudované v enginu a otevírají se z karty **Tools**:

| Nástroj | Co umí |
|---|---|
| **Paint** | Malování ve stylu Krity: 25 předvoleb štětců (tužka, pero, akvarel, olej, uhel, křída, rozmazávač, blur, tráva, listí, mraky…), editor štětců s náhledem, rozmazávání barvy, stabilizace tahu, tlak pera s křivkou, vlastní štětce z obrázků a GIMP .gbr, vrstvy s 18 režimy prolnutí, skupinami, maskami, ořezem a zámkem alfy, výběry (obdélník, elipsa, laso, mnohoúhelník, kouzelná hůlka, podle barvy) a transformace (volná, perspektiva, warp), ořez a změna velikosti plátna, 20 filtrů s živým náhledem (rozmazání, ostření, úrovně, křivky, odstín / sytost, vyvážení barev, hrany, pixelizace, půltón…), palety .gpl a historie barev, bezešvé textury (Wrap Around, Offset), export do hry (textura, materiál s normálou a drsností, 2D sprite, UI 9-slice), OpenRaster (.ora), export PNG / JPG / WebP. Další fáze: všechny funkce Krity. |
| **Pixel Studio** | Pixel art jako Aseprite: vrstvy, snímky, tagy, paleta, inkousty (Shading, Lock Alpha…), transformace s RotSprite, tilemapy, slices, Tiled mode, import sprite sheetu, soubory .aseprite. |
| **Klay** | Low-poly modely z kostek a sítí, sochaření, malování na model, kosti a animace. |
| **Brikk** | Budovy a interiéry jako v The Sims: zdi, místnosti, dveře, okna, střechy, schody, nábytek. |
| **Materials** | Textury z fotek, bezešvé textury, normály / drsnost / AO, vrstvy terénu. |
| **Megascans** | Import Quixel Megascans a Fab: hotové scény s materiály, kolizemi a porostem. |
| **World** | Velká mapa světa, terén, oblasti a streamování. |
| **Sky** | Oblohy s volumetrickými mraky, sluncem, měsícem a hvězdami, zapečení do jedné textury. |
| **Particles** | Oheň, kouř, déšť, jiskry a magie z předvoleb a jednoduchých modulů. |
| **Cutscenes** | Filmové scény: záběry kamer, časová osa, dialogy, zvuk, export videa. |
| **Story** | Úkoly, větvené dialogy s dabingem, NPC a spouštěcí zóny. |
| **UI Theme** *(beta)* | Jednotný vzhled menu a HUD s hotovými obrazovkami. |
| **Vehicles** *(beta)* | Auta jako v GTA: řízení, poškození, světla, zvuky a provoz. |
| **Food Chain** *(beta)* | Zvířata, potravní řetězec a simulace populace. |

## Instalace

Stáhni **APGE-Setup-&lt;verze&gt;.exe** z [Releases](https://github.com/eda9777cz-gif/apge/releases/latest) a spusť ho.
Instaluje se pro aktuálního uživatele (bez admin práv) se zástupci na Ploše a ve Startu; odinstalace v Nastavení › Aplikace.

## Aktualizace

V enginu: karta **Tools → Check for updates**, nebo **Update Now** ve správci projektů. Nová verze se stáhne
a vymění bez reinstalace (stačí restart).

## Dokumentace

- [Příručka projektu (pro vývojáře a AI modely)](docs/HANDBOOK.md)
- [Vydávání nových verzí](docs/RELEASING.md)
- [Kompletní dokumentace projektu](docs/project/APGE.md) · [rozhodnutí (ADR)](docs/project/DECISIONS.md)

---

APGE je postavený na [Godot Engine](https://godotengine.org) (licence MIT). Písmo Minecraft v Pixel Studiu: Craftron Gaming (100% free).
