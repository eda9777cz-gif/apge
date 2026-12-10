# APGE – hlavní dokumentace projektu

> Zrcadlo dokumentu https://claude.ai/artifact/BTEcgSThdDTPByrjMrypRA · stav 29. 11. 2026 · pravidla údržby v sekci 2.

## 1. Cíl projektu

**APGE (Arnie Production Game Engine) je vlastní engine: přímo upravený zdrojový kód Godotu 4.7.2-stable, ne doplněk a ne hra.** Uživatel v něm tvoří hry v GDScriptu stejně jako v Godotu; engine k tomu přidává technologie pro obří otevřené světy a AAA vizuál.

Čtyři pilíře, podle kterých se posuzuje každá změna:

1. **Godot 1:1 + rozšíření.** Editor, uzly, inspektor, GDScript a projekty Godotu fungují beze změny. APGE funkce jsou nové uzly, zdroje a sekce v Inspektoru (např. Environment → APGE Atmosphere). Původní projekt Godotu se musí otevřít a běžet.
2. **Funkce jako RAGE (Rockstar Advanced Game Engine).** Streaming obřího světa, LOD/HLOD, atmosféra a počasí, voda, populace, fyzika látek a vlasů, nástroje pro stavbu světa. Zdroj: veřejné patenty a přednášky (`docs/RAGE_RESEARCH.md`), žádný uniklý kód.
3. **Fidelita a hustota přírody jako Chlorophyll Engine.** Husté lesy a tráva až k horizontu bez impostorů: voxelové LOD (CLOD), proxy bez instančních dat pro velmi vzdálené plochy, hybridní GI (obrazovka + voxely) bez raytracingu.
4. **Světy z reálných dat 1:1, klidně celé státy.** Terén (DMR 5G), budovy (RÚIAN), silnice a vodstvo (ZABAGED), stromy z lidaru (nDSM), ortofoto. Data připravuje Python pipeline, engine je streamuje. Cíl: tvůrce přidá prakticky jakýkoli terén, layout měst a států, který chce – z libovolné země a zdroje (ČÚZK pipeline a univerzální import `import_world.py`: libovolný DEM, OSM, GeoJSON; formát `docs/REGION_FORMAT.md`). Stejně dobře musí jít svět postavit ručně.

Průřezové požadavky:

- **Maximální optimalizace.** Cíl 60 FPS při 1080p na GTX 1070 / RX 580, < 3 000 draw calls ve městě, < 4 ms na snímek pro instanciaci, < 6 GB RAM. Malý projekt nesmí platit za funkce obřího světa.
- **Maximální modularita.** Každá funkce jde vypnout a nic jiného se nerozbije; žádná funkce nepředpokládá konkrétní projekt nebo data.
- **Realistický i stylizovaný vzhled.** Výchozí je realistický AAA vzhled, ale každý modul má parametry a vlastní materiály/shadery, aby šlo dělat i stylizovanou grafiku (cel shading, low-poly, PS1…).
- **Profesionální vzhled editoru.** Anglické UI enginu, motiv a značka APGE, nástroje uvnitř editoru (žádná samostatná okna).

**Co už neplatí** (původní projekt „zombie-survival“): výchozí styl PS1, zákaz C++/GDExtension, samostatný editor projektu napsaný v GDScriptu (zrušen ADR-211). Hra Benešov Z je jen ukázkový datový projekt, hlavním produktem je engine.

## 2. Pravidla pro AI modely

**Tento dokument je zdroj pravdy; kde se s ním `AGENTS.md` nebo starší docs rozcházejí, platí tento dokument.** Na začátku práce si přečti sekce 1–7, pak jen přílohy, které úkol potřebuje (sekce 11).

### Komunikace s uživatelem

- Piš česky a stručně. Uživatel dal plné povolení pracovat bez ptaní; zeptej se jen u nevratného kroku nebo změny směru projektu.
- Výsledky ověřuje uživatel v enginu a posílá snímky. Co jsi neověřil v GUI nebo na GPU, napiš jako „neověřeno v GUI“. Placeholder nikdy nevydávej za hotovou práci.
- Pracuj dokud není úkol hotový a průběžně ukládej stav (sekce 7).

### Kde a jak psát kód

1. **Jádro enginu = C++ v modulu `modules/apge`** a nutné patche Godotu přes `apply_apge_native.py`. Sem patří vše výkonově citlivé a vše, co má fungovat v jakémkoli projektu (renderování, terén, streaming, fyzika, LOD).
2. **GDScript** = jazyk her a projektů a editorové nástroje v `addons/apge*`. Statické typování všude, 0 chyb a 0 varování. Studio C a vizuální skripty zůstávají součástí enginu jako další jazyky (uživatel 25. 11. 2026).
3. **Nová funkce = nový uzel, zdroj nebo sekce Inspektoru** s přepínačem, předvolbou a výchozími hodnotami. Shadery vkládej do C++, nic nespoléhá na soubory konkrétního projektu.
4. **Neporuš Godot.** Upravuj jen přes `.apge_orig` kopie v `apply_apge_native.py`; projekt Godotu bez APGE musí běžet stejně jako v oficiálním Godotu.
5. **Rozšiřuj existující systémy, nestav paralelní.** Nejdřív najdi, jestli podobná věc už není v C++ modulu nebo v GDScriptu (sekce 3).
6. Identifikátory anglicky, komentáře a dokumentace česky. UI enginu anglicky.
7. Souřadnice: 1 jednotka = 1 m, +Y nahoru, +X východ, −Z sever; pevný počátek náměstí Míru v Benešově (S-JTSK −740595.598, −969896.749).
8. **Žádná vymyšlená geodata.** Chybějící data → řekni uživateli, co a odkud stáhnout. Syntetická data jen v testech.
9. Windows makra `near` a `far` nikdy jako jména proměnných (rozbijí MinGW build).

### Jak udržovat tento dokument

- **Sekce 7 (Otevřené body)** obsahuje jen to, co právě neplatí jako hotové: poslední úpravu a rozpracované body. Po každém kroku ji přepiš, starý záznam smaž.
- **Hotový bod** přesuň do **sekce 8** jako jeden řádek (datum · ADR · co funguje) a smaž ho ze sekce 7.
- **Oprava chyby** = jeden řádek do **sekce 9** (nejnovější nahoře).
- Změna stavu systému → uprav jeho řádek v sekci 5 nebo 6. Nedělej nové sekce ani další handoff soubory.
- Podrobné rozhodnutí dál patří do `docs/DECISIONS.md` jako ADR; sem jen odkaz číslem.
- **Zrcadlo v repu:** `docs/APGE.md` je kopie tohoto dokumentu pro modely bez nástrojů Docs. Modely s Docs upravují dokument na odkazu nahoře a po změně přepíší zrcadlo exportem. Modely bez Docs upravují sekce 5–9 přímo v `docs/APGE.md` a nahoře do sekce 7 zapíšou řádek „nesynchronizováno s Docs“; další model s Docs změny převezme do dokumentu.

## 3. Architektura

**APGE má pět vrstev: Godot 4.7.2 s patchi → nativní modul `modules/apge` (C++) → editorové pluginy v GDScriptu → datové projekty → Python geo pipeline, která data vyrábí.** Vyšší vrstva smí záviset jen na nižší; C++ modul nesmí záviset na žádném projektu.

```
Hry a datové projekty (projects/…, hry v GDScriptu)   ◄── Geo pipeline (Python, ČÚZK → data regionů)
        │                                                        ┆ streaming dlaždic a regionů
Editorové pluginy (addons/apge*, GDScript)                       ┆
        │                                                        ▼
Nativní modul APGE (modules/apge, C++)  ◄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┘
        │
Godot 4.7.2 + patche (apply_apge_native.py, značka APGE, Vulkan Forward+, Jolt)
```

Pipeline běží mimo engine na PC uživatele; její výstup čtou datové projekty a přímo streamuje nativní modul (`APGETerrain`).

### C++ modul `modules/apge` (~29 500 řádků, ADR-216+)

| Oblast | Soubory (`apge_*.h/.cpp`) | Co dělá |
| --- | --- | --- |
| Prostředí | `environment_runtime`, `globals` | Runtime pod WorldEnvironment, pořadí compositor efektů, cache globálních parametrů shaderů |
| Atmosféra | `atmosphere_runtime`, `physical_atmosphere`, `fog_runtime`, `weather`, `cloud_noise`, `moon` | Fyzikální obloha, slunce/měsíc, mraky, mlha, počasí, déšť, blesky, stíny mraků |
| Sníh a stopy | `snow`, `trails` | Objemový sníh, bláto, trail mapa (patent RDR2) |
| Osvětlení | `gi`, `rt`, `contact_shadows` | APGE GI + AMV, hybridní GI (SDFGI + SSIL), RT stíny a AO (Vulkan RT), kontaktní stíny |
| Kamera | `camera` | DOF jen na vzdálené objekty, adaptace, flare, oslnění (CameraAttributes → APGE Camera) |
| LOD | `lod`, `voxelizer` | APGELODSystem, voxelové LOD (CLOD) pro všechny meshe |
| Voda | `water`, `water_system`, `ocean_fft`, `waterfall`, `world_path` | Vodní plochy, svažité řeky, mapa hladin, FFT oceán, kaustiky, kaluže, brázdy, vodopády |
| Terén | `terrain`, `terrain_stream`, `terrain_editor`, `terrain_features` | Heightmap i streamovaný terén z geodat, štětce, budovy/silnice/props/stromy z dat regionu |
| Příroda | `grass`, `foliage`, `foliage_lod` | Tráva (Acerola), lesy v úrovních LOD 0–3 (řetěz sítí jako Nanite Foliage) → proxy |
| Fyzika | `cloth`, `hair`, `paint_editor` | XPBD látky s trháním, vlasy a karty, štětec v 3D pohledu |
| Assety a kvalita | `megascans`, `quality` | Import Megascans (Bridge/Fab), předvolby vykreslování, FSR 2 s dynamickým rozlišením |
| Hratelnost | `character` | Hráč FPP/TPP, interakce |
| Zvuk | `audio` | APGEAudio, emitory, banky, zóny, portály, ambient (ADR-283) |
| Síť | `network`, `network_editor` | APGENetwork, karta Multiplayer (ADR-282) |
| Generátor světa | `world_generator` | Procedurální krajina 16 km ve formátu regionů (ADR-284) |

Vlastnosti Environment a CameraAttributes generují tabulky `apge_environment_fields.gen.h` a `apge_camera_fields.gen.h` (pole + výchozí hodnoty podle indexu, poslední index 115).

### Mapa repozitáře (PC: `C:\Users\edabr\Documents\zombie-survival`)

