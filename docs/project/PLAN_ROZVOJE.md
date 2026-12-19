# APGE – plán rozvoje (zbývající body)

Zdroj: dokument uživatele „APGE – Rozšířený plán rozvoje enginu“ (verze 9. 12. 2026, `Downloads\APGE_Rozsireny_plan_rozvoje_UI_stylizace.docx`).
Upraveno 18. 12. 2026 (po ADR-518): **odstraněno vše, co je hotové**. U bodů, které jsou hotové
jen zčásti, je napsáno, co už existuje (s číslem ADR) a co zbývá.

> **Hlavní princip:** APGE má zůstat rozšířeným Godotem, ne nepřehledným balíkem izolovaných funkcí. Každý nový systém
> musí být volitelný, mít rozumné výchozí nastavení, jít použít bez programování a zároveň nabídnout pokročilé možnosti
> profesionálům.

## Co bylo z plánu odstraněno jako hotové

| Bod plánu | Kde je hotový |
|---|---|
| Kontextově stylizované UI studií: Pixel Studio, Paint (Tinkt), Klay, Brikk, Materials (Mattr), World (Atlass), Landscape (Landr), Story, Particles (Embr) | ADR-384, 408, 409, 412–415, 422–425, 433 |
| Jednotný vzhled editoru (UE5), prvky UI, Tools Library, správce projektů, logo | ADR-373, 374, 385–387, 389 |
| Content Browser ve stylu UE, náhledy, plné / prázdné složky, ostré náhledy pixel artu, ikony typů souborů | ADR-375, 376, 400, 410 |
| Tlak pera a jeho křivka, stabilizace (Paint, Klay, Landscape) | ADR-397 |
| Terrain editor (Landr): nové UI, pokládání objektů, výběr, příroda a scatter, Undo jedné akce, klik bez nástroje | ADR-433–437, 441 |
| Silnice: křižovatky, kopírování terénu, víceproudé silnice, svodidla, mosty, vlastní modely | ADR-438, 439, 442–444 |
| Renderovací předvolby kvality a dynamické rozlišení | ADR-277 (Performance / Balanced / Realistic / Cinematic / Custom) |
| PS1 / retro vzhled kamery | ADR-313 (Retro FX) |
| Voda (oceán FFT, řeky, pěna, kaustiky, pohled pod vodu), volumetrická atmosféra a mraky, Sky | ADR-152, 227, 266, 270, 144, 148, 314 |
| Prostorový zvuk, zóny, portály, zvukové banky | ADR-283 |
| Hráč FPP / TPP, NPC, interakce (výzva, E / gamepad), questy a dialogy, vozidla | ADR-279, 312, 320, Vehicles |
| Inventář, pickup, předmět v ruce, truhly, vzhled inventáře bez kódu (Lootr) | ADR-453–458 |
| Multiplayerové uzly (synchronizace, spawn, menu, události) | ADR-282, 310 |
| Velké soubory vydání po částech | ADR-440 |
| Ambientní zvukové zóny s plynulým přechodem (APGEAmbientZone), Landr Blockout (rychlé vyblokování levelu) | ADR-489, 491, 497 |
| 2D hráč (plošinovka, top-down) bez kódu, pixel-perfect nastavení projektu, šablony Platformer 2D a Top-down 2D, hráč ze spritu Pixel Studia | ADR-518 |
| Parallax / vrstvené pozadí jedním uzlem (APGEParallaxBackground) | ADR-519 |
| Studia APGE a akce v Command Palette (Ctrl+Shift+P) | ADR-520 |
| TileSet z Pixel Studia s kolizemi a one-way plošinami (vrstva 2 = plošiny) | ADR-521 |
| Embr: 8 hotových 2D efektů (prach, jiskry, výbuch, kouř, počasí, level up) | ADR-522 |
| 2D pohyb klikáním myši (top-down, RPG, point-and-click) | ADR-523 |
| Autotile z jedné dlaždice (Pixel Studio → TileSet s terénem) | ADR-524 |
| Stíny 2D světel od dlaždic (occludery z Pixel Studia) | ADR-525 |
| 2D plavání (APGEWater2D) a létání, kamera bez chvění | ADR-526 |
| Rozhovory ve 2D (APGEInteractable2D) a šablona RPG 2D | ADR-527 |
| Point-and-click: klik na objekt → hráč dojde a interaguje (šablona RPG 2D) | ADR-528 |
| Střelba ve 2D (APGEShooter2D) a šablona Twin-stick 2D | ADR-529 |
| Pohyb po polích (Grid) s posouváním beden, šablona Puzzle 2D | ADR-530 |
| Sběrné předměty a schopnosti (APGEPickup2D), šablona Metroidvania 2D | ADR-531 |
| Šablona Isometric 2D (izometrický TileSet, Y-sort) | ADR-532 |
| Hranice 2D kamery automaticky podle levelu | ADR-533 |
| Životy, zranění a srdíčka ve 2D (APGEHealth2D) | ADR-534 |
| UI theme z pixel artu (9-slice ze slices Pixel Studia) | ADR-535 |
| Normálové mapy z Pixel Studia pro 2D světla | ADR-536 |
| Autotile s rohy (47 dlaždic, Match Corners and Sides) | ADR-537 |
| Klay Material Layers: vrstvy, chytré materiály, generátory masek, PBR štětec, bake do textur | ADR-538 |
| 2D: akční animace (play_action) a eventy v animaci (kroky, zásah) | ADR-539 |
| 2D: měkké stíny, vypnutí stínů a rozpočet stínů (APGELightQuality2D) | ADR-540 |
| 2D: ladicí režim fyziky F3 i v exportu (APGEDebug2D) | ADR-541 |
| Grafika z Gemini: ikony 2D uzlů, karty šablon, Klay Material Layers, Pixel Studio, Embr 2D | ADR-542 |
| Kontrola projektu (chybějící soubory), autosave Pixel Studia, dotaz na neuloženou práci ve studiích | ADR-543 |
| Adaptivní rozpočet efektů (APGEQuality) | ADR-544 |
| Přehled výkonu F2 za běhu hry (APGEPerfOverlay) | ADR-545 |
| Předvolby kvality Potato a Low | ADR-546 |
| Obnova scén po pádu editoru (autosave kopií, dialog Recover scenes) | ADR-547 |
| Kontrola assetů: možná nepoužité, duplicity, velké soubory | ADR-548 |
| Save System: inventáře, 2D hráč, skupina apge_save, list_saves / delete_save, náhledy | ADR-549 |
| 2D kontrolní body a obnova hráče (APGECheckpoint2D) | ADR-550 |
| 2D nepřítel bez skriptu: hlídka, pronásledování, létání, zašlápnutí (APGEEnemy2D) | ADR-551 |
| Ikony z Gemini: kontrolní bod, nepřítel, přehled výkonu | ADR-552 |
| Interakce 2D: priorita, výzva podle ovladače | ADR-553 |
| Dotykové ovládání pro mobil (APGETouchControls) | ADR-554 |
| Kontrola před exportem (log exportu), opravy ne-ASCII textů v C++ | ADR-555 |
| Zvukové události: náhoda bez opakování, variace, cooldown, limit hlasů, spuštění signálem (APGEAudioEvent) | ADR-556 |
| Varování v editoru u nových uzlů APGE (AudioEvent, Health2D, Interactable2D, Enemy2D) | ADR-557 |
| Styl celé hry: cel, toon, měkký toon, plochý, obrysy (APGEStylize) | ADR-558 |
| Ikony z Gemini: styl hry, zvuková událost, dotykové ovládání | ADR-559 |
| Třídní reference (F1) pro nové uzly APGE | ADR-560 |
| Save System: migrace verzí (save_loading), pravidelný autosave | ADR-561 |
| Načítání scény na pozadí s obrazovkou průběhu (APGESceneLoader) | ADR-562 |
| Kontrola PBR hodnot materiálů (Check Project) | ADR-563 |
| Střílející 2D nepřítel; kontrola ikony a verze před exportem | ADR-564 |
| Šablona Platformer 2D: nepřítel, kontrolní bod, životy | ADR-565 |
| Command Palette: rychlé přidání uzlů APGE | ADR-566 |
| Otřes kamery při zásahu, barvy vrcholů v APGEStylize | ADR-567 |
| Úskok (dash) pro 2D postavu | ADR-568 |
| Sjíždění po zdi a odraz od zdi (2D) | ADR-569 |
| Pohyblivá plošina 2D (APGEMovingPlatform2D) | ADR-570 |
| Nebezpečí (bodáky, láva) a dveře do jiné scény (2D) | ADR-571 |
| Ikony plošiny, nebezpečí a dveří (Gemini prompt 10) | ADR-572 |
| Kvalita 3D pohledů editoru oddělená od hry (Full / Balanced / Light / Potato) | ADR-573 |
| Obrys v pixelech (Screen) a mizení obrysu do dálky (APGEStylize) | ADR-574 |
| Sebrané předměty a schopnosti přežijí návrat do místnosti i save (2D) | ADR-575 |
| Počítadla mincí a klíčů v HUD (2D) | ADR-576 |
| Zamčené dveře na klíč (2D) | ADR-577 |
| Vestavěné pixelové sprity sběrných předmětů (mince, klíč, srdce, drahokam) | ADR-578 |
| Command Palette: Add Coin / Key / Locked Door 2D | ADR-579 |
| Nepřátelé daleko od hráče spí (výkon velkých 2D levelů) | ADR-580 |
| Levnější kreslení sběrných předmětů (sdílená textura, překreslení jen při změně) | ADR-581 |
| Mince v šabloně Platformer 2D | ADR-582 |
| Přemapování kláves: prohození při konfliktu, Esc = zrušit | ADR-583 |

