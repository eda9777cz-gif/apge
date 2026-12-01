# Architektura

Nativní projekt Godotu se z hubu spouští v původním kořeni přes nativní editor. Datové projekty APGE mají vlastní dokumenty a soubory. Import externího balíku do datového projektu zachová relativní strukturu, `.uid` a `.import` uvnitř složky. Překlad cizích absolutních cest `res://` a registraci vlastních importérů řeší nativní Godot.

> Živý dokument. Aktualizuje se při každé změně systému, autoloadu nebo rozhraní.

## Atmosféra, optika a dlouhý dohled (ADR-092/093)

GameDaylight vlastní prostorovou texturu mraků a širokou masku front. Obloha i CameraOptics používají cloud_density.gdshaderinc, stejný seed, čas a posun. Stín je dvouvzorková projekce ze screen depth: nerozlišuje přímé světlo od emisí. Paprsky/odlesky jsou screen-space s maskou jasu a hloubky, bez rozptylu mimo obraz. Blur je omezený na otáčení kamery. CharacterVision používá nativní adaptaci CameraAttributesPractical podle luminance rendereru. FreeCamera má vlastní instanci stejné komponenty/configu/modifikátorů; efekt zmrazeného hráče se při přepnutí skryje.

Optika běží před průhlednými povrchy a HUD. Dálkový opar splývá s oblohou od 1,4 do 3,8 km a u okraje obálky dostupných terénních dlaždic. Vnitřní chybějící dlaždice tím nejsou doplněny. Měsíc/hvězdy používají NASA mapy; fáze je výpočtem osvětlení koule, hvězdy respektují zeměpisnou šířku a místní hvězdný čas. Precese a librace nejsou simulované.

TerrainConfig má render_radius_chunks=16 a LOD až 32 m; kolize a detailní svět zůstávají v původním okruhu. BuildingStreamer.DistantJob vytváří jediný MultiMesh neotexturovaných kvádrů na chunk, bez fyziky a stínů. Používá obálku skutečného půdorysu a známou výšku. Stabilní ID dovoluje skrýt jednotlivou instanci ihned při načtení jejího domu; nečeká na sousední domy. Při unloadu se obnoví původní transformace. Shader nočních oken jen emituje barvu části fasád podle InteriorLight.power_on; nepřidává OmniLight3D.

## Voda a povrch po dešti

WaterFlowField indexuje původní osy ZABAGED (vectors/lines.json), včetně řek odstraněných z renderovaných pásů uvnitř vodních polygonů. Výšky konců z reálného terénu orientují vizuální proud; nejde o měřenou rychlost ani hydraulický model. RG barvy vrcholů kóduje směr, B tok/stojatá voda. Index a přiřazení běží ve workeru WaterLayer. Pásy RoadMeshBuilder používají stejný formát. Vodní shader odvozuje odstín z viditelné hloubky dna, pěnu z kontaktu, normály z proudění a větru; brodění/kolize se nemění. Batymetrie, plavání a fyzikální proud zůstávají nedokončené.

WeatherModel.surface_wetness_at integruje předchozí déšť s vysycháním; bez nových save dat dává stejný výsledek po loadu. GameDaylight publikuje ground_wetness jednou za herní minutu. Terrain a vybrané materiály silnic přidávají tmavé lesklé kaluže na plochých částech pomocí rain_puddles.gdshaderinc, bez dalších objektů. Tvar prohlubní je vizuální šum; odtok a krytí mostem se nepočítají.

## GDScript skripty projektu (ADR-121)
```
<projekt>/scripts/*.gd ─ StudioGdLoader (ResourceLoader z disku, Capture = Logger → chyby se souborem a řádkem)
  globální: StudioCHost._load_gd → uzel pod hostitelem / objekt; dispatch volá metody on_* se stejnými argumenty jako C
  uzel scény: StudioSceneRuntime._attach_gd → holder.set_script + @export (convert_export) před vstupem do stromu
  typ resource: extends StudioResource → StudioResourceTypes._collect_gd (pole + prelude pro C) · StudioResources.instantiate
API: Studio (static, generuje tools/scripting/gen_studio_gd.py ze studio.h) → Studio.api = StudioCGameApi / StudioCApiBase
editor: ScriptWorkspace – .gd (build_gd zvýraznění, check_source, doplňování), Kód enginu res:// (jen vývojová verze)
```

## Scény a resources (ADR-120, docs/SCENES.md)

Odkazy nativních vlastností se ukládají jako `NodePath` v řetězci nebo cesta ke zdroji relativní k projektu.
Inspektor nativního zdroje otevírá pracovní kopii oddělenou od cache scény a po úspěšném uložení cache obnoví.

Typy `Godot/<třída>` (ADR-131) se získávají z ClassDB a SceneBuilder pro ně vytváří skutečný uzel.
Původní typy APGE zachovávají své definice, skripty a způsob stavby. Nativní katalog signálů vychází z třídy
holderu, vlastní signály skriptů zůstávají součástí doku Signály.