| Cesta | Obsah | Stav |
| --- | --- | --- |
| `tools/engine_build/apge_native/` | Kopie modulu, `apply_apge_native.py`, generátory tabulek a shaderů | Aktivní jádro |
| `tools/engine_build/` | Build skripty vlastního Godotu, rebrand (`apply_apge_builtin_ui.py`) | Aktivní |
| `APGE.exe` | Aktuální build enginu (Windows) | Nasazováno po každém kroku |
| `addons/apge`, `apge_map`, `apge_terrain` | Editorové pluginy v GDScriptu: obrazovka APGE, mapa ve 3D (APGEMapPreview), geodata, skripty, prefaby, interiéry | Aktivní |
| `world/`, `systems/`, `core/`, `components/`, `entities/` | GDScript systémy původní hry: streaming světa, budovy s interiéry, počasí, survival, inventář, Studio C | Staré; po nativní náhradě smazat (uživatel 25. 11.) |
| `projects/` → `Dokumenty\APGE Projects\` | Projekty nejsou ve složce enginu (uživatel 30. 11.): `benesov_z` (Benešov, 25 regionů, 4,3 GB), `apge_world_demo`, `apge_benchmark`, `nova_hra`; přesouvá je `presun_projektu.bat` | Data |
| `tools/geo_pipeline/` | Python: ČÚZK data → dlaždice terénu, budovy, silnice, stromy, props; `import_world.py` pro jakoukoli zemi (DEM + OSM/GeoJSON) | Aktivní |
| `docs/` | Podrobná dokumentace (sekce 11) | Přílohy |

### Data regionu (výstup pipeline, `data/cache/editor_regions/r<x>_<z>/`)

Region má 4096 m a dělí se na buňky 256 m. Obsahuje `terrain/` (r16 dlaždice, carve, landuse), `water/water_areas.json`, `buildings/index.json` + `buildings_X_Z.json`, `roads/roads.json`, `props/`, `landmarks/`, `vegetation/` (`trees.bin` po 6 floatů: x, y, z, výška, poloměr, typ; typ +2 = lesní strom) a `world_meta.json` (počátek, hranice).

## 4. Modularita, výkon a škálování

**Každý modul stojí výkon jen když běží: vypnutý modul nealokuje nic, nepouští vlákna a nemá žádný render pass.** Stejný kód musí obsloužit scénu 100 × 100 m i celý stát.

### Závazný vzor modulu

1. Jeden uzel nebo jedna sekce Inspektoru s přepínačem (GROUP_ENABLE) a předvolbami; výchozí hodnoty fungují bez ladění.
2. Společná implementace pro editor i hru (vše viditelné v 3D pohledu editoru).
3. Shader vložený v C++; vlastní materiál/mesh jde přepsat (stylizace).
4. Změna vlastnosti → `emit_changed` → obnovení jen dotčené oblasti (`invalidate(rect)`), ne celého světa.
5. Žádná závislost na jiném APGE modulu kromě veřejného API (např. `APGETerrain::sample_surface`).
6. Statické cache se uvolňují v `free_cache()` z `register_types.cpp`; při ukončení žádné úniky.

### Pravidla výkonu

- **Streaming po buňkách 256 m** kolem kamery; výpočet ve `WorkerThreadPool`, hlavní vlákno jen přidá uzly (max. 2–4 úlohy najednou, od nejbližší).
- **Úrovně podle vzdálenosti:** stromy LOD 0 → LOD 1 → LOD 2 → LOD 3 (ADR-290, ostatní objekty voxely 12³ → 6³) → proxy bez instančních dat; přechod přes crossfade 0,6 s, kvádstrom tak, aby každé místo kreslila jedna úroveň.
- **Instancování přes RenderingServer** (MultiMesh, RID) místo uzlů u všeho, čeho je hodně (tráva, stromy).
- **Slučování do jedné sítě na buňku** u statických objektů (budovy, props) = jeden draw call na buňku.
- **Nikdy `global_shader_parameter_get` za běhu** (mimo editor chyba) – číst z `APGEGlobals`.
- Dlouhé čtení souborů (JSON regionů, r16) jen ve vláknech, s cache a LRU.

### Škála projektů

| Projekt | Doporučená cesta | Co se nespouští |
| --- | --- | --- |
| Malá scéna, stylizovaná hra | Obyčejné uzly Godotu + vybrané APGE sekce Environment | Streaming, terén z dat, LOD systém |
| Ručně stavěný otevřený svět | `APGETerrain` v režimu heightmap + tráva, lesy, voda, APGELODSystem | Geodata |
| Svět z reálných dat (okres až stát) | `APGETerrain.stream_source` = složka regionů; budovy, silnice, props, stromy z dat; vrstva úprav `_apge_edits` | Nic – vše podle vzdáleností |

Rozpočet: 60 FPS / 1080p na GTX 1070, < 3 000 draw calls, < 4 ms instanciace na snímek, < 6 GB RAM. Benchmark `projects/apge_benchmark` měří scény včetně „Forest – Millions of Trees“ (poslední výsledek uživatele: skóre 3279, Ultra).

## 5. Co funguje

**Engine se spouští jako `APGE.exe` (vlastní build Godotu se značkou APGE) a vše níže je v něm nasazené.** Sloupec Ověření: *GUI* = uživatel viděl v enginu, *headless* = jen automatický test bez obrazu.

### Engine a editor

| Systém | Co umí | Ověření | ADR |
| --- | --- | --- | --- |
| Build a značka | Vlastní Godot 4.7.2, anglické UI, motiv APGE, výběr projektu v Project Manageru, Vulkan bez overlayů | GUI | 203, 206–208, 224, 235 |
| Obrazovka APGE | Karty Project, Visual Scripts, Prefabs, Interiors; ▶ Play vložené v kartě Game | GUI | 204–211 |
| Karta World | Přehled světa s mapou regionů, import reálných dat (DEM/OSM/GeoJSON) z editoru, optimalizace (živá čísla, předvolby kvality světa i vykreslování), import Megascans, APGE uzly ve složkách | editor přes Xvfb (272), headless (276–277) | 272, 276, 277 |
| Ikony | Ikony ve stylu Godotu pro všechny nativní i GDScript APGE uzly, hlavní obrazovku a složky kategorií v Create New Node | náhled SVG, překlad | 278, 294 |
| Mapa ve 3D | APGEMapPreview: terén z geodat, budovy, silnice, voda; 11 nástrojů (štětce, silnice, voda, ploty, rozsyp modelů) | GUI | 182–201, 205 |
| Projekty | Projekty Godotu i APGE, nastavení APGE v nativním Project Settings | GUI | 181, 192, 212 |
| Skriptování | GDScript; Studio C, vizuální skripty, prefaby, scény `.sscn` v editoru | GUI | 186–191 |
| Klay (Model Studio) | Karta „Klay“ v každém projektu (vestavěná v exe, doky se schovají): low-poly / PS1 modely z kostek s ovládáním jako Blockbench (úvodní obrazovka s modely projektu a šablonami, gizmo Move/Resize/Rotate/Pivot, px jednotky, vícenásobný výběr), krabicové UV, kreslení textur, `.klay`, export GLB; fáze 1 z 4; zdroj UI `apge_native/klay/` → `gen_klay.py` | headless + snímek (Godot 4.7.2), build | 295 |

### Nativní modul (C++)

| Systém | Co umí | Ověření | ADR |
| --- | --- | --- | --- |
| Atmosféra a počasí | Fyzikální obloha, mraky ve 2 vrstvách, mlha, déšť, blesky, stíny mraků – v Environment | GUI | 216–218 |
| Sníh a bláto | Objemový sníh, stopy (trail mapa) | headless | 219 |
| GI | APGE GI + AMV; hybridní GI = SDFGI + SSIL jedním přepínačem; SSIL s bitovou maskou | GUI (GI), headless (hybrid), lavapipe (maska) | 221, 255, 268 |
| RT | Stíny, AO, GI a odrazy přes Vulkan RT jako CompositorEffect; AO jen na nepřímé světlo, odražené světlo od země (bounce map, ADR-292) | GUI (RTX 3060) před opravou ADR-280; po ADR-280/285 lavapipe (terén a stromy v TLAS), RTX 3060 čeká na RT_PROBE.bat | 220, 280, 285 |
| Zvuk | APGE Audio: emitory, banky, zvuky podle povrchu, zóny a portály, ambient a hudba, zakrytí, HRTF | headless test | 283 |
| Generátor světa | APGEWorldGenerator 16 km: eroze, řeky, jezera, evropské biomy; demo `projects/apge_world_demo` | headless smoke test | 284 |
| Dokumentace | Třídní reference 46 tříd + apge_* v Environment/CameraAttributes/ProjectSettings v nápovědě editoru | make_rst --dry-run, build | 286 |
| Kontaktní stíny | Ray march k slunci v prostoru obrazovky | headless + glslang | 245 |
| Kamera | DOF jen na vzdálené objekty (ne obloha), adaptace, flare | headless | 222, 251 |
| LOD | APGELODSystem, voxelové LOD pro všechny meshe (dům 5 110 → 2 232 troj.) | headless | 223, 250 |
| Voda | Plochy, svažité řeky se skutečnými vlnami u kamery (JONSWAP), FFT oceán (na GPU 256², záloha CPU), kaustiky, kaluže, brázdy, vodopády, pohled pod vodu | GUI (částečně), GPU FFT lavapipe | 225–228, 237–238, 266, 269 |
| Látky a vlasy | XPBD látky, kolize, trhání dělením vrcholů; vlasy s kartami; štětec | GUI (vlajky), headless | 229–232, 247–248 |
| Terén – heightmap | `APGETerrain` v každém projektu: generování, import, panel World Tools v 3D pohledu (sochání vč. rampy, eroze, teras; malování; silnice, cesty, řeky s vodopády, jezera, vodopády; prohlížeč a pokládání objektů; rozsyp) | GUI (do ADR-273), headless + build (ADR-281) | 234, 236, 240, 273, 281 |
| Terén – streaming | Dlaždice geodat 64 m–16 km, vlákna, koryta, landuse (15 tříd), štětce + Undo nad vrstvou úprav | headless (data Benešov) | 249, 252, 253 |
| Svět z dat regionu | Voda (55 ploch), budovy se střechami a okny, silnice, props a keře, skutečné stromy z lidaru | headless | 254, 256–258 |
| Import z jakékoli země | `import_world.py`: DEM (GeoTIFF, libovolné CRS) + OSM .pbf/.osm/Overpass + GeoJSON → regiony vč. props, plotů, zdí, nádvoří, částí budov a moře; celá ČR (950 MB PBF) přečtena za 7 min / 2,4 GB, region 4 km ~20–40 s | headless (syntetika; OSM Benešov n. Pl.: 90 % budov sedí do půdorysů RÚIAN) | 259, 263, 264 |
| Tráva a drobnosti z dat | `grass_mask.png` násobí hustotu trávy (`use_grass_mask`); `details.json` → procedurální kameny, pařezy, klády, houby, kapradí, trsy, květiny, semenáčky, kolize u balvanů/pařezů/klád, `stream_details` 160 m | headless (Benešov r-1_-1: 1 554 drobností v dosahu, tráva 10 098 vs. 20 943 bez masky) | 260 |
| Tráva | Podle Acerola: vítr, ohyb postavami, ušlapané cestičky, plochy a hustota podle povrchu/landuse | GUI | 241, 246 |
| Lesy | APGEFoliageLayer: řetěz LOD 0–3 (karty listí s pokrytím koruny, kůra meshoptimizer, dělení po stromech u kamery, stíny z LOD 2) → proxy, crossfade, procedurálně nebo z dat; doplnění lesa kolem lesních stromů z dat (`data_fill`); buňky se počítají ve vláknech | GUI (benchmark), headless (data), lavapipe (ADR-290: 1,11 G → 18,7 M troj.) | 242, 244, 257, 262, 267, 290 |
| Benchmark | Scény vč. lesa s miliony stromů, volby kvality | GUI (skóre 3279) | 233, 239 |
| Megascans | `APGEMegascans` + karta Megascans (ADR-332, GDScript `apge_native/megascans/ui/ms_screen.gd`: záložky Source a Project, hledání knihovny Bridge, mřížka náhledů, filtr typů, „už importováno“, předvolby kvality, Cancel, 3D náhled, Place / Apply / Foliage / Re-import): export Bridge i ZIP z Fab → komprimované ORM materiály, síť, scéna s kolizí, vrstva rozsevu `APGEFoliageLayer`; rostliny s průhledností a prosvítáním, povrchy s parallaxem | headless (syntetické assety), `tests/megascans/megascans_tool_test.gd` (X11 + lavapipe) | 276, 281, 332 |
| Kvalita vykreslování | `rendering/apge/quality/preset` (Performance → Cinematic RTX): FSR 2 + dynamické rozlišení na cílové FPS, GI/SSIL/SDFGI/RT/stíny, zapne LOD systém | headless | 277 |
| Multiplayer | `APGENetwork` (globálně v GDScriptu): host / připojení IP (ENet), dedikovaný server (`--headless … -- --server`), seznam her v LAN, automatický spawn hráčů (authority = hráč), `spawn()`/`despawn()` i pro později připojené, synchronizace podle pravidel z Project Settings › Multiplayer (scéna/skript/skupina/třída → vlastnosti vč. vlastních proměnných, funkce jako RPC bez `@rpc`, průběžně/při změně, server/vlastník, interpolace), vestavěné menu (F8) | headless 2 procesy (11/11, `tests/network_test`) | 282 |
| Hráč | `APGECharacter` FPP/TPP (GTA styl): běh/sprint/skrčení/skok, přelez, plavání, kamera se zpožděním a kolizí, Mixamo/UAL animace; `APGEInteractable` | headless (20 kontrol) | 279 |
| Vozidla | `APGEVehicle` (RigidBody3D, 4 paprsková kola, arkádová jízda, nastupování, světla, zvuky, poškození, AI), `APGEVehicleProfile` (12 předloh), `APGETrafficSpawner` (provoz po APGEWorldPath a datech); chování ve vestavěném GDScriptu | Linux xvfb (35 + 15 + 12 kontrol) | 330 |

## 6. Co nefunguje, chybí nebo není ověřené

**Největší riziko je neověřenost: ADR-240 až 258 prošly jen headless testy bez GPU a bez pohledu uživatele.** První GUI test může odhalit chyby vzhledu, výkonu nebo orientace.

### Chybí

| Oblast | Co chybí | Poznámka |
| --- | --- | --- |
| Přepis do C++ (ADR-216) | interiéry budov, Studio C, vizuální skripty, prefaby, `.sscn`, editor mapy, herní systémy (zombie, inventář, loot), GDScript uzly APGEMarker/Trigger/ZombieSpawner/MapPreview | **V novém projektu nejsou** (jsou v `addons/apge` a `systems/` tohoto repa); hráč a interakce už nativně (ADR-279) |
| Hráč (ADR-279) | Míření a zbraně, ragdoll, auta, vstup do budov s interiérem, FPP ruce, blend tree pro natáčení/úkroky | Mimo rozsah 1. verze (uživatel 26. 11.) |
| Megascans (ADR-276) | Povrch jako vrstva terénu APGETerrain, decals/atlasy jako vlastní typ | Povrchy teď jen jako materiál |
| Nástroje světa (ADR-281) | Pokládání na jiné objekty než terén, mosty a křižovatky silnic, simulace proudu u vodopádu | Pokládá se jen na APGETerrain |
| Data regionu | Květináče a parkovací čáry jako povrch; vlastní modely drobností místo procedurálních tvarů | Tráva bere `grass_mask` a landuse (ADR-260) |
| Budovy | Interiéry, dveře, textury fasád, složité střechy z více částí za hranou půdorysu, šikmé střechy u budov s nádvořím | Okna jsou procedurální v shaderu; nádvoří (díry) od ADR-263 |
| Props | Jednoduché procedurální tvary, žádné assety; lampy bez světla | Nahraditelné vlastními modely |
| Simulace | Látka na GPU | Vědomě na CPU (ADR-266, změřeno); FFT oceánu na GPU od ADR-266 |
| Editor | Fulltext nápovědy F1 (třídní reference APGE hotová, ADR-286), vzdálený strom hry, breakpointy Studio C, export projektu | Plán v `docs/_archiv/HANDOFF.md` §9 |

### Známé problémy

- Jeden nereprodukovatelný pád (SIGSEGV) v headless běhu scény Forest v benchmarku.
- Hybridní GI funguje jen ve Forward+; na Mobile/Compatibility se ignoruje.
- Stromy z lidaru = jen nejvyšší koruny (~1 strom na 300–400 m²); `data_fill` doplňuje 4 menší kolem každého lesního stromu – hustota a výkon na GPU neověřeny.
- Duplicita: GDScript streamery v `world/` a nativní `APGETerrainFeatures` dělají totéž; ve hrách nepoužívat obojí najednou.
- Vytvoření starého editoru mapy trvá ~18 s na hlavním vlákně.
- Drobné úniky RID při ukončení headless testů starých GDScript systémů.
- Kompresor BC (S3TC) je jen v editoru: import Megascans ze hry/exportu ukládá textury bezeztrátově (větší VRAM).
- Čerstvý projekt: k dispozici jsou všechny nativní uzly (24), zdroje (8) a karta World; obrazovka APGE, Studio C, vizuální skripty, prefaby, interiéry a GDScript uzly ne (viz Chybí).

### Pasti

- `APGE.exe` nejde přepsat, když engine běží → uživatel ho musí zavřít.
- Na PC nejde mazat soubory → přesouvat do `_to_delete/`.
- Chyba skriptu v `_initialize` headless testu nechá smyčku běžet (test vyprší) – kontroly dělat v `_process`.
- Vlastnost C++ třídy: `bind_method` musí být před `ADD_PROPERTY`, jinak „Invalid setter“.
- Enumy RenderingServeru jsou v `RSE::` (`rendering_server_enums.h`), ne `RS::`.
- Před přepnutím platformy buildu smazat `modules/register_module_types.gen.cpp`.
- Reverse-Z: obloha má hloubku 0.
- GLSL `out` parametr se kopíruje zpět i při předčasném `return` – vždy ho na začátku funkce nastavit.
- RT shadery: zdroje stupňů předávat v pořadí enumu `RD::ShaderStage`, jinak se moduly prohodí (ADR-280).
- RT vidí jen to, co mu někdo dodá: uzly sken najde sám, geometrii kreslenou přímo přes RenderingServer (terén, vegetace) musí dodat `_collect_terrain` (ADR-285).
- Atmosféra s `apge_atmosphere_sun` má vlastní slunce – scéna nesmí mít další DirectionalLight3D (dvojité světlo, ADR-284).
- GLSL fragment shader nesmí obsahovat `return` (dummy renderer to hlásí až za běhu).
- Nová vlastnost / metoda / třída v modulu = doplnit popis v `apge_native/doc_src/desc*.py`, spustit `dump.gd` + `gen_docs.py` (ADR-286).
- SCons po změně knihovny modulu někdy nepřelinkuje exe – při pochybách exe smazat a sestavit znovu.

## 7. Otevřené body (živá sekce – přepisuj)

**Poslední úprava (2026-12-10, Claude):** ADR-405 Paint: .kra a .psd (čtení i zápis, ověřeno na souborech Krity a Photoshopu), C++ kodek APGEPaintCodec, filtrové vrstvy, automatické ukládání + obnova, export vrstev; 2026.12.91; neověřeno v GUI. ADR-404 Paint vrstvy jako Krita (Zpět / Znovu pro strukturu, průchozí skupiny, zámek, 10 dalších režimů, klonová vrstva, styly vrstvy stín / záře / obrys, vlastnosti F3); 2026.12.90; neověřeno v GUI. ADR-403 Paint: klávesové zkratky Krity (okno Settings › Keyboard Shortcuts, Ctrl+Alt+K) + nástroje čára, obdélník, elipsa, mnohoúhelník, lomená čára, výplň, přechod (8 tvarů), lupa, multištětec, zrcadlové kreslení, pop-up paleta, jen plátno; 2026.12.89; neověřeno v GUI. **Další:** zbytek Krity po částech – vrstvy P10 (Zpět pro strukturu, průchozí skupiny, zámek, režimy, klon, styly), formáty P7, pomocníci P8, enginy štětců P9, filtry P11, animace P12. ADR-402 Tools: průběh stahování aktualizace (MB a %, ukazatel); 2026.12.88; neověřeno v GUI. ADR-401 oprava překrývajícího se textu u projektů z Godotu (kerning 64× ve fallback textovém serveru); 2026.12.87; neověřeno v GUI. ADR-400 Content: ostré náhledy pixel artu (malé textury zvětšené po pixelech); 2026.12.86; neověřeno v GUI. 2026.12.85 oprava Paintu: lišta voleb se zalamuje, lišta nástrojů se posouvá (na menší obrazovce nebyla vidět volba Smoothing ani spodní vrstva). ADR-399 vektorové kreslení v Paintu (vektorové vrstvy, obdélník / elipsa / čára / pero s Bézierovými křivkami / volná ruka, výběr, transformace, úprava uzlů, ostré při jakémkoli přiblížení, .ora + SVG, převod na pixely); vydáno jako 2026.12.84; neověřeno v GUI. Předtím: ADR-398 doplněna grafika z Gemini (pás, karty, prázdný stav) – 2026.12.83. ADR-398 nová domovská obrazovka Paintu (pás s akcemi, karty nových děl, karty nedávných děl s náhledy, hledání, nové dílo ze schránky); vydáno jako 2026.12.82; grafika z Gemini čeká; neověřeno v GUI. Předtím: ADR-397 tlak pera z grafických tabletů / pen displejů (Paint – opravy začátku tahu a nulového tlaku, náklon, okno Tablet Settings s křivkou, ovladačem a testerem; Klay malování a sochání; Landscape síla / poloměr) + stabilizace v Klay a Landscape; vydáno jako 2026.12.81; neověřeno v GUI. Předtím: ADR-396 APGE Paint fáze P6 textury a hra (Wrap Around – bezešvé kreslení s náhledem 3 × 3, Image › Offset, kontrola okrajů; File › Export to Game: textura, materiál do Materials s normálou a drsností, 2D sprite, UI 9-slice); vydáno jako 2026.12.80; neověřeno v GUI. **Další:** Paint P7 formáty (.kra, .psd). Předtím: ADR-395 APGE Paint fáze P5 barvy a filtry (20 filtrů na GPU s živým náhledem – rozmazání, ostření, šum, úrovně, křivky, odstín / sytost, jas / kontrast, vyvážení, posterizace, práh, mapa přechodu, hrany, reliéf, pixelizace, půltón…; Ctrl+F; popředí / pozadí, historie, palety .gpl); vydáno jako 2026.12.79; neověřeno v GUI. **Další:** Paint P6 textury a hra. Předtím: ADR-394 APGE Paint fáze P4 výběry a transformace (obdélník, elipsa, laso, mnohoúhelník, hůlka, podle barvy, režimy přidat / ubrat / průnik, zvětšit / zmenšit / ohraničení / prolnutí, mravenci, ořez tahů výběrem, kopírovat / vložit; transformace volná / perspektiva / warp, Move; ořez, velikost obrazu a plátna, otočení); vydáno jako 2026.12.78; neověřeno v GUI. **Další:** Paint P5 barvy a filtry. Předtím: ADR-393 APGE Paint fáze P3 vrstvy (18 režimů prolnutí W3C, skupiny, masky, ořez, zámek alfy, výplň, duplikace, sloučení, zploštění, .ora se skupinami; engine: záložní buffer zachová alfu průhledných viewportů) + oprava rozbitého okna Paint z 2026.12.76 a neinicializovaných nových vrstev; vydáno jako 2026.12.77; neověřeno v GUI. **Další:** Paint P4 výběry a transformace. Předtím: ADR-392 APGE Paint fáze P2 štětce (engine štětců: 12 tvarů, poměr / úhel / otáčení podle tahu, rozptyl, zrno, křivka tlaku; 25 předvoleb; smudge, blur, záře; stabilizace Basic / Weighted / lano; editor štětců F5; import .gbr; dithering proti schodům; oprava gumy); vydáno jako 2026.12.76; neověřeno v GUI. **Další:** Paint P3 vrstvy (skupiny, režimy prolnutí, masky, alfa zámek). Předtím: ADR-391 APGE Paint fáze P1 (kreslení ve stylu Krity, GPU, .ora, vlastní štětce); vydáno jako 2026.12.75; neověřeno v GUI. **Další:** Paint P2 štětce (docs/NAVRH_Paint.md, úplný seznam funkcí Krity v sekci 4b). Předtím: ADR-390 hra v samostatném okně (jednorázově přepne uložené vložení do karty Game); vydáno jako 2026.12.74; neověřeno v GUI. Předtím: ADR-389 nové logo APGE (skrytý list v „A“), splash, ikony nástrojů a šablon, verze APGE v liště, bez Donate; vydáno jako 2026.12.73; neověřeno v GUI. Předtím: ADR-387 nový správce projektů (karty, filtry, detail, Templates) a ADR-388 oprava smyčky aktualizace; vydáno na GitHub jako 2026.12.72; neověřeno v GUI. Předtím: ADR-385 prvky UI enginu podle sady z Gemini a ADR-386 nové okno Tools Library; vydáno na GitHub jako 2026.12.71 (na PC zůstává 2026.12.70 – aktualizace přes Tools › Check for updates; uživatel 8. 12.: nové verze stačí vydávat na GitHub); neověřeno v GUI. **Další:** správce projektů podle návrhu, fáze 4 zkratky Aseprite. Předtím: ADR-384 Pixel Studio v pixel-art stylu (dílky UI po pixelech podle sady z Gemini, písmo Minecraft, ikony šablon 16 / 32 / 64 / 128 s číslem); 2026.12.70; neověřeno v GUI. **Další:** prompt pro Gemini na prvky UI celého enginu (vč. výběru projektu a okna nástrojů), fáze 4 zkratky Aseprite. Předtím: ADR-383 Pixel Studio čistší rozložení (úzký pruh nástrojů se skupinami jako Aseprite, barvy vpravo nad vrstvami, sjednocené panely); 2026.12.69; neověřeno v GUI. **Další:** celé UI Pixel Studia v pixel-art stylu podle návrhu z Gemini, fáze 4 zkratky Aseprite. Předtím: ADR-382 nové ikony Pixel Studia z Gemini (72 ikon, PNG v SVG; tlačítka Preview, Tiled mode, nová tilemap vrstva); 2026.12.68; neověřeno v GUI. Předtím: Pixel Studio jako Aseprite – ADR-381 fáze 3 (tilemap vrstvy s tilesetem, režimy Pixels / Tiles, panel Tileset; nástroj Slice s 9-slice a pivotem; Tiled mode; okno Preview F7; File › Import Sprite Sheet; tilemapy a slices v .aseprite a v JSON exportu); 2026.12.67; neověřeno v GUI. **Další:** fáze 4 zkratky Aseprite + okno vlastních zkratek. Předtím: Pixel Studio jako Aseprite – ADR-379 fáze 1 (úchyty výběru: velikost / otáčení RotSprite, Rotate, Replace Color, Invert, Hue/Saturation, Brightness/Contrast, Color Curve, Despeckle, Convolution) a ADR-380 fáze 2 (inkousty Alpha Compositing / Lock Alpha, nástroje Blur, Jumble, Curve, Polygon, Text, vlastní štětec Ctrl+B); 2026.12.65 a 2026.12.66; neověřeno v GUI. **Další:** fáze 3 tilemapy a slices (+ Tiled mode, import sprite sheetu, Preview), fáze 4 zkratky Aseprite. Předtím: ADR-378 Pixel Studio: šachovnice průhlednosti podle zoomu (přiblíženě 1 pixel, oddáleně slučování po 2, 4, 8…); 2026.12.64; neověřeno v GUI. **Další (zadání 22:15):** Pixel Studio funkčně jako Aseprite (rozsah upřesnit). Předtím: ADR-377 Pixel Studio jako Aseprite (výběr: pochodující mravenci bez výplně + úchyty; inkoust Shading s rampou z palety Shift+klikem; pozadí #655761 a šachovnice 16 px); 2026.12.63; neověřeno v GUI. Předtím: ADR-376 FileSystem natvrdo nahrazen prohlížečem obsahu (vypnutý dok, Content první záložka spodního panelu), na pravém tlačítku celá nabídka FileSystemu (dialogy, zkratky, přejmenování a přesun s opravou závislostí); 2026.12.62; neověřeno v GUI. Předtím: ADR-374 vzhled UE5 (tmavě šedá, modrý akcent, plošší panely; vynucený) + spodní lišta jako UE (Content Drawer, Cmd); ADR-375 prohlížeč obsahu ve stylu UE místo FileSystemu (strom, oblíbené, kolekce, filtry, hledání, dlaždice s náhledy / seznam, Add / Import / Save All, tažení); 2026.12.61, nevydáno na GitHub; neověřeno v GUI. Předtím: ADR-373 ikony editoru ve stylu UE z Gemini (761 ikon editoru nahrazeno, volba Editor Settings › Theme › APGE Icons; chybí listy 14, 15, 28–38); 2026.12.60; neověřeno v GUI. **Další:** modernější a čistší UI editoru k novým ikonám; prohlížeč obsahu ve stylu UE. Předtím: ADR-372 oprava pádu po exportu z Klay (Landscape držel smazaný náhled ghost / kurzor po reimportu scény) a nový generátor hloubky z fotky (pásma jasu, správná polarita, bez bílých okrajů); nasazeno jako 2026.12.59, vydáno na GitHub spolu s ADR-367–371; neověřeno v GUI. **Další:** prohlížeč obsahu ve stylu UE (nahradí FileSystem; strom + dlaždice, filtry, hledání, kolekce a oblíbené, velikost dlaždic / seznam, statické náhledy modelů a textur; ikony z Gemini). Předtím: ADR-371 Materials: náhledy z generátoru editoru (bez načítání 4K textur), seznam mazání v user:// (konec chyb „Unable to write … _pending_delete.txt“), okno From photo se vejde na obrazovku; připraveno jako 2026.12.58 (`APGE_novy.exe` + `APGE_aktualizovat.bat`, engine byl spuštěný), na GitHub nevydáno; neověřeno v GUI. Předtím: ADR-370 Materials se otevírá bez zamrznutí (náhledy z cache, dopočet po snímcích) + okno From photo (malé rohy, zoom, lupa, šipky, mřížka vzoru N × M, bezešvé řezem, vyrovnání světla, náhled 2 × 2 / 3 × 3); nasazeno jako 2026.12.57, na GitHub nevydáno; neověřeno v GUI. Předtím: ADR-369 vítr ve StandardMaterial3D (sekce Wind: ohyb kmene, větve, chvění listů, poryvy z počasí) + tráva z karet s texturou (atlas až 16 druhů s váhami, uzel APGEGrassPatch mimo terén, Scatter s vrstvou trávy); nasazeno jako 2026.12.56, na GitHub nevydáno; neověřeno v GUI. Předtím: ADR-368 Landscape moderně (vzhled jako ostatní nástroje, sbalitelné sekce, Recent, zkratky 1–9, tvary štětce Circle / Square / Noise / Alpha, vyplněný 3D kurzor, štítek u kurzoru, předvolby s náhledy) + Brikk Sculpt bez sekání; nasazeno jako 2026.12.55, na GitHub nevydáno; neověřeno v GUI. ADR-367 Brikk – Sculpt bloky (kvádr, válec, klín, oblouk; tah ploch myší jako Push / Pull, Ctrl+tah = nový blok); nasazeno jako 2026.12.54, **na GitHub zatím nevydáno (čeká na pokyn uživatele)**; neověřeno v GUI. Předtím: **Návrh APGE Voxel (5. 12. 21:11–21:23, jen dokumentace na přání uživatele):** volba „APGE Voxel“ při zakládání projektu – mikrovoxely 10 cm s texturami (styl Lay of the Land), rasterizace + efekty nad Vulkanem (ostatní funkce enginu zůstávají), kopání a stavění, nekonečný svět, převod modelů; po fázích; fyzika jako návrh do budoucna – vše v `docs/NAVRH_Voxel.md`, prototyp jádra mimo build v `apge_native/_drafts/voxel_adr367/`. ADR-366 Materials fáze 2: až 28 vlastních vrstev terénu navíc ke 4 základním (mapa indexů + Texture2DArray, kreslení v Landscape › Paint › Custom layers, správa v Materials › Terrain layers); vydání 2026.12.53; neověřeno v GUI. **Voda Fluid Flux odložena uživatelem (5. 12.)** – zvolený rozsah na později: simulace mělké vody na GPU kolem kamery (~200 × 200 m: proudění po terénu, vlny, překážky, vlny od hráče a aut), počasí (déšť plní, sucho a teplota vypařují), pěna, kaustiky a mokré okraje; bez zapečeného proudění řek. Předtím: ADR-365 UI Theme: čistý minimalistický vzhled herních komponent (tenké pruhy, bez rámečků, stíny textu, jemné podklady); vydání 2026.12.52; neověřeno v GUI. ADR-364 UI Theme kompletní: komponenty (bary, inventář, HUD, dialogy, titulky, nápovědy s ikonami tlačítek, kompas, minimapa), pojmenované styly, Test náhledu, tažení HUD, gamepad, přístupnost, knihovna motivů, Install components; vydání 2026.12.51; neověřeno v GUI. ADR-363 Klay: T-spoje (díry při posunu rozdělené plochy), Split Rows / Columns, karta nástrojů sítě; vydání 2026.12.50; neověřeno v GUI. ADR-362 Klay: mazání / přejmenování modelů, přetažení textury na plochu; vydání 2026.12.49; neověřeno v GUI. ADR-361 náhled prostředí se WorldEnvironment, vlastní siluety Sky, World přes celé okno, End with v Cutscenes, výběr barvy Pixel; vydání 2026.12.48; neověřeno v GUI. ADR-360 Brikk: paleta textur, tilování, celé materiály, panel Floors, budova z modelu (Klay / glb), promítané dekály; vydání 2026.12.47; neověřeno v GUI. ADR-359 Place drží ručně nastavenou velikost a rotaci; ADR-358 užší pruh silnice v liště 3D (Inspector jde roztáhnout); vydání 2026.12.46; neověřeno v GUI. ADR-357 Pixel Studio pravé tlačítko na spritu, Tools police Experimental (UI Theme, Food Chain, Vehicles); vydání 2026.12.45; neověřeno v GUI. ADR-356 mazání materiálu rovnou bez okna Windows (vydání 2026.12.44; neověřeno v GUI). ADR-355 oprava opakovaného exportu z Klay (textura uvnitř GLB, žádná zamčená PNG); vydání 2026.12.43; neověřeno v GUI. Předtím: ADR-354 Klay: výřez zóny (obdélník / tvar) + Deepen / Raise, Tile m (výška, posun, úhel, náhoda), panel textur pod pohledem (kategorie, velké náhledy, materiály); vydání 2026.12.42; neověřeno v GUI. Předtím: ADR-353 Materials knihovna (pravé tlačítko: přejmenovat, přesunout, duplikovat, smazat; kategorie = složky; fotky z _photos se po uložení mažou); vydání 2026.12.41; neověřeno v GUI. Další (zadání 4. 12. večer): Klay – výřez zóny (obdélník / mnohoúhelník) a prohloubení / vystoupení, víc voleb Tile m, nový panel textur. Předtím: ADR-352 nové UI karty World (téma ve stylu Klay: karty, akcent, navigace s ikonami, hlavní akce akcentem; Generate world po kartách); vydání 2026.12.40; neověřeno v GUI. Zadání ze 4. 12. odpoledne je hotové (ADR-349–352). Další podle plánu z CoPridatDoEnginu.docx: Materials fáze 2 (víc vrstev terénu), Fluid Flux voda. Předtím: ADR-351 silnice s pruhy, čarami (styl / vlastní textura), chodníky, obrubníky, modely podél okraje a značením (přechod, stopčára, šipky) – `APGERoadProfile` + povrch `APGEWorldPath`; vydání 2026.12.39; neověřeno v GUI. Další: nové UI karty World. Předtím: ADR-349 Klay (export uloží i .klay, Merge ploch, rovné UV štítů, Tile m – textura v metrech navazující přes hrany) a ADR-350 Materials z fotek (vyrovnání světla, seamless řezem, hloubka z fotky); vydání 2026.12.38; neověřeno v GUI. Další: silnice s chodníky, pruhy a značením v Terrain editoru, pak nové UI karty World. Předtím: ADR-348 generátor světa fáze C: létající ostrovy a jeskyně z 3D Perlinova šumu (surface nets, bloky .vxm, streamování, díry ve vstupech – kolize jen s Jolt); vydání 2026.12.37; neověřeno v GUI. Další (zadání 4. 12. odpoledne): Klay – uložení při exportu, Merge ploch, pokroucená textura na trojúhelníku, opakování textur v metrech; Materials – seamless z fotek, hloubka; Terrain editor – silnice s chodníky a pruhy. Předtím: ADR-347 generátor světa fáze B: mraky, déšť a barva vody podle biomu (model počasí čte podnebí biomu z terénu), oprava landuse tříd > 14 a počátku světa u lichého počtu regionů; vydání 2026.12.36 spolu s ADR-346; neověřeno v GUI. Další: fáze C – létající ostrovy a jeskyně z 3D Perlinova šumu. Předtím: ADR-346 generátor světa fáze A: biomy (pravidla + ruční malba), World › Generate world (mapa 2D / 3D, editor biomů, porost, Apply na terén), třídy landuse 16+; vydání 2026.12.36; neověřeno v GUI. Další: fáze B (mraky a počasí podle biomu, barva vody), fáze C (létající ostrovy a jeskyně z 3D Perlinova šumu), pak voda Fluid Flux. Předtím: ADR-345 DDGI: sondy ozáření (3 kaskády do ~200 m) aktualizované RT paprsky – víc odrazů, irradiance cache, Environment › APGE RT › DDGI; běží na lavapipe; vydání 2026.12.35; čeká na test uživatele na RTX. Další: generátor světa (+ Materials fáze 2), voda Fluid Flux. Předtím: ADR-344 Decaly: Klay razítko z pohledu (nástroj Decal, T), Brikk Bake into walls / Unbake, dok Decals (knihovna, přetažení na povrch); vydání 2026.12.34; neověřeno v GUI. Další: irradiance caching, pak GI + RT odlesky (RTGI + DDGI), generátor světa (+ Materials fáze 2), voda Fluid Flux. Předtím: ADR-343 Bake Lighting přidá i environment probe (ReflectionProbe přes scénu); vydání 2026.12.33; neověřeno v GUI. **Stav noční práce 4. 12.:** hotovo ADR-338 až 343 (POM, načítání, Bake lighting, SSS/refrakce, interior mapping, env. probe). Další: decaly – zapékání v Brikk / Klay (uzel Decal Godot má), irradiance caching, pak GI + RT odlesky (RTGI + DDGI), generátor světa (+ Materials fáze 2), voda Fluid Flux. Předtím: ADR-342 Materials: interior mapping – falešné místnosti za okny, v noci rozsvícená okna; vydání 2026.12.32; neověřeno v GUI. Další z grafických efektů: decaly (uzel Decal v Godotu existuje; zbývá zapékání v Brikk / Klay), environment probes, irradiance caching; pak GI + RT odlesky (RTGI + DDGI), generátor světa, voda. Předtím: ADR-341 Materials: SSS (kůže, listí, vosk), průsvitnost a refrakce (sklo, led) v sekci „Light & glass“; vydání 2026.12.31; neověřeno v GUI. Další z grafických efektů: decaly (uzel + Brikk / Klay), kaustiky, Beerův zákon, interior mapping, env. sondy, irradiance caching; pak GI + RT odlesky. Předtím: ADR-340 Bake Lighting: tlačítko v liště 3D editoru – LightmapGI, UV2 a GI Static pro statické sítě, světla zůstávají dynamická; vydání 2026.12.30; neověřeno v GUI. Další z grafických efektů: SSS, decaly, refrakce, kaustiky, Beerův zákon, interior mapping, env. sondy, irradiance caching (měkké stíny už engine má – PCSS podle velikosti slunce). Předtím: ADR-339 rychlejší načítání: start hry a `change_scene_to_file` načítají závislosti scény paralelně (`ResourceLoader::load_parallel`, vypínač `application/run/apge_parallel_loading`), ~1,5× na 2 jádrech; vydání 2026.12.29; neověřeno v GUI. Další: grafické efekty. Předtím: ADR-338 APGE Parallax: Curved Silhouette POM ve StandardMaterial3D (ořez obrysu, zakřivení, stíny reliéfu od slunce, hloubka), v Materials (sekce Relief), Megascans (stíny reliéfu) a terénu (`relief_depth`); globální `apge_sun_dir`; vydání 2026.12.28; neověřeno v GUI. Další: rychlejší načítání. Předtím: ADR-336 Materials (fáze 1): knihovna s vlastními kategoriemi, import textur, narovnání z fotky, bezešvé, normála / drsnost / AO z albeda, anti-repeat, makro, detail, 4 vrstvy terénu, Brikk „From Materials…“; vydání 2026.12.26; neověřeno v GUI. Fáze 2: víc vrstev terénu. Pak APGE Parallax (POM). Předtím: ADR-335 Megascans: rostliny s víc materiály (kůra / listí) z OBJ, glTF i FBX; rozhodnutí uživatele k Materials zapsána v `docs/NAVRH_Materials.md` (sekce Rozhodnutí); vydání 2026.12.25. Předtím: ADR-333 výchozí occlusion culling + automatické occludery a face culling uzavřených sítí (i bez LOD), ZIPy ve FileSystemu; ADR-334 Megascans: OBJ, textury z .mtl, odhad albeda, povrch s pomocnou plochou, jméno assetu, ZIP po importu do Koše; nasazeno 2026.12.24, vydání na GitHub; neověřeno v GUI. Další: nástroj Materials (`docs/NAVRH_Materials.md`). Předtím: ADR-332 Megascans – nová karta ve stylu ostatních nástrojů, přes celé okno: záložka Source (Bridge / Fab, mřížka náhledů, velký náhledový obrázek, předvolby kvality, import po snímcích s logem) a Project (importované assety, 3D náhled modelu nebo materiálu na kouli / ploše / krychli, Place in scene, Apply to selected, Add to terrain foliage, Re-import); vydání 2026.12.22; neověřeno v GUI; nesynchronizováno s Docs. Předtím: ADR-331 knihovna Tools – mřížka vyplní šířku (při 1911 px a měřítku 1,25 sedm karet); vydání 2026.12.21.

**Plán z `Downloads\CoPridatDoEnginu.docx` (uživatel 3. 12., pořadí od nejjednodušší, po každé funkci vydání na GitHub, nejdřív studium metod a optimalizace):** 1 rozložení Tools – **hotovo (ADR-331)**; 2 Megascans UI ve stylu ostatních nástrojů – **hotovo (ADR-332)**; 2b occlusion + face culling – **hotovo (ADR-333)**; 2c nástroj Materials – **fáze 1 hotovo (ADR-336), fáze 2 hotovo (ADR-366)**; 3 APGE Parallax (POM) – **hotovo (ADR-338)**; 4 rychlejší načítání – **hotovo (ADR-339)**; 5 Bake lighting – **hotovo (ADR-340)**; 6 SSS a refrakce v Materials – **hotovo (ADR-341)**; 7 interior mapping – **hotovo (ADR-342)**; 8 environment probes – **hotovo (ADR-343)**; 9 decaly (Klay, Brikk, knihovna) – **hotovo (ADR-344)**; 10 DDGI + irradiance cache – **hotovo, čeká na test na RTX (ADR-345)**; 11 generátor světa – **fáze A, B a C hotové (ADR-346–348)**; původně: nástroj Materials – import textur, UV, nastavení materiálu, vrstvy terénu APGETerrain (kreslení / nahrazení výchozích); návrh a popis grafiky pro Gemini v `docs/NAVRH_Materials.md`**; 3 APGE Parallax = Curved Silhouette POM jako sekce ve StandardMaterial3D (silueta, stíny reliéfu od světel, hloubka, LOD); 4 rychlejší načítání – nejpomalejší je otevření projektu (import, skenování); 5 lepší GI + RT odlesky (fallback SSR + sondy); 6 generátor světa ve World (biomy, rostliny/stromy/props, barva vody, počasí a mraky podle biomu, aplikace do APGETerrain, nové UI; létající ostrovy a jeskyně jako samostatné voxel/SDF objekty – schváleno); 7 voda ve stylu Fluid Flux 2.0 (GPU mělká voda, řeky a plochy, déšť / vypařování). Předtím: ADR-330 Vozidla: APGEVehicle + APGEVehicleProfile (12 předloh), arkádová jízda jako GTA, nastupování dveřmi s animací, světla a syntetizované zvuky, volitelné poškození (promáčkliny, kouř, oheň, výbuch), AI řidič, provoz APGETrafficSpawner po silnicích World a z dat (`APGETerrain.get_stream_roads`), šablona „APGE Vehicle – full code“, Klay › Car (díly jako samostatné uzly), karta Vehicles (předlohy, statistiky, Test drive, Add to scene / traffic); vydání 2026.12.20 zahrnuje ADR-328 až 330; neověřeno v GUI; nesynchronizováno s Docs. Sekce pro dokumentaci začátečníků (UI Theme, Zvířata a Food Chain, Vozidla) jsou v `docs/ZACATECNICI_doplneni_ADR328-330.md` – vložit do dokumentu na druhém účtu. Předtím: ADR-328 UI Theme (vzhled UI + 9 hotových obrazovek) a ADR-329 zvířata (APGEAnimal, předlohy, spawn zóny) + nástroj Food Chain; nasazeno jako 2026.12.19. Předtím: ADR-327 Particles – nový nástroj na efekty částic (knihovna 32 předloh, moduly jako Niagara, 3D/2D/PS1, sprity z Pixel Studia, uložení jako .tscn, `APGEParticles.spawn`); vydání 2026.12.18 (obsahuje i ADR-326); neověřeno v GUI. Předtím: ADR-326 Klay: přesný lineární posun gizmem (bez „ujíždění“). Předtím: ADR-325 Pixel Studio: Ctrl/Shift přidá oblast výběru, pravé tlačítko/Alt ubírá, nový sprite Custom podle velikosti výběru; vydání 2026.12.16. Předtím: ADR-324 Cutscenes: dráha kamery z klíčů (K z volné kamery, R nahrání letu, Draw route klikáním do mapy shora), úprava klíčů tažením v náhledu / mapě / sekvenceru, UI jako Unreal Sequencer; runtime režim `path` + `APGECutscenes.evaluate_path`; vydání 2026.12.15; neověřeno v GUI; nesynchronizováno s Docs. Předtím: ADR-323 Cutscenes: let volné kamery náhledu (držení pravého tlačítka + WASD, Q/E dolů/nahoru, Shift 3×, kolečko = rychlost); vydání 2026.12.14; neověřeno v GUI; nesynchronizováno s Docs. Předtím: ADR-322 obálky APGE Tools z obrázků z Gemini (pozadí + logo a název); vydání 2026.12.13. Předtím: ADR-321 budovy z Brikku do knihovny objektů (res://buildings), srovnání terénu pod položeným objektem, oprava zoomu při Shift/Alt + kolečko, Shift = 8× rychlejší kamera, nové obálky nástrojů v Tools; vydání 2026.12.12. Předtím: ADR-320 hráč a NPC: připojený skript (šablony APGE Player / NPC – full code) obsahuje celou logiku v GDScriptu, bez skriptu beze změny; vydání 2026.12.11. Předtím: ADR-319 Klay: generátor low-poly postav (člověk, zombie, zvíře, pták), kostra ze skupin + auto-rig, režim Animate (klíče, časová osa, zrcadlení pózy, onion skin, názvy pro NPC), export s kostrou a animacemi; vydání 2026.12.10; nesynchronizováno s Docs. Předtím: ADR-318 Cutscenes – karta na cutscény (záběry + časová osa, pohyby kamery, dráhy, ostření, dialogy, postavy, zvuk, efekty, přeskočení, Play in game, export videa) a runtime APGECutscenes, napojení na Story; vydání 2026.12.9; nesynchronizováno s Docs. Předtím: ADR-316 Brikk: vlastní dveře, okna a schody z Klay (+ šablony v Klay); ADR-317 Klay: malování na model bez přetékání a děr, detail textury, štětce Spray / Dither / Shade; vydání 2026.12.8; nesynchronizováno s Docs. Předtím: ADR-315 hudba na pozadí v příběhu (quest, krok, dialog, zóna, akce [music], prolínání, ukládání); vydání 2026.12.7; nesynchronizováno s Docs. Předtím: ADR-313 Retro FX (uzel pro PS1 / VHS / CRT vzhled: rozpixelování, barvy + dithering, CRT, aberace, grain, VHS overlay, PS1 chvění vrcholů a afinní textury ve StandardMaterial3D); ADR-314 karta Sky (návrh oblohy s objemovými mraky, horizont, retro → zapečení do panoramy a použití ve scéně); vydání 2026.12.6; nesynchronizováno s Docs. Předtím: ADR-311 doky se po studiích vracejí, Brikk střechy kreslené na výšce zdí (klik = střecha nad místností, přichycení rohů) a export budovy (.tscn/.glb); ADR-312 Story – karta pro questy a dialogy (scénář + graf), NPC, trigger zóny, jumpscary, dabing, ukládání, vzhled dialogů vč. titulků, cíl na obrazovce; vydání 2026.12.5; nesynchronizováno s Docs. Předtím: ADR-309 Landscape přes celé okno + tlačítko Nodes / Tab, oprava pádů Brikku (odložené přestavby panelů), log editoru; ADR-310 uzly multiplayeru (Sync, SpawnPoint, Spawner, Menu, Events) a nastavení s Quick start; vydání 2026.12.4; nesynchronizováno s Docs. Předtím: ADR-308 nabídka aktualizace ve výběru projektů (stáhne, vymění exe, spustí novou verzi); vydání 2026.12.3 na GitHubu; nesynchronizováno s Docs. Předtím: ADR-307 Pixel Studio Outline (Shift+O), Brikk: části zdí (oblast, pás, štětec s prolnutím), dekály/nápisy/cedule, střechy libovolného tvaru (předvolby, hrany po jedné, mansarda, kopule, vikýř, L/T/U půdorysy), místnosti z mnohoúhelníku a kruhu; nesynchronizováno s Docs. Předtím: ADR-306 lišta (poslední nástroj vpravo od Tools), Megascans jako samostatný nástroj, hra v samostatném okně, terén jako Unreal Landscape (dlaždice, předvolby, HUD, skrytí panelů), pokládání objektů (krok otočení, přichycení na objekty, sklon, mřížka, oblíbené), instalátor NSIS + aktualizace z GitHub Releases v knihovně Tools; nesynchronizováno s Docs. Předtím: ADR-305 Brikk (vlastní textury, malování částí, volná okna, schody, nábytek jako instance scén), Klay gizmo bez „utíkání“, Pixel Studio (Select/Color Range, barevný sloupec jako Aseprite, PNG sekvence), nová karta APGE Tools ve stylu Steamu, loga Brikk a Pixel ve stylu Klay; neověřeno v GUI; nesynchronizováno s Docs. Předtím: ADR-304 APGE LOD po vzoru Nanite: hierarchie shluků se zamčenými hranicemi (výběr řezu dělá renderer přes visibility parent, bez děr), HLOD pro skupiny statických objektů; neověřeno na GPU uživatele; nesynchronizováno s Docs. Předtím: ADR-303 Klay: režim Sculpt (štětce jako Nomad, zrcadlení, převod na low-poly se zapečením barev a kanálů), kreslení Roughness/Metallic/Emission v Paint; neověřeno v GUI; nesynchronizováno s Docs. Předtím: ADR-302 Brikk – karta pro budovy (zdi, místnosti, dveře, okna, podlahy, střechy, patra; budova = uzel ve scéně s vygenerovanou sítí a kolizí); Pixel Studio náhledy vrstev a zrychlení; ADR-301 vlastní složka světa pro každou scénu generátoru. Předtím: ADR-300 Klay: přehlednější vzhled tlačítek a panelů. Předtím: ADR-299 APGE Pixel Studio – nová karta pro pixel art (vrstvy, nástroje, zrcadlení, palety, indexované barvy, .aseprite import/export, PNG/spritesheet/JSON/GIF/SpriteFrames/TileSet/textura pro Klay); Klay: drag & drop textur opraven, Resolution px/m, spodní panel schovaný na kartách Klay a Pixel Studio; neověřeno v GUI; nesynchronizováno s Docs. Předtím: ADR-298 Klay: tažení ploch (úchyt i tah za plochu), panel Textures (import do `res://textures`, Apply, přetažení na model, štětec s texturou), ikony lišt, šablony Tree/Pine/Bush, širší pravý panel; neověřeno v GUI; nesynchronizováno s Docs. Předtím: ADR-297 Klay: editace sítě (Vertex/Edge/Face, vysunutí, rozdělení, spojení, primitiva), kopírování mezi modely a zrcadlení (Left/Right); neověřeno v GUI. Předtím: ADR-296: v kořeni jen `APGE.exe` (staré exe a obsah `_to_delete` smazány, ~10 GB); projekty se přesouvají do `Dokumenty\APGE Projects` (`presun_projektu.bat` spustí uživatel), Project Manager je bere odtud a otevře se maximalizovaný; ikony kategorií jako plné symboly; `<iterator>` v apge_terrain_editor/apge_world_editor kvůli buildu pro Linux. Předtím: ADR-295 Klay – APGE Model Studio, fáze 1: karta „Klay“ vestavěná v enginu (nativní `APGEKlayEditorPlugin`, UI v GDScriptu vložené do exe, doky se na kartě schovají): kostky ve skupinách, krabicové UV, kreslení na model i texturu, G/R/S se snapem, Zpět/Znovu, `.klay`, export GLB; testy 30 + 29 kontrol v Godotu 4.7.2; neověřeno v GUI APGE; nesynchronizováno s Docs. Předtím: ADR-294 ikony složek kategorií APGE v Create New Node (12 SVG ve stylu Godotu, kategorie Gameplay a Audio); neověřeno v GUI; nesynchronizováno s Docs. Předtím: ADR-293 oprava ukončení podle deníku (start už nezabije končící Project Manager, Stop nečeká na hlavním vlákně editoru, pojistka 15 s); ADR-292 osvětlení podle GTA 6 / patentů Rockstaru: AO jen na nepřímé světlo, RT stín jen na přímé, odražené světlo od země (bounce map), LOD lesa podle velikosti na obrazovce. Neověřeno na GPU: vzhled RT. Předtím: ADR-291 Stop hry z editoru = řádné ukončení (ne TerminateProcess), start počká na dobíhající proces a zkusí Vulkan znovu, deník `logs\apge_exit.log` vedle exe. Předtím: ADR-290 Foliage LOD – řetěz 4 LOD stromů místo voxelových krychlí (po vzoru Nanite Foliage), dělení po stromech u kamery, levné stíny, RT z řídké koruny; demo 1,11 G → 18,7 M trojúhelníků. Předtím: ADR-289 spolehlivé ukončení procesu (pojistka od konce smyčky, deník `%TEMP%\apge_exit.log`, úklid visících procesů při startu). Předtím: ADR-288 stíny terénu z výškové mapy (kopce stíní údolí do 4 km), světlejší zem pod trávou; ADR-287 vzhled ve stylu Chlorophyll, studie `docs/PHOTOREALISM.md`, Performance = RTX 2050, úklid. Neověřeno na GPU: vzhled a FPS dema, RT (`RT_PROBE.bat`), nápověda F1.