---

## 1. Pravidla vývoje (platí pro každou funkci)

- Zachovat kompatibilitu s Godotem: standardní projekty, uzly, GDScript a běžné workflow musí dál fungovat.
- Každá větší funkce má jednoduchý i pokročilý režim, ne dvě oddělené implementace.
- Moduly musí jít vypnout. Malá 2D hra nesmí platit výkonem ani pamětí za systémy otevřeného světa.
- Nejdřív ověřit, jestli funkce už neexistuje (DECISIONS.md, kód). Rozšiřovat stávající systémy, ne dělat jejich kopie.
- Plánovat, měřit, testovat, dokumentovat a až potom vydat.
- Žádné sliby o výkonu bez benchmarku na konkrétním hardwaru (s nastavením a rozlišením).

## 2. Nejvyšší priorita: plnohodnotné 2D

Pixel Studio už umí vrstvy, animaci, tagy, tilemapy, slices, Tiled mode a import Aseprite / sprite sheetů
(ADR-379–384). Chybí propojení do uceleného 2D workflow.

- 2D viewport: mřížka, snap, vodítka, vrstvy, oblasti, vizuální ladění kolizí (parallax ADR-519 a hranice kamery ADR-533 hotové).
- Tilemap Studio: wang tiles, víc vrstev, okamžitý náhled. Autotile z jedné dlaždice (strany i 47 s rohy) s náhodnými
  variantami, kolize a stíny z Pixel Studia jsou hotové (ADR-521, 524, 525, 537).