Pohledy 2D a 3D posílají výběr do `SceneWorkspace`. Gizmo náhledu mění dočasné uzly a
pracuje s nejvyššími vybranými větvemi. Po dokončení gesta `SceneWorkspace` zapíše lokální
transformace do dokumentu v jediném kroku historie. Vlastní výběr uvnitř instance patří uzlu instance.

Dok Soubory vkládá instance scén do stromu a přesouvá soubory přes `SceneLibrary.move_scene` (ADR-130).
Změna cesty aktualizuje instance, manifest a otevřené karty. Vícenásobný přesun uzlů v jedné scéně
používá mapování cest `SceneTreeTools` a jednu položku historie.
```
<projekt>/scenes/*.sscn ─ SceneLibrary ─► SceneBuilder (GAME | EDITOR | VISUAL) ─► holder Node3D + části „_…“ + děti
SceneNodeTypes (typy uzlů a vlastnosti) ─► inspektor, stavba, node_set_*
hra: StudioCHost.scenes = StudioSceneRuntime → uzly = entity Node, instance skriptů na uzlech, exporty, on_ready…
editor: SceneWorkspace (soubory, strom, historie) · SceneViewport (náhled, výběr, tažení) · SceneInspector
<projekt>/resources/*.sres ─ StudioResources ◄ StudioResourceTypes (resource struct ze scripts/**/*.c|h + Material)
   └► StudioCCompiler.prelude → `X r = load_resource(…)` (S_X.from_dict) · res_* · export resource
mapa: MapAssetCatalog „Scény“ (scene:<cesta>) · MapAssetLibrary VISUAL · EditStreamer ve hře přeskočí → StudioCHost
```

## Skriptování a editor projektu (ADR-119, docs/SCRIPTING.md)
```
editor/project_editor (ProjectEditor, skořápka jako Godot – ADR-123)
   ├ doky: Scéna/Soubory/Inspektor ← SceneWorkspace(docked) · Uzel ← NodeDock (signály, skupiny) · Výstup = log_lines
   ├ obrazovky: 3D = náhled scény | MapEditor (scéna má uzel World; build_for_world) · Skript · Vizuální skript
   ├ dočasné: InteriorStudio, PrefabWorkspace · ProjectSettingsDialog (Obecné, Mapa vstupů, Autoloady → ProjectConfig)
   └ ▶ Spustit → main_menu (RETURN_META)
signály (ADR-122): C signal/node_emit · GD signal → StudioSceneRuntime (_connections, _relay) → method / on_signal
2D/UI (ADR-124): SceneNodeTypes.space/class → SceneBuilder2D (holder = Button/Sprite2D/TileMapLayer…) · editor
   SceneViewport2D (+ WorldPlan2D u scény se Světem, paleta dlaždic) · hra: StudioCHost.ui_root() ← ui_show / autoload
načítání (ADR-125): LoadingScreen (CanvasLayer pod kořenem) ← hub, editor projektu (mapa: StreamReadiness), menu
<projekt>/scripts/*.c ─┐                   ┌ StudioCApiBase (mimo hru) / StudioCGameApi (hra)
<projekt>/scripts/*.vsc ─ VisualScriptCompiler ─► C
   StudioCLexer → StudioCParser → StudioCCompiler → GDScript (extends StudioCRuntime) → StudioCScript.call_hook
API = studio.h (StudioCApiHeader.SOURCE) → StudioCApi (registr) → editor, paleta uzlů, tools/docs/gen_engine_docs.py
StudioCHost: EventBus/GameClock → háčky · entity (prefaby PrefabInstance) · časovače
<projekt>/prefabs/<id>.json (PrefabLibrary) → MapAssetCatalog "prefab:<id>" → EditStreamer (prefabs_live) / StudioCHost
```
Dokumentace enginu: `docs/ENGINE.md` (příručka), `docs/ENGINE_REFERENCE.md` + `docs/STUDIO_C_API.md` (generované).

## Engine, datové projekty a hub (ADR-118)

ADR-129 přidává výchozí prázdný projekt s jediným `project.json`. Editor nabízí vytvoření kořene
scény, F5 vybere hlavní scénu a `project_play.tscn` ji spustí pomocí stávajícího hostitele skriptů.
Hub a editor sdílejí malé načítací okno pod kořenem stromu.
```
editor/hub/project_hub.tscn (run/main_scene) ─► ProjectManager.activate(projekt) ─► hra | editor mapy | studio
GameProject   projects/<id>/project.json + data/{processed,packs,edits,overrides,definitions,raw,cache}
ProjectManager.remap("res://data/…") → soubor projektu > obsah balíku / definice enginu > nový soubor v projektu
ProjectTemplates  flat (region, r16 dlaždice, landuse) | geodata (pipeline/config.yaml → run_region.bat --project)
tools/zs_project.py  kořen projektu pro Python nástroje (--project / ZS_PROJECT / projects/benesov_z)
```