Pravidla: max. ~10 bodů, každý jeden řádek s přesným dalším krokem. Hotový bod smaž a přidej jeden řádek do sekce 8.

| # | Bod | Stav | Přesný další krok |
| --- | --- | --- | --- |
| 1 | GUI ověření ADR-240–258 | Čeká na uživatele | Otevřít streamovaný terén Benešova (`stream_source` = `projects/benesov_z/data/cache/editor_regions`), poslat snímky a log |
| 2 | Univerzální import (ADR-259) – ověření na PC | Čeká na uživatele | Otevřít `editor_regions_osm` a poslat snímky; jiná země: `pip install rasterio pyproj osmium`, Copernicus GLO-30, `import_world.py` |
| 3 | GUI ověření grafiky, RT a hráče (ADR-276–280) | Čeká na uživatele (exe nasazen; RT test: `RT_PROBE.bat` v kořeni → `temp/rt_probe2/log_*.txt`, `rt_on_*.png`) | Spustit `demo/apge_character_demo.tscn` (F6), přepnout V, zkusit přelez/bazén/dveře; World › Megascans importovat 1 asset z Bridge a 1 ZIP z Fab; World › Optimization › Realistic RTX → FPS na RTX 3060 |
| 4 | Hráč – další funkce | Čeká na zadání | Podle uživatele: míření/zbraně, ragdoll (Euphoria-like), auta; blend tree natáčení a úkrokú; FPP ruce |
| 5 | Megascans – další | Nezačato | Povrch → vrstva povrchu `APGETerrain` (trojplanár, měřítko z JSON) |
| 7 | GUI ověření nástrojů světa (ADR-281) | Čeká na uživatele | Vybrat APGETerrain → World Tools › Roads & Water: nakreslit silnici, řeku přes útes, jezero; Objects: položit model; World › Megascans: Find Bridge Library |
| 6 | Vstupy do budov (ADR-275) | Odloženo uživatelem | Až po základních funkcích: zapnout `stream_building_entrances`, ověřit v GUI, pak 8a-2 interiéry |
| 8 | Přepis zbytku do C++ (ADR-216, etapy 8–10) | Rozpracováno | Nativně GDScript uzly chybějící v novém projektu (Marker, Trigger, ZombieSpawner, obrazovka APGE: Studio C, vizuální skripty, prefaby), pak interiéry 8a-2…8d, herní moduly |
| 10 | Multiplayer – ověření a další | Čeká na uživatele | Zapnout v Project Settings › Multiplayer, nastavit scénu hráče a pravidlo (owner, position); spustit 2× hru (Host / Join 127.0.0.1); pak: predikce pohybu, přenos scény (změna levelu), Steam |
| 11 | Demo světa – ověření (ADR-284, 290) | Čeká na uživatele | Otevřít `projects/apge_world_demo`: F4 panel (trojúhelníky, FPS), F3 průlet, F7 RT → snímky; cíl 1080p 30 FPS na RTX 2050; při exitu poslat `%TEMP%\apge_exit.log` |
| 12 | Klay – ověření v GUI a fáze 2 (ADR-295) | Čeká na uživatele | Otevřít kartu Klay vedle 2D/3D/Script/APGE, postavit model z kostek, Tab → Paint, File › Export GLB do projektu → snímky; pak fáze 2: editace sítě a retro filtr v C++, `APGERetroMaterial`, generátor PS1 stromů |
| 9 | Smazat staré GDScript systémy | Čeká na bod 8 | Po každé nativní náhradě přesunout odpovídající část `world/` a `systems/` do `_to_delete/` a ověřit, že projekty běží |