- 2D animace: blendování, náhled přímo ve scéně (akční animace a eventy v animaci hotové, ADR-539).
- 2D světla a stíny: volumetrické efekty (occludery dlaždic ADR-525, normálové mapy ADR-536, měkké stíny a rozpočet stínů ADR-540 hotové).
- 2D fyzika a kolize: editor tvarů, polygonové kolize (one-way plošiny ADR-521 a ladicí režim F3 s paprsky ADR-541 hotové).
- Propojení Pixel Studia s atlasy (animace ADR-518, tilemapy ADR-521/524/525 a UI ADR-535 hotové).

## 3. Jednotné nástroje 2D / 3D

- Content Browser: tagy, licence, přehled závislostí (kdo soubor používá), bezpečné přejmenování a přesun, kontrola
  chybějících souborů (hotovo: APGE: Check Project, ADR-543). Náhledy, kolekce a oblíbené už existují (ADR-375).
- Jednotný import, přejmenování, přesun, duplikování a verzování assetů.
- Stejné ovládání ve všech studiích (výběr, transformace, undo / redo, hledání, kontextové nabídky) – projít a sjednotit
  rozdíly mezi Tinkt, Pixel Studio, Klay, Brikk, Mattr, Landr, Lootr.
- Drag-and-drop mezi nástroji: sprite do scény, materiál na model (z části hotovo: textura na plochu v Klay, ADR-362),
  model do Brikku, asset na terén, efekt do timeline.