## Editor mapy (ADR-116)
```
editor/map_editor.tscn (MapEditor) ─► World = benesov_preview.tscn (všechny streamery, cíl = MapEditorCamera)
  ├ MapEditorContext  stav, výběr, přichytávání, MapEditorUndo, commit_objects/removals/loot/model
  ├ MapEditorTool*    moduly z data/definitions/map_editor/tools.json (select, place, paint, fence, erase, loot)
  ├ MapEditorOverlay / MapEditorGhosts / MapThumbnailRenderer / MapAssetCatalog
  └ MapEditorUI       téma, menu, prohlížeč, inspektor, dialog modelu
world/edits: MapEdits (vrstvy, dotazy z vláken pod zámkem) ◄ MapEditLayer (data/edits/<vrstva>/…)
editor/interior_studio (ADR-117, F7 / hlavní menu): InteriorStudioRules (přepisy → FurnitureLibrary/Typology.apply_overrides,
  interior.json vrstvy) · InteriorStudioSession (vzorky → BuildingGenerator ve vláknech → InteriorReachability)
  · InteriorPlanView (2D) · InteriorPreview3D (řez, průchodnost, Projít) · InteriorRulesPanel
             EditStreamer (objekty po chuncích) · MapAssetLibrary (upečení modelu, kolize, GLTF za běhu)
Háčky: SiteOverrides.is_suppressed → MapEdits.is_removed (PropStreamer), VegetationStreamer (stromy),
BuildingStreamer._load_spec/_load_legacy (budovy), ContainerComponent → LootGenerator.generate_edited.
```
Editor mění data jen přes kontext; streamery mají `rebuild_chunk`. Vrstvy z balíků modů jsou jen pro čtení.
Zápis jde přes skutečnou cestu na disku (res:// je po připojení balíků jen pro čtení).

## Principy
- **Kompozice místo dědičnosti** – chování z komponent (`components/`).
- **Data-driven** – laditelné hodnoty v `Resource` (.tres) v `data/definitions/`.
- **Volné vazby** – komunikace přes `EventBus` (signály) nebo rozhraní; žádné `get_node("../../..")`.
- **Deterministická procedura** – generátor = `seed` + vstupní data → vždy stejný výstup; seed budovy = hash jejího ID.
- **Výpočet oddělený od instanciace** – výpočet běží ve `WorkerThreadPool`, instanciace na hlavním vlákně.
- **Streaming od začátku** – svět po chuncích 256 × 256 m kolem hráče.
- **Vypínatelné systémy** – každý systém světa lze vypnout ve `WorldConfig` bez pádu.

## Souřadnice a měřítko
1 jednotka = 1 m. Lokální systém s počátkem (0,0,0) na náměstí: +X = východ, −Z = sever, +Y = nahoru. Transformace z S-JTSK (EPSG:5514) / WGS84 bude v `data/processed/world_meta.json` (fáze 2). Rozhraní pro floating origin (posun světa > 2 km) je připravené v `WorldConfig` a `EventBus.origin_shifted`.

## Struktura
```
core/        autoloady, sdílené Resource třídy, utility (nezávisí na ničem dalším)
components/  znovupoužitelné komponenty
entities/    testovací entity (kamera, pohyb)
world/       streaming, terrain, roads, water, buildings, vegetation, props
systems/     běhové systémy (scény, skripty, čas)
ui/          HUD, menu, debug overlay
data/        definitions – základní obsah enginu (data hry jsou v projects/<id>/data, ADR-118)
editor/      hub, editor projektu, editor mapy, Interiérové studio, prefaby, skripty (běží i v exportu, ADR-116–119)
projects/    datové projekty (ukázková reálná data projects/benesov_z, ADR-118)
tools/       offline geo pipeline (Python, mimo Godot)
tests/       testy a testovací scény
docs/        dokumentace
```

## Směr závislostí
```
ui ──┐
systems ──┼──► components ──► core
entities ─┤                      ▲
world ────┘──────────────────────┘
tools/geo_pipeline ──► <projekt>/data/processed ──► world (čte jen data, žádný kód)
```
`core` nezávisí na ničem. Ostatní vrstvy spolu mluví přes `EventBus`.

## Autoloady (`core/autoload/`, pořadí načítání)
| Autoload | Soubor | Odpovědnost | Veřejné rozhraní |
|---|---|---|---|
| `EventBus` | `event_bus.gd` | Jen signály, žádný stav | viz tabulka signálů níže |
| `Settings` | `settings.gd` | Uživatelská nastavení v `user://settings.cfg`, schéma `DEFAULTS` | `get_value/get_bool/get_float/get_int`, `set_value`, `save_settings`, `load_settings`, `reset_to_defaults`, `apply_video`, enum `CrouchMode` |
| `WorldConfig` | `world_config.gd` | Zapínání systémů světa, parametry streamingu, floating origin | `data: WorldConfigData`, `is_enabled/set_enabled(System)`, `chunk_coord_of`, `chunk_origin`, `shift_origin`, `origin_offset`, enum `System` |
| `GameState` | `game_state.gd` | Stav hry, povolené přechody, pauza stromu, režim myši; Esc = pauza | `current`, `previous`, `change_state`, `toggle_pause`, `is_playing`, enum `State` |
| `SaveManager` | `save_manager.gd` | Globální stav + per-chunk delty, binární uložení do `user://saves/` | `new_game`, `set/get_global`, `set/get/clear_chunk_delta`, `get_chunk_deltas`, `save_game`, `load_game`, `has_save` |

Závislosti mezi autoloady: `Settings`, `WorldConfig`, `GameState`, `SaveManager` → `EventBus`; `SaveManager` → `WorldConfig` (seed). `EventBus` nezávisí na ničem.

## Signály EventBus
| Signál | Parametry | Kdo emituje (plán) |
|---|---|---|
| `game_state_changed` | `old_state: int, new_state: int` | GameState |
| `setting_changed` | `section, key: String, value: Variant` | Settings |
| `world_system_toggled` | `system: int, enabled: bool` | WorldConfig |
| `origin_shifted` | `offset: Vector3` | WorldConfig (fáze 3: ChunkManager) |
| `chunk_loaded` / `chunk_unloaded` | `coord: Vector2i` | ChunkManager (fáze 3) |
| `player_spawned` | `player: Node3D` | Player (fáze 1) |
| `noise_emitted` | `world_position: Vector3, radius_m: float, source: Node` | NoiseEmitter (fáze 1) |
| `interaction_prompt_changed` | `prompt: String` | Interakce hráče (fáze 1) |
| `game_saving` / `game_saved` / `game_loaded` | `slot: String` | SaveManager |

## Datové třídy (`core/resources/`)
- `WorldConfigData` (Resource) – instance `data/definitions/world_config.tres`.

## Fyzikální vrstvy (`core/util/physics_layers.gd`)
| Bit | Název | Kdo |
|---|---|---|
| 1 | world | terén, budovy, dveře, statické překážky |
| 2 | player | hráč |
| 3 | interactable | objekty s `Interactable` (dveře mají world + interactable) |
| 4 | props_dynamic | RigidBody předměty |

Povrch kolize: metadata `surface` na CollisionObject3D (`SurfaceType`: default, asphalt, grass, wood, concrete, gravel, water, metal).

## Další komponenty a prvky
- `components/`: `StaminaComponent`, `NoiseEmitter`, `FootstepComponent`, `Interactable` (+ configy).
- `world/props/door/`: `Door` (Node3D → Hinge → Panel AnimatableBody3D + Interactable), stavy CLOSED/OPEN/LOCKED, otevírá se od hráče.
- `ui/hud/`: `PlayerHud` (zaměřovač, výzva, výdrž, pauza).

## Terén a streaming (fáze 3)
```
ChunkManager (Node3D, skupina "chunk_manager")   ← TerrainConfig.tres, WorldConfig (radius, budget)
├─ provider: TerrainProvider ──► R16TerrainProvider (tiles.json + .r16)   [vyměnitelné, např. Terrain3D]
└─ TerrainChunk_x_z (Node3D)
   ├─ MeshInstance3D (ArrayMesh, LOD podle vzdálenosti, sukně)
   └─ StaticBody3D + HeightMapShape3D (jen v collision_radius)
```
- Tok: `_schedule_jobs` (priorita vzdálenost − bonus směru pohledu) → `WorkerThreadPool` (`ChunkJob.run`: `load_tile` + `TerrainMeshBuilder.build_arrays`) → `_collect_finished_jobs` → `_instantiate_completed` (rozpočet ms/snímek) → `EventBus.chunk_loaded`. Vzdálené chunky → `chunk_unloaded`.
- Souřadnice chunku = dlaždice pipeline (`WorldConfig.chunk_coord_of`), velikost 256 m.
- `GeoFrame` (core/util) převádí lokální souřadnice na S-JTSK podle world_meta.json (zrcadlo Python `LocalFrame`).

## Budovy (fáze 5)
Záznam z pipeline (`data/processed/buildings_{x}_{z}.json` → pole `buildings`):
```json
{"id": "RUIAN-123", "footprint": [[x, z], ...], "base_y": 0.0, "height_m": 8.5,
 "levels": 2, "roof_shape": "gable", "archetype": "family_house", "entrance_dir": [0, 1]}
```
```
BuildingData ──► BuildingGenerator.generate(data, archetype, seed)   [čistá funkce, vlákno OK]
                   └─► BuildingGeometry (MeshArraysBuilder po materiálech: wall, socle, interior, floor, roof, glass;
                                         collision faces; door_transforms; openings; roof_shape; levels;
                                         interior_plan)
                   └─► InteriorPlanner.plan(input) → InteriorPlan (jádro, byty, místnosti, dveře; ADR-033)
                         └─► InteriorBuilder.build (stropy, ramena, příčky s dveřmi); null → InteriorGenerator
                 ──► Building.apply()  [hlavní vlákno: ArrayMesh, StaticBody3D+ConcavePolygonShape3D, Door instance]
BuildingArchetype (.tres, data/definitions/buildings/archetype_<id>.tres) – rozměry, otvory, barvy, výchozí střecha
```
- Seed budovy = `hash(id) ^ world_seed` → stejná budova vypadá vždy stejně.
- **BuildingSpec v2** (ADR-024, `docs/BUILDING_STUDIO.md`): `BuildingStreamer.ChunkJob` (vlákno) →
  `SpecLoader.load_chunk_l0` (`spec_{x}_{z}.json`, jinak převod `buildings_{x}_{z}.json` přes
  `BuildingSpec.from_legacy_record`) ⊕ `load_chunk_l1` (`<region>/studio/imagery_{x}_{z}.json`) ⊕ staré overrides
  (`BuildingSpec.from_legacy_overrides`) ⊕ L2 (`data/overrides/buildings/<id>.json`) → `BuildingSpec.compose` →
  `BuildingSpec.to_building_data` → `BuildingGenerator` (zatím beze změny; fasády ze specifikace v Etapě C).
  Vypínatelné `BuildingStreamer.use_building_spec`. Shoda se starou cestou: `tests/tools/spec_tests.tscn`.
- **Fasády** (ADR-025): `BuildingGenerator._build_edge` staví z buněk `FacadeLayout` – buď mřížka ze specifikace
  (`BuildingData.facades`), nebo deterministická mřížka z archetypu (osy oken společné všem podlažím, sdílené
  stěny bez otvorů).
- Zdi: hrana půdorysu → moduly (~`module_width_m`) × podlaží; modul = plný / okno / dveře; vnější + vnitřní líc (inset o tloušťku zdi), ostění, sklo uprostřed tloušťky. Zdi sahají `below_ground_m` pod terén, podlaha přízemí je `ground_floor_raise_m` nad nejnižším terénem (≤ výška schodu hráče).
- Dveře: hrana s normálou nejblíž `entrance_dir` (jinak nejdelší), prostřední modul přízemí → instance `world/props/door/door.tscn`.
- Střechy: plochá s atikou; sedlová/valbová jen pro obdélník (hřeben podél nejdelší hrany), jinak fallback na plochou (TODO straight skeleton).

## PS1 vzhled (ADR-031)
```
Settings video/ps1_* ──► PS1PostProcess (CanvasLayer pod HUD) ──► celoobrazovkový shader (virtuální rozlišení,
                         │                                         15bit barvy, dithering), Viewport.scaling_3d_scale
                         └► RenderingServer.global_shader_parameter_set(ps1_vertex_snap, ps1_affine)
world/shaders/ps1.gdshaderinc ◄── include ve všech spatial shaderech světa (terén, ps1_surface…)
PS1Materials.create(kind, barva, barva z vrcholů, textura, velikost) ──► sdílené ShaderMaterialy (budovy, …)
```

## Geo pipeline (tools/geo_pipeline)
```
fetch_cuzk ─► data/raw/cuzk/*.json (RÚIAN, ZABAGED)          fetch_elevation ─► data/raw/dmr5g|dmp1g/*.laz
origin ─► world_meta.json (náměstí Míru, konvergence)
terrain ─► processed/terrain/*.r16 + tiles.json, cache/dmr_grid.npz
surface ─► cache/dmp_grid.npz
buildings ─► processed/buildings/buildings_{x}_{z}.json + index.json   (výšky z nDSM, když je cache)
vectors ─► processed/vectors/lines.json, areas.json
preview ─► processed/preview_map.png        validate ─► processed/report.md
```
- `BuildingStreamer` (Godot) čte `processed/buildings/index.json` a streamuje chunky budov stejnou mřížkou jako terén.

## Silnice, železnice, voda (fáze 4)
```
roads.json (pipeline) ─► RoadStreamer ─► ChunkJob (vlákno): RoadMeshBuilder.build(lines) ─► RoadGeometry
                                         └► hlavní vlákno: ArrayMesh (asphalt, gravel, sidewalk, curb, ballast, rail, water),
                                            StaticBody3D po povrchu (meta surface), MultiMesh pražců
water_areas.json ─► WaterLayer: mesh hladiny (triangulace polygonu, výška z břehů) + Player.set_in_water()
```
- Profil silnice podle `type`: street/primary/unclassified = vozovka (+ chodník, je-li `sidewalk_m`), track/path = štěrk, rail = lože + kolejnice + pražce, waterway = vodní pás.
- Všechny streamery (terén, budovy, silnice) sledují stejný cíl; volná kamera ho přepíná.
- **Infrastruktura (krok `infra`, ADR-037):** chunk v roads.json může mít `decks` (mostovky silnic jako plochy:
  vozovka, čela, podhled, zábradlí), `supports` (pilíře, opěry), `portals`, `holes` (díry v terénu u tunelů →
  `TerrainHoles`, registruje RoadStreamer s chunkem), `platforms` (nástupiště + přístřešky) a `surfaces_extra`.
  Linie: `bridge`/`tunnel` (indexy bodů), `deck_poly` (most z plochy, ne z linie), `tunnel_profile` (půlšířka,
  stěna, vrchol), staniční koleje `type: siding` s `infra_source: osm`. `RoadMeshBuilder._runs`: 0 zem, 1 most, 2 tunel.
  Opravy hotových dat: `tools/geo_pipeline/patch_infra.py` → `data/packs/zz_infra_0N.zip`.

## Vegetace a předměty (fáze 6)
- `trees.bin` (float32 ×6 na strom, seřazeno po chuncích) + `trees_index.json` → `VegetationStreamer` (seek + dekódování ve vlákně, MultiMesh kmen/listnáč/jehličnan, kolizní válce kmenů v collision_radius).
- Zahrady rodinných domů (ADR-087) nejsou v pipeline: `YardStreamer` (uzel ve scéně, terén a cíl si vezme
  od ChunkManageru a BuildingStreameru) ve vlákně načte budovy chunku a sousedů, `YardPlanner` rozmístí kusy
  katalogu nábytku (`"place": "yard"`) na pozemek (blíž domu než sousedům, mimo silnice podle mapy využití území)
  a `FurnitureLibrary.bake` je upeče do jednoho meshe s venkovním materiálem (`ps1_surface_layers`).
- `props.json` (po chuncích: body `[typ, x, y, z, yaw]` a ploty jako 3D polyline) → `PropStreamer` (MultiMesh dílů, ploty jako mesh + kolize). Krok `sites` (ADR-042) přidává `surfaces` (plochy hřišť), `lines` (značení), `wire_fences` (drátěné ploty) a objekty hřišť a areálů, jejichž díly popisuje `data/definitions/props/site_props.json`.
- Pozice lamp/aut/laviček jsou procedurální podle kontextu (v datech nejsou); stromy a ploty vycházejí z reálných dat (nDSM, ZABAGED).

### Venkovní modely a lak vozidel

ExteriorConfig + exterior.tres určují katalog a 12 barev. ExteriorLibrary používá stejný převod NatureLibrary pro GLB scény i OBJ Mesh; cache modelů a materiálů vzniká na hlavním vlákně. Vlákna čtou pouze hotové rozměry a vybírají model/barvu podle polohy. PropStreamer nadále vytváří MultiMesh a původní interakční záznamy, LandmarkStreamer seskupí auta podle modelu. Barvu laku předává instance COLOR do shaderu, takže není třeba materiál ani draw call pro každou barvu. Řiditelné SUV má samostatně volitelný paint_index.

Importér kopíruje externí textury s lokální URI a umí omezit GLB scénu na konkrétní uzly. Fyzika se nevytváří z celých importovaných scén; zachovávají se původní generátory kolizí, u parkovaných aut škálované podle skutečného modelu. Detailní vegetace používá importované modely, vzdálený LOD zůstává levný.

### Shaderové trsy trávy

GrassCards vytváří dvoukartový mesh ze dvou pohledů skutečného modelu. GrassVisualConfig drží atlas, fyzický rozměr, vítr a útlum; baker zapíše rozměry podle oříznutého alpha obsahu. GrassStreamer i travnaté detaily NatureLibrary používají tento helper, bez plného importovaného meshe v instancích. Alpha scissor umožňuje běžný hloubkový zápis bez třídění průhlednosti; vzdálené trsy se zmenšují ve vertex shaderu. Zachovává se původní MultiMesh streaming a terénní maska.

### Průběžná generace a společné priority streamingu

Plán dalšího rozvoje je v [rešerši RAGE](RAGE_RESEARCH.md). Měření staví na existujících testovacích scénách a používá běžné fronty streamerů.

StreamPriority je instance helperu u streamerů, bez autoloadu. Odhaduje rychlost z polohy, resetuje ji při přepnutí cíle/teleportu a omezuje předstih na stávající okolí. WorldConfigData drží laditelné časy a váhy. Terén, silnice, budovy, stromy a props používají stejné pořadí pro plánování a hotové výsledky.

BuildingStreamer.ChunkJob publikuje dokončené `[BuildingData, archetype, geometry]` přes Mutex. Generátor ani instanciace neběží pod tímto zámkem. `take_ready` atomicky vymění frontu; po dokončení se provede poslední odběr, aby nevznikla ztráta/duplicita. `results` se čte až po ukončení workeru kvůli úplným půdorysům a populaci. Zrušení je kooperativní mezi budovami. Kořen zrušeného chunku se uvolní i při návratu hráče, aby částečný výsledek neblokoval novou úlohu.

Líné interiéry (ADR-089): ChunkJob generuje obaly (`BuildingGenerator.generate(..., shell = true)`), BuildingStreamer._update_interiors spouští InteriorJob pro obaly do 90 m a Building.upgrade vymění geometrii; kolize obalu jen do 25 m. Při načítání hry se okolí spawnu generuje celé.

Building ukládá broad-phase obálku půdorysu pro fyziku a okluzi. RegionChunkLoader.is_loading_chunk umožňuje props čekat na vlastní podklady bez blokování sousedním regionem. FrameSpikeLogger doplňuje stav fronty budov při záseku.

### Stromové LOD a drobné venkovní dekorace (2026-11-07)

VegetationStreamer vlastní TreeLodChunk pro každý chunk. TreeImpostorLibrary sdílí původní 3D meshe s nezávislým hraničním materiálem a předem vyrenderované 2D karty. Cíl streamování poskytuje shaderové globály tree_lod_origin a tree_lod_distance. Worker vytváří oddělené instance v bezpečném překryvu, hlavní vlákno pouze přebírá buffery; přesný přechod 150 m řeší vertex shader. Impostory mají dosah 900 m omezený také rozsahem načtených chunků. Parametry jsou v TreeLodConfig. Reprodukce textur: tools/asset_swap/bake_tree_impostors.gd v grafickém Godotu. Syntetická kontrola: tests/scenes/tree_lod_preview.tscn.

SceneryStreamer (potomek PropStreamer, ADR-111) pro chunky 3×3 kolem hráče počítá ve vlákně `SceneryScatter.build` z linií RoadStreamer a hran vodních ploch WaterLayer a staví MultiMesh na model (klíče `n:` příroda, `e:` exteriér, `p:` procedurální díly), síť obtisků a jedno těleso kolizí. PropStreamer.ChunkJob z téhož výpočtu přidává body `car_parked` (zaparkovaná auta).

ExteriorLibrary.is_hidden_detail jednotně filtruje malé uliční dekorace před načtením modelu i v PropStreamer před tvorbou geometrie, kolizí a interakčních záznamů. ExteriorConfig umožňuje jejich návrat po restartu hry.

Aktualizace 2026-11-07: TreeLodConfig přepíná stromy na 80 m; Sun hlavní mapy má directional_shadow_max_distance 80 m místo 250 m. Vzdálené stíny omezuje nativní renderer bez CPU skenování objektů.

Lesní hustota se filtruje deterministickým hashem souřadnic v ChunkJob._add_forest_tree před přidáním modelu a kmene; hlavní vlákno předá forest_density_fraction z TreeLodConfig (výchozí 0,6). FreeCamera při návratu obnoví procesní režim a otestuje kapsli hráče proti jeho collision_mask; hledání volného cíle je jednorázové, ne každosnímkové.

### Atmosféra a počasí (2026-11-07)

Forward+ používá vedle vzdáleného oparu blízkou volumetrickou mlhu. `GameDaylight` odvozuje hustotu a barvu obou vrstev ze stejného stavu počasí. Blízká vrstva používá světla a stíny scény, výchozí dosah 96 m a časovou reprojekci Godotu. Mraky nadále vykresluje stávající sky shader v subsamplovaném průchodu. `WeatherConfig.volumetric_fog_enabled` vypíná blízkou vrstvu samostatně.

Environment, Sky a vestavěné materiály oblohy v inspektoru APGE a v náhledu sdílejí instanci z ResourceLoaderu. Změna vlastnosti prostředí se tak projeví přímo ve vykreslování. Při změně odkazu na prostředí se scéna přestaví a náhled nejdřív odpojí původní WorldEnvironment.

Atmosférický shader počítá objem mraků v průchodu s polovičním rozlišením po každé ose. Spodní vrstva vyhodnocuje místní profil výšky, tvar 3D šumu a sluneční propustnost. Vysoké mraky mají samostatný průchod s menším počtem vzorků. Ve vstupu pro odrazy používá shader levnější aproximaci pokrytí oblačností. `WeatherConfig.distance_fog_sky_affect` a `WeatherConfig.volumetric_fog_sky_affect` určují vliv obou vrstev mlhy na oblohu. Další kroky jsou v [návrhu objemových mraků](CLOUD_RENDERING_DESIGN.md).

Samostatný modul APGE atmosféra se vytváří jako komponenta uzlu WorldEnvironment při stavbě scény. Používá stejný shader a konstrukci Sky jako GameDaylight. Z předvolby AtmosphereProfile přebírá výchozí hodnoty a z dokumentu scény jednotlivé přepisy. Modul skládá vykreslované prostředí z kopie přiřazeného Environment. Při živé změně zdroje přebere postprocessing z nové kopie a znovu použije existující Sky.

Volitelné dynamické počasí v komponentě scény vzorkuje WeatherModel pomocí vlastního času, jenž pokračuje i přes půlnoc. Hodnoty předvolby míchá s frontou a lokální ranní mlhou. Velikost disku a velikost směrového světla nastavuje ze stejného průměru. Optická hustota mraků mění propustnost ve směru kamery i slunce.

APGE RT předává poloměr směrového světla do raygen shaderu spolu s jeho směrem. Paprsky AO používají kosinové vzorkování s rotací určenou polohou povrchu. Výsledek se aplikuje po vykreslení neprůhledné geometrie. Godot počítá objemový rozptyl odděleně z rasterizovaných stínů a energie světla, kterou modul atmosféry může při nízkém slunci zesílit.

Výsledek RT má dvě složky v RG16F textuře viewportu. Compute filtr vybírá okolní vzorky podle hloubky a normály a skládá výsledek s neprůhlednou barvou. Vykrojená tráva označuje sdílenou geometrii příznakem `apge_skip_rt`. Ztmavení mraky používá společný profil hustoty oblohy a projekci z hloubky scény. Předvolba může měnit AgX, HDR záři a SSR v kopii Environment dané scény.

Volitelný cyklus APGE atmosféry používá místní čas modulo 24 hodin a obnovuje osvětlení nejvýše 20× za sekundu. Výška slunce určuje směšování denní a noční palety. Směrové světlo řídí pouze tehdy, když je vytvořil samotný modul. Kalendář a ukládání herního času zajišťuje samostatný GameClock.

GameDaylight zůstává vlastníkem duplicitního Environment a obnoví originál při vypnutí/ukončení. WeatherConfig a DaylightConfig řídí autorské hodnoty. WeatherModel je čistá funkce absolutního herního času a world_seed: plynulé fronty, oblačnost, srážky, vlhkost, teplotní odchylka a vítr. Žádný další autoload, žádné kopírování světových generátorů. GameClock již ukládá datum/čas, takže není třeba nový save payload. Aktualizace atmosférických parametrů probíhá nejvýše 10×/s; fáze shaderového větru se aktualizuje každý snímek pro plynulé ohýbání a používá čas z herního času a při pauze se zastaví.

Sky shader atmosphere.gdshader má pouze ve čtvrtinovém subpassu omezený raymarch výškové vrstvy mraků; šum je jedna opakovatelná 256px FastNoiseLite textura s mipmapami. Cube pass vynechává objemový výpočet; realtime Sky používá Godotem požadovanou radiance 256. Full-res větev kreslí gradient, Slunce, hvězdy a fázovaný Měsíc. Cloud alpha zakrývá i nebeská tělesa. Přenos světla v mracích je levná analytická aproximace, nikoli vícenásobný fyzikální rozptyl.

weather_wind/weather_phase jsou shaderové globály stejně jako již existující LOD/indoor parametry. Tráva se ohýbá od kořene, strom podle výšky vrcholu; blízký i vzdálený strom sdílejí deformaci. Bez změny kolizních kmenů. WeatherModel.cloud_offset_at integruje tentýž vítr analyticky; pozice mraků se neztrácí při loadu. Výšková mlha má globálně stanovenou hladinu, prostorové pásy jsou levně vzorkované u kamery.

LunarPosition převádí UTC na Keplerovu dráhu, přidává dominantní perturbace a rotuje do místních os +X východ, -Z sever. Směr i osvětlená část určují kotouč, vedlejší DirectionalLight3D osvětluje terén jen při viditelnosti nad horizontem a v noci. Jas je laděná herní aproximace. Měsíc nesimuluje zatmění ani atmosférickou refrakci. GPU déšť je lokální pod GameDaylight, horní kolizní paprsek ho vypne uvnitř.

Celou atmosféru lze vypnout přes WorldConfig.System.ATMOSPHERE / WorldConfigData.atmosphere_enabled; obnoví se původní Environment i Slunce a vypnou srážky/vítr/Měsíc. Déšť chrání také fyzické přístřešky a mosty, nejen interiérové záznamy. Mraky mají prostorovou paralaxu při pohybu hráče.

### HLOD domů, noční světla a lavičky (ADR-094)

BuildingStreamer.HlodJob slévá exteriéry domů chunku po buňkách 64 m; Building.set_far_cutoff skryje dům za 200 m,
buňka se kreslí od 150 m (od středu). NightLights (world/lighting) počítá míru noci × proud a plní parametr
night_glow materiálů oken (ps1_surface_glass_lit, číslo okna v UV2.x z generátoru) a záře lamp; StreetLights drží
záře hlav lamp po chuncích a fond 14 OmniLight3D u kamery. BenchPlacer usazuje lavičky na terén a k silnici.

### Rychlé načítání a připravenost okolí (ADR-095)

WorldConfig.build_budget_ms() a stream_jobs(base) zvyšují rozpočet hlavního vlákna a souběžnost úloh ve stavu
LOADING. StreamReadiness (world/streaming) sčítá stream_progress() streamerů ze skupiny stream_readiness;
LoadingScreen na něj čeká, než zobrazí scénu.