### Rozhodnutí uživatele (25. 11. 2026)

- Studio C a vizuální skripty zůstávají součástí enginu.
- Staré GDScript systémy se po nativní náhradě smažou.
- Data: tvůrce má mít možnost přidat prakticky jakýkoli terén a layout měst a států.
- Dokument se zrcadlí do repa jako `docs/APGE.md`.
- Vstupy do budov a opravy drobností počkají – nejdřív základní funkce a vizuál enginu (26. 11.).
- Hráč 1. verze: pohyb + kamera + interakce, model a animace Mixamo/vlastní (26. 11.); GPU RTX 3060, Megascans z Bridge i Fab.
- Data z instalace komerčních her (GTA VI v `Downloads/Assety`) se nepoužívají – šifrované archivy a chráněný obsah; funkce RAGE dál jen z veřejných patentů, přednášek a pozorování hry (Claude, 25. 11.).

## 8. Dokončené body

**Nejnovější nahoře, jeden řádek na bod; podrobnosti v `docs/DECISIONS.md` pod číslem ADR.** Starší období jsou sloučená do souhrnných řádků.

| Datum | ADR | Hotovo |
| --- | --- | --- |
| 7. 12. 2026 | 380 | Pixel Studio jako Aseprite – fáze 2: inkousty, Blur, Jumble, Curve, Polygon, Text, vlastní štětec (2026.12.66) |
| 7. 12. 2026 | 381 | Pixel Studio jako Aseprite – fáze 3: tilemapy, slices, Tiled mode, Preview, import sprite sheetu (2026.12.67) |
| 8. 12. 2026 | 382 | Pixel Studio – nové ikony z Gemini (2026.12.68) |
| 8. 12. 2026 | 383 | Pixel Studio – čistší rozložení nástrojů a panelů (2026.12.69) |
| 8. 12. 2026 | 384 | Pixel Studio – pixel-art vzhled UI, písmo Minecraft (2026.12.70) |
| 8. 12. 2026 | 385 | Prvky UI enginu podle sady z Gemini (2026.12.71, GitHub) |
| 8. 12. 2026 | 386 | Okno Tools Library podle návrhu (2026.12.71, GitHub) |
| 8. 12. 2026 | 387 | Správce projektů podle návrhu (2026.12.72, GitHub) |
| 8. 12. 2026 | 388 | Oprava smyčky aktualizace, verze zabudovaná v exe (2026.12.72) |
| 8. 12. 2026 | 389 | Nové logo, splash, ikony nástrojů a šablon (2026.12.73, GitHub) |
| 8. 12. 2026 | 390 | Hra v samostatném okně (2026.12.74, GitHub) |
| 8. 12. 2026 | 391 | APGE Paint fáze P1 + vlastní štětce (2026.12.75, GitHub) |
| 8. 12. 2026 | 392 | APGE Paint fáze P2 – štětce, stabilizace, editor štětců (2026.12.76, GitHub) |
| 8. 12. 2026 | 393 | APGE Paint fáze P3 – vrstvy + oprava okna Paint (2026.12.77, GitHub) |
| 8. 12. 2026 | 394 | APGE Paint fáze P4 – výběry a transformace (2026.12.78, GitHub) |
| 8. 12. 2026 | 395 | APGE Paint fáze P5 – barvy a filtry (2026.12.79, GitHub) |
| 8. 12. 2026 | 396 | APGE Paint fáze P6 – textury a hra (2026.12.80, GitHub) |
| 8. 12. 2026 | 397 | Tlak pera (tablety / pen displeje) v Paintu, Klay a Landscape + stabilizace (2026.12.81, GitHub) |
| 8. 12. 2026 | 398 | APGE Paint – nová domovská obrazovka (2026.12.82; grafika z Gemini 2026.12.83, GitHub) |
| 8. 12. 2026 | 399 | APGE Paint – vektorové kreslení, ostré při jakémkoli přiblížení (2026.12.84, GitHub); oprava rozložení na menší obrazovce 2026.12.85 |
| 8. 12. 2026 | 400 | Content – ostré náhledy pixel artu (2026.12.86, GitHub) |
| 8. 12. 2026 | 401 | Oprava rozbitého textu (kerning ve fallback textovém serveru) (2026.12.87, GitHub) |
| 8. 12. 2026 | 402 | Tools – průběh stahování aktualizace (2026.12.88, GitHub) |
| 8. 12. 2026 | 403 | Paint – zkratky a nástroje Krity (2026.12.89, GitHub) |
| 8. 12. 2026 | 404 | Paint – vrstvy jako Krita (2026.12.90, GitHub) |
| 10. 12. 2026 | 405 | Paint – .kra, .psd, filtrové vrstvy, autosave (2026.12.91, GitHub) |
| 7. 12. 2026 | 379 | Pixel Studio jako Aseprite – fáze 1: transformace úchyty (RotSprite), úpravy barev, FX (2026.12.65) |
| 7. 12. 2026 | 378 | Pixel Studio: šachovnice podle zoomu (2026.12.64) |
| 7. 12. 2026 | 377 | Pixel Studio jako Aseprite: výběr, Shading, pozadí (2026.12.63) |
| 7. 12. 2026 | 376 | FileSystem natvrdo nahrazen prohlížečem obsahu, Content první, nabídka FileSystemu na pravém tlačítku (2026.12.62) |
| 7. 12. 2026 | 375 | Prohlížeč obsahu ve stylu UE místo FileSystemu (2026.12.61) |
| 7. 12. 2026 | 374 | Vzhled editoru UE5 + spodní lišta Content Drawer / Cmd (2026.12.61) |
| 7. 12. 2026 | 373 | Ikony editoru ve stylu UE (sada z Gemini, volba APGE Icons) (2026.12.60) |
| 6. 12. 2026 | 372 | Oprava pádu po exportu z Klay (Landscape ghost / kurzor) + nový generátor hloubky z fotky (2026.12.59) |
| 6. 12. 2026 | 371 | Materials: náhledy z generátoru editoru, seznam mazání mimo projekt, From photo na obrazovku (2026.12.58, nevydáno) |
| 5. 12. 2026 | 370 | Materials bez zamrznutí při otevření (cache náhledů) + From photo: přesný výběr, zoom, mřížka vzoru, bezešvé řezem, náhled dlaždic (nasazeno 2026.12.57, nevydáno) |
| 5. 12. 2026 | 369 | Vítr pro stromy a vegetaci (sekce Wind ve StandardMaterial3D) + tráva z karet s texturou, atlas druhů, APGEGrassPatch, Scatter s trávou (nasazeno 2026.12.56, nevydáno) |
| 5. 12. 2026 | 368 | Landscape moderně (vzhled, sekce, Recent, zkratky, tvary štětce, 3D kurzor) + Brikk Sculpt bez sekání (nasazeno 2026.12.55, nevydáno) |
| 5. 12. 2026 | 367 | Brikk: Sculpt bloky – push / pull ploch myší, Ctrl+tah vytáhne nový blok (nasazeno 2026.12.54, nevydáno) |
| 5. 12. 2026 | 366 | Materials fáze 2: až 28 vlastních vrstev terénu (mapa indexů, Texture2DArray, Landscape › Custom layers) |
| 3. 12. 2026 | 332 | Megascans: nová karta (Source s náhledy a importem, Project s 3D náhledem a akcemi Place / Apply / Foliage), přes celé okno |
| 3. 12. 2026 | 331 | Knihovna Tools: mřížka všech nástrojů vyplní šířku okna (dopočet sloupců a šířky karet) |
| 3. 12. 2026 | 330 | Vozidla: APGEVehicle / APGEVehicleProfile (12 předloh), jízda jako GTA, nastupování dveřmi, světla, zvuky, poškození, AI provoz po silnicích, šablona full code, Klay › Car, karta Vehicles |
| 3. 12. 2026 | 328–329 | UI Theme (vzhled UI, 9 hotových obrazovek); zvířata APGEAnimal (14 předloh, spawn zóny) a nástroj Food Chain |
| 3. 12. 2026 | 324 | Cutscenes: dráha kamery z klíčů (K, nahrání letu R, kreslení trasy shora), klíče tažením v náhledu, mapě i sekvenceru, UI ve stylu Unreal Sequencer, runtime režim `path` |
| 3. 12. 2026 | 323 | Cutscenes: volná kamera náhledu létá přes WASD při držení pravého tlačítka, Q/E dolů/nahoru, Shift 3×, kolečko mění rychlost |
| 30. 11. 2026 | 295 | Klay – APGE Model Studio, fáze 1: karta „Klay“ vestavěná v enginu, v každém projektu, doky se na ní schovají (kostky, skupiny, krabicové UV, kreslení na model i texturu, G/R/S se snapem, Zpět/Znovu, formát `.klay`, export GLB do projektu, rozpočet PS1) |
| 30. 11. 2026 | 294 | Ikony složek kategorií (World, Terrain, Nature, Water, Weather, Physics, Gameplay, Audio, Rendering, Other, Internal) ve stylu Godotu v Create New Node; nové kategorie Gameplay a Audio v pořadí |
| 30. 11. 2026 | 293 | Ukončení podle deníku: start nechá končící proces 20 s doběhnout (nezabije Project Manager uprostřed uvolňování Vulkanu), Stop z editoru čeká ve vlákně na pozadí (bez deadlocku s ladicím spojením), pojistka 15 s |
| 30. 11. 2026 | 292 | Osvětlení podle GTA 6 a patentů Rockstaru: RT AO jen na nepřímé světlo a RT stín jen na přímé (konec tmavých skvrn), odražené světlo od země z „bounce map“ (US 11,534,688), LOD lesa podle velikosti na obrazovce s koeficientem kvality (US 11,978,162) |
| 30. 11. 2026 | 291 | Stop hry z editoru ukončí hru řádně (událost `Local\APGE_quit_<pid>`, TerminateProcess až po 10 s), start čeká až 60 s na dobíhající proces v ovladači, Vulkan se při startu zkusí znovu (8×), deník `logs\apge_exit.log` vedle exe |
| 30. 11. 2026 | 290 | Foliage LOD po vzoru Nanite Foliage: 4 LOD stromů místo voxelových krychlí (kaštan 63 k / 13 k / 2,7 k / 350 troj.), dělení po stromech u kamery, stíny z LOD 2, kaskády 300 m, RT z řídké koruny; demo 1,11 G → 18,7 M trojúhelníků |
| 30. 11. 2026 | 289 | Spolehlivé ukončení: pojistka 8 s od konce hlavní smyčky, deník `%TEMP%\apge_exit.log`, nový start ukončí visící končící proces |
| 30. 11. 2026 | 288 | Stíny terénu z výškové mapy (`terrain_shadows`): kopce stíní údolí za dosahem kaskád, výpočet ve vlákně, měkký polostín |
| 30. 11. 2026 | 287 | Vzhled ve stylu Chlorophyll: louka do dálky (`distant_meadow`), trsy trávy, luční květy, krajina podhůří s meandry a doprovodnou zelení, zelené vzdálené lesy; Performance = RTX 2050 (1080p 30 FPS); studie `docs/PHOTOREALISM.md`; úklid kořene enginu |
| 29. 11. 2026 | 286 | Třídní reference APGE v nápovědě editoru (F1, Ctrl+klik, popisky inspektoru): 46 tříd, 168 metod, 344 vlastností, apge_* v Environment/CameraAttributes/ProjectSettings; generátor `doc_src/gen_docs.py` |
| 29. 11. 2026 | 285 | RT vidí terén (výšková záplata) a stromy (zjednodušená koruna); transformace instancí jen při skenu; tráva rozmisťovaná ve vláknech |
| 29. 11. 2026 | 284 | `APGEWorldGenerator` (16 km, eroze, řeky, jezera, evropské biomy), normálové a HRA mapy vrstev terénu, demo `projects/apge_world_demo` (den/noc, počasí, zvuky, F1–F7) |
| 29. 11. 2026 | 283 | Zvukový systém APGE Audio: APGESoundEmitter/Sound/SoundBank, zóny a portály, ambient a hudba, zakrytí, HRTF, zvuky podle povrchu |
| 29. 11. 2026 | 282 | Vestavěný multiplayer `APGENetwork` + karta Multiplayer v Project Settings; Megascans: výsledek vedle zdroje v projektu (`res://Megascans/<asset>/`), soubory pojmenované podle assetu (`*_mesh.res`), skok ve FileSystemu na výsledek, tlačítko Use on Selected Node |
| 26. 11. 2026 | 281 | World Tools: režim Roads & Water (silnice/cesta/řeka klikáním s předvolbami, automatické i ruční vodopády řek, jezero plněním údolí nebo obrysem s vykopáním dna, vodopád na hranu útesu s tůní) a Objects (prohlížeč modelů s náhledy, pokládání s náhledem, rozsyp); Megascans ve 3 krocích s náhledy, filtrem a předvolbami kvality |
| 26. 11. 2026 | 280 | Oprava RT na NVIDIA (prohozené miss/closest-hit), ladicí režim `rendering/apge/rt_debug` |
| 26. 11. 2026 | 279 | Hráč `APGECharacter` FPP/TPP (GTA styl) a `APGEInteractable`, ukázka `demo/apge_character_demo.tscn`, Mixamo → AnimationLibrary |
| 26. 11. 2026 | 278 | Ikony ve stylu Godotu pro všechny APGE uzly a obrazovku APGE |
| 26. 11. 2026 | 277 | Předvolby kvality (Performance → Cinematic RTX), FSR 2 s dynamickým rozlišením, zapnutí LOD systému |
| 26. 11. 2026 | 276 | Import Quixel Megascans (Bridge export, ZIP z Fab) → ORM materiál, síť, scéna, vrstva rozsevu |
| 26. 11. 2026 | 274 | Štětce hustoty trávy a lesa, křivky silnic/cest/řek (APGEWorldPath) se srovnáním terénu, korytem a vodou |
| 26. 11. 2026 | 273 | Panel World Tools v 3D pohledu: sochání (rampa, výška, eroze, terasy, tvrdost), malování povrchů, rozsyp modelů s pravidly |
| 26. 11. 2026 | 272 | Karta World (přehled, import reálných dat z editoru, optimalizace), APGE uzly ve složkách podle kategorií, ikony |
| 26. 11. 2026 | 271 | Realističtější řeky a pěna, nastavení barev/průhlednosti/zákalu vody, řasy, listí a odpad na hladině, 3D plovoucí větve |
| 26. 11. 2026 | 270 | Pěna ve vodě (čepice podle větru, peřeje, břehy), odrazy scény s RT/GI v hladině, voda osvětlená GI, reakce na déšť a oblačnost |
| 26. 11. 2026 | 269 | Prostorové vlny: jemné dlaždice hladiny u kamery (0,5 m), vlny podle větru a rozběhu (JONSWAP), hustší síť oceánu |
| 25. 11. 2026 | 268 | SSIL s viditelnostní bitovou maskou (32 sektorů, tloušťka povrchu), vypínač `rendering/environment/ssil/apge_bitmask` |
| 25. 11. 2026 | 267 | Buňky lesa ve vláknech (`WorkerThreadPool`), hlavní vlákno jen RenderingServer; compute shader zamítnut (data terénu na CPU) |
| 25. 11. 2026 | 266 | FFT oceánu na GPU (compute, 256², `Texture2DRD`, asynchronní výšky pro vztlak, záloha CPU, `apge/water/ocean_gpu`); látka změřena a zůstává na CPU |
| 25. 11. 2026 | 265 | Šikmé střechy u nádvoří, kopule a cibule, potoky a řeky z čar OSM; oprava bílých stromů; snímky přes lavapipe (`tools/engine_build/tests/`) |
| 25. 11. 2026 | 264 | Části budov z OSM (`building:part`, `min_height` – visící objemy v enginu) a moře z pobřeží OSM (hladina 0 m, ostrovy) |
| 25. 11. 2026 | 263 | Props z OSM (lampy, lavičky, koše, kříže, stožáry, herní prvky, cedule, ploty, zdi) a budovy s nádvořím (díry v půdorysu) |
| 25. 11. 2026 | 262 | Stromy z lidaru se čtou podle polohy (oprava chybných offsetů, 31× víc stromů), doplnění lesa `data_fill`, `fix_trees_index.py` |
| 25. 11. 2026 | 261 | Proces enginu vždy skončí: po zavření, po chybě startu i po pádu (tvrdé ukončení + pojistka 10 s) |
| 25. 11. 2026 | 260 | Maska trávy a drobnosti na zemi (kameny, pařezy, klády, houby, kapradí, trsy, květiny, semenáčky) z dat regionu nativně; `import_world` je vyrábí i pro OSM |
| 25. 11. 2026 | 259 | Univerzální import světa: formát regionu jako veřejná specifikace (`docs/REGION_FORMAT.md`), `import_world.py` – DEM z GeoTIFF v libovolném CRS, OSM (i celý stát z .pbf), GeoJSON, rámec tmerc/krovak, zarovnání terénu, pokračování po přerušení |
| 25. 11. 2026 | – | Hlavní dokumentace (tento dokument), `AGENTS.md` jako odkaz sem, zrcadlo `docs/APGE.md`, staré handoffy v `docs/_archiv/` |
| 21. 11. 2026 | 258 | Props, landmarky, ploty, zdi, zříceniny, parkoviště a keře z dat regionu |
| 21. 11. 2026 | 257 | Skutečné stromy z lidaru (`trees.bin`) ve foliage vrstvách, filtr jehličnany/listnáče |
| 21. 11. 2026 | 256 | Budovy (střechy sedlové/valbové/ploché, okna, kolize) a silnice ze streamovaných dat |
| 21. 11. 2026 | 255 | Hybridní GI: SDFGI + SSIL jedním přepínačem, benchmark Ultra |
| 21. 11. 2026 | 254 | Voda z `water/` regionu jako APGEWaterBody ve streamovaném terénu |
| 21. 11. 2026 | 249–253 | Streamovaný terén z geodat 1:1: vlákna, koryta, landuse, štětce s Undo |
| 21. 11. 2026 | 250–251 | Voxelové LOD pro všechny objekty; DOF jen na vzdálené objekty |
| 20.–21. 11. 2026 | 240–248 | Nativní terén v každém projektu, tráva (Acerola), lesy v úrovních, kontaktní stíny, trhání látek, vlasové karty |
| 20.–21. 11. 2026 | 225–239 | Voda W1–W4 a FFT oceán, látky a vlasy, štětec, benchmark, terén se štětci a malováním |
| 20. 11. 2026 | 216–224 | Přepis grafiky do C++: atmosféra, počasí, sníh, RT, GI, kamera, LOD v Environment |
| 19.–20. 11. 2026 | 203–215 | APGE jako vlastní engine: značka, anglické UI, obrazovka APGE, mapa a interiéry v editoru, zrušen starý editor projektu |
| do 19. 11. 2026 | 119–202 | Projekty, scény, Studio C, GDScript a vizuální skripty, editor mapy, atmosféra a RT v GDScriptu |
| do 11/2026 | 1–118 | Geo pipeline ČÚZK, streaming světa v GDScriptu, budovy s interiéry, hra Benešov Z |