## 4. 3D grafika

### 4.1 Škálování a profily
- Oddělit kvalitu editoru od kvality běžící hry: hotovo pro 3D pohledy (ADR-573); zbývá 2D canvas a náhledy studií.
- FSR a další upscaling podle platformy (render scale a skutečné rozlišení ukazuje přehled F2, ADR-545/546).
- Profiler renderingu: overdraw, světla, shadow casters, GI, streaming (přehled F2 s FPS, CPU/GPU, draw calls a VRAM hotový, ADR-545).
- Benchmarkové scény: město, interiér, voda, hustá vegetace, otevřený svět, 2D scéna (dnes je projekt
  `apge_benchmark` s lesem, ADR-233, 239, 244).

### 4.2 Fotorealismus
- PBR kontrola: barevná správa, HDR, tone mapping, expozice (kontrola hodnot materiálů hotová, ADR-563).
- Kvalitnější TAA / upscaling, denoising RT, stabilita odrazů a stínů v pohybu.
- Pokročilý materiálový editor v Mattru: vrstvení, masky, procedurální uzly, triplanar, displacement, detail maps,
  náhled pod různým osvětlením.
- Import a validace velkých scén: automatické LOD, lightmap UV, kolizní síť, komprese textur, kontrola měřítka.

### 4.3 Stylizace
- Stylization Profiles: hand-painted, clay, watercolor (PS1 / retro už je – Retro FX, ADR-313;
  cel, toon, měkký toon, plochý, low-poly, pastel, komiks a obrysy APGEStylize, ADR-558).
- Toon shader: kombinace 2D / 3D (pásma, obrysy a rim light hotové, ADR-558).
- Obrysy ruční (tloušťka podle vzdálenosti a rozlišení hotová, ADR-574; zbývá ručně malovaná maska obrysu).
- Workflow s vertex colors, gradienty, ručně malovanými maskami, stylizovaná vegetace.
- Styl pro celý projekt s přepisem na úrovni materiálu, objektu nebo kamery; nedestruktivně, bez ručních úprav shaderů.

## 5. Animace a postavy

- Animation Studio pro 2D i 3D: timeline, state machine, blend spaces, eventy, retargeting, náhled.
- Humanoidní retargeting mezi kostrami, kontrola kostí a oprava orientace (dnes jen převod Mixamo složky na
  AnimationLibrary v APGECharacter).
- IK rukou a nohou, foot placement na terénu, procedural look-at.
- Volitelně motion matching nebo pokročilé vrstvení animací.
- Obličejová animace, blend shapes, lip-sync z audia, jednoduché emoce NPC.
- Editor interakcí a animovaných akcí bez kódu (s možností přepsat skriptem).
- Ladění root motion a kolizí animací přímo v editoru.

