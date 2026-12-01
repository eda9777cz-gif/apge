# APGE – Arnie Production Game Engine

> Hlavní dokumentace enginu: co v něm je, jak jednotlivé části fungují, kde jsou a jak se rozšiřují.
> Podrobné reference ke konkrétním třídám a funkcím: **`docs/ENGINE_REFERENCE.md`** (generuje se ze zdrojů),
> API skriptů: **`docs/STUDIO_C_API.md`**. Přegenerování obou: `python tools/docs/gen_engine_docs.py`.
> Stav k 2026-11-17 (ADR-001 až ADR-132).

## Obsah
1. [Co je APGE](#1-co-je-apge)
2. [Rychlý start](#2-rychlý-start)
3. [Mapa repozitáře a vrstvy](#3-mapa-repozitáře-a-vrstvy)
4. [Životní cyklus aplikace a scény](#4-životní-cyklus-aplikace-a-scény)
5. [Datové projekty](#5-datové-projekty)
6. [Jádro: autoloady, události, nastavení, ukládání](#6-jádro-autoloady-události-nastavení-ukládání)
7. [Souřadnice, chunky, regiony, fyzika](#7-souřadnice-chunky-regiony-fyzika)
8. [Geo pipeline – z geodat na data hry](#8-geo-pipeline--z-geodat-na-data-hry)
9. [Svět za běhu](#9-svět-za-běhu)
10. [Uživatelské rozhraní](#10-uživatelské-rozhraní)
11. [Nástroje: hub, editor projektu, editor mapy, studia](#11-nástroje-hub-editor-projektu-editor-mapy-studia)
12. [Skriptování (Studio C a vizuální skripty)](#12-skriptování-studio-c-a-vizuální-skripty)
13. [Jak engine rozšířit – recepty](#13-jak-engine-rozšířit--recepty)
14. [Testy a ověřování](#14-testy-a-ověřování)
15. [Výkon](#15-výkon)
16. [Export a samostatný běh](#16-export-a-samostatný-běh)
17. [Rejstřík dokumentů](#17-rejstřík-dokumentů)

---

## 1. Co je APGE

**APGE (Arnie Production Game Engine)** je engine postavený na Godotu 4.7.2 (GDScript, Forward+, fyzika Jolt).
Cílem je 1:1 rozhraní a chování Godotu rozšířené o nástroje pro obří otevřené světy – ručně stavěné i generované
z reálných dat terénu a katastru (klidně celé státy v měřítku 1:1) – a o AAA technologie inspirované veřejně
dostupnými patenty a přednáškami k enginu RAGE (`docs/RAGE_RESEARCH.md`). Odděluje:

- **Engine** – kód v tomto repozitáři (editor jako Godot, streaming světa, procedurální budovy a interiéry, nástroje,
  skriptování) a základní obsah `data/definitions/`.
- **Projekt (hru)** – datová složka `projects/<id>/`: manifest, data světa, vrstvy úprav, prefaby, skripty.
  Ukázková reálná data jsou v `projects/benesov_z/` (Benešov nad Ploučnicí z dat ČÚZK).

Hlavní myšlenky (z nich vychází všechno ostatní):

| Princip | Co znamená v praxi |
|---|---|
| Svět z dat, ne ručně | Terén, budovy, silnice, voda, stromy a předměty vznikají z geodat ČÚZK (nebo ze šablony) |
| Deterministická procedura | Stejná data + seed = stejný svět. Ukládají se jen rozdíly (delty) |
| Streaming všeho | Svět se skládá po chuncích 256 × 256 m kolem hráče, výpočet ve vláknech |
| Data-driven | Laditelné hodnoty v `Resource` (`.tres`) a JSON katalozích, ne v kódu |
| Kompozice | Chování z komponent a služeb; komunikace přes `EventBus` |
| Vrstvy úprav | Ruční zásahy (editor mapy, studia) jsou delta nad procedurálním světem – geodata se nemění |
| Logika hry v projektu | Pravidla a chování hry ve skriptech Studio C / vizuálních skriptech projektu |
| Vše vypínatelné | Každý systém světa jde vypnout (`WorldConfig`) bez pádu |

Vizuální styl je **PS1** (nízké rozlišení, dithering, přichycení vrcholů, malé textury – ADR-031).
Engine se inspiruje modularitou velkých open-world enginů (oddělené nástroje nad sdílenými daty světa); interní
nástroje konkrétních studií (např. RAGE) neznáme, návrh vychází z obecných principů.

---

## 2. Rychlý start

| Chci | Jak |
|---|---|
| Spustit z Godotu | otevřít `project.godot`, **F5** → hub projektů |
| Spustit projekt | hub → projekt → **▶ Hrát** nebo v editoru **F5** (hlavní scéna), **F6** (aktuální scéna) |
| Upravovat projekt | hub → **✎ Otevřít editor** (záložky Mapa, Interiéry, Scény, Prefaby, Skripty, Vizuální skripty, Projekt) |
| Upravit kód enginu | editor projektu → Skripty → Kód enginu (res://), uložit, ↻ Restartovat (jen vývojová verze) |
| Nový projekt | hub → **Nový projekt** → šablona *Prázdný svět* nebo *Reálné území z geodat* |
| Vygenerovat území z ČÚZK | hub → projekt → Generovat území (spustí `tools/geo_pipeline/run_region.bat --project …`) |
| Spustit exportovanou hru s volbou | `APGE.exe -- --project <cesta> --open play\|editor\|map_editor\|interior_studio\|scripts` |
| Rovnou editor mapy / studio | `-- --map-editor`, `-- --interior-studio` |
| Testy | `godot --headless --path . res://tests/tools/<sada>.tscn` (kap. 16) |

Ladicí klávesy ve hře: **F3** ladicí overlay (výkon, grafika, svět), **F4** volná kamera, **T** návrat na zem,
**F7** ID budovy pod kurzorem, **Esc** pauza. Ovládání hráče: `docs/HOW_TO_RUN.md`.
Spouštěcí přepínače pro testování vzhledu: `--night`, `--snow`, `--snowfall`, `--season-date RRRR-MM-DD`,
`--indoor-ambient`.

---

## 3. Mapa repozitáře a vrstvy

```
core/        jádro: autoloady, projekty, Studio C (překladač), utility – nezávisí na ničem dalším
components/  znovupoužitelné komponenty (výdrž, hluk, kroky, interakce)
world/       svět: streaming, terén, silnice, voda, budovy+interiéry, vegetace, předměty, světlo, zvuk, úpravy
entities/    entity pro testovací scény (kamera, pohyb)
systems/     běhové systémy: scény (SceneBuilder, SceneNodeTypes), skripty, čas a počasí
ui/          načítací okna, HUD skriptů, ladicí overlay, post-process
editor/      hub, editor projektu, editor mapy (+nástroje), Interiérové studio, prefaby, skripty
data/        definitions/ – základní obsah enginu (katalogy, .tres); data her jsou v projects/
projects/    datové projekty (projects/benesov_z)
tools/       offline nástroje: geo pipeline (Python), asset tooling, generátor dokumentace
tests/       testovací scény a sady (tests/tools/*.tscn), syntetické fixtury
docs/        dokumentace (tato příručka, ADR v DECISIONS.md, PROGRESS, CHANGELOG …)
```

Směr závislostí (šipka = „smí používat“):
```
ui ──────┐
editor ──┼──► systems ──► components ──► core
entities ┤        │                       ▲
world ───┴────────┴───────────────────────┘
tools/geo_pipeline ──► projects/<id>/data/processed ──► world (jen čte data)
```
Vrstvy spolu mluví přes `EventBus` (signály) nebo rozhraní; přímé cesty `get_node("../../..")` se nepoužívají.
Každá složka má `README.md`; každý skript začíná doc-komentářem `##` (z nich vzniká `ENGINE_REFERENCE.md`).

### Konvence kódu
- GDScript se **statickým typováním** všude; výsledek kontroly = 0 chyb a 0 warningů (`check_scripts`, LSP).
- Identifikátory anglicky (`snake_case`, třídy `PascalCase`), komentáře, dokumentace a texty pro hráče česky.
- Dočasné věci `# TODO(phase-X):`. Laditelné hodnoty do `Resource` s `class_name` a instancí v `data/definitions/`.
- Výpočet (čistá funkce, data → popis geometrie) ve `WorkerThreadPool`, instanciace uzlů na hlavním vlákně
  s časovým rozpočtem.

---

## 4. Životní cyklus aplikace a scény

```
editor/hub/project_hub.tscn   (run/main_scene)
  │ ProjectManager.activate(projekt)
  ├─► editor/project_editor/project_editor.tscn   (záložky: Mapa · Interiéry · Scény · Prefaby · Skripty C · Vizuální · Projekt)
  │      └─ ▶ Spustit (F5 hlavní scéna, F6 aktuální scéna) ──► samostatný proces
  └─► hlavní scéna projektu (project.json → main_scene) přes LoadingScreen.change_scene
```

**Scéna světa** (`tests/scenes/benesov_preview.tscn`, uzel Svět) se skládá z těchto uzlů:

| Uzel | Třída | Úloha |
|---|---|---|
| WorldEnvironment, Sun | – | prostředí, slunce (řídí `GameDaylight`) |
| ChunkManager | `ChunkManager` | terén po chuncích, LOD, kolize |
| BuildingStreamer | `BuildingStreamer` | budovy, interiéry, vzdálené hmoty |
| RoadStreamer | `RoadStreamer` | silnice, chodníky, železnice, potoky |
| WaterLayer | `WaterLayer` | vodní plochy a řeky |
| VegetationStreamer, GrassStreamer, ShrubStreamer | – | stromy (LOD/impostory), tráva, keře a drobnosti |
| PropStreamer, LandmarkStreamer, OverrideStreamer, YardStreamer | – | předměty z dat, dominanty, ruční úpravy míst, zahrady |
| EditStreamer | `EditStreamer` | objekty z vrstev editoru mapy a prefaby |
| PS1PostProcess, PlayerHud, DebugOverlay | – | vzhled, HUD, ladění |
| Player, FreeCamera | `Player`, `FreeCamera` | hráč a volná kamera |
| GameClock, GameDaylight, WorldEvents | – | čas a kalendář, slunce/počasí, vzdálené události |
| StudioCHost | `StudioCHost` | skripty projektu (Studio C, prefaby) |

**Načítání:** loading screen čeká, až streamery ve skupině `StreamReadiness.GROUP` nahlásí hotové
okolí spawnu (`stream_progress`), mezitím běží stavba s větším rozpočtem (`loading_build_ms_per_frame`).

**Stavy hry** (`GameState.State`): BOOT, MAIN_MENU, LOADING, PLAYING, PAUSED, GAME_OVER, EDITOR. Přechody hlídá
`change_state`; stav určuje pauzu stromu a režim myši.

---

## 5. Datové projekty

Podrobně: `docs/PROJECTS.md` (ADR-118).

```
projects/<id>/
  project.json            manifest: format, id, name, description, template, world{source, area, spawn}
  pipeline/config.yaml    konfigurace geo pipeline (jen šablona geodata)
  data/processed/         výstup pipeline – terén, budovy, silnice, vegetace, předměty, regiony
  data/packs/             balíky regionů a modů (*.zip), připojují se pod res://data/…
  data/edits/<vrstva>/    vrstvy ručních úprav (editor mapy, Interiérové studio)
  data/overrides/         ruční úpravy míst podle fotek (docs/OVERRIDES.md)
  data/definitions/       přepisy základního obsahu enginu (soubor se stejnou cestou má přednost)
  data/raw/, data/cache/  stažená geodata a mezivýsledky (gitignore)
  scenes/**/*.sscn        scény – stromy uzlů (ADR-120, docs/SCENES.md)
  resources/**/*.sres     resources – data typu resource struct (ADR-120)
  prefabs/<id>.json       prefaby (ADR-119)
  scripts/*.c, *.h, *.vsc skripty Studio C, hlavičky s typy resources, vizuální skripty (ADR-119)
  scripts/*.gd            GDScript skripty projektu (globální, uzly scén, typy resources – ADR-121)
```

**Jak engine najde data:** kód používá logické cesty `res://data/…`. `ProjectManager.remap(cesta)` je při čtení
přeloží: soubor v projektu > obsah připojeného balíku / definice enginu na logické cestě > nový soubor v projektu.
Tím se nemusí měnit žádný streamer, když přibude projekt. Přepnutí projektu po načtení dat = restart aplikace.

**Šablony** (`ProjectTemplates`): *flat* – prázdný svět vygenerovaný přímo v Godotu (region, dlaždice terénu r16
s volitelnými kopci, mapa využití území, prázdné vrstvy); *geodata* – konfigurace pipeline pro zvolené území RÚIAN
(okres, kraj, obec, k. ú.) a spuštění `run_region.bat --project`.

**Python nástroje** berou kořen projektu z `tools/zs_project.py` (`--project`, proměnná `ZS_PROJECT`, výchozí
`projects/benesov_z`).

---

## 6. Jádro: autoloady, události, nastavení, ukládání

### Autoloady (`core/autoload/`, v tomto pořadí)
| Autoload | Odpovědnost | Hlavní rozhraní |
|---|---|---|
| `EventBus` | jen signály, žádný stav | signály níže |
| `Settings` | nastavení hráče v `user://settings.cfg`, schéma `DEFAULTS` (sekce video, camera, controls, audio, debug) | `get_value/get_bool/get_float/get_int`, `set_value`, `save_settings`, `apply_video` |
| `WorldConfig` | zapínání systémů světa, streaming, seed, floating origin | `data: WorldConfigData`, `is_enabled/set_enabled(System)`, `chunk_coord_of`, `chunk_origin` |
| `GameState` | stav hry, pauza, myš | `current`, `change_state`, `toggle_pause`, `is_playing` |
| `SaveManager` | ukládání globálního stavu a delt chunků | `new_game`, `set/get_global`, `set/get/clear_chunk_delta`, `save_game`, `load_game` |

Další „globální“ věci jsou statické třídy (`ProjectManager`, `MapEdits`, `PrefabLibrary`, `ItemDatabase` …), ne
autoloady – nový autoload se nepřidává bez ADR.

### Signály EventBus
| Signál | Kdy |
|---|---|
| `game_state_changed(old, new)` | změna `GameState` |
| `new_game_started()` | `SaveManager.new_game` |
| `game_minute_passed / game_hour_passed / game_day_passed(game_seconds)` | `GameClock` (v pořadí minuta → hodina → den) |
| `game_time_advanced(delta_game_seconds)` | každý krok herního času (fronta akcí, potřeby) |
| `time_scale_changed(multiplier)` | zrychlení času |
| `character_damaged(character, amount)` | zranění postavy |
| `setting_changed(section, key, value)` | `Settings.set_value` |
| `world_system_toggled(system, enabled)` | `WorldConfig.set_enabled` |
| `origin_shifted(offset)` | floating origin (rozhraní připravené) |
| `chunk_loaded / chunk_unloaded(coord)` | `ChunkManager` |
| `player_spawned(player)`, `player_died(cause)` | hráč |
| `noise_emitted(position, radius_m, source)` | `NoiseEmitter` – kroky, rány, rozbitá okna, skripty |
| `interaction_prompt_changed(prompt)`, `interaction_performed(actor)`, `interaction_gesture(actor, gesture, pos)` | interakce |
| `game_saving / game_saved / game_loaded(slot)` | `SaveManager` |

### Systémy světa (`WorldConfig.System`)
TERRAIN, ROADS, WATER, BUILDINGS, BUILDING_INTERIORS, VEGETATION, PROPS, ATMOSPHERE, FLOATING_ORIGIN,
WORLD_INTERACTIONS, MAP_EDITS. Výchozí hodnoty a streaming v `data/definitions/world_config.tres`
(`WorldConfigData`): `chunk_size_m` 256, `load_radius_chunks` 3, `collision_radius_chunks` 1,
`max_chunk_build_ms_per_frame` 4, vzdálené budovy do 16 chunků, priorita podle směru pohybu (lookahead 8 s).
Přepnutí za běhu: `WorldConfig.set_enabled` (ladicí overlay, záložka Svět); streamery kontrolují `WorldConfig.is_enabled` a vypnutý systém nestaví.

### Ukládání (ADR-006)
Svět je deterministický, ukládají se jen **rozdíly**:
- **globální stav** (klíč → hodnota): herní hodiny, poloha, proměnné skriptů
  (`studio_c_vars`) …
- **delty chunků** (souřadnice chunku → {klíč → hodnota}): otevření otvorů,
  přesunutý nábytek (`furniture`), stav objektů …

Formát: binární `FileAccess.store_var` bez objektů v `user://saves/<slot>`. Systém, který chce něco uložit, zapíše
deltu do `SaveManager` (nebo reaguje na `game_saving`) a při `game_loaded` / načtení chunku ji přečte.

---

## 7. Souřadnice, chunky, regiony, fyzika

- **1 jednotka = 1 m.** Lokální systém s počátkem na náměstí Míru v Benešově n. Pl. (S-JTSK −740595.598,
  −969896.749): **+X = východ, −Z = zeměpisný sever** (otočeno o konvergenci, ADR-013), **+Y = nahoru**. Pevný
  počátek platí pro všechny regiony i projekty z geodat. Převod: `GeoFrame` (64bit), zrcadlí
  `tools/geo_pipeline/geo/local_frame.py`.
- **Chunk** = 256 × 256 m, souřadnice `Vector2i(floor(x/256), floor(z/256))`. Streaming, data pipeline (`*_{x}_{z}`)
  i delty ukládání jsou po chuncích.
- **Region** = 4096 × 4096 m (16 × 16 chunků) – velká území (okres, kraj) se zpracovávají a načítají po regionech
  (`RegionIndex`, `RegionChunkLoader`, `RegionTerrainProvider`); data regionů mohou být v balících `data/packs/*.zip`.
- **Fyzikální vrstvy** (`PhysicsLayers`): 1 world, 2 player, 3 interactable, 4 props_dynamic.
- **Povrch** pro kroky, zvuk a hluk = metadata kolize `surface` (`SurfaceType`: default, asphalt, grass, wood,
  concrete, gravel, water, metal …).
- **Seed budovy** = `hash(id) ^ world_seed`; seed předmětů/zahrad/rozptylu = hash ID nebo souřadnic chunku.

---

## 8. Geo pipeline – z geodat na data hry

`tools/geo_pipeline/` (Python 3.11+, běží na PC – data jsou velká a služby ČÚZK z cloudu nejdou). Nic nevymýšlí:
když data chybí, skončí výpisem, co a odkud stáhnout. Zdroje: `docs/DATA_SOURCES.md`.

Spuštění jednoho území: `build_world.py --config <projekt>/pipeline/config.yaml`; okres/kraj po regionech:
`run_region.bat --project projects/<id>` (navazuje po přerušení, `--list`, `--only r0_0`, `--area-type`, `--area`).
Kroky (pořadí v `config.yaml → steps`, každý `steps/<krok>.py` s `run(ctx)`):

| Krok | Co udělá |
|---|---|
| `fetch_cuzk` | stáhne vektorová data ČÚZK (RÚIAN, ZABAGED) přes ArcGIS REST |
| `fetch_elevation_raster` | DMR 5G (terén) a DMP 1G (povrch) jako rastry |
| `origin` | počátek lokálního systému z definičního bodu náměstí |
| `terrain` | heightmapa 1 m/px → dlaždice 256 m `.r16` + `tiles.json`, `world_meta.json` |
| `surface` | DMP → mřížka maxim (výšky budov a vegetace) |
| `buildings` | RÚIAN stavební objekty → záznamy budov po chuncích (půdorys, podlaží, střecha z lidaru, byty, využití) |
| `fetch_orthophoto`, `building_appearance` | ortofoto → barva střech, vzhled fasád podle dat |
| `vectors` | ZABAGED → silnice, železnice, mosty, vodní toky a plochy, využití půdy |
| `roads`, `road_surface` | 3D osy silnic na terénu, souvislé plochy vozovky a chodníků |
| `fetch_infra`, `infra` | mosty, mimoúrovňové křižovatky, tunely, stanice (ADR-037) |
| `flatten` | zarovnání terénu pod budovami a podél silnic |
| `trees` | stromy z nDSM (DMP − DMR): lokální maxima výšky vegetace mimo budovy |
| `props` | lampy, auta, lavičky, ploty – deterministicky z kontextu |
| `landuse_map`, `ground_cover`, `ground_details` | mapa využití území 2 m/px, tráva a keře, drobnosti země |
| `fetch_landmarks`, `landmarks` | dominanty a městské vybavení (kříže, pomníky, věže…) |
| `clearance`, `water_fix` | nic nestojí na silnici, hladina a šířka toků podle terénu |
| `sites` | sportoviště, hřiště, areály (ADR-042) |
| `building_spec` | vrstva L0 BuildingSpec v2 (`spec_{x}_{z}.json`, ADR-024) |
| `preview`, `validate` | náhledový PNG mapy, statistiky `report.md` |
| `region_clip` | (režim regionů) ořez výstupů na jádro regionu |

Výstup: `<projekt>/data/processed/` (terrain, buildings, roads, water, vegetation, props, landmarks, regions,
`world_meta.json`). Ruční doladění míst bez zásahu do pipeline: `data/overrides/` (`docs/OVERRIDES.md`) nebo
vrstvy editoru mapy (kap. 13). Testy pipeline: `python -m unittest discover -s tools/geo_pipeline/tests`.

---

## 9. Svět za běhu

### 9.1 Model streamingu (společný pro všechny streamery)
1. Každý snímek se zjistí chunk cíle (hráč / kamera editoru) a seznam chunků v okruhu.
2. Chybějící chunky jdou do fronty řazené podle vzdálenosti a **směru pohybu** (`StreamPriority`).
3. **Job ve `WorkerThreadPool`**: načte data (JSON/bin, lazy po regionech přes `RegionChunkLoader`) a spočítá
   čistá pole meshů / transformace (`MeshArraysBuilder`, `MultiMeshBuffer`). Žádné uzly ve vláknech.
4. **Instanciace na hlavním vlákně** s rozpočtem ms na snímek; MultiMesh pro opakované objekty.
5. Vzdálené chunky se uvolní postupně (`NodeReaper` – nečekané záseky z mazání velkých stromů uzlů).
6. Připravenost pro loading screen: skupina `StreamReadiness.GROUP` a metoda `stream_progress(at, radius)`.

### 9.2 Terén (`world/terrain/`)
`TerrainProvider` (rozhraní, bezpečné ve vláknech) → `R16TerrainProvider` (dlaždice `.r16` + `tiles.json`) /
`RegionTerrainProvider` (regiony). `ChunkManager` staví `TerrainChunk` (mesh s LOD podle vzdálenosti, kolize
`HeightMapShape3D` jen v `collision_radius_chunks`). `TerrainFarField` kreslí vzdálený terén v blocích 8×8 chunků
s hrubým vzorkováním (dohled až 10 km, ADR-109). Materiál: `LanduseMapLoader` (mapa využití území → shader),
`TerrainTextureLoader` (pole textur), `TerrainHoles` (otvory pro sklepy). Úpravy terénu z editoru mapy se přičítají
jako delta výšek po 1 m.

### 9.3 Silnice a železnice (`world/roads/`)
`RoadStreamer` načte `roads.json` (po regionech) a `RoadMeshBuilder` ve vláknu postaví pruhy vozovky, chodníky,
obrubníky, mosty, koleje s pražci a potoky; kolize po površích. Plochy vozovky z kroku `road_surface`, značení
a městský mobiliář okolo ulic z `SceneryScatter`.

### 9.4 Voda (`world/water/`)
`WaterLayer` – vodní plochy z `water_areas.json`: hladina těsně pod břehy, jemná síť u břehu, směr proudu z os
toků (`WaterFlowField`), brodění. Shader: hloubka dna, pěna, proudění, vítr. Plavání a fyzikální proud zatím nejsou.

### 9.5 Budovy a interiéry (`world/buildings/`, `docs/BUILDING_STUDIO.md`)
Řetězec pro jednu budovu (čistá funkce ve vlákně, seed = hash ID):
```
BuildingData / BuildingSpec v2 (L0 pipeline ⊕ L1 analýza ⊕ L2 ruční; SpecLoader)
  → BuildingKinds (zpřesnění archetypu podle využití) → BuildingArchetype (.tres: podlaží, otvory, materiály)
  → FacadeStyle (sloh, barvy, rok) → FacadeLayout (podlaží × osy oken) → BuildingGenerator (zdi, okna, dveře,
    sokl, střecha – RoofParts, WindowModels) → BuildingGeometry (meshe po materiálech, kolize, dveře)
  → interiér: Typology (druh domu) → InteriorPlanner (jádro se schodištěm, byty, místnosti, dveře)
    → InteriorSections (sekce dlouhých domů) → InteriorRooms (provozovny z OSM, policie…)
    → FurniturePlanner (pravidla místností z FurnitureLibrary, WalkCheck průchodnosti)
    → InteriorSurfaces (podlahy, stěny) → InteriorBuilder (stropy, schodiště, příčky)
  → Building (uzel: mesh, kolize, Door, WorldWindow, InteriorLight, LightSwitch, kontejnery)
```
`BuildingStreamer` staví chunk nejdřív jako **obaly** domů, plný interiér dopočítá až pro domy blízko hráče
(ADR-089); vzdálené domy jsou jeden MultiMesh kvádrů na chunk. Pravidla interiérů (místnosti, nábytek, témata,
příběhy, typologie) jsou v `data/definitions/furniture/` a `buildings/typologies/` a upravují se v **Interiérovém
studiu** (přepisy ve vrstvě úprav). Světla: `InteriorLight` (stropní, lampy, vypínače), `InteriorAmbient`
(denní světlo uvnitř), `NightLights` (noc × stav elektřiny – výpadky).

### 9.6 Vegetace (`world/vegetation/`)
`VegetationStreamer` – stromy z `trees.bin` (nDSM): zblízka modely (`NatureLibrary`, `FoliageLibrary`), dál
MultiMesh korun a 2D impostory (`TreeLodConfig`), kolize kmenů jen blízko. `GrassStreamer` – trsy trávy podle
masky, `ShrubStreamer` – keře a drobnosti (kameny, pařezy, houby). Roční období a sníh: `SeasonController`
(zbarvení, opad, sníh podle data), `SnowFall`.

### 9.7 Předměty a místa (`world/props/`)
| Streamer | Data | Obsah |
|---|---|---|
| `PropStreamer` | `props/props.json`, `site_props.json` | lampy (v noci svítí – `StreetLights`), auta, lavičky, ploty, vybavení areálů a hřišť |
| `LandmarkStreamer` | `landmarks/landmarks.json` | sloupy, kříže, pomníky, věže s hodinami (`ClockFace`), kašny |
| `OverrideStreamer` | `data/overrides/*.json` (`SiteOverrides`) | ruční úpravy míst podle fotek: zdi, ploty, značky… |
| `YardStreamer` | budovy chunku (`YardPlanner`) | zahrady rodinných domů: kůlny, záhony, skleníky, sudy |
| `SceneryStreamer` | linie silnic a toků (`SceneryScatter`) | obsah ulic, cest a břehů (ADR-111) |
| `EditStreamer` | vrstvy editoru mapy (`MapEdits`) | ručně položené modely a prefaby |

Interaktivní prvky: `Door` (zavřeno / otevřeno / zamčeno, barikády `BarricadeSlot`), `WorldWindow` (zavřeno,
otevřeno, rozbité, zabedněné), `DrivableCar` (řiditelné auto, `VehicleAudio`).

### 9.8 Atmosféra a vzhled
- **Čas a slunce:** `GameClock` → `GameDaylight` (`SolarPosition` NOAA, `LunarPosition`, obloha, mlha, mraky),
  počasí `WeatherModel` (deterministické fronty, déšť, vítr, mokrý povrch a kaluže).
- **Zvuk:** `AmbientSoundscape` (vítr, ptáci, hmyz, déšť podle času a počasí), kroky `FootstepComponent`
  (vzorky `FootstepSamples`, jinak `ProceduralAudio`), `WorldEvents` (vzdálená střelba, vrtulník).
- **PS1:** `PS1PostProcess` (nízké rozlišení, 15bit barvy, dithering) + shader `ps1_surface` s přichycením vrcholů
  (`PS1Materials` – sdílené materiály). Vše řídí `Settings` sekce video.
- **Dohled:** `ViewDistance` = min(nastavení hráče 1–10 km, dohlednost podle počasí) – řídí vzdálený terén,
  hmoty budov a opar.

---


## 10. Uživatelské rozhraní

- `ui/hud/PlayerHud` – zaměřovač, výzva, výdrž; `StudioCHud` – texty, úkoly a okna ze skriptů.
- `ui/debug/` – `DebugOverlay` (F3: výkon, grafika, debug, svět), `FreeCamera` (F4).
- `ui/devtools/` – vývojářské záložky (generování světa; další jsou zatím zástupné).
- Všechny texty pro hráče procházejí `tr()`; UI se staví v kódu (žádné ručně laděné scény).

---

## 11. Nástroje: hub, editor projektu, editor mapy, studia

Nástroje jsou součástí aplikace – běží v Godotu i v exportované hře.

| Nástroj | Kde | Dokumentace |
|---|---|---|
| **Hub projektů** | `editor/hub/` – první obrazovka: projekty, nový projekt, Hrát, Otevřít editor, Generovat území | `docs/PROJECTS.md` |
| **Editor projektu** | `editor/project_editor/` – rozložení jako v Godotu: 3D/Skript/Vizuální skript, doky Scéna, Soubory, Inspektor, Uzel, Výstup; uzel Svět = editor mapy (ADR-123) | `docs/SCRIPTING.md` |
| **Editor mapy** | `editor/map_editor.gd` + `editor/core`, `editor/tools`, `editor/ui` | `docs/MAP_EDITOR.md` |
| **Interiérové studio** | `editor/interior_studio/` (Projekt → Interiérové studio, v editoru mapy F7 nad budovou) | `docs/INTERIOR_STUDIO.md` |
| **Scény a resources** | `editor/scenes/` (obrazovka 3D) – strom uzlů, 3D náhled, inspektor, dok Uzel (signály, skupiny), resources | `docs/SCENES.md` |
| **Prefaby** | `editor/prefabs/` | `docs/SCRIPTING.md#prefaby` |
| **Skripty (C, GDScript, kód enginu), Vizuální skripty** | `editor/scripting/` | `docs/SCRIPTING.md` |
| Street / Building studio (offline) | `tools/street_studio`, `tools/building_studio` | `docs/STREET_STUDIO.md`, `docs/BUILDING_STUDIO.md` |

### Editor mapy v kostce
Stejný procedurální svět jako ve hře + kamera editoru. Sdílený stav a jediná cesta ke změně dat je
`MapEditorContext` (výběr, přichytávání, historie `MapEditorUndo`, `commit_*`). Nástroje jsou moduly
(`MapEditorTool`, seznam v `data/definitions/map_editor/tools.json`): Výběr/gizmo, Pokládání, Štětec objektů,
Ploty, Odebrání procedurálních objektů, Terén, Malování povrchu, Silnice a mosty, Voda, Budovy (posun/otočení),
Loot budov. Modely: `MapAssetCatalog` (venkovní modely, nábytek, všechny modely projektu, vlastní GLB, prefaby),
`MapAssetLibrary` (pečení modelu a kolize), import vlastního modelu `MapModelDialog`.

### Scény a resources (ADR-120)
Scéna (`scenes/*.sscn`) je strom uzlů jako v Godotu: Node3D, Model, Shape, Light, Sound, Label3D, Collision,
Interactable, Trigger, Marker a Instance (vložená scéna). Uzel může mít skript Studio C nebo vizuální
skript s `self` a exportovanými proměnnými nastavitelnými v inspektoru. Resource (`resources/*.sres`) jsou data
typu `resource struct` z C (vestavěný Material). Scény se pokládají v editoru mapy (kategorie Scény) nebo
vytvářejí skriptem; ve hře je staví `StudioCHost` → `StudioSceneRuntime`. Podrobně `docs/SCENES.md`.

### Strom scény a předání (ADR-126)
Kontextové menu stromu, dialog Vytvořit nový uzel (Ctrl+A), schránka uzlů, větev → scéna (`SceneTreeTools`).
Plán dalších nástrojů Godotu a návod pro dalšího asistenta: `docs/HANDOFF.md`.

### 2D, UI a načítací okna (ADR-124, ADR-125)
Obrazovka 2D editoru projektu: UI uzly (Control a spol., kotvy jako v Godotu), 2D uzly (Sprite2D, tvary, kolize,
oblasti, Postava 2D, kamera, světlo, zvuk), Dlaždicová mapa s paletou, plán světa pro scény se Světem a Minimapa.
Stavba `SceneBuilder2D` (holder = třída Godotu), pohled `SceneViewport2D`, ve hře vrstva `StudioCHost.ui_root()`
a API `ui_show`. Výměny scén ukazují `LoadingScreen` (`ui/loading/`). Podrobně `docs/SCENES.md`.

### Signály, skupiny, vstupy, autoloady (ADR-122)
Signály uzlů (C `signal`, GDScript, vestavěné used/body_entered/finished) a propojení uložená ve scéně, skupiny
Godotu, mapa vstupů z manifestu (`ProjectConfig`) a autoloady s pořadím. Podrobně `docs/SCRIPTING.md`.

### Vrstvy úprav a mody (ADR-116)
`data/edits/<vrstva>/` – objekty, odebrání, loot, terén (`terrain/*.bin`), povrch, silnice, voda, budovy,
`interior.json` (Interiérové studio), vlastní modely. `MapEdits` skládá všechny vrstvy (projekt + balíky modů)
a odpovídá streamerům (`is_removed`, `is_building_removed` – bezpečné z vláken). Vrstvu lze exportovat jako mod
(balík `*.zip` do `data/packs/`). Vrstvy z balíků jsou jen pro čtení.

---

## 12. Skriptování (Studio C, GDScript, vizuální skripty)

Celý výklad: **`docs/SCRIPTING.md`**, API: **`docs/STUDIO_C_API.md`**. Tři jazyky se stejnými událostmi a API:
Studio C (sandbox), **GDScript** (plný Godot, třída `Studio` = studio.h, skript uzlu = skutečný skript uzlu Godotu,
`@export`, typy resources `extends StudioResource` – ADR-121) a vizuální skripty. Ve zkratce:

- **Studio C** = podmnožina C99 (int/float/bool/char/řetězce, `Vec3`, `Entity`, struct, enum, typedef, pole,
  switch, `#define`) s API `studio.h` (~75 funkcí: čas, hráč, svět, prefaby, UI, časovače, proměnné).
- Skript reaguje na **události** (`on_start`, `on_hour`, `on_noise`, `on_chunk_loaded`, `on_interact`…).
- **Vizuální skripty** (`.vsc`) se překládají do Studio C – stejné API, stejné chování.
- Překlad: lexer → parser (AST) → typová kontrola → GDScript (`extends StudioCRuntime`) → `GDScript.new()`.
  Sandbox (jen API), rozpočet kroků 2 M na událost, hloubka 200, kontrola mezí a dělení nulou; chyba skriptu
  nikdy neshodí hru.
- **Scény a skripty uzlů** (ADR-120): skript připojený k uzlu scény dostane `Node self`, události `on_ready`,
  `on_process`, `on_used`, `on_trigger_enter/exit`, `on_message`, `on_exit` a `export` proměnné; typy resources
  `resource struct` s `load_resource` (`docs/SCENES.md`).
- **Prefaby** (`prefabs/<id>.json`) = model + kolize + světlo + interakce + skript + vlastnosti; pokládají se
  v editoru mapy, ve hře je staví `StudioCHost`.
- Rozšíření API = deklarace v `studio_api_header.gd` + metoda `c_<jméno>` (kap. 15).

---

## 13. Jak engine rozšířit – recepty

**Nový systém světa (streamer)**
1. `world/<oblast>/<x>_streamer.gd` (Node3D): v `_process` zjisti chunky kolem cíle, výpočet ve
   `WorkerThreadPool` (čistá data), instanciace s rozpočtem `WorldConfig.data.max_chunk_build_ms_per_frame`,
   uvolnění přes `NodeReaper`.
2. Data čti přes logické cesty `res://data/processed/…` (remap projektu proběhne sám), velké soubory po regionech
   (`RegionChunkLoader`).
3. Přidej hodnotu do `WorldConfig.System` + přepínač ve `WorldConfigData`; reaguj na `world_system_toggled`.
4. Přidej do skupiny `StreamReadiness.GROUP` a implementuj `stream_progress`, má-li čekat loading screen.
5. Uzel do `benesov_preview.tscn`, test do `tests/tools/`, ADR + dokumentace.

**Nový nástroj editoru mapy:** třída odvozená od `MapEditorTool` v `editor/tools/`, řádek v
`data/definitions/map_editor/tools.json`; data měň jen přes `MapEditorContext.commit_*` (zpět/znovu zdarma).

**Nová funkce nebo událost skriptů:** `docs/SCRIPTING.md#rozšíření-api`; pak `python tools/scripting/gen_studio_gd.py`
(třída `Studio` pro GDScript) a `python tools/docs/gen_engine_docs.py`.

**Nový typ uzlu scény:** záznam v `SceneNodeTypes.TYPES` (+ `ORDER`) s vlastnostmi; stavba v
`SceneBuilder.build_parts`, změna za běhu v `SceneBuilder.apply_prop`, pomocný tvar v `_build_gizmo`. Inspektor,
nabídka uzlů i `node_set_*` ho převezmou samy.

**Nový vestavěný typ resource:** `resource struct` v `StudioResourceTypes.BUILTIN` (+ výchozí hodnoty
`BUILTIN_DEFAULTS`); vlastní typy projektu se definují v C ve skriptech projektu, kód enginu se nemění.

**Nový krok pipeline:** `tools/geo_pipeline/steps/<krok>.py` s `run(ctx)` (vstup `ctx.raw`, výstup
`ctx.processed`), zařadit do `steps` v `config.yaml`, unit test v `tools/geo_pipeline/tests`.

**Nová šablona projektu:** funkce v `ProjectTemplates` + volba v `NewProjectDialog`.

**Nové nastavení hráče:** klíč s výchozí hodnotou v `Settings.DEFAULTS` (typ výchozí hodnoty určuje povolený typ),
reakce na `EventBus.setting_changed`, ovládací prvek v menu.

**Nová laditelná hodnota:** export ve třídě `Resource` vedle kódu, hodnota v `.tres` v `data/definitions/`.

---

## 14. Testy a ověřování

Sady (headless): `godot --headless --path . res://tests/tools/<sada>.tscn` – výsledek „N kontrol, 0 selhání“.

| Sada | Co hlídá |
|---|---|
| `check_scripts` | všechny skripty se přeloží (0 chyb) |
| `world_features_tests` | budovy, interiéry, dveře, okna, světla, svět (~350) |
| `streaming_tests`, `water_tests`, `scenery_tests`, `tree_lod_tests`, `weather_tests` | streaming a svět |
| `map_editor_tests`, `interior_studio_tests`, `project_tests` | nástroje, projekty |
| `studio_c_tests` | jazyk Studio C, API, bezpečnost, vizuální → C, Node/export/resource struct |
| `scene_tests` | scény: stavba, instance, smyčky, skripty uzlů, exporty, vlastnosti, on_exit, editor mapy |
| `gdscript_tests` | GDScript: třída Studio, chyby s řádky, globální skripty, skripty uzlů, @export, resources z GD i v C |
| `combat_tests`, `game_clock_tests`, `interior_tests`, `spec_tests`, `roof_tests`… | jednotlivé systémy |

Vizuální kontrola (snímky do složky): `xvfb-run -s "-screen 0 1920x1080x24" godot --path . --rendering-driver
opengl3 res://tests/tools/<x>_preview.tscn -- --out /tmp/snimky` (editor mapy, studio, editor projektu, scenery…).
Pipeline: `python -m unittest discover -s tools/geo_pipeline/tests`. Syntetická data jen v `tests/fixtures/`
s `synthetic: true`.

---

## 15. Výkon

Plán rozvoje streamingu, simulace světa a produkčních nástrojů je v [rešerši RAGE](RAGE_RESEARCH.md).
Stávající benchmark spustíš příkazem `godot --headless --path . res://tests/tools/building_stream_benchmark.tscn`.
Vyžaduje skutečný centrální chunk. `first_ready_ms` měří čas do převzetí první dávky hlavním vláknem,
`all_ready_ms` čas do převzetí všech výsledků workeru. Výsledek se vzorkuje po snímcích a zahrnuje jen přípravu geometrie.

Průjezd z náměstí přes východní hranici chunku spustíš příkazem
`godot --path . res://tests/tools/perf_probe.tscn -- --at 0,0 --route-to 300,0`.
Po úvodním čekání (`--wait`, výchozí limit 60 s) sonda posouvá cíl běžného streamingu
po přímce rychlostí 20 m/s a zapisuje změny chunku, p95, p99 a maximum času snímků
i špičky front terénu a budov. `--headless` měří průběh bez grafického vykreslování.

Pro porovnání mlhy spusť sondu ve Forward+ s `--weather --at 240,0 --route-to 270,0`
a zopakuj ji s `--no-volumetric-fog`. Oba běhy používají běžné `GameDaylight` a stejný
výchozí herní čas. Řádek `PROBE_WEATHER` potvrzuje renderer, zapnutí vrstvy a stav počasí.

- Rozpočty na snímek: stavba chunků 4 ms (při načítání 28 ms), fyzika budov 1,5 ms. Měření: F3 overlay, `FrameSpikeLogger` (který uzel zásek způsobil), `tests/tools/perf_probe.tscn`.
- MultiMesh pro opakované objekty, sdílené materiály (`PS1Materials`), líné interiéry, kolize jen blízko hráče,
  vzdálené domy bez fyziky a stínů, impostory stromů.
- Kandidáti na přepis do nativního kódu: `docs/PERF_NOTES.md` (C#/GDExtension jen se svolením uživatele).
  Audit: `docs/PERF_AUDIT_2026-11-06.md`.

---

## 16. Export a samostatný běh

Při práci v APGE spouští F5 hlavní scénu projektu v samostatném okně. F6 spustí otevřenou scénu
a F8 běh zastaví. Editor během hry zůstává otevřený.

Pro vývoj ve Windows spusť `APGE.exe` v kořeni pracovní složky nebo zástupce `APGE - vyvoj.lnk`.
Tento spouštěč používá Godot 4.7.2 přímo nad pracovními soubory. Po změně kódu stačí restartovat APGE.
Po přidání assetů, které potřebují import, obnov cache v Godotu nebo příkazem
`APGE.exe --headless --path . --import`. Projekt lze nadále otevřít i přímo v editoru Godotu.

Windows x64 používá profil `Windows Desktop`. S exportní šablonou Godotu 4.7.2 sestavíš
`godot --headless --path . --export-release "Windows Desktop" C:/cesta/APGE.exe`.
Výstupní složka musí existovat. Při přenosu ponech `APGE.exe` a `APGE.pck` ve stejné složce.
Se stejnou verzí Godotu lze přenositelnou verzi aktualizovat příkazem
`godot --headless --path . --export-pack "Windows Desktop" C:/cesta/APGE.pck`.

Engine se exportuje jako samostatná aplikace (Godot export templates); editor Godotu k běhu není potřeba. Hub,
editor projektu, editor mapy, studia i překladač Studio C jsou součástí exportu (skripty se překládají za běhu,
nástroje zapisují do složky projektu na disku). Projekty mimo exportovaný balík se otevírají z hubu (výchozí složka
`Dokumenty/APGE Projects` nebo libovolná cesta). Pro ruční úpravy dat se doporučuje projekt mimo `res://` (balík je
po exportu jen pro čtení).

Omezení dnes: uložené hry a konfigurace `.tres` načítané scénami nejsou po projektech; geo pipeline běží v Pythonu
mimo engine; samotný běh je stále postavený na Godotu (runtime Godotu je součástí exportu – engine „bez Godotu“
znamená bez editoru Godotu, ne bez jeho runtime).

---

## 17. Rejstřík dokumentů

| Dokument | Obsah |
|---|---|
| `docs/ENGINE.md` | tato příručka |
| `docs/ENGINE_REFERENCE.md` | reference všech skriptů (generovaná) |
| `docs/SCRIPTING.md`, `docs/STUDIO_C_API.md` | skriptování, API (generované) |
| `docs/SCENES.md` | scény a resources |
| `docs/ARCHITECTURE.md` | architektura v detailu (diagramy podsystémů) |
| `docs/DECISIONS.md` | rozhodnutí ADR-001 … ADR-119 (proč je to tak) |
| `docs/PROGRESS.md`, `docs/CHANGELOG.md` | stav a změny |
| `docs/PROJECTS.md` | datové projekty a hub |
| `docs/MAP_EDITOR.md`, `docs/INTERIOR_STUDIO.md` | editor mapy, Interiérové studio |
| `docs/BUILDING_STUDIO.md`, `docs/STREET_STUDIO.md` | budovy (BuildingSpec), ulice |
| `docs/RAGE_RESEARCH.md`, `docs/HANDOFF.md` | plán AAA technologií, předávací dokumentace |
| `docs/OVERRIDES.md`, `docs/DATA_SOURCES.md` | ruční úpravy míst, zdroje dat |
| `docs/HOW_TO_RUN.md` | spuštění a ovládání |
| `docs/CREDITS.md` | původ assetů |
| `docs/PERF_NOTES.md`, `docs/PERF_AUDIT_2026-11-06.md` | výkon |
| `AGENTS.md` | pravidla pro práci na projektu (i pro AI) |