## 9. Log oprav

**Nejnovější nahoře; jeden řádek = příznak → příčina a oprava.** Starší opravy GDScript části jsou v `docs/CHANGELOG.md`.

| Datum | Oblast | Příznak | Příčina a oprava |
| --- | --- | --- | --- |
| 30. 11. | Ukončení | I po ADR-291 visící proces | Deník: nový editor zabil Project Manager 19 ms po začátku řádného ukončení (úklid ADR-289); hra po Stop čekala na ladicí spojení editoru, jehož hlavní vlákno čekalo na hru → pojistka ji zabila (ADR-293) |
| 30. 11. | RT | Tmavá místa s RT | Kompozice násobila celou barvu AO i RT stínem → AO jen nepřímá, stín jen přímá složka (ADR-292) |
| 30. 11. | Ukončení | Proces APGE 0,1 MB visí, ukončení 30+ s, start „Unable to initialize video driver“ | Editor zabíjel hru `TerminateProcess` uprostřed práce GPU → ovladač v jádře dlouho uklízí; teď řádný konec + čekání + opakování Vulkanu (ADR-291) |
| 30. 11. | Lesy, výkon | Demo 2 FPS (1,11 G troj.), LOD „obří kostky“, RT tmavé skvrny | Plný strom 63 k troj. do 170 m + keře plným modelem, dál voxely; RT bral plné voxelové koruny → řetěz LOD 0–3, stíny z LOD 2, RT z řídkého LOD 3 (ADR-290) |
| 30. 11. | Ukončení | Po zavření projektu proces visí v pozadí, engine nejde znovu spustit | Pojistka ADR-261 vznikala až po `os.run()` → zaseknutí v `finalize()` nehlídala; teď vlákno od startu, odpočet od konce smyčky, úklid při startu (ADR-289) |
| 30. 11. | Lesy | Vzdálené lesy bílé (voxely, proxy) | Kůra s texturou má bílé albedo → průměr textury albeda × albedo (ADR-287) |
| 30. 11. | Terén | Mezi stébly holá hnědá hlína | Travnatá vrstva bere zastíněnou barvu báze trávy (`distant_meadow`, ADR-287) |
| 29. 11. | RT | „RT kompletně rozbitý“ v otevřeném světě | RT bralo jen uzly; terén a vegetace (RenderingServer) v TLAS chyběly → paprsky procházely zemí a lesem. `_collect_terrain` je dodá (ADR-285) |
| 29. 11. | Terén | Shader vrstev s mapami se nepřeložil | `return` ve `fragment()` je v Godot shaderech zakázán → if/else |
| 29. 11. | Demo | Dvojité sluneční světlo | Atmosféra s `apge_atmosphere_sun` má vlastní slunce → ze scény odstraněn DirectionalLight3D |
| 26. 11. | RT | RTX 3060: s RT černá podlaha a světlé halo u objektů, ladicí varianty shaderu „VkResult -3“ | Moduly miss a closest-hit prohozené: reflexe Godotu řadí stupně podle enumu (RAYGEN < ANY_HIT < CLOSEST_HIT < MISS), moduly bere v pořadí předání → zdroje se předávají v pořadí enumu (ADR-280). Nalezeno lavapipe + validační vrstvou (pName-00707); ladění `rendering/apge/rt_debug` 1–4 |
| 26. 11. | Terén | Heightmap terén fialový s modrými a bílými skvrnami (NVIDIA), černý (lavapipe) | `landuse_at` s parametry `out` se bez landuse mapy vracel dřív → GLSL zkopíroval nedefinovaný `lu_tint`; výstupy se teď zapíšou vždy. Navíc sítě terénu mají vždy `CUSTOM0` (nuly), protože ho shader čte |
| 26. 11. | Ukončení | Únik ViewportTexture při zavření scény s vodou a kamerou | Statická cache `APGEGlobals` držela texturu vlnek → `APGEGlobals::free_cache()` v `uninitialize` |
| 26. 11. | Megascans | Prázdné textury po uložení (368 B .res) | `PortableCompressedTexture2D` bez `keep_compressed_buffer` neukládá data; `FLAG_CHANGE_PATH` vrací cestu → `set_path(path, true)` |
| 26. 11. | Voda | Hladina shora plochá, bez průhledu na dno a pěny | Opačné pořadí vrcholů → kreslila se větev „zespodu“; `make_mesh` natočí trojúhelníky nahoru (ADR-270) |
| 25. 11. | Lesy | Výchozí smrk v blízké úrovni celý bílý | `foliage_color` se použila jen ve vzdálených úrovních → kopie sítě s listím v barvě vrstvy (ADR-265) |
| 25. 11. | Stromy z dat | U kamery v lese skoro žádné stromy z lidaru (1 550 z ~48 000) | `trees.bin` měl i okraj regionu, offsety indexu jen jádro → engine čte celý soubor a dělí podle polohy; `region_clip` přepisuje oba soubory (ADR-262) |
| 25. 11. | Start (Windows) | Po výběru projektu „Unable to initialize video driver“, pomohl až Správce úloh | Předchozí proces visel při ukončení a držel GPU → tvrdé ukončení procesu, pojistka 10 s, bez WER dialogu (ADR-261) |
| 21. 11. | Stromy z dat | 89 % jehličnanů místo 13 % | Sloupec typu nese +2 pro lesní strom → jehličnan = (hodnota mod 2) > 0,5 |
| 21. 11. | Props | Špatně natočená auta na stáních | Sjednoceno s GDScript streamery: body `rotation.y = yaw`, stání `−yaw + π/2`, auto podél Z |
| 21. 11. | Budovy | Stěny by mířily dovnitř | Vnější normála pro kladnou plochu v rovině x–z je (dz, −dx) |
| 21. 11. | Terén | „Invalid setter“ pro `stream_water` | Vlastnost přidaná před `bind_method` → bindy před `ADD_PROPERTY` |
| 21. 11. | Terén | Chyby chybějícího `world_meta.json` | Ošetřeno `FileAccess::exists` |
| 21. 11. | Build | Chyba překladu `Vector2 xz(…)` | Most vexing parse → `Vector2 xz = Vector2(…)` |
| 21. 11. | Tráva | „Material is null“ v dummy rendereru | Vrstva uvolňovala materiály před instancemi → `emit_changed` jako první |
| 21. 11. | Build (Windows) | Chyba v `apge_lod.cpp` | Makro `far` z Windows → proměnná přejmenována na `far_lod` |
| 21. 11. | Látky | `tear_at` dělal jen díry | Trhání dělením vrcholů, odtržený kus padá |
| 21. 11. | Globální parametry | 3 951 chyb `global_shader_parameter_get`, vlajky se nehýbaly | Mimo editor zakázáno → cache `APGEGlobals` z ProjectSettings |
| 21. 11. | Lesy | Pád při kopírování stavu vrstev | `HashMap` v `Vector` → ukazatele `LayerState*` |
| 21. 11. | Ukončení | Úniky při zavření | `free_cache()` všech modulů, `_free_cell` s kontrolou RenderingServeru |
| 21. 11. | Tráva | Nulová báze na rovině | Ochrana nulové osy |
| 21. 11. | Benchmark | Menu přesáhlo okraj obrazovky | Ukotvení vpravo + ScrollContainer |
| 20. 11. | Terén | Do nového projektu nešel přidat terén | Terén přepsán jako nativní `APGETerrain` (GDScript verze přejmenována na `APGEGameTerrain`) |