## 6. Svět, terén a prostředí

- Náhled před potvrzením u destruktivních operací v Landru.
- Scatter: ověřit a doplnit masky podle sklonu, výšky, povrchu, biomu, vzdálenosti od silnice a ručně malovaných
  oblastí; deterministický seed (část je v Landr › Nature, ADR-437).
- Procedurální pravidla pro lesy, města a interiéry s ručním přepsáním výsledku (města a příroda v Landru jsou základ;
  budovy z Brikku místo zástupných modelů).
- Streamování světa: priorita podle kamery a hráče, přednačítání, limity paměti, diagnostika chybějících regionů,
  plynulé přechody LOD.
- Jednoduchý režim bez streamování pro běžné malé hry.
- Voda, počasí, sníh, bláto, stopy a vegetace na jednom systému událostí a fyzikálních interakcí.
- Editor světových dat: souřadnice, jednotky, projekce, výškové rozsahy, chybějící dlaždice, licence zdrojů.
- Silnice (nápady z ADR-438–444): kruhový objezd, odbočovací pruhy, semafory a značky, tunely, nájezdy a sjezdy dálnic.

## 7. Hratelnost bez programování

- Visual Scripting / Node Graph pro běžné události: vstup, podmínka, proměnná, signál, interakce, animace, zvuk, UI.
- Prefabs / komponenty: zbraň (2D checkpoint ADR-550, nepřítel ADR-551, zdraví ADR-534) (hráč, NPC, interakce, dveře s teleportem, pickup,
  inventář a dialog už existují).
- Gameplay Framework jako volitelné balíčky: mapování vstupu, nastavení, checkpointy – napojit na existující inventář
  (Lootr) a questy (Story).
- AI editor: behavior tree / state machine, navigace, vnímání, hluk, patrol, cover, skupiny, debug pohled
  (dnes NPC s hlídkou a sledováním, zvířata Food Chain).
- Multiplayer: lobby, server browser, autorita, replikace animací, test více instancí (uzly APGENetwork* už jsou).
- Save System: hotovo – jeden save pro příběh, inventáře, 2D hráče a vlastní uzly `apge_save`, sloty s náhledy,
  zálohy .bak (ADR-549), migrace verzí a pravidelný autosave (ADR-561).
- Interakce: hotovo – priorita a výzva podle ovladače (2D, ADR-553), dotykové ovládání (ADR-554).
- Všechny systémy bez kódu mají tlačítko Open script / Advanced.
- **Provoz a obyvatelé města (APGE City)** – kompletní návrh v `NAVRH_Provoz_NPC.md` (2026-12-19, schválené
  zadání: malé měřítko 50 chodců + 20 aut, interiéry jen jako data, semafory / přechody / parkování / MHD,
  reakce a zločin, multiplayer se serverem jako autoritou, postavy z Persony). Fáze C0–C14 podle oddílu 18,
  začít C0. Nic z toho zatím není naprogramované.

## 8. Zvuk a hudba

- Audio Studio: přehledné sběrnice, mixážní pult, efekty, snapshoty, náhled.
- Occlusion a automatické přechody interiér / exteriér ověřit a doplnit (zóny a portály jsou, ADR-283).
- Audio events: vrstvy (náhodný výběr, variace, cooldown, limit hlasů a spuštění signálem hotové, ADR-556).
- Synchronizace zvuku s animací, cutscénou, questem a herní událostí.
- Optimalizace: streaming hudby, komprese, limit hlasů, diagnostika.

## 9. UI editoru a přístupnost

- Kontextově stylizované UI zbývajících studií:
  - Profiler / Debugger
  - Project Export
  - budoucí Audio Studio, Animation Studio a Visual Scripting