## 10. Build, nasazení a testy

**Změna C++ jde vždy cestou: Linux build → headless test → Windows cross-build → nasazení exe → synchronizace zdrojů na PC → zápis do dokumentace.** Zdrojem pravdy pro kód modulu je kopie na PC v `tools/engine_build/apge_native/`.

### Build (cloudová session)

1. Zdroje modulu: `/home/claude/apge_port/module/` (+ `apge_environment_fields.gen.h`, `apply_apge_native.py`). Pokud session nemá kopii, stáhni ji z PC (`tools/engine_build/apge_native/`).
2. Godot: `/home/claude/eng/godot-4.7.2-stable`; modul kopírovat do `modules/apge/`, `.gen.h` pole Environment do `scene/resources/`. Patche Godotu aplikuje `apply_apge_native.py` z `.apge_orig` kopií.
3. Linux test build: `scons platform=linuxbsd target=editor production=no` (bez openxr, mono, webrtc, theora; text server fb).
4. Windows: `/home/claude/eng/build.sh` (MinGW, log `build.log`). Před přepnutím platformy smazat `modules/register_module_types.gen.cpp`.
5. **Nová session = první build celý** (cloud má 2 jádra; zdroje Godotu jsou v `engine/godot-4.7.2-stable.zip` na PC, GitHub bývá blokovaný). Postup z `build_mingw.sh` + `scu_build=yes winrt=no angle=no`; MinGW přepnout na posix (`update-alternatives --set x86_64-w64-mingw32-g++ …-posix`, totéž gcc). Celý build ~1,5–2 h, další změny v téže session jen přeložené soubory + link (minuty) – proto pracuj v jedné session a změny C++ dávkuj. Syntaxi nového souboru ověř dřív: `x86_64-w64-mingw32-g++ -std=gnu++17 -fsyntax-only -DTOOLS_ENABLED -I. -Iplatform/windows -Ithirdparty/zlib …` (sekundy).