- Ke stylizaci všech studií:
  - světlý režim
  - vysoký kontrast
  - přepínač „neutrální jednotný vzhled APGE“
  - nastavení intenzity stylizace, akcentní barvy a hustoty UI
- Každé studio: základní volby nahoře, pokročilé sbalené, hledání, krátké vysvětlení.
- Průvodce prvním spuštěním: projekt, 2D / 3D šablona, import, scéna, spuštění hry.
- Interaktivní tutoriály v editoru (přeskočit, zopakovat, vypnout).
- Command Palette: bezpečné návrhy v příkazovém řádku (paleta Ctrl+Shift+P se studii APGE je hotová, ADR-520; řádek ve spodní liště ADR-374).
- Kontextová nápověda u důležitých vlastností: dopad na výkon (popisy v nápovědě F1 pro nové uzly 2D a hratelnosti hotové, ADR-560).
- Uložené layouty editoru (2D, 3D, animace, terén, skriptování, malé displeje).
- Přístupnost editoru i her: škálování, kontrast, barvoslepé režimy, ovládání klávesnicí, gamepadem a tabletem
  (UI Theme pro hry už má přístupnost, ADR-364).
- Chyby s vysvětlením a cestou k opravě (tlačítko na příslušné nastavení).
- Každé studio: screenshotový / UI review checklist a test s uživateli.

## 10. Content Browser a správa projektu

- Náhledy zvuků, animací, scén a fontů (textury a modely už jsou) – generování na pozadí s cache.
- Asset dependency viewer, bezpečné přejmenování a přesun.
- Import presets pro FBX, glTF, OBJ, SVG, PNG, audio, fonty, Aseprite.
- Kontroly: rozměry textur, nekomprimované assety (chybějící odkazy ADR-543; nepoužité, duplicity a velké soubory ADR-548 hotové).
- Filtry podle rozměru, polygonů, velikosti a licence.
- Projektový dashboard: poslední scény, nedávné assety, chyby, build profil, výkon.

## 11. Výkon, stabilita a kvalita

- Benchmarky startu editoru, otevření projektu, importu, kompilace shaderů, načítání scény a běhu hry.
- Měřit CPU, GPU, RAM, VRAM, disk, vlákna, draw calls a čas subsystémů.
- Nepoužívané nástroje nesmí běžet na pozadí (lazy initialization, uvolnění cache) – projít všechna studia.
- Asynchronní import s průběhem a zrušením (načítání scény ve hře na pozadí s průběhem a návratem po chybě hotové, ADR-562).
- Shader cache a předkompilace pro cílovou platformu (méně trhání při prvním efektu).
- Automatické testy: regrese, ukládání / načítání, import / export, starší projekty, základní interakce v UI.
- Crash recovery: záloha před migrací, srozumitelný crash report (autosave a obnova scén ADR-547, autosave studií ADR-543 hotové).
- Výkonnostní rozpočty pro každou funkci.
- Reprezentativní projekty: malá 2D hra, stylizovaná 3D hra, realistický interiér, velký otevřený svět.


## 12. Export a platformy

- Export wizard: Windows, Linux, macOS, Android, iOS, Web (podle reálné podpory).
- Build profily Development / Debug / Release / Distribution (ikony, název, splash, verze).
- Kontrola před exportem: chybějící pluginy, oprávnění, rozlišení, nastavení platformy (chybějící soubory, hlavní scéna a velké soubory v logu exportu hotové, ADR-555).
- Dedikovaný server build pro multiplayer, oddělené asset bundly.
- Menší balíčky: komprese textur podle GPU, streamované balíčky obsahu.
- Exportní log s vysvětlením chyb a doporučenou opravou.

## 13. Doporučené pořadí