### Nasazení na PC

1. Exe pošli jako soubor a zapiš na PC jako `APGE_novy.exe`.
2. Příkazem na PC přesuň (`mv`) na `APGE.exe` (selže, když engine běží – požádej uživatele o zavření). **V kořeni smí být jediný spouštěcí soubor `APGE.exe`** (uživatel 30. 11.) – žádné zálohy ani `*_novy.exe`, konzolová verze se nepoužívá (`APGE.exe … > log.txt` zapisuje výstup také).
3. Zdroje zabal (`tar`), zapiš do `tools/engine_build/apge_native/` a rozbal s `--overwrite`; archiv přesuň do `_to_delete/`.

### Testy

| Test | Co ověřuje |
| --- | --- |
| Headless skript (`godot --headless --script x.gd`, kontroly v `_process`) | Nativní třídy, počty instancí, geometrie, kolize, úniky při ukončení |
| Snímek přes lavapipe (`xvfb-run … --rendering-driver vulkan --script tools/engine_build/tests/shot.gd`) | Vzhled streamovaného světa (ne výkon) |
| `glslangValidator` | Překlad vložených GLSL compute shaderů |
| `tests/tools/*.tscn` (`check_scripts`, `project_tests` jako první, `scene2d_tests`…) | GDScript část editoru a projektů |
| `projects/apge_benchmark` | Výkon a vzhled na GPU – spouští uživatel |
| Data Benešova (region `r-1_-1`) | Reálný streaming: terén, landuse, voda, budovy, silnice, props, stromy |