| Fáze | Priorita | Co řešit | Výsledek |
|---|---|---|---|
| 0 – Audit a stabilita | P0 | Ověření posledních funkcí v GUI, bug tracker, benchmark baseline, testy, crash recovery | Ví se, co funguje a jak měřit |
| 1 – Přehlednost | P0 | Onboarding, nápověda, Command Palette, layouty, zbývající studia | Nováček se neztratí |
| 2 – Plnohodnotné 2D | P0 | Šablony, Tilemap Studio, 2D viewport, světla, animace, kolize, propojení Pixel Studia | Kompletní 2D hry |
| 3 – Výkon a profily | P0 | Profiler, Potato / Low, editor vs. hra, shader cache, měření | Slabá i silná PC |
| 4 – Tvorba obsahu | P1 | Animace, IK, materiálové uzly, asset pipeline, Audio Studio | Rychlejší tvorba |
| 5 – Hratelnost bez kódu | P1 | Visual scripting, prefabs, AI editor, Save System | Prototyp bez kódu |
| 6 – Pokročilé 3D | P1 | Stylization profiles, kvalita RT / GI, vegetace, velké světy | Realistické i stylizované 3D |
| 7 – Multiplayer a export | P2 | Testovací nástroje, server buildy, export wizard | Distribuce her |

## 14. Postup u každé funkce

1. Prozkoumat existující kód, ADR (`docs/DECISIONS.md`), dokumentaci a testy.
2. Krátký plán: problém, uživatel, UI / API, technické řešení, dopad na výkon, rizika, testy.
3. Malé kroky: nejdřív funkční základ, pak optimalizace a pokročilé možnosti.
4. Měřitelná kritéria úspěchu a výchozí benchmark.
5. Architektura APGE: výkonově citlivé systémy v C++, nástroje a workflow v GDScriptu, datové úlohy v Pythonu.
6. Kompatibilita s Godotem, každý nový systém jde vypnout.
7. Testy běžných i hraničních případů, starší projekty, ukládání / načítání, undo / redo, chyby.
8. GUI na Windows a výkon na skutečném GPU; když to nejde, napsat „neověřeno v GUI“ / „neověřeno na GPU“.
9. Dokumentace (ADR, APGE.md, HANDBOOK, předávací dokument), testy; vydání na GitHub až na pokyn uživatele.
10. Prototyp ani neotestovanou funkci neoznačovat za hotovou.

## 15. Původní požadavky uživatele, které ještě platí

- Optimalizace enginu: rychlejší start a načítání projektů, nepoužívané nástroje nezatěžují.
- Grafická pipeline: co nejvyšší výkon i s RT / GI a náročnými efekty, s automatickým škálováním.
- Další studia bez nového vzhledu (Profiler, Export…): modernizovat UI a sjednotit ovládání s ostatními nástroji (Sky → Nimbr a Cutscenes → Scenr hotovo, ADR-460).
- Každá změna: plán integrace, optimalizace, testy, vlastní vydání na GitHubu.

## 16. Kritéria „APGE je univerzální“

- Začátečník udělá jednoduchou 2D hru ze šablony bez kódu a bez návodů mimo editor.
- Začátečník udělá 3D scénu s postavou, světlem, materiálem, kolizí a spustí hru.
- Pokročilý uživatel rozšíří stejné systémy GDScriptem nebo nativním kódem.
- Stylizovaný projekt nemusí obcházet realistické výchozí nastavení a naopak.
- Malý projekt má nízkou spotřebu paměti a rychlý start.
- Velký svět se načítá plynule, s měřitelnými limity a diagnostikou.
- Každý důležitý nástroj má konzistentní ovládání, undo / redo, nápovědu a bezpečné ukládání.
- Každé vydání má changelog, testy a známé limity.

## 17. Závěr

Největší přínos teď není další izolovaný AAA efekt, ale dokončit a propojit základ: plnohodnotné 2D, přehledné
UI, měřitelný výkon a tvorbu her bez kódu. Na tom stavět pokročilé 3D, animace, AI a multiplayer.

Před realizací každého bodu porovnat s aktuálním stavem kódu a ADR – dokument není audit kódu.