GPU v cloudu není. Vzhled jde ověřit snímky přes softwarový Vulkan (Xvfb + lavapipe, `tools/engine_build/tests/shot.gd`, ADR-265); výkon a GUI editoru ověřuje uživatel a posílá snímky nebo log.

## 11. Přílohy v `docs/`

**Čti jen přílohu, kterou úkol potřebuje; stav a plán bereš vždy z tohoto dokumentu.** Soubory označené „nahrazeno“ přesunout do `docs/_archiv/` (hotovo 25. 11.).

| Soubor | Kdy ho číst | Stav |
| --- | --- | --- |
| `DECISIONS.md` | Podrobnosti rozhodnutí podle čísla ADR (1–293) | Aktivní, přidávat na konec |
| `PHOTOREALISM.md` | Fotorealismus: techniky, ceny, stav APGE, rozpočet RTX 2050, plán grafiky | Aktivní |
| `RAGE_RESEARCH.md` | Patenty a přednášky RAGE, základ funkcí | Aktivní |
| `REGION_FORMAT.md` | Formát dat regionu, který streamuje APGETerrain (pro importéry a exportéry) | Aktivní (verze 1) |
| `CLOUD_RENDERING_DESIGN.md`, `RENDER_PIPELINE_PLAN.md` | Mraky a renderovací průchody | Aktivní |
| `DATA_SOURCES.md`, `PROJECTS.md` | Zdroje geodat, struktura datových projektů | Aktivní |
| `MAP_EDITOR.md`, `STREET_STUDIO.md`, `INTERIOR_STUDIO.md`, `BUILDING_STUDIO.md` | Nástroje stavby světa | Aktivní (GDScript verze) |
| `SCRIPTING.md`, `STUDIO_C_API.md`, `SCENES.md`, `ENGINE_REFERENCE.md` | Studio C, scény `.sscn`, API (generované) | Aktivní |
| `APGE_V_GODOTU.md`, `HOW_TO_RUN.md` | Návod k editoru pro uživatele | Aktivní |
| `PERF_NOTES.md`, `PERF_AUDIT_2026-11-06.md` | Měření a kandidáti optimalizací | Aktivní |
| `ARCHITECTURE.md`, `ENGINE.md` | Architektura GDScript části | Částečně zastaralé |
| `MUD_SYSTEM.md`, `OVERRIDES.md`, `CREDITS.md`, `EXTERIOR_ASSET_COVERAGE.md` | Bláto, ruční úpravy míst, původ assetů | Aktivní |
| `CHANGELOG.md`, `PROGRESS.md` | Historie po krocích | Jen historie; nový stav píše se sem |
| `HANDOFF.md`, `HANDOFF_NEXT.md`, `HANDOFF_CLAUDE.md`, `HANDOFF_CHATGPT.md` | Předchozí předávací dokumenty a původní `AGENTS.md` (v `docs/_archiv/`) | Archivováno, nahrazeno tímto dokumentem |

**Rozhodnutí uživatele 4. 12. 2026 00:55 (noční práce podle `CoPridatDoEnginu.docx`):** pořadí POM → rychlejší načítání → grafické efekty (SSS, decaly jako uzel + bake v Brikk/Klay, soft shadows, lom, kaustiky, Beerův zákon pro mraky / poloprůhledné / mlhu, interior mapping, sondy prostředí, irradiance caching, bake světla) → GI + RT odlesky (RTGI + DDGI) → generátor světa (+ Materials fáze 2: víc vrstev terénu) → voda Fluid Flux. **POM všude** (sekce ve StandardMaterial3D + volba v Materials, Megascans, terénu). **Bake světla:** jedno tlačítko „Bake lighting“ (LightmapGI nastaví a spočítá samo), dynamická světla svítí přes. **Voda:** simulace v okolí kamery (~256 m) + řeky a jezera z generátoru, déšť / vysychání. Po každé funkci vydání na GitHub; po skončení práce vypnout PC.
