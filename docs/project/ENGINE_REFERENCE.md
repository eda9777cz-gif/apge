# Referenční příručka enginu – skripty

> Vygenerováno `python tools/docs/gen_engine_docs.py` z doc-komentářů (`##`) ve zdrojích. Needituj ručně –
> oprav komentář ve skriptu a přegeneruj. Výklad souvislostí je v `docs/ENGINE.md`.

Skriptů: **398**  řádků: **90 809**

## Obsah

- [Jádro (autoloady, projekty, utility, Studio C)](#core)
- [Komponenty](#components)
- [Svět (streaming, terén, budovy, silnice, voda, vegetace, předměty)](#world)
- [Entity (hráč, zombie, předměty)](#entities)
- [Herní systémy (survival, akce, inventář, skripty)](#systems)
- [Uživatelské rozhraní](#ui)
- [Nástroje (hub, editor projektu, editor mapy, studia)](#editor)
- [Offline nástroje Godotu](#tools)

<a id="core"></a>
## Jádro (autoloady, projekty, utility, Studio C)

### `core/`

*Jádro hry nezávislé na obsahu: autoloady (`autoload/`), sdílené Resource třídy (`resources/`), utility (`util/`), datové projekty (`project/`; `ProjectConfig` = mapa vstupů a autoloady z manifestu, ADR-122) a překladač skriptů Studio C (`scripting/`, ADR-119). Nic zde nesmí záviset na `entities/`, `world/` ani `systems/`.*

#### ViewDistance ← `RefCounted`

`core/view_distance.gd` · 42 ř.

Dohled (ADR-109): nejmenší z nastavení hráče (video/view_distance_m, 1–10 km) a meteorologické dohlednosti podle počasí. Řídí vzdálený terén, vzdálené hmoty budov, mlhu a vzdálenou rovinu kamery – co je za mlhou, se vůbec nenačítá ani nekreslí.

| Veřejná funkce | Popis |
|---|---|
| `static configured_m() -> float` | Nastavený dohled (m). |
| `static effective_m() -> float` | Skutečný dohled (m): nastavení omezené počasím. |
| `static effective_chunks() -> int` | Skutečný dohled v chuncích (zaokrouhleno nahoru). |
| `static visibility_for_density(density: float) -> float` | Dohlednost (m) z hustoty exponenciální mlhy. |
| `static camera_far_m() -> float` | Vzdálená rovina kamery: kousek za dohledem (hory na obzoru nesmí mizet skokem dřív než v mlze). |

### `core/autoload/`

*Globální singletony registrované v `project.godot` → `[autoload]`. Pořadí načítání:*

#### event_bus.gd ← `Node`

`core/autoload/event_bus.gd` · 87 ř.

Globální sběrnice signálů (autoload `EventBus`). Neobsahuje žádný stav ani logiku. Systémy přes ni komunikují bez přímých referencí na sebe: jeden signál emituje, libovolný počet systémů poslouchá. Nové signály přidávej sem a zapiš je do `docs/ARCHITECTURE.md`.

**Signály:** `game_state_changed(old_state: int, new_state: int)` – Změna stavu hry. Hodnoty odpovídají `GameState.State`.; `new_game_started()` – SaveManager vymazal stav pro novou hru; systémy obnoví výchozí hodnoty.; `game_minute_passed(game_seconds: float)` – Jedna dokončená herní minuta; čas v sekundách od začátku hry.; `game_hour_passed(game_seconds: float)` – Začátek kalendářní hodiny; čas v sekundách od začátku hry.; `game_day_passed(game_seconds: float)` – Půlnoc herního kalendáře; čas v sekundách od začátku hry.; `game_time_advanced(delta_game_seconds: float)` – Plynulý krok skutečně odsimulovaného času (sekundy); před minutovým tikem.; `time_scale_changed(multiplier: float)` – Násobič zrychlení simulace (nikoli Engine.time_scale).; `character_damaged(character: Node, amount: float)` – Zásah postavy ruší akce a zrychlení; budoucí zdraví emituje při poškození.; `setting_changed(section: String, key: String, value: Variant)` – Změna uživatelského nastavení (viz `Settings`).; `world_system_toggled(system: int, enabled: bool)` – Systém světa byl zapnut/vypnut. Hodnota odpovídá `WorldConfig.System`.; `origin_shifted(offset: Vector3)` – Floating origin: celý svět byl posunut o `offset` (lokální souřadnice − offset).; `chunk_loaded(coord: Vector2i)` – Chunk na souřadnici mřížky `coord` byl načten a instanciován.; `chunk_unloaded(coord: Vector2i)` – Chunk na souřadnici mřížky `coord` byl uvolněn.; `player_spawned(player: Node3D)` – Hráč se objevil ve světě.; `player_died(cause: String)` – Hráč zemřel (důvod: "dragged_down", "health", "fall", atd.).; `noise_emitted(world_position: Vector3, radius_m: float, source: Node)` – Zdroj vydal hluk slyšitelný do vzdálenosti `radius_m` metrů (pro AI zombie).; `zombie_grabbed(zombie: Node, player: Node)` – Zombie chytil hráče (grab mechanic).; `interaction_prompt_changed(prompt: String)` – Hráč míří na interagovatelný objekt; prázdný `prompt` = nic.; `interaction_performed(actor: Node)` – Hráč právě použil objekt, například dveře nebo vypínač.; `interaction_gesture(actor: Node, gesture: StringName, world_position: Vector3)` – Gesto ruky k interakci (ADR-098): typ podle objektu (door_push, switch, open…) a bod, kam ruka sahá.; `game_saving(slot: String)` – Těsně před zápisem uložené hry: systémy mají synchronně zapsat svůj stav do `SaveManager`.; `game_saved(slot: String)` – Hra byla uložena do slotu.; `game_loaded(slot: String)` – Hra byla načtena ze slotu; systémy si mají přečíst svůj stav ze `SaveManager`.

#### game_state.gd ← `Node`

`core/autoload/game_state.gd` · 77 ř.

Stav hry (autoload `GameState`). Hlídá povolené přechody mezi stavy, pauzu stromu scény a režim myši. Každá změna se oznamuje přes `EventBus.game_state_changed`. Akce `pause` (Esc) přepíná PLAYING <-> PAUSED.

| Veřejná funkce | Popis |
|---|---|
| `change_state(new_state: State) -> bool` | Přejde do nového stavu. Vrátí `false`, pokud přechod není povolený. |
| `toggle_pause() -> bool` | Přepne PLAYING <-> PAUSED. Vrátí `true`, pokud ke změně došlo. |
| `is_playing() -> bool` | Běží hra (ne menu ani pauza)? |

#### save_manager.gd ← `Node`

`core/autoload/save_manager.gd` · 148 ř.

Svět je deterministický, proto se neukládá geometrie, jen rozdíly: - globální stav (klíč -> hodnota), - per-chunk delty (souřadnice chunku -> { klíč -> hodnota }), např. otevřené dveře, vyloupené kontejnery, barikády. Formát: binární `FileAccess.store_var` bez objektů, soubory v `SAVE_DIR`. TODO(phase-7): napojení systémů, verze a migrace formátu, autosave.

| Veřejná funkce | Popis |
|---|---|
| `static get_save_dir() -> String` | Vrací skutečný adresář pro uložení (pro testy). |
| `new_game() -> void` | Vymaže veškerý uložený stav v paměti (nová hra). |
| `set_global(key: String, value: Variant) -> void` | Nastaví globální hodnotu. |
| `get_global(key: String, default_value: Variant = null) -> Variant` | Vrátí globální hodnotu nebo `default_value`. |
| `set_chunk_delta(coord: Vector2i, key: String, value: Variant) -> void` | Zapíše změnu v chunku oproti procedurálnímu výsledku. |
| `get_chunk_delta(coord: Vector2i, key: String, default_value: Variant = null) -> Variant` | Vrátí změnu v chunku nebo `default_value`. |
| `get_chunk_deltas(coord: Vector2i) -> Dictionary` | Vrátí kopii všech změn v chunku (prázdný slovník, pokud žádné nejsou). |
| `clear_chunk_delta(coord: Vector2i, key: String) -> void` | Smaže jednu změnu v chunku (návrat k procedurálnímu výsledku). |
| `has_save(slot: String) -> bool` | Existuje uložená hra ve slotu? |
| `save_game(slot: String) -> Error` | Uloží hru do slotu. Před zápisem emituje `EventBus.game_saving`. |
| `load_game(slot: String) -> Error` | Načte hru ze slotu. Po načtení emituje `EventBus.game_loaded`. |

#### settings.gd ← `Node`

`core/autoload/settings.gd` · 276 ř.

Uživatelská nastavení (autoload `Settings`). Hodnoty se ukládají do `user://settings.cfg`. Každý klíč musí mít výchozí hodnotu v `DEFAULTS`; její typ určuje povolený typ hodnoty. Změna se oznamuje signálem `EventBus.setting_changed`.

| Veřejná funkce | Popis |
|---|---|
| `get_value(section: String, key: String) -> Variant` | Vrátí hodnotu nastavení, nebo `null` (a chybu) pro neznámý klíč. |
| `get_bool(section: String, key: String) -> bool` | Typová zkratka pro `get_value`. |
| `get_float(section: String, key: String) -> float` | Typová zkratka pro `get_value`. |
| `get_int(section: String, key: String) -> int` | Typová zkratka pro `get_value`. |
| `set_value(section: String, key: String, value: Variant) -> void` | Nastaví hodnotu (typ musí odpovídat výchozí hodnotě). Neukládá na disk – volej `save_settings`. |
| `has_key(section: String, key: String) -> bool` | Je klíč součástí schématu? |
| `get_default(section: String, key: String) -> Variant` | Výchozí hodnota klíče (předpokládá platný klíč). |
| `save_settings() -> Error` | Uloží nastavení na disk. |
| `load_settings() -> void` | Načte nastavení z disku; neznámé klíče a hodnoty se špatným typem zahodí. |
| `reset_to_defaults() -> void` | Vrátí vše na výchozí hodnoty (a oznámí změny). |
| `apply_video() -> void` | Aplikuje video nastavení na okno a engine. |
| `apply_render_settings() -> void` | Volá se i po vzniku světel scény (`GameDaylight`) – při startu autoloadu ještě neexistují. |

#### world_config.gd ← `Node`

`core/autoload/world_config.gd` · 139 ř.

Konfigurace světa za běhu (autoload `WorldConfig`). Načítá `WorldConfigData` z `CONFIG_PATH`, umožňuje zapínat/vypínat systémy světa a poskytuje převody mezi světovými a chunk souřadnicemi. Drží také posun floating originu (rozhraní připravené, logika ve fázi 3).

| Veřejná funkce | Popis |
|---|---|
| `is_enabled(system: System) -> bool` | Je systém zapnutý? |
| `set_enabled(system: System, enabled: bool) -> void` | Zapne/vypne systém za běhu a oznámí to přes `EventBus.world_system_toggled`. |
| `chunk_coord_of(world_position: Vector3) -> Vector2i` | Souřadnice chunku, do kterého patří lokální světová pozice. |
| `chunk_origin(coord: Vector2i) -> Vector3` | Lokální světová pozice rohu chunku (minimální X a Z, Y = 0). |
| `shift_origin(offset: Vector3) -> void` | Zaznamená posun světa floating originem a oznámí ho. TODO(phase-3): ChunkManager provede samotný posun uzlů světa a hráče. |
| `is_loading() -> bool` | Načítá se svět (loading screen)? Streamery pak mají větší rozpočty (ADR-095). |
| `build_budget_ms() -> float` | Rozpočet hlavního vlákna na instanciaci za snímek (ms): při načítání `WorldConfigData.loading_build_ms_per_frame`. |
| `stream_jobs(base: int) -> int` | Počet souběžných úloh streameru ve vláknech (ADR-095): nejméně `base`; při načítání všechna jádra kromě jednoho, ve hře třetina jader (generování běží mimo hlavní vlákno, snímek nebrzdí). |

### `core/debug/`

#### FrameSpikeLogger ← `Node`

`core/debug/frame_spike_logger.gd` · 91 ř.

Měřič záseků: mezi uzly scény vloží časoměrné uzly (process_priority) a když snímek trvá déle než `threshold_ms`, vypíše do Output, kolik z toho spotřeboval který systém (_process / _physics_process) a kolik vykreslování (CPU příprava, GPU). Zbytek = fyzika (Jolt), uvolňování uzlů, nahrávání na GPU.

**Exportované vlastnosti:** `threshold_ms: float`

| Veřejná funkce | Popis |
|---|---|
| `attach(root: Node) -> void` | Zapojí měření mezi přímé potomky `root` (streamery, hráč, …). |
| `building_stream_stats() -> Dictionary` | Fronta budov pomáhá rozlišit nedostatek hotových domů od pomalé instanciace. |

### `core/project/`

#### GameProject ← `RefCounted`

`core/project/game_project.gd` · 185 ř.

Datový projekt hry (ADR-118): složka s manifestem `project.json` a daty ve stejném rozložení jako logický kořen `res://data/` – processed (výstup geo pipeline), packs (balíky regionů a modů), edits (vrstvy úprav mapy), overrides, raw a cache (pipeline), definitions (přepisy základního obsahu enginu) a pipeline (konfigurace geo pipeline). Projekt může ležet v res://projects/ (vestavěný) nebo kdekoli na disku.

| Veřejná funkce | Popis |
|---|---|
| `static open(path: String) -> GameProject` | Načte projekt ze složky (nebo cesty k project.json). Null, když manifest chybí nebo je poškozený. |
| `static make(folder: String, project_name: String, template_id: String) -> GameProject` | Nový projekt (jen v paměti; zapíše `save`). |
| `static slug(text: String) -> String` | Bezpečné ID ze jména (malá písmena, podtržítka, bez diakritiky). |
| `save() -> Error` |  |
| `world() -> Dictionary` | Nastavení světa z manifestu (zdroj, oblast, počátek, místo startu…). |
| `spawn() -> Vector2` | Místo startu hráče / kamery editoru (lokální XZ). |
| `data_dir() -> String` | Kořen dat projektu (logický ekvivalent res://data). |
| `data_path(sub: String, relative: String = "") -> String` | Cesta k podsložce dat ("processed", "edits", …) + relativní cesta. |
| `pipeline_config() -> String` | Konfigurace geo pipeline projektu. |
| `disk_root() -> String` | Kořen na disku (res:// projekt v editorové verzi → absolutní cesta, jinak beze změny). |
| `is_legacy_survival() -> bool` | Je projekt součástí enginu (res://projects/…)? V exportu je jen pro čtení. Původní hra Benešov Z: spouští se přes své hlavní menu se survival mechanikami. Ostatní projekty spouštějí svou hlavní scénu (ADR-138). Projekt se může přihlásit i klíčem manifestu "game": "survival". |
| `is_builtin() -> bool` |  |
| `is_writable() -> bool` |  |
| `icon_path() -> String` | Ikona projektu s výchozím maskotem APGE. |
| `preview_image() -> String` | Náhled mapy nebo ikona projektu. |
| `summary() -> Dictionary` | Souhrn světa pro hub: počet regionů, velikost (km²), vrstvy úprav. Bez připojování balíků. |

#### ProjectConfig ← `RefCounted`

`core/project/project_config.gd` · 155 ř.

Nastavení projektu jako v Godotu (ADR-122), uložené v manifestu project.json: - "input": mapa vstupů {"akce": [{"key": "Space"} | {"mouse": 1} | {"joy_button": 0}, …]} → InputMap, - "autoloads": [{"name": "Hra", "path": "scripts/hra.gd" | "scenes/hud.sscn", "enabled": true}] – globální skripty a scény v pořadí načtení. Bez klíče "autoloads" platí výchozí režim: globální jsou všechny skripty, které nejsou připojené k uzlům scén. Manifest je JSON (netypované slovníky) – typy hlídá kód při čtení hodnot.

| Veřejná funkce | Popis |
|---|---|
| `static input_map(project: GameProject) -> Dictionary` | Mapa vstupů projektu: akce → seznam událostí. |
| `static set_input_map(project: GameProject, map: Dictionary) -> Error` | Zapíše mapu vstupů do manifestu (uloží `GameProject.save`). |
| `static apply_input(project: GameProject) -> PackedStringArray` | Akce projektu promítne do InputMap Godotu. Akce enginu se stejným jménem se nepřepíše (varování). Vrátí seznam akcí, které se nepodařilo přidat. |
| `static applied_actions() -> PackedStringArray` | Akce projektu (po `apply_input`). |
| `static event_from(raw: Variant) -> InputEvent` | Událost Godotu ze záznamu JSON. |
| `static event_to(event: InputEvent) -> Dictionary` | Záznam JSON z události (klávesa, tlačítko myši, tlačítko ovladače); {} = nepodporovaná. |
| `static describe(raw: Variant) -> String` | Popis události pro UI. |
| `static has_autoloads(project: GameProject) -> bool` | Je seznam autoloadů zapnutý (projekt má klíč "autoloads")? |
| `static autoloads(project: GameProject) -> Array[Dictionary]` | Autoloady projektu v pořadí: [{"name", "path", "enabled"}]. |
| `static set_autoloads(project: GameProject, rows: Variant) -> Error` | Zapíše autoloady (prázdné pole = žádné globální skripty; `rows` null = výchozí režim bez seznamu). |
| `static global_groups(project: GameProject) -> Dictionary` | Deklarace globálních skupin `{jméno: popis}` v manifestu projektu. |
| `static set_global_group(project: GameProject, name_text: String, description: String) -> Error` | Zapíše deklaraci globální skupiny odděleně od členství uzlů v jednotlivých scénách. |

#### ProjectManager ← `RefCounted`

`core/project/project_manager.gd` · 235 ř.

Správa datových projektů (ADR-118): aktivní projekt, seznam posledních projektů, zakládání a přesměrování logických cest `res://data/…` do složky aktivního projektu (`remap`). Logické cesty zůstávají v kódu beze změny (res://data/processed/…, res://data/edits/…), `remap` je při přístupu přeloží: soubor/složka v projektu má přednost; když v projektu není, ale existuje na logické cestě (obsah připojených balíků regionů a modů – ty se vždy připojují pod res://data/…), zůstane logická cesta. Výjimka: res://data/definitions/ je základní obsah enginu, projekt ho může jen přepsat vlastním souborem.

| Veřejná funkce | Popis |
|---|---|
| `static active() -> GameProject` | Aktivní projekt. Bez výslovné aktivace: z parametru --project, jinak vestavěný výchozí. |
| `static activate(project: GameProject) -> bool` | Přepne aktivní projekt. Vrátí false, když už se data jiného projektu načetla – pak je potřeba restart (`restart_into`). |
| `static restart_into(project: GameProject, open_target: String) -> void` | Restartuje aplikaci do projektu a otevře v něm `open_target` (play, map_editor, interior_studio, hub). |
| `static is_used() -> bool` | Byla už data aktivního projektu použita? (Hub podle toho pozná, jestli přepnutí vyžaduje restart.) |
| `static cmdline_value(flag: String) -> String` | Hodnota parametru příkazové řádky za "--" ("" když chybí). |
| `static remap(path: String) -> String` | Přeloží logickou cestu res://data/… do aktivního projektu (viz popis třídy). Ostatní cesty vrátí beze změny. Bezpečné z vláken. |
| `static writable(path: String) -> String` | Logická cesta → zapisovatelná cesta na disku v projektu (pro ukládání; res:// projekt v editoru globalizuje). |
| `static definition_dirs(logical_dir: String) -> PackedStringArray` | Všechny výskyty složky definic: základní obsah enginu a přepisy projektu (pro katalogy po souborech, např. typologie). Soubory projektu se stejným jménem nahrazují soubory enginu. |
| `static invalidate_paths() -> void` | Zapomene zjištěné existence souborů (po zápisu nových dat, např. vytvoření vrstvy). |
| `static default_projects_dir() -> String` | Výchozí složka nových projektů: v editorové verzi res://projects (v repozitáři), v exportu Dokumenty. |
| `static known_projects() -> Array[GameProject]` | Známé projekty: vestavěné (res://projects), ve výchozí složce a nedávno otevřené. Nejnověji otevřené první. |
| `static last_opened(project: GameProject) -> float` | Čas posledního otevření (unix), 0 = nikdy. |
| `static touch_recent(project: GameProject) -> void` |  |
| `static forget(project: GameProject) -> void` | Odebere projekt ze seznamu posledních (složku nemaže). |

#### ProjectTemplates ← `RefCounted`

`core/project/project_templates.gd` · 368 ř.

Šablony nových projektů (ADR-118): - "flat" prázdný svět: jeden region s rovným (nebo mírně zvlněným) terénem, trávou a prázdnými vrstvami dat – vše se staví v editoru mapy; vytvoří se hned, bez Pythonu a internetu. - "geodata" reálné území: manifest a konfigurace geo pipeline pro zvolené území (obec, okres, kraj, k. ú.); data vyrobí run_region.bat (hub ho spustí tlačítkem „Generovat území“).

| Veřejná funkce | Popis |
|---|---|
| `static title(template: String) -> String` | Název šablony pro UI. |
| `static terrain_settings(options: Dictionary, size_km: float) -> NoiseSettings` | Nastavení šumu z voleb šablony (klíč „terrain“ = vlastnosti jako u uzlu Terén); null = původní kopce. |
| `static regenerate_terrain(project: GameProject, terrain: Dictionary) -> Error` | Přegeneruje terén projektu ze šablony Terénová šablona novým šumem (editor mapy, ADR-135). Budovy, silnice, vrstvy úprav ani mapa povrchů se nemění; úpravy terénu ve vrstvách zůstávají jako rozdíly nad novým terénem. |
| `static set_region_area(text: String, area_type: String, area_name: String) -> String` | Přepíše v konfiguraci pipeline oblast region_mode.area (typ a název). Ostatní řádky beze změny. |
| `static pipeline_command(project: GameProject) -> PackedStringArray` | Příkaz geo pipeline pro projekt (Windows: run_region.bat; jinde python). |

### `core/resources/`

*`Resource` třídy s `class_name`, které popisují data (konfigurace). Instance (`.tres`) leží v `data/definitions/`.*

#### WorldConfigData ← `Resource`

`core/resources/world_config_data.gd` · 62 ř.

Datová konfigurace světa: zapnuté systémy, parametry streamingu a floating origin. Instance: `res://data/definitions/world_config.tres`, čte ji autoload `WorldConfig`.

**Exportované vlastnosti:** `terrain_enabled: bool`; `roads_enabled: bool`; `water_enabled: bool`; `buildings_enabled: bool`; `building_interiors_enabled: bool` – Interiéry se generují lazy u hráče; lze vypnout zvlášť.; `vegetation_enabled: bool`; `props_enabled: bool`; `zombies_enabled: bool`; `atmosphere_enabled: bool`; `world_interactions_enabled: bool` – Interakce se světem (oheň, voda, elektřina) – vypínač pro WorldConfig.System.WORLD_INTERACTIONS.; `map_edits_enabled: bool` – Ruční úpravy z editoru mapy (data/edits, ADR-116) – vypínač pro WorldConfig.System.MAP_EDITS.; `chunk_size_m: float` – Velikost chunku v metrech (= velikost dlaždice terénu z geo pipeline).; `load_radius_chunks: int` – Poloměr načítání chunků kolem hráče (v chuncích).; `distant_buildings_enabled: bool` – Levné vzdálené hmoty budov bez textur, interiérů a kolizí.; `distant_buildings_radius_chunks: int`; `collision_radius_chunks: int` – Poloměr, ve kterém mají chunky kolize (v chuncích).; `max_chunk_build_ms_per_frame: float` – Rozpočet hlavního vlákna na instanciaci chunků za snímek (ms).; `loading_build_ms_per_frame: float` – Při načítání (loading screen, hra stojí) smí instanciace zabrat víc času za snímek (ms) – okolí je hotové dřív.; `loading_ready_radius_chunks: int` – Loading screen čeká, až je hotové okolí hráče v tomto poloměru (chunky): terén, budovy, silnice, stromy, předměty.; `streaming_lookahead_seconds: float` – Předstih podle skutečného pohybu cíle (funguje i pro hráče a noclip).; `streaming_max_lookahead_chunks: float`; `streaming_max_speed_mps: float`; `streaming_velocity_smoothing_seconds: float`; `streaming_motion_weight: float`; `building_physics_budget_ms: float` – Rozpočet lokální fyziky budov mimo hlavní vizuální frontu.; `building_pending_sort_interval_seconds: float`; `streaming_urgent_radius_m: float`; `floating_origin_enabled: bool`; `floating_origin_threshold_m: float` – Vzdálenost hráče od počátku, při které se svět posune (m).; `world_meta_path: String` – Metadata světa z geo pipeline (bbox, transformace S-JTSK -> lokální).; `world_seed: int` – Globální seed procedurálního generování (kombinuje se s ID objektů).

### `core/scripting/`

*Jazyk **Studio C** (ADR-119, `docs/SCRIPTING.md`) – nezávislý na hře, běží i v editoru.*

#### Studio ← `RefCounted`

`core/scripting/studio.gd` · 743 ř.

Studio – API enginu pro GDScript skripty projektu (ADR-121). VYGENEROVÁNO `python tools/scripting/gen_studio_gd.py` ze studio.h (core/scripting/studio_api_header.gd) – needitovat ručně, upravit hlavičku a přegenerovat. Stejné funkce jako ve Studio C: `Studio.hud_message("Ahoj")`, `Studio.spawn_zombie(Vector3(1, 0, 2))`. Parametry Entity / Node přijmou číslo entity i uzel (Node3D); návratové hodnoty jsou čísla entit – na uzel je převede `node_of`. GDScript má navíc plný přístup ke Godotu (uzly, signály, třídy). Obecné hodnoty z API (Variant) – typy hlídá implementace c_*.

| Veřejná funkce | Popis |
|---|---|
| `static handle(value: Variant) -> int` | Číslo entity z čísla nebo uzlu (uzel se případně zaeviduje); 0 = nic. |
| `static node_of(entity: Variant) -> Node3D` | Uzel entity podle čísla (null = neexistuje / mimo hru). |
| `static printf(fmt: String, args: Array = []) -> void` | printf jako v C: Studio.printf("%d zombie", [pocet]). |
| `static format(fmt: String, args: Array = []) -> String` | Formátovaný text jako v C: Studio.format("%.1f m", [vzdalenost]). |
| `static autoload(autoload_name: String) -> Object` | Autoload projektu podle jména (Nastavení projektu → Autoloady): GDScript objekt/uzel nebo kořen scény; null = není. |
| `static load_resource(path: String) -> Variant` | Načte resource (resources/…sres): typ z GDScriptu (extends StudioResource) → instance té třídy, typ z C (resource struct) → slovník hodnot; null = neexistuje. |
| `static print(text: String) -> void` | Vypíše řádek textu do konzole. |
| `static str_concat(a: String, b: String) -> String` | Spojí dva řetězce. |
| `static str_len(text: String) -> int` | Délka řetězce. |
| `static str_eq(a: String, b: String) -> bool` | Jsou řetězce stejné? (== na řetězcích porovnává také obsah) |
| `static str_contains(text: String, part: String) -> bool` | Obsahuje řetězec podřetězec? |
| `static int_to_str(value: int) -> String` | Celé číslo jako text. |
| `static float_to_str(value: float, decimals: int) -> String` | Desetinné číslo jako text (počet desetinných míst). |
| `static str_to_int(text: String) -> int` | Text na celé číslo (0, když nejde). |
| `static rand_int(min: int, max: int) -> int` | Náhodné celé číslo v rozsahu <min, max>. |
| `static rand_float() -> float` | Náhodné číslo 0–1. |
| `static rand_seeded(seed: int, a: int, b: int) -> float` | Deterministické „náhodné“ číslo 0–1 ze semínka a souřadnic (stejné vstupy = stejný výsledek, i po načtení hry). |
| `static abs(value: int) -> int` | Absolutní hodnota celého čísla. |
| `static fabs(value: float) -> float` | Absolutní hodnota. |
| `static fmin(a: float, b: float) -> float` | Menší ze dvou čísel. |
| `static fmax(a: float, b: float) -> float` | Větší ze dvou čísel. |
| `static clamp(value: float, min: float, max: float) -> float` | Omezí číslo do rozsahu. |
| `static floor(value: float) -> float` | Zaokrouhlí dolů. |
| `static ceil(value: float) -> float` | Zaokrouhlí nahoru. |
| `static round(value: float) -> float` | Zaokrouhlí. |
| `static sqrt(value: float) -> float` | Druhá odmocnina. |
| `static pow(base: float, exponent: float) -> float` | Mocnina. |
| `static sin(radians: float) -> float` | Sinus (radiány). |
| `static cos(radians: float) -> float` | Kosinus (radiány). |
| `static atan2(y: float, x: float) -> float` | Úhel vektoru (y, x) v radiánech. |
| `static lerp(a: float, b: float, t: float) -> float` | Lineární interpolace a → b podle t (0–1). |
| `static fmod(a: float, b: float) -> float` | Zbytek po dělení desetinných čísel. |
| `static time_real() -> float` | Skutečný čas od spuštění (s). |
| `static vec3(x: float, y: float, z: float) -> Vector3` | Vektor ze složek. |
| `static vec3_add(a: Vector3, b: Vector3) -> Vector3` | Součet vektorů. |
| `static vec3_sub(a: Vector3, b: Vector3) -> Vector3` | Rozdíl vektorů. |
| `static vec3_scale(v: Vector3, factor: float) -> Vector3` | Násobek vektoru. |
| `static vec3_length(v: Vector3) -> float` | Délka vektoru. |
| `static vec3_distance(a: Vector3, b: Vector3) -> float` | Vzdálenost dvou bodů. |
| `static game_day() -> int` | Den hry (od 1). |
| `static game_hour() -> int` | Hodina hry (0–23). |
| `static game_minute() -> int` | Minuta hry (0–59). |
| `static game_time() -> float` | Čas dne v hodinách (např. 13.5). |
| `static set_time_speed(multiplier: float) -> void` | Nastaví rychlost času (1 = normální). |
| `static time_speed() -> float` | Rychlost času. |
| `static player_position() -> Vector3` | Poloha hráče. |
| `static player_teleport(at: Vector3) -> void` | Přesune hráče (výška se dorovná na terén, když je y = 0). |
| `static player_health() -> float` | Krev hráče (0–100). |
| `static player_damage(amount: float) -> void` | Zraní hráče (body krve). |
| `static player_need(need: String) -> float` | Hodnota potřeby: hunger, thirst, fatigue, wetness, temperature, sickness, dirt. |
| `static player_set_need(need: String, value: float) -> void` | Nastaví potřebu (hunger/thirst/fatigue 0–1…). |
| `static player_give_item(item_id: String, count: int) -> int` | Dá hráči předmět (ID z katalogu předmětů); vrátí počet přidaných kusů. |
| `static player_item_count(item_id: String) -> int` | Kolik kusů předmětu hráč nese. |
| `static player_in_building() -> bool` | Je hráč v budově? |
| `static terrain_height(x: float, z: float) -> float` | Výška terénu v bodě (NAN mimo načtený svět → vrací 0). |
| `static building_at(x: float, z: float) -> String` | ID budovy v bodě ("" = žádná). |
| `static spawn_zombie(at: Vector3) -> int` | Vytvoří zombie v bodě; vrátí entitu (0 = nepodařilo se). |
| `static zombie_count() -> int` | Počet aktivních zombie. |
| `static emit_noise(at: Vector3, radius: float) -> void` | Hluk v bodě (přiláká zombie v poloměru). |
| `static world_message(text: String) -> void` | Zpráva na obrazovce vedle předmětů… (alias hud_message). |
| `static spawn_prefab(prefab: String, at: Vector3, yaw_deg: float) -> int` | Vytvoří prefab podle ID (soubor <projekt>/prefabs/<id>.json) v bodě s natočením (stupně); vrátí entitu. |
| `static entity_destroy(e: Variant) -> void` | Odstraní entitu (prefab i zombie). |
| `static entity_exists(e: Variant) -> bool` | Existuje entita? |
| `static entity_position(e: Variant) -> Vector3` | Poloha entity. |
| `static entity_set_position(e: Variant, at: Vector3) -> void` | Přesune entitu. |
| `static entity_set_yaw(e: Variant, yaw_deg: float) -> void` | Natočí entitu (stupně kolem svislé osy). |
| `static entity_set_light(e: Variant, on: bool) -> void` | Zapne/vypne světlo prefabu. |
| `static entity_set_prop(e: Variant, key: String, value: String) -> void` | Uloží vlastnost entity (text). |
| `static entity_prop(e: Variant, key: String) -> String` | Přečte vlastnost entity (text, "" když není). |
| `static entity_kind(e: Variant) -> String` | Druh entity: ID prefabu, "zombie", "player" nebo "node" (uzel scény – typ vrátí node_type). |
| `static hud_message(text: String) -> void` | Krátká zpráva na obrazovce. |
| `static hud_text(id: String, text: String, x: float, y: float) -> void` | Trvalý text na obrazovce (id, text, x a y 0–1 od levého horního rohu). |
| `static hud_clear(id: String) -> void` | Odebere text z obrazovky. |
| `static objective_set(text: String) -> void` | Nastaví úkol (zobrazí se nahoře). |
| `static objective_clear() -> void` | Zruší úkol. |
| `static show_dialog(title: String, text: String) -> void` | Okno s nadpisem a textem (hra se nepozastaví). |
| `static ui_show(scene: String) -> int` | Zavřeš ji node_destroy. Texty a hodnoty prvků měníš node_set_string(n, "text", …) / node_set_float(n, "value", …). |
| `static ui_mouse(visible_: bool) -> void` | Ukáže (true) nebo schová a zachytí (false) kurzor myši – na klikání do rozhraní. |
| `static ui_focus(n: Variant) -> void` | Dá prvku UI fokus klávesnice (textové pole, tlačítko). |
| `static timer_start(name_: String, seconds: float, repeat: bool) -> void` | Spustí časovač; po uplynutí (s reálného času) zavolá on_timer(name). repeat = opakovat. |
| `static timer_stop(name_: String) -> void` | Zastaví časovač. |
| `static event_emit(name_: String, value: int) -> void` | Pošle vlastní událost všem skriptům (on_event). |
| `static var_set(name_: String, value: int) -> void` | Sdílená celočíselná proměnná všech skriptů (ukládá se se hrou). |
| `static var_get(name_: String) -> int` | Přečte sdílenou proměnnou (0, když není). |
| `static scene_instantiate(scene: String, at: Vector3, yaw_deg: float) -> int` | Vytvoří scénu (soubor scenes/…sscn projektu) v bodě s natočením (stupně); vrátí kořenový uzel. y = 0 → na terén. |
| `static node_get(from: Variant, path: String) -> int` | Uzel podle cesty od uzlu: "Svetlo", "Dvere/Panel", ".." (rodič), "../Lampa". 0 = nenalezen. |
| `static node_find(name_: String) -> int` | První živý uzel se jménem v kterékoli scéně (0 = žádný). |
| `static node_parent(n: Variant) -> int` | Rodič uzlu ve scéně (0 = kořen scény). |
| `static node_child_count(n: Variant) -> int` | Počet dětí uzlu. |
| `static node_child(n: Variant, index: int) -> int` | Dítě uzlu podle pořadí (0 = neexistuje). |
| `static node_name(n: Variant) -> String` | Jméno uzlu. |
| `static node_type(n: Variant) -> String` | Typ uzlu (Node3D, Model, Shape, Light, Sound, Label3D, Interactable, Trigger, Collision, Marker…). |
| `static node_position(n: Variant) -> Vector3` | Poloha uzlu ve světě. |
| `static node_set_position(n: Variant, at: Vector3) -> void` | Přesune uzel (poloha ve světě). |
| `static node_local_position(n: Variant) -> Vector3` | Poloha vůči rodiči. |
| `static node_set_local_position(n: Variant, at: Vector3) -> void` | Nastaví polohu vůči rodiči. |
| `static node_rotation(n: Variant) -> Vector3` | Natočení vůči rodiči (stupně kolem os x, y, z). |
| `static node_set_rotation(n: Variant, degrees: Vector3) -> void` | Nastaví natočení vůči rodiči (stupně). |
| `static node_set_scale(n: Variant, scale_: Vector3) -> void` | Nastaví měřítko uzlu. |
| `static node_visible(n: Variant) -> bool` | Je uzel viditelný? |
| `static node_set_visible(n: Variant, visible_: bool) -> void` | Skryje / zobrazí uzel i s dětmi. |
| `static node_destroy(n: Variant) -> void` | Odstraní uzel i s dětmi (zavolá jejich on_exit). |
| `static node_set_float(n: Variant, property: String, value: float) -> void` | Nastaví číselnou vlastnost uzlu (Light: energy, range, angle; Sound: volume; Label3D: size; Shape: …). |
| `static node_get_float(n: Variant, property: String) -> float` | Číselná vlastnost uzlu. |
| `static node_set_int(n: Variant, property: String, value: int) -> void` | Nastaví celočíselnou vlastnost uzlu. |
| `static node_get_int(n: Variant, property: String) -> int` | Celočíselná vlastnost uzlu. |
| `static node_set_bool(n: Variant, property: String, value: bool) -> void` | Nastaví logickou vlastnost (enabled u světla, interakce, spouště, kolize; shadow…). |
| `static node_get_bool(n: Variant, property: String) -> bool` | Logická vlastnost uzlu. |
| `static node_set_string(n: Variant, property: String, value: String) -> void` | Nastaví textovou vlastnost (Label3D: text; Interactable: prompt; Model: model; Shape/Model: material…). |
| `static node_get_string(n: Variant, property: String) -> String` | Textová vlastnost uzlu. |
| `static node_set_vec3(n: Variant, property: String, value: Vector3) -> void` | Nastaví vektorovou vlastnost (color jako 0–1, size u tvaru, spouště a kolize). |
| `static node_get_vec3(n: Variant, property: String) -> Vector3` | Vektorová vlastnost uzlu. |
| `static node_send(target: Variant, message: String, value: int) -> void` | Pošle zprávu skriptu uzlu (on_message u cíle) – komunikace mezi uzly. |
| `static sound_play(n: Variant) -> void` | Přehraje zvuk uzlu Sound. |
| `static sound_stop(n: Variant) -> void` | Zastaví zvuk uzlu Sound. |
| `static player_node() -> int` | Hráč jako uzel (pro porovnání v on_trigger_enter, entity_position…). |
| `static node_emit(n: Variant, signal_: String, args: Array = []) -> void` | Vyšle signál uzlu (vlastní signal z C/GDScriptu nebo vestavěný) s argumenty: node_emit(self, "otevreno", 3); |
| `static node_connect(source: Variant, signal_: String, target: Variant, method: String) -> void` | Připojí signál uzlu k funkci skriptu jiného uzlu (method "" = jeho událost on_signal). |
| `static node_disconnect(source: Variant, signal_: String, target: Variant, method: String) -> void` | Odpojí signál (method "" = všechna připojení k cíli). |
| `static node_in_group(n: Variant, group: String) -> bool` | Je uzel (nebo entita) ve skupině? |
| `static node_add_to_group(n: Variant, group: String) -> void` | Přidá uzel do skupiny (skupiny jako v Godotu – sdílí je C, GDScript i get_tree().get_nodes_in_group). |
| `static node_remove_from_group(n: Variant, group: String) -> void` | Odebere uzel ze skupiny. |
| `static group_count(group: String) -> int` | Počet živých uzlů ve skupině. |
| `static group_node(group: String, index: int) -> int` | Uzel skupiny podle pořadí (0 = neexistuje). |
| `static group_send(group: String, message: String, value: int) -> void` | Pošle zprávu všem uzlům skupiny (on_message u každého). |
| `static autoload_node(name_: String) -> int` | Globální skript nebo scéna z Autoloadů projektu jako uzel (0 = není nebo to není uzel). |
| `static input_pressed(action: String) -> bool` | Je akce z mapy vstupů projektu právě stisknutá? (Nastavení projektu → Mapa vstupů) |
| `static input_just_pressed(action: String) -> bool` | Byla akce stisknuta v tomto snímku? |
| `static input_just_released(action: String) -> bool` | Byla akce puštěna v tomto snímku? |
| `static input_strength(action: String) -> float` | Síla akce 0–1 (analogové ovladače, klávesa = 0 nebo 1). |
| `static res_exists(path: String) -> bool` | Existuje resource? |
| `static res_type(path: String) -> String` | Typ resource ("" = neexistuje). |
| `static res_int(path: String, field: String) -> int` | Celé číslo z resource (pole "jmeno" nebo "vnorena.jmeno"). |
| `static res_float(path: String, field: String) -> float` | Desetinné číslo z resource. |
| `static res_bool(path: String, field: String) -> bool` | Logická hodnota z resource. |
| `static res_string(path: String, field: String) -> String` | Text z resource. |
| `static res_vec3(path: String, field: String) -> Vector3` | Vektor z resource. |

#### StudioCApiHeader ← `RefCounted`

`core/scripting/studio_api_header.gd` · 363 ř.

Hlavička API enginu pro skripty Studio C (ADR-119) – skutečný C hlavičkový soubor `studio.h`. Překladač z ní bere signatury, editor nápovědu a doplňování, vizuální skriptování uzly. Řádek `///` = popis následující funkce, `// @category Název` = skupina, `// @hooks` = dál jsou události (funkce, které skript definuje a engine volá). Značka `@pure` v popisu = funkce bez vedlejších účinků (ve vizuálním skriptu bez toku provádění). Implementace: `StudioCApiBase` (výchozí, mimo hru) a `StudioCGameApi` (ve hře), metody `c_<jméno>`.

#### StudioCApi ← `RefCounted`

`core/scripting/studio_c_api.gd` · 159 ř.

Registr API enginu pro Studio C (ADR-119): funkce a události načtené z hlavičky `StudioCApiHeader` (`studio.h`). Typy v registru: "void", "int", "float", "bool", "string", "vec3".

| Veřejná funkce | Popis |
|---|---|
| `static ensure_loaded() -> void` | Načte registr z hlavičky studio.h (jednou; další volání nic nedělají). |
| `static normalize_type(text: String) -> String` | Typ z textu C ("const char*" → "string", "Entity" → "int", "double" → "float", …). |
| `static c_type(t: String) -> String` | Typ registru → zápis v C. |
| `static function(fn_name: String) -> Fn` | Funkce API podle jména, nebo null. |
| `static hook(hook_name: String) -> Fn` | Událost (háček) podle jména, nebo null. |
| `static functions() -> Dictionary` | Všechny funkce API: jméno → [StudioCApi.Fn]. |
| `static hooks() -> Dictionary` | Všechny události: jméno → [StudioCApi.Fn]. |
| `static categories() -> PackedStringArray` | Kategorie funkcí v pořadí z hlavičky (pro nápovědu a paletu uzlů). |

#### StudioCApiBase ← `RefCounted`

`core/scripting/studio_c_api_base.gd` · 696 ř.

Výchozí implementace API Studio C (ADR-119) – vše, co nepotřebuje běžící hru (text, matematika, vektory, časovače, proměnné). Funkce hry tady jen ohlásí, že běží mimo hru, a vrátí neutrální hodnotu; skutečné chování doplňuje `StudioCGameApi`. Metody se jmenují c_<jméno funkce ze studio.h>.

**Signály:** `output(text: String, kind: String)` – Výstup do konzole: text, druh ("out" | "warn" | "error").; `event_emitted(event_name: String, value: int)` – Vlastní událost pro všechny skripty (event_emit).

| Veřejná funkce | Popis |
|---|---|
| `advance_timers(delta: float) -> PackedStringArray` | Odpočítá časovače; vrátí jména, která vypršela. |
| `static c_format_string(fmt: String, args: Array) -> String` | printf ve stylu C → text. |
| `c_printf(fmt: String, args: Array) -> void` | studio.h: Vypíše formátovaný text do konzole (%d %i %u %f %.2f %e %g %s %c %x %X %%). |
| `c_print(text: String) -> void` | studio.h: Vypíše řádek textu do konzole. |
| `c_format(fmt: String, args: Array) -> String` | studio.h: Vrátí formátovaný řetězec (jako sprintf). |
| `c_str_concat(a: String, b: String) -> String` | studio.h: Spojí dva řetězce. |
| `c_str_len(text: String) -> int` | studio.h: Délka řetězce. |
| `c_str_eq(a: String, b: String) -> bool` | studio.h: Jsou řetězce stejné? (== na řetězcích porovnává také obsah) |
| `c_str_contains(text: String, part: String) -> bool` | studio.h: Obsahuje řetězec podřetězec? |
| `c_int_to_str(value: int) -> String` | studio.h: Celé číslo jako text. |
| `c_float_to_str(value: float, decimals: int) -> String` | studio.h: Desetinné číslo jako text (počet desetinných míst). |
| `c_str_to_int(text: String) -> int` | studio.h: Text na celé číslo (0, když nejde). |
| `c_rand_int(min_value: int, max_value: int) -> int` | studio.h: Náhodné celé číslo v rozsahu <min, max>. |
| `c_rand_float() -> float` | studio.h: Náhodné číslo 0–1. |
| `c_rand_seeded(seed_value: int, a: int, b: int) -> float` | studio.h: Deterministické „náhodné“ číslo 0–1 ze semínka a souřadnic (stejné vstupy = stejný výsledek, i po načtení hry). |
| `c_abs(value: int) -> int` | studio.h: Absolutní hodnota celého čísla. |
| `c_fabs(value: float) -> float` | studio.h: Absolutní hodnota. |
| `c_fmin(a: float, b: float) -> float` | studio.h: Menší ze dvou čísel. |
| `c_fmax(a: float, b: float) -> float` | studio.h: Větší ze dvou čísel. |
| `c_clamp(value: float, min_value: float, max_value: float) -> float` | studio.h: Omezí číslo do rozsahu. |
| `c_floor(value: float) -> float` | studio.h: Zaokrouhlí dolů. |
| `c_ceil(value: float) -> float` | studio.h: Zaokrouhlí nahoru. |
| `c_round(value: float) -> float` | studio.h: Zaokrouhlí. |
| `c_sqrt(value: float) -> float` | studio.h: Druhá odmocnina. |
| `c_pow(base: float, exponent: float) -> float` | studio.h: Mocnina. |
| `c_sin(radians: float) -> float` | studio.h: Sinus (radiány). |
| `c_cos(radians: float) -> float` | studio.h: Kosinus (radiány). |
| `c_atan2(y: float, x: float) -> float` | studio.h: Úhel vektoru (y, x) v radiánech. |
| `c_lerp(a: float, b: float, t: float) -> float` | studio.h: Lineární interpolace a → b podle t (0–1). |
| `c_fmod(a: float, b: float) -> float` | studio.h: Zbytek po dělení desetinných čísel. |
| `c_time_real() -> float` | studio.h: Skutečný čas od spuštění (s). |
| `c_vec3(x: float, y: float, z: float) -> Vector3` | studio.h: Vektor ze složek. |
| `c_vec3_add(a: Vector3, b: Vector3) -> Vector3` | studio.h: Součet vektorů. |
| `c_vec3_sub(a: Vector3, b: Vector3) -> Vector3` | studio.h: Rozdíl vektorů. |
| `c_vec3_scale(v: Vector3, factor: float) -> Vector3` | studio.h: Násobek vektoru. |
| `c_vec3_length(v: Vector3) -> float` | studio.h: Délka vektoru. |
| `c_vec3_distance(a: Vector3, b: Vector3) -> float` | studio.h: Vzdálenost dvou bodů. |
| `c_game_day() -> int` | studio.h: Den hry (od 1). |
| `c_game_hour() -> int` | studio.h: Hodina hry (0–23). |
| `c_game_minute() -> int` | studio.h: Minuta hry (0–59). |
| `c_game_time() -> float` | studio.h: Čas dne v hodinách (např. 13.5). |
| `c_set_time_speed(_multiplier: float) -> void` | studio.h: Nastaví rychlost času (1 = normální). |
| `c_time_speed() -> float` | studio.h: Rychlost času. |
| `c_player_position() -> Vector3` | studio.h: Poloha hráče. |
| `c_player_teleport(_at: Vector3) -> void` | studio.h: Přesune hráče (výška se dorovná na terén, když je y = 0). |
| `c_player_health() -> float` | studio.h: Krev hráče (0–100). |
| `c_player_damage(_amount: float) -> void` | studio.h: Zraní hráče (body krve). |
| `c_player_need(_need: String) -> float` | studio.h: Hodnota potřeby: hunger, thirst, fatigue, wetness, temperature, sickness, dirt. |
| `c_player_set_need(_need: String, _value: float) -> void` | studio.h: Nastaví potřebu (hunger/thirst/fatigue 0–1…). |
| `c_player_give_item(_item_id: String, _count: int) -> int` | studio.h: Dá hráči předmět (ID z katalogu předmětů); vrátí počet přidaných kusů. |
| `c_player_item_count(_item_id: String) -> int` | studio.h: Kolik kusů předmětu hráč nese. |
| `c_player_in_building() -> bool` | studio.h: Je hráč v budově? |
| `c_terrain_height(_x: float, _z: float) -> float` | studio.h: Výška terénu v bodě (NAN mimo načtený svět → vrací 0). |
| `c_building_at(_x: float, _z: float) -> String` | studio.h: ID budovy v bodě ("" = žádná). |
| `c_spawn_zombie(_at: Vector3) -> int` | studio.h: Vytvoří zombie v bodě; vrátí entitu (0 = nepodařilo se). |
| `c_zombie_count() -> int` | studio.h: Počet aktivních zombie. |
| `c_emit_noise(_at: Vector3, _radius: float) -> void` | studio.h: Hluk v bodě (přiláká zombie v poloměru). |
| `c_world_message(text: String) -> void` | studio.h: Zpráva na obrazovce vedle předmětů… (alias hud_message). |
| `c_spawn_prefab(_prefab: String, _at: Vector3, _yaw_deg: float) -> int` | studio.h: Vytvoří prefab podle ID (soubor <projekt>/prefabs/<id>.json) v bodě s natočením (stupně); vrátí entitu. |
| `c_entity_destroy(_e: int) -> void` | studio.h: Odstraní entitu (prefab i zombie). |
| `c_entity_exists(_e: int) -> bool` | studio.h: Existuje entita? |
| `c_entity_position(_e: int) -> Vector3` | studio.h: Poloha entity. |
| `c_entity_set_position(_e: int, _at: Vector3) -> void` | studio.h: Přesune entitu. |
| `c_entity_set_yaw(_e: int, _yaw_deg: float) -> void` | studio.h: Natočí entitu (stupně kolem svislé osy). |
| `c_entity_set_light(_e: int, _on: bool) -> void` | studio.h: Zapne/vypne světlo prefabu. |
| `c_entity_set_prop(_e: int, _key: String, _value: String) -> void` | studio.h: Uloží vlastnost entity (text). |
| `c_entity_prop(_e: int, _key: String) -> String` | studio.h: Přečte vlastnost entity (text, "" když není). |
| `c_entity_kind(_e: int) -> String` | studio.h: Druh entity: ID prefabu, "zombie", "player" nebo "node" (uzel scény – typ vrátí node_type). |
| `c_hud_message(text: String) -> void` | studio.h: Krátká zpráva na obrazovce. |
| `c_hud_text(id: String, text: String, _x: float, _y: float) -> void` | studio.h: Trvalý text na obrazovce (id, text, x a y 0–1 od levého horního rohu). |
| `c_ui_show(scene: String) -> int` | studio.h: Zavřeš ji node_destroy. Texty a hodnoty prvků měníš node_set_string(n, "text", …) / node_set_float(n, "value", …). |
| `c_ui_mouse(_visible: bool) -> void` | studio.h: Ukáže (true) nebo schová a zachytí (false) kurzor myši – na klikání do rozhraní. |
| `c_ui_focus(_n: int) -> void` | studio.h: Dá prvku UI fokus klávesnice (textové pole, tlačítko). |
| `c_hud_clear(_id: String) -> void` | studio.h: Odebere text z obrazovky. |
| `c_objective_set(text: String) -> void` | studio.h: Nastaví úkol (zobrazí se nahoře). |
| `c_objective_clear() -> void` | studio.h: Zruší úkol. |
| `c_show_dialog(title: String, text: String) -> void` | studio.h: Okno s nadpisem a textem (hra se nepozastaví). |
| `c_timer_start(timer_name: String, seconds: float, repeat: bool) -> void` | studio.h: Spustí časovač; po uplynutí (s reálného času) zavolá on_timer(name). repeat = opakovat. |
| `c_timer_stop(timer_name: String) -> void` | studio.h: Zastaví časovač. |
| `c_event_emit(event_name: String, value: int) -> void` | studio.h: Pošle vlastní událost všem skriptům (on_event). |
| `c_var_set(var_name: String, value: int) -> void` | studio.h: Sdílená celočíselná proměnná všech skriptů (ukládá se se hrou). |
| `c_var_get(var_name: String) -> int` | studio.h: Přečte sdílenou proměnnou (0, když není). |
| `c_scene_instantiate(_scene: String, _at: Vector3, _yaw_deg: float) -> int` | studio.h: Vytvoří scénu (soubor scenes/…sscn projektu) v bodě s natočením (stupně); vrátí kořenový uzel. y = 0 → na terén. |
| `c_node_get(_from: int, _path: String) -> int` | studio.h: Uzel podle cesty od uzlu: "Svetlo", "Dvere/Panel", ".." (rodič), "../Lampa". 0 = nenalezen. |
| `c_node_find(_node_name: String) -> int` | studio.h: První živý uzel se jménem v kterékoli scéně (0 = žádný). |
| `c_node_parent(_n: int) -> int` | studio.h: Rodič uzlu ve scéně (0 = kořen scény). |
| `c_node_child_count(_n: int) -> int` | studio.h: Počet dětí uzlu. |
| `c_node_child(_n: int, _index: int) -> int` | studio.h: Dítě uzlu podle pořadí (0 = neexistuje). |
| `c_node_name(_n: int) -> String` | studio.h: Jméno uzlu. |
| `c_node_type(_n: int) -> String` | studio.h: Typ uzlu (Node3D, Model, Shape, Light, Sound, Label3D, Interactable, Trigger, Collision, Marker…). |
| `c_node_position(_n: int) -> Vector3` | studio.h: Poloha uzlu ve světě. |
| `c_node_set_position(_n: int, _at: Vector3) -> void` | studio.h: Přesune uzel (poloha ve světě). |
| `c_node_local_position(_n: int) -> Vector3` | studio.h: Poloha vůči rodiči. |
| `c_node_set_local_position(_n: int, _at: Vector3) -> void` | studio.h: Nastaví polohu vůči rodiči. |
| `c_node_rotation(_n: int) -> Vector3` | studio.h: Natočení vůči rodiči (stupně kolem os x, y, z). |
| `c_node_set_rotation(_n: int, _degrees: Vector3) -> void` | studio.h: Nastaví natočení vůči rodiči (stupně). |
| `c_node_set_scale(_n: int, _scale: Vector3) -> void` | studio.h: Nastaví měřítko uzlu. |
| `c_node_visible(_n: int) -> bool` | studio.h: Je uzel viditelný? |
| `c_node_set_visible(_n: int, _visible: bool) -> void` | studio.h: Skryje / zobrazí uzel i s dětmi. |
| `c_node_destroy(_n: int) -> void` | studio.h: Odstraní uzel i s dětmi (zavolá jejich on_exit). |
| `c_node_set_float(_n: int, _property: String, _value: float) -> void` | studio.h: Nastaví číselnou vlastnost uzlu (Light: energy, range, angle; Sound: volume; Label3D: size; Shape: …). |
| `c_node_get_float(_n: int, _property: String) -> float` | studio.h: Číselná vlastnost uzlu. |
| `c_node_set_int(_n: int, _property: String, _value: int) -> void` | studio.h: Nastaví celočíselnou vlastnost uzlu. |
| `c_node_get_int(_n: int, _property: String) -> int` | studio.h: Celočíselná vlastnost uzlu. |
| `c_node_set_bool(_n: int, _property: String, _value: bool) -> void` | studio.h: Nastaví logickou vlastnost (enabled u světla, interakce, spouště, kolize; shadow…). |
| `c_node_get_bool(_n: int, _property: String) -> bool` | studio.h: Logická vlastnost uzlu. |
| `c_node_set_string(_n: int, _property: String, _value: String) -> void` | studio.h: Nastaví textovou vlastnost (Label3D: text; Interactable: prompt; Model: model; Shape/Model: material…). |
| `c_node_get_string(_n: int, _property: String) -> String` | studio.h: Textová vlastnost uzlu. |
| `c_node_set_vec3(_n: int, _property: String, _value: Vector3) -> void` | studio.h: Nastaví vektorovou vlastnost (color jako 0–1, size u tvaru, spouště a kolize). |
| `c_node_get_vec3(_n: int, _property: String) -> Vector3` | studio.h: Vektorová vlastnost uzlu. |
| `c_node_send(_target: int, _message: String, _value: int) -> void` | studio.h: Pošle zprávu skriptu uzlu (on_message u cíle) – komunikace mezi uzly. |
| `c_sound_play(_n: int) -> void` | studio.h: Přehraje zvuk uzlu Sound. |
| `c_sound_stop(_n: int) -> void` | studio.h: Zastaví zvuk uzlu Sound. |
| `c_player_node() -> int` | studio.h: Hráč jako uzel (pro porovnání v on_trigger_enter, entity_position…). |
| `c_load_resource(path: String) -> Dictionary` | studio.h: Načte resource (resources/…sres) do proměnné typu resource struct: Zbran z = load_resource("zbrane/pistole.sres"); |
| `c_res_exists(path: String) -> bool` | studio.h: Existuje resource? |
| `c_res_type(path: String) -> String` | studio.h: Typ resource ("" = neexistuje). |
| `c_res_int(path: String, field: String) -> int` | studio.h: Celé číslo z resource (pole "jmeno" nebo "vnorena.jmeno"). |
| `c_res_float(path: String, field: String) -> float` | studio.h: Desetinné číslo z resource. |
| `c_res_bool(path: String, field: String) -> bool` | studio.h: Logická hodnota z resource. |
| `c_res_string(path: String, field: String) -> String` | studio.h: Text z resource. |
| `c_res_vec3(path: String, field: String) -> Vector3` | studio.h: Vektor z resource. |
| `c_node_emit(_n: int, _signal_name: String, _args: Array) -> void` | studio.h: Vyšle signál uzlu (vlastní signal z C/GDScriptu nebo vestavěný) s argumenty: node_emit(self, "otevreno", 3); |
| `c_node_connect(_source: int, _signal_name: String, _target: int, _method: String) -> void` | studio.h: Připojí signál uzlu k funkci skriptu jiného uzlu (method "" = jeho událost on_signal). |
| `c_node_disconnect(_source: int, _signal_name: String, _target: int, _method: String) -> void` | studio.h: Odpojí signál (method "" = všechna připojení k cíli). |
| `c_node_in_group(_n: int, _group: String) -> bool` | studio.h: Je uzel (nebo entita) ve skupině? |
| `c_node_add_to_group(_n: int, _group: String) -> void` | studio.h: Přidá uzel do skupiny (skupiny jako v Godotu – sdílí je C, GDScript i get_tree().get_nodes_in_group). |
| `c_node_remove_from_group(_n: int, _group: String) -> void` | studio.h: Odebere uzel ze skupiny. |
| `c_group_count(_group: String) -> int` | studio.h: Počet živých uzlů ve skupině. |
| `c_group_node(_group: String, _index: int) -> int` | studio.h: Uzel skupiny podle pořadí (0 = neexistuje). |
| `c_group_send(_group: String, _message: String, _value: int) -> void` | studio.h: Pošle zprávu všem uzlům skupiny (on_message u každého). |
| `c_autoload_node(_autoload_name: String) -> int` | studio.h: Globální skript nebo scéna z Autoloadů projektu jako uzel (0 = není nebo to není uzel). |
| `c_input_pressed(action: String) -> bool` | studio.h: Je akce z mapy vstupů projektu právě stisknutá? (Nastavení projektu → Mapa vstupů) |
| `c_input_just_pressed(action: String) -> bool` | studio.h: Byla akce stisknuta v tomto snímku? |
| `c_input_just_released(action: String) -> bool` | studio.h: Byla akce puštěna v tomto snímku? |
| `c_input_strength(action: String) -> float` | studio.h: Síla akce 0–1 (analogové ovladače, klávesa = 0 nebo 1). |

#### StudioCCompiler ← `RefCounted`

`core/scripting/studio_c_compiler.gd` · 1052 ř.

Překladač Studio C (ADR-119): AST z `StudioCParser` → zdroj GDScript (dědí `StudioCRuntime`) s kontrolou typů. Proč do GDScriptu: běží rychlostí VM enginu, v exportované hře bez kompilátoru, s okamžitým znovunačtením; skript nemá přístup k ničemu kromě API enginu (každé jméno se ověří při překladu) a pomocné funkce runtime hlídají nekonečné cykly, rekurzi, dělení nulou a meze polí. AST jsou netypované slovníky – kontrola typů probíhá v překladači, ne ve statické analýze GDScriptu.

| Veřejná funkce | Popis |
|---|---|
| `compile(source: String) -> String` | Přeloží zdroj C. Vrátí zdroj GDScript ("" při chybách – viz `errors`). |

#### StudioCLexer ← `RefCounted`

`core/scripting/studio_c_lexer.gd` · 269 ř.

Lexer jazyka Studio C (ADR-119): zdrojový text → tokeny. Komentáře (// a /* */) přeskočí, řádky preprocesoru (#include, #pragma) ignoruje, jednoduchá makra `#define JMÉNO hodnota` nahradí při čtení identifikátorů. AST jsou netypované slovníky – kontrola typů probíhá v překladači, ne ve statické analýze GDScriptu.

| Veřejná funkce | Popis |
|---|---|
| `tokenize(source: String) -> Array[Token]` | Rozloží zdroj na tokeny (poslední je EOF). Chyby jsou v `errors` ({line, col, message}). |

#### StudioCParser ← `RefCounted`

`core/scripting/studio_c_parser.gd` · 760 ř.

Parser jazyka Studio C (ADR-119): tokeny → AST (slovníky). Podmnožina C99: typy int/float/bool/char*/Vec3/ Entity, struct, enum, typedef, pole (i vícerozměrná), funkce, všechny řídicí příkazy včetně switch, operátory jazyka C kromě ukazatelů. AST je nezávislé na cíli překladu (viz `StudioCCompiler`). AST jsou netypované slovníky – kontrola typů probíhá v překladači, ne ve statické analýze GDScriptu.

| Veřejná funkce | Popis |
|---|---|
| `parse(source: String) -> Dictionary` | Rozebere zdroj. Vrátí program {structs, enums, typedefs, globals, functions, order} nebo {} při chybách. |
| `static make_type(base: String, struct_name: String = "") -> Dictionary` | Popis typu pro AST: základní typ (int, float, bool, string, Vec3, Entity, struct, void) a jméno struktury. |

#### StudioCRuntime ← `RefCounted`

`core/scripting/studio_c_runtime.gd` · 195 ř.

Základ přeložených skriptů Studio C (ADR-119). Překladač vytvoří z C zdroje GDScript, který dědí z této třídy; pomocné funkce hlídají bezpečnost: rozpočet kroků (nekonečný cyklus hru nezamrazí), hloubku volání, dělení nulou a meze polí. Chyby jdou do `on_error` (soubor, řádek C, zpráva). AST jsou netypované slovníky – kontrola typů probíhá v překladači, ne ve statické analýze GDScriptu.

#### StudioCScript ← `RefCounted`

`core/scripting/studio_c_script.gd` · 175 ř.

Přeložený skript Studio C (ADR-119): zdroj C → GDScript → instance s API. Hostitel (`StudioCHost`) volá události přes `call_hook` s rozpočtem kroků.

| Veřejná funkce | Popis |
|---|---|
| `static build(code: String, script_file: String, with_project_types: bool = true) -> StudioCScript` | Přeloží zdroj (bez spuštění). Typy resources projektu (`StudioResourceTypes`) jsou dostupné bez deklarace; `with_project_types` = false je vypne (izolované testy jazyka). |
| `ok() -> bool` | Přeložil se skript bez chyb? |
| `instantiate(api: StudioCApiBase, on_error: Callable) -> bool` | Vytvoří instanci (načte vygenerovaný GDScript) a provede inicializaci globálních proměnných. |
| `clone_instance(api: StudioCApiBase, on_error: Callable) -> StudioCScript` | Další instance stejného skriptu (skript připojený k více uzlům scény; každý uzel má vlastní globální proměnné). |
| `set_export(var_name: String, value: Variant) -> bool` | Nastaví exportovanou proměnnou (hodnota z inspektoru: číslo, text, [x, y, z], číslo uzlu, cesta resource). |
| `get_export(var_name: String) -> Variant` | Aktuální hodnota exportované proměnné (po inicializaci = výchozí hodnota ze zdroje). |
| `call_hook(hook_name: String, args: Array = [], budget: int = DEFAULT_BUDGET) -> Variant` | Zavolá událost (když ji skript definuje). Vrátí výsledek nebo null. |
| `call_function(fn_name: String, args: Array, budget: int = DEFAULT_BUDGET) -> bool` | Zavolá funkci skriptu podle jména (cíl signálu). Argumenty se převedou na typy parametrů, chybějící doplní nulou, přebývající se zahodí. false = funkce neexistuje. |
| `has_hook(hook_name: String) -> bool` | Definuje skript danou událost? |

#### StudioGdLoader ← `RefCounted`

`core/scripting/studio_gd_loader.gd` · 264 ř.

GDScript skripty projektu (ADR-121): načtení `.gd` ze složky projektu (i mimo res://, relativní `preload` funguje), kontrola zdroje s chybami na řádcích a přesměrování chyb skriptů projektu do konzole editoru. Chyby zachytává [StudioGdLoader.Capture] (Logger Godotu) – stejný mechanismus funguje v editoru i v exportu. Vlastnosti skriptů jsou slovníky z get_script_property_list() – typy hlídá kód.

| Veřejná funkce | Popis |
|---|---|
| `static capture() -> Capture` | Logger chyb (zaregistruje se při prvním použití). |
| `static absolute(relative: String) -> String` | Absolutní cesta skriptu projektu ("scripts/x.gd" → disk). Cesty res:// a absolutní zůstanou. |
| `static load_script(relative: String, fresh: bool, errors: Array[Dictionary]) -> Script` | Načte skript ze souboru. `fresh` = znovu z disku (po úpravě). Chyby: [{line, message}] do `errors`. |
| `static check_source(source: String, relative: String) -> Array[Dictionary]` | Zkontroluje zdroj (neuložený text editoru) – chyby s řádky. Relativní preload se řeší vůči `relative`. |
| `static fits_node3d(script: Script) -> bool` | Typ uzlu, ke kterému jde skript připojit: true = skript dědí z Node3D nebo z jeho předka (Node, Object). |
| `static fits_class(script: Script, node_class: StringName) -> bool` | Jde skript připojit k uzlu třídy `node_class` (skript dědí z ní nebo z jejího předka – ADR-124)? |
| `static is_resource_script(script: Script) -> bool` | Dědí skript (přímo nebo přes jiný skript) z `StudioResource`? |
| `static exports_of(script: Script) -> Array[Dictionary]` | Exportované proměnné skriptu pro inspektor: [{name, kind, resource, default, options, min, max, step, type}]. kind: int, float, bool, string, vec3, color, node, resource, enum. |
| `static type_name_of(script: Script) -> String` | Jméno typu resource ze skriptu: class_name, jinak jméno souboru v PascalCase (zbran_gd.gd → ZbranGd). |
| `static convert_export(row: Dictionary, value: Variant, holder: Node) -> Variant` | Převede hodnotu z inspektoru / JSON na hodnotu vlastnosti skriptu (Vector3, Color, číslo, resource…). `holder` slouží k vyhledání uzlu podle cesty (export Node). |

#### StudioResource ← `Resource`

`core/scripting/studio_resource.gd` · 33 ř.

Základ typů resources psaných v GDScriptu (ADR-121): `class_name Zbran extends StudioResource` s `@export` proměnnými je typ souborů `.sres` stejně jako `resource struct Zbran` v C – vidí ho inspektor, C (`Zbran z = load_resource(…)`) i GDScript (`var z: Zbran = Studio.load_resource("zbrane/pistole.sres")`). Vlastnosti skriptu jsou slovníky z get_script_property_list() – typy hlídá kód.

| Veřejná funkce | Popis |
|---|---|
| `to_values() -> Dictionary` | Hodnoty exportovaných proměnných jako slovník JSON ([x, y, z] pro Vector3, [r, g, b] pro Color). |

#### StudioResourceTypes ← `RefCounted`

`core/scripting/studio_resource_types.gd` · 243 ř.

Typy resources (ADR-120, ADR-121): datové typy souborů `.sres`. Typ = `resource struct` v C kdekoli ve skriptech projektu (`scripts/**/*.c|*.h`), GDScript třída `extends StudioResource` s `@export` proměnnými (`scripts/**/*.gd`) nebo vestavěný typ enginu (`BUILTIN`, např. Material). Překladač Studio C je dává každému skriptu jako předem známé struktury, takže `Zbran z = load_resource("zbrane/pistole.sres");` funguje v libovolném skriptu. Inspektor resources z nich staví formulář. AST jsou netypované slovníky – typy hlídá kód při čtení hodnot.

| Veřejná funkce | Popis |
|---|---|
| `static structs() -> Dictionary` | Všechny struktury pro překladač: jméno struktury → AST (včetně pomocných struktur polí resource). |
| `static types() -> Dictionary` | Typy resources: jméno typu (rname) → AST struktury. |
| `static type_names() -> PackedStringArray` | Jména typů resources seřazená (vestavěné první). |
| `static get_type(type_name: String) -> Dictionary` | Struktura podle jména typu resource, nebo {}. |
| `static is_builtin(type_name: String) -> bool` | Je typ vestavěný v enginu? |
| `static get_struct(struct_name: String) -> Dictionary` | Struktura podle jména struktury (i pomocné, ne-resource), nebo {}. |
| `static defaults(type_name: String) -> Dictionary` | Výchozí hodnoty typu (slovník pro .sres): čísla 0, texty "", Vec3 [0,0,0], vnořené struktury rekurzivně. |
| `static field_default(t: Dictionary, depth: int = 0) -> Variant` | Výchozí hodnota pole struktury podle typu (JSON). |
| `static invalidate() -> void` | Vynutí nové načtení typů (po uložení skriptu). |

#### StudioResources ← `RefCounted`

`core/scripting/studio_resources.gd` · 179 ř.

Resources projektu (ADR-120): datové soubory `<projekt>/resources/**/*.sres` (JSON {"format", "type", "values"}). Typ určuje `resource struct` v C (`StudioResourceTypes`). Cesty se zapisují relativně ke složce resources ("zbrane/pistole.sres"); předpona "resources/" se toleruje. Čtení je v mezipaměti podle času změny souboru, testy mohou vložit resource do paměti (`put`). Pracuje s dokumenty JSON (netypované slovníky) – typy hlídá kód při čtení hodnot.

| Veřejná funkce | Popis |
|---|---|
| `static normalize(path: String) -> String` | Normalizovaná cesta relativní ke složce resources. |
| `static directory() -> String` | Složka resources aktivního projektu. |
| `static absolute(path: String) -> String` | Absolutní cesta souboru resource. |
| `static list(type_name: String = "") -> PackedStringArray` | Všechny resources projektu (relativní cesty), volitelně jen daného typu. |
| `static load_doc(path: String) -> Dictionary` | Dokument resource {"format", "type", "values"} ({} = neexistuje / chyba). Vrací sdílenou kopii – neměnit. |
| `static values(path: String) -> Dictionary` | Hodnoty resource doplněné o výchozí hodnoty typu (chybějící pole z novější verze struktury). |
| `static save(path: String, type_name: String, resource_values: Dictionary) -> Error` | Uloží resource (vytvoří složky). `values` se zapíší celé. |
| `static create(path: String, type_name: String) -> Error` | Nový resource s výchozími hodnotami typu. |
| `static delete(path: String) -> void` | Smaže soubor resource. |
| `static put(path: String, type_name: String, resource_values: Dictionary) -> void` | Resource v paměti (testy, dočasná data); přednost před souborem. |
| `static clear_memory() -> void` | Odebere resources z paměti (`put`). |
| `static field(path: String, field_path: String) -> Variant` | Hodnota pole resource podle cesty "pole" nebo "vnorena.pole" (null = není). |
| `static instantiate(path: String) -> Variant` | Resource jako objekt pro GDScript: typ z GDScriptu → instance té třídy s hodnotami, typ z C → slovník hodnot. |

### `core/util/`

*Bezstavové pomocné funkce (statické metody, matematika, převody souřadnic). Zatím prázdné.*

#### FootstepSamples ← `RefCounted`

`core/util/footstep_samples.gd` · 81 ř.

Vzorky kroků ze složky `DIRECTORY`: `<povrch>_*.wav|ogg|mp3` nebo názvy Kenney (`footstep_<povrch>_000.ogg`). Nahrávky (ogg/mp3) mají přednost před generovanými WAV (tools/audio/generate_footsteps.py). Chybí-li povrch, zkusí se náhradní (asfalt → beton → default). Bez vzorků vrátí null a `FootstepComponent` použije `ProceduralAudio`.

| Veřejná funkce | Popis |
|---|---|
| `static pick(surface: StringName) -> AudioStream` | Náhodná varianta pro povrch (nikdy stejná dvakrát po sobě). |

#### GameCalendar ← `RefCounted`

`core/util/game_calendar.gd` · 48 ř.

Čistá validace herního civilního data; neplatný vstup nevolá Time s chybnými hodnotami.

| Veřejná funkce | Popis |
|---|---|
| `static is_leap_year(year: int) -> bool` | Gregoriánské pravidlo pro přestupný rok. |
| `static days_in_month(year: int, month: int) -> int` | Počet dní zadaného měsíce; neplatný měsíc/rok vrátí nulu. |
| `static parse_datetime(text: String) -> Dictionary` | Rozebere pouze kanonické RRRR-MM-DDTHH:MM:SS; chyba = prázdný slovník. |
| `static format_datetime(datetime: Dictionary) -> String` | Převod interního slovníku do kanonického formátu pro Resource a save. |

#### GeoFrame ← `RefCounted`

`core/util/geo_frame.gd` · 69 ř.

Převod lokálních souřadnic hry na S-JTSK / Křovák (EPSG:5514) podle `world_meta.json` (zrcadlí tools/geo_pipeline/geo/local_frame.py). Používá 64bit float – Vector2 by ztratil přesnost.

| Veřejná funkce | Popis |
|---|---|
| `static load_from(meta_path: String) -> GeoFrame` | Načte z world_meta.json; při chybě vrátí neplatný rámec (valid = false). |
| `local_to_krovak(x: float, z: float) -> PackedFloat64Array` | Lokální (x, z) → [E, N] v EPSG:5514. |
| `krovak_to_local(east_5514: float, north_5514: float) -> Vector2` | [E, N] v EPSG:5514 → lokální (x, z) (inverze `local_to_krovak`). |
| `local_to_altitude(y: float) -> float` | Lokální Y → nadmořská výška (Bpv). |

#### MultiMeshBuffer ← `RefCounted`

`core/util/multimesh_buffer.gd` · 48 ř.

Rychlé plnění `MultiMesh`: transformace (a barvy) se zabalí do jednoho PackedFloat32Array ve vlákně a na hlavním vlákně se přiřadí jedním voláním `multimesh.buffer = …` místo tisíců volání set_instance_transform / set_instance_color (ty dělaly záseky při načítání chunků).

| Veřejná funkce | Popis |
|---|---|
| `static pack(transforms: Array[Transform3D], colors: PackedColorArray) -> PackedFloat32Array` | Zabalí transformace a (volitelně) barvy do formátu bufferu MultiMesh (TRANSFORM_3D, 12 + 4 floaty). |
| `static create(mesh: Mesh, count: int, buffer: PackedFloat32Array, with_colors: bool) -> MultiMesh` | Vytvoří MultiMesh z předem zabaleného bufferu (hlavní vlákno, jedno volání). |

#### NodeReaper ← `Node`

`core/util/node_reaper.gd` · 46 ř.

Postupné uvolňování velkých podstromů (chunky budov, silnic, stromů …): uzel se hned skryje a vypne, jeho potomci se pak ničí po částech s časovým rozpočtem na snímek. queue_free celého chunku se stovkami uzlů dělal při rychlém pohybu (volná kamera, auto) záseky.

| Veřejná funkce | Popis |
|---|---|
| `static release(node: Node) -> void` | Skryje a postupně zničí `node` i s potomky. |

#### PhysicsLayers ← `RefCounted`

`core/util/physics_layers.gd` · 15 ř.

Bitové masky fyzikálních vrstev. Názvy vrstev jsou v `project.godot` → layer_names.

#### ProceduralAudio ← `RefCounted`

`core/util/procedural_audio.gd` · 67 ř.

Procedurálně syntetizované dočasné zvuky (kroky) – žádné externí assety. Zvuk kroku = krátký šum s obálkou a dolní propustí; parametry podle povrchu. Výsledky jsou deterministické (seed z povrchu a varianty) a cachované. TODO(phase-1): nahradit CC0 nahrávkami (viz docs/CREDITS.md), syntéza zůstane jako fallback.

| Veřejná funkce | Popis |
|---|---|
| `static footstep(surface: StringName, variant: int) -> AudioStreamWAV` | Vrátí zvuk kroku pro povrch; `variant` se bere modulo `VARIANTS_PER_SURFACE`. |

#### RegionChunkLoader ← `RefCounted`

`core/util/region_chunk_loader.gd` · 100 ř.

Líné načítání velkých souborů po regionech (roads.json, props.json, shrubs.json, landmarks.json …): soubor regionu se načte ve vlákně, když je cíl do `load_margin_m` od jeho core, a uvolní se, když je dál než `unload_margin_m`. Výsledky (slovník chunk → data) se slučují do `chunks`.

| Veřejná funkce | Popis |
|---|---|
| `update(position: Vector3) -> void` | Dokončí úlohy, naplánuje nové regiony a uvolní vzdálené. Volat z _process. |
| `shutdown() -> void` | Čeká na dokončení všech úloh (volat z _exit_tree). |
| `is_loading() -> bool` | Načítá se ještě něco? |
| `is_chunk_ready(coord: Vector2i) -> bool` | Jsou data regionu daného chunku načtená (nebo chunk do žádného regionu nepatří)? |
| `is_loading_chunk(coord: Vector2i) -> bool` | Čekání jen na zdroj daného chunku; načítání sousedního regionu neblokuje hotová data. |

#### RegionIndex ← `RefCounted`

`core/util/region_index.gd` · 121 ř.

Seznam regionů světa (výstup geo pipeline v režimu oblastí: `data/processed/regions/index.json`). Každý region = čtverec (core) v lokálních souřadnicích se svými daty ve vlastní složce; regiony se nepřekrývají (pipeline ořízne výstupy na core). Bez indexu = jeden region "legacy" v data/processed.

| Veřejná funkce | Popis |
|---|---|
| `static mount_packs() -> void` |  |
| `static load_png(path: String) -> Image` | PNG z res:// (i z balíku) – Image.load_from_file neumí cesty uvnitř balíků. |
| `static regions() -> Array[Region]` |  |
| `static region_at(x: float, z: float) -> Region` | Region obsahující bod (nebo null). |
| `static regions_near(x: float, z: float, margin_m: float) -> Array[Region]` | Regiony, jejichž core je do `margin_m` od bodu. |
| `static region_for_chunk(coord: Vector2i, chunk_size_m: float) -> Region` | Region obsahující chunk (podle středu chunku). |

#### SiteOverrides ← `RefCounted`

`core/util/site_overrides.gd` · 117 ř.

Ruční úpravy míst podle fotek/panoramat (`res://data/overrides/*.json`, viz docs/OVERRIDES.md). Soubor popisuje jedno místo: úpravy budov (podle ID z RÚIAN), přidané objekty (zdi, ploty, značky, sloupy elektriky, auta …) a oblasti, kde se potlačí automaticky generované vybavení. Načítá se jednou z hlavního vlákna (`ensure_loaded`); potom je jen ke čtení, takže ho mohou číst i vlákna generátorů.

| Veřejná funkce | Popis |
|---|---|
| `static ensure_loaded() -> void` | Načte všechny soubory úprav (opakované volání nic nedělá). |
| `static building(id: String) -> Dictionary` | Úpravy budovy (prázdný slovník = žádné). |
| `static sites() -> Array[Dictionary]` |  |
| `static is_suppressed(kind: String, x: float, z: float) -> bool` | Má se automatický objekt druhu `kind` (lamp, car, bench, fence, tree, shrub) na x/z vynechat? Zahrnuje i objekty odebrané v editoru mapy (`MapEdits.is_removed`). Bezpečné z vláken. |
| `static vec2(value: Variant) -> Vector2` | [x, z] → Vector2. |
| `static color(value: Variant, fallback: Color) -> Color` | "#rrggbb" nebo [r, g, b] (0–1) → Color; jinak `fallback`. |

#### SurfaceType ← `RefCounted`

`core/util/surface_type.gd` · 28 ř.

Typy povrchů pro kroky, zvuk a hluk. Povrch se určuje z metadat kolizního objektu: `set_meta(&"surface", "grass")`. Neznámý nebo chybějící povrch = `DEFAULT`.

| Veřejná funkce | Popis |
|---|---|
| `static of_collider(collider: Object) -> StringName` | Vrátí typ povrchu kolizního objektu (podle metadat `META_KEY`). |

#### TextureColorSampler ← `RefCounted`

`core/util/texture_color_sampler.gd` · 61 ř.

Převod texturovaných modelů (ZomboidLikeAssety, ADR-063) na barvy vrcholů pro pečené knihovny nábytku a vegetace: barva trojúhelníku = textura v těžišti UV × albedo materiálu (PS1 plochy).

#### VariantData ← `RefCounted`

`core/util/variant_data.gd` · 15 ř.

Typově bezpečné čtení čísel z JSON a binárních slovníků; žádné implicitní převody textu/bool.

| Veřejná funkce | Popis |
|---|---|
| `static number(value: Variant) -> float` | Vrátí číslo; nečíselný vstup vrací NAN a volající jej musí odmítnout. |

<a id="components"></a>
## Komponenty

### `components/`

*Znovupoužitelné komponenty (Node s jasným rozhraním), ze kterých se skládá chování entit: Health, Stamina, Inventory, Interactable, NoiseEmitter, Footstep… Komponenta nesmí sahat na rodiče přes víc úrovní; závislosti dostává přes exportované proměnné nebo signály. Zatím prázdné (fáze 1).*

#### FootstepComponent ← `Node3D`

`components/footstep_component.gd` · 98 ř.

Kroky: podle uražené vzdálenosti na zemi přehraje zvuk dle povrchu a vydá hluk. Povrch se zjišťuje raycastem dolů (`ground_ray`) z metadat kolize (viz `SurfaceType`).

**Signály:** `footstep(surface: StringName, noise_radius_m: float)`

**Exportované vlastnosti:** `config: FootstepConfig`; `body: CharacterBody3D`; `ground_ray: RayCast3D`; `audio_player: AudioStreamPlayer3D`; `noise_emitter: NoiseEmitter`

| Veřejná funkce | Popis |
|---|---|
| `play_landing(impact_speed: float) -> void` | Zvuk a hluk dopadu; voláno přes signál hráče `landed`. |
| `detect_surface() -> StringName` | Povrch pod entitou. |

#### FootstepConfig ← `Resource`

`components/footstep_config.gd` · 49 ř.

Parametry kroků: délka kroku podle rychlosti, hluk a hlasitost podle povrchu.

**Exportované vlastnosti:** `stride_walk_m: float` – Délka kroku při referenční chůzi a sprintu (m); mezi nimi se interpoluje podle rychlosti.; `stride_sprint_m: float`; `reference_walk_speed_mps: float`; `reference_sprint_speed_mps: float`; `min_speed_mps: float` – Pod touto rychlostí se kroky negenerují.; `noise_radius_per_mps: float` – Poloměr hluku na 1 m/s rychlosti (m).; `landing_noise_per_mps: float` – Poloměr hluku dopadu na 1 m/s svislé rychlosti (m).; `min_landing_speed_mps: float` – Dopad pod touto rychlostí se ozve jen jako krok.; `base_volume_db: float` – Základní hlasitost kroku (dB).; `surface_loudness: Dictionary` – Hlasitost/hluk podle povrchu (násobek). Klíče = SurfaceType.

| Veřejná funkce | Popis |
|---|---|
| `stride_for_speed(speed_mps: float) -> float` | Délka kroku pro danou horizontální rychlost. |
| `loudness_of(surface: StringName) -> float` | Násobek hlasitosti povrchu. |

#### Interactable ← `Node`

`components/interactable.gd` · 46 ř.

Komponenta interakce. Přidej jako přímého potomka kolizního objektu (nebo k němu samotnému); hráčův raycast ji najde přes `find_on` a zavolá `interact`.

**Signály:** `interacted(by: Node)` – Někdo s objektem interagoval.; `prompt_changed(prompt: String)` – Změnil se text výzvy (např. „Otevřít“ → „Zavřít“).

**Exportované vlastnosti:** `prompt_text: String`; `enabled: bool`; `gesture: StringName` – Gesto rukou při použití (data/definitions/player/hand_gestures.json; ADR-098), např. door_push, switch, lamp.

| Veřejná funkce | Popis |
|---|---|
| `interact(by: Node) -> void` | Provede interakci (pokud je povolená). |
| `set_prompt(text: String) -> void` | Změní text výzvy a oznámí to. |
| `static find_on(node: Node) -> Interactable` | Najde Interactable na uzlu nebo mezi jeho přímými potomky. |

#### NoiseEmitter ← `Node3D`

`components/noise_emitter.gd` · 27 ř.

Zdroj hluku pro AI (zombie). Hluk = pozice + poloměr slyšitelnosti v metrech. Emituje lokální signál i globální `EventBus.noise_emitted`.

**Signály:** `noise_emitted(radius_m: float)`

**Exportované vlastnosti:** `source: Node` – Kdo hluk způsobil (výchozí: vlastník scény).; `min_radius_m: float` – Hluk menší než tato hodnota se ignoruje.; `debug_draw: bool` – Vykreslovat ladicí kouli s poloměrem posledního hluku (jen v debug buildu).

| Veřejná funkce | Popis |
|---|---|
| `emit_noise(radius_m: float) -> void` | Vydá hluk slyšitelný do `radius_m` metrů. |

#### StaminaComponent ← `Node`

`components/stamina_component.gd` · 91 ř.

Výdrž entity: spotřeba (sprint, skok), regenerace po prodlevě, stav vyčerpání. Vyčerpání nastane při 0; zotavení až při `StaminaConfig.recover_threshold`.

**Signály:** `changed(current: float, max_value: float)`; `exhausted()`; `recovered()`

**Exportované vlastnosti:** `config: StaminaConfig`

| Veřejná funkce | Popis |
|---|---|
| `drain(amount: float) -> void` | Odečte výdrž (může klesnout na 0) a odloží regeneraci. |
| `try_spend(amount: float) -> bool` | Odečte výdrž jen pokud na ni je; vrátí, zda se podařilo. |
| `recover(amount: float) -> void` | Lze sprintovat? |
| `can_sprint() -> bool` | Lze sprintovat? |
| `is_exhausted() -> bool` | Je entita vyčerpaná? |
| `get_ratio() -> float` | Poměr 0–1. |

#### StaminaConfig ← `Resource`

`components/stamina_config.gd` · 18 ř.

Parametry výdrže (StaminaComponent).

**Exportované vlastnosti:** `max_stamina: float`; `sprint_drain_per_s: float` – Spotřeba při sprintu (jednotek za sekundu).; `jump_cost: float` – Jednorázová cena skoku.; `regen_per_s: float` – Regenerace (jednotek za sekundu).; `exhausted_regen_multiplier: float` – Regenerace ve stavu vyčerpání je pomalejší (násobek).; `regen_delay_s: float` – Prodleva po poslední spotřebě, než začne regenerace (s).; `recover_threshold: float` – Po vyčerpání se lze znovu rozběhnout až od této hodnoty.

<a id="world"></a>
## Svět (streaming, terén, budovy, silnice, voda, vegetace, předměty)

### `world/`

*Procedurální svět Benešova nad Ploučnicí generovaný z dat v `data/processed/`. Každý podsystém lze vypnout přes `WorldConfig`. Generátory oddělují výpočet (čistá funkce, běží ve WorkerThreadPool) od instanciace Nodes.*

#### world_runtime.gd ← `Node3D`

`world/world_runtime.gd` · 111 ř.

Svět projektu za běhu (uzel Svět ve scéně, ADR-141): jen streamování mapy – terén, budovy, silnice, voda, vegetace, předměty a vrstvy úprav. Žádné prostředí, slunce, filtr, HUD ani hráč: vše přidává autor do scény sám (WorldEnvironment, DirectionalLight3D, uzel Hráč…), stejně jako v Godotu. Streaming sleduje `target`; bez něj uzel ve skupině „apge_player“, jinak aktivní kameru.

| Veřejná funkce | Popis |
|---|---|
| `start_view_focus() -> Vector3` | Vrátí bod na povrchu pro náhradní pohled při spuštění scény bez kamery. |

### `world/audio/`

*Zvuková kulisa světa (ADR-096): `AmbientSoundscape` – smyčky větru, ptáků, nočního hmyzu, listí a deště podle*

#### AmbientSoundscape ← `Node`

`world/audio/ambient_soundscape.gd` · 220 ř.

Zvuková kulisa světa (ADR-096): smyčky větru, ptáků (den), hmyzu (noc), šumění listí a deště plynule podle denní doby (`NightLights`), počasí (GameDaylight.weather – déšť, vítr) a toho, zda je kamera pod střechou (paprsek nahoru → venkovní zvuky ztlumené). K tomu občas vzdálené události v prostoru (štěkot psa, alarm auta, rozbité sklo, plechovka, výstřel, sirény) a vzácně krátká atmosférická hudba. Mimo hru (menu, načítání) ztichne. Jedna instance ve scéně (`ensure`).

| Veřejná funkce | Popis |
|---|---|
| `static ensure(parent: Node) -> void` | Jediná instance ve scéně (přidá ji streamer budov). |
| `static load_stream(path: String, looped: bool) -> AudioStream` | Načte zvuk; smyčky přepne na opakování. |

### `world/buildings/`

*DistantJob v existujícím BuildingStreamer skládá vzdálené domy do jednoho MultiMesh batche neotexturovaných kvádrů na chunk. Bez fyziky a stínů, známá výška/skutečný půdorysný obal. Každá načtená budova skryje vlastní instanci podle RÚIAN ID ihned, i když ostatní domy v chunku ještě čekají. Distant shader přidává jen iluzi nočních oken podle stavu elektrické sítě, bez dalších světel. Dosah: WorldConfigData.distant_buildings_radius_chunks.*

#### Building ← `Node3D`

`world/buildings/building.gd` · 1127 ř.

Instance budovy ve světě: z `BuildingGeometry` vytvoří mesh (povrch na materiál), kolizi (ConcavePolygonShape3D, oboustranná) a dveře (`Door`) v otvorech. TODO(phase-5): HLOD, MultiMesh pro opakované prvky, merge exteriérů na chunk, OccluderInstance3D, lazy interiér, landmark override.

**Signály:** `geometry_replaced()`

| Veřejná funkce | Popis |
|---|---|
| `static get_archetype(archetype_id: StringName) -> BuildingArchetype` | Vrátí archetyp podle ID (cache; neznámý → default). |
| `build(building_data: BuildingData, world_seed: int = 0) -> bool` | Vygeneruje a postaví budovu (synchronně; pro streaming použij generate ve vlákně + `apply`). |
| `static prepare_meshes(result: BuildingGeometry) -> void` | Připraví meshe ve vlákně (ArrayMesh bez materiálů – ty se přiřadí na hlavním vlákně). RenderingServer je z vláken bezpečný; ušetří to hlavnímu vláknu většinu času načítání budovy. |
| `apply(building_data: BuildingData, archetype: BuildingArchetype, result: BuildingGeometry) -> void` | Instanciuje předem spočtenou geometrii (hlavní vlákno). Kolize, dveře a schody se přidají až zblízka (`ensure_physics`) – vzdálené budovy je nepotřebují a jejich tvorba způsobovala záseky. |
| `static material_variant(result: BuildingGeometry, key: StringName) -> StringName` | Varianta materiálu povrchu (panel, roubenka, plochá střecha) – stejná pro dům i jeho HLOD (ADR-094). |
| `static hlod_material(key: StringName, variant: StringName) -> Material` | Materiál povrchu HLOD (ADR-094): sdílený materiál exteriéru pro klíč a variantu. |
| `set_far_cutoff(distance_m: float) -> void` | Nastaví vzdálenost, od které dům zastoupí HLOD (ADR-094); 0 = kreslit vždy. |
| `is_shell() -> bool` | Je budova zatím jen obal bez interiéru (ADR-089)? |
| `upgrade(result: BuildingGeometry) -> void` | Nahradí obal plnou geometrií s interiérem (ADR-089, volá `BuildingStreamer` zblízka). Kolize, dveře a schody se postaví znovu, pokud už je budova měla; světla a nábytek přibudou běžnou cestou. |
| `set_occluder_enabled(enabled: bool) -> void` | Zapne / vypne okluder (vypnutý, když je hráč uvnitř nebo u domu). |
| `distance_to_footprint_bounds(p: Vector2) -> float` | Rychlý broad-phase proti uložené obálce; správně funguje i uvnitř velkého areálu. |
| `distance_to_footprint(p: Vector2) -> float` | Vzdálenost bodu (XZ) od půdorysu budovy (0 uvnitř). |
| `ensure_lights() -> void` | Světla interiéru a vypínače (ADR-051) – jen u budov blízko hráče (volá `BuildingStreamer`), tvoří se postupně po LIGHTS_PER_FRAME kusech za snímek, aby velký panelák nezpůsobil zásek. |
| `has_physics() -> bool` | Má budova kolizi a dveře? |
| `ensure_physics() -> void` | Kolize, dveře a schody před vchody (volá `BuildingStreamer` pro budovy blízko hráče). |
| `rebake_furniture() -> void` | Znovu upeče nábytek po přesunu nebo rozebrání (FurnitureEdits); starý mesh a kolize zmizí hned. |

#### BuildingData ← `RefCounted`

`world/buildings/building_data.gd` · 189 ř.

Popis jedné budovy z geo pipeline (`buildings_{x}_{z}.json`). Formát záznamu (viz docs/ARCHITECTURE.md → Budovy):

| Veřejná funkce | Popis |
|---|---|
| `static from_dict(entry: Dictionary) -> BuildingData` | Načte záznam ze slovníku (JSON). Vrátí null, pokud chybí povinná data. |
| `get_seed(world_seed: int) -> int` | Deterministický seed budovy (hash ID + seed světa). |

#### BuildingKinds ← `RefCounted`

`world/buildings/building_kinds.gd` · 137 ř.

Zpřesnění archetypu podle využití (ADR-041): průmysl (cihlová továrna, hala se sheds, plechová/panelová hala), zemědělské areály (JZD), hasičárny, policie, nemocnice, obchodní centra a supermarkety. Zdroj: kód způsobu využití RÚIAN (`BuildingData.usage`), landmark ze ZABAGED (hasiči, policie), velikost a doba stavby, body z OSM (`data/definitions/buildings/civic_points.json`, ODbL). `ensure_loaded` na hlavním vlákně, `refine` pak bezpečně ve vláknech.

| Veřejná funkce | Popis |
|---|---|
| `static ensure_loaded() -> void` |  |
| `static refine(data: BuildingData) -> void` | Upraví `BuildingData.archetype` (ruční úpravy a specifikace s pevným archetypem mají přednost). |
| `static poi_of(data: BuildingData) -> String` | Provozovna z OSM bodu uvnitř půdorysu ("" = žádná). |

#### BuildingStreamer ← `Node3D`

`world/buildings/building_streamer.gd` · 893 ř.

Streaming budov po chuncích z výstupu pipeline (`data/processed/buildings/index.json`). Načtení JSON a generování geometrie běží ve `WorkerThreadPool`, instanciace na hlavním vlákně s rozpočtem `WorldConfigData.max_chunk_build_ms_per_frame`. Vzdálené chunky se uvolní. Líné interiéry (ADR-089): chunk se nejdřív postaví jen jako obaly domů (`ChunkJob.shell`), plnou geometrii s dispozicí a nábytkem dopočítá `InteriorJob` až pro domy do INTERIOR_RADIUS_M od hráče. TODO(phase-5): HLOD pro vzdálené chunky (krabice se střechou), merge exteriérů, landmarky.

**Exportované vlastnosti:** `target: Node3D`; `max_concurrent_jobs: int`; `use_building_spec: bool` – Budovy z BuildingSpec v2 (vrstvy L0/L1/L2); vypnuto = původní načítání záznamů (porovnání, nouzový režim).; `lazy_interiors: bool` – Líné interiéry (ADR-089): vypnuto = každá budova se hned generuje celá (původní chování).; `use_hlod: bool` – Vypnuto = domy se kreslí vždy celé (porovnání, ladění).

| Veřejná funkce | Popis |
|---|---|
| `create_map_job(coord: Vector2i) -> ChunkJob` | Připraví čtecí úlohu pro existující zdroj budov v chunku. |
| `is_inside_other(id: String, p: Vector2) -> bool` | Počet instanciovaných budov. Leží bod v půdorysu jiné budovy (i ještě nepostavené – data jsou načtená dřív než budovy)? |
| `map_footprints_at(coord: Vector2i) -> Array` | Půdorysy již načteného chunku, včetně jejich světových obdélníků. |
| `map_chunk_count() -> int` | Počet načtených sad půdorysů, i před dokončením instanciace budov. |
| `get_building_count() -> int` |  |
| `get_population_building_count(coord: Vector2i) -> int` | Počet budov z načtených podkladů; záporná hodnota znamená čekání na data. |
| `get_loaded_chunk_count() -> int` | Počet načtených chunků. |
| `rebuild_chunk(coord: Vector2i) -> void` | Znovu načte chunk budov (editor mapy po odebrání budovy). Běžící úloha chunku se nechá doběhnout. |
| `rebuild_all_loaded() -> void` | Znovu načte všechny načtené chunky budov (Interiérové studio změnilo pravidla interiérů, ADR-117). |
| `chunk_of_building(building: Building) -> Vector2i` | Chunk, do jehož dat budova patří (podle kořene chunku); Vector2i(2147483647, 0) = nenačtená. |
| `streaming_stats() -> Dictionary` | Diagnostika fronty, neindikují počet dokončených chunků podle prázdných kořenů. |
| `stream_progress(at: Vector3, radius: int) -> float` | Připravenost budov kolem bodu (ADR-095): chunky v okruhu postavené (žádná úloha ani dům ve frontě), interiéry a kolize u hráče hotové. |
| `stream_label() -> String` |  |

### `world/buildings/archetypes/`

*Skript `BuildingArchetype` (Resource). Instance .tres v `data/definitions/`. Fáze 5.*

#### BuildingArchetype ← `Resource`

`world/buildings/archetypes/building_archetype.gd` · 82 ř.

Typ budovy (archetyp): rozměry podlaží, otvory, materiály, výchozí střecha. Instance: `data/definitions/buildings/archetype_<id>.tres`. TODO(phase-5): sady modulů (ručně modelované díly), pravidla interiéru, loot tabulky.

**Exportované vlastnosti:** `id: StringName`; `display_name: String`; `floor_height_m: float`; `wall_thickness_m: float`; `ground_floor_raise_m: float` – Podlaha přízemí nad nejnižším terénem pod půdorysem (m) – musí být ≤ výška schodu hráče.; `below_ground_m: float` – Jak hluboko pod terén sahají zdi (zakrytí nerovností terénu).; `max_levels: int` – Nejvíc nadzemních podlaží (0 = bez omezení). RÚIAN i výška z nDSM (stromy nad domem!) občas dávají rodinným domům a kůlnám 5 a víc pater.; `small_area_m2: float` – Malé budovy (do `small_area_m2` m² půdorysu) mají nejvýš `small_max_levels` podlaží.; `small_max_levels: int`; `module_width_m: float` – Cílová šířka modulu fasády (m).; `window_probability: float` – Pravděpodobnost okna v modulu (0–1).; `window_width_m: float`; `window_height_m: float`; `window_sill_m: float`; `door_width_m: float`; `door_height_m: float`; `min_wall_for_openings_m: float` – Kratší stěny než toto zůstanou plné.; `default_roof: StringName` – Výchozí tvar střechy, když data neříkají jinak (flat, gable, hip).; `default_roof_pitch_deg: float` – Výchozí sklon pro šikmé střechy (°), pokud není známa výška z nDSM.; `parapet_height_m: float` – Výška atiky u ploché střechy (m).; `wall_color: Color`; `socle_color: Color`; `roof_color: Color`; `floor_color: Color`; `interior_wall_color: Color`; `socle_height_m: float` – Výška soklu (barevný pás dole) nad podlahou přízemí; od spodku zdi.; `wall_palette: Array[Color]` – Paleta fasády (prázdná = podle doby a typu, FacadeStyle). Průmysl, hasičárny, obchody (ADR-041).; `roof_palette: Array[Color]` – Paleta střechy (prázdná = ortofoto / podle typu).; `style_cornice: bool` – Římsa, pás pod okapem, příčle oken, komíny (−1 = podle doby).; `style_eave_band: bool`; `style_mullions: bool`; `style_chimneys: int`; `frame_color: Color` – Barva rámů oken (průhledná = podle doby).; `gate_count: int` – Vrata na hraně vchodu (hasičárna, hala, kravín): počet, rozměr, barva.; `gate_width_m: float`; `gate_height_m: float`; `gate_color: Color`; `sign_text: String` – Nápis nad vchodem (pevný) nebo náhodně z `sign_names` (fiktivní, bez skutečných značek).; `sign_names: PackedStringArray`; `sawtooth: bool` – Pilová střecha (sheds) – zuby po `sawtooth_width_m`, výška `sawtooth_height_m`, prosklená strana.; `sawtooth_width_m: float`; `sawtooth_height_m: float`

### `world/buildings/generators/`

*Generátory exteriérů, střech a interiérů. Deterministické: seed = hash ID budovy. Fáze 5.*

#### BuildingGenerator ← `RefCounted`

`world/buildings/generators/building_generator.gd` · 2872 ř.

Procedurální exteriér budovy z půdorysu: zdi po podlažích rozdělené na moduly s okny/dveřmi (s tloušťkou zdi, ostěním a sklem), sokl, podlaha přízemí, strop a střecha (plochá s atikou, sedlová, valbová; složité půdorysy → plochá – TODO straight skeleton). Čistá funkce: stejná data + seed = stejný výsledek; bez Nodes → lze spustit ve WorkerThreadPool. Interiér (stropy pater, schodiště, příčky) přidává `InteriorGenerator`. TODO(phase-5): přesahy střech, okna/dveře jako moduly, nábytek a loot.

| Veřejná funkce | Popis |
|---|---|
| `static generate(data: BuildingData, archetype: BuildingArchetype, world_seed: int = 0, shell: bool = false) -> BuildingGeometry` | Vygeneruje geometrii budovy. Vrátí null pro neplatný půdorys. `shell` = jen obal (ADR-089): fasáda, střecha, okna a dveře bez dispozice, schodišť, nábytku a vnitřních dveří – rychlé načtení vzdálených domů; plnou verzi dopočítá `BuildingStreamer` až zblízka. |
| `static garage_gate_color(data: BuildingData) -> Color` | Barva vrat garáže (stejná pro stavbu i otevírací křídlo v `Building`). |
| `static winter_garden_quad(data: BuildingData, archetype_id: StringName) -> PackedVector2Array` | Zimní zahrada (ADR-087): prosklená přístavba na zahradní straně části rodinných domů a vil. Vrací obdélník v půdorysu (4 body, ven ze zdi), nebo prázdné pole. Deterministicky z dat – stejné místo si vyhradí i zahrada (`YardPlanner`). |
| `static winter_garden_variant(data: BuildingData) -> int` | Druh zimní zahrady (ADR-088): 0 hliníková bílá (moderní), 1 dřevěná (lepené dřevo, prosklená pultová střecha s krokvemi), 2 stará dřevěná veranda (natřené dřevo, bedněný parapet, hustě dělená okna, krytá pultová střecha). Starší domy mají spíš verandy. |
| `static section_count(archetype_id: StringName, levels: int, length: float) -> int` | Počet sekcí (vchodů se schodištěm) dlouhého bytového domu podle délky vchodové fasády (ADR-072). |

#### BuildingGeometry ← `RefCounted`

`world/buildings/generators/building_geometry.gd` · 121 ř.

Výstup generátoru budovy: pole meshů po materiálech, kolizní trojúhelníky a pozice dveří. Čistá data (bez Nodes) – vzniká ve vlákně, instanciuje se na hlavním vlákně (`Building`).

| Veřejná funkce | Popis |
|---|---|
| `get_builder(key: StringName) -> MeshArraysBuilder` | Builder pro materiál. |
| `get_collision_faces() -> PackedVector3Array` | Všechny kolizní trojúhelníky. |

#### FacadeLayout ← `RefCounted`

`world/buildings/generators/facade_layout.gd` · 239 ř.

Rozvržení fasády jedné hrany do buněk (ADR-025): podlaží × osy oken. - Ze specifikace (BuildingSpec v2, `facades[edge].floors[].bays[]`): přesné úseky podél hrany a typy otvorů. - Bez ní deterministická mřížka z archetypu: stejné osy na všech podlažích, okno v ose se rozhoduje jednou pro celý sloupec (ne zvlášť v každém podlaží), sdílené stěny se sousedem (`shared`, `shared_spans`) bez otvorů. Čistá data (vlákna OK); geometrii z buněk staví `BuildingGenerator`.

| Veřejná funkce | Popis |
|---|---|
| `static facade_of(data: BuildingData, edge: int) -> Dictionary` | Fasáda hrany ze specifikace (prázdná = žádná) – klíč = index hrany normalizovaného půdorysu. |
| `static is_shared(data: BuildingData, edge: int) -> bool` | Je hrana celá sdílená se sousedem (bez oken a dveří)? |
| `static has_grid(fac: Dictionary) -> bool` | Má fasáda ze specifikace ruční mřížku podlaží? |
| `static spec_has_door(data: BuildingData) -> bool` | Obsahuje některá fasáda specifikace dveře? (Pak se automatické dveře nepřidávají.) |
| `static shared_spans_m(fac: Dictionary, length: float) -> Array[Vector2]` | Úseky hrany (v metrech), kde je sdílená stěna – rozšířené o `SHARED_CLEARANCE_M`. |
| `static window_columns(modules: int, probability: float, rng: RandomNumberGenerator) -> PackedByteArray` | Sloupce oken hrany: jedno losování na modul (stejné pro všechna podlaží → okna v osách). |

#### FacadeStyle ← `RefCounted`

`world/buildings/generators/facade_style.gd` · 342 ř.

Vzhled fasády jedné budovy odvozený z dat (rok/sloh, historické jádro, konstrukce, typ, barva střechy z ortofota) a deterministického seedu. Palety odpovídají severočeským městečkům: pastelové omítky měšťanských domů na náměstí se šambránami a římsami, tlumené omítky rodinných domů, šedobéžové panely, lehké stavby.

| Veřejná funkce | Popis |
|---|---|
| `static resolve(data: BuildingData, archetype: BuildingArchetype, seed_value: int) -> FacadeStyle` | Odvodí styl z dat budovy a archetypu. |
| `static is_log_house(data: BuildingData, archetype_id: StringName) -> bool` | Je dům roubenka? Venkovské rodinné domy a statky postavené do roku 1920 (část z nich), malé domy neznámého stáří méně často; jen mimo historické centrum, nejvýš dvě podlaží (ADR-087). Deterministicky podle ID. |
| `apply_overrides(o: Dictionary) -> void` | Ruční úpravy ze `SiteOverrides` (klíče viz docs/OVERRIDES.md). |

#### FootprintUtils ← `RefCounted`

`world/buildings/generators/footprint_utils.gd` · 85 ř.

Geometrie půdorysů v rovině x/z (Vector2(x, z)).

| Veřejná funkce | Popis |
|---|---|
| `static signed_area(points: PackedVector2Array) -> float` | Znaménková plocha (kladná = proti směru hodin. ručiček v rovině x/z brané jako x/y). |
| `static normalize(points: PackedVector2Array, min_edge_m: float = 0.05) -> PackedVector2Array` | Vrátí kopii s kladnou orientací, bez duplicitního uzavíracího bodu a bez téměř shodných bodů. |
| `static edge_normal(points: PackedVector2Array, i: int) -> Vector2` | Vnější normála hrany i → i+1 (pro kladnou orientaci). |
| `static inset(points: PackedVector2Array, distance: float) -> PackedVector2Array` | Posune polygon dovnitř o `distance` (miter, s omezením na ostrých rozích). |
| `static is_rectangle(points: PackedVector2Array) -> bool` | Je půdorys (přibližně) obdélník? (4 vrcholy, pravé úhly) |
| `static longest_edge(points: PackedVector2Array) -> int` | Index nejdelší hrany. |
| `static centroid(points: PackedVector2Array) -> Vector2` | Těžiště vrcholů. |

#### InteriorGenerator ← `RefCounted`

`world/buildings/generators/interior_generator.gd` · 1550 ř.

Procedurální interiér budovy (čistá funkce, běží ve vlákně spolu s `BuildingGenerator`): - stropy/podlahy mezi podlažími (deska 0,22 m) s otvorem pro schodiště, - schodiště: dvě ramena vedle sebe (dvouramenné), sudá podlaží stoupají v pruhu A směrem +X, lichá v pruhu B směrem −X → nad každým ramenem je volné celé podlaží (hlavová výška), - příčky: BSP dělení obdélníku podlaží na místnosti ≤ ROOM_MAX_M, v každém kusu příčky průchod se zárubní. Rámec: osa X podél nejdelší hrany půdorysu (pravoúhlé dispozice i u natočených budov).

| Veřejná funkce | Popis |
|---|---|
| `static box(builder: MeshArraysBuilder, frame: Transform2D, r: Rect2, y0: float, y1: float, collide: bool = true) -> void` | Kvádr nad obdélníkem rámce `r` od `y0` do `y1` (bez spodní stěny). |

#### MeshArraysBuilder ← `RefCounted`

`world/buildings/generators/mesh_arrays_builder.gd` · 102 ř.

Skládání trojúhelníků do polí pro ArrayMesh (bez Nodes → bezpečné ve vlákně). Orientaci trojúhelníků opravuje automaticky podle zadané normály (Godot: přední strana = po směru hodinových ručiček z pohledu diváka).

| Veřejná funkce | Popis |
|---|---|
| `add_triangle(a: Vector3, b: Vector3, c: Vector3, normal: Vector3, collide: bool = true) -> void` | Přidá trojúhelník viditelný ze strany `normal`. |
| `add_quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, normal: Vector3, collide: bool = true) -> void` | Přidá čtyřúhelník a-b-c-d (po obvodu) viditelný ze strany `normal`. |
| `add_box(base: PackedVector3Array, height: float, collide: bool = true, bottom: bool = false) -> void` | Kvádr: spodní obdélník `base` (4 rohy po obvodu, stejná výška) vytažený o `height` nahoru. |
| `is_empty() -> bool` | Je builder prázdný? |
| `to_arrays() -> Array` | Pole pro `ArrayMesh.add_surface_from_arrays`. |

#### RoofParts ← `RefCounted`

`world/buildings/generators/roof_parts.gd` · 241 ř.

Úprava částí střechy z dat před stavbou (ADR-113). Proložení DMP v pipeline dává obdélníky se sklonem, ale často s hřebenem napříč dlouhou budovou (40 m rozpětí → štít vysoký 15 m), bez stropu výšky a s mezerami proti půdorysu. Tady se každá část srovná: hřeben podél delší strany, výška omezená podle výšky zdí, obdélník dotažený k obrysu domu, přesah jen na volných stranách a deterministicky vybraný typ střechy (sedlová, valbová, polovalbová, mansardová, pultová). Ruční úpravy (overrides) se respektují.

| Veřejná funkce | Popis |
|---|---|
| `static resolve(data: BuildingData, outer: PackedVector2Array, shared_edges: PackedByteArray = PackedByteArray()) -> Array[Dictionary]` | Části střechy připravené ke stavbě; stejné pořadí jako `BuildingData.roof_parts`. Šikmá část: {"shape", "corners": PackedVector2Array (první hrana = okap), "pitch": rad, "height": m nad okapem, "lower_run": m (mansarda), "free": PackedByteArray – přesah na stranách 0 okap, 1 konec, 2 okap, 3 konec}. |
| `static height_cap(data: BuildingData) -> float` | Nejvyšší výška střechy (m nad okapem) podle výšky zdí a doby stavby. |
| `static max_height(parts: Array[Dictionary]) -> float` | Nejvyšší hřeben (m nad okapem) z připravených částí. |
| `static largest(parts: Array[Dictionary]) -> int` |  |

#### WindowModels ← `RefCounted`

`world/buildings/generators/window_models.gd` · 100 ř.

Okna z modelů (ADR-078): rámy oken z `ZomboidLikeAssety/geometry` (WindowWood, WindowWood2, windowWood3) předzpracované do `data/definitions/buildings/window_models.json` (trojúhelníky rámu bez skla, rozměr normalizovaný na 1 × 1 – šířka × výška, hloubka v metrech; UV do společného atlasu). Sklo dál kreslí `BuildingGenerator` (průhledné / rozbité / prkna podle stavu okna). Rám se natáhne na otvor okna a přidá do stavitele `BuildingGeometry.WINDOW` (jeden materiál s atlasem). Čistá data → bezpečné ve vláknech po `ensure_loaded` na hlavním vlákně; bez dat zůstanou procedurální rámy.

| Veřejná funkce | Popis |
|---|---|
| `static ensure_loaded() -> void` | Načte data (hlavní vlákno, jednou). Při chybě zůstane `is_ready` false. |
| `static is_ready() -> bool` | Jsou data načtená (a je atlas)? |
| `static atlas() -> Texture2D` | Textura atlasu rámů (hlavní vlákno). |

### `world/buildings/interior/`

*Plán interiéru budovy (Etapa E, ADR-033):*

#### FurnitureLibrary ← `RefCounted`

`world/buildings/interior/furniture_library.gd` · 925 ř.

Knihovna nábytku (Etapa F, ADR-034): katalog `data/definitions/furniture/furniture_catalog.json` + modely (Kenney Furniture Kit, CC0; náhrady ZomboidLikeAssety, ADR-063). Na hlavním vlákně se jednou načtou GLB a převedou na čistá pole trojúhelníků s barvou, UV a vrstvou textury – pak je mohou číst vlákna (plánování, pečení meshe). Textury všech modelů leží v jednom `Texture2DArray` (ADR-064): celý nábytek domu je dál jeden mesh a jeden draw call, ale s původními texturami (filtr nearest, PS1). Vrstva 0 = bílá (bez textury). Lokální rámec položky: X = šířka (střed 0), Y = od podlahy, Z = hloubka (střed 0), přední strana = +Z.

| Veřejná funkce | Popis |
|---|---|
| `static ensure_loaded() -> void` | Načte katalog a modely (jen hlavní vlákno; volá `BuildingStreamer` při startu). Opakované volání nic nedělá. |
| `static apply_overrides(rules: Dictionary) -> void` | Použije přepisy pravidel ({oddíl: {klíč: hodnota \| null}}, viz `MapEdits.interior_rules`) nad základním katalogem – předchozí přepisy se nejdřív vrátí. Jen hlavní vlákno; slovníky se vymění celé (vlákna čtou dál starou verzi až do konce své práce). |
| `static overrides() -> Dictionary` | Aktuálně použité přepisy (kopie). |
| `static base_section(section: String) -> Dictionary` | Základní (nepřepsaný) obsah oddílu katalogu: "rooms", "themes", "stories", "presets", "tints". |
| `static section_of(section_name: String) -> Dictionary` | Aktuální (s přepisy) obsah oddílu "rooms" \| "themes" \| "stories" \| "presets". |
| `static item_ids() -> PackedStringArray` | ID všech položek (seřazená). |
| `static item_params(id: String) -> Dictionary` | Parametry položky (s přepisy) a původní parametry z katalogu ({} = přidaná přepisem). |
| `static base_item_params(id: String) -> Dictionary` |  |
| `static tint_groups() -> PackedStringArray` | Skupiny barevných variant (názvy). |
| `static collides(it: Item) -> bool` | Má kus kolizi (a blokuje tak průchod)? Stejné pravidlo jako pečení kolize v `bake`. |
| `static material() -> ShaderMaterial` | Sdílený materiál upečeného nábytku (interiér PS1 + pole textur). Jen hlavní vlákno. |
| `static outdoor_material() -> ShaderMaterial` | Materiál stejných dílů venku (ADR-087: zahrady) – pole textur nábytku, ale se sluncem a oblohou. |
| `static texture_layer_count() -> int` | Počet vrstev polí textur (pro testy; 2 = jen bílé vrstvy). |
| `static is_ready() -> bool` | Je knihovna připravená (vlákna smí číst)? |
| `static item(id: String) -> Item` |  |
| `static block(kind: String, id: String) -> Dictionary` | Pravidla vybavení pro typ místnosti ([[id, počet, pravděpodobnost], …]). Blok tématu nebo příběhu podle ID ({} když chybí). |
| `static preset(building_id: String, unit: String) -> Dictionary` | Ruční blok parametrů pro budovu („ID/jednotka“ má přednost před „ID“). |
| `static pick_weighted(kind: String, era: String, h: int) -> String` | Vážený výběr tématu / příběhu podle hashe; „eras“ omezí na slohy budovy. |
| `static room_rules(room_type: String) -> Array` |  |
| `static tint_for(it: Item, seed_value: int) -> Color` | Barevná varianta kusu (deterministicky z `seed_value`); bílá = beze změny. |
| `static worn_color(c: Color, wear: float, p: Vector3) -> Color` | Opotřebení (ADR-049): ztmavení, vybledlé barvy a skvrny špíny podle šumu polohy vrcholu (PS1 Gouraud z toho udělá fleky). `wear` 0 = nové, 1 = zničené. |
| `static bake(entries: Array[Dictionary]) -> MeshArraysBuilder` | Upeče nábytek plánu do jednoho meshe (barva z vrcholů, UV a vrstva textury v UV2.x) + kolizní kvádry větších kusů. Bezpečné ve vlákně. Materiál: `material`. |

#### FurniturePlanner ← `RefCounted`

`world/buildings/interior/furniture_planner.gd` · 1951 ř.

Rozmístění nábytku v plánu interiéru (Etapa F, BUILDINGS_PROMPT §7.4, ADR-034). Čistá funkce (vlákna OK), deterministická podle seedu. Pravidla podle typu místnosti z katalogu (`FurnitureLibrary`): - „wall“: zády ke zdi, po obvodu místnosti, mimo dveře (a vysoké kusy mimo okna), kuchyňská linka v řadě, - „corner“: do rohu, „center“: střed místnosti, „rug“: koberec pod středem, „around“: židle kolem stolu, - „on:X“ na kus X (televize na skříňce), „front:X“ před kus X (židle u stolu). Před dveřmi zůstává volná zóna. Stav opuštěný a lehce vyrabovaný: posunuté a převrácené židle, otevřené krabice. Výsledek do `InteriorPlan.furniture` ({item, room, xform (lokální souřadnice budovy), container}).

| Veřejná funkce | Popis |
|---|---|
| `static plan_furniture(p: InteriorPlan, openings: Array[Dictionary], era: String, seed_value: int) -> void` | Naplánuje nábytek pro všechny místnosti plánu. |
| `static unit_block(building_id: String, unit: String, era: String, seed_value: int) -> Dictionary` | Blok parametrů jednotky (bytu): téma zařízení a příběh (co se v bytě stalo). Ručně z katalogu „presets“ (ID budovy, případně „ID/jednotka“), jinak deterministicky podle hashe – celý byt drží jedno téma a jeden příběh. |
| `static expand_rules(rules: Array, room_type: String, block: Dictionary, rng: RandomNumberGenerator) -> Array` | Uspořádaný graf pravidel místnosti → seznam k umístění (ADR-048). Pravidlo [id, počet, šance, {volby}]: „group“ = výlučná skupina (z variant se vybere jedna podle šance jako váhy, ostatní jen záloha), „needs“ = jen když už v místnosti stojí kus s tímto prefixem ID, „theme“/„story“ = jen pro dané téma/příběh, „place“ = jiný způsob umístění. Téma a příběh jednotky přidají pravidla („add“) a násobí šance („mul“). |

#### InteriorAmbient ← `Node`

`world/buildings/interior/interior_ambient.gd` · 57 ř.

Denní světlo uvnitř domů (ADR-060): podle výšky slunce nad obzorem nastaví globální parametr shaderu `indoor_ambient` (ps1_surface_indoor). Ve dne interiér jako dřív, v noci skoro tma – svítí jen lampy a baterka. Slunce (ne měsíc) najde `NightLights.find_sun`; jeho energii a viditelnost podle denní doby řídí GameDaylight survival vrstvy. Ladění: argument `-- --indoor-ambient 0.05` pevnou hodnotu (screenshoty noci).

| Veřejná funkce | Popis |
|---|---|
| `current() -> float` | Aktuální hodnota (0–1). |

#### InteriorBuilder ← `RefCounted`

`world/buildings/interior/interior_builder.gd` · 608 ř.

Geometrie interiéru z `InteriorPlan`: stropy pater s otvorem pro schodiště, ramena schodiště (celá výška podlaží, střídají pruhy), příčky s otvory pro dveře a nadpražím. Čistá funkce (vlákna OK). Sdílí pomocné funkce s jednoduchým `InteriorGenerator` (fallback).

| Veřejná funkce | Popis |
|---|---|
| `static room_rects(lv: InteriorPlan.Level) -> Array[Rect2]` | Obdélníky všech místností podlaží (rámec plánu). |
| `static build(geometry: BuildingGeometry, plan: InteriorPlan) -> void` | Přidá interiér plánu do `geometry`. |

#### InteriorLight ← `Node3D`

`world/buildings/interior/interior_light.gd` · 83 ř.

Světlo v interiéru (ADR-051): stropní svítidlo, lustr, zářivka, stolní a stojací lampa, nástěnné svítidlo. OmniLight3D bez stínů + svítící „žárovka“; lampy mají vlastní interakci (F), stropní světla ovládá `LightSwitch` u dveří místnosti. Bez proudu (`power_on` = false, výpadky ze survival vrstvy) nesvítí nic, stav vypínačů se ale pamatuje.

| Veřejná funkce | Popis |
|---|---|
| `setup(spec: Dictionary, room: String, lit: bool) -> void` | Nastaví světlo podle záznamu katalogu ({range, energy, color, y}). |
| `set_on(on: bool) -> void` | Zapne / vypne (svítí jen s proudem). |
| `toggle() -> void` |  |
| `static set_power(tree: SceneTree, on: bool) -> void` | Výpadek / obnovení proudu pro všechna načtená světla. |

#### InteriorPlan ← `RefCounted`

`world/buildings/interior/interior_plan.gd` · 184 ř.

Plán interiéru budovy (BUILDING_STUDIO §5.4): podlaží → místnosti (typ, jednotka, obdélníky v rámci budovy), příčky, dveře a schodiště. Čistá data (vlákna OK). Vzniká v `InteriorPlanner`, geometrii staví `InteriorBuilder`. Rámec = osa X podél nejdelší vnitřní hrany půdorysu, počátek v těžišti (`frame` → lokální XZ budovy). Stabilní ID: místnost `"<budova>/L<podlaží>/R<n>"`, dveře `"<budova>/L<podlaží>/D<n>"` (pořadí je deterministické).

| Veřejná funkce | Popis |
|---|---|
| `to_dict() -> Dictionary` | Serializace (cache, ruční úpravy `interior.manual_plan`, editor). |
| `room_at(level: int, p: Vector2) -> Room` | Místnost na daném místě (rámec) v podlaží, nebo null. |

#### InteriorPlanner ← `RefCounted`

`world/buildings/interior/interior_planner.gd` · 2490 ř.

Plánovač interiéru (Etapa E, BUILDING_STUDIO §5.2): ze skutečných omezení budovy vyrobí `InteriorPlan`. 1. Rámec podél nejdelší hrany, půdorys a otvory fasády (okna, dveře) v rámci. 2. Komunikační jádro: pás přes celou hloubku domu u hlavního vchodu se schodištěm (ramena po celé výšce podlaží, střídají pruhy) a chodbou, která spojuje obě podesty na každém podlaží. 3. Jednotky: počet bytů z RÚIAN (jinak odhad z plochy a archetypu) rozdělený na podlaží; boční části domu vlevo a vpravo od jádra, při víc bytech na stranu společná chodba podél fasády u vchodu. 4. Dispozice jednotky: předsíň podél přístupu, zbytek se krájí na místnosti řezy mimo okna (příčka nikdy nedosedne na okno ani dveře). Obytné místnosti dostanou úseky s okny, koupelna a WC úseky bez oken. 5. Dveře mezi místností a předsíní / jádrem, validace (dostupnost, okna). Při neúspěchu jiný seed (max 4×), pak null → volající použije jednoduchý `InteriorGenerator`. Čistá funkce (vlákna OK), deterministická podle seedu.

| Veřejná funkce | Popis |
|---|---|
| `static plan(input: PlanInput) -> InteriorPlan` | Naplánuje interiér. Vrátí null, když budova dispozici nemá (hala, kůlna) nebo se nepodařila. |
| `static attic_headroom_ok(p: InteriorPlan, attic_height: float, floor_height: float) -> bool` | Vejde se hráč (1,85 m) nad poslední rameno při výstupu na půdu? Střecha přibližně: výška roste od obvodu půdorysu se sklonem daným výškou hřebene a polovinou hloubky (konzervativní i pro valbu a štít). |
| `static add_basement(p: InteriorPlan, floor_y: float, height: float, rng: RandomNumberGenerator) -> bool` | Přidá sklep (podlaží −1): schodiště ze stejného místa jako ostatní ramena, kolem něj sklepní kóje / místnosti. Vrátí false, když je schodiště moc blízko obvodových zdí (díra v terénu by nesahala až k němu). |
| `static add_attic(p: InteriorPlan, y: float, height: float, habitable: bool = false) -> void` | Přidá půdu jako další podlaží (jedna místnost přes celý hlavní obdélník; schodiště končí v ní). |

#### InteriorReachability ← `RefCounted`

`world/buildings/interior/interior_reachability.gd` · 431 ř.

Analýza průchodnosti interiéru (Interiérové studio, ADR-117): dostane se hráč ze vstupních dveří do všech místností? Mřížka po podlažích v rámci plánu (`InteriorPlan`): obvod (půdorys), příčky s otvory dveří a kusy nábytku s kolizí jsou překážky; volné buňky s odstupem poloměru hráče jsou průchozí. Záplava začíná u venkovních dveří, mezi podlažími vede přes schodišťový prostor. Čistá data – běží ve vlákně.

| Veřejná funkce | Popis |
|---|---|
| `static analyze(plan: InteriorPlan, doors: Array[Transform3D]) -> Result` | Analyzuje plán. `doors` = venkovní dveře (`BuildingGeometry.door_transforms`, lokální souřadnice). |

#### InteriorRooms ← `RefCounted`

`world/buildings/interior/interior_rooms.gd` · 351 ř.

Úprava typů místností po plánování (ADR-045): provozovny podle OSM bodu v domě (hospoda, bar, herna, restaurace, kavárna, druhy obchodů, banka, pošta…), policie (cely, kanceláře), nemocnice (pokoje), úřady, hasičárna (garáž) a logika bytů (koupelna a WC ne do ulice v přízemí – prohodí se s pokojem bytu). Čistá funkce nad `InteriorPlan` (vlákna OK).

| Veřejná funkce | Popis |
|---|---|
| `static refine(plan: InteriorPlan, archetype: StringName, poi: String, entrance: Vector2) -> void` | `poi` = typ provozovny z OSM ("" = žádná), `entrance` = bod vchodu v lokálních XZ budovy. |

#### InteriorSections ← `RefCounted`

`world/buildings/interior/interior_sections.gd` · 172 ř.

Sekce dlouhých bytových domů (ADR-072): každý vchod má vlastní schodiště a byty jen kolem něj (jako paneláky a řadové bytové domy). Půdorys se rozřízne napříč mezi vchody, každá sekce se naplánuje samostatně (`InteriorPlanner` se společným rámcem budovy) a postaví (`InteriorBuilder`); výsledné plány se sloučí do jednoho (místnosti, příčky, dveře, díly schodišť), mezi sekcemi je plná dělicí zeď. Čistá funkce (vlákna OK).

#### InteriorSurfaces ← `RefCounted`

`world/buildings/interior/interior_surfaces.gd` · 268 ř.

Povrchy interiéru podle místností (ADR-045): podlaha každé místnosti (prkna, parkety, linoleum, dlažba, obklad, koberec, beton) a stěny (malba, tapety, obklad) z `data/definitions/buildings/interior_surfaces.json`. Vzor se předává v alfě barvy vrcholů (a = 1 − vzor / 20) a kreslí ho shader interiéru (ps1_surface). Čistá funkce nad `BuildingGeometry` a `InteriorPlan` (vlákna OK po `ensure_loaded`).

| Veřejná funkce | Popis |
|---|---|
| `static ensure_loaded() -> void` |  |
| `static register_textures() -> void` | Zaregistruje textury vzorů do pole textur nábytku (volá `FurnitureLibrary.ensure_loaded` na hlavním vlákně před sestavením pole). Vrstvy pak čte `apply` ve vláknech. |
| `static pick(room_type: String, key: String, era: String, room_seed: int) -> Color` | Barva (s vzorem v alfě) pro místnost: `key` "walls" \| "floors". |
| `static apply(geometry: BuildingGeometry, plan: InteriorPlan, era: String) -> void` | Podlahy místností a obarvení stěn podle místnosti, ke které líc patří. |
| `static apply_textures(builder: MeshArraysBuilder) -> void` | Vzory s texturou (ADR-069): vrchol dostane vrstvu pole textur (UV2.x), UV v dlaždicích textury a alfa 1 (procedurální vzor shaderu se pak nekreslí). Barva vrcholu texturu tónuje. Vzor 0 (malba) = alfa 1. |

#### LampToggle ← `StaticBody3D`

`world/buildings/interior/lamp_toggle.gd` · 29 ř.

Interakce stolní / stojací lampy (ADR-051): F lampu rozsvítí nebo zhasne.

| Veřejná funkce | Popis |
|---|---|
| `setup(lamp: InteriorLight, size: Vector3) -> void` |  |

#### LightSwitch ← `StaticBody3D`

`world/buildings/interior/light_switch.gd` · 44 ř.

Vypínač na zdi u dveří místnosti (ADR-051): F přepne všechna stropní světla místnosti.

| Veřejná funkce | Popis |
|---|---|
| `setup(room_lights: Array[InteriorLight]) -> void` |  |

#### Typology ← `RefCounted`

`world/buildings/interior/typology.gd` · 195 ř.

Typologie budovy (Etapa E3, ADR-035): pravidla dispozice a vybavení podle druhu domu (měšťanský dům, pavlač, činžák, panelák, rodinné domy podle doby…). Katalog `data/definitions/buildings/typologies/`. Načte se jednou na hlavním vlákně (`ensure_loaded`), výběr (`select`) je bezpečný ve vláknech.

| Veřejná funkce | Popis |
|---|---|
| `static ensure_loaded() -> void` | Načte katalog (hlavní vlákno). |
| `static apply_overrides(changes: Dictionary) -> void` | Použije přepisy typologií ({id: dict \| null}); předchozí přepisy se zahodí. Jen hlavní vlákno – seznam se vymění celý, vlákna dočtou starý. |
| `static all_dicts() -> Dictionary` | Slovníky všech typologií (s přepisy) podle id – pro editor. |
| `static base_dict(typology_id: String) -> Dictionary` | Původní slovník typologie z katalogu ({} = přidaná přepisem). |
| `to_dict() -> Dictionary` | Zpět na slovník (stejný formát jako soubor katalogu). |
| `static select(data: BuildingData, archetype_id: StringName, levels: int, depth: float = -1.0) -> Typology` | Vybere typologii pro budovu (vlákna OK). `depth` = hloubka hlavního obdélníku (m), −1 = neznámá. |
| `program_for(area: float) -> Array[StringName]` | Program bytu podle plochy (prázdné pole = výchozí program plánovače). |

#### WalkCheck ← `RefCounted`

`world/buildings/interior/walk_check.gd` · 348 ř.

Kontrola průchodnosti místnosti při rozmisťování nábytku (ADR-066). Mřížka 10 cm přes obdélníky místnosti (rámec plánu), překážky = okolí místnosti a kusy s kolizí. Pochozí buňka je dál než poloměr hráče od překážky. Přístupové body (dveře, schodiště, přední strany kontejnerů) musí zůstat vzájemně dosažitelné – kus, který by průchod přerušil, se nepostaví. Čistá data, bezpečné ve vláknech.

| Veřejná funkce | Popis |
|---|---|
| `add_access(p: Vector2) -> void` | Přidá přístupový bod (dveře, schodiště); hlídá se, jen když je dosažitelný v prázdné místnosti. |
| `finish_setup() -> void` | Po přidání všech dveří: zjistí, které body jsou v prázdné místnosti propojené s prvním dosažitelným. |
| `try_place(rect: Rect2, access: Vector2 = Vector2(NAN, NAN)) -> bool` | Smí stát kus s obdélníkem `rect` (rámec)? `access` = přístupový bod kusu (kontejner), nebo NAN. Při úspěchu se kus zapíše do mřížky. Přírůstkově (ADR-107): kus ubere jen pochozí buňky ve svém okolí; když sousední dosažitelné buňky zůstanou propojené v okně kolem kusu, průchod se nepřerušil a celá místnost se nepřepočítává. Jinak úplné zaplavení. |

### `world/buildings/spec/`

*Kanonický popis budovy ve vrstvách L0 (pipeline) ⊕ L1 (snímky) ⊕ L2 (ruční úpravy), ADR-024,*

#### BuildingSpec ← `RefCounted`

`world/buildings/spec/building_spec.gd` · 318 ř.

BuildingSpec v2 – kanonický popis budovy (ADR-024, docs/BUILDING_STUDIO.md §4) jako slovník z JSON. Statické čisté funkce (bezpečné ve vláknech): skládání vrstev L0/L1/L2, převod starých dat a převod specifikace na `BuildingData` pro stávající generátor. Zrcadlo Pythonu tools/building_studio/studio/{spec,migrate}.py – obě strany testují stejné fixtures (tests/fixtures/building_spec, tests/tools/spec_tests.tscn).

| Veřejná funkce | Popis |
|---|---|
| `static merge(base: Dictionary, over: Dictionary) -> Dictionary` | Nová specifikace: `over` přes `base`. Slovníky rekurzivně, seznamy a hodnoty se nahrazují celé, null maže klíč, `locks` se nahrazuje celé. Vstupy se nemění. |
| `static compose(layers: Array[Dictionary]) -> Dictionary` | Složí vrstvy v pořadí (L0, L1, L2 …); prázdné vrstvy přeskočí. Výsledek nese `layers` (ladění). |
| `static from_legacy_record(entry: Dictionary) -> Dictionary` | Starý záznam budovy (`buildings_{x}_{z}.json`) → L0 (bez fasád; ty přidává pipeline krok building_spec). |
| `static from_legacy_overrides(building_id: String, o: Dictionary) -> Dictionary` | Starý blok úprav budovy (docs/OVERRIDES.md) → L2. Stejné podmínky jako dřívější BuildingData._apply_overrides. |
| `static to_building_data(spec: Dictionary) -> BuildingData` | Složená specifikace → `BuildingData` pro stávající generátor. Vrátí null pro neplatný půdorys. Výsledek je shodný s `BuildingData.from_dict` pro stejná data (test spec_tests.tscn). |

#### SpecLoader ← `RefCounted`

`world/buildings/spec/spec_loader.gd` · 115 ř.

Načítání a skládání vrstev BuildingSpec v2 (ADR-024): L0 (pipeline, `spec_{x}_{z}.json` nebo převod starého `buildings_{x}_{z}.json`) ⊕ L1 (analýza snímků, `<region>/studio/imagery_{x}_{z}.json`) ⊕ staré overrides (`SiteOverrides`) ⊕ L2 (`res://data/overrides/buildings/<id>.json`, Building Studio). `ensure_loaded` se volá jednou z hlavního vlákna; potom je vše jen ke čtení (vlákna streameru).

| Veřejná funkce | Popis |
|---|---|
| `static ensure_loaded() -> void` | Načte ruční vrstvy L2 (opakované volání nic nedělá). Volá i `SiteOverrides.ensure_loaded`. |
| `static manual_layer(id: String) -> Dictionary` | Ruční vrstva L2 budovy (prázdná = žádná). |
| `static spec_path_for(buildings_path: String) -> String` | Cesta ke specifikacím L0 chunku vedle starého souboru budov (nemusí existovat). |
| `static imagery_path_for(buildings_path: String) -> String` | Cesta k vrstvě L1 chunku: `<region>/studio/imagery_{x}_{z}.json` (nemusí existovat). |
| `static load_chunk_l0(buildings_path: String) -> Array[Dictionary]` | Vrstvy L0 všech budov chunku: ze `spec_*.json`, jinak převodem starého souboru. Čte disk – ve vlákně. |
| `static load_chunk_l1(buildings_path: String) -> Dictionary` | Vrstva L1 chunku: ID → slovník (prázdné, když soubor není). Čte disk – ve vlákně. |
| `static compose(l0: Dictionary, l1: Dictionary = {}) -> Dictionary` | Složená specifikace budovy: L0 ⊕ L1 ⊕ staré overrides ⊕ L2. |

### `world/edits/`

*Ruční úpravy mapy z editoru (ADR-116, `docs/MAP_EDITOR.md`) – vrstvy v `data/edits/<vrstva>/`.*

#### EditStreamer ← `Node3D`

`world/edits/edit_streamer.gd` · 235 ř.

Objekty z vrstev editoru mapy ve světě (ADR-116): po chuncích 256 m kolem cíle streamingu, jeden MultiMesh na model a chunk, jedno StaticBody3D s tvary kolize na chunk. Stejný uzel používá hra i editor; editor po změně volá `refresh_chunk`. Vypíná se přes `WorldConfig.System.MAP_EDITS`.

**Exportované vlastnosti:** `target: Node3D`; `build_budget_ms: float` – Nejvýš tolik ms za snímek na stavbu chunků (první upečení modelu se do rozpočtu počítá celé).; `missing_color: Color` – Barva náhradního kvádru, když model chybí.

| Veřejná funkce | Popis |
|---|---|
| `refresh_chunk(coord: Vector2i) -> void` | Přestaví chunk v příštím snímku. |
| `refresh_at(world_position: Vector3) -> void` | Přestaví chunky všech daných objektů (záznamy nebo pozice). |
| `refresh_all() -> void` |  |
| `bounds_of(uid: String) -> Array` | Transformace a obálka modelu načteného objektu; prázdné pole = není načtený. |
| `pick(from: Vector3, direction: Vector3, max_distance: float = 4000.0) -> String` | Nejbližší objekt zasažený paprskem (přesný test obálky v prostoru objektu); "" = nic. |
| `uids_in_circle(center: Vector3, radius: float) -> PackedStringArray` | uid objektů, jejichž střed je v kruhu (x, z, r) mezi načtenými. |
| `get_loaded_object_count() -> int` |  |

#### MapAssetLibrary ← `RefCounted`

`world/edits/map_asset_library.gd` · 270 ř.

Modely pro objekty z editoru mapy (ADR-116): model z projektu (res://….glb/.tscn/.tres) nebo vlastní model z vrstvy (`model:<vrstva>/<id>`, GLB načtený za běhu přes GLTFDocument, funguje i v exportu). Model se upeče do jednoho ArrayMesh s PS1 materiály (jako NatureLibrary) a připraví se tvary kolize podle popisu modelu (models.json: collision box / convex / trimesh / boxes / none, scale, offset, yaw_deg). Jen hlavní vlákno; výsledky jsou v cache.

| Veřejná funkce | Popis |
|---|---|
| `static baked(asset_id: String) -> Baked` | Upečený model (null = nejde načíst). |
| `static invalidate(asset_id: String) -> void` | Zapomene upečený model (po úpravě jeho popisu v editoru). |
| `static is_baked(asset_id: String) -> bool` | Je model už upečený (bez zásahu do disku)? |
| `static instantiate_source(asset_id: String) -> Node` |  |
| `static load_gltf(path: String) -> Node` | GLB/GLTF ze souboru (i mimo res:// a z balíku) přes GLTFDocument. |
| `static bake_node(root: Node, meta: Dictionary) -> Baked` | Upeče strom uzlů do jednoho meshe podle popisu `meta` (scale, offset, yaw_deg, collision, surface). |
| `static collision_shapes(mesh: ArrayMesh, aabb: AABB, collision: Variant) -> Array[Dictionary]` | Tvary kolize podle popisu (`{"type": "box"}` atd.). |

#### MapEditLayer ← `RefCounted`

`world/edits/map_edit_layer.gd` · 609 ř.

Jedna vrstva ručních úprav mapy z editoru (ADR-116): přidané objekty, odebrané procedurální objekty a budovy, úpravy lootu budov a vlastní/upravené modely. Je to delta nad procedurálním světem (stejně jako overrides), takže přežije nové zpracování geodat. Na disku je vrstva složka: Vrstva se čte a mění jen z hlavního vlákna; dotazy z vláken jdou přes `MapEdits` (zámek).

| Veřejná funkce | Popis |
|---|---|
| `static create(directory: String, layer_id: String, layer_title: String) -> MapEditLayer` | Nová prázdná vrstva v `directory`. |
| `static open(directory: String, from_pack: bool) -> MapEditLayer` | Načte vrstvu ze složky; null = složka není vrstva. |
| `static coord_from_name(base_name: String) -> Vector2i` |  |
| `static chunk_of(x: float, z: float) -> Vector2i` |  |
| `static record_transform(record: Dictionary) -> Transform3D` | Transformace ze záznamu objektu. |
| `static with_transform(record: Dictionary, position: Vector3, rotation_deg: Vector3, scale: Vector3) -> Dictionary` | Zapíše polohu/natočení/měřítko do záznamu (kopie). |
| `static record_position(record: Dictionary) -> Vector3` |  |
| `static record_rotation(record: Dictionary) -> Vector3` |  |
| `static record_scale(record: Dictionary) -> Vector3` |  |
| `new_uid() -> String` | Nové jedinečné ID objektu. |
| `put_object(record: Dictionary) -> Vector2i` | Vloží nebo nahradí objekt (záznam musí mít uid). |
| `remove_object(uid: String) -> Vector2i` |  |
| `get_object(uid: String) -> Dictionary` |  |
| `objects_in_chunk(coord: Vector2i) -> Array[Dictionary]` |  |
| `add_removal(record: Dictionary) -> void` | Přidá odebrání (volá `MapEdits` pod zámkem). Odebrání se indexuje do všech chunků, kterých se kruh dotýká. |
| `erase_removal(record: Dictionary) -> void` |  |
| `static removal_chunks(record: Dictionary) -> Array[Vector2i]` | Chunky, do kterých odebrání zasahuje. |
| `set_loot(building_id: String, record: Dictionary) -> void` |  |
| `set_model(model_id: String, record: Dictionary) -> void` |  |
| `model_file_path(file_name: String) -> String` | Cesta k souboru vlastního modelu (models/<soubor>). |
| `is_dirty() -> bool` |  |
| `set_roads(document: Dictionary) -> void` | Nahradí úpravy silnic (celý dokument). Volá `MapEdits` pod zámkem. |
| `set_interior(document: Dictionary) -> void` | Nahradí přepisy pravidel interiérů (celý dokument). Volá `MapEdits`. |
| `set_water(document: Dictionary) -> void` | Nahradí úpravy vody (celý dokument). Volá `MapEdits` pod zámkem. |
| `set_terrain(coord: Vector2i, values: PackedFloat32Array) -> void` | Úprava výšek chunku (prázdné pole = žádná). Volá `MapEdits` pod zámkem. |
| `set_building(building_id: String, record: Dictionary) -> void` | Posun budovy ({} = žádný). Volá `MapEdits` pod zámkem. |
| `paint_image(coord: Vector2i, create_missing: bool) -> Image` | Malba chunku (null = žádná); `create` = založit prázdnou. |
| `set_paint(coord: Vector2i, image: Image) -> void` | Nahradí malbu chunku (null = smazat). |
| `mark_paint_dirty(coord: Vector2i) -> void` |  |
| `mark_meta_dirty() -> void` |  |
| `save() -> Error` | Uloží změněné soubory. Vrací chybu prvního neúspěšného zápisu. |
| `export_zip(zip_path: String) -> Error` | Zabalí vrstvu do ZIP balíku modu: uvnitř cesty data/edits/<id>/…, takže ho hra připojí z data/packs. |

#### MapEdits ← `RefCounted`

`world/edits/map_edits.gd` · 753 ř.

Všechny vrstvy ručních úprav mapy (ADR-116) a dotazy na ně pro hru i editor. Vrstvy se hledají v `res://data/edits/<id>/` (projekt i připojené balíky modů z data/packs) a ve složce pracovního prostoru editoru vedle spustitelného souboru (exportovaná hra / mod tools). Načítá se jednou z hlavního vlákna (`ensure_loaded`). Dotazy na odebrání (`is_removed`, `is_building_removed`) jsou bezpečné z vláken generátorů (zámek), editor mění data jen přes tuto třídu.

| Veřejná funkce | Popis |
|---|---|
| `static ensure_loaded() -> void` | Načte vrstvy (opakované volání nic nedělá). |
| `static reload() -> void` | Zahodí načtená data a načte vrstvy znovu (editor po importu modu). |
| `static is_enabled() -> bool` |  |
| `static layers() -> Array[MapEditLayer]` |  |
| `static writable_root() -> String` | Složka, kam editor ukládá nové vrstvy: v Godot editoru přímo projekt, v exportu pracovní prostor. |
| `static disk_path(path: String) -> String` | res://… → absolutní cesta na disku (v Godot editoru); jiné cesty beze změny. |
| `static workspace_dir() -> String` | Pracovní prostor exportované hry (prázdné v Godot editoru). |
| `static workspace_edits_dir() -> String` |  |
| `static is_writable_dir(directory: String) -> bool` | Leží složka skutečně na disku (ne jen v připojeném balíku) a dá se do ní psát? |
| `static active_layer() -> MapEditLayer` | Vrstva, do které editor zapisuje (vytvoří výchozí, když žádná zapisovatelná není). |
| `static set_active_layer(layer: MapEditLayer) -> void` |  |
| `static find_layer(layer_id: String) -> MapEditLayer` |  |
| `static create_layer(layer_id: String, layer_title: String) -> MapEditLayer` | Nová zapisovatelná vrstva (zatím jen v paměti, na disk ji zapíše `MapEditLayer.save`). |
| `static objects_in_chunk(coord: Vector2i) -> Array[Dictionary]` | Objekty všech vrstev v chunku. |
| `static layer_of(uid: String) -> MapEditLayer` | Vrstva, která objekt obsahuje (nebo null). |
| `static is_removed(kind: String, x: float, z: float) -> bool` | Má se procedurální objekt druhu `kind` na x/z vynechat? Bezpečné z vláken. |
| `static is_building_removed(id: String) -> bool` | Byla budova `id` v editoru odstraněna? Bezpečné z vláken. |
| `static add_removal(layer: MapEditLayer, record: Dictionary) -> void` | Přidá odebrání do vrstvy (pod zámkem, kvůli vláknům generátorů). |
| `static erase_removal(layer: MapEditLayer, record: Dictionary) -> void` |  |
| `static removals_near(x: float, z: float, radius: float) -> Array[Array]` | Odebrání do vzdálenosti `radius` od bodu (pro vykreslení v editoru) jako dvojice [vrstva, záznam]. |
| `static loot_for(building_id: String) -> Dictionary` | Úprava lootu budovy (pozdější vrstva má přednost; prázdné = procedurální loot). |
| `static model(asset_id: String) -> Dictionary` | Popis modelu (vlastní model nebo úprava modelu z projektu); prázdný slovník = výchozí. |
| `static model_layer(asset_id: String) -> MapEditLayer` | Vrstva, ve které je popis modelu (kvůli cestě k souboru vlastního modelu). |
| `static custom_models() -> Dictionary` | Vlastní modely všech vrstev: ID → popis. |
| `static has_unsaved() -> bool` | Je něco neuloženého? |
| `static save_all() -> Error` | Uloží všechny zapisovatelné vrstvy se změnami. |
| `static interior_rules() -> Dictionary` | Sloučené přepisy pravidel interiérů ze všech vrstev (pozdější vrstva přepíše dřívější po klíčích); hodnota null = položka odebraná. Prázdné, když jsou úpravy vypnuté. |
| `static set_interior_rules(layer: MapEditLayer, document: Dictionary) -> void` | Nahradí přepisy pravidel interiérů ve vrstvě (uloží se s `save_all`). |
| `static merged_paint(coord: Vector2i) -> Image` | Sloučená malba chunku ze všech vrstev (pozdější vrstva má přednost); null = nic. Hlavní vlákno. |
| `static paint_class_at(x: float, z: float) -> int` | Namalovaná třída povrchu v bodě; -1 = nenamalováno. |
| `static apply_paint_to(image: Image, origin: Vector2, res: float, area: Rect2 = Rect2()) -> void` | Promítne malbu do mapy využití území `image` (R = třída) s počátkem `origin` a rozlišením `res`. `area` = jen tato oblast (prázdná = celá mapa). Hlavní vlákno. |
| `static building_move(building_id: String) -> Dictionary` | Posun budovy {dx, dy, dz, yaw, pivot} (pozdější vrstva má přednost); {} = na původním místě. Bezpečné z vláken. |
| `static set_building_move(layer: MapEditLayer, building_id: String, record: Dictionary) -> void` |  |
| `static apply_building_move(data: BuildingData) -> void` | Posune a otočí data budovy podle editoru (půdorys, střechy, věže, výšky). Volá se ve vláknu generátoru. |
| `static footprint_center(footprint: PackedVector2Array) -> Vector2` | Střed obálky půdorysu. |
| `static terrain_delta(coord: Vector2i) -> PackedFloat32Array` | Součet úprav výšek všech vrstev pro chunk (prázdné = žádná). Bezpečné z vláken. |
| `static set_terrain_delta(layer: MapEditLayer, coord: Vector2i, values: PackedFloat32Array) -> void` | Nastaví úpravu výšek chunku ve vrstvě (pod zámkem; pole se nesdílí s vlákny, Packed pole se kopírují). |
| `static apply_terrain(tile: TerrainTileData) -> void` | Přičte úpravy výšek k načtené dlaždici terénu (volá poskytovatel terénu ve vlákně). |
| `static sample_grid(values: PackedFloat32Array, fx: float, fz: float) -> float` | Bilineární vzorek mřížky TERRAIN_SIZE² (souřadnice ve vzorcích). |
| `static water_key(points: Array) -> String` | Stabilní klíč vodní plochy z dat (první bod a počet bodů obrysu). |
| `static is_water_removed(key: String) -> bool` | Byla plocha z dat v editoru odebrána (nebo nahrazena upraveným obrysem)? Bezpečné z vláken. |
| `static water_areas() -> Array[Dictionary]` | Vlastní vodní plochy všech vrstev (kopie): [{uid, points}]. Bezpečné z vláken. |
| `static set_water(layer: MapEditLayer, document: Dictionary) -> void` |  |
| `static road_key(line: Dictionary) -> String` | Klíč linie z dat (zdroj a první bod kusu v chunku). |
| `static is_road_removed(key: String) -> bool` | Byla linie z dat v editoru odebrána (nebo nahrazena)? Bezpečné z vláken. |
| `static road_lines_in(coord: Vector2i) -> Array` | Vlastní linie silnic, jejichž první bod leží v chunku (kopie s „edit_uid“). Bezpečné z vláken. |
| `static road_chunks() -> Dictionary` | Chunky s vlastními liniemi silnic. |
| `static set_roads(layer: MapEditLayer, document: Dictionary) -> void` |  |

### `world/environment/`

*Roční období a sníh (ADR-097): `SeasonController` (datum → podzim, opad, teplota, sněhová pokrývka; globální*

#### SeasonController ← `Node`

`world/environment/season_controller.gd` · 183 ř.

Roční období a sníh podle data (ADR-097). Z herního data (GameClock survival vrstvy, jinak systémové datum) spočítá podzimní zbarvení listí, opad listnatých stromů a teplotu (klimatický průměr Benešova n. Pl. + odchylka počasí GameDaylight + denní chod). Za mrazu se srážky mění ve sněžení: přibývá sněhová pokrývka (střechy, silnice, tráva, terén), za oblevy taje. Hodnoty předává shaderům globálními parametry `season_autumn`, `season_bare`, `snow_cover` a `snow_depth`; při sněžení řídí `SnowFall`. Ladění: `-- --season-date 2021-01-15` (datum), `-- --snow 0.8` (pevná pokrývka), `-- --snowfall 1` (pevné sněžení).

| Veřejná funkce | Popis |
|---|---|
| `static ensure(parent: Node) -> void` | Jediná instance ve scéně (přidá ji streamer budov). |

#### SnowFall ← `GPUParticles3D`

`world/environment/snow_fall.gd` · 65 ř.

Sněžení (ADR-097): jeden GPU emitor vloček kolem kamery (krabice 2·RADIUS_M, pomalý pád, poletování turbulencí), hustota podle `intensity` přes amount_ratio. Pod střechou (paprsek nahoru) se vypne. Bez kolizí a stínů.

### `world/lighting/`

*Noční osvětlení světa (ADR-094): `NightLights` (míra noci × elektřina pro materiály oken a lamp),*

#### NightLights ← `Node`

`world/lighting/night_lights.gd` · 120 ř.

Noční osvětlení světa (ADR-094): z výšky a směru slunce spočítá míru noci, vynásobí ji stavem elektřiny (`InteriorLight.power_on` – výpadky nastavuje survival vrstva) a předá ji registrovaným materiálům (rozsvícená okna domů, záře lamp) jako parametr `night_glow`. Podíl rozsvícených oken klesá od večera (slunce na západě) k hluboké noci (sever) a k ránu (východ) zase mírně stoupá. Slunce hledá ve scéně jako `InteriorAmbient` (první DirectionalLight3D, směr a viditelnost řídí GameDaylight). Ladění: argument `-- --night 1` vynutí noc (screenshoty).

| Veřejná funkce | Popis |
|---|---|
| `static ensure(parent: Node) -> void` | Jediná instance ve scéně: přidá ji první streamer, který ji potřebuje (budovy, props). |
| `static register(material: ShaderMaterial) -> void` | Materiál s parametrem `night_glow` (a u oken `window_lit_fraction`) dostane noční hodnoty. |
| `static find_sun(tree: SceneTree) -> DirectionalLight3D` | Slunce scény: `sun` z GameDaylight survival vrstvy, jinak první DirectionalLight3D, který není měsíc (GameDaylight přidává „Moonlight“ – za úplňku by jinak interiéry svítily a okna ne). |

#### StreetLights ← `Node3D`

`world/lighting/street_lights.gd` · 119 ř.

Pouliční lampy v noci (ADR-094): každá hlava lampy dostane záři (billboard v MultiMeshi chunku, vidět zdálky), skutečné světlo (OmniLight3D bez stínů) mají jen lampy nejblíž kameře z malého fondu – kužel světla na zem kolem hráče bez stovek světel. Hlava má svítící plochu jako rozsvícené okno. Svítí jen v noci a s elektřinou. Polohy hlav registruje `PropStreamer` po chuncích (`add_chunk`); s uvolněním chunku zmizí.

| Veřejná funkce | Popis |
|---|---|
| `static add_chunk(root: Node3D, heads: PackedVector3Array) -> void` | Přidá záře lamp chunku pod `root` a zaregistruje polohy pro skutečná světla. |

### `world/props/`

*Kontextové props (lampy, ploty, auta, lavičky). Fáze 6.*

#### BenchPlacer ← `Node3D`

`world/props/bench_placer.gd` · 191 ř.

Lavičky chunku usazené na terén a natočené k ulici (uživatel 2026-11-07: lavičky visely nad terénem, stály napříč obrubníkem a byly natočené náhodně). Po načtení kolize terénu a silnic (opakované pokusy) změří paprsky výšku pod rohy lavičky a usadí ji na nejnižší z nich (nohy mírně do svahu, nikdy ve vzduchu). Je-li do BENCH_ROAD_SEARCH_M asfalt, otočí lavičku sedákem k silnici; stojí-li napříč obrubníkem (rozdíl výšek rohů), posune ji od silnice. Mesh: model z ExteriorLibrary (zadní opěradlo zjištěné z modelu), jinak kvádry.

| Veřejná funkce | Popis |
|---|---|
| `static place(root: Node3D, benches: Array[Transform3D], bench_parts: Array[Array], collide: Vector3) -> void` | Vytvoří umisťovač pod `root`; usadí se sám, až bude terén. |
| `static model_fix(mesh: Mesh) -> Basis` | Korekce natočení modelu: délka lavičky podél X a opěradlo na −Z (sedák k +Z). |

#### ClockFace ← `Node3D`

`world/props/clock_face.gd` · 101 ř.

Ciferník věžních hodin: bílá deska s tmavým okrajem a 12 značkami, hodinová a minutová ručička ukazují čas dodaného rozhraní; bez něj systémový čas. Lokální +Z = ven.

| Veřejná funkce | Popis |
|---|---|
| `setup(face_radius: float) -> void` | Vytvoří ciferník o poloměru `face_radius` (m). |

#### ExteriorConfig ← `Resource`

`world/props/exterior_config.gd` · 14 ř.

Ladění variant karoserie a importu venkovních předmětů.

**Exportované vlastnosti:** `enabled: bool`; `catalog_path: String`; `parked_car_height: float`; `grass_height: float`; `paints: PackedColorArray`; `render_small_street_details: bool` – Drobné uliční dekorace jsou vypnuté včetně svých kolizí a interakčních záznamů.; `small_street_detail_kinds: PackedStringArray`

#### ExteriorLibrary ← `RefCounted`

`world/props/exterior_library.gd` · 107 ř.

Sdílené venkovní modely a deterministické barvy, bez změny poloh a interakcí.

| Veřejná funkce | Popis |
|---|---|
| `static ensure_loaded() -> void` | Jednou načte statické modely na hlavním vlákně. Vlákna už čtou pouze indexy. |
| `static paint_at(position: Vector3) -> Color` | Barvu volí stabilně z polohy; streaming ji nemění. |
| `static paint_material(texture: Texture2D, color: Color, instanced: bool = false) -> ShaderMaterial` | Nezávislý materiál karoserie pro řiditelné auto nebo MultiMesh. |
| `static add_parked_batch(parent: Node3D, transforms: Array[Transform3D]) -> void` | Zaparkovaná auta pro landmarky: jeden MultiMesh na model, barva po instanci. |
| `static is_hidden_detail(kind: String) -> bool` | Vypnuté drobnosti nevytvářejí neviditelné překážky ani prázdné cíle interakcí. |

#### LandmarkStreamer ← `Node3D`

`world/props/landmark_streamer.gd` · 511 ř.

Dominanty a městské vybavení z `data/processed/landmarks/landmarks.json` (krok pipeline 'landmarks'): mariánský/morový sloup, kalvárie, kříže, pomníky, tovární komíny, stožáry, vyhlídky, věže, vodojem, zříceniny (zdi s rozbitou korunou), zahradní zdi, čerpací stanice, parkoviště (čáry + auta), koše, květináče. Geometrie chunku se staví ve `WorkerThreadPool` (ProcGeo → MeshArraysBuilder), kolize pro pevné objekty.

**Exportované vlastnosti:** `target: Node3D`; `max_concurrent_jobs: int`

| Veřejná funkce | Popis |
|---|---|
| `static parse_file(path: String) -> Dictionary` | Načte landmarks.json jednoho regionu (ve vlákně): chunk → záznam. |
| `static build_object(job: ChunkJob, o: Dictionary) -> void` |  |
| `static build_wall(builder: MeshArraysBuilder, raw: Array, height: float, thickness: float, color: Color) -> void` | Zeď podél polyline [[x, y, z], …] (výška `height` nad terénem, tloušťka `thickness`). |
| `static build_ruin(builder: MeshArraysBuilder, r: Dictionary) -> void` | Zřícenina: zdi po obvodu s rozbitou korunou a mezerami (hrad vyšší a silnější zdi). |
| `static build_parking(job: ChunkJob, p: Dictionary) -> void` | Parkoviště: bílé čáry mezi stáními a zaparkovaná auta. |
| `stream_progress(at: Vector3, radius: int) -> float` | Připravenost dominant a městského vybavení kolem bodu (ADR-095). |
| `stream_label() -> String` |  |

#### OverrideStreamer ← `Node3D`

`world/props/override_streamer.gd` · 831 ř.

Objekty z ručních úprav míst (`SiteOverrides`, `data/overrides/*.json`): opěrné zdi, ploty, živé ploty, dopravní značky, sloupy elektriky s dráty, lampy, nákladní a osobní auta, popelnice, cypřiše, lešení, obecné kvádry. Výška terénu se zjišťuje paprskem (ignoruje budovy), proto se místo staví, až je pod ním načtená kolize terénu. Formát objektů viz docs/OVERRIDES.md.

**Exportované vlastnosti:** `target: Node3D`

| Veřejná funkce | Popis |
|---|---|
| `get_built_count() -> int` | Počet postavených míst (ladění). |

#### ProcGeo ← `RefCounted`

`world/props/proc_geo.gd` · 94 ř.

Procedurální tvary do `MeshArraysBuilder` (čisté funkce, bezpečné ve vlákně): kvádr s natočením, (komolý) válec, rotační těleso z profilu (cibulové báně, sloupy), jehlan. Barvu bere z builder.color.

| Veřejná funkce | Popis |
|---|---|
| `static box(builder: MeshArraysBuilder, base: Vector3, size: Vector3, yaw: float = 0.0, collide: bool = true) -> void` | Kvádr se středem podstavy `base`, rozměry `size` (x šířka, y výška, z hloubka), natočený o `yaw`. |
| `static onion_profile(r: float, h: float) -> PackedVector2Array` | Profil barokní cibulové báně s lucernou a makovicí (výška `h`, poloměr podstavy `r`). |
| `static pyramid(builder: MeshArraysBuilder, base: Vector3, side: float, height: float, yaw: float = 0.0) -> void` | Jehlan se čtvercovou podstavou (strana `side`) a výškou `height`, natočený o `yaw`. |
| `static cross(builder: MeshArraysBuilder, base: Vector3, height: float, yaw: float, thickness: float = 0.08) -> void` | Kříž (svislé břevno + příčné) na `base`, výška `height`. |

#### PropStreamer ← `Node3D`

`world/props/prop_streamer.gd` · 1170 ř.

Kontextové předměty z `data/processed/props/props.json` po chuncích: lampy, zaparkovaná auta, lavičky (MultiMesh, procedurální low-poly tvary) a ploty kolem zahrad (sloupky MultiMesh + latě, s kolizí). Areály a sportoviště (ADR-042): předměty z katalogu `data/definitions/props/site_props.json` (kontejnery, sila, balíky slámy, branky, koše, tribuny, prolézačky…), plochy hřišť s vodorovným značením ("surfaces", "lines") a drátěné ploty ("wire_fences") – vše z kroku pipeline 'sites'. Lampy v noci svítí (`StreetLights`, ADR-094): záře hlav po chuncích, skutečná světla u nejbližších. TODO(phase-7): auta jako interaktivní objekty (loot, alarm), CC0 modely.

**Exportované vlastnosti:** `target: Node3D`

| Veřejná funkce | Popis |
|---|---|
| `static near_line(line: Dictionary, p: Vector2, margin: float) -> bool` | Leží bod blíž než `margin` k okraji silnice / cesty (položka RoadStreamer)? |
| `static part_basis(part: Dictionary) -> Basis` | Natočení dílu z katalogu ("rot" ve stupních). |
| `static parse_file(path: String) -> Dictionary` | Načte props.json jednoho regionu (ve vlákně): chunk → záznam. |
| `is_chunk_ready(coord: Vector2i) -> bool` | Jsou data předmětů regionu daného chunku načtená? |
| `fill_keep_out(coord: Vector2i, segments: Array, _circles: PackedVector3Array, alleys: Array) -> void` | Místa, kam nesmí nové stromy parku (ADR-114): ploty a značení jako úsečky, osy mlatových cest pro aleje. |
| `keep_circles_for(coord: Vector2i) -> PackedVector3Array` | Kruhy (x, z, poloměr) kolem předmětů a povrchů hřišť a cest chunku. |
| `grass_clear_near(center: Vector2, reach: float) -> PackedVector3Array` | Místa bez trávy (x, z, poloměr) v okolí bodu: dětská hřiště (i s přidanými prvky) a záhony. |
| `park_path_points(coord: Vector2i) -> PackedVector2Array` | Středy dílků mlatových cest parků v chunku a jeho sousedech (podle barvy povrchu z pipeline 'sites') – podle nich se pozná park i tam, kde ho mapa využití nemá (parky z OSM). |
| `points_near(center: Vector3, radius: float) -> Array[Dictionary]` | Body předmětů z dat pipeline v okolí (editor mapy – převzetí do vrstvy): [{kind, position, yaw}]. |
| `rebuild_chunk(coord: Vector2i) -> void` | Znovu postaví chunk (editor mapy po odebrání objektů). Běžící úloha chunku se nechá doběhnout. |
| `static merged_chunk(rule: Dictionary, real: Dictionary) -> Dictionary` | Spojí pravidlový chunk props.json se skutečnými body z OSM (streets.json): pravidlové lampy, lavičky a koše v okolí skutečného bodu stejné skupiny se vynechají (REPLACE_RADIUS). Vrací nový slovník (originály beze změny). |
| `nearby_interaction_records(center: Vector3, radius_m: float) -> Array[Dictionary]` | Záznamy skutečně načtených bodů pro interakce, bez vytváření či kopírování geometrie. |
| `stream_progress(at: Vector3, radius: int) -> float` | Připravenost předmětů v ulicích kolem bodu (ADR-095). |
| `stream_label() -> String` |  |

#### SceneryScatter ← `RefCounted`

`world/props/scenery_scatter.gd` · 658 ř.

Obsah ulic, cest a břehů (ADR-111): z linií silnic a vodních toků chunku deterministicky rozmístí to, co v českém městě a krajině Ústecka leží kolem – auta zaparkovaná napůl na chodníku, poklopy kanálů a vpusti, záplaty a praskliny asfaltu, plevel u obrubníků, odpadky, hnízda kontejnerů na tříděný odpad, směrové sloupky u silnic, travnatý pruh a louže na polních cestách, skládky klád, kameny, rákosí, křoví, naplavené dřevo, padlé kmeny a pneumatiky u potoků a řek. Čistě výpočet (běží ve vlákně), bez uzlů scény.

#### SceneryStreamer ← `Node3D`

`world/props/scenery_streamer.gd` · 344 ř.

Streamuje obsah ulic, cest a břehů (`SceneryScatter`, ADR-111): pro chunky kolem hráče spočítá ve vlákně rozmístění a postaví MultiMesh na každý model, jednu síť obtisků a společné kolize. Zaparkovaná auta si z téhož výpočtu bere PropStreamer (má pro ně lak, kolize a interakce). Uzel si zakládá PropStreamer sám.

| Veřejná funkce | Popis |
|---|---|
| `loaded_chunk_count() -> int` |  |
| `build_result(coord: Vector2i, result: SceneryScatter.Result) -> Node3D` | Postaví uzly pro hotový výsledek mimo streamování (náhledy a testy). Vrací kořen chunku. |

#### YardPlanner ← `RefCounted`

`world/props/yard_planner.gd` · 521 ř.

Zahrady u rodinných domů (ADR-087): deterministicky podle ID domu rozmístí na pozemek kůlnu, záhony, skleník, sušák na prádlo, sudy na vodu, ohniště, gril, dětské hřiště (domácnost s dětmi), dříví, kompost, psí boudu, zahradní nábytek a garáž; od dveří k ulici chodníček a u ulice plot s brankou (případně vraty ke garáži) a poštovní schránkou. Pozemek = místa blíž tomuto domu než sousedním, mimo budovy, silnice a vodu (mapa využití území), na mírném svahu. Předměty jsou kusy katalogu nábytku ("place": "yard"), upečou se přes `FurnitureLibrary.bake`. Čistá funkce dat – bezpečné ve vlákně.

| Veřejná funkce | Popis |
|---|---|
| `static has_children(building_id: String) -> bool` | Má domácnost děti? (deterministicky podle ID domu) |
| `static is_yard_house(data: BuildingData) -> bool` | Je budova dům se zahradou? |
| `static plan(houses: Array[BuildingData], obstacles: Array[BuildingData], ground: Ground) -> Array[Dictionary]` | Zahrady domů `houses`; `obstacles` = všechny budovy okolí (i sousedních chunků). |

#### YardStreamer ← `Node3D`

`world/props/yard_streamer.gd` · 280 ř.

Streaming zahrad u rodinných domů (ADR-087) po chuncích: ve vlákně načte budovy chunku a sousedů (jako `BuildingStreamer`), naplánuje zahrady (`YardPlanner`) a upeče je do jednoho meshe s polem textur nábytku (venkovní materiál) + kolize větších kusů. Terén a mapu využití území si vezme od sourozenců ve scéně (ChunkManager.provider, cíl streamování BuildingStreameru), takže se jen přidá jako uzel.

**Exportované vlastnosti:** `target: Node3D`; `max_concurrent_jobs: int`; `radius_chunks: int` – Okruh chunků se zahradami (méně než budovy – drobnosti z dálky nejsou vidět).

| Veřejná funkce | Popis |
|---|---|
| `nearby_interaction_records(center: Vector3, radius_m: float) -> Array[Dictionary]` | Interaktivní zahradní kusy v okruhu (stejný formát jako PropStreamer.nearby_interaction_records). |
| `landuse_at(at: Vector3) -> int` | Třída mapy využití území v bodě (tools/geo_pipeline/steps/landuse_map.py CLASSES), -1 = neznámá. |
| `stream_progress(at: Vector3, radius: int) -> float` | Připravenost zahrad kolem bodu (ADR-095). |
| `stream_label() -> String` |  |

### `world/props/door/`

#### BarricadeSlot ← `Node3D`

`world/props/door/barricade_slot.gd` · 38 ř.

Prkenná barikáda po obou stranách dveří. Stav se ukládá do delty otvoru.

| Veřejná funkce | Popis |
|---|---|
| `set_boards(value: Vector2i) -> void` | Obnoví validní počty a jejich procedurální vizuál. |

#### Door ← `Node3D`

`world/props/door/door.gd` · 342 ř.

Otevíratelné dveře: panty (`hinge`) + panel (AnimatableBody3D) + `Interactable`. Otevírají se směrem od toho, kdo je otevírá. Stavy: zavřeno / otevřeno / zamčeno. TODO(phase-12): ukládání otevření a zamčení dveřního křídla.

**Signály:** `state_changed(new_state: State)`

**Exportované vlastnosti:** `hinge: Node3D`; `interactable: Interactable`; `initial_state: State`; `open_angle_deg: float`; `open_duration_s: float`; `prompt_open: String`; `prompt_close: String`; `prompt_locked: String`; `maximum_health: float`

| Veřejná funkce | Popis |
|---|---|
| `open(from_position: Vector3) -> void` | Otevře dveře směrem od `from_position`. |
| `open_instant(angle_rad: float) -> void` | Otevře bez animace o `angle_rad` (pootevřené dveře v interiéru při načtení). |
| `close() -> void` | Zavře dveře. |
| `lock() -> void` | Zamkne (jen zavřené) dveře. |
| `unlock() -> void` | Odemkne dveře. |
| `barricade_side(from_position: Vector3) -> int` | Určí stranu otvoru ve světových souřadnicích. |
| `get_barricade_boards(side: int) -> int` | Vrátí počet prken na straně otvoru. |
| `is_barricaded() -> bool` | Prkna z libovolné strany blokují otevření. |
| `change_barricade(side: int, change: int) -> bool` | Změní počet prken a uloží deltu otvoru. |
| `damage_barricade(from_position: Vector3, amount: float) -> bool` | Zasáhne nejvrchnější prkno na straně útočníka. |
| `damage_obstacle(from_position: Vector3, amount: float) -> bool` | Zásah nejdřív poškodí barikádu, potom samotné zavřené křídlo. |
| `static from_node(node: Node) -> Door` | Najde dveře nad kolizním tělem nebo komponentou interakce. |

### `world/props/window/`

#### WorldWindow ← `Node3D`

`world/props/window/window.gd` · 356 ř.

Okno: sklo (`glass`) + rámec (AnimatableBody3D) + `Interactable`. Stavy: CLOSED / OPEN / BROKEN / BOARDED. TODO(phase-12): ukládání stavu otevření a zámku okna.

**Signály:** `state_changed(new_state: State)`

**Exportované vlastnosti:** `glass: Node3D`; `frame: Node3D`; `interactable: Interactable`; `initial_state: State`; `open_angle_deg: float`; `open_duration_s: float`; `prompt_open: String`; `prompt_close: String`; `prompt_broken: String`; `prompt_boarded: String`; `maximum_health: float`

| Veřejná funkce | Popis |
|---|---|
| `open(from_position: Vector3) -> void` | Otevře okno směrem od `from_position`. |
| `close() -> void` | Zavře okno. |
| `break_glass() -> void` | Rozbije okno (zlomí sklo). |
| `repair() -> void` | Opraví okno (pouze z rozbitého stavu). |
| `barricade_side(from_position: Vector3) -> int` | Určí stranu otvoru ve světových souřadnicích. |
| `get_barricade_boards(side: int) -> int` | Vrátí počet prken na straně otvoru. |
| `is_barricaded() -> bool` | Prkna z libovolné strany blokují otevření. |
| `change_barricade(side: int, change: int) -> bool` | Změní počet prken a uloží deltu otvoru. |
| `damage_obstacle(from_position: Vector3, amount: float) -> bool` | Zásah poškodí nejprve barikádu, pak samotné sklo/křídlo. |
| `static from_node(node: Node) -> WorldWindow` | Najde okno nad kolizním tělem nebo komponentou interakce. |
| `damage_barricade(from_position: Vector3, amount: float) -> bool` | Poškození barikády (sdílené s Door). |

### `world/roads/`

*Silnice a železnice jako spline meshe, křižovatky. Fáze 4.*

#### RoadGeometry ← `RefCounted`

`world/roads/road_geometry.gd` · 46 ř.

Výstup `RoadMeshBuilder` pro jeden chunk: pole meshů po materiálech, kolize po površích, pražce.

| Veřejná funkce | Popis |
|---|---|
| `get_builder(key: StringName) -> MeshArraysBuilder` | Builder pro materiál. |

#### RoadMeshBuilder ← `RefCounted`

`world/roads/road_mesh_builder.gd` · 794 ř.

Stavba meshů silnic, cest, železnice a potoků z 3D polyline (výstup pipeline, krok 'roads'). Čistý výpočet (bez Nodes) → běží ve WorkerThreadPool. Profily: - silnice: vozovka (+ obrubník 15 cm a chodník, je-li sidewalk_m > 0), okraje se "sukní" do terénu, - cesty/pěšiny: štěrkový pás, - železnice: štěrkové lože s pražci (MultiMesh) a dvěma kolejnicemi, - potoky: vodní pás bez kolize. - křižovatky: plocha z pipeline (category "junction", polygon s výškami) – triangulace, mírně nad vozovkou, - mosty: úseky s indexy v "bridge" mají místo sukně do terénu mostovku (deska 0,8 m) a zábradlí; silnice s "deck_poly" mají mostovku ze souvislé plochy (chunk "decks", krok 'infra', ADR-037), - tunely: úseky s indexy v "tunnel" vedou tubusem (profil "tunnel_profile": půlšířka, stěna, vrchol), - krok 'infra' dál přidává pilíře a opěry ("supports"), portály tunelů, nástupiště s přístřešky a plochy vozovek pod mosty ("surfaces_extra").

| Veřejná funkce | Popis |
|---|---|
| `static build(lines: Array) -> RoadGeometry` | Postaví geometrii pro seznam linií (slovníky z roads.json). |

#### RoadStreamer ← `Node3D`

`world/roads/road_streamer.gd` · 426 ř.

Streaming silnic, železnice a potoků po chuncích z `data/processed/roads/roads.json`. Soubor se načte jednou ve vlákně; meshe chunků se staví ve `WorkerThreadPool`, instanciace s rozpočtem.

**Exportované vlastnosti:** `target: Node3D`; `max_concurrent_jobs: int`; `water_material: Material`

| Veřejná funkce | Popis |
|---|---|
| `static parse_file(path: String) -> Dictionary` | Načte roads.json jednoho regionu (běží ve vlákně): chunk → položky (linie, křižovatky, plochy). |
| `map_lines_at(chunk: Vector2i) -> Array` | Vrací zdrojové linie mapy z již načteného chunku. |
| `is_chunk_ready(coord: Vector2i) -> bool` | Jsou linie regionu daného chunku načtené? |
| `map_chunk_count() -> int` | Počet dostupných zdrojových chunků pro obnovu mapy při streamování. |
| `lines_for(coord: Vector2i) -> Array` | Položky chunku pro stavbu: data bez linií odebraných v editoru mapy + vlastní linie z editoru (ADR-116). |
| `line_near(point: Vector2, max_distance: float) -> Dictionary` | Linie silnice / železnice / potoka nejblíž bodu (editor mapy): {line, coord, distance} nebo {}. |
| `rebuild_chunk(coord: Vector2i) -> void` | Znovu postaví chunk silnic (editor mapy). Běžící úloha chunku se nechá doběhnout. |
| `stream_progress(at: Vector3, radius: int) -> float` | Připravenost silnic kolem bodu (ADR-095). |
| `stream_label() -> String` |  |

### `world/shaders/`

*- `ps1.gdshaderinc` – globální parametry (`ps1_vertex_snap`, `ps1_affine` v project.godot → shader_globals),*

#### PS1Materials ← `RefCounted`

`world/shaders/ps1_materials.gd` · 74 ř.

Továrna materiálů PS1 (ADR-031): `ShaderMaterial` se shaderem ps1_surface místo StandardMaterial3D. Materiály se sdílejí (cache podle klíče) – málo povrchů = málo draw callů a přepnutí stavu.

| Veřejná funkce | Popis |
|---|---|
| `static solid_or_glass(color: Color) -> ShaderMaterial` | Průhledný materiál, když má barva alfu < 1, jinak jednostranný. |
| `static set_emission(material: ShaderMaterial, color: Color, energy: float) -> void` | Svícení (světla aut, okna v noci). |
| `static create_wearable(appearance: ItemAppearance, fallback: Color = Color.WHITE) -> ShaderMaterial` | Materiál skutečného oděvu sdílí barvu a opotřebení mezi postavou a modelem na zemi. |

### `world/streaming/`

*ChunkManager (mřížka 256 m), LOD, floating origin. Fáze 3.*

#### ChunkManager ← `Node3D`

`world/streaming/chunk_manager.gd` · 509 ř.

Streaming světa po chuncích (mřížka `WorldConfigData.chunk_size_m`). Kolem cíle (hráče) udržuje chunky v okruhu `WorldConfigData.load_radius_chunks`: výpočet (načtení dlaždice + stavba polí meshe) běží ve `WorkerThreadPool`, instanciace na hlavním vlákně s rozpočtem `WorldConfigData.max_chunk_build_ms_per_frame` ms. Fronta je řazená podle vzdálenosti a směru pohledu. LOD podle vzdálenosti, kolize jen blízko. TODO(phase-4+): stejným mechanismem streamovat silnice, budovy, vegetaci (vrstvy chunku).

**Exportované vlastnosti:** `config: TerrainConfig`; `target: Node3D` – Cíl streamingu (hráč). Lze nastavit i později přes `set_target`.

| Veřejná funkce | Popis |
|---|---|
| `set_target(new_target: Node3D) -> void` | Nastaví cíl streamingu. |
| `has_collision_at(world_position: Vector3) -> bool` | Synchronně načte chunky v okruhu `radius_chunks` kolem pozice (pro start / loading screen). Má chunk pod danou pozicí zapnutou kolizi? |
| `preload_around(world_position: Vector3, radius_chunks: int = 1) -> void` |  |
| `get_loaded_count() -> int` | Počet načtených chunků. |
| `get_pending_count() -> int` | Počet běžících úloh. |
| `get_far_field() -> TerrainFarField` |  |
| `live_tile(coord: Vector2i) -> TerrainTileData` | Dlaždice načteného chunku v paměti (editor mapy ji při živé úpravě mění na místě); null = chunk není načtený. |
| `rebuild_mesh_live(coord: Vector2i) -> void` | Přestaví jen síť chunku z dlaždice v paměti (bez čtení z disku a bez kolize) – plynulá úprava terénu štětcem. Síť se počítá ve vlákně ze snímku výšek; další změna během výpočtu se zařadí hned po něm. |
| `loaded_coords() -> Array[Vector2i]` | Souřadnice načtených chunků. |
| `refresh_collision(coords: Array[Vector2i]) -> void` | Kolize chunků se postaví znovu postupně (nejbližší první, jedna za snímek) – po dokončení úpravy terénu. |
| `refresh_tiles(coords: Array[Vector2i]) -> void` | Znovu načte a postaví dlaždice terénu (editor mapy po úpravě výšek). |
| `stream_progress(at: Vector3, radius: int) -> float` | Připravenost terénu kolem bodu pro loading screen (ADR-095): dlaždice v okruhu s plným LOD a kolize pod bodem. |
| `stream_label() -> String` |  |

#### StreamPriority ← `RefCounted`

`world/streaming/stream_priority.gd` · 61 ř.

Směr skutečného pohybu cíle a společná priorita streamingu, bez nového autoloadu.

| Veřejná funkce | Popis |
|---|---|
| `update(target: Node3D, delta: float) -> void` | Aktualizuje rychlost z polohy; přepnutí cíle a teleport nepředpovídají falešný směr. |
| `ahead() -> Vector2` | Poloha pro přednačítání s omezeným předstihem, stále uvnitř existujícího okruhu. |
| `chunk_score(coord: Vector2i) -> float` | Aktuální chunk a bezprostřední okolí mají přednost před vzdáleným předstihem. |
| `point_score(point: Vector2) -> float` | Hotové jednotlivé domy vybírá podle vzdálenosti, s mírným předstihem ve směru pohybu. |
| `static footprint_point(footprint: PackedVector2Array, point: Vector2) -> Vector2` | Nejbližší bod obálky reálného půdorysu, včetně velkých domů přes více ulic. |

#### StreamReadiness ← `RefCounted`

`world/streaming/stream_readiness.gd` · 46 ř.

Připravenost okolí hráče pro loading screen (ADR-095). Streamery ve skupině `GROUP` mají `stream_progress(at: Vector3, radius: int) -> float` (podíl hotových chunků 0–1 v okruhu `radius` kolem bodu, 1 = hotovo) a `stream_label() -> String` (česky, pro text načítání). Chunky bez dat se počítají jako hotové; vypnutý systém vrací 1.

| Veřejná funkce | Popis |
|---|---|
| `static coords_around(at: Vector3, radius: int) -> Array[Vector2i]` | Chunky ve čtverci o poloměru `radius` kolem bodu. |
| `static ratio(done: int, total: int) -> float` | Podíl splněných položek (pomocník pro streamery): `done` z `total`, prázdné = hotovo. |
| `static progress(tree: SceneTree, at: Vector3, radius: int) -> Dictionary` | Souhrn za všechny streamery: {"progress": 0–1 (průměr), "ready": bool, "waiting": PackedStringArray}. |

### `world/terrain/`

*TerrainChunk, rozhraní ITerrainProvider, terrain shader. Fáze 3.*

#### LanduseMapLoader ← `RefCounted`

`world/terrain/landuse_map_loader.gd` · 110 ř.

Načte mapu využití území z world_meta.json (terrain.landuse_map) a nastaví ji do terénního materiálu. Mapa regionu se načte jednou a sdílí ji terén, stromy i zahrady (`load_region`); přimíchá se do ní malba povrchu z editoru mapy (`MapEdits.apply_paint_to`, ADR-116). Editor po malbě volá `refresh_area` – obnoví pixely z originálu, znovu přimíchá malbu a aktualizuje texturu terénu. Obrázek se čte přes `RegionIndex.load_png` (bez závislosti na importu editoru, funguje i z balíků).

| Veřejná funkce | Popis |
|---|---|
| `static apply(material: ShaderMaterial, world_meta_path: String) -> bool` | Nastaví mapu do `material`. Vrátí true při úspěchu. |
| `static load_region(logical_meta_path: String) -> Dictionary` | Mapa regionu s přimíchanou malbou (načte se jednou, hlavní vlákno): {image, original, origin, res} nebo {}. |
| `static original_class_at(x: float, z: float) -> int` | Původní třída (bez malby) v bodě; -1 = mimo načtené mapy. |
| `static refresh_area(area: Rect2) -> void` | Obnoví oblast po změně malby: originál → malba → textura terénu. Hlavní vlákno. |

#### R16TerrainProvider ← `TerrainProvider`

`world/terrain/r16_terrain_provider.gd` · 203 ř.

Terén z dlaždic geo pipeline: `tiles.json` + `terrain_{x}_{z}.r16` (16bit unsigned LE, výška = min + v/65535 · (max − min), viz docs/DECISIONS.md ADR-014). Načtené dlaždice se drží v LRU-ish cache omezené velikosti; přístup chráněn mutexem.

| Veřejná funkce | Popis |
|---|---|
| `open(index_path: String, cache_limit: int = 64) -> Error` | Otevře index dlaždic. Vrátí OK nebo chybu. |
| `get_tile_size_m() -> float` |  |
| `has_tile(coord: Vector2i) -> bool` |  |
| `get_tile_coords() -> Array[Vector2i]` |  |
| `load_tile(coord: Vector2i) -> TerrainTileData` |  |
| `sample_coarse(coord: Vector2i, step: int) -> PackedFloat32Array` | Hrubé vzorky přímo ze souboru: čte jen každý `step`-tý řádek (bez dekódování celé dlaždice a bez koryt). |
| `invalidate_tile(coord: Vector2i) -> void` |  |

#### RegionTerrainProvider ← `TerrainProvider`

`world/terrain/region_terrain_provider.gd` · 92 ř.

Terén složený z regionů (`RegionIndex`): každý region má vlastní `R16TerrainProvider` (terrain/tiles.json + balíky). Dlaždice regionů se nepřekrývají (pipeline je ořízne na core).

| Veřejná funkce | Popis |
|---|---|
| `open_all() -> Error` | Otevře indexy dlaždic všech regionů. Vrátí OK, pokud je aspoň jeden. Opakované volání načte indexy znovu (po přegenerování terénu projektu): nové seznamy se sestaví zvlášť a vymění najednou, běžící úlohy čtou staré. |
| `region_of(coord: Vector2i) -> RegionIndex.Region` | Region, do kterého patří dlaždice (nebo null). |
| `get_tile_size_m() -> float` |  |
| `has_tile(coord: Vector2i) -> bool` |  |
| `get_tile_coords() -> Array[Vector2i]` |  |
| `load_tile(coord: Vector2i) -> TerrainTileData` |  |
| `invalidate_tile(coord: Vector2i) -> void` |  |
| `sample_coarse(coord: Vector2i, step: int) -> PackedFloat32Array` |  |

#### TerrainChunk ← `Node3D`

`world/terrain/terrain_chunk.gd` · 114 ř.

Jeden chunk terénu: mesh (s LOD) + volitelná kolize HeightMapShape3D (jen blízko hráče).

| Veřejná funkce | Popis |
|---|---|
| `setup(tile_data: TerrainTileData, material: Material) -> void` | Inicializace po vytvoření (na hlavním vlákně). |
| `apply_mesh(arrays: Array, new_lod: int) -> void` | Nastaví mesh z polí spočtených ve vlákně. |
| `set_collision_enabled(enabled: bool) -> void` | Zapne/vypne kolizi. |
| `collision_has_holes_changed() -> bool` | Změnily se díry v tomto chunku od posledního sestavení kolize? |
| `rebuild_collision() -> void` | Postaví kolizi znovu (změnily se díry v terénu). |
| `get_material() -> Material` | Materiál chunku (kvůli parametrům děr ve shaderu). |
| `has_collision() -> bool` | Má chunk kolizi? |

#### TerrainConfig ← `Resource`

`world/terrain/terrain_config.gd` · 38 ř.

Parametry terénu a jeho LOD. Instance: `data/definitions/terrain_config.tres`.

**Exportované vlastnosti:** `lod_steps: PackedInt32Array` – Krok vzorkování (v pixelech heightmapy) pro LOD 0, 1, 2, 3 → 1 m / 2 m / 4 m / 8 m.; `lod_max_chunk_distance: PackedInt32Array` – Hranice LOD ve vzdálenosti chunků (Chebyshev): ≤ 1 → LOD0, ≤ 2 → LOD1, ≤ 3 → LOD2, jinak LOD3.; `skirt_depth_m: float` – Hloubka "sukní" pod okrajem chunku proti dírám mezi LOD (m).; `max_concurrent_jobs: int` – Max. počet současně generovaných chunků ve WorkerThreadPool.; `view_direction_bonus: float` – Bonus priority pro chunky ve směru pohledu (v chuncích vzdálenosti).; `material: Material` – Materiál terénu.; `render_radius_chunks: int` – Vzdálený terén nezvyšuje počet detailních budov, vegetace ani kolizí.; `far_field_enabled: bool` – Vzdálený terén (ADR-109): za blízkým okruhem se místo chunků kreslí bloky 8×8 chunků s hrubým vzorkováním až do dohledu (`ViewDistance`). Vypnuto = původní chování (chunky do `render_radius_chunks`).; `near_radius_chunks: int` – Blízký okruh chunků při zapnutém vzdáleném terénu (aspoň WorldConfig.load_radius_chunks).; `far_canopy_height_m: float` – Výška korun lesa na vzdáleném terénu (m): les na obzoru má objem i bez stromů.; `lod0_distance_m: float` – Plné rozlišení (LOD0) jen u chunků do této vzdálenosti od hráče (m); 0 = podle vzdálenosti v chuncích.

| Veřejná funkce | Popis |
|---|---|
| `lod_for_distance(chunk_distance: int) -> int` | LOD index pro vzdálenost chunku. |

#### TerrainFarField ← `Node3D`

`world/terrain/terrain_far_field.gd` · 300 ř.

Vzdálený terén (ADR-109): za blízkým okruhem chunků kreslí bloky 8×8 chunků (2 048 m) s hrubým vzorkováním (16 / 32 / 64 m podle vzdálenosti) až do dohledu `ViewDistance`. Místo tisíců chunků desítky sítí; výšky se čtou po řádcích přímo z balíků (`TerrainProvider.sample_coarse`) ve vlákně. Blízký okruh, kde stojí detailní chunky, shader vyřízne (`cutout`); les má zvednuté koruny (parametr materiálu).

| Veřejná funkce | Popis |
|---|---|
| `get_block_count() -> int` |  |
| `get_pending_count() -> int` |  |
| `clear() -> void` |  |

#### TerrainHoles ← `RefCounted`

`world/terrain/terrain_holes.gd` · 93 ř.

Díry v terénu pod budovami se sklepem (Etapa E4, ADR-036). Registr natočených obdélníků ve světových XZ. - Kolize: `TerrainChunk` dá do HeightMapShape3D NaN (Jolt = díra) u vrcholů hluboko uvnitř díry. - Vzhled: shader terénu zahodí pixely uvnitř díry (z venku je to zakryté budovou). Jen hlavní vlákno. `version` se zvýší při každé změně (ChunkManager pak obnoví kolize a materiály).

| Veřejná funkce | Popis |
|---|---|
| `static register(id: String, center: Vector2, half: Vector2, angle: float) -> void` | Zaregistruje díru (natočený obdélník: střed, poloviční rozměry v jeho ose, úhel osy X). |
| `static unregister(id: String) -> void` |  |
| `static count() -> int` |  |
| `static contains(p: Vector2, shrink: float = 0.0) -> bool` | Leží bod (světové XZ) v některé díře zmenšené o `shrink` m? |
| `static touches(rect: Rect2) -> bool` | Zasahuje některá díra do obdélníku (světové XZ)? (Rychlý test podle opsané kružnice.) |
| `static in_rect(rect: Rect2) -> Array[PackedFloat32Array]` | Díry, které zasahují do obdélníku (světové XZ): [PackedFloat32Array díry, …]. |
| `static hole_contains(h: PackedFloat32Array, p: Vector2, shrink: float) -> bool` | Leží bod v díře `h` zmenšené o `shrink`? |
| `static shader_data(near: Vector2) -> Array` | Parametry shaderu terénu pro díry nejblíž bodu `near`: [hole_a (PackedVector4Array), hole_b, počet]. |

#### TerrainMeshBuilder ← `RefCounted`

`world/terrain/terrain_mesh_builder.gd` · 91 ř.

Stavba meshe terénu z `TerrainTileData`. Čistý výpočet polí (bez Nodes) → lze volat ve WorkerThreadPool. LOD = krok vzorkování; okraj chunku má "sukně" (svislý pás dolů) proti dírám mezi různými LOD. Při kroku > 1 je výška vrcholu MINIMUM okolních vzorků: hrubý terén pak nikdy nevystoupí nad silnice a podklady budov (lineární interpolace přes zarovnaný koridor by ho vytlačila nahoru).

| Veřejná funkce | Popis |
|---|---|
| `static build_arrays(tile: TerrainTileData, step: int, skirt_depth: float) -> Array` | Vrátí pole pro `ArrayMesh.add_surface_from_arrays` (vrcholy v lokálních souřadnicích chunku). |

#### TerrainProvider ← `RefCounted`

`world/terrain/terrain_provider.gd` · 97 ř.

Abstraktní zdroj terénu ("ITerrainProvider"). Zbytek hry zná jen toto rozhraní, takže implementaci (vlastní .r16 dlaždice, později třeba Terrain3D) lze vyměnit. `load_tile` a `sample_height` musí být bezpečné volat z worker vlákna.

| Veřejná funkce | Popis |
|---|---|
| `get_tile_size_m() -> float` | Velikost dlaždice v metrech. |
| `has_tile(_coord: Vector2i) -> bool` | Existuje dlaždice? |
| `get_tile_coords() -> Array[Vector2i]` | Seznam všech dostupných dlaždic. |
| `load_tile(_coord: Vector2i) -> TerrainTileData` | Načte výšková data dlaždice (null, pokud neexistuje). Volatelné z vlákna. |
| `sample_coarse(coord: Vector2i, step: int) -> PackedFloat32Array` | Hrubé vzorky dlaždice pro vzdálený terén (ADR-109): každý `step`-tý vzorek, n × n hodnot řádkově (n = (rozměr − 1) / step + 1, včetně sdíleného okraje). Prázdné pole = dlaždice neexistuje. Volatelné z vlákna. Výchozí implementace načte celou dlaždici; poskytovatelé s balíky čtou jen potřebné řádky. |
| `invalidate_tile(coord: Vector2i) -> void` | Zapomene dlaždici v paměti (editor mapy po úpravě výšek); další čtení ji načte znovu i s úpravami. |
| `peek_height(world_x: float, world_z: float) -> float` | Výška jen z dlaždic v paměti (nikdy nečte z disku); NAN, když dlaždice načtená není. |
| `sample_height(world_x: float, world_z: float) -> float` | Výška terénu v lokálních souřadnicích (NAN mimo data). Volatelné z vlákna. |

#### TerrainTextureLoader ← `RefCounted`

`world/terrain/terrain_texture_loader.gd` · 88 ř.

Načte procedurální textury (svislý pás čtvercových vrstev z tools/texgen) – pro terén jako `Texture2DArray`, pro silnice/chodníky jako jednotlivé `ImageTexture`. Obrázek se čte přes `Image.load_from_file` (bez závislosti na importu editoru) jednou a drží se v cache; mipmapy se generují zde. TODO(phase-3): pro export importovat jako Texture2DArray (load_from_file na res:// v exportu nefunguje).

| Veřejná funkce | Popis |
|---|---|
| `static get_layers(path: String = DEFAULT_PATH) -> Array[Image]` | Vrstvy s mipmapami (načtené jednou). Prázdné pole, chybí-li soubor. |
| `static apply(material: ShaderMaterial, path: String = DEFAULT_PATH) -> bool` | Nastaví pole textur do terénního `material`. Vrátí true při úspěchu. |
| `static layer_texture(index: int) -> ImageTexture` | Jedna vrstva jako 2D textura (null, chybí-li). |

#### TerrainTileData ← `RefCounted`

`world/terrain/terrain_tile_data.gd` · 40 ř.

Výšková data jedné dlaždice terénu (výstup geo pipeline). Čistá data – bezpečné použít ve vlákně. Vzorky: `size_px` × `size_px`, řádky po ose Z, sloupce po ose X; poslední řádek/sloupec je sdílený se sousední dlaždicí (přesah 1 px → bez švů).

| Veřejná funkce | Popis |
|---|---|
| `get_sample(col: int, row: int) -> float` | Výška vzorku (souřadnice se oříznou do rozsahu). |
| `sample_world(world_x: float, world_z: float) -> float` | Bilineárně interpolovaná výška v lokálních souřadnicích světa. |
| `get_size_m() -> float` | Velikost dlaždice v metrech. |

### `world/terrain/procedural/`

*Procedurální terén ze seedu (ADR-135) – alternativa k terénu z geodat.*

#### NoiseTerrain ← `Node3D`

`world/terrain/procedural/noise_terrain.gd` · 116 ř.

Procedurální terén ze seedu ve scéně (uzel „Terén“, ADR-135). Streamuje se kolem aktivní kamery stejným `ChunkManager` jako terén z geodat (LOD, kolize, práce ve vláknech), výšky dává `NoiseProvider`. Uzel je top_level: terén leží vždy v souřadnicích světa, posun uzlu ve scéně ho nemění.

| Veřejná funkce | Popis |
|---|---|
| `rebuild() -> void` | Přestaví terén podle aktuálního `settings` (staré chunky zahodí). |
| `height_at(x: float, z: float) -> float` | Výška terénu v bodě (m), NAN mimo svět. |

#### NoiseTerrainProvider ← `TerrainProvider`

`world/terrain/procedural/noise_terrain_provider.gd` · 73 ř.

Zdroj terénu ze šumu (ADR-135): dlaždice 256 m s 257 × 257 vzorky (1 m) počítané na vyžádání. Zapadá do stávajícího streamingu (`ChunkManager`, LOD, kolize), takže procedurální terén má stejné chování jako terén z geodat. `load_tile` běží ve worker vláknech – každé volání má vlastní šum.

| Veřejná funkce | Popis |
|---|---|
| `get_tile_size_m() -> float` |  |
| `has_tile(coord: Vector2i) -> bool` |  |
| `get_tile_coords() -> Array[Vector2i]` | Všechny dlaždice konečného světa (u nekonečného prázdné pole – streaming se ptá přes `has_tile`). |
| `load_tile(coord: Vector2i) -> TerrainTileData` |  |
| `sample_height(world_x: float, world_z: float) -> float` | Výška bez dlaždic v paměti (přesná hodnota šumu). Bezpečné ve vlákně. |

#### NoiseTerrainSettings ← `Resource`

`world/terrain/procedural/noise_terrain_settings.gd` · 130 ř.

Parametry procedurálního terénu ze seedu (šum Perlin/Simplex/Value/Cellular + fraktál, ADR-135). Výška je čistá funkce souřadnic a nastavení: stejný seed = stejný terén v editoru, ve hře i na jiném PC. Výpočet `height_at` je bezpečný ve worker vláknu (jen čte nastavení a předaný šum).

**Exportované vlastnosti:** `noise_seed: int` – Seed šumu.; `noise_type: String` – Druh šumu.; `fractal: String` – Skládání oktáv: fbm = kopce, ridged = hřebeny hor, pingpong = terasovité útvary.; `feature_size_m: float` – Velikost útvarů (m) – převrácená frekvence šumu.; `octaves: int`; `lacunarity: float`; `gain: float`; `height_m: float` – Převýšení (m) mezi nejnižším a nejvyšším místem.; `base_height_m: float` – Výška nejnižšího místa (m).; `sharpness: float` – Ostrost: > 1 ploché údolí a ostré vrcholy, < 1 náhorní plošiny.; `warp_m: float` – Zkroucení prostoru (m) – přirozenější tvary bez pravidelnosti šumu.; `terrace_m: float` – Krok teras (m); 0 = bez teras.; `size_km: float` – Velikost světa (km); 0 = nekonečný terén.; `island: bool` – Ostrov: u okraje světa terén klesá pod hladinu (jen při size_km > 0).; `anchor: bool` – Ukotvit výšku k počátku: v bodě (0, 0) je terén přesně v „nejnižší výšce“ (u ostrova se nepoužije).; `water: bool` – Hladina vody (m); vodní plocha se kreslí jen při `water`.; `water_level_m: float`

| Veřejná funkce | Popis |
|---|---|
| `apply_props(props: Dictionary) -> Resource` | Převezme vlastnosti uzlu scény (klíče jako v SceneNodeTypes „Terrain“); chybějící klíč = současná hodnota. Vrací sebe, takže jde psát `NoiseSettings.new().apply_props(props)`. |
| `make_noise() -> FastNoiseLite` | Nový šum podle nastavení. Každé vlákno si může vytvořit vlastní (výsledek je stejný). |
| `half_size_m() -> float` | Polovina rozměru světa (m); INF = nekonečný terén. |
| `height_at(noise: FastNoiseLite, x: float, z: float) -> float` | Výška terénu v bodě (m). `noise` = `make_noise` téhož nastavení. |
| `contains(x: float, z: float) -> bool` | Je bod uvnitř světa? |
| `to_dict() -> Dictionary` | Slovník pro uložení (manifest projektu, ladění). |

### `world/vegetation/`

*Stromy z nDSM, lesy, tráva přes MultiMesh. Fáze 6.*

#### FoliageLibrary ← `RefCounted`

`world/vegetation/foliage_library.gd` · 211 ř.

Stromy ve stylu PS1 (ADR-046): kmen s kůrou a koruna z průhledných ploch s texturou listí / jehličí (atlas `assets/textures/foliage/foliage_atlas.png`, tools/texgen/generate_foliage_textures.py). Mesh je v jednotkovém prostoru: výška 0…1 (Y), poloměr koruny 1 (X, Z) – instance se škálují (poloměr koruny, výška, poloměr koruny). Tvar „forest“ = koruna jen nahoře (hustý les), „open“ = solitér. `ensure_loaded` na hlavním vlákně; `mesh_of` pak z vláken jen čte.

| Veřejná funkce | Popis |
|---|---|
| `static ensure_loaded() -> void` |  |
| `static is_ready() -> bool` |  |
| `static mesh_of(id: String) -> Mesh` |  |
| `static pick(conifer: bool, forest: bool, h: float, autumn: float) -> String` | ID meshe pro strom: druh podle jehličnan/listnáč a hashe, podzimní barva podle `autumn` (0…1). |

#### grass_cards.gd ← `RefCounted`

`world/vegetation/grass_cards.gd` · 47 ř.

Sdílená levná geometrie trsu pro trávník i přírodní detailový katalog.

| Veřejná funkce | Popis |
|---|---|
| `static build(config: VisualConfig = preload("res://data/definitions/vegetation/grass_visual.tres")) -> ArrayMesh` | Dva pohledy původního trsu na zkřížených kartách: čtyři trojúhelníky místo modelu. |
| `static create_material(config: VisualConfig = preload("res://data/definitions/vegetation/grass_visual.tres"), radius: float = 44.0) -> ShaderMaterial` | Materiál sdílí atlas trsu, vítr a útlum bez průhledného blendování. |

#### GrassStreamer ← `Node3D`

`world/vegetation/grass_streamer.gd` · 286 ř.

Tráva kolem cíle (hráče): buňky CELL_M × CELL_M v okruhu `radius_m`, v každé MultiMesh trsů stébel. Hustota z masky (krok pipeline 'ground_cover': vegetation/grass_mask.png – nulová pod silnicemi, budovami, vodou), výška z `TerrainProvider`. Výpočet buněk ve `WorkerThreadPool`, instanciace s rozpočtem.

**Exportované vlastnosti:** `world_meta_path: String`; `target: Node3D`; `radius_m: float`; `spacing_m: float` – Rozestup kandidátních trsů (m).; `density_scale: float`; `max_concurrent_jobs: int`; `visual_config: VisualConfig`; `material: ShaderMaterial`

| Veřejná funkce | Popis |
|---|---|
| `get_instance_count() -> int` | Počet zobrazených trsů. |
| `rebuild_area(area: Rect2) -> void` | Znovu spočítá trávu v oblasti (editor mapy po malbě povrchu). Rozpracované buňky se nechají doběhnout. |
| `stream_progress(_at: Vector3, _radius: int) -> float` | Připravenost trávy u hráče (ADR-095): žádné rozpracované buňky. |
| `stream_label() -> String` |  |

#### GrassVisualConfig ← `Resource`

`world/vegetation/grass_visual_config.gd` · 12 ř.

Lehká shaderová reprezentace původního staženého trsu.

**Exportované vlastnosti:** `atlas: Texture2D`; `card_size: Vector2`; `crossed_cards: int`; `wind_strength: float`; `wind_speed: float`; `fade_start_fraction: float`; `alpha_cutoff: float`

#### NatureLibrary ← `RefCounted`

`world/vegetation/nature_library.gd` · 248 ř.

Modely vegetace a drobností (stromy, keře, kameny, pařezy, klády, houby, květiny, trsy) z katalogu `data/definitions/vegetation/nature_catalog.json` (Kenney Nature Kit, CC0; ADR-039). GLB se převede na jeden povrch s barvami vrcholů (barva materiálu × tlumicí odstín) a jeden PS1 materiál, vycentruje se (X/Z kolem 0, Y od 0). Náhrady ze ZomboidLikeAssety (ADR-063) si nechají textury: povrch na texturu s PS1 listovým materiálem (průhledné okraje, nearest; ADR-064). Načtení jen na hlavním vlákně (`ensure_loaded`), čtení (`models_of`, `size_of`) je pak bezpečné ve vláknech.

| Veřejná funkce | Popis |
|---|---|
| `static ensure_loaded() -> void` | Načte katalog a modely (hlavní vlákno, jednou). |
| `static is_ready() -> bool` | Je katalog načtený (a obsahuje modely)? |
| `static models_of(kind: String) -> PackedStringArray` | ID modelů daného druhu (broad, conifer, shrub, detail). |
| `static mesh_of(id: String) -> ArrayMesh` | Mesh modelu (null = chybí). |
| `static size_of(id: String) -> Vector3` | Rozměry modelu (AABB po vycentrování). |
| `static bake_model(path: String, id: String, height: float) -> ArrayMesh` | Stejný převod jako vegetace pro stažené statické venkovní předměty a OBJ auta. |

#### ShrubStreamer ← `Node3D`

`world/vegetation/shrub_streamer.gd` · 265 ř.

Keře z `data/processed/vegetation/shrubs.json` (krok pipeline 'ground_cover') a drobnosti země (kameny, pařezy, klády, houby, květiny, trsy) z `vegetation/details.json` (krok 'ground_details') po chuncích: MultiMesh modelů z `NatureLibrary` (Kenney CC0, ADR-039) s barevnou variací, bez kolize (keřem lze projít). Soubory se načtou jednou ve vlákně; chunky v okruhu `load_radius_chunks` kolem cíle.

**Exportované vlastnosti:** `target: Node3D`; `load_radius_chunks: int`; `visibility_end_m: float`

| Veřejná funkce | Popis |
|---|---|
| `static parse_file(path: String) -> Dictionary` | Načte shrubs.json jednoho regionu (ve vlákně): chunk → PackedFloat32Array po STRIDE. |
| `static parse_details(path: String) -> Dictionary` | Načte details.json jednoho regionu (ve vlákně): chunk → {id modelu: PackedFloat32Array [x, y, z, yaw, měřítko]…}. |
| `get_shrub_count() -> int` | Počet zobrazených keřů. |
| `stream_progress(at: Vector3, radius: int) -> float` | Připravenost keřů kolem bodu (ADR-095). |
| `stream_label() -> String` |  |

#### tree_impostor_library.gd ← `RefCounted`

`world/vegetation/tree_impostor_library.gd` · 108 ř.

Cache 2D pohledů a nezávislých materiálů detailních stromů.

| Veřejná funkce | Popis |
|---|---|
| `static ensure_loaded() -> void` | Načte atlasové pohledy na hlavním vlákně. |
| `static far_mesh(id: String) -> ArrayMesh` | Dva trojúhelníky pro konkrétní typ stromu. |
| `static near_mesh(id: String) -> ArrayMesh` | Materiály mají 80m hranici, původní sdílená NatureLibrary se nemění. |

#### tree_lod_chunk.gd ← `Node3D`

`world/vegetation/tree_lod_chunk.gd` · 105 ř.

Dvojice MultiMesh pro 3D/2D stromy; vzdálené plné modely se neposílají GPU.

| Veřejná funkce | Popis |
|---|---|
| `configure(transforms: Dictionary, colors: Dictionary, packed: Dictionary) -> void` | Přebírá neměnné transformace dokončeného chunku. |

#### TreeLodConfig ← `Resource`

`world/vegetation/tree_lod_config.gd` · 16 ř.

Přesná hranice 3D/2D podle hráče a rezerva pro asynchronní třídění instancí.

**Exportované vlastnosti:** `switch_distance_m: float`; `far_distance_m: float`; `partition_margin_m: float`; `repartition_step_m: float`; `atlas_catalog: String`; `forest_density_fraction: float` – Podíl zachovaných lesních stromů; samostatné stromy mimo les se neředí.; `psx_card_trees: bool` – PSX stromy (ADR-110): strom zblízka jsou zkřížené karty s texturou 2D pohledu (6–8 trojúhelníků) místo modelu se 2–6 tisíci trojúhelníky. Vypnuto = původní modely.; `psx_card_count: int`

#### VegetationStreamer ← `Node3D`

`world/vegetation/vegetation_streamer.gd` · 1037 ř.

Stromy z nDSM (`data/processed/vegetation/trees.bin` + trees_index.json) po chuncích: zblízka modely stromů z `NatureLibrary` (8 listnáčů, 8 jehličnanů; Kenney CC0, ADR-039), dál MultiMesh korun (listnáč = elipsoid, jehličnan = kužel) s barevnou variací, vzdálenostní fade, kolize kmenů jen v `WorldConfigData.collision_radius_chunks`. Dekódování ve `WorkerThreadPool`. TODO(phase-6): druhové složení z dat lesů (zatím náhodně podle polohy).

**Exportované vlastnosti:** `target: Node3D`; `max_concurrent_jobs: int`

| Veřejná funkce | Popis |
|---|---|
| `get_tree_count() -> int` | Počet zobrazených stromů. |
| `rebuild_chunk(coord: Vector2i) -> void` | Znovu postaví chunk stromů (editor mapy po odebrání stromů). Běžící úloha chunku se nechá doběhnout. |
| `stream_progress(at: Vector3, radius: int) -> float` | Připravenost stromů kolem bodu (ADR-095), včetně kolizí kmenů. |
| `stream_label() -> String` |  |

### `world/vehicles/`

*DrivableCar zůstává původní VehicleBody3D. DrivingConfig a dodaná Callable atributů propojují*

#### DrivableCar ← `VehicleBody3D`

`world/vehicles/drivable_car.gd` · 357 ř.

Řiditelné auto (VehicleBody3D): F u auta = nastoupit/vystoupit, W/S plyn/brzda a couvání, A/D zatáčení, mezerník ruční brzda, Shift = víc výkonu, C = přepnout kameru (za autem / z kabiny), R = postavit na kola. Model SUV má samostatný interiér a kola. Při řízení se streamování světa přepne na auto (skupina "follows_stream_target" a ChunkManager).

**Exportované vlastnosti:** `paint_index: int`; `driving_config: DrivingConfig`

| Veřejná funkce | Popis |
|---|---|
| `interact_player(player: Node3D) -> bool` | Veřejná vstupní akce pro survival vrstvu, původní fyzikální řízení zůstává zachované. |
| `get_driving_attribute(attribute: StringName, base: float) -> float` | Vyhodnotí dodaný atribut, neplatný výstup nenaruší řízení. |
| `static build_parked_mesh() -> ArrayMesh` | Sestaví jeden sdílený mesh pro auta v MultiMesh skupinách. |

#### DrivingConfig ← `Resource`

`world/vehicles/driving_config.gd` · 9 ř.

Převod jízdních atributů na existující fyzikální auto; vlastní FPS ladění, ne kopie fyziky PZ.

**Exportované vlastnosti:** `maximum_speed_kph: float`; `noise_interval_seconds: float`; `idle_noise_radius_m: float`; `engine_noise_radius_m: float`

#### VehicleAudio ← `Node3D`

`world/vehicles/vehicle_audio.gd` · 132 ř.

Zvuky řiditelného auta (ADR-096): nastartování a dveře při nástupu/výstupu, volnoběh, motor v jízdě (výška tónu podle rychlosti), zátěž při plynu, smyk a brzdění na ruční brzdě, klakson (H). Samostatný uzel pod autem – `AmbientSoundscape` ho přidá každému autu ze skupiny `DrivableCar.GROUP_NAME`.

| Veřejná funkce | Popis |
|---|---|
| `static attach(vehicle: VehicleBody3D) -> void` | Přidá zvuky autu, pokud je ještě nemá. |

### `world/water/`

*Řeka Ploučnice – vodní plocha, koryto, shader. Fáze 4.*

#### WaterFlowField ← `RefCounted`

`world/water/water_flow_field.gd` · 75 ř.

Prostorový index skutečných os toků; odvozuje vizuální směr z jejich výškového spádu.

| Veřejná funkce | Popis |
|---|---|
| `add_vectors(data: Dictionary, terrain: TerrainProvider) -> void` | Původní osy zahrnují i řeky odstraněné z renderovaných pásů uvnitř vodních polygonů. |
| `add_roads(data: Dictionary) -> void` | Přidá vodní linie z existujícího výstupu geodat, bez syntetických toků. |
| `sample_at(point: Vector2) -> Color` | RG kóduje směr proudu, B rozlišuje tok od stojaté vody. |

#### WaterLayer ← `Node3D`

`world/water/water_layer.gd` · 694 ř.

Vodní plochy (Ploučnice, rybníky) z `data/processed/water/water_areas.json` (ADR-112): hladina těsně pod břehy (dřív až 3 m pod nimi → suchá koryta), jemná síť hladiny se směrem proudu a vzdáleností od břehu (pro shader), břehový pás z bahna a štěrku po obvodu a zpomalení hráče ve vodě (brodění). Plochy se připravují ve vlákně postupně od středu mapy a hned se zobrazují. TODO(phase-4): plavání, hloubka z batymetrie (není v datech).

**Exportované vlastnosti:** `material: Material`

| Veřejná funkce | Popis |
|---|---|
| `map_area_count() -> int` | Počet vodních ploch připravených k vykreslení do mapy. |
| `map_meshes_in(bounds: Rect2) -> Array[ArrayMesh]` | Vrací předem triangulované 2D meshe vody, které protínají výřez. |
| `area_at(point: Vector2) -> Dictionary` | Plocha pod bodem (editor mapy): {key \| uid, points, polygon} nebo {}. |
| `reload(focus: Vector2 = Vector2.ZERO) -> void` | Načte vodní plochy znovu (editor mapy po úpravě vody); nejdřív plochy u bodu `focus`. |
| `bank_segments_in(coord: Vector2i) -> Array` | Úseky břehů vodních ploch v chunku (ADR-111): [[a, b, kolmice ven z vody], …] ve světových souřadnicích, výška = hladina. Slouží rozmístění kamenů, rákosí a naplavenin kolem řek. |

#### WaterSurfaceBuilder ← `RefCounted`

`world/water/water_surface_builder.gd` · 244 ř.

Geometrie vodních ploch (ADR-112): výška hladiny podle břehů, jemná síť hladiny se vzdáleností od břehu a směrem proudu ve vrcholech a břehový pás (bahno, štěrk a kameny) po obvodu. Čistý výpočet pro worker.

| Veřejná funkce | Popis |
|---|---|
| `static outward_normals(polygon: PackedVector2Array) -> PackedVector2Array` | Kolmice ven z mnohoúhelníku v každém vrcholu (průměr sousedních hran). |
| `static relevel(polygon: PackedVector2Array, levels: PackedFloat32Array, banks: PackedFloat32Array) -> PackedFloat32Array` | Nová hladina ve vrcholech: nízký percentil výšek břehu v okolí minus volný okraj, nikdy níž než původní hladina a nanejvýš o `MAX_RISE_M` výš; vyhlazená v okolí, aby byla napříč řekou stejná. `banks` = výška terénu za obrysem (NAN = neznámá). |
| `static edge_length_for(polygon: PackedVector2Array) -> float` | Délka hrany sítě pro plochu (velké rybníky řidší síť, aby počet trojúhelníků nerostl bez míry). |
| `static tessellate(polygon: PackedVector2Array, levels: PackedFloat32Array, max_edge: float, open_edges: PackedByteArray = PackedByteArray()) -> Array` | Síť hladiny: triangulace obrysu dělená na hrany do `max_edge` m; výška vrcholů lineárně mezi hladinami obrysu. Vrací [vrcholy, vzdálenosti od břehu]. |
| `static shore_distances(polygon: PackedVector2Array, vertices: PackedVector3Array, open_edges: PackedByteArray = PackedByteArray()) -> PackedFloat32Array` | Vzdálenost vrcholů od nejbližší hrany obrysu (do `SHORE_CAP_M`). `open_edges` = 1 u vrcholů, kde voda pokračuje do sousední plochy (hrana mezi dvěma takovými není břeh). |

<a id="entities"></a>
## Entity (hráč, zombie, předměty)

### `entities/apge_player/`

*`apge_player.gd` – jednoduchý hráč enginu pro uzel scény **Hráč (jednoduchý)** (ADR-141): CharacterBody3D s kapslí*

#### apge_player.gd ← `CharacterBody3D`

`entities/apge_player/apge_player.gd` · 117 ř.

Jednoduchý hráč enginu (uzel scény „Hráč“, ADR-141): kapsle s kamerou, chůze, sprint, skok a rozhlížení myší. Žádný model, výdrž, inventář ani jiné herní systémy – chování si autor rozšíří skriptem uzlu. Ovládání bere akce mapy vstupů, pokud v projektu existují (move_forward/back/left/right, jump, sprint), jinak WASD, mezerník, Shift. Esc uvolní myš, klik do okna ji znovu zachytí.

| Veřejná funkce | Popis |
|---|---|
| `configure(values: Dictionary) -> void` | Nastavení z vlastností uzlu (klíče jako v SceneNodeTypes „Player“). |

### `entities/items/`

*WorldItemVisual staví vlastní PS1 modely z primitiv podle ItemDefinition.visual_parts.*

#### WorldItemVisual ← `Node3D`

`entities/items/world_item_visual.gd` · 124 ř.

Model předmětu na zemi: dodaný model z katalogu (pole "model", ADR-063), jinak procedurální PS1 díly. Nemá kolizi ani inventář; ty spravuje kontejner země.

| Veřejná funkce | Popis |
|---|---|
| `configure(definition: ItemDefinition, appearance: ItemAppearance = null) -> void` | Vytvoří model z validované definice; rozměry a barvy zůstávají data-driven. |

### `entities/player/`

*FPS hráč (CharacterBody3D), stavový automat pohybu, kamera. Implementace ve fázi 1.*

#### Player ← `CharacterBody3D`

`entities/player/player.gd` · 494 ř.

FPS hráč: čtení vstupů, fyzika pohybu (gravitace, akcelerace, step-up na schody a obrubníky, tlačení předmětů), skrčení a propojení komponent. O tom, jak se hráč pohybuje, rozhodují stavy v `PlayerStateMachine`.

**Signály:** `landed(impact: float)` – Hráč dopadl na zem; `impact` = svislá rychlost těsně před dopadem (m/s, kladná).; `stepped_up(height: float)` – Hráč automaticky vyšel schod/obrubník o výšku `height` (m).; `crouch_changed(crouched: bool)` – Změna skrčení.

**Exportované vlastnosti:** `config: PlayerMovementConfig`

| Veřejná funkce | Popis |
|---|---|
| `has_move_input() -> bool` | Je stisknut pohyb? |
| `get_horizontal_speed() -> float` | Horizontální rychlost (m/s). |
| `wants_sprint() -> bool` | Chce hráč (a může) sprintovat? |
| `wants_crouch() -> bool` | Chce hráč být skrčený (podle režimu ovládání v Settings)? |
| `should_be_crouched() -> bool` | Má být hráč skrčený? (chce, nebo se nemůže narovnat pod stropem) |
| `resolve_ground_state() -> StringName` | Vybere pozemní stav podle vstupů. |
| `try_jump() -> bool` | Pokusí se vyskočit (stisknut skok, na zemi, dost výdrže, prostor nad hlavou). |
| `move_horizontal(target_speed: float, delta: float) -> void` | Upraví horizontální rychlost směrem k cíli podle vstupu. |
| `set_crouched(crouched: bool) -> void` | Skrčí/narovná hráče. Narovnání se neprovede, pokud nad hlavou není místo. |
| `set_in_water(value: bool) -> void` | Nastaví brodění (zpomalení + kroky po vodě). |
| `can_stand_up() -> bool` | Je nad hlavou místo pro narovnání? |
| `add_speed_modifier(source: StringName, multiplier: float, duration_seconds: float) -> void` | Přidá dočasný modifikátor rychlosti (např. zombie grab). source: unikátní identifikátor zdroje (pro pozdější odebrání/obnovení) multiplier: násobek rychlosti (0.3 = 30% původní rychlosti) duration_seconds: jak dlouho modifikátor vydrží |
| `register_zombie_attack(zombie: Zombie) -> void` | Zaregistruje útok zombíka na hráče pro Dragged Down mechaniku. Volá se zombie.gd při úspěšném úderu. |

#### PlayerCameraConfig ← `Resource`

`entities/player/player_camera_config.gd` · 45 ř.

Parametry kamery hráče (head bob, sway, lean, přechody výšky). Instance: `data/definitions/player/player_camera_config.tres`.

**Exportované vlastnosti:** `pitch_limit_deg: float`; `crouch_smooth_speed: float` – Rychlost přechodu výšky očí při skrčení (1/s, exponenciální vyhlazení).; `step_smooth_speed: float` – Rychlost dorovnání kamery po vyjití schodu (1/s).; `bob_cycle_length_m: float` – Délka jednoho cyklu (dva kroky) v metrech.; `bob_amplitude_per_mps: float`; `bob_max_amplitude_m: float`; `bob_horizontal_ratio: float`; `bob_roll_deg_per_m: float`; `bob_min_speed_mps: float`; `bob_smooth_speed: float`; `sway_deg_per_pixel: float`; `sway_max_deg: float`; `sway_return_speed: float`; `sway_follow_speed: float`; `lean_distance_m: float`; `lean_angle_deg: float`; `lean_speed: float` – Rychlost naklánění (podíl plného náklonu za sekundu).; `lean_wall_margin_m: float` – Odstup od zdi při naklonění (m).; `lean_collision_mask: int`; `land_dip_per_mps: float`; `land_dip_max_m: float`; `land_recover_speed: float`; `breath_amplitude_m: float`; `breath_frequency_hz: float`

#### PlayerCameraRig ← `Node3D`

`entities/player/player_camera_rig.gd` · 174 ř.

Hlava hráče (uzel `Head`): pitch, výška očí (skrčení, schody, dopad), head bob, sway, naklánění (Q/E) s kolizní kontrolou a FOV. Vše vypínatelné v `Settings`. Yaw řeší tělo hráče, tento uzel řeší pitch; efekty se aplikují na lokální transform kamery.

**Exportované vlastnosti:** `config: PlayerCameraConfig`; `camera: Camera3D`

| Veřejná funkce | Popis |
|---|---|
| `configure(eye_standing: float, eye_crouched: float, body: CharacterBody3D) -> void` | Nastaví výšky očí a tělo (pro rychlost a výjimku kolizí). Volá `Player`. |
| `add_pitch(delta_rad: float) -> void` | Přičte pitch (radiány), omezeno na ±`PlayerCameraConfig.pitch_limit_deg`. |
| `set_pitch(pitch_rad: float) -> void` | Nastaví svislý úhel pohledu při převzetí kamery. |
| `add_sway(relative: Vector2) -> void` | Sway podle pohybu myši (pixely). |
| `set_crouched(crouched: bool) -> void` | Plynulý přechod výšky očí při skrčení. |
| `set_breathless(breathless: bool) -> void` | Zadýchání při vyčerpání (jemné "dýchání" kamery). TODO(phase-1): zvuk zadýchání (CC0 asset nebo syntéza). |
| `on_stepped_up(height: float) -> void` | Po vyjití schodu kamera zůstane a plynule dorovná (žádné cuknutí). |
| `get_bob_phase() -> float` | Fáze kroku (radiány) pro houpání rukou v rytmu chůze (`HandMotion`). |
| `on_landed(impact: float) -> void` | Propad kamery při dopadu úměrný rychlosti. |

#### PlayerInteractor ← `RayCast3D`

`entities/player/player_interactor.gd` · 50 ř.

Interakční raycast z kamery (dosah dle `RayCast3D.target_position`, výchozí 2 m). Hledá `Interactable`, oznamuje text výzvy přes EventBus a na akci `interact` ho použije.

**Exportované vlastnosti:** `user: Node` – Kdo interaguje (předává se do `Interactable.interact`).

| Veřejná funkce | Popis |
|---|---|
| `get_current_interactable() -> Interactable` | Aktuální výchozí interakce pro rozšíření krátké/podržené F v survival vrstvě. |

#### PlayerMovementConfig ← `Resource`

`entities/player/player_movement_config.gd` · 51 ř.

Parametry pohybu hráče. Instance: `data/definitions/player/player_movement_config.tres`.

**Exportované vlastnosti:** `walk_speed: float`; `sprint_speed: float`; `crouch_speed: float`; `backward_speed_multiplier: float` – Násobek rychlosti při pohybu vzad (plně vzad).; `exhausted_speed_multiplier: float` – Násobek rychlosti ve vyčerpání.; `sprint_min_forward_input: float` – Sprint jen při dostatečném vstupu dopředu (0–1).; `ground_acceleration: float`; `ground_deceleration: float`; `air_control: float` – Násobek akcelerace ve vzduchu (0 = žádné ovládání).; `jump_height_m: float`; `hard_landing_speed_mps: float` – Dopad rychlejší než tato hodnota = tvrdý dopad (stav Land).; `land_recovery_s: float` – Doba zotavení po tvrdém dopadu (s).; `land_speed_multiplier: float` – Násobek rychlosti během zotavení.; `standing_height_m: float`; `crouched_height_m: float`; `capsule_radius_m: float`; `eye_height_standing_m: float`; `eye_height_crouched_m: float`; `max_slope_deg: float` – Max. sklon, po kterém lze jít (stupně).; `step_height_m: float` – Max. výška schodu/obrubníku, kterou hráč automaticky vyjde (m).; `push_force_n: float` – Síla tlačení do RigidBody3D (N).; `wading_speed_multiplier: float` – Násobek rychlosti při brodění.; `crouch_noise_multiplier: float` – Násobek hluku kroků při plížení.

#### PlayerStateMachine ← `Node`

`entities/player/player_state_machine.gd` · 52 ř.

Stavový automat pohybu hráče. Stavy jsou přímí potomci typu `PlayerMovementState`; název uzlu = název stavu (viz konstanty v `PlayerMovementState`).

**Signály:** `state_changed(old_state: StringName, new_state: StringName)`

**Exportované vlastnosti:** `initial_state: StringName`

| Veřejná funkce | Popis |
|---|---|
| `setup(player: Player) -> void` | Inicializuje stavy a vstoupí do `initial_state`. |
| `physics_update(delta: float) -> void` | Krok fyziky aktuálního stavu (volá `Player`). |
| `transition_to(state_name: StringName) -> void` | Přejde do stavu podle názvu. |
| `get_current_name() -> StringName` | Název aktuálního stavu. |

### `entities/player/states/`

#### PlayerMovementState ← `Node`

`entities/player/states/player_movement_state.gd` · 43 ř.

Základní třída stavu pohybu hráče. Stav rozhoduje, jak se hráč pohybuje a do kterého stavu přejít; fyziku provádí `Player`.

| Veřejná funkce | Popis |
|---|---|
| `enter(_previous: StringName) -> void` | Vstup do stavu. |
| `exit() -> void` | Výstup ze stavu. |
| `physics_update(_delta: float) -> StringName` | Krok fyziky. Vrátí název dalšího stavu, nebo `&""` pro setrvání. |
| `ground_update(delta: float, target_speed: float) -> StringName` | Společná logika pozemních stavů: pád, skok, pohyb danou rychlostí, volba dalšího stavu. |

#### state_air.gd ← `PlayerMovementState`

`entities/player/states/state_air.gd` · 20 ř.

Skok / pád. Omezené ovládání ve vzduchu; po dopadu tvrdý dopad (Land) nebo pozemní stav.

| Veřejná funkce | Popis |
|---|---|
| `enter(_previous: StringName) -> void` |  |
| `physics_update(delta: float) -> StringName` |  |

#### state_crouch.gd ← `PlayerMovementState`

`entities/player/states/state_crouch.gd` · 12 ř.

Skrčení na místě. Nelze opustit pod nízkým stropem.

| Veřejná funkce | Popis |
|---|---|
| `enter(_previous: StringName) -> void` |  |
| `physics_update(delta: float) -> StringName` |  |

#### state_crouch_walk.gd ← `PlayerMovementState`

`entities/player/states/state_crouch_walk.gd` · 12 ř.

Plížení (pohyb ve skrčení) – tichý a pomalý.

| Veřejná funkce | Popis |
|---|---|
| `enter(_previous: StringName) -> void` |  |
| `physics_update(delta: float) -> StringName` |  |

#### state_idle.gd ← `PlayerMovementState`

`entities/player/states/state_idle.gd` · 12 ř.

Stání na místě (vzpřímeně).

| Veřejná funkce | Popis |
|---|---|
| `enter(_previous: StringName) -> void` |  |
| `physics_update(delta: float) -> StringName` |  |

#### state_land.gd ← `PlayerMovementState`

`entities/player/states/state_land.gd` · 20 ř.

Tvrdý dopad – krátké zpomalení.

| Veřejná funkce | Popis |
|---|---|
| `enter(_previous: StringName) -> void` |  |
| `physics_update(delta: float) -> StringName` |  |

#### state_sprint.gd ← `PlayerMovementState`

`entities/player/states/state_sprint.gd` · 13 ř.

Sprint – čerpá výdrž; po vyčerpání přechází do chůze.

| Veřejná funkce | Popis |
|---|---|
| `enter(_previous: StringName) -> void` |  |
| `physics_update(delta: float) -> StringName` |  |

#### state_walk.gd ← `PlayerMovementState`

`entities/player/states/state_walk.gd` · 12 ř.

Chůze.

| Veřejná funkce | Popis |
|---|---|
| `enter(_previous: StringName) -> void` |  |
| `physics_update(delta: float) -> StringName` |  |

### `entities/player/visuals/`

*CharacterVision nově spravuje adaptaci očí podle luminance a CameraOptics (screen-space paprsky, odlesky, rotační blur, stín mraků a dálkový opar). Parametry jsou ve VisionConfig/vision.tres, všechny složky lze autorsky vypnout. FreeCamera používá samostatnou instanci stejné konfigurace. HUD se nefiltruje.*

#### AppearanceConfig ← `Resource`

`entities/player/visuals/appearance_config.gd` · 37 ř.

Dostupné palety skutečného civilního modelu a FP rukou.

**Exportované vlastnosti:** `skin_colors: Dictionary[String, Color]`; `shirt_colors: Dictionary[String, Color]`; `pants_colors: Dictionary[String, Color]`; `labels: Dictionary[String, String]`; `preview_camera: Vector3`; `preview_target: Vector3`; `preview_fov: float`; `outfit_options: Dictionary[String,PackedStringArray]`; `outfit_labels: Dictionary[String,String]`

| Veřejná funkce | Popis |
|---|---|
| `is_valid(choices: Dictionary[String, String]) -> bool` | Neznámé volby se nesmějí dostat do nové hry ani uloženého profilu. |
| `is_outfit_valid(choices: Dictionary[String,String]) -> bool` | Ukládané střihy mohou odkazovat jen na skutečné připravené díly. |

#### CameraOptics ← `Node`

`entities/player/visuals/camera_optics.gd` · 85 ř.

Levná optika kamery: paprsky a odlesky zakryté hloubkou, blur při otáčení.

| Veřejná funkce | Popis |
|---|---|
| `hide_effect() -> void` | Okamžité skrytí při výměně kamery, i když hráčův proces noclip zmrazí. |

#### CharacterAppearance ← `RefCounted`

`entities/player/visuals/character_appearance.gd` · 32 ř.

Sdílené aplikování palety na náhled a FP ruce, bez změny zdrojových materiálů.

| Veřejná funkce | Popis |
|---|---|
| `static apply_to(root: Node, choices: Dictionary[String, String], arms: bool = false) -> void` | Vytvoří nezávislé materiály; sdílené modely ani zbraně se nepřebarvují. |

#### CharacterPresentation ← `Node3D`

`entities/player/visuals/character_presentation.gd` · 649 ř.

První osoba používá skinnovaná předloktí, artikulované prsty a úchop ve dlani. Ponechá skinované ruce; zdrojový GLB se nemění, póza se retargetuje pro kameru. TODO(phase-7): přesné úchopy a jednotlivé pickup/equip klipy; nyní skutečný obecný Working.

**Exportované vlastnosti:** `actor: Player`; `queue: ActionQueue`; `inventory: InventoryComponent`; `config: CharacterVisualConfig`

| Veřejná funkce | Popis |
|---|---|
| `play_gesture(gesture: StringName, world_point: Variant = null) -> void` | Spustí gesto rukou (id z hand_gestures.json; neznámé = obecné sáhnutí). |
| `play_melee(duration: float, shove: bool = false, contact_fraction: float = -1.0) -> void` | Spustí krátký FPS výsek úderu z rigovaného modelu. |
| `play_stomp(duration: float) -> void` | Přenesení váhy při dupnutí; nepřehrává rukou úder zbraní. |
| `cancel_melee() -> void` | Přerušení zásahu/loadu ukončí i jeho ruční pózu. |
| `play_firearm() -> void` | Krátký zpětný pohyb ruky při skutečném výstřelu. |
| `update_presentation(delta_real_seconds: float) -> void` | Vzorkuje skutečné klipy podle průběhu akce; stop/load/cancel ihned vrátí běžnou animaci. |
| `refresh_equipment() -> void` | Model vybaveného předmětu sleduje skutečnou kost ruky; obouruční se zobrazuje jen jednou. |
| `get_hand_transform(slot: String) -> Transform3D` | Světová transformace zápěstí pro vybavení/efekty, bez závislosti na cestě uvnitř GLB. |
| `apply_appearance(choices: Dictionary[String, String]) -> void` | Použije potvrzenou paletu pouze na viditelné ruce, bez zásahu do úchopu. |

#### CharacterTextureLayers ← `RefCounted`

`entities/player/visuals/character_texture_layers.gd` · 81 ř.

Oděvy a hodinky mění pouze materiál společného těla; brýle jsou maska UV obličeje.

| Veřejná funkce | Popis |
|---|---|
| `static apply(parts: Dictionary[String,MeshInstance3D], worn: Dictionary[String,ItemInstance], config: ModularCharacterConfig, tint: Color, skin: Color = Color(0.65,0.48,0.38)) -> void` | Nepřidává geometrii. Jeden materiál sdílí obě paže/ramena a obě nohy. |

#### CharacterVision ← `Node`

`entities/player/visuals/character_vision.gd` · 61 ř.

DOF pouze hráčské kamery, napojené na modifikátory zraku. Nepřepisuje WorldEnvironment.

**Exportované vlastnosti:** `config: VisionConfig`

| Veřejná funkce | Popis |
|---|---|
| `apply_vision() -> void` | Vyhodnotí autorský DOF a vliv zraku; nulové síly obou složek vypnou blur beze změny FOV. |

#### CharacterVisualConfig ← `Resource`

`entities/player/visuals/character_visual_config.gd` · 114 ř.

Prezentace rigovaného modelu v první osobě, bez zásahu do fyziky.

**Exportované vlastnosti:** `melee_hand_swing_m: Vector3`; `shove_extension_m: Vector3`; `stomp_hands_dip_m: float`; `landing_hands_dip_m: float`; `landing_hands_recovery_s: float`; `free_hand_offset_m: Vector2` – Posun volné ruky směrem k okraji obrazu a dolů.; `free_hand_blend_s: float`; `relaxed_fingers_dir: Vector3` – Směr prstů volné ruky v klidu (prostor kamery, x dovnitř obrazu), ADR-098.; `relaxed_curl: float` – Ohnutí prstů volné ruky 0–1 (menší = otevřenější dlaň, nevypadá jako palčák).; `free_hand_depth_m: float` – Klidová póza volné ruky: hloubka (m, kladně k hráči) – ruce níž v rozích obrazu (ADR-098).; `locomotion_hands_drop_m: float`; `locomotion_stride_m: Vector3`; `enabled: bool`; `model_path: String`; `texture: Texture2D`; `wrist_reference_only: bool` – Póza klidu drží orientaci zápěstí a prstů při lokomoci.; `tint: Color`; `hand_center_m: Vector3` – Cílový střed zápěstí vůči kameře; odstraňuje pohyb trupu z původního celotělového klipu.; `view_rotation_deg: Vector3` – Překlopení rigovaných předloktí pro kamerový pohled; světový GLB model se nemění.; `animation_fps: float`; `source_motion_scale: Vector3` – Zmenšení rozsahu celotělového pohybu zápěstí pro kamerový záběr, nikoli změna zdrojového GLB.; `idle_clip: StringName`; `walk_clip: StringName`; `run_clip: StringName`; `jump_clip: StringName`; `landing_clip: StringName`; `action_clips: Dictionary[StringName, StringName]`; `action_clip_start_seconds: float` – Používá se skutečný výsek Working, nikoli nová předstíraná animace sebrání.; `action_clip_duration_seconds: float`; `left_hand_bone: StringName`; `right_hand_bone: StringName`; `left_forearm_bone: StringName`; `right_forearm_bone: StringName`; `left_elbow_direction: Vector3` – Retarget loktů mimo spodní okraj kamery; zachovává pózu zápěstí a prstů zdrojového klipu.; `right_elbow_direction: Vector3`; `left_palm_normal: Vector3`; `right_palm_normal: Vector3`; `held_handle_contact_m: float` – Vzdálenost úchopu od spodního konce násady.; `held_item_offset_m: Vector3`; `held_grip_offsets_m: Dictionary[String, Vector3]`; `held_grip_rotations_deg: Dictionary[String, Vector3]`; `held_item_rotation_deg: Vector3`; `maximum_held_item_size_m: float`; `action_hand_offsets_m: Dictionary[StringName, Vector3]` – Posun zápěstí probíhající ruční akce vůči kameře.; `action_gestures: Dictionary[StringName, StringName]` – Časované akce bez předmětu v ruce hrají gesto místo obecného posunu obou rukou (ADR-098).; `arm_ik_enabled: bool` – Předloktí míří od zápěstí k rameni pod okrajem obrazu (m, prostor kamery, x pro pravou ruku), ADR-098.; `arm_shoulder_m: Vector3`; `arm_max_stretch: float`; `hand_bob_m: Vector2` – Procedurální pohyb rukou (`HandMotion`, ADR-098): houpání při chůzi (x do strany, y dolů), rychlost plného houpání.; `hand_bob_full_speed_mps: float`; `hand_sprint_swing_m: Vector3` – Sprint: střídavý švih paží (x, y, z) a sklon dlaně.; `hand_sprint_pitch_deg: float`; `hand_breath_hz: float`; `hand_breath_m: float`; `hand_sway_per_rad_s: float` – Setrvačnost za pohledem: posun na rad/s otáčení, maximum a tuhost pružiny.; `hand_sway_max_m: float`; `hand_sway_stiffness: float`; `action_motion_m: float`; `action_motion_hz: float`; `interaction_motion_s: float`; `interaction_hand_offset_m: Vector3`; `sleep_fade_per_second: float`; `firearm_recoil_seconds: float`; `firearm_recoil_m: Vector3`; `reading_center_offset_m: Vector3`; `reading_edge_m: float`; `palm_grip_fraction: float` – Kontakt se odvozuje od skutečných kloubů viditelné dlaně, nikoli zdrojového celotělového rigu.; `palm_item_rotation_deg: Vector3`; `attack_contact_fraction: float` – Fázovaný FPS švih: nápřah, kontakt, protažení, návrat.; `attack_windup_offset_m: Vector3`; `attack_follow_offset_m: Vector3`; `attack_windup_rotation_deg: Vector3`; `attack_contact_rotation_deg: Vector3`; `attack_follow_rotation_deg: Vector3`

#### FirstPersonCombatMotion ← `RefCounted`

`entities/player/visuals/first_person_combat_motion.gd` · 24 ř.

Čisté vzorkování FPS švihu, synchronní s fyzickým okamžikem kontaktu.

| Veřejná funkce | Popis |
|---|---|
| `static sample(progress: float, contact: float, config: CharacterVisualConfig) -> Transform3D` | Každý vzorek vychází z klidu; transformace se nesčítají mezi snímky. |
| `static contact_envelope(progress: float, contact: float) -> float` | Obouruční gesto dosáhne maxima ve chvíli fyzikálního kontaktu. |

#### HandMotion ← `RefCounted`

`entities/player/visuals/hand_motion.gd` · 212 ř.

Procedurální pohyb rukou v 1. osobě (ADR-098): houpání v rytmu kroků (při sprintu střídavý švih paží), zpoždění za otáčením kamery (setrvačnost), dýchání v klidu a gesta interakcí podle typu objektu (dveře, vypínač, lampa, kontejner, auto, sebrání) z `data/definitions/player/hand_gestures.json`. Výstupem jsou posuny zápěstí v prostoru kamery, natočení dlaně a sevření prstů pro každou ruku; `CharacterPresentation` je přičte k pózám retargetovaného rigu. Bez stavu fyziky, jen vizuál.

| Veřejná funkce | Popis |
|---|---|
| `play(id: StringName, world_point: Variant = null) -> void` | Spustí gesto (neznámé → „reach“); `world_point` je bod, kam ruka sahá (volitelně). |
| `is_gesturing() -> bool` | Probíhá gesto? |
| `update(delta: float, camera: Camera3D, speed: float, sprinting: bool, on_floor: bool, bob_phase: float, config: CharacterVisualConfig) -> void` | Aktualizuje stav; `bob_phase` je fáze kroku kamery (radiány), `speed` vodorovná rychlost. |

#### ModularCharacter ← `Node3D`

`entities/player/visuals/modular_character.gd` · 188 ř.

Společný modulární vizuál: vybavení je čteno ze skutečných UID inventáře, nevytváří loot.

**Exportované vlastnosti:** `inventory: InventoryComponent`; `config: ModularCharacterConfig`

| Veřejná funkce | Popis |
|---|---|
| `refresh() -> void` | Vizuál se mění pouze při změně inventáře, nikoli každý snímek. |
| `family_of(definition: ItemDefinition) -> String` | Mapování známých definic na skutečně dostupné geometrické rodiny. |
| `part_visible(part_name: String) -> bool` | Zda je část skutečně viditelná, také pro testy bez grafického backendu. |
| `play(clip: StringName) -> void` | Přehrání sdílené animace neovlivní inventář ani oděvní díly. |
| `draw_batch_count() -> int` | Počet vykreslovaných sloučených povrchů, nikoli počet uložených oděvních dílů. |
| `layer_visible(family: String) -> bool` | Vrstvy oděvů existují jako materiál, nikoli viditelná skořepina meshe. |

#### ModularCharacterConfig ← `Resource`

`entities/player/visuals/modular_character_config.gd` · 39 ř.

Nastavení společného modulárního těla a skutečných oděvních dílů.

**Exportované vlastnosti:** `model_path: String`; `animations_path: String`; `model_scale: float`; `model_yaw: float`; `enabled: bool`; `merge_surfaces: bool`; `families: Dictionary[String,PackedStringArray]`; `fabric_textures: Dictionary[String,Texture2D]`; `textured_clothing: bool`; `glasses_mask: Texture2D`; `sturdy_model_path: String`

#### PlayerBody ← `Node3D`

`entities/player/visuals/player_body.gd` · 194 ř.

Tělo hráče ve světě (ADR-098): modulární postava se skutečným oblečením z inventáře, animovaná podle pohybu (klid, chůze, běh, skok; tempo podle rychlosti). Dvě kopie: viditelná pro kameru v 1. osobě bez hlavy a paží (vidíš nohy a trup při pohledu dolů, ruce kreslí `CharacterPresentation`) a celá postava jen pro stín. Mimo 1. osobu (volná kamera) je viditelná kopie celá. Mimo hráče (auto) se skryje. Skrčení, sprint a probíhající akce (jídlo, obvazování, sbírání…) mají vlastní klipy podle `PlayerBodyAnimationConfig`.

**Exportované vlastnosti:** `player: Player`; `inventory: InventoryComponent`; `config: ModularCharacterConfig`; `enabled: bool`; `queue: ActionQueue`; `animation_config: PlayerBodyAnimationConfig`; `back_offset_m: float` – Tělo je kousek za kamerou, aby při pohledu dolů nebyl vidět vnitřek trupu.; `walk_clip_speed_mps: float` – Přirozená rychlost klipů chůze a běhu (m/s) a meze tempa.; `run_clip_speed_mps: float`; `playback_range: Vector2`

| Veřejná funkce | Popis |
|---|---|
| `apply_build(build: CharacterBuild) -> void` | Profil a odstín se mění při vytvoření/loadu, inventář zůstává vlastníkem oděvů. |

#### PlayerBodyAnimationConfig ← `Resource`

`entities/player/visuals/player_body_animation_config.gd` · 23 ř.

Výběr klipů těla hráče (ADR-106): pohybové stavy a mapování id animace akce (TimedAction.get_animation_id) na klip knihovny `*_animations.res`. Klip, který knihovna nemá, se přeskočí (zůstane pohybový klip).

**Exportované vlastnosti:** `idle_clip: StringName`; `walk_clip: StringName`; `run_clip: StringName`; `sprint_clip: StringName`; `crouch_idle_clip: StringName`; `crouch_walk_clip: StringName`; `airborne_clip: StringName`; `sprint_threshold_mps: float` – Rychlost nad chůzí (m/s), od které se hraje sprint místo běhu.; `sprint_clip_speed_mps: float`; `crouch_clip_speed_mps: float`; `action_clips: Dictionary[StringName, StringName]` – Id animace akce -> klip. Akce za pohybu (can_move_while_doing) klip nemění.

#### VisionConfig ← `Resource`

`entities/player/visuals/vision_config.gd` · 34 ř.

Autorské ladění DOF v Inspectoru/.tres; záměrně nepatří do hráčského Settings.

**Exportované vlastnosti:** `enabled: bool`; `blur_amount: float`; `far_enabled: bool`; `far_distance_m: float`; `far_transition_m: float`; `near_enabled: bool`; `near_distance_m: float`; `near_transition_m: float`; `trait_blur_amount: float` – Maximální dodatečný efekt rysů (např. krátkozrakost); vlastní FPS adaptace.; `eye_adaptation_enabled: bool`; `eye_adaptation_speed: float`; `eye_adaptation_scale: float`; `eye_min_sensitivity: float`; `eye_max_sensitivity: float`; `optics_enabled: bool`; `god_rays_strength: float`; `lens_flare_strength: float`; `motion_blur_strength: float`; `god_rays_samples: int`; `motion_blur_max_uv: float`; `cloud_shadow_strength: float`; `distance_fog_enabled: bool`; `distance_fog_begin_m: float`; `distance_fog_end_m: float`

### `entities/zombie/`

*První fyzická entita odděluje zrak, sluch a paměť od pohybu a útoku.*

#### Zombie ← `CharacterBody3D`

`entities/zombie/zombie.gd` · 811 ř.

Fyzický zombie s pamětí vjemů a útokem na viditelný cíl.

**Signály:** `struck(part: int, damage: float, kind: BodyDamage.WoundKind)`; `defeated(at: Transform3D, fall_progress: float)`; `state_changed(next: State)`

**Exportované vlastnosti:** `config: ZombieConfig`

| Veřejná funkce | Popis |
|---|---|
| `take_hit(amount: float, knockdown: bool = false, leg_hit: bool = false) -> void` | Přijme zásah. Smrt zastaví pohyb a další útoky. |
| `shove(direction: Vector3, speed: float, knockdown: bool) -> void` | Odstrčí živou stojící zombie bez poškození, případně ji srazí. |
| `receive_weapon_hit(amount: float, direction: Vector3, speed: float, knockdown: bool) -> void` | Zásah zbraní odděluje poškození a zpětný pohyb; odstrčení samotné zdraví nemění. |
| `enable_crawling() -> void` | Trvale sklopí kolizi zombie a přepne ji na plazení. |
| `can_attack() -> bool` | Vrací, zda je zombie schopná útočit a přispět ke stržení hráče. |
| `is_lying_down() -> bool` | Vrací, zda zombie leží na zemi a lze na ni dupnout. |
| `is_ground_target() -> bool` | Cíl pro útok na zem zahrnuje také přechod pádu/vstávání a lezce. |
| `is_winding_up_attack() -> bool` | Vrací, zda zombie právě připravuje zásah. |
| `apply_strength(mode: SandboxConfig.ZombieStrength) -> void` | Nastaví sílu. Náhodná varianta se odvodí ze stabilní identity zombie. |
| `apply_speed(mode: SandboxConfig.ZombieSpeed, sprinter_percent: float) -> void` | Při náhodné volbě určí typ ze stabilního seedu a podílu sprinterů. |
| `get_move_speed(pursuing: bool) -> float` | Sprinter běží při aktivním vjemu. Při shlukování všechny typy jdou. |
| `get_attack_range() -> float` | Vrátí dosah útoku podle toho, zda zombie stojí nebo se plazí. |
| `get_bite_chance() -> float` | Vyhodnotí šanci na kousnutí podle směru pohledu v okamžiku kontaktu. |
| `setup_person_inventory(database: ItemDatabase, uid: String, saved: Dictionary = {}, body_profile: String = "") -> bool` | Připojí osobní inventář ještě před vstupem do stromu, nikdy znovu nehází loot při smrti. |

#### ZombieAnimationConfig ← `Resource`

`entities/zombie/zombie_animation_config.gd` · 47 ř.

Ladění zombie animací (ADR-098): synchronizace chůze s rychlostí, rozptyl mezi jedinci a procedurální „zombie“ póza nad lidskými klipy (`ZombieGait`).

**Exportované vlastnosti:** `enabled: bool`; `walk_clip_speed_mps: float` – Rychlost (m/s), při které klip chůze / běhu nekluže po zemi (přirozená rychlost klipu).; `run_clip_speed_mps: float`; `playback_range: Vector2` – Meze přehrávací rychlosti, aby se pomalé loudání nezastavilo a rychlé neškubalo.; `tempo_variation: float` – Náhodná odchylka tempa jednotlivce (±).; `hunch_deg: Vector2` – Shrbení hrudníku (°), rozsah pro jedince.; `head_droop_deg: Vector2` – Svěšená a nakloněná hlava (°).; `head_tilt_deg: float`; `reach_chance: float` – Paže natažené před sebe při pronásledování (podíl jedinců, úhel pod vodorovnou, roztažení do stran).; `reach_down_deg: Vector2`; `reach_spread: float`; `one_arm_chance: float` – Jedna paže visí (podíl jedinců s nataženýma rukama, kterým visí jedna).; `sway_deg: float` – Kolébání trupu při chůzi (°) a náklon do strany kulhavých jedinců.; `limp_chance: float`; `limp_lean_deg: float`; `blend_speed: float` – Rychlost prolnutí pózy (za sekundu).; `detail_distance_m: float` – Vzdálenost (m), za kterou se procedurální póza neaktualizuje (výkon).; `hit_recoil_deg: float` – Záklon hrudníku při zásahu, pokud profil nemá samostatný hit klip.; `male_library_path: String` – Předem převedené knihovny sdílené všemi modulárními zombie.; `female_library_path: String`; `native_clips: bool` – Nativní zombie klipy nepotřebují druhé shrbení nebo natahování paží.; `attack_variants: PackedStringArray`; `thump_clip: StringName` – Klip úderů do dveří/bariér (UAL Zombie_Scratch); chybí-li, hraje se attack.; `alt_locomotion_chance: float` – Podíl zombie s alternativní chůzí a postojem (UAL walk_alt/idle_alt) místo Mixamo klipů.

#### ZombieConfig ← `Resource`

`entities/zombie/zombie_config.gd` · 147 ř.

Autorské ladění fyzického zombie a jeho základních smyslů.

**Exportované vlastnosti:** `walk_speed_mps: float`; `fast_shamble_speed_mps: float`; `sprint_speed_mps: float`; `gravity_mps2: float`; `eye_height_m: float`; `sight_check_seconds: float` – Perioda ověření překážky ve výhledu mimo bezprostřední dosah útoku.; `sight_range_m: float`; `sight_tier_multipliers: Vector3`; `sight_angle_degrees: float`; `hearing_multiplier: float`; `hearing_tier_multipliers: Vector3`; `memory_seconds: float`; `sound_wall_attenuation: float`; `investigation_arrival_m: float`; `investigation_search_seconds: float`; `turn_speed_degrees_s: float`; `attack_half_angle_degrees: float`; `idle_wander_interval_s: Vector2`; `idle_wander_radius_m: float`; `memory_tier_multipliers: Vector4`; `minimum_noise_memory_seconds: float`; `attack_range_m: float`; `attack_windup_seconds: float`; `attack_cooldown_seconds: float`; `attack_damage: float`; `barricade_thump_damage: float`; `barricade_thump_range_m: float`; `barricade_thump_noise_m: float`; `barricade_focus_seconds: float`; `strength_multipliers: Vector3`; `attack_bite_chance: float`; `rear_bite_bonus: Vector3`; `rear_arc_dot: float`; `attack_laceration_chance: float`; `attack_scratch_damage_multiplier: float`; `attack_bite_damage_multiplier: float`; `attack_parts: PackedInt32Array` – Duplicita indexu zvyšuje šanci zásahu dané části.; `maximum_health: float`; `crawler_speed_mps: float`; `crawler_eye_height_m: float`; `crawler_attack_range_m: float`; `crawler_attack_lunge_m: float`; `crawler_health_fraction: float`; `crawler_leg_hit_height_m: float`; `hit_recovery_seconds: float`; `hit_recoil_degrees: float`; `knockdown_fall_seconds: float`; `knockdown_ground_seconds: float`; `knockdown_rise_seconds: float`; `pin_extra_reach_m: float`; `pin_max_height_m: float`; `obstacle_probe_m: float`; `navigation_enabled: bool`; `navigation_budget_ms: float`; `navigation_cell_m: float`; `navigation_radius_cells: int`; `navigation_pending_limit: int`; `navigation_cells_per_frame: int`; `navigation_repath_seconds: float`; `navigation_max_step_m: float`; `navigation_max_drop_m: float`; `obstacle_side_hold_seconds: float`; `preview_spawn_radius_m: float`; `preview_spawn_probe_height_m: float`; `population_radius_chunks: int`; `population_activation_m: float`; `population_deactivation_m: float`; `animation_distance_m: float`; `rally_group_size: int`; `rally_group_size_variance: float`; `rally_travel_m: float`; `rally_radius_m: float`; `rally_group_separation_m: float`; `migration_min_noise_m: float`; `migration_step_m: float`; `migration_duration_minutes: int`; `migration_group_spread_m: float`; `population_active_limit: int`; `population_max_per_chunk: int`; `population_open_land: float`; `population_village_per_building: float`; `population_urban_threshold: int`; `population_urban_per_building: float`; `population_road_offset_m: float`; `preview_spawn_retry_seconds: float`; `preview_spawn_samples: int`; `indoor_population_fraction: float`; `modular_characters_enabled: bool` – Modulární vykreslení nových zombie; osobní inventář se zachová i při jeho vypnutí.; `female_body_share: float`; `jacket_share: float`; `outfit_variety_enabled: bool` – Nové civilní střihy používají stejný osobní inventář jako základní profil.; `shirt_families: PackedStringArray`; `outer_families: PackedStringArray`; `pants_families: PackedStringArray`; `cap_share: float`; `glasses_share: float`; `watch_share: float`; `hit_attack_lockout_seconds: float` – Ochranná mezera po zásahu, navíc je pak nutný nový nápřah.; `follow_range_m: float` – Follow behavior: zombie bez cíle sleduje zombie v CHASE; `follow_duration_s: float`; `grab_duration_s: float` – Grab mechanic: chycení hráče; `grab_attack_bonus_duration: float`; `window_break_hits: int` – Window interaction; `window_climb_seconds: float`; `window_fall_chance: float`; `window_getup_seconds: float`; `fence_climb_seconds: float` – Fence climbing; `fence_fall_chance: float`; `fake_dead_chance: float` – Fake dead; `fake_dead_trigger_distance_m: float`; `eat_corpse_chance: float` – Eating corpses; `eat_corpse_range_m: float`; `eat_corpse_min_seconds: float`; `eat_corpse_max_seconds: float`; `dragged_down_min_attackers: int` – Dragged down; `dragged_down_sector_angle_degrees: float`; `dragged_down_hit_window_seconds: float`; `dragged_down_hits_required: int`; `dragged_down_base_chance: float`

#### ZombieGait ← `SkeletonModifier3D`

`entities/zombie/zombie_gait.gd` · 144 ř.

Procedurální zombie póza nad lidskými klipy chůze/běhu (ADR-098): shrbený hrudník, svěšená a nakloněná hlava, paže natažené před sebe (při pronásledování a útoku), kolébání trupu v rytmu kroku a kulhání. Každý jedinec má vlastní kombinaci podle semínka. Modifikátor kostry – běží po AnimationPlayeru, mění jen globální natočení několika kostí kolem os modelu, takže funguje pro mixamo i Quaternius kostru.

| Veřejná funkce | Popis |
|---|---|
| `setup(seed_value: int) -> void` | Nastaví povahu jedince podle semínka (deterministicky). |

#### ZombieNavigationService ← `Node`

`entities/zombie/zombie_navigation_service.gd` · 101 ř.

Sdílené omezené lokální A*: fyzikální dotazy mají rozpočet, žádný navmesh celé mapy.

| Veřejná funkce | Popis |
|---|---|
| `steer(body: CharacterBody3D, goal: Vector3, fallback: Vector3, blocked: bool) -> Vector3` | Vrátí trasu z cache; při překážce zařadí omezený lokální výpočet. |

#### ZombiePreviewSpawn ← `Node3D`

`entities/zombie/zombie_preview_spawn.gd` · 589 ř.

Streamuje deterministickou populaci na skutečném podkladu hlavní mapy.

**Exportované vlastnosti:** `runtime: SurvivalRuntime`; `config: ZombieConfig`

| Veřejná funkce | Popis |
|---|---|
| `spawn_scripted(at: Vector3) -> Zombie` | Zombie ze skriptu Studio C (spawn_zombie, ADR-119): mimo populaci chunků, neukládá se. Null = nepodařilo se. |
| `active_count() -> int` | Počet aktivních zombie (zombie_count). |

#### ZombieSenses ← `Node`

`entities/zombie/zombie_senses.gd` · 106 ř.

Zrak a sluch zombie. Zvuk ukládá místo události, zrak ověřuje překážku.

| Veřejná funkce | Popis |
|---|---|
| `apply_sandbox(sandbox: SandboxConfig, seed_value: int) -> void` | Vybere stálé varianty smyslů pro konkrétní identitu zombie. |
| `observe(target: Node3D, delta: float) -> bool` | Aktualizuje paměť a vrátí, zda je cíl právě vidět. |

#### ZombieSteering ← `RefCounted`

`entities/zombie/zombie_steering.gd` · 34 ř.

Místní obcházení překážek pomocí kolizní kapsle bez zásahu do geometrie mapy.

| Veřejná funkce | Popis |
|---|---|
| `steer(body: CharacterBody3D, desired: Vector3, config: ZombieConfig, delta: float, side_seed: int = 0) -> Vector3` | Zvolí průchozí směr a krátce se drží strany, aby u rohu neosciloval. |

#### ZombieVisual ← `Node3D`

`entities/zombie/zombie_visual.gd` · 309 ř.

Třetí osoba zombie používá civilní PSX model s vlastní paletou.

**Exportované vlastnosti:** `dedicated_zombie: bool`

| Veřejná funkce | Popis |
|---|---|
| `set_locomotion_speed(speed: float) -> void` | Skutečná vodorovná rychlost (m/s) – tempo klipu chůze se jí přizpůsobí (nohy neklouzou). |
| `set_reach(amount: float) -> void` | Natažení paží před sebe 0–1 (pronásledování, útok). |
| `static attach_corpse(parent: Node3D, offset: Vector3 = Vector3.ZERO, color: Color = TINT, fall_progress: float = 1.0, personal_inventory: InventoryComponent = null, body_config: ModularCharacterConfig = null, body_physique: String = "standard") -> ZombieVisual` | Připojí tělo a u čerstvě zabité zombie může přehrát pád. |
| `set_walking(walking: bool, enabled: bool = true, running: bool = false, crawling: bool = false) -> void` | Přepíná mezi šoupavou chůzí a klidovou animací. |
| `play_attack(duration: float) -> void` | Zahraje přípravu útoku synchronně s fyzikální prodlevou. |
| `play_thump(duration: float) -> void` | Zahraje úder na překážku a nechá klip doběhnout mezi jednotlivými zásahy. |
| `play_hit_reaction(duration: float) -> void` | Zahraje reakci na zásah v délce fyzikálního zotavení. |
| `freeze_pose() -> void` | Udrží statickou pózu těla po smrti. |
| `set_knockdown_pose(progress: float) -> void` | Vzorkuje pracovní klip pádu vpřed i vzad při neletálním sražení. |
| `set_get_up_pose(progress: float) -> void` | Vstávání má vlastní klip; neletální pád už nehraje smrt pozpátku. |

<a id="systems"></a>
## Herní systémy (survival, akce, inventář, skripty)

### `systems/`

*Fáze 7: time, sandbox, actions, items, inventory, loot, interaction.*

#### SurvivalConfig ← `Resource`

`systems/survival_config.gd` · 71 ř.

Parametry napojení survival vrstvy; žádné zásahy do generátoru budov/interiérů.

**Exportované vlastnosti:** `focus_refresh_seconds: float`; `focus_visible_rows: int`; `starter_house_search_m: float`; `outdoor_monthly_c: PackedFloat32Array` – Pracovní měsíční normály pro nížinu a denní výkyv venkovní teploty.; `outdoor_daily_amplitude_c: float`; `outdoor_peak_hour: float`; `sheltered_reference_c: float`; `barricade_nails_per_board: int`; `barricade_real_seconds: float`; `melee_reach_m: float`; `melee_stamina_cost: float`; `melee_unarmed_damage: float`; `melee_blunt_damage: float`; `melee_wear_roll: float`; `melee_wear_maintenance_bonus: float`; `melee_wear_points: float`; `melee_worn_threshold: float`; `melee_worn_damage_factor: float`; `melee_cooldown_seconds: float`; `melee_noise_radius_m: float`; `melee_low_stamina_ratio: float`; `melee_low_stamina_speed: float`; `melee_low_stamina_damage: float`; `shove_knockdown_chance: float`; `shove_knockdown_per_strength: float`; `shove_knockdown_exertion_penalty: float`; `shove_knockdown_windup_bonus: float`; `shove_speed_mps: float`; `shove_reach_m: float`; `shove_half_angle_degrees: float`; `shove_cooldown_seconds: float`; `shove_noise_radius_m: float`; `shove_stamina_fraction: float`; `stomp_min_downward_dot: float`; `stomp_reach_m: float`; `stomp_base_health_fraction: float`; `stomp_health_fraction_per_strength: float`; `stomp_noise_radius_m: float`; `drag_down_attackers: int`; `drag_down_contact_seconds: float`; `zombie_night_visibility: float`; `zombie_crouch_visibility: float`; `zombie_running_visibility: float`; `zombie_sneak_visibility_per_level: float`; `flashlight_battery_minutes: float`; `flashlight_range_m: float`; `flashlight_energy: float`; `flashlight_angle_degrees: float`; `flashlight_visibility: float`; `container_scan_real_seconds: float`; `container_activation_m: float`; `building_scan_m: float`; `default_container_capacity: float`; `ground_capacity: float`; `hold_interaction_real_seconds: float`; `aim_minimum_dot: float`; `occlusion_margin_m: float`; `save_slot: String`; `ground_item_spacing_m: Vector2`; `ground_visible_item_limit: int`

#### SurvivalRuntime ← `Node`

`systems/survival_runtime.gd` · 2401 ř.

Kompoziční napojení času, akcí, inventáře a lootu na existující svět (PZ B41/B42). Budovy a interiéry pouze čte. Kontejnery připojuje zvenku podle stabilních ID nábytku.

**Exportované vlastnosti:** `player: Player`; `clock: GameClock`; `building_streamer: BuildingStreamer`; `terrain_streamer: ChunkManager`; `show_start_menu: bool`; `daylight: GameDaylight`; `config: SurvivalConfig`

| Veřejná funkce | Popis |
|---|---|
| `static get_instance() -> SurvivalRuntime` | Aktivní runtime ve scéně, nebo null (např. v náhledových scénách bez survival vrstvy). |
| `static get_player_position() -> Vector3` | Pozice hráče; Vector3.ZERO, když runtime nebo hráč chybí. |
| `static get_game_seconds() -> float` | Herní čas v sekundách; 0, když runtime nebo hodiny chybí. |
| `record_map_visit() -> void` | Odkryje malou oblast kolem hráče nezávisle na velikosti streamovaného chunku. |
| `static map_discovery_cell(at: Vector2) -> Vector2i` | Převede světové XZ do mřížky odhalování mapy. |
| `can_write_map() -> bool` | Ověří tužku nebo propisku i uvnitř hráčovy tašky. |
| `get_outdoor_temperature_c() -> float` | Odhadne venkovní teplotu podle roční a denní doby herního světa. |
| `get_local_temperature_c() -> float` | Vrací místní teplotu podle poslední kontroly načtených interiérů. |
| `request_reload() -> void` | R přebíjí po jednotlivých kusech; přerušení nevrací již vložené náboje do kapsy. |
| `nearby_containers() -> Array[ContainerComponent]` | Dostupné kontejnery v dosahu a bez stěny mezi kamerou a objektem. |
| `get_aimed_container() -> ContainerComponent` | Kontejner pod zaměřovačem; původní raycast dál obsluhuje dveře. |
| `open_container(container: ContainerComponent) -> void` | Otevře kontejner lazy, potom zobrazí inventář a jeho obsah. |
| `request_bandage(uid: String, part: int, splint: bool = false) -> void` | Zařadí ošetření konkrétní rány vybraným obvazem. |
| `treatment_options(part: int = -1) -> Array[ActionEntry]` | Všechna ošetření pro část těla (nebo celé tělo pro -1) včetně nedostupných s důvodem. Volá panel zdraví; texty jsou přeložené. |
| `request_treatment(kind: String, part: int) -> void` | Zařadí ošetření rány: vytažení střepin/kulky, šití, popáleninu nebo dezinfekci. |
| `request_medication(uid: String) -> void` | Užití léku z hlavního inventáře (analgetika, vitamíny, prášky na spaní). |
| `request_disease_treatment(uid: String) -> void` | Antibiotika proti nemoci. |
| `apply_medication(source: StringName, target: StringName, value: float, operation: CharacterModifier.Operation, hours: float) -> bool` | Zapne dočasný účinek léku; nová dávka stejného léku jen prodlouží dobu účinku. |
| `request_craft(recipe: CraftRecipe) -> void` | Zařadí recept se zvolenými surovinami z inventáře. |
| `can_craft(recipe: CraftRecipe) -> bool` | Recept je připravený, když inventář obsahuje suroviny i funkční nástroje. |
| `meets_craft_skill(recipe: CraftRecipe) -> bool` | Ověří požadovanou úroveň dovednosti receptu. |
| `has_craft_station(recipe: CraftRecipe) -> bool` | Pracovní povrch může sloužit i bez otevření jeho inventáře. |
| `knows_craft_recipe(recipe: CraftRecipe) -> bool` | Znalost plyne z profese, rysu, dočteného časopisu nebo vysoké dovednosti. |
| `has_craft_ingredients(inputs: Dictionary[String, int], matches: Dictionary[String, String]) -> bool` | Zohlední suroviny ve vlastním inventáři a otevřených kontejnerech v dosahu. |
| `get_tailoring_ingredients(material_id: String) -> Dictionary[ItemInstance, int]` | Vrátí potřebné suroviny na jednu záplatu z vlastního inventáře. |
| `request_clothing_patch(uid: String, part: int, material_id: String) -> void` | Zařadí opravu konkrétní části oděvu a přípravu jehly. |
| `request_consume(uid: String) -> void` | Vybavení položky z tašky předřadí přesun do hlavního inventáře. |
| `request_sleep() -> void` | Vybavení položky z tašky předřadí přesun do hlavního inventáře. |
| `request_read(uid: String) -> void` | Vybavení položky z tašky předřadí přesun do hlavního inventáře. |
| `set_character_build(build: CharacterBuild) -> bool` | Vybavení položky z tašky předřadí přesun do hlavního inventáře. |
| `request_equip(uid: String, slot: String) -> void` | Vybavení položky z tašky předřadí přesun do hlavního inventáře. |
| `request_action(action: TimedAction, required_tags: PackedStringArray = PackedStringArray(), approach_target: Node3D = null) -> bool` | Připraví obecnou akci s nářadím podle tagů a atomicky zařadí celou sekvenci. |
| `request_drop(uid: String) -> void` | Vyhození je přesun do perzistentního kontejneru skutečné pozice hráče. |
| `save_game() -> void` | Explicitní uložení z UI; automaticky se nic na disk neukládá. |
| `load_game() -> void` | Načtení ruší frontu, obnoví postavu i otevřené kontejnery. |
| `resume_after_death() -> void` | Po úspěšném načtení nebo vytvoření nové postavy znovu povolí hru. |
| `available_start_towns() -> PackedStringArray` | Nabídne města pouze tam, kde je načtený index terénu a budov. |
| `prepare_start_town(town: String) -> bool` | Přesune streamovací cíl do vybraného města během načítání. |
| `try_spawn_in_starter_house() -> bool` | Najde volný bod v přízemí malého domu z existujícího půdorysu. |
| `continue_world_after_death(build: CharacterBuild) -> bool` | Založí novou postavu ve stejném světě. Vybavení zůstane u místa smrti. |
| `register_corpse(parent: Node3D, id: String) -> ContainerComponent` | Přidá prohledatelné tělo se samostatnou deltou kořisti. |
| `register_container(container: ContainerComponent) -> void` | Připojí hotový kontejner ke kontextovým akcím a správě změn; generátor budov jej nepotřebuje volat. |
| `ground_at(at: Vector3) -> ContainerComponent` | Hromádka na zemi v daném metru čtverečním (předměty položené nebo nalezené hledáním). |
| `bind_zombie(zombie: Zombie) -> void` | Připojí fyzickou zombie k hráči a k jeho zraněním. |
| `toggle_flashlight(uid: String) -> void` | Přepne baterku drženou v ruce, pokud má nabití. |
| `replace_flashlight_battery(uid: String) -> void` | Vymění vyčerpanou baterii za jednu náhradní z vlastního inventáře. |
| `get_clothing_insulation() -> float` | Spočítá izolaci zakrytých částí z nepoškozených míst oděvu. |
| `get_clothing_protection(part: int, kind: BodyDamage.WoundKind) -> float` | Vrací pravděpodobnost, že některá z oblečených vrstev zachytí útok. |
| `injure_player(part: int, amount: float, opens_wound: bool) -> void` | Předá zásah od zdroje mimo pohybový systém do zdraví hráče. |
| `apply_starting_outfit(uid_prefix: String = "start") -> void` | Oblékne nové postavě oděv zvolený v creatoru (skutečné kusy se stabilními UID, stejné sestavení jako náhled). Volá se jen při nové hře; načtení uložené hry vybavení znovu nepřidává. |
| `request_barricade(door: Door, remove_board: bool) -> void` | Připraví kladivo a časovanou práci na aktuální straně dveří. |
| `forget_container(container: ContainerComponent) -> void` | Zapomene zničený kontejner (rozebraný nábytek), aby jej sken nevytvořil znovu z neplatné reference. |

### `systems/actions/`

*TimedAction drží validaci, herní délku, update/physics_update/is_complete a profil průběhu.*

#### ActionPreparation ← `RefCounted`

`systems/actions/action_preparation.gd` · 98 ř.

Obecná příprava nářadí podle tagů: vytažení z tašky → vybavení → požadovaná akce. PZ B41/B42 fronta akcí; vlastní implementace, bez změn inventáře při plánování.

| Veřejná funkce | Popis |
|---|---|
| `has_tool(inventory: InventoryComponent, tag: String) -> bool` | Ověří dostupnost použitelného nástroje i ve vnořené tašce. |

#### ActionQueue ← `Node`

`systems/actions/action_queue.gd` · 159 ř.

Fronta postavy (PZ B41/B42): pořadí akcí, průběžná validace, zrušení celé fronty. Poslouchá pouze odsimulovaný herní čas; pozastavená hra akce neposouvá.

**Signály:** `changed()`; `cancelled(reason: String)`; `action_started(action: TimedAction)`; `action_finished(action: TimedAction)`

**Exportované vlastnosti:** `actor: Node3D`; `enabled: bool`; `stamina: StaminaComponent`; `noise_emitter: NoiseEmitter`

| Veřejná funkce | Popis |
|---|---|
| `enqueue(action: TimedAction) -> bool` | Přidá akci, nikdy znovu nepřijme stejnou instanci. |
| `enqueue_sequence(sequence: Array[TimedAction]) -> bool` | Atomicky zařadí přípravy a efekt; při chybě nezařadí ani část sekvence. |
| `advance(delta_game_seconds: float) -> void` | Zpracuje čas v pořadí; přebytek času pokračuje na další akci. |
| `cancel_all(reason: String = "") -> void` | Přeruší všechny akce; žádné dokončovací efekty se nespouštějí. |
| `notify_movement() -> void` | Pohyb ruší jen akce, které chůzi nepovolují. |

#### BandageAction ← `TimedAction`

`systems/actions/bandage_action.gd` · 50 ř.

Přerušitelné přiložení obvazu nebo dlahy.

| Veřejná funkce | Popis |
|---|---|
| `is_valid() -> bool` | Ověří, že rána krvácí a obvaz zůstává v inventáři. |
| `perform() -> bool` | Spotřebuje jeden obvaz a zastaví krvácení. |
| `get_animation_id() -> StringName` | Vizualizace probíhající akce v první osobě. |
| `get_item_uids() -> PackedStringArray` | Konkrétní předmět zvýrazněný během používání. |

#### BarricadeAction ← `TimedAction`

`systems/actions/barricade_action.gd` · 41 ř.

Přibití nebo odstranění jediného prkna na vybrané straně dveří.

| Veřejná funkce | Popis |
|---|---|
| `is_valid() -> bool` | Akce vyžaduje stejné dveře, stranu, dosah a materiál až do dokončení. |
| `perform() -> bool` | Změní dveře a spotřebuje materiál nebo vrátí sundané prkno. |
| `get_animation_id() -> StringName` | Vizualizace probíhající akce v první osobě. |

#### ConsumeAction ← `TimedAction`

`systems/actions/consume_action.gd` · 68 ř.

Spotřeba jedné katalogové porce a úleva potřeb až při úspěšném dokončení.

| Veřejná funkce | Popis |
|---|---|
| `is_valid() -> bool` | Ztráta porce, vypnutí systému nebo nářadí přeruší akci bez spotřeby. |
| `perform() -> bool` | Odebere přesně jednu porci, potom změní potřeby. |
| `get_animation_id() -> StringName` | Vizualizace probíhající akce v první osobě. |
| `get_item_uids() -> PackedStringArray` | Konkrétní předmět zvýrazněný během používání. |

#### CraftAction ← `TimedAction`

`systems/actions/craft_action.gd` · 77 ř.

Časovaná ruční výroba. Před dokončením nepřesouvá ani neodebírá suroviny.

| Veřejná funkce | Popis |
|---|---|
| `is_valid() -> bool` | Ověří, že všechny vybrané suroviny zůstaly dostupné. |
| `perform() -> bool` | Spotřebuje suroviny a předá výsledek v jediné změně inventáře. |
| `get_animation_id() -> StringName` | Vizualizace probíhající akce v první osobě. |
| `get_item_uids() -> PackedStringArray` | Označí vybrané kusy, nikoli každý předmět stejného typu. |

#### DisinfectAction ← `TimedAction`

`systems/actions/disinfect_action.gd` · 44 ř.

Přerušitelné dezinfekce rány (alkohol, dezinfekce).

| Veřejná funkce | Popis |
|---|---|
| `is_valid() -> bool` | Ověří, že parte má otevřenou ránu a máme dezinfekci. |
| `perform() -> bool` | Spotřebuje dezinfekci a sníží riziko infekce. |
| `get_animation_id() -> StringName` |  |
| `get_item_uids() -> PackedStringArray` |  |

#### FireAction ← `TimedAction`

`systems/actions/fire_action.gd` · 27 ř.

Zapálení nebo uhašení objektu (FireSystem); efekt až po dokončení, nářadí se ověřuje znovu.

| Veřejná funkce | Popis |
|---|---|
| `is_valid() -> bool` |  |
| `perform() -> bool` |  |
| `get_animation_id() -> StringName` |  |
| `get_item_uids() -> PackedStringArray` |  |

#### FurnitureDisassembleAction ← `TimedAction`

`systems/actions/furniture_disassemble_action.gd` · 20 ř.

Rozebrání nábytku na materiál (prkna, hřebíky, hadry); nářadí připraví ActionPreparation.

| Veřejná funkce | Popis |
|---|---|
| `is_valid() -> bool` |  |
| `perform() -> bool` |  |
| `get_animation_id() -> StringName` |  |

#### FurnitureLiftAction ← `TimedAction`

`systems/actions/furniture_lift_action.gd` · 20 ř.

Položení přesouvaného nábytku na místo náhledu (FurnitureWork). Přerušení vrátí náhled k dalšímu výběru.

| Veřejná funkce | Popis |
|---|---|
| `is_valid() -> bool` |  |
| `perform() -> bool` |  |
| `get_animation_id() -> StringName` |  |

#### InventoryAction ← `TimedAction`

`systems/actions/inventory_action.gd` · 66 ř.

Přesun stacku a vybavení jako časované akce; stav se mění až atomicky při dokončení.

| Veřejná funkce | Popis |
|---|---|
| `is_valid() -> bool` | Validuje existenci předmětu, vlastníků, dosah a aktuální kapacitu cíle. |
| `perform() -> bool` | Dokončí právě jeden přesun nebo změnu vybavení. |
| `get_animation_id() -> StringName` | Vizualizace probíhající akce v první osobě. |
| `get_item_uids() -> PackedStringArray` | Konkrétní předmět zvýrazněný během používání. |

#### ReadAction ← `TimedAction`

`systems/actions/read_action.gd` · 47 ř.

Přerušitelné čtení; průběžně uchovává stránky, kniha se nespotřebuje.

| Veřejná funkce | Popis |
|---|---|
| `is_valid() -> bool` | Při ztrátě knihy nebo negramotnosti akce skončí bez ztráty už přečtených stránek. |
| `start() -> bool` | Zachytí rozčtení až při skutečném startu ve frontě. |
| `update(_seconds: float) -> void` | Přepočet délky akce zachová dosažené stránky i procento průběhu. |
| `get_animation_id() -> StringName` | Vizualizace probíhající akce v první osobě. |
| `get_item_uids() -> PackedStringArray` | Konkrétní předmět zvýrazněný během používání. |

#### RemoveBulletAction ← `TimedAction`

`systems/actions/remove_bullet_action.gd` · 37 ř.

Přerušitelné vytahování kulky z rány (pinzeta / chirurgické kleště).

| Veřejná funkce | Popis |
|---|---|
| `is_valid() -> bool` | Ověří, že parte má kulku v ráně a máme nástroj. |
| `perform() -> bool` | Vytáhne kulku a změní ránu na hlubokou (vyžaduje šití). |
| `get_animation_id() -> StringName` |  |
| `get_item_uids() -> PackedStringArray` |  |

#### RemoveGlassAction ← `TimedAction`

`systems/actions/remove_glass_action.gd` · 38 ř.

Přerušitelné vytahování střepin skla z rány.

| Veřejná funkce | Popis |
|---|---|
| `is_valid() -> bool` | Ověří, že parte má střepiny a máme pinzetu. |
| `perform() -> bool` | Vytáhne střepiny a změní ránu na otevřenou. |
| `get_animation_id() -> StringName` |  |
| `get_item_uids() -> PackedStringArray` |  |

#### RestAction ← `TimedAction`

`systems/actions/rest_action.gd` · 29 ř.

Přerušitelný odpočinek na sedadle obnovuje krátkodobou výdrž, nenahrazuje spánek.

| Veřejná funkce | Popis |
|---|---|
| `is_valid() -> bool` | Odpočinek platí jen u dosažitelného sedadla v bezpečí. |
| `update(seconds: float) -> void` | Zachová výdrž získanou před přerušením. |
| `is_complete() -> bool` | Po plném zotavení není nutné čekat celý limit. |
| `get_animation_id() -> StringName` | Vizualizace probíhající akce v první osobě. |

#### SleepAction ← `TimedAction`

`systems/actions/sleep_action.gd` · 48 ř.

Přerušitelný odpočinek na místě; snižuje únavu jen za skutečně odspaný čas. TODO(phase-8): postele, kvalita spánku, budík a spánkové rysy.

| Veřejná funkce | Popis |
|---|---|
| `is_valid() -> bool` | Ohrožení, zásah nebo ruční zrušení probudí postavu přes stávající frontu. |
| `update(seconds: float) -> void` | Úleva je průběžná, přerušení nevrací už odspaný čas. |
| `is_complete() -> bool` | Probudí i před koncem limitu, pokud únava zmizela. |
| `perform() -> bool` | Po probuzení se vrátí běžný čas. |
| `stop() -> void` | Ruční přerušení také ukončí zrychlený čas. |
| `get_animation_id() -> StringName` | Vizualizace probíhající akce v první osobě. |

#### SplintAction ← `TimedAction`

`systems/actions/splint_action.gd` · 32 ř.

Přerušitelné nasazení dlahy na zlomeninu.

| Veřejná funkce | Popis |
|---|---|
| `is_valid() -> bool` | Ověří, že parte má zlomeninu a máme dlahu. |
| `perform() -> bool` | Spotřebuje dlahu a zafixuje zlomeninu. |
| `get_animation_id() -> StringName` |  |
| `get_item_uids() -> PackedStringArray` |  |

#### StitchAction ← `TimedAction`

`systems/actions/stitch_action.gd` · 43 ř.

Přerušitelné šití hluboké rány (jehla + nit / chirurgická jehla).

| Veřejná funkce | Popis |
|---|---|
| `is_valid() -> bool` | Ověří, že parte má hlubokou ránu a máme jehlu s nití. |
| `perform() -> bool` | Spotřebuje nit a zašije ránu. |
| `get_animation_id() -> StringName` |  |
| `get_item_uids() -> PackedStringArray` |  |

#### TailorAction ← `TimedAction`

`systems/actions/tailor_action.gd` · 44 ř.

Časovaná záplata opraví právě jednu díru a spotřebuje nit a látku.

| Veřejná funkce | Popis |
|---|---|
| `is_valid() -> bool` | Ověří, že oděv, díra i všechny pomůcky jsou stále dostupné. |
| `perform() -> bool` | Spotřebuje materiál a uloží ochranu záplaty před jediným oznámením změny. |
| `get_animation_id() -> StringName` | Vizualizace probíhající akce v první osobě. |
| `get_item_uids() -> PackedStringArray` | Opravovaný oděv i skutečně vybrané suroviny. |

#### TakeMedicationAction ← `TimedAction`

`systems/actions/take_medication_action.gd` · 52 ř.

Přerušitelné užití léku (analgetika, vitamíny, prášky na spaní); účinek dočasně přidá runtime. TODO(phase-9): antidepresiva a beta-blokátory nemají stres/smutek ve statistikách, předávkování zatím není.

| Veřejná funkce | Popis |
|---|---|
| `is_valid() -> bool` | Ověří, že lék je v inventáři a jeho účinek umíme použít. |
| `perform() -> bool` | Spotřebuje jednu dávku a zapne dočasný modifikátor. |
| `get_animation_id() -> StringName` |  |
| `get_item_uids() -> PackedStringArray` |  |

#### TimedAction ← `RefCounted`

`systems/actions/timed_action.gd` · 92 ř.

Jedna časovaná akce (fronta podle PZ B41/B42); stav vzniká při startu. Implementace konkrétní akce přepíše validaci a perform; před dokončením nemění svět.

| Veřejná funkce | Popis |
|---|---|
| `is_valid() -> bool` | Platnost před startem, při průběhu i bezprostředně před dokončením. |
| `start() -> bool` | Spustí akci; lze spustit jen jednou. |
| `perform() -> bool` | Provede atomický efekt. False znamená, že se efekt nepodařil a fronta se zruší. |
| `update(_delta_game_seconds: float) -> void` | Průběžné efekty konkrétní akce; fronta dodá jen skutečně spotřebovaný herní čas. |
| `physics_update(_delta_real_seconds: float) -> void` | Krok fyzikálních příprav v reálném čase; neurychluje pohyb fyzikálního těla. |
| `is_complete() -> bool` | Běžná akce končí vyčerpáním délky, fyzikální příprava může čekat na dosažení cíle. |
| `stop() -> void` | Ukončí akci bez efektu. |
| `rescale_duration(new_duration_game_seconds: float) -> void` | Přepočítá zbytek délky při změně modifikátorů, bez ztráty procenta průběhu. |
| `get_progress() -> float` | Podíl dokončené akce pro HUD. |
| `get_animation_id() -> StringName` | Identifikátor vizuální prezentace akce, nezávislý na provedení efektu. |
| `get_item_uids() -> PackedStringArray` | Předměty skutečně používané touto akcí, pro indikaci průběhu v inventáři. |

#### TimedActionProfile ← `Resource`

`systems/actions/timed_action_profile.gd` · 10 ř.

Laditelný průběh akce: hluk, námaha a identifikátor animace (kompozice dle PZ B41/B42). Konkrétní intenzity jsou vlastní herní ladění; nejde o převzatá data PZ.

**Exportované vlastnosti:** `noise_radius_m: float`; `noise_interval_real_seconds: float`; `exertion_per_game_minute: float`; `animation_id: StringName`

#### TreatBurnAction ← `TimedAction`

`systems/actions/treat_burn_action.gd` · 49 ř.

Přerušitelné ošetření popáleniny (voda, gel, obvaz).

| Veřejná funkce | Popis |
|---|---|
| `is_valid() -> bool` | Ověří, že parte má popáleninu a máme vodu/gel/obvaz. |
| `perform() -> bool` | Ošetří popáleninu a změní na otevřenou ránu (pokud byla těžká) nebo uzdraví (pokud lehká). |
| `get_animation_id() -> StringName` |  |
| `get_item_uids() -> PackedStringArray` |  |

#### TreatDiseaseAction ← `TimedAction`

`systems/actions/treat_disease_action.gd` · 62 ř.

Přerušitelné léčení nemoci lékem.

| Veřejná funkce | Popis |
|---|---|
| `is_valid() -> bool` | Ověří, že máme nemoc a správný lék. |
| `perform() -> bool` | Spotřebuje lék a pokusí se nemoc vyléčit (šance podle síly léku). |
| `get_animation_id() -> StringName` |  |
| `get_item_uids() -> PackedStringArray` |  |

#### WalkToAction ← `TimedAction`

`systems/actions/walk_to_action.gd` · 93 ř.

Krátký přímý přístup k objektu přes původní fyziku hráče (FPS adaptace fronty PZ). Nehledá cestu přes místnosti; při překážce, změně patra nebo ztrátě cíle frontu zruší.

| Veřejná funkce | Popis |
|---|---|
| `is_valid() -> bool` | Zkontroluje existenci cíle a limity krátkého přístupu ještě před pohybem. |
| `start() -> bool` | Zapne pouze směr chůze; neteleportuje a neobchází kolize ani step-up. |
| `physics_update(delta_real_seconds: float) -> void` | Sleduje postup v reálném čase, takže zrychlení nemůže hráče teleportovat. |
| `is_complete() -> bool` | Příprava skončí až skutečným dosažením dosahu. |
| `perform() -> bool` | Uvolní automatické ovládání a dovolí navazující akci. |
| `stop() -> void` | Zrušení libovolným důvodem vždy vrátí ruční ovládání. |
| `get_progress() -> float` | Průběh podle skutečné vzdálenosti, nikoli podle odpočtu čekání. |
| `get_animation_id() -> StringName` | Vizualizace probíhající akce v první osobě. |

#### WorldObjectAction ← `TimedAction`

`systems/actions/world_object_action.gd` · 31 ř.

Časovaná práce se zařízením; před efektem znovu ověří dosah, objekt a jeho aktuální stav.

| Veřejná funkce | Popis |
|---|---|
| `is_valid() -> bool` | Stream-out, nedostupná voda/proud nebo ztráta nádoby akci přeruší. |
| `perform() -> bool` | Efekt zařízení vznikne až při dokončení. |
| `get_animation_id() -> StringName` | Zařízení určuje konkrétní pohyb rukou, například mytí nebo napouštění. |
| `get_item_uids() -> PackedStringArray` | Konkrétní předmět zvýrazněný během používání. |

### `systems/combat/`

*MeleeCombat řídí přípravu, jediný okamžik zásahu a zotavení. CombatTargeting vybírá cíle fyzikálním dotazem v dosahu/úhlu a ověřuje překážky. Damage/loot nadále používají existující Zombie, inventář a SurvivalRuntime. CombatConfig je autorské ladění FPS adaptace B42; faktické parametry dostupných zbraní se importují z místní instalace, nikoli herní Java implementace.*

#### CombatConfig ← `Resource`

`systems/combat/combat_config.gd` · 38 ř.

Parametry FPS soubojů; číselné převody a časování jsou vlastní adaptace pravidel B42.

**Exportované vlastnosti:** `enabled: bool`; `multi_hit_enabled: bool`; `impact_fraction: float`; `swing_half_angle_deg: float`; `shove_half_angle_deg: float`; `ground_half_angle_deg: float`; `target_radius_m: float`; `maximum_height_difference_m: float`; `source_damage_unit_hp: float`; `damage_per_strength_level: float`; `damage_per_weapon_level: float`; `critical_bonus_per_level: float`; `maximum_query_results: int`; `default_minimum_reach_m: float`; `default_critical_chance: float`; `default_critical_multiplier: float`; `blunt_knockdown_chance: float`; `ground_damage_multiplier: float`; `exhaustion_minimum_damage: float`; `strain_per_swing: float`; `strain_recovery_per_game_hour: float`; `strain_damage_penalty: float`; `strain_speed_penalty: float`; `weapon_xp_per_contact: float`; `stance_move_multiplier: float`; `stance_move_bonus_per_nimble: float`; `firearm_hip_spread_degrees: float`; `firearm_aim_spread_degrees: float`; `firearm_settle_seconds: float`; `firearm_movement_spread_degrees: float`; `firearm_head_multiplier: float`; `reload_seconds_per_round: float`; `reload_speed_per_level: float`; `weapon_push_speed_scale: float`

#### CombatTargeting ← `RefCounted`

`systems/combat/combat_targeting.gd` · 40 ř.

Omezený fyzikální výběr před hráčem, s kontrolou výšky, překážek a prioritou stojících.

| Veřejná funkce | Popis |
|---|---|
| `static select(actor: Player, reach: float, half_angle_deg: float, force_ground: bool, limit: int, config: CombatConfig) -> Array[Zombie]` | Vrací nejvýše jeden nebo datově povolený počet skutečně dosažitelných cílů. |

#### MeleeAttack ← `RefCounted`

`systems/combat/melee_attack.gd` · 15 ř.

Neměnný záměr jednoho švihu; konkrétní cíl se znovu ověřuje až v okamžiku kontaktu.

#### MeleeCombat ← `Node`

`systems/combat/melee_combat.gd` · 54 ř.

Stavový automat útoku: zásah se provede právě jednou během animace, nikdy při kliknutí.

**Signály:** `impact(attack: MeleeAttack)`; `ended()`

| Veřejná funkce | Popis |
|---|---|
| `begin(next: MeleeAttack) -> bool` | Zahájí pouze nový útok po skončení předchozího. |
| `advance(delta: float) -> void` | Reálný čas se předává jen při PLAYING; pauza neposouvá zásah. |
| `cancel() -> void` | Zrušení po smrti, loadu nebo změně scény nezpůsobí opožděný zásah. |

#### ReloadAction ← `TimedAction`

`systems/combat/reload_action.gd` · 56 ř.

Přebíjení po nábojích: přerušení zachová již vložené kusy, nevytvoří munici navíc.

| Veřejná funkce | Popis |
|---|---|
| `is_valid() -> bool` |  |
| `update(delta_game_seconds: float) -> void` |  |
| `is_complete() -> bool` |  |
| `perform() -> bool` |  |
| `get_animation_id() -> StringName` |  |
| `rescale_duration(new_duration_game_seconds: float) -> void` |  |
| `get_item_uids() -> PackedStringArray` | Konkrétní předmět zvýrazněný během používání. |

### `systems/health/`

*První část fáze 9. Tvrdý dopad poškodí obě nohy, zranění se hojí s herním časem.*

#### BodyDamage ← `RefCounted`

`systems/health/body_damage.gd` · 648 ř.

Zdraví jednotlivých částí těla; slovník obsahuje pouze poškozené části.

| Veřejná funkce | Popis |
|---|---|
| `land(speed: float) -> float` | Zaznamená dopad v m/s a vrátí součet nového poškození. |
| `injure(part: int, amount: float, opens_wound: bool, kind: WoundKind = WoundKind.OPEN) -> float` | Přidá poškození konkrétní části z fyziky nebo útoku a vrátí skutečný přírůstek. |
| `recover_minute() -> void` | Obnoví část zdraví za uplynulou herní minutu. |
| `is_wound_infected(part: int) -> bool` |  |
| `has_infected_wound() -> bool` |  |
| `treat_wound_infections() -> void` | Antibiotika: všechny záněty ran ustoupí pod práh a rány se berou jako vyčištěné. |
| `restore_wound_infection(state: Variant) -> void` |  |
| `get_disease_severity() -> float` | Síla příznaků nemoci 0–1: nastupují, vrcholí v polovině průběhu a odeznívají. |
| `add_poison(severity: float) -> void` | Přidá otravu (sčítá se, nejvýše 1). |
| `is_poison_lethal() -> bool` | Otrava zničila břicho: smrt. |
| `get_pain_level() -> int` | Bolest odvozuje od nejhůře poraněné části. |
| `get_raw_pain_level() -> int` | Bolest bez vlivu léků (pro panel zdraví). |
| `get_movement_multiplier() -> float` | Vrátí zpomalení podle více poškozené holeně. |
| `get_endurance_regeneration_multiplier() -> float` | Vrátí násobič obnovy výdrže podle ztráty krve. |
| `expose_to_infection(kind: WoundKind, mode: SandboxConfig.ZombieTransmission, roll: float, duration_roll: float, mortality: SandboxConfig.ZombieMortality = SandboxConfig.ZombieMortality.DAYS_2_TO_3) -> void` | Vyhodnotí přenos. Trvání se nastaví jen při prvním nakažení. |
| `advance_infection(game_seconds: float) -> void` | Posune průběh po skutečně uplynulých herních sekundách. |
| `get_sickness_level() -> int` | Vrátí stupeň příznaků. První pětina průběhu je bez příznaků. |
| `is_infection_terminal() -> bool` | Smrtelná nákaza dospěla na konec průběhu. |
| `restore_infection(state: Variant, lethal: bool = true) -> void` | Obnoví čas průběhu, staré sloty nemají aktivní nákazu. |
| `apply_disease(kind: DiseaseKind, duration_hours: float = 0.0) -> void` | Aplikuje nemoc (otrava jídlem, rýma, nemoc z mrtvol, otrava). |
| `advance_disease(game_seconds: float) -> void` | Posune průběh nemoci po uplynulých herních sekundách. |
| `get_disease_level() -> int` | Vrátí stupeň příznaků nemoci (0-4). |
| `get_disease_label() -> String` | Vrátí název nemoci pro UI. |
| `cure_disease() -> void` | Léčí nemoc (léky, odpočinek). |
| `get_overall_health() -> float` | Vypočítá celkové zdraví postavy jako vážený průměr částí (PZ vzorec). Hlava a trup mají vyšší váhu. |
| `restore_blood(state: Variant) -> void` | Načte množství krve; starý slot používá plnou hodnotu. |
| `can_bandage(part: int) -> bool` | Vrátí, zda část krvácí a lze ji obvázat. |
| `get_wound_label(part: int) -> String` | Vrátí český název konkrétního typu otevřené rány. |
| `restore_wound_kinds(state: Variant) -> void` | Obnoví typy ran. Starší slot zachová obecný popis. |
| `restore_disinfected(state: Variant) -> void` | Obnoví dezinfikované rány; platí jen pro existující rány. |
| `capture_disease_state() -> Dictionary` | Uloží stav nemoci pro save. |
| `restore_disease(state: Variant) -> void` | Obnoví stav nemoci ze save. |
| `is_bandage_dirty(part: int) -> bool` | Zakrvácený obvaz stále zastavuje krvácení, ale omezuje hojení. |
| `apply_bandage(part: int, dirty: bool = false) -> void` | Přiloží obvaz nebo hadry; špinavý materiál zastaví krvácení s omezeným hojením. |
| `restore_bandage_minutes(state: Variant) -> void` | Obnoví stáří obvazů na platných ošetřených ranách. |
| `blocks_sprint() -> bool` | Zlomenina nosné části těla blokuje sprint. |
| `can_splint(part: int) -> bool` | Zlomeninu lze zafixovat jednou dlahou. |
| `restore_fractures(state: Variant) -> void` | Obnoví zlomeniny pouze u existujících poraněných částí. |
| `restore_wounds(state: Variant) -> void` | Uloží rány a stav obvazů samostatně kvůli kompatibilitě starších slotů. |
| `restore_state(state: Variant) -> void` | Načte platné poškození; starší slot bez zdraví začíná bez zranění. |
| `capture_state() -> Dictionary` | Uloží kompletní stav zdraví pro save. |

#### HealthConfig ← `Resource`

`systems/health/health_config.gd` · 69 ř.

Ladění zranění z dopadu a samovolného hojení.

**Exportované vlastnosti:** `injury_speed_mps: float`; `damage_per_excess_mps: float`; `recovery_per_game_hour: float`; `wound_speed_mps: float`; `fracture_speed_mps: float`; `fracture_recovery_per_game_hour: float`; `splinted_recovery_per_game_hour: float`; `splint_game_seconds: float`; `bleed_damage_per_minute: float`; `bandage_game_seconds: float`; `bandage_clean_minutes: int`; `dirty_bandage_recovery_multiplier: float`; `blood_loss_per_wound_minute: float`; `blood_recovery_per_minute: float`; `max_leg_speed_penalty: float`; `max_blood_regeneration_penalty: float`; `scratch_transmission_chance: float`; `laceration_transmission_chance: float`; `infection_duration_hours: Vector2`; `infection_regeneration_penalty: float`; `food_poisoning_duration_hours: Vector2`; `cold_duration_hours: Vector2`; `corpse_sickness_duration_hours: Vector2`; `poisoning_duration_hours: Vector2`; `disease_recovery_per_game_hour: float`; `disease_regeneration_penalty: float` – Nejvyšší postih obnovy výdrže a rychlosti pohybu na vrcholu nemoci.; `disease_speed_penalty: float`; `food_poisoning_sickness_threshold: float` – Zdroje nemocí (ADR-108): nevolnost ze zkaženého jídla, od které propukne otrava jídlem; hodiny podchlazení (stupeň 2+) do nachlazení; hodiny u mrtvol (`corpse_sickness_radius_m`, aspoň `corpse_sickness_min_corpses`) do nemoci z mrtvol. Čítače mimo zdroj klesají stejnou rychlostí.; `cold_exposure_hours: float`; `corpse_exposure_hours: float`; `corpse_sickness_radius_m: float`; `corpse_sickness_min_corpses: int`; `wound_infection_open_per_hour: float`; `wound_infection_dirty_per_hour: float`; `wound_infection_clean_per_hour: float`; `wound_infection_decay_per_hour: float`; `wound_infection_threshold: float`; `wound_infection_damage_per_hour: float`; `deep_wound_stitch_game_seconds: float`; `glass_removal_game_seconds: float`; `bullet_removal_game_seconds: float`; `burn_treatment_game_seconds: float`; `medication_game_seconds: float`; `poison_damage_per_minute: float` – Otrava (jedovaté rostliny a houby): poškození břicha a hrudníku za minutu při síle 1, pokles síly za hodinu.; `poison_decay_per_hour: float`; `clothing_damage_per_block: float`; `tailoring_real_seconds: float`; `tailoring_speed_per_level: float`; `tailoring_patch_bonus_per_level: float`; `tailoring_patch_factors: Dictionary[String, float]`

### `systems/interaction/`

*ActionProvider vrací Array`ActionEntry`, včetně zakázaných akcí s důvodem.*

#### ActionEntry ← `RefCounted`

`systems/interaction/action_entry.gd` · 20 ř.

Jedna dostupná nebo zakázaná položka kontextového menu; texty překládá volající.

| Veřejná funkce | Popis |
|---|---|
| `activate() -> void` | Spustí dostupnou akci; nedostupné položky nikdy nevolají efekt. |

#### ActionProvider ← `Node`

`systems/interaction/action_provider.gd` · 18 ř.

Komponenta objektu světa pro radiální menu; rozšiřuje výchozí Interactable.

| Veřejná funkce | Popis |
|---|---|
| `get_actions(character: Node3D) -> Array[ActionEntry]` | Vrátí i nedostupné akce s vysvětlením; konkrétní objekt dodává resolver. |

### `systems/inventory/`

*InventoryComponent vlastní strom ItemInstance.contents. Přesuny jsou atomické, kontrolují*

#### InventoryComponent ← `Node`

`systems/inventory/inventory_component.gd` · 356 ř.

Inventář vlastníka nebo kontejneru, vnořené tašky a vybavení (model PZ B41/B42). Úpravy obsahu provádějí časované akce; přenos je atomický a kontroluje cykly.

**Signály:** `changed()`

**Exportované vlastnosti:** `config: InventoryConfig`; `hard_capacity: bool`; `enabled: bool`; `player_owned: bool` – Oblíbené předměty lze přesouvat mezi vlastními taškami, ne odložit do světa.

| Veřejná funkce | Popis |
|---|---|
| `find(uid: String) -> ItemInstance` | Vyhledá předmět i uvnitř tašek. |
| `consume_one(uid: String) -> bool` | Odebere jednu porci a při spotřebování poslední vyčistí i vybavení. |
| `collect_ingredients(remaining: Dictionary[String, int], matches: Dictionary[String, String]) -> Dictionary[ItemInstance, int]` | Vybere část surovin i uvnitř tašek a odečte ji pouze z dočasné poptávky. |
| `can_use_ingredients(plan: Dictionary[ItemInstance, int]) -> bool` | Kontroluje původ, množství a ochranu před spotřebou vybavených nebo oblíbených kusů. |
| `consume_ingredient_plan(plan: Dictionary[ItemInstance, int]) -> void` | Uplatní předem ověřený plán bez signálu. Volající ověří všechny zdroje před první změnou. |
| `set_favorite(uid: String, favorite: bool) -> bool` | Změní označení existujícího předmětu; zmizelý předmět stav nemění. |
| `rename_item(uid: String, custom_name: String) -> bool` | Prázdný vlastní název vrací katalogové pojmenování. |
| `get_weight() -> float` | Váha s redukcí pouze u tašky přímo nošené na zádech/v ruce. |
| `get_load_level() -> int` | Stupeň zatížení 0–4 (prahy jsou v Resource). |
| `can_receive(item: ItemInstance, bag_uid: String = "", source: InventoryComponent = null) -> bool` | Ověří umístění, kapacitu všech nadřazených tašek a jedinečnost UID. |
| `transfer_count_to(uid: String, target: InventoryComponent, amount: int = 0, bag_uid: String = "") -> bool` | Atomicky přesune celý stack; neplatný přesun nezmění žádnou stranu. Nula znamená celý stack; kladný počet oddělí část se samostatným UID. |
| `transfer_to(uid: String, target: InventoryComponent, bag_uid: String = "") -> bool` | Atomicky přesune celý stack; neplatný přesun nezmění žádnou stranu. |
| `equip(uid: String, slot: String) -> bool` | Vybaví kořenový předmět; obouruční předmět obsadí obě ruce. |
| `unequip(uid: String) -> void` | Odloží předmět ze všech slotů, obsah inventáře zůstává. |
| `capture_state() -> Dictionary` | Čistá data pro globální stav postavy nebo deltu kontejneru. |
| `restore_state(state: Dictionary, database: ItemDatabase) -> bool` | Atomická obnova celého inventáře; chybný strom nepřepíše stávající obsah. |
| `worn_items() -> Array[ItemInstance]` | Jedinečné skutečně oblečené kusy v pořadí vrstev; kombinéza se vrátí pouze jednou. |
| `handoff_to(target: InventoryComponent) -> bool` | Předá celý stav prázdnému nástupci při smrti; zachová objekty UID i vybavení bez duplikace. Nejde o ruční přesun lootu: pravidla váhy obou fyzických vlastníků se zde nepřepočítávají. |

#### InventoryConfig ← `Resource`

`systems/inventory/inventory_config.gd` · 24 ř.

Ladění inventáře fáze 7; místní hodnoty váhy a délky přesunu dle SURVIVAL_MECHANICS. TODO(phase-8): kapacita ze Strength, rysů a moodles namísto pevné výchozí kapacity.

**Exportované vlastnosti:** `base_capacity: float`; `load_thresholds: PackedFloat32Array`; `speed_penalty_per_level: float`; `stamina_penalty_per_level: float`; `sprint_block_level: int`; `transfer_base_real_seconds: float`; `transfer_real_seconds_per_weight: float`; `equip_real_seconds: float`; `interaction_range_m: float`; `transfer_profile: TimedActionProfile`; `equip_profile: TimedActionProfile`; `approach_distance_m: float` – Automatický krátký přístup k interakci; nejde o navigaci celým domem.; `maximum_approach_distance_m: float`; `approach_vertical_limit_m: float`; `approach_timeout_real_seconds: float`; `approach_stall_real_seconds: float`; `approach_progress_m: float`

### `systems/items/`

*ItemDatabase atomicky validuje JSON katalog do Resource ItemDefinition. ItemInstance ukládá*

#### CharacterOutfit ← `RefCounted`

`systems/items/character_outfit.gd` · 23 ř.

Výchozí oděv postavy tvoří skutečné kusy; náhled a nová hra používají stejné sestavení.

| Veřejná funkce | Popis |
|---|---|
| `static populate(inventory: InventoryComponent, database: ItemDatabase, build: CharacterBuild, prefix: String) -> void` | Přidá pouze zvolené kusy se stabilními UID, oblečení lze později sundat a předat. |

#### ClothingData ← `Resource`

`systems/items/clothing_data.gd` · 89 ř.

Pokrytí a ochrana nositelného oděvu proti útokům zombie a počasí.

| Veřejná funkce | Popis |
|---|---|
| `static from_record(raw: Variant) -> ClothingData` | Validuje oděv načtený z katalogu. |

#### ClothingSlotConfig ← `Resource`

`systems/items/clothing_slots.gd` · 236 ř.

Konfigurace slotů oděvu: pokrytí částí těla a výchozí ochranné hodnoty.

**Exportované vlastnosti:** `slot_definitions: Dictionary` – Definice slotu: pokrytí částí těla (indexy BodyDamage.PARTS) a výchozí hodnoty.

| Veřejná funkce | Popis |
|---|---|
| `get_slot_definition(slot_id: String) -> Dictionary` | Vrátí definici slotu nebo null. |
| `get_covered_parts(slot_id: String) -> Array[int]` | Vrátí všechny ID částí těla pokrytých slotem. |
| `get_defaults(slot_id: String) -> Dictionary` | Vrátí výchozí hodnoty pro slot. |
| `is_valid_slot(slot_id: String) -> bool` | Validuje, že slot ID existuje. |
| `get_slots_by_layer() -> Array[String]` | Vrátí sloty seřazené podle vrstvy (layer) - vnitřní k vnějšímu. |

#### ConsumableData ← `Resource`

`systems/items/consumable_data.gd` · 27 ř.

Typovaná jednorázová porce jídla/pití; pracovní hodnoty vlastního katalogu. TODO(phase-8): více dávek tekutin, makroživiny, vaření a účinky zkažení.

**Exportované vlastnosti:** `hunger_relief: float`; `thirst_relief: float`; `duration_real_seconds: float`; `required_tag: String`

| Veřejná funkce | Popis |
|---|---|
| `static from_record(raw: Variant) -> ConsumableData` | Odmítne neplatné hodnoty před zpřístupněním katalogu. |

#### CookingData ← `Resource`

`systems/items/cooking_data.gd` · 26 ř.

Čas a teplota tepelné úpravy vlastní porce.

| Veřejná funkce | Popis |
|---|---|
| `static from_record(raw: Variant) -> CookingData` | Odmítne neplatné či obrácené časové meze. |

#### CraftRecipe ← `Resource`

`systems/items/craft_recipe.gd` · 116 ř.

Ověřený ruční recept z katalogu.

| Veřejná funkce | Popis |
|---|---|
| `static load_catalog(database: ItemDatabase) -> Array[CraftRecipe]` | Načte katalog a ověří odkazy na předměty. |

#### FluidData ← `Resource`

`systems/items/fluid_data.gd` · 23 ř.

Jednodruhová čistá voda v opakovaně plnitelné nádobě, objem v litrech. TODO(phase-8): obecné směsi tekutin B42, kontaminace a změna teploty.

| Veřejná funkce | Popis |
|---|---|
| `static from_record(raw: Variant) -> FluidData` | Validuje kapacitu a počáteční náplň. |

#### ItemAppearance ← `RefCounted`

`systems/items/item_appearance.gd` · 45 ř.

Vzhled konkrétního nositelného předmětu; přenos zachová barvu, variantu a opotřebení.

| Veřejná funkce | Popis |
|---|---|
| `to_dict() -> Dictionary` | Čistá data pro binární ukládání; definice předmětu ani materiál se nekopírují. |
| `static from_dict(raw: Variant) -> ItemAppearance` | Odmítne neplatné i neomezené hodnoty; staré předměty bez záznamu dostanou výchozí vzhled. |

#### ItemDatabase ← `RefCounted`

`systems/items/item_database.gd` · 154 ř.

Katalog vlastních českých předmětů; neobsahuje žádný obsah převzatý z PZ. Každý chybný záznam odmítne před zpřístupněním celého katalogu.

| Veřejná funkce | Popis |
|---|---|
| `load_catalog(path: String = "res://data/definitions/catalog/items.json") -> bool` | Načte a atomicky nahradí katalog. Chyba ponechá předchozí katalog. |
| `load_records(raw: Variant) -> bool` | Validuje čistá JSON data; použitelné také pro testy a pozdější modifikace. |
| `find(item_id: String) -> ItemDefinition` | Definice podle stabilního ID; neznámý předmět se nenahrazuje fiktivní položkou. |

#### ItemDefinition ← `Resource`

`systems/items/item_definition.gd` · 29 ř.

Neměnná definice předmětu z validovaného katalogu (kompozice dat podle PZ B42).

**Exportované vlastnosti:** `id: String`; `display_name: String`; `category: String`; `weight: float`; `tags: PackedStringArray`; `condition_max: float`; `stack_max: int`; `capacity: float`; `weight_reduction: float`; `two_handed: bool`; `color: Color`

#### ItemInstance ← `RefCounted`

`systems/items/item_instance.gd` · 195 ř.

Stav konkrétního předmětu, stabilní UID a obsah tašky; data bez uzlů a geometrie.

| Veřejná funkce | Popis |
|---|---|
| `static create(item_definition: ItemDefinition, instance_uid: String) -> ItemInstance` | Vytvoří zdravý předmět; UID určuje volající (loot používá deterministická UID). |
| `get_freshness() -> Freshness` | Určí stav podle věku a katalogových mezí ve dnech. |
| `has_aging_food() -> bool` | Zjistí, zda předmět nebo obsah tašky ještě může měnit čerstvost. |
| `age_food(hours: float) -> bool` | Přičte stáří potravině i případným potravinám v tašce. |
| `get_weight() -> float` | Úplná váha včetně obsahu bez redukce; ta platí jen pro přímo nošenou tašku. |
| `contains_uid(instance_uid: String) -> bool` | Zjistí, zda vložení UID vytvořilo cyklus nebo duplicitu. |
| `to_dict() -> Dictionary` | Binárně serializovatelný stav bez Resource objektů. |
| `static from_dict(raw: Dictionary, database: ItemDatabase, seen: Dictionary = {}, depth: int = 0) -> ItemInstance` | Obnoví strom a odmítne neznámá ID, duplicitní UID i nepřiměřenou hloubku. |

#### LiteratureData ← `Resource`

`systems/items/literature_data.gd` · 40 ř.

Typovaná učebnice: pásmo dovednosti, stránky a násobič praktických zkušeností.

| Veřejná funkce | Popis |
|---|---|
| `static from_record(raw: Variant) -> LiteratureData` | Ověří čistá katalogová data před zpřístupněním předmětu. |

#### MedicalData ← `Resource`

`systems/items/medical_data.gd` · 96 ř.

Typovaná data lékařských předmětů (obvazy, dezinfekce, léky); validace pro katalog.

**Exportované vlastnosti:** `medical_type: MedicalType`; `healing_power: float`; `disinfect_power: float`; `pain_reduction: float`; `infection_treatment: float`; `mood_effect: float`; `sleep_aid: float`; `vitamin_bonus: float`; `herbal_type: String`; `duration_hours: float`; `max_daily_doses: int`; `overdose_threshold: int`; `tags: PackedStringArray`

| Veřejná funkce | Popis |
|---|---|
| `static from_record(raw: Variant) -> MedicalData` | Validace záznamu z JSON katalogu. |

#### WardrobeGenerator ← `RefCounted`

`systems/items/wardrobe_generator.gd` · 18 ř.

Deterministické varianty konkrétních oděvů; sdílená definice ani jiná instance se nemění.

| Veřejná funkce | Popis |
|---|---|
| `static make_item(database: ItemDatabase, definition_id: String, uid: String, world_seed: int) -> ItemInstance` | UID vlastní volající; nový kus se vygeneruje pouze jednou před uložením osobního inventáře. |

### `systems/loot/`

*LootGenerator počítá vlastní tabulky deterministicky z world_seed/budovy/kontejneru.*

#### ContainerComponent ← `Node3D`

`systems/loot/container_component.gd` · 104 ř.

Kontejner světa se stabilním ID a lazy lootem; stav zapisuje jen do delty chunku.

| Veřejná funkce | Popis |
|---|---|
| `open(database: ItemDatabase, generator: LootGenerator, clock: GameClock, rarity: Dictionary, loot_enabled: bool, initial_food_age_hours: float = -1.0) -> bool` | Nejprve obnoví deltu; loot generuje pouze pokud kontejner nikdy nebyl otevřen. |
| `persist() -> void` | Změna obsahu je ihned delta; geometrie se nikdy neukládá. |

#### LootGenerator ← `RefCounted`

`systems/loot/loot_generator.gd` · 145 ř.

Vlastní lokální loot tabulky, deterministické podle světa/budovy/kontejneru (PZ B41/B42). Čistá funkce nad katalogem, bez změn geodat či generátoru budov.

| Veřejná funkce | Popis |
|---|---|
| `load_tables(database: ItemDatabase, path: String = "res://data/definitions/loot/tables.json") -> bool` | Načte tabulky a odmítne neznámá ID, pravděpodobnosti a velikosti stacků. |

### `systems/needs/`

*CharacterStats sleduje hlad, žízeň a dlouhodobou únavu po skutečném game_time_advanced.*

#### CharacterBuild ← `RefCounted`

`systems/needs/character_build.gd` · 48 ř.

Návrh vytvořené postavy, oddělený od běžící hry a souborů na disku.

| Veřejná funkce | Popis |
|---|---|
| `capture_state() -> Dictionary` | Identita a volby, odvozené bonusy se vždy počítají z katalogu. |
| `static from_state(raw: Dictionary) -> CharacterBuild` | Základní validace serializace; konflikty/rozpočet ověří CharacterCatalog. |

#### CharacterCatalog ← `RefCounted`

`systems/needs/character_catalog.gd` · 195 ř.

Katalog všech referenčních rysů a povolání, konflikty a bodový rozpočet tvorby postavy.

| Veřejná funkce | Popis |
|---|---|
| `load_catalog() -> bool` | Atomicky načte vlastní JSON s faktickým seznamem z uživatelovy instalace. |
| `get_modifiers(build: CharacterBuild) -> Array[CharacterModifier]` | Vlivy aktuálně implementovaných systémů a příznaky všech referenčních rysů. |
| `get_points(build: CharacterBuild) -> int` | Zbývající body; povolání přidává svůj rozpočet, pozitivní rysy ho spotřebují. |
| `get_traits(build: CharacterBuild) -> PackedStringArray` | Vrátí všechny vybrané i profesní rysy bez duplicit, včetně navazujících bonusů. |
| `validate(build: CharacterBuild, require_budget: bool = true) -> bool` | Ověří profesionální/získané rysy, duplicity, konflikty a případně konečný rozpočet. |
| `get_skills(build: CharacterBuild) -> Dictionary[String, int]` | Startovní úrovně: síla/kondice 5, ostatní 0, součet bonusů je omezen na 0–10. |
| `random_build(random: RandomNumberGenerator, trait_limit: int) -> CharacterBuild` | Vytvoří náhodný platný návrh s rozpočtem, konflikty a bonusy povolání. |

#### CharacterConfig ← `Resource`

`systems/needs/character_config.gd` · 12 ř.

Výchozí atributy a vlastní pracovní FPS převod síly/kondice; nejde o ověřené vzorce PZ.

**Exportované vlastnosti:** `base_strength: int`; `base_fitness: int`; `maximum_skill: int`; `capacity_at_base_strength: float`; `capacity_per_strength: float`; `endurance_cost_per_fitness: float`; `endurance_regeneration_per_fitness: float`

#### CharacterLearning ← `Node`

`systems/needs/character_learning.gd` · 127 ř.

Praktické XP, úrovně a přečtené stránky; knihy nezvyšují úroveň bez praktické zkušenosti.

**Signály:** `changed()`

**Exportované vlastnosti:** `config: LearningConfig`

| Veřejná funkce | Popis |
|---|---|
| `reset(initial_levels: Dictionary[String, int]) -> void` | Nová postava dostane profesní/rysové úrovně a žádné rozčtené knihy. |
| `read_book(id: String, pages: float) -> void` | Zapíše odčtené stránky, nikdy je neubírá a duplikát vydání nemůže bonus násobit. |
| `knows_recipe(id: String) -> bool` | Recept zná po dočtení vydání, které ho učí. |
| `get_multiplier(skill: String) -> float` | Nejvyšší bonus odpovídající aktuální úrovni, po desetinách dočtené učebnice. |
| `add_experience(skill: String, amount: float) -> bool` | Přidá praktické XP přes bonus knih a rysů; příliš vysoké/neplatné vstupy odmítá. |
| `award_broadcast(id: String, skill: String, from_seconds: float, to_seconds: float, xp_per_second: float) -> void` | Čistý stav pro samostatný globální záznam postavy. |
| `capture_state() -> Dictionary` | Čistý stav pro samostatný globální záznam postavy. |
| `restore_state(state: Dictionary) -> bool` | Atomicky odmítne chybná čísla a neznámá vydání knih. |

#### CharacterModifier ← `Resource`

`systems/needs/character_modifier.gd` · 10 ř.

Jeden datový vliv; výsledná hodnota je základ × součin MUL + součet ADD.

**Exportované vlastnosti:** `target: StringName`; `operation: Operation`; `value: float`; `source: StringName`

#### CharacterModifiers ← `Node`

`systems/needs/character_modifiers.gd` · 64 ř.

Složení vlivů rysů, povolání, moodles a vybavení bez závislosti na hráči.

| Veřejná funkce | Popis |
|---|---|
| `replace_source(source: StringName, entries: Array[CharacterModifier]) -> bool` | Atomicky nahradí konkrétní zdroj; cizí zdroje zůstanou zachované. |
| `evaluate(target: StringName, base: float) -> float` | Jednotný výpočet; pořadí přidání různých operací nemění výsledek. |
| `describe() -> Array[Dictionary]` | Vysvětlení aktivních vlivů pro panel postavy/debug. |
| `get_source_modifiers(source: StringName) -> Array[CharacterModifier]` | Vrátí modifikátory pro konkrétní zdroj (pro čtení). |

#### CharacterModifiersComponent ← `Node`

`systems/needs/character_modifiers_component.gd` · 94 ř.

Komponenta pro dotazování aktuálních modifikátorů postavy ze všech zdrojů (rysy, povolání, moodles, vybavení). Používána všemi herními systémy: boj, potřeby, inventář, jízdní vozidla, crafting atd.

| Veřejná funkce | Popis |
|---|---|
| `initialize(build: CharacterBuild) -> void` | Inicializuje s aktuálním buildu postavy a načte trait/povolání efekty. |
| `update_moodle_modifiers(entries: Array[CharacterModifier]) -> void` | Aktualizuje moodle modifikátory (voláno z MoodleManager). |
| `update_equipment_modifiers(entries: Array[CharacterModifier]) -> void` | Aktualizuje vybavení modifikátory (voláno z Inventory/Clothing systém). |
| `get_hunger_rate_multiplier() -> float` | Vrací násobič hladové rychlosti (hunger_rate). |
| `get_thirst_rate_multiplier() -> float` | Vrací násobič žíznivé rychlosti (thirst_rate). |
| `get_fatigue_rate_multiplier() -> float` | Vrací násobič únavové rychlosti (fatigue_rate). |
| `get_endurance_cost_multiplier() -> float` | Vrací násobič nákladů na výdrž (endurance_cost). |
| `get_transfer_speed_multiplier() -> float` | Vrací násobič rychlosti přesouvání předmětů (transfer_speed). |
| `get_xp_gain_multiplier() -> float` | Vrací násobič zisku XP (xp_gain). |
| `get_read_speed_multiplier() -> float` | Vrací násobič rychlosti čtení (read_speed). |
| `is_reading_allowed() -> bool` | Vrací true pokud čtení je povoleno (read_allowed) - SET operace. |
| `get_hearing_gain_multiplier() -> float` | Vrací násobič sluchu (hearing_gain). |
| `get_zombie_visibility_multiplier() -> float` | Vrací násobič viditelnosti zombie (zombie_visibility). |
| `get_vision_far_multiplier() -> float` | Vrací násobič dalekohledu (vision_far_multiplier). |
| `get_driving_power_multiplier() -> float` | Vrací násobič výkonu motoru (driving_power). |
| `get_driving_max_speed_multiplier() -> float` | Vrací násobič maximální rychlosti vozidla (driving_max_speed). |
| `get_driving_noise_multiplier() -> float` | Vrací násobič hluku vozidla (driving_noise). |
| `is_sprint_allowed() -> bool` | Vrací true pokud sprint je povolen (sprint_allowed) - SET operace. |
| `evaluate(target: StringName, base: float = 1.0) -> float` | Generický dotaz pro cokoliv jiného. |
| `describe() -> Array[Dictionary]` | Vrací popis aktivních modifikátorů pro debug/UI. |

#### CharacterOption ← `Resource`

`systems/needs/character_option.gd` · 51 ř.

Vlastní typovaná definice rysu/povolání; referenční číselné údaje jsou auditované z instalace PZ.

| Veřejná funkce | Popis |
|---|---|
| `static from_record(raw: Variant) -> CharacterOption` | Parsuje pouze data; nevykonává kód z instalace referenční hry. |

#### CharacterPresetStore ← `RefCounted`

`systems/needs/character_preset_store.gd` · 67 ř.

Uložené návrhy postavy oddělené od herních slotů.

| Veřejná funkce | Popis |
|---|---|
| `read(path: String) -> Dictionary[String, CharacterBuild]` | Načte pojmenované a strukturálně platné návrhy. Chybný soubor se nepřepisuje. |
| `save(path: String, name: String, build: CharacterBuild) -> bool` | Uloží jeden návrh, přičemž zachová ostatní profily v souboru. |
| `erase(path: String, name: String) -> bool` | Odstraní pouze zvolený profil. |

#### CharacterStats ← `Node`

`systems/needs/character_stats.gd` · 161 ř.

Hlad, žízeň a dlouhodobá únava v herním čase; Endurance zůstává ve StaminaComponent. TODO(phase-8): další staty, modifikátory a úplné účinky moodles.

**Signály:** `changed()`

**Exportované vlastnosti:** `config: NeedsConfig`

| Veřejná funkce | Popis |
|---|---|
| `advance(seconds: float) -> void` | Přidá pouze skutečně uplynulý herní čas; vypnutí nemá doháněcí dluh. |
| `get_level(stat: String) -> int` | Závažnost 0–4 s hysterezí; vypnutý systém nemá aktivní moodles. |
| `get_temperature_level(hot: bool) -> int` | Vrací počet překročených teplotních prahů pro teplo nebo chlad. |
| `add_rotten_food_sickness() -> void` | Přidá nevolnost za zkaženou porci. |
| `nourish(hunger_relief: float, thirst_relief: float) -> void` | Sníží potřeby po úspěšném příjmu porce a aktualizuje moodles. |
| `update_body_temperature(ambient_c: float, activity: float, insulation: float = 0.0) -> void` | Přepočítá teplo za jednu herní minutu podle prostředí, promočení a námahy. |
| `wet_from_wading() -> void` | Přidá promočení za minutu brodění a aktualizuje stupeň mokra. |
| `wash_body(amount: float) -> void` | Smyje nečistoty a ponechá tělo mokré. |
| `reset() -> void` | Stav nové postavy bez zápisu na disk. |
| `capture_state() -> Dictionary` | Čistá data potřeb, nezávislá na inventáři a prostředí. |
| `restore_state(state: Dictionary) -> bool` | Neplatný save nezmění ani část stavu. |
| `wet_from_rain(intensity: float) -> void` | Přidá promočení za minutu venku podle skutečné intenzity srážek. |

#### LearningConfig ← `Resource`

`systems/needs/learning_config.gd` · 9 ř.

Ladění progrese a čtení; XP prahy jsou zatím pracovní vyvážení vlastní hry.

**Exportované vlastnosti:** `enabled: bool`; `minutes_per_page: float`; `xp_thresholds: PackedFloat32Array`

#### MoodleEffect ← `Resource`

`systems/needs/moodle_effect.gd` · 8 ř.

Datový efekt od minimální úrovně konkrétní potřeby; modifikátor je samostatná kompozice.

**Exportované vlastnosti:** `stat: String`; `minimum_level: int`; `modifier: CharacterModifier`

#### MoodleManager ← `RefCounted`

`systems/needs/moodle_manager.gd` · 81 ř.

Načítá a aplikuje efekty moodles z moodle_effects.json na CharacterModifiers.

| Veřejná funkce | Popis |
|---|---|
| `load_effects() -> bool` | Načte efekty z JSON souboru. |
| `get_moodle_level(moodle_id: String, stats: CharacterStats, health: BodyDamage = null) -> int` | Vrací úroveň moodle podle jména, zkontroluje jak CharacterStats tak BodyDamage. |
| `update_modifiers(stats: CharacterStats, modifiers: CharacterModifiers, health: BodyDamage = null) -> void` | Aktualizuje aktivní modifikátory podle současných úrovních moodles. |

#### NeedsConfig ← `Resource`

`systems/needs/needs_config.gd` · 48 ř.

Pracovní ladění potřeb podle SURVIVAL_MECHANICS §6, dosud neověřená shoda s PZ.

**Exportované vlastnosti:** `resting_body_temperature_c: float`; `rain_wetness_per_minute: float`; `wet_cooling_c: float`; `wading_wetness_per_minute: float`; `body_heat_loss_per_degree: float`; `body_rest_heat: float`; `body_run_heat: float`; `body_heat_response: float`; `cold_thresholds_c: PackedFloat32Array`; `heat_thresholds_c: PackedFloat32Array`; `heat_thirst_per_level: float`; `rotten_food_sickness: float`; `burnt_food_relief_multiplier: float`; `food_sickness_recovery_per_hour: float`; `food_sickness_endurance_penalty: float`; `enabled: bool`; `hunger_per_hour: float`; `thirst_per_hour: float`; `fatigue_per_hour: float`; `drying_per_hour: float`; `sleep_recovery_per_hour: float`; `sleep_hours: float`; `hunger_thresholds: PackedFloat32Array`; `thirst_thresholds: PackedFloat32Array`; `fatigue_thresholds: PackedFloat32Array`; `wetness_thresholds: PackedFloat32Array`; `hysteresis: float`; `effects: Array[MoodleEffect]`; `base_weight_kg: float`; `base_calories_per_day: float`; `active_calories_per_day: float`; `calories_per_kg: float`; `overweight_threshold_kg: float`; `obese_threshold_kg: float`; `underweight_threshold_kg: float`; `very_underweight_threshold_kg: float`; `emaciated_threshold_kg: float`; `protein_strength_multiplier: float`; `protein_fitness_multiplier: float`; `low_protein_penalty: float`

#### SleepConditions ← `Resource`

`systems/needs/sleep_conditions.gd` · 68 ř.

Podmínky spánku (podložka, deka, hluk, světlo, bolest, rysy) a jejich vliv na kvalitu a regeneraci. Samotný spánek je časovaná akce SleepAction v systems/actions. TODO(phase-8): zatím nenapojeno na SleepAction.

**Exportované vlastnosti:** `surface_quality: float`; `has_blanket: bool`; `has_pillow: bool`; `noise_level: float`; `light_level: float`; `pain_level: float`; `restless_sleeper: bool`; `insomniac: bool`; `needs_more_sleep: bool`; `needs_less_sleep: bool`; `sleep_duration_hours: float`

| Veřejná funkce | Popis |
|---|---|
| `calculate_sleep_quality() -> float` | Vypočítá kvalitu spánku 0-1 podle podmínek. |
| `get_sleep_threshold() -> float` | Vrací minimální únavu potřebnou k usnutí (0-1). |
| `get_wake_chance_per_minute() -> float` | Vrací pravděpodobnost probuzení za minutu (0-1). |
| `get_fatigue_recovery_per_hour() -> float` | Vypočítá regeneraci únavy za herní hodinu spánku. |
| `get_needs_recovery_per_hour() -> float` | Vypočítá regeneraci potřeb (hlad, žízeň) za herní hodinu spánku. |
| `should_force_sleep(fatigue: float) -> bool` | Vrací true pokud by postava měla usnout nuceně (únava >= 0.95). |

### `systems/rendering/apge_gi/`

***APGE GI** (ADR-137) – odražené světlo od země podle patentu Take-Two **US12263404B2** (bounce map).*

#### apge_amv.gd ← `Node`

`systems/rendering/apge_gi/apge_amv.gd` · 234 ř.

APGE AMV (ADR-140): Ambient Mask Volumes podle patentu Take-Two US12263404B2. Objem „ambient cube“ (zakrytí oblohy v 6 směrech) promítnutý na terén, ve dvou vrstvách podle vzdálenosti (patent: hrubý terén pro horizont + jemný terén streamovaný u kamery, sonda á 2 m): - blízká vrstva: 128 × 128 buněk po 2 m (256 m), výšky překážek z paprsků shora (budovy, terén) s rozpočtem na snímek; - vzdálená vrstva: 128 × 128 buněk po 8 m (1 km), překážky jen z terénu (výpočet ve vlákně). Ambient cube spočte GPU (apge_amv_bake.gdshader) do atlasu, materiály PS1 ho čtou jako AO (apge_gi.gdshaderinc). Vrstva se přepočítá, když se kamera vzdálí o 15 % plochy; do té doby platí stará (dvojí buffer, bez blikání).

| Veřejná funkce | Popis |
|---|---|
| `configure(values: Dictionary) -> void` |  |

#### apge_gi.gd ← `Node`

`systems/rendering/apge_gi/apge_gi.gd` · 238 ř.

APGE GI (ADR-137): globální osvětlení odrazem od země podle patentu Take-Two US12263404B2 („bounce map“). 1. Ortografická kamera shora (SubViewport, HDR) vykreslí scénu osvětlenou sluncem → odražené světlo po texelech. 2. Druhý SubViewport mapu rozmaže (box blur z patentu) – z něj čtou materiály (ne z mapy, která se právě kreslí). 3. Výška země (vlastní výřez apge_gi_height_area) se počítá ve vlákně z terénu (`ChunkManager` poskytovatelé), bez terénu z paprsku pod kamerou. Odchylka od patentu: střechy budov nejsou v mapě výšek (patent bere hloubku shora). 4. Globální uniformy apge_gi_* čte apge_gi.gdshaderinc (materiály PS1); počet vzorků klesá se vzdáleností. Mapa sleduje aktivní kameru po krocích texelu (bez mihotání) a obnovuje se s frekvencí podle kvality. Uzel vzniká jako dítě WorldEnvironment podle jeho vlastností „APGE GI“ (SceneNodeTypes) nebo ručně.

| Veřejná funkce | Popis |
|---|---|
| `configure(values: Dictionary) -> void` | Nastavení z vlastností WorldEnvironment (klíče apge_gi_*). |

### `systems/rendering/apge_rt/`

***APGE RT** (ADR-142) – hardwarový ray tracing nablízko přes `RenderingDevice` Godotu 4.7 (Vulkan, GPU s RT).*

#### apge_rt.gd ← `Node`

`systems/rendering/apge_rt/apge_rt.gd` · 192 ř.

APGE RT (ADR-142): ray tracing nablízko – uzel pod WorldEnvironment („_ApgeRT“). Připojí `CompositorEffect` (apge_rt_effect.gd) do kompozitoru prostředí a z hlavního vlákna mu dodává scénu kolem kamery: viditelné MeshInstance3D a MultiMeshInstance3D v okruhu `radius_m` (rychlý dotaz RenderingServer .instances_cull_aabb), geometrii nových meshů (jednou na mesh → BLAS) a směr ke slunci (první DirectionalLight3D). Vyžaduje Vulkan s RT; jinak se jen ohlásí a nic nedělá.

| Veřejná funkce | Popis |
|---|---|
| `configure(values: Dictionary) -> void` | Nastavení z vlastností WorldEnvironment (klíče apge_rt_*). |

#### apge_rt_effect.gd ← `CompositorEffect`

`systems/rendering/apge_rt/apge_rt_effect.gd` · 422 ř.

APGE RT (ADR-142): hardwarový ray tracing nablízko jako CompositorEffect (po neprůhledné geometrii, Forward+, Vulkan). Na render vlákně: dostaví BLAS nových meshů, postaví TLAS z instancí kolem kamery a pro každý viditelný pixel (rekonstrukce z hloubky a normál) vystřelí paprsky: ambient occlusion (blízko víc paprsků, dál 1) a kontaktní stín ke slunci. Za dosahem efekt plynule mizí. Výsledek ztmaví barvu snímku. Data scény dodává uzel apge_rt.gd z hlavního vlákna přes `submit`.

| Veřejná funkce | Popis |
|---|---|
| `submit(new_meshes: Dictionary, instances: Array, sun_direction: Vector3, sun_radius: float) -> void` | Z hlavního vlákna: nové meshe ({klíč: [[vrcholy, indexy], …]}), instance ([[Transform3D, klíč], …]) a směr ke slunci. |
| `forget(keys: Array) -> void` | Zapomene meshe, které už ve scéně nejsou (uvolní BLAS na render vlákně). |

### `systems/sandbox/`

*SandboxConfig obsahuje čas, násobič délky akcí, přepínače implementovaných systémů a loot podle kategorií.*

#### SandboxConfig ← `Resource`

`systems/sandbox/sandbox_config.gd` · 229 ř.

Implementované volby Sandboxu: čas, délka akcí, inventář a loot. Další sekce přibývají se systémy. PZ B41: nastavitelná délka dne, výchozí 60 reálných minut (PZwiki Custom Sandbox). TODO(phase-7): doplnit ostatní sekce a presety podle SURVIVAL_SPEC §4.2.

**Exportované vlastnosti:** `time_enabled: bool`; `day_length_real_minutes: float`; `start_datetime: String` – Rok potvrzen uživatelem; měsíc a den jsou zatím pracovní výchozí volba.; `max_minutes_per_frame: int` – Rozpočet dohánění času po záseku; neomezuje celkový uplynulý čas.; `time_speeds: PackedFloat32Array` – Násobiče podle návrhu SURVIVAL_MECHANICS §1.1; oddělené od fyzikálního času.; `threat_radius_m: float`; `damage_speed_lock_real_s: float`; `actions_enabled: bool`; `inventory_enabled: bool`; `loot_enabled: bool`; `needs_enabled: bool`; `world_interactions_enabled: bool`; `learning_enabled: bool`; `zombies_enabled: bool`; `zombies_drag_down: bool`; `weapon_multi_hit: bool`; `zombie_rear_vulnerability: RearVulnerability`; `zombie_strength: ZombieStrength`; `zombie_speed: ZombieSpeed`; `zombie_sprinter_percent: float`; `zombie_sight: ZombieSense`; `zombie_hearing: ZombieSense`; `zombie_memory: ZombieMemory`; `world_events_enabled: bool`; `fire_spread_enabled: bool` – Oheň se šíří na sousední hořlavé předměty (vypnuto = hoří jen zapálený zdroj).; `zombie_transmission: ZombieTransmission`; `zombie_mortality: ZombieMortality`; `zombie_reanimation: ZombieReanimation`; `zombie_population_multiplier: float`; `zombie_start_multiplier: float`; `zombie_peak_multiplier: float`; `zombie_peak_day: int`; `zombie_redistribute_hours: float`; `preset_name: String`; `loot_rarity: Dictionary[String, float]`; `action_duration_multiplier: float` – Násobič délky časovaných akcí, bez vlivu na fyzický WalkTo.

| Veřejná funkce | Popis |
|---|---|
| `capture_state() -> Dictionary` | Uloží implementovanou část Sandboxu jako čistá data, nikoli Resource. |
| `get_zombie_population_factor(elapsed_days: float) -> float` | Násobí lokální hustotu podle uplynulých dní od začátku hry. |
| `get_reanimation_delay(roll: float) -> float` | Vylosuje prodlevu oživení v herních sekundách podle volby Sandboxu. |
| `static from_state(state: Dictionary) -> SandboxConfig` | Obnoví validní implementovanou sekci Sandboxu; při chybě vrátí null. |

### `systems/scenes/`

*Scény projektu (ADR-120, `docs/SCENES.md`) – data a stavba, sdílené hrou, editorem scén a editorem mapy.*

#### project_play.gd ← `Node3D`

`systems/scenes/project_play.gd` · 72 ř.

Běh samostatného projektu. U 3D scény bez kamery poskytne pohled na startovní místo.

#### SceneBody2DController ← `Node`

`systems/scenes/scene_body_2d_controller.gd` · 40 ř.

Ovladač uzlu Postava 2D (ADR-124): pohyb rodiče (CharacterBody2D) šipkami/WASD – shora (top_down) nebo jako plošinovka (platformer, skok mezerníkem / šipkou nahoru, gravitace). "none" = jen gravitace vypnutá, pohyb řídí skript. Hodnoty čte z dokumentu uzlu, takže změna vlastnosti za běhu (node_set_float) platí hned.

#### SceneBuilder ← `RefCounted`

`systems/scenes/scene_builder.gd` · 785 ř.

Stavba scény projektu (ADR-120) z dokumentu `SceneLibrary` na uzly Godotu. Každý uzel scény = Node3D „holder“ s transformací a jménem z dokumentu; typové části (mesh, světlo, tělo s kolizí, oblast, zvuk, text) jsou jeho děti se jménem začínajícím „_“. Děti scény jsou děti holderu, takže cesty `node_get(self, "A/B")` odpovídají stromu Godotu. Režimy: GAME (fyzika, interakce, spouště), EDITOR (bez fyziky, s pomocnými tvary a obálkami pro výběr myší), VISUAL (jen vzhled – náhledy a editor mapy).

| Veřejná funkce | Popis |
|---|---|
| `static part(holder: Object, key: StringName) -> Variant` | Část uzlu podle klíče metadat (_light, _mesh, _body, _area, _sound, _label, _model, _interactable); null = není. (get_meta s výchozím null by při chybějícím klíči hlásil chybu.) |
| `build_path(path: String) -> Built` | Postaví scénu ze souboru (relativní cesta ke scenes/). |
| `build_doc(doc: Dictionary, scene_path: String) -> Built` | Postaví scénu z dokumentu (editor – neuložená scéna). |
| `build_parts(holder: Node, def: Dictionary, type_name: String) -> void` | Postaví typové části uzlu (mesh, světlo, tělo, oblast, zvuk, text, pomocné tvary) pod `holder`. |
| `apply_prop(holder: Node, def: Dictionary, prop_name: String) -> bool` | Promítne změněnou vlastnost uzlu do postavených částí (bez přestavby). false = tuto vlastnost nejde změnit za běhu (editor uzel přestaví celý). |
| `static material_from(path: String, fallback: Color) -> Material` | Materiál z resource typu Material (`path`) nebo z barvy `fallback` (záporná = žádný materiál). |
| `static material_from_values(v: Dictionary) -> ShaderMaterial` | Materiál z hodnot resource typu Material (i neuložených – náhled v editoru). |
| `static load_texture(path: String) -> Texture2D` | Textura z res:// nebo ze souboru v projektu (cesta relativní ke kořeni projektu). |
| `static load_sound(path: String, loop: bool) -> AudioStream` | Zvuk z res:// nebo ze souboru v projektu (.ogg, .wav, .mp3). |

#### SceneBuilder2D ← `RefCounted`

`systems/scenes/scene_builder_2d.gd` · 535 ř.

Stavba 2D a UI uzlů scén (ADR-124). Holder 2D/UI uzlu je přímo třída Godotu z `SceneNodeTypes` ("class"): Sprite2D, Button, CharacterBody2D… – jako v Godotu, takže signály Godotu (pressed, body_entered…) jsou signály uzlu. Pomocné části (kolize, vykreslený tvar, ovladač postavy, pomocné tvary editoru) jsou děti se jménem začínajícím „_“. Poloha UI prvku je odsazení od kotvy (u kotvy vpravo/dole od pravého/dolního okraje, u středu od středu, u roztažené osy okraj z obou stran). Pracuje s dokumenty JSON (netypované slovníky) – typy hlídá kód při čtení hodnot.

| Veřejná funkce | Popis |
|---|---|
| `static v2(v: Variant, fallback: Vector2 = Vector2.ZERO) -> Vector2` |  |
| `static color_of(def: Dictionary, prop_name: String = "color", alpha_prop: String = "alpha") -> Color` |  |
| `static make_holder(type_name: String) -> Node` | Nový holder 2D/UI uzlu (třída Godotu podle typu). |
| `static apply_transform(holder: Node, def: Dictionary, parent: Node) -> void` | Poloha, natočení, měřítko a (u UI) kotvy a velikost holderu z dokumentu. |
| `static layout_control(c: Control, def: Dictionary, parent: Node) -> void` | Kotvy, odsazení a velikost prvku UI. V kontejneru (sloupec, řádek…) je velikost nejmenší velikostí. |
| `static dragged_position(holder: Node, def: Dictionary, delta: Vector2) -> Vector2` | Nová poloha v dokumentu po posunu prvku o `delta` px na obrazovce (tažení v editoru 2D). |
| `static build_parts(builder: SceneBuilder, holder: Node, def: Dictionary, type_name: String) -> void` | Typové části 2D/UI uzlu. |
| `static apply_prop(builder: SceneBuilder, holder: Node, def: Dictionary, prop_name: String) -> bool` | Promítne změnu vlastnosti do uzlu; false = uzel je třeba přestavět. |
| `static atlas_coord(packed: int) -> Vector2i` |  |
| `static pack_atlas(coord: Vector2i) -> int` |  |
| `static tiles_of(def: Dictionary) -> Array[Vector3i]` | Dlaždice uzlu z dokumentu: [x, y, atlas] → Vector3i(x, y, atlas). |
| `static store_tiles(def: Dictionary, layer: TileMapLayer) -> void` | Zapíše dlaždice vrstvy do dokumentu (seřazené – stabilní diff souboru). |
| `static tile_texture(def: Dictionary) -> Texture2D` | Obrázek sady dlaždic (vestavěná sada, když uzel žádný nemá). |
| `static tile_set_of(def: Dictionary) -> TileSet` | TileSet z obrázku: atlas rozdělený po dlaždicích, volitelně s kolizí celé dlaždice. |
| `static pick_rect(holder: Node, def: Dictionary, type_name: String) -> Rect2` | Lokální obálka uzlu pro výběr myší v editoru 2D (u UI obdélník prvku). |

#### SceneLibrary ← `RefCounted`

`systems/scenes/scene_library.gd` · 304 ř.

Scény projektu (ADR-120): soubory `<projekt>/scenes/**/*.sscn` – JSON strom uzlů jako scény Godotu. Dokument: {"format": 1, "root": uzel}; uzel: {"name", "type", "position": [x,y,z], "rotation": [°x,°y,°z], "scale": [x,y,z], "visible", "props": {…}, "script": "scripts/…c|vsc", "vars": {export proměnná: hodnota}, "groups": [skupiny], "connections": [{"signal", "target": cesta k uzlu, "method": funkce cíle ("" = on_signal)}], "children": [uzly]}. Cesty scén se zapisují relativně ke složce scenes ("domy/chata.sscn"). Pracuje s dokumenty JSON (netypované slovníky) – typy hlídá kód při čtení hodnot.

| Veřejná funkce | Popis |
|---|---|
| `static normalize(path: String) -> String` | Normalizovaná cesta relativní ke složce scenes. |
| `static directory() -> String` | Složka scén aktivního projektu. |
| `static absolute(path: String) -> String` | Absolutní cesta souboru scény. |
| `static list() -> PackedStringArray` | Všechny scény projektu (relativní cesty, seřazené). |
| `static load_doc(path: String) -> Dictionary` | Dokument scény ({} = neexistuje). Sdílená kopie z mezipaměti – pro úpravy použij duplicate(true). |
| `static save(path: String, doc: Dictionary) -> Error` | Uloží scénu. |
| `static delete(path: String) -> void` | Smaže soubor scény. |
| `static move_scene(from: String, to: String) -> Error` | Přesune scénu a opraví datové odkazy na její původní cestu. |
| `static put(path: String, doc: Dictionary) -> void` | Scéna v paměti (testy); přednost před souborem. |
| `static clear_memory() -> void` | Odebere scény z paměti. |
| `static new_node(type_name: String, node_name: String = "") -> Dictionary` | Nový uzel daného typu s výchozími vlastnostmi. |
| `static new_doc(root_name: String) -> Dictionary` | Nová scéna s kořenem typu Node3D pojmenovaným podle souboru. |
| `static children(node: Dictionary) -> Array` | Děti uzlu (pole dokumentu, lze měnit). |
| `static transform_of(node: Dictionary) -> Transform3D` | Lokální transformace uzlu z dokumentu. |
| `static set_transform(node: Dictionary, xform: Transform3D) -> void` | Zapíše transformaci do uzlu (poloha, natočení ve stupních, měřítko). |
| `static unique_name(parent: Dictionary, wanted: String, except: Dictionary = {}) -> String` | Jméno unikátní mezi sourozenci (Lampa, Lampa2, …). |
| `static attached_scripts() -> Dictionary` | Všechny skripty připojené k uzlům scén projektu (relativní cesty "scripts/…"). |
| `static would_cycle(outer: String, inner: String, depth: int = 0) -> bool` | Vložení scény `inner` do `outer` by vytvořilo smyčku (scéna sama v sobě)? |

#### SceneNodeTypes ← `RefCounted`

`systems/scenes/scene_node_types.gd` · 909 ř.

Typy uzlů scén (ADR-120): co který uzel umí a jaké má vlastnosti v inspektoru. Jediné místo s popisem typů – čte ho editor scén (formulář, nabídka nových uzlů), `SceneBuilder` (stavba) a API Studio C (node_set_*). Vlastnost = {"name", "label", "type", "default", "min"?, "max"?, "step"?, "options"?, "doc"?}; typy vlastností: float, int, bool, string, text (víceřádkový), color ([r, g, b] 0–1), vec3, vec2, enum, model (asset editoru mapy), scene (cesta scény), sound (cesta zvuku), texture (obrázek), resource:<Typ> (cesta .sres daného typu). Prostor typu ("space", ADR-124): "3d" (výchozí, holder Node3D s částmi), "2d" (holder = třída Godotu z "class", Node2D), "ui" (holder = Control z "class"). U 2D/UI se poloha [x, y, 0], natočení [0, 0, °] a měřítko [x, y, 1]. Pracuje s dokumenty JSON (netypované slovníky) – typy hlídá kód při čtení hodnot.

| Veřejná funkce | Popis |
|---|---|
| `static get_type(type_name: String) -> Dictionary` | Definice typu ({} = neznámý). |
| `static native_class(type_name: String) -> StringName` | Třída nativního uzlu. Předpona odděluje původní typy APGE od tříd Godotu. |
| `static available_types() -> PackedStringArray` | Nabídka původních uzlů APGE a instanciovatelných tříd Node z běžícího Godotu. |
| `static icon_texture(type_name: String) -> Texture2D` | Název souboru původní ikony. Vlastní typy APGE používají odpovídající ikonu Godotu. |
| `static props(type_name: String) -> Array` | Vlastnosti typu (pole definic; u UI včetně společných UI_COMMON). |
| `static encode_native_value(value: Variant) -> Variant` | Převede podporované nativní hodnoty na tvar zapisovatelný do JSON. |
| `static apply_native_props(holder: Node, def: Dictionary, type_name: String) -> void` | Aplikuje zapisovatelné, JSON reprezentovatelné vlastnosti nativního uzlu. |
| `static is_atmosphere_override(key: String) -> bool` | Rozliší parametry předvolby od přepínačů modulu v inspektoru. |
| `static native_resource_fields(resource: Resource) -> Array` | Schéma editovatelných vlastností běžného Resource z ClassDB. |
| `static native_value(property: Dictionary, value: Variant) -> Variant` | Převod hodnoty z inspektoru na nativní typ Godotu. |
| `static packed_item_type(type: String) -> String` | Typ položky pro inspektor a převod typovaného pole. |
| `static load_native_resource(path: String, hint: String) -> Resource` | Načte zdroj ze složky projektu a ověří třídu požadovanou vlastností Godotu. |
| `static load_native_file(path: String, cache_mode: ResourceLoader.CacheMode = ResourceLoader.CACHE_MODE_REUSE) -> Resource` | Načte nativní soubor Resource relativně k projektu. |
| `static native_color(value: Variant) -> Color` | Převod uložených složek na barvu Godotu včetně průhlednosti. |
| `static space(type_name: String) -> String` | Prostor typu: "3d", "2d" nebo "ui" (ADR-124). Neznámý typ = "3d". |
| `static godot_class(type_name: String) -> String` | Třída Godotu holderu 2D/UI uzlu ("" = 3D holder Node3D). |
| `static scene_space(doc: Dictionary) -> String` | Prostor scény podle kořene (u instance podle kořene vložené scény). |
| `static prop(type_name: String, prop_name: String) -> Dictionary` | Definice vlastnosti, nebo {}. |
| `static signals(type_name: String) -> Array[Dictionary]` | Vestavěné signály typu (ADR-122): [{"name", "params": [[druh, jméno]]}]. Každý uzel má navíc signály Godotu (visibility_changed…) a vlastní signály svého skriptu. |
| `static default_props(type_name: String) -> Dictionary` | Výchozí vlastnosti nového uzlu. |
| `static value(node: Dictionary, prop_name: String) -> Variant` | Hodnota vlastnosti uzlu (uložená nebo výchozí). |
| `static label(type_name: String) -> String` | Ikona a název typu pro strom uzlů. |

#### WorldPlan2D ← `Node2D`

`systems/scenes/world_plan_2d.gd` · 134 ř.

Plán světa projektu ve 2D (ADR-124): pohled shora na data světa – obrysy regionů, silnice, železnice a vodní toky (roads.json) a půdorysy budov (BuildingSpec po chuncích). 1 px = 1 m, osa x = x světa, osa y = z světa. Kreslí jen viditelnou oblast (`view_rect`); data se načítají ve vláknech po regionech / chuncích. Používá ho editor 2D (scéna s uzlem Svět) a uzel Minimapa mimo hru.

| Veřejná funkce | Popis |
|---|---|
| `set_view(rect: Rect2, px_per_m: float) -> void` | Nastaví viditelnou oblast (volá pohled po posunu / zoomu). |

### `systems/scripting/`

*Skripty projektu ve hře (ADR-119, `docs/SCRIPTING.md`).*

#### PrefabInstance ← `StaticBody3D`

`systems/scripting/prefab_instance.gd` · 104 ř.

Instance prefabu ve hře (ADR-119): tělo s kolizí podle modelu, model, volitelné světlo a interakce (klávesa použití → událost on_interact ve skriptech). Číslo entity přiděluje `StudioCHost`. Pracuje s dokumenty JSON (netypované slovníky) – typy hlídá kód při čtení hodnot.

**Signály:** `used(instance: PrefabInstance)`

| Veřejná funkce | Popis |
|---|---|
| `build(def: Dictionary) -> void` | Postaví prefab podle definice (`PrefabLibrary`). |

#### PrefabLibrary ← `RefCounted`

`systems/scripting/prefab_library.gd` · 87 ř.

Prefaby projektu (ADR-119): skládané entity – model, kolize, světlo, interakce, skript Studio C a vlastnosti. Soubory <projekt>/prefabs/<id>.json; vytváří je editor Prefabů, ve hře je staví `PrefabInstance`.

| Veřejná funkce | Popis |
|---|---|
| `static directory() -> String` | Složka prefabů aktivního projektu (na disku). |
| `static blank(prefab_id: String) -> Dictionary` | Výchozí definice nového prefabu. |
| `static ids() -> PackedStringArray` | ID všech prefabů (seřazená). |
| `static get_def(prefab_id: String) -> Dictionary` | Definice prefabu ({} = neexistuje). |
| `static save_def(def: Dictionary) -> Error` | Uloží definici prefabu do <projekt>/prefabs/<id>.json a obnoví mezipaměť. |
| `static delete_def(prefab_id: String) -> void` | Smaže soubor prefabu z projektu. |
| `static reload() -> void` | Znovu načte složku (při změně projektu nebo ručně). |

#### StudioCGameApi ← `StudioCApiBase`

`systems/scripting/studio_c_game_api.gd` · 545 ř.

API Studio C v běžící hře (ADR-119): napojení funkcí studio.h na systémy hry (čas, hráč, inventář, zombie, prefaby, HUD). Každá funkce snese chybějící systém (vrátí neutrální hodnotu), skript tak hru nikdy neshodí. Pracuje s dokumenty JSON (netypované slovníky) – typy hlídá kód při čtení hodnot.

| Veřejná funkce | Popis |
|---|---|
| `c_game_day() -> int` | studio.h: Den hry (od 1). |
| `c_game_hour() -> int` | studio.h: Hodina hry (0–23). |
| `c_game_minute() -> int` | studio.h: Minuta hry (0–59). |
| `c_game_time() -> float` | studio.h: Čas dne v hodinách (např. 13.5). |
| `c_set_time_speed(multiplier: float) -> void` | studio.h: Nastaví rychlost času (1 = normální). |
| `c_time_speed() -> float` | studio.h: Rychlost času. |
| `c_player_position() -> Vector3` | studio.h: Poloha hráče. |
| `c_player_teleport(at: Vector3) -> void` | studio.h: Přesune hráče (výška se dorovná na terén, když je y = 0). |
| `c_player_health() -> float` | studio.h: Krev hráče (0–100). |
| `c_player_damage(amount: float) -> void` | studio.h: Zraní hráče (body krve). |
| `c_player_need(need: String) -> float` | studio.h: Hodnota potřeby: hunger, thirst, fatigue, wetness, temperature, sickness, dirt. |
| `c_player_set_need(need: String, value: float) -> void` | studio.h: Nastaví potřebu (hunger/thirst/fatigue 0–1…). |
| `c_player_give_item(item_id: String, count: int) -> int` | studio.h: Dá hráči předmět (ID z katalogu předmětů); vrátí počet přidaných kusů. |
| `c_player_item_count(item_id: String) -> int` | studio.h: Kolik kusů předmětu hráč nese. |
| `c_player_in_building() -> bool` | studio.h: Je hráč v budově? |
| `c_terrain_height(x: float, z: float) -> float` | studio.h: Výška terénu v bodě (NAN mimo načtený svět → vrací 0). |
| `c_building_at(x: float, z: float) -> String` | studio.h: ID budovy v bodě ("" = žádná). |
| `c_spawn_zombie(at: Vector3) -> int` | studio.h: Vytvoří zombie v bodě; vrátí entitu (0 = nepodařilo se). |
| `c_zombie_count() -> int` | studio.h: Počet aktivních zombie. |
| `c_emit_noise(at: Vector3, radius: float) -> void` | studio.h: Hluk v bodě (přiláká zombie v poloměru). |
| `c_spawn_prefab(prefab: String, at: Vector3, yaw_deg: float) -> int` | studio.h: Vytvoří prefab podle ID (soubor <projekt>/prefabs/<id>.json) v bodě s natočením (stupně); vrátí entitu. |
| `c_entity_destroy(e: int) -> void` | studio.h: Odstraní entitu (prefab i zombie). |
| `c_entity_exists(e: int) -> bool` | studio.h: Existuje entita? |
| `c_entity_position(e: int) -> Vector3` | studio.h: Poloha entity. |
| `c_entity_set_position(e: int, at: Vector3) -> void` | studio.h: Přesune entitu. |
| `c_entity_set_yaw(e: int, yaw_deg: float) -> void` | studio.h: Natočí entitu (stupně kolem svislé osy). |
| `c_entity_set_light(e: int, on: bool) -> void` | studio.h: Zapne/vypne světlo prefabu. |
| `c_entity_set_prop(e: int, key: String, value: String) -> void` | studio.h: Uloží vlastnost entity (text). |
| `c_entity_prop(e: int, key: String) -> String` | studio.h: Přečte vlastnost entity (text, "" když není). |
| `c_entity_kind(e: int) -> String` | studio.h: Druh entity: ID prefabu, "zombie", "player" nebo "node" (uzel scény – typ vrátí node_type). |
| `c_hud_message(text: String) -> void` | studio.h: Krátká zpráva na obrazovce. |
| `c_hud_text(id: String, text: String, x: float, y: float) -> void` | studio.h: Trvalý text na obrazovce (id, text, x a y 0–1 od levého horního rohu). |
| `c_hud_clear(id: String) -> void` | studio.h: Odebere text z obrazovky. |
| `c_objective_set(text: String) -> void` | studio.h: Nastaví úkol (zobrazí se nahoře). |
| `c_objective_clear() -> void` | studio.h: Zruší úkol. |
| `c_show_dialog(title: String, text: String) -> void` | studio.h: Okno s nadpisem a textem (hra se nepozastaví). |
| `c_ui_show(scene: String) -> int` | studio.h: Zavřeš ji node_destroy. Texty a hodnoty prvků měníš node_set_string(n, "text", …) / node_set_float(n, "value", …). |
| `c_ui_mouse(visible: bool) -> void` | studio.h: Ukáže (true) nebo schová a zachytí (false) kurzor myši – na klikání do rozhraní. |
| `c_ui_focus(n: int) -> void` | studio.h: Dá prvku UI fokus klávesnice (textové pole, tlačítko). |
| `c_scene_instantiate(scene: String, at: Vector3, yaw_deg: float) -> int` | studio.h: Vytvoří scénu (soubor scenes/…sscn projektu) v bodě s natočením (stupně); vrátí kořenový uzel. y = 0 → na terén. |
| `c_node_get(from: int, path: String) -> int` | studio.h: Uzel podle cesty od uzlu: "Svetlo", "Dvere/Panel", ".." (rodič), "../Lampa". 0 = nenalezen. |
| `c_node_find(node_name: String) -> int` | studio.h: První živý uzel se jménem v kterékoli scéně (0 = žádný). |
| `c_node_parent(n: int) -> int` | studio.h: Rodič uzlu ve scéně (0 = kořen scény). |
| `c_node_child_count(n: int) -> int` | studio.h: Počet dětí uzlu. |
| `c_node_child(n: int, index: int) -> int` | studio.h: Dítě uzlu podle pořadí (0 = neexistuje). |
| `c_node_name(n: int) -> String` | studio.h: Jméno uzlu. |
| `c_node_type(n: int) -> String` | studio.h: Typ uzlu (Node3D, Model, Shape, Light, Sound, Label3D, Interactable, Trigger, Collision, Marker…). |
| `c_node_position(n: int) -> Vector3` | studio.h: Poloha uzlu ve světě. |
| `c_node_set_position(n: int, at: Vector3) -> void` | studio.h: Přesune uzel (poloha ve světě). |
| `c_node_local_position(n: int) -> Vector3` | 2D a UI uzly (ADR-124): vektor (x, y, 0); natočení jen z (stupně). |
| `c_node_set_local_position(n: int, at: Vector3) -> void` | studio.h: Nastaví polohu vůči rodiči. |
| `c_node_rotation(n: int) -> Vector3` | studio.h: Natočení vůči rodiči (stupně kolem os x, y, z). |
| `c_node_set_rotation(n: int, degrees: Vector3) -> void` | studio.h: Nastaví natočení vůči rodiči (stupně). |
| `c_node_set_scale(n: int, scale: Vector3) -> void` | studio.h: Nastaví měřítko uzlu. |
| `c_node_visible(n: int) -> bool` | studio.h: Je uzel viditelný? |
| `c_node_set_visible(n: int, visible: bool) -> void` | studio.h: Skryje / zobrazí uzel i s dětmi. |
| `c_node_destroy(n: int) -> void` | studio.h: Odstraní uzel i s dětmi (zavolá jejich on_exit). |
| `c_node_set_float(n: int, property: String, value: float) -> void` | studio.h: Nastaví číselnou vlastnost uzlu (Light: energy, range, angle; Sound: volume; Label3D: size; Shape: …). |
| `c_node_get_float(n: int, property: String) -> float` | studio.h: Číselná vlastnost uzlu. |
| `c_node_set_int(n: int, property: String, value: int) -> void` | studio.h: Nastaví celočíselnou vlastnost uzlu. |
| `c_node_get_int(n: int, property: String) -> int` | studio.h: Celočíselná vlastnost uzlu. |
| `c_node_set_bool(n: int, property: String, value: bool) -> void` | studio.h: Nastaví logickou vlastnost (enabled u světla, interakce, spouště, kolize; shadow…). |
| `c_node_get_bool(n: int, property: String) -> bool` | studio.h: Logická vlastnost uzlu. |
| `c_node_set_string(n: int, property: String, value: String) -> void` | studio.h: Nastaví textovou vlastnost (Label3D: text; Interactable: prompt; Model: model; Shape/Model: material…). |
| `c_node_get_string(n: int, property: String) -> String` | studio.h: Textová vlastnost uzlu. |
| `c_node_set_vec3(n: int, property: String, value: Vector3) -> void` | studio.h: Nastaví vektorovou vlastnost (color jako 0–1, size u tvaru, spouště a kolize). |
| `c_node_get_vec3(n: int, property: String) -> Vector3` | studio.h: Vektorová vlastnost uzlu. |
| `c_node_send(target: int, message: String, value: int) -> void` | studio.h: Pošle zprávu skriptu uzlu (on_message u cíle) – komunikace mezi uzly. |
| `c_sound_play(n: int) -> void` | studio.h: Přehraje zvuk uzlu Sound. |
| `c_sound_stop(n: int) -> void` | studio.h: Zastaví zvuk uzlu Sound. |
| `c_player_node() -> int` | studio.h: Hráč jako uzel (pro porovnání v on_trigger_enter, entity_position…). |
| `c_node_emit(n: int, signal_name: String, args: Array) -> void` | studio.h: Vyšle signál uzlu (vlastní signal z C/GDScriptu nebo vestavěný) s argumenty: node_emit(self, "otevreno", 3); |
| `c_node_connect(source: int, signal_name: String, target: int, method: String) -> void` | studio.h: Připojí signál uzlu k funkci skriptu jiného uzlu (method "" = jeho událost on_signal). |
| `c_node_disconnect(source: int, signal_name: String, target: int, method: String) -> void` | studio.h: Odpojí signál (method "" = všechna připojení k cíli). |
| `c_node_in_group(n: int, group: String) -> bool` | studio.h: Je uzel (nebo entita) ve skupině? |
| `c_node_add_to_group(n: int, group: String) -> void` | studio.h: Přidá uzel do skupiny (skupiny jako v Godotu – sdílí je C, GDScript i get_tree().get_nodes_in_group). |
| `c_node_remove_from_group(n: int, group: String) -> void` | studio.h: Odebere uzel ze skupiny. |
| `c_group_count(group: String) -> int` | studio.h: Počet živých uzlů ve skupině. |
| `c_group_node(group: String, index: int) -> int` | studio.h: Uzel skupiny podle pořadí (0 = neexistuje). |
| `c_group_send(group: String, message: String, value: int) -> void` | studio.h: Pošle zprávu všem uzlům skupiny (on_message u každého). |
| `c_autoload_node(autoload_name: String) -> int` | studio.h: Globální skript nebo scéna z Autoloadů projektu jako uzel (0 = není nebo to není uzel). |

#### StudioCHost ← `Node`

`systems/scripting/studio_c_host.gd` · 434 ř.

Hostitel skriptů Studio C ve hře (ADR-119): přeloží skripty projektu (scripts/*.c, *.vsc a skripty prefabů), propojí události enginu s háčky skriptů (on_start, on_minute, on_noise, on_interact, …), odpočítává časovače, spravuje entity (prefaby, zombie ze skriptů) a prvky obrazovky. Chyby skriptů jdou do konzole (`log_lines`, výpis a konzole editoru), hra kvůli nim nikdy nespadne. Pracuje s dokumenty JSON (netypované slovníky) – typy hlídá kód při čtení hodnot.

**Exportované vlastnosti:** `runtime: SurvivalRuntime`; `zombies: ZombiePreviewSpawn`

| Veřejná funkce | Popis |
|---|---|
| `static log_message(text: String, kind: String = "out") -> void` | Přidá řádek do konzole skriptů (kind: "out", "warn", "error"); vidí ho konzole editoru i výpis Godotu. |
| `reload_scripts() -> void` | Přeloží a spustí všechny skripty projektu znovu (i za běhu – horké znovunačtení). |
| `autoload(autoload_name: String) -> Object` | Autoload projektu podle jména (null = není). |
| `dispatch(hook_name: String, args: Array = []) -> void` | Zavolá událost ve všech skriptech projektu. |
| `register_entity(node: Node, _kind: String) -> int` | Zaeviduje uzel jako entitu skriptů a vrátí její číslo (Entity v C). |
| `handle_of(node: Node) -> int` | Číslo entity uzlu (zaeviduje ho, pokud ještě není – hráč, zombie ve spoušti); 0 = null. |
| `ui_root() -> Control` | Vrstva rozhraní projektu (ADR-124): UI a 2D scény vytvořené ze skriptu (ui_show) nebo jako autoload leží v CanvasLayer nad hrou; kořenový Control vrstvy má velikost okna, takže kotvy UI fungují jako v Godotu. |
| `show_ui(path: String) -> int` | Vytvoří scénu UI / 2D ve vrstvě rozhraní; vrátí kořenový uzel (0 = scéna neexistuje). |
| `spawn_scene(path: String, at: Vector3, yaw_deg: float) -> int` | Vytvoří scénu projektu ve světě; vrátí kořenový uzel (0 = scéna neexistuje). |
| `entity(id: int) -> Node3D` | Uzel entity podle čísla, nebo null, když už neexistuje. |
| `entity_node(id: int) -> Node` | Uzel entity libovolného druhu (i 2D/UI uzly scén, ADR-124), nebo null. |
| `forget_entity(id: int) -> void` | Odebere entitu z evidence (uzel se neuvolňuje). |
| `spawn_prefab(prefab_id: String, at: Vector3, yaw_deg: float) -> int` | Vytvoří prefab ve světě; vrátí číslo entity (0 = neznámý prefab). |

#### StudioCHud ← `CanvasLayer`

`systems/scripting/studio_c_hud.gd` · 89 ř.

Prvky obrazovky ovládané skripty Studio C (ADR-119): trvalé texty (hud_text), úkol (objective_set), krátké zprávy, když hra nemá HUD, a jednoduché okno (show_dialog).

| Veřejná funkce | Popis |
|---|---|
| `set_text(id: String, text: String, at: Vector2) -> void` | Nastaví trvalý text s klíčem id na pozici (podíl šířky a výšky obrazovky 0–1). |
| `clear_text(id: String) -> void` | Odebere trvalý text s klíčem id. |
| `set_objective(text: String) -> void` | Zobrazí aktuální úkol (prázdný text = skrýt). |
| `flash(text: String) -> void` | Krátká zpráva uprostřed obrazovky. |
| `show_dialog(title: String, text: String) -> void` | Okno s nadpisem, textem a tlačítkem OK (hra běží dál). |

#### StudioCProject ← `RefCounted`

`systems/scripting/studio_c_project.gd` · 254 ř.

Skripty aktivního projektu (ADR-119): <projekt>/scripts/*.c (Studio C) a *.vsc (vizuální skripty, překládají se do C přes `VisualScriptCompiler`). Skript prefabu je soubor, na který odkazuje definice prefabu. Pracuje s dokumenty JSON (netypované slovníky) – typy hlídá kód při čtení hodnot.

**Exportované vlastnosti:** `rychlost: float`; `cil: Node3D                    # výběr jiného uzlu scény`; `barva: Color`; `nazev: String`; `poskozeni: float`; `naboje: int`; `barva: Color`

| Veřejná funkce | Popis |
|---|---|
| `static directory() -> String` | Složka skriptů aktivního projektu (<projekt>/scripts). |
| `static files() -> PackedStringArray` | Relativní cesty skriptů ("scripts/…"), seřazené; i v podsložkách. |
| `static editable_files() -> PackedStringArray` | Soubory pro editor skriptů: .c, .vsc, .gd a hlavičky .h (bez scripts/include/studio.h). |
| `static absolute(relative: String) -> String` | Absolutní cesta k souboru projektu z relativní ("scripts/x.c"). |
| `static read(relative: String) -> String` | Přečte soubor skriptu podle cesty relativní ke složce skriptů. |
| `static write(relative: String, text: String) -> Error` | Zapíše soubor skriptu (vytvoří chybějící složky). |
| `static c_source(relative: String, errors: Array[Dictionary]) -> String` | Zdroj C souboru (vizuální skript se přeloží do C). |
| `static build(relative: String) -> StudioCScript` | Přeloží skript projektu (C nebo vizuální). |
| `static template(script_name: String) -> String` | Ukázkový skript pro nový projekt / nový soubor. |
| `static node_template(script_name: String) -> String` | Vzor skriptu uzlu scény (ADR-120): self, exportované proměnné, on_ready / on_process / on_used / on_message. |
| `static header_template(header_name: String) -> String` | Vzor hlavičky s typy resources (ADR-120). |
| `static gd_node_template(script_name: String) -> String` | Vzor GDScript skriptu uzlu scény (ADR-121): extends Node3D, @export, _ready/_process a události enginu. |
| `on_used(source: Node3D) -> void` | Hráč použil uzel Interakce (tento nebo potomka bez vlastního skriptu). |
| `on_trigger_enter(body: Node3D, trigger: Node3D) -> void` | Do spouště vstoupil hráč nebo zombie. |
| `on_message(message: String, value: int) -> void` | Zpráva od jiného skriptu (Studio.node_send / node_send v C). |
| `on_hour(day: int, hour: int) -> void` | Globální události enginu fungují i tady (stejná jména jako v C). |
| `static gd_global_template(script_name: String) -> String` | Vzor globálního GDScript skriptu projektu (ADR-121) – běží celou hru jako uzel (jako autoload Godotu). |
| `on_start() -> void` |  |
| `on_hour(day: int, hour: int) -> void` |  |
| `static gd_resource_template(script_name: String) -> String` | Vzor typu resource v GDScriptu (ADR-121). |

#### StudioSceneRuntime ← `RefCounted`

`systems/scripting/studio_scene_runtime.gd` · 480 ř.

Živé scény projektu ve hře (ADR-120): postaví scénu (`SceneBuilder` v režimu GAME), každý uzel zaeviduje jako entitu Studio C (Node = číslo entity), uzlům se skriptem vytvoří vlastní instanci skriptu (vlastní globální proměnné), nastaví exportované proměnné z inspektoru a zavolá on_ready (děti dřív než rodič). Zprostředkuje on_process, on_used, on_trigger_enter/exit, on_message, on_exit a vlastnosti uzlů pro node_set_* / node_get_*. Pracuje s dokumenty JSON (netypované slovníky) – typy hlídá kód při čtení hodnot.

| Veřejná funkce | Popis |
|---|---|
| `clear_templates() -> void` | Zapomene přeložené skripty uzlů (horké znovunačtení – nové scény použijí nový kód). |
| `instantiate(path: String, xform: Transform3D, parent: Node) -> int` | Vytvoří scénu pod `parent` s transformací; vrátí číslo kořenového uzlu (0 = scéna neexistuje). |
| `get_node_rec(handle: int) -> NodeRec` |  |
| `node_get(from: int, path: String) -> int` | Uzel podle cesty od uzlu. |
| `node_find(node_name: String) -> int` | První živý uzel se jménem. |
| `destroy(handle: int) -> void` | Odstraní uzel i s dětmi (on_exit děti dřív než rodič). |
| `dispatch(hook_name: String, args: Array) -> void` | Zavolá událost ve všech skriptech uzlů (globální události jako on_hour; bez parametru self). |
| `process(delta: float) -> void` |  |
| `send(target: int, message: String, value: int) -> void` | Zpráva skriptu uzlu (node_send). |
| `set_prop(handle: int, prop_name: String, value: Variant) -> void` | Nastaví vlastnost uzlu (node_set_*): uloží do definice a promítne do postavených částí; vlastnost, kterou nejde změnit na místě, uzel přestaví. |
| `get_prop(handle: int, prop_name: String) -> Variant` | Hodnota vlastnosti uzlu (uložená nebo výchozí). |
| `sound(handle: int, play: bool) -> void` | Přehraje / zastaví zvuk uzlu Sound. |
| `connect_nodes(source: int, signal_name: String, target: int, method: String) -> void` | Připojí signál zdrojového uzlu k funkci skriptu cílového uzlu (`method` "" = událost on_signal). Signály Godotu a vlastní signály GDScriptu na zdroji se přesměrují sem automaticky. |
| `disconnect_nodes(source: int, signal_name: String, target: int, method: String) -> void` | Odpojí signál (`method` "" = všechna připojení k cíli). |
| `emit_from_script(source: int, signal_name: String, args: Array) -> void` | Signál vyslaný ze skriptu C / API (node_emit): argumenty Node podle deklarace signálu převede na uzly. |
| `emit(source: int, signal_name: String, args: Array) -> void` | Rozešle signál všem připojeným cílům. Argumenty jsou „nativní“ (uzly jako Node3D). |

#### VisualScriptCompiler ← `RefCounted`

`systems/scripting/visual_script_compiler.gd` · 300 ř.

Překlad vizuálního skriptu do Studio C (ADR-119): každý uzel události = funkce C, tok provádění = příkazy, datové vstupy = výrazy. Výsledné C se dál překládá stejně jako ručně psané skripty, takže vizuální a textové skripty mají stejné chování i chybová hlášení. `node_lines` mapuje řádek C → uzel (chyby v grafu). Pracuje s dokumenty JSON (netypované slovníky) – typy hlídá kód při čtení hodnot.

| Veřejná funkce | Popis |
|---|---|
| `compile(graph: Dictionary) -> String` | Přeloží graf (.vsc) do zdroje Studio C; chyby jsou v `errors` s číslem uzlu. |

#### VisualScriptNodes ← `RefCounted`

`systems/scripting/visual_script_nodes.gd` · 158 ř.

Uzly vizuálního skriptování (ADR-119): definice portů pro editor i překladač do C. Uzel = slovník {"id", "type", "fn"?, "pos": [x, y], "values": {port: hodnota}}; porty: {"name", "kind": "exec"|"data", "type"}. Typy dat jako v `StudioCApi`: int, float, bool, string, vec3 (+ "any" u vlastního C). Pracuje s dokumenty JSON (netypované slovníky) – typy hlídá kód při čtení hodnot.

| Veřejná funkce | Popis |
|---|---|
| `static describe(node: Dictionary, variables: Array = []) -> Dictionary` | Porty a popis uzlu: {"title", "category" (barva), "inputs": [...], "outputs": [...], "doc"}. |
| `static palette() -> Array[Dictionary]` | Nabídka uzlů pro přidání: [{"label", "category", "node": {…}}]. |

### `systems/time/`

***Dynamický den a noc** v APGE atmosféře spustí místní cyklus od zadané hodiny. Rychlost 1 znamená jednu herní hodinu za skutečnou minutu, tedy 24 minut na celý den. Rychlost 0 ponechá zadanou hodinu. Po přestavbě náhledu nebo načtení scény cyklus začne od nastavené hodiny.*

#### AtmosphereProfile ← `Resource`

`systems/time/atmosphere_profile.gd` · 51 ř.

Nastavitelná předvolba samostatného prostředí scény.

**Exportované vlastnosti:** `elevation: float`; `azimuth: float`; `energy: float`; `sun_color: Color`; `zenith: Color`; `horizon: Color`; `cloud_color: Color`; `coverage: float`; `cloud_base: float`; `cloud_depth: float`; `cloud_scale: float`; `cloud_extinction: float`; `cloud_steps: int`; `cloud_light_steps: int`; `cloud_puffiness: float`; `cloud_shadow_strength: float`; `cloud_type: String`; `upper_cloud_coverage: float`; `upper_cloud_base: float`; `upper_cloud_depth: float`; `fog: bool`; `fog_density: float`; `fog_sky: float`; `volume: bool`; `volume_density: float`; `volume_range: float`; `volume_sky: float`; `volume_anisotropy: float`; `sun_diameter_deg: float`; `sun_volume_energy: float`; `weather_strength: float`; `cloud_opacity: float`; `sun_shafts: bool`; `low_sun_volume_boost: float`; `fog_sun_scatter: float`; `sky_ambient: bool`; `sky_ambient_energy: float`; `contact_ao: bool`; `contact_ao_intensity: float`; `indirect_ssil: bool`; `ground_cloud_shadows: float`; `cinematic_tonemap: bool`; `cinematic_exposure: float`; `hdr_glow: bool`; `glow_intensity: float`; `screen_reflections: bool`

#### DaylightConfig ← `Resource`

`systems/time/daylight_config.gd` · 19 ř.

Ladění denního světla a geodeticky odvozená poloha pozorovatele.

**Exportované vlastnosti:** `enabled: bool`; `latitude_deg: float`; `longitude_deg: float`; `use_prague_summer_time: bool`; `fixed_utc_offset_hours: float`; `maximum_sun_energy: float`; `full_energy_altitude_deg: float`; `twilight_altitude_deg: float`; `daytime_ambient_energy: float`; `nighttime_ambient_energy: float`; `daytime_sky_color: Color`; `nighttime_sky_color: Color`; `daytime_horizon_color: Color`; `nighttime_horizon_color: Color`

#### GameClock ← `Node`

`systems/time/game_clock.gd` · 187 ř.

Herní čas a kalendář (časový model PZ B41, vlastní implementace). Uzel světa, žádný další autoload. Tiky zpracovává po minutách v časovém pořadí. Pojistka zrychlení využívá TimeThreatComponent; neurychluje fyziku hráče.

**Exportované vlastnosti:** `config: SandboxConfig`

| Veřejná funkce | Popis |
|---|---|
| `reset_clock() -> void` | Vynuluje čas nové hry; nevytváří žádné soubory. |
| `advance(real_seconds: float) -> void` | Přidá reálný čas, pokud hra běží a čas není vypnutý v Sandboxu. Nezpracovaný dluh zůstává na další snímek; pauza ani vypnutí nic nedohánějí. |
| `get_datetime() -> Dictionary` | Vrátí herní kalendář (bez závislosti na hodinách a časové zóně počítače). |
| `set_speed(multiplier: float) -> bool` | Změní násobič pouze na povolenou hodnotu; při ohrožení zrychlení odmítne. |
| `is_threatened() -> bool` | Blízká aktivní hrozba nebo nedávné zranění znemožňuje zrychlení. |
| `set_player(player: Node3D) -> void` | Nastaví hráče pro pojistku ohrožení bez opakovaného oznámení spawnu. |
| `capture_state() -> Dictionary` | Vrátí čistá data pro SaveManager; zrychlení se do savu neukládá. |
| `restore_state(state: Dictionary) -> bool` | Obnoví validní čas bez opakovaného emitování historických tiků. Neplatný stav odmítne beze změny dosavadního času. |

#### GameDaylight ← `Node`

`systems/time/game_daylight.gd` · 297 ř.

Slunce a okolní světlo podle GameClock; samostatná komponenta bez změn generování světa.

**Exportované vlastnosti:** `clock: GameClock`; `sun: DirectionalLight3D`; `world_environment: WorldEnvironment`; `config: DaylightConfig`; `weather_config: WeatherConfig`

| Veřejná funkce | Popis |
|---|---|
| `update_daylight() -> void` | Obnoví směr a světlo z herního kalendáře; vypnutí vrátí původní nastavení scény. |
| `static create_atmosphere_sky(settings: WeatherConfig, seed_value: int) -> Sky` | Vytvoří oblohu se sdíleným shaderem pro herní počasí i samostatné prostředí. |
| `is_rain_sheltered_at(at: Vector3) -> bool` | Kolizní střecha chrání před deštěm i mimo budovy (přístřešek, most). |

#### LunarPosition ← `RefCounted`

`systems/time/lunar_position.gd` · 49 ř.

Geometrická poloha Měsíce a osvětlený podíl podle data UTC (Schlyter, zkrácené perturbace). Zdroj rovnic: https://stjarnhimlen.se/comp/ppcomp.html ; bez refrakce a zatmění; s přibližnou topocentrickou paralaxou.

| Veřejná funkce | Popis |
|---|---|
| `static sample_at(utc_seconds: float, latitude_deg: float, longitude_deg: float) -> Dictionary` | Vrací směr v souřadnicích projektu, fázi 0–1 (nov–nov) a osvětlený podíl 0–1. |

#### scene_atmosphere.gd ← `Node`

`systems/time/scene_atmosphere.gd` · 345 ř.

Volitelná obloha a mlha pro uzel WorldEnvironment v editoru i ve hře.

| Veřejná funkce | Popis |
|---|---|
| `static preset_value(preset_name: String, key: String, cycle: bool) -> Variant` | Vrátí hodnotu zvolené předvolby pro výchozí pole inspektoru. |
| `configure(holder: WorldEnvironment, values: Dictionary) -> void` | Převezme nastavení uzlu a případně připojí slunce ještě před vstupem do scény. |

#### SolarPosition ← `RefCounted`

`systems/time/solar_position.gd` · 54 ř.

Přibližná geometrická poloha Slunce podle rovnic NOAA, bez atmosférické refrakce. Zdroj algoritmu: https://gml.noaa.gov/grad/solcalc/solareqns.PDF Výstup v souřadnicích projektu: +X východ, -Z sever, +Y nahoru.

| Veřejná funkce | Popis |
|---|---|
| `static direction(datetime: Dictionary, latitude_deg: float, longitude_deg: float, utc_offset_hours: float) -> Vector3` | Jednotkový vektor od pozorovatele ke Slunci pro místní kalendář a UTC posun. |
| `static is_leap_year(year: int) -> bool` | Gregoriánské pravidlo včetně staletí. |
| `static prague_utc_offset(datetime: Dictionary) -> float` | Evropský letní čas podle herního místního data, nezávisle na hodinách PC. Herní kalendář zatím neopakuje/nepřeskakuje civilní hodinu při přechodu času. |

#### TimeThreatComponent ← `Node3D`

`systems/time/time_threat_component.gd` · 12 ř.

Rozhraní pro AI/boj: aktivní hrozba v dosahu blokuje zrychlení času (PZ B41/B42). AI přepíná active při Chase/Investigate/boji; komponenta sama žádnou AI nesimuluje.

**Exportované vlastnosti:** `active: bool`

#### WeatherConfig ← `Resource`

`systems/time/weather_config.gd` · 62 ř.

Ladění dynamických front, mlhy, větru a levných objemových mraků. Hustota mlhy za jasného suchého dne (dohlednost = 3 / hustota → 40 km) a opar při plné vlhkosti (→ 12 km). Přírůstek hustoty za plného deště (→ ~2,5 km) a hustého sněžení (→ ~900 m). Podíl hustoty počasí použitý pro blízký rozptyl světla. Poměr měřítka širokých oblačných front vůči detailu mraků.

**Exportované vlastnosti:** `enabled: bool`; `front_duration_hours: float`; `update_interval_s: float`; `maximum_wind_mps: float`; `clear_fog_density: float`; `humid_haze_density: float`; `rain_fog_density: float`; `snow_fog_density: float`; `mist_fog_density: float`; `fog_patch_scale_m: float`; `fog_height_falloff: float`; `volumetric_fog_enabled: bool`; `distance_fog_sky_affect: float`; `volumetric_fog_sky_affect: float`; `volumetric_fog_range_m: float`; `volumetric_fog_density_fraction: float`; `volumetric_fog_anisotropy: float`; `cloud_base_m: float`; `cloud_depth_m: float`; `cloud_scale_m: float`; `cloud_cluster_scale: float`; `cloud_steps: int`; `cloud_light_steps: int`; `cloud_puffiness: float`; `cloud_shadow_strength: float`; `upper_cloud_coverage: float`; `upper_cloud_base_m: float`; `upper_cloud_depth_m: float`; `cloud_extinction: float`; `wind_visual_time_divisor: float`; `night_ambient_energy: float`; `twilight_end_altitude_deg: float`; `sunset_color: Color`; `cloud_day_color: Color`; `cloud_night_color: Color`; `rain_particles_enabled: bool`; `rain_particle_count: int`; `rain_radius_m: float`; `rain_roof_check_m: float`; `moon_enabled: bool`; `full_moon_energy: float`; `moon_ambient_energy: float`; `moon_color: Color`; `moon_angular_radius_rad: float`; `sun_angular_radius_rad: float`; `sun_halo_strength: float`; `puddles_enabled: bool`; `puddle_drying_hours: float`; `puddle_history_samples: int`; `fog_base_height_m: float`; `moon_shadows_enabled: bool`

#### WeatherModel ← `RefCounted`

`systems/time/weather_model.gd` · 51 ř.

Deterministické plynulé fronty podle kalendáře; bez souborů a bez závislosti na FPS.

| Veřejná funkce | Popis |
|---|---|
| `static sample_at(seconds: float, seed_value: int, config: WeatherConfig) -> Dictionary` | Stejný kalendář a seed vracejí stejné počasí i po načtení uložené hry. |
| `static fog_amount(seconds: float, hour: float, at: Vector3, humidity: float, config: WeatherConfig) -> float` | Lokální mlha je silnější za vlhkých rán a v pomalu se přesouvajících pásech. |
| `static cloud_offset_at(seconds: float, config: WeatherConfig) -> Vector2` | Analytický integrál stejného větru pro mraky, bez akumulace chyby a bez skoku při loadu. |
| `static surface_wetness_at(seconds: float, seed_value: int, config: WeatherConfig) -> float` | Vlhkost z historie deště; stejná po loadu, postupný vznik a vysychání bez dalších save dat. |

### `systems/world_interaction/`

*Profily rozlišují skutečné úložné prostory, povrchy a zařízení. Komponenty se vážou na stabilní*

#### FireConfig ← `Resource`

`systems/world_interaction/fire_config.gd` · 34 ř.

Laditelné hodnoty ohně (SURVIVAL_MECHANICS §12.5). Hodnoty jsou herní odhad, poměry podle PZ.

**Exportované vlastnosti:** `flammability_by_tint: Dictionary[String, float]` – Hořlavost podle tint skupiny nábytku a výjimky podle ID (0 = nehoří).; `flammability_by_item: Dictionary[String, float]`; `contained_items: PackedStringArray` – Ohniště hoří jen v sobě (nešíří se) a po zapálení vydrží tuto dobu.; `contained_fuel_minutes: float`; `fuel_minutes_per_m3: float` – Palivo hořícího předmětu v herních minutách na m³ objemu (minimum 10 min).; `minimum_fuel_minutes: float`; `spread_chance: float` – Šíření: šance za minutu = hořlavost × spread_chance × vítr/déšť, do vzdálenosti spread_radius_m.; `spread_radius_m: float`; `rain_spread_factor: float`; `rain_extra_fuel_per_minute: float`; `max_cells: int`; `burn_radius_m: float` – Zranění: poloměr od středu buňky, poškození za reálnou sekundu, šance popáleniny zombie.; `burn_damage_per_second: float`; `zombie_burn_damage_per_second: float`; `noise_radius_m: float`; `ignite_real_seconds: float` – Akce (reálné sekundy) a hašení.; `extinguish_real_seconds: float`; `extinguisher_radius_m: float`; `water_liters_per_extinguish: float`; `light_energy: float`; `light_range_m: float`; `light_color: Color`

#### FireSystem ← `Node`

`systems/world_interaction/fire_system.gd` · 343 ř.

Oheň (SURVIVAL_SPEC §9.6, SURVIVAL_MECHANICS §12.5): řídká sada hořících předmětů (buňka = jeden předmět). Hoří úložiště ve světě (nábytek, krabice, ohniště); dohořelý nábytek zmizí z plánu domu (FurnitureEdits). Šíří se na hořlavé předměty v okolí, déšť jej tlumí, hráč i zombie v ohni dostávají popáleniny. TODO(phase-12): kouř a CO, spálení celé budovy, hořící zombie, molotov.

**Exportované vlastnosti:** `config: FireConfig`

| Veřejná funkce | Popis |
|---|---|
| `burning_count() -> int` | Počet hořících buněk (testy, debug). |
| `is_burning(container: ContainerComponent) -> bool` |  |
| `flammability(container: ContainerComponent) -> float` | Hořlavost předmětu 0–1 podle katalogu nábytku. |
| `get_actions(container: ContainerComponent) -> Array[ActionEntry]` | Akce pro zaměřené úložiště: zapálit / uhasit. |
| `request(container: ContainerComponent, operation: String, uid: String) -> void` | Zařadí časovanou akci zapálení nebo hašení. |
| `can_execute(container: ContainerComponent, operation: String, uid: String) -> bool` |  |
| `execute(container: ContainerComponent, operation: String, uid: String) -> bool` |  |
| `ignite(container: ContainerComponent) -> bool` | Zapálí předmět; vrací false, když nehoří nebo už hoří. |
| `extinguish(container_id: String) -> void` | Uhasí hořící předmět a odstraní jeho vizuál. |
| `clear() -> void` | Uhasí vše (nová hra, vypnutí systému). |

#### ForagingConfig ← `Resource`

`systems/world_interaction/foraging_config.gd` · 26 ř.

Laditelné hodnoty hledání po zemi (PZ foraging).

**Exportované vlastnosti:** `skill: String` – Dovednost a XP za nález (odpad dává méně).; `xp_per_find: float`; `xp_per_junk: float`; `base_radius_m: float` – Okruh hledání: základ + za úroveň; v noci a v dešti se zmenší.; `radius_per_level_m: float`; `night_radius_multiplier: float`; `rain_radius_multiplier: float`; `find_chance_per_second: float` – Šance na nález za reálnou sekundu hledání a bonus za úroveň.; `find_chance_per_level: float`; `speed_multiplier: float` – Zpomalení chůze při hledání.; `cell_size_m: float` – Buňka zásob: kolik nálezů vydá, a obnova za herní den.; `finds_per_cell: int`; `finds_regen_per_day: float`; `marker_color: Color` – Hledání nefunguje uvnitř budov (kromě pasivní kořisti v nábytku).; `marker_seconds: float`

#### ForagingSystem ← `Node`

`systems/world_interaction/foraging_system.gd` · 295 ř.

Hledání po zemi (PZ foraging / B42 search mode): klávesa H přepne režim, postava jde pomaleji a v okruhu podle dovednosti Sběr, světla a počasí nachází předměty podle krajiny (les, louka, zástavba) a ročního období. Nalezené věci leží na zemi jako běžná hromádka se značkou; převzetí přes nabídku zaměřeného objektu. Rostliny a houby hráč pozná až s dovedností nebo po přečtení časopisu, jinak „Neznámé bobule/houba/rostlina“.

**Exportované vlastnosti:** `config: ForagingConfig`

| Veřejná funkce | Popis |
|---|---|
| `load_data() -> bool` | Načte druhy, zóny a neznámé názvy; neplatný soubor = žádné nálezy. |
| `toggle() -> void` | Zapne/vypne režim hledání (H). |
| `set_active(enabled: bool) -> void` |  |
| `zone_at(at: Vector3) -> String` | Krajina v bodě: forest / meadow / urban / "" (voda, uvnitř budovy). |
| `search_radius() -> float` | Okruh hledání podle dovednosti, denní doby a deště. |
| `candidates(zone: String, month: int) -> Array[Species]` | Druhy dostupné v zóně a měsíci (váhy > 0). |
| `is_identified(entry: Species) -> bool` | Zná postava druh? (dovednost Sběr, nebo dočtený časopis) |
| `visible_name(entry: Species) -> String` | Název, který hráč vidí (neznámé druhy skrytě). |
| `try_find(around: Vector3, force: bool = false) -> ContainerComponent` | Jeden pokus o nález kolem bodu; vrací nalezenou hromádku nebo null. |
| `reveal_known(items: Array[ItemInstance]) -> void` | Odhalí dříve neznámé nálezy v inventáři, když se postava naučí druh (dovednost, časopis). |

#### FurnitureEdits ← `RefCounted`

`systems/world_interaction/furniture_edits.gd` · 71 ř.

Hráčem přesunutý nebo rozebraný nábytek jako delta proti procedurálnímu plánu interiéru (ADR-006). Delta je v chunku budovy pod klíčem `furniture_edits:<id budovy>`: {id nábytku: {"removed": true} | {"xform": Transform3D}}. Plán si pamatuje původní seznam, takže nová hra nebo načtení jiné pozice vrátí přesně vygenerovaný stav.

| Veřejná funkce | Popis |
|---|---|
| `static chunk_of(data: BuildingData) -> Vector2i` | Chunk, do kterého patří delta budovy (první bod půdorysu; nemění se při přesunu nábytku). |
| `static load_edits(data: BuildingData) -> Dictionary` |  |
| `static apply(data: BuildingData, plan: InteriorPlan) -> bool` | Přepočítá plan.furniture z původního seznamu a uložených úprav. Vrací true, když se seznam změnil. |
| `static record_move(data: BuildingData, id: String, local_xform: Transform3D) -> void` |  |
| `static record_removal(data: BuildingData, id: String) -> void` |  |

#### FurnitureWork ← `Node`

`systems/world_interaction/furniture_work.gd` · 396 ř.

Přesouvání a rozebírání nábytku (SURVIVAL_SPEC §9.2, SURVIVAL_MECHANICS §12.4). Nábytek je upečený do jednoho meshe budovy, proto se mění plán interiéru (FurnitureEdits) a budova jej upeče znovu. Přesun: náhled jako průhledný kvádr, LMB položit, Q/E otočit, RMB/Esc zrušit.

**Exportované vlastnosti:** `config: FurnitureWorkConfig`

| Veřejná funkce | Popis |
|---|---|
| `is_moving() -> bool` | Probíhá umísťování nábytku (runtime potlačí nabídku objektu a útoky). |
| `get_actions(container: ContainerComponent) -> Array[ActionEntry]` | Akce pro úložiště, které je nábytkem v budově. |
| `weight_of(item: FurnitureLibrary.Item) -> float` | Odhad hmotnosti z rozměrů kvádru nábytku. |
| `disassembly_rule(item: FurnitureLibrary.Item) -> Dictionary` | Pravidlo rozebrání podle ID nebo tint skupiny; prázdné = nelze rozebrat. |
| `begin_move(container: ContainerComponent) -> void` | Zvedne nábytek: zmizí z budovy (i jeho kolize) a místo něj se ukáže náhled. |
| `cancel_move() -> void` | Vrátí nábytek na původní místo. |
| `request_place() -> void` | Zařadí časované položení na aktuální místo náhledu. |
| `finish_move(floor_point: Vector3, yaw: float) -> bool` | Dokončí přesun: zapíše deltu, vrátí položku do plánu na nové místo a přesune úložiště. |
| `request_disassembly(container: ContainerComponent) -> void` | Zařadí rozebrání; nářadí připraví fronta (vybavení kladiva). |
| `disassembly_yield(item: FurnitureLibrary.Item, id: String) -> Dictionary[String, int]` | Výtěžek podle pravidla a dovednosti; deterministický podle ID nábytku. |
| `finish_disassembly(container: ContainerComponent) -> bool` | Odstraní nábytek: obsah vysype na zem, materiál dá hráči (nebo na zem), zapíše deltu a přepeče budovu. |
| `finish_burn(container: ContainerComponent) -> bool` | Dohořelý nábytek: zmizí z plánu domu i se svým obsahem (bez výtěžku). |

#### FurnitureWorkConfig ← `Resource`

`systems/world_interaction/furniture_work_config.gd` · 20 ř.

Laditelné hodnoty přesouvání a rozebírání nábytku.

**Exportované vlastnosti:** `density_kg_m3: float` – Odhad hmotnosti z objemu kvádru nábytku (kg/m³) a strop pro přenesení jednou osobou.; `max_lift_kg: float`; `place_distance_m: float` – Dosah umístění (m) a otočení na jeden stisk Q/E (stupně).; `rotate_step_degrees: float`; `place_base_real_seconds: float` – Délka položení: základ + za každý kilogram (reálné sekundy).; `place_real_seconds_per_kg: float`; `yield_bonus_per_level: float` – Bonus k výtěžku za úroveň dovednosti a XP za jedno rozebrání.; `disassembly_xp: float`; `hammering_noise_m: float`; `ghost_color: Color`; `ghost_blocked_color: Color`

#### TelevisionProgram ← `Resource`

`systems/world_interaction/television_program.gd` · 10 ř.

Vlastní vzdělávací pořad a čas vysílání; dialogy ani assety PZ se nepřebírají.

**Exportované vlastnosti:** `id: String`; `title: String`; `skill: String`; `hour: int`; `duration_minutes: float`

#### WorldEventConfig ← `Resource`

`systems/world_interaction/world_event_config.gd` · 16 ř.

Autorské parametry událostí, které se ozývají v okolí hráče.

**Exportované vlastnosti:** `gunshot_hour_probability: float`; `gunshot_distance_m: float`; `gunshot_noise_m: float`; `helicopter_first_day: int`; `helicopter_last_day: int`; `helicopter_start_hour: int`; `helicopter_end_hour: int`; `helicopter_pulse_minutes: int`; `helicopter_height_m: float`; `helicopter_orbit_m: float`; `helicopter_noise_m: float`

#### world_events.gd ← `Node3D`

`systems/world_interaction/world_events.gd` · 102 ř.

Deterministické zvuky vzdálené střelby a jednodenního přeletu vrtulníku.

**Exportované vlastnosti:** `runtime: SurvivalRuntime`; `config: WorldEventConfig`

| Veřejná funkce | Popis |
|---|---|
| `get_helicopter_day() -> int` | Vrací stejný den v každém načtení stejného světa. |

#### WorldInteractionConfig ← `Resource`

`systems/world_interaction/world_interaction_config.gd` · 31 ř.

Laditelné potřeby objektů světa; vlastní české pořady, nikoli převzaté scénáře PZ.

**Exportované vlastnosti:** `enabled: bool`; `interaction_real_seconds: float`; `water_cutoff_day: float`; `power_cutoff_day: float`; `residual_water_liters: float`; `fridge_spoil_multiplier: float`; `fridge_warmup_hours: float`; `freezer_thaw_hours: float`; `drink_liters: float`; `drink_thirst_relief: float`; `wash_liters: float`; `wash_wetness: float`; `bed_quality: float`; `sofa_quality: float`; `rest_game_minutes: float`; `rest_recovery_per_minute: float`; `programs: Array[TelevisionProgram]`; `program_days: int`; `program_xp_per_minute: float`; `television_radius_m: float`; `television_noise_radius_m: float`; `oven_temperature_c: float`; `rain_collect_liters_per_hour: float` – Sud na dešťovou vodu: litry za hodinu při plném dešti a kapacita. TODO(phase-15): dešťová voda je zatím pitná (FluidData nemá kontaminaci).; `rain_barrel_capacity_liters: float`

#### WorldObjectProfile ← `Resource`

`systems/world_interaction/world_object_profile.gd` · 10 ř.

Datové chování konkrétního typu nábytku/předmětu; geometrie zůstává v původním generátoru.

#### WorldObjectService ← `Node`

`systems/world_interaction/world_object_service.gd` · 456 ř.

Kompoziční interakce zařízení: voda, trouba, televize, postele a posezení. Vlastní pořady/ladění; neimportuje scénáře, assety ani kód původní hry.

**Exportované vlastnosti:** `config: WorldInteractionConfig`

| Veřejná funkce | Popis |
|---|---|
| `load_profiles() -> bool` | Načte explicitní pokrytí nábytku/venkovních typů bez změny generátorů. |
| `static furniture_identifier(building_id: String, entry: Dictionary) -> String` | Dosažitelnost, přívod a aktuální náplň se kontrolují také při dokončení akce. |
| `can_execute(target: ContainerComponent, operation: String, uid: String = "") -> bool` | Dosažitelnost, přívod a aktuální náplň se kontrolují také při dokončení akce. |
| `get_actions(target: ContainerComponent) -> Array[ActionEntry]` | Sestaví nabídku včetně nedostupných akcí s českým důvodem. |
| `request(target: ContainerComponent, operation: String, uid: String = "") -> void` | Zařadí interakci do existující fronty, nikoli do paralelního systému akcí. |
| `execute(target: ContainerComponent, operation: String, uid: String = "") -> bool` | Provede ověřený efekt; změny objektu se ihned zapíší do chunkové delty. |
| `available_water(target: ContainerComponent) -> float` | Přívod vody, nebo zbývající zásoba po odstávce. |
| `take_water(target: ContainerComponent, requested: float) -> float` | Odebere nejvýše dostupný objem; záporný požadavek nic neodebírá. |
| `has_power() -> bool` | Jednoduchý přívod s konfigurovatelným dnem odstávky. |
| `synchronize_lighting() -> void` | Přepne načtená světla jen při změně sítě nebo nastavení interakcí. |
| `describe(target: ContainerComponent) -> String` | Stav zařízení a pořadu pro prohlédnutí. |
| `advance(_game_seconds: float) -> void` | Minutový tick i catch-up po stream-in; nesledující postava nedostane zpětné TV XP. |
| `synchronize(target: ContainerComponent, live_tick: bool = false) -> void` | Dohoní stárnutí potravin a tepelné zpracování do odstávky. |
| `cooking_fraction(target: ContainerComponent, item: ItemInstance) -> float` | Průběh vaření 0–1 pro pruh v inventáři, nebo -1, když se položka právě nevaří. Mezi minutovými ticky se dopočítává jen vizuálně, herní data (heated_minutes) se nemění. |
| `refrigerated_age_hours(from: float, to: float, frozen: bool = false) -> float` | Integruje pomalejší stárnutí před odstávkou a pozvolné oteplení po ní. |
| `open_container(target: ContainerComponent) -> bool` | Otevře kontejner a při prvním vytvoření kořisti zohlední chlazení od začátku světa. |
| `current_program(target: ContainerComponent) -> String` | Vlastní český vzdělávací kanál v 6/12/18 h, zpravodajský kanál bez XP. |
| `request_sleep(target: ContainerComponent) -> void` | Spánek využije existující SleepAction s dosahem a kvalitou místa. |
| `request_rest(target: ContainerComponent) -> void` | Odpočinek na gauči/sedadle neobnovuje dlouhodobou únavu. |

<a id="ui"></a>
## Uživatelské rozhraní

### `ui/debug/`

#### DebugOverlay ← `CanvasLayer`

`ui/debug/debug_overlay.gd` · 330 ř.

Ladicí overlay (F3, akce `debug_overlay`): FPS, pozice lokálně i v S-JTSK, aktuální chunk, počet načtených chunků, draw calls. Obsahuje záložky: Výkon, Grafika, Debug, Svět – přepínat šipkami ←/→ nebo Tab/Shift+Tab.

**Exportované vlastnosti:** `world_meta_path: String` – Cesta k world_meta.json pro převod do S-JTSK.

#### FreeCamera ← `Camera3D`

`ui/debug/free_camera.gd` · 220 ř.

Volná (letová) kamera pro průzkum světa. F4 = noclip a návrat do místa kamery, T = návrat na zem pod kamerou. Ovládání: myš = rozhlížení, WASD = pohyb, mezerník = nahoru, Ctrl = dolů, Shift = rychleji, kolečko myši = změna rychlosti. Při zapnutí se hráč zmrazí a streaming (terén, budovy) sleduje kameru.

**Exportované vlastnosti:** `base_speed_mps: float`; `fast_multiplier: float`; `min_speed_mps: float`; `max_speed_mps: float`; `wheel_step: float` – Násobek rychlosti na jeden krok kolečka.; `return_clearance_m: float` – Rezerva kapsle a rozsah hledání volného místa při návratu z noclipu.; `return_search_step_m: float`; `return_search_height_m: float`

| Veřejná funkce | Popis |
|---|---|
| `set_active(enable: bool, land_below: bool = false) -> void` | Zapne/vypne volnou kameru. |

### `ui/devtools/`

#### ClothingEditorTab ← `VBoxContainer`

`ui/devtools/clothing_editor_tab.gd` · 9 ř.

Editor oděvu – placeholder pro budoucí implementaci.

| Veřejná funkce | Popis |
|---|---|
| `setup(_config: DevToolsConfig) -> void` |  |

#### DevToolsConfig ← `Resource`

`ui/devtools/devtools_config.gd` · 74 ř.

Konfigurace pro vývojářské nástroje (pouze debug build). Všechny nastavení jsou uloženy v user://devtools.cfg

**Exportované vlastnosti:** `enabled: bool`; `auto_open_on_start: bool`; `show_performance_overlay: bool`; `show_debug_info: bool`; `python_path: String`; `geo_pipeline_path: String`; `building_studio_path: String`; `asset_swap_path: String`; `default_item_weight: float`; `default_item_category: String`; `default_vehicle_mass: float`; `default_clothing_insulation: float`

| Veřejná funkce | Popis |
|---|---|
| `load_config() -> void` | Funkce pro načtení/uložení konfigurace |
| `save_config() -> void` |  |

#### DevToolsPanel ← `Control`

`ui/devtools/devtools_panel.gd` · 45 ř.

Hlavní panel vývojářských nástrojů – zobrazí se jako záložka v hlavním menu. Pouze pro debug build.

| Veřejná funkce | Popis |
|---|---|
| `show_panel() -> void` |  |
| `hide_panel() -> void` |  |
| `is_enabled() -> bool` |  |
| `set_enabled(enabled: bool) -> void` |  |

#### ItemEditorTab ← `VBoxContainer`

`ui/devtools/item_editor_tab.gd` · 9 ř.

Editor položek – placeholder pro budoucí implementaci.

| Veřejná funkce | Popis |
|---|---|
| `setup(_config: DevToolsConfig) -> void` |  |

#### MapExtensionTab ← `VBoxContainer`

`ui/devtools/map_extension_tab.gd` · 9 ř.

Rozšíření mapy – placeholder pro budoucí implementaci.

| Veřejná funkce | Popis |
|---|---|
| `setup(_config: DevToolsConfig) -> void` |  |

#### VehicleEditorTab ← `VBoxContainer`

`ui/devtools/vehicle_editor_tab.gd` · 9 ř.

Editor vozidel – placeholder pro budoucí implementaci.

| Veřejná funkce | Popis |
|---|---|
| `setup(_config: DevToolsConfig) -> void` |  |

#### WorldGenTab ← `VBoxContainer`

`ui/devtools/world_gen_tab.gd` · 175 ř.

Záložka pro generování světa z reálných dat.

**Exportované vlastnosti:** `region_x: int`; `region_z: int`; `area_type: String`; `area_name: String`; `steps: Array[String]`

| Veřejná funkce | Popis |
|---|---|
| `setup(config: DevToolsConfig) -> void` |  |

### `ui/hud/`

#### PlayerHud ← `CanvasLayer`

`ui/hud/player_hud.gd` · 96 ř.

Herní HUD: zaměřovač, výzva k interakci a ukazatel výdrže. Napojuje se přes EventBus (player_spawned, interaction_prompt_changed, game_state_changed). UI se staví v kódu, aby nevyžadovalo ručně laděnou scénu (dočasné, TODO(phase-7): ui theme).

| Veřejná funkce | Popis |
|---|---|
| `set_survival_mode(enabled: bool) -> void` | Survival HUD používá kruhový moodle výdrže; zaměřovač a výzvy zůstávají původní. |

### `ui/loading/`

*`LoadingScreen` obsluhuje výměnu scén přes `change_scene` i postup importu projektu přes `begin` a `step`.*

#### LoadingScreen ← `CanvasLayer`

`ui/loading/loading_screen.gd` · 225 ř.

Načítací okno (ADR-125): malé samostatné okno s popisem kroku a ukazatelem průběhu. Žije pod kořenem stromu, takže přežije výměnu scény – hub ji ukáže při otevírání projektu, cílová scéna (editor projektu, hlavní menu, editor mapy…) ji po načtení zavře sama: bez `hold` se zavře pár snímků po výměně scény. Neznámý průběh (-1) = běžící pruh. Použití: LoadingScreen.change_scene(get_tree(), path, "Otevírám projekt…") · var l := LoadingScreen.begin(tree, "Načítám mapu"); l.step("Terén", 0.4); … l.finish()

| Veřejná funkce | Popis |
|---|---|
| `static begin(tree: SceneTree, title_text: String, detail: String = "") -> LoadingScreen` | Ukáže (nebo znovu použije) načítací okno. |
| `static current(tree: SceneTree) -> LoadingScreen` | Běžící načítací okno, nebo null. |
| `static hold(tree: SceneTree) -> LoadingScreen` | Okno zůstane, dokud ho cílová scéna nezavře (`end`). |
| `static end(tree: SceneTree) -> void` | Zavře okno, pokud běží. |
| `static change_scene(tree: SceneTree, path: String, title_text: String, detail: String = "") -> void` | Vymění scénu s načítacím oknem: soubor scény se načte ve vlákně (skutečný průběh), pak výměna. |
| `static drawn(tree: SceneTree) -> void` | Počká, až se okno vykreslí (2 snímky; funguje i bez vykreslování – headless). |
| `step(detail: String, progress: float = -1.0) -> void` | Krok načítání: popis a průběh 0–1 (-1 = neznámý). |
| `finish() -> void` | Zavře okno (krátké prolnutí). |
| `modulate_all(alpha: float) -> void` | Průhlednost obsahu načítacího okna. |

### `ui/ps1/`

*- `ps1_post_process.gd` (`PS1PostProcess`, CanvasLayer) – celoobrazovkový efekt (virtuální rozlišení, 15bit barvy,*

#### PS1PostProcess ← `CanvasLayer`

`ui/ps1/ps1_post_process.gd` · 60 ř.

PS1 vzhled celé hry (ADR-031): celoobrazovkový efekt (nízké rozlišení, 15bit barvy, dithering), menší vnitřní rozlišení 3D (výkon) a globální parametry shaderů světa (přichycení vrcholů, afinní textury). Vše řídí `Settings` → sekce "video": ps1_enabled, ps1_height, ps1_dither, ps1_vertex_snap, ps1_affine. Rozšiřeno o: render_scale, shadow_distance, shadow_quality, msaa, anisotropic_filter, texture_filter, lod_multiplier, grass_distance, tree_lod_distance, building_lod_distance, terrain_lod_distance. Vkládá se do herních scén jako uzel (CanvasLayer pod HUD); bez něj platí výchozí globální parametry z project.godot.

| Veřejná funkce | Popis |
|---|---|
| `apply() -> void` | Načte nastavení a použije je (volá se i při změně velikosti okna). |

### `ui/survival/`

*Herní datum, rychlost, průběh akce, živý inventář (I) a radiální menu (podržené F).*

#### appearance_editor.gd ← `PanelContainer`

`ui/survival/appearance_editor.gd` · 166 ř.

Izolovaný náhled vzhledu; svět ani hráče při vytváření hry neinstancuje.

**Signály:** `apply_requested(build: CharacterBuild)`; `cancelled(build: CharacterBuild)`

| Veřejná funkce | Popis |
|---|---|
| `show_configuration(build: CharacterBuild) -> void` | Otevře kopii návrhu a zobrazí skutečný civilní model v odděleném viewportu. |

#### B42MenuConfig ← `Resource`

`ui/survival/b42_menu_config.gd` · 8 ř.

Ladění původní animované titulní obrazovky B42.

**Exportované vlastnosti:** `lightning_interval_seconds: float`; `lightning_flash_seconds: float`; `lighting_fade_seconds: float`

#### B42Ui ← `RefCounted`

`ui/survival/b42_ui.gd` · 35 ř.

Přístup k bitmapám původního rozhraní B42 z lokálně importovaných atlasů.

| Veřejná funkce | Popis |
|---|---|
| `static texture(id: String) -> Texture2D` | Vrátí existující originální texturu podle názvu. |
| `static icon_button(button: Button, id: String) -> void` | Nastaví tlačítku původní bitmapu a ponechá český tooltip. |
| `static trait_icon(id: String) -> Texture2D` | Ikony rysů respektují existující pojmenování B42. |
| `static profession_icon(id: String) -> Texture2D` | Původní bitmapa povolání, s historickým suffixem čísla varianty. |

#### body_diagram.gd ← `Control`

`ui/survival/body_diagram.gd` · 67 ř.

Původní B42 masky pro zobrazení a přesný výběr zraněné části těla.

**Signály:** `part_selected(part: int, context: bool)`

**Exportované vlastnosti:** `config: ConfigResource`

| Veřejná funkce | Popis |
|---|---|
| `part_at(point: Vector2) -> int` | Vrátí anatomickou část podle neprůhledného pixelu masky; mimo siluetu vrátí -1. |

#### body_status_panel.gd ← `HBoxContainer`

`ui/survival/body_status_panel.gd` · 106 ř.

Zdraví a ochrana čtou skutečný stav těla; ošetření předávají existující frontě HUDu.

**Signály:** `treatment_requested(part: int)`

**Exportované vlastnosti:** `config: ConfigResource`

| Veřejná funkce | Popis |
|---|---|
| `refresh(protection: bool) -> void` | Překreslí řádky jen při změně zranění, ochrany nebo výběru. |

#### BodyUiConfig ← `Resource`

`ui/survival/body_ui_config.gd` · 12 ř.

Rozvržení a barvy tělesného přehledu podle původních masek B42.

**Exportované vlastnosti:** `diagram_size: Vector2`; `list_width: float`; `wound_color: Color`; `treated_color: Color`; `selected_color: Color`; `body_masks: PackedStringArray`; `mirrored_parts: PackedInt32Array`

#### CharacterCreator ← `PanelContainer`

`ui/survival/character_creator.gd` · 378 ř.

Tvorba postavy: povolání, výhody, nevýhody, výběr, body a přehled startovních atributů. Pracuje s návrhem; běžící postavu mění až potvrzení nové hry.

**Signály:** `apply_requested(build: CharacterBuild)`; `cancelled()`

**Exportované vlastnosti:** `ui_config: CharacterUiConfig`

| Veřejná funkce | Popis |
|---|---|
| `show_configuration(catalog: CharacterCatalog, build: CharacterBuild) -> void` | Otevře nezávislý návrh; úpravy nezapisuje do savu ani do živé hry. |
| `get_configuration() -> CharacterBuild` | Vrátí pouze platný návrh s nezáporným rozpočtem. |

#### CharacterUiConfig ← `Resource`

`ui/survival/character_ui_config.gd` · 50 ř.

České názvy referenčních atributů; původní zobrazované texty hry se nepřebírají.

**Exportované vlastnosti:** `attribute_labels: Dictionary[String, String]`; `skill_labels: Dictionary[String, String]`; `preset_path: String`; `random_trait_limit: int`; `description_height: float`; `skill_groups: Dictionary[String,PackedStringArray]` – Kategorie a rozměry panelu dovedností po vzoru B42.; `skill_row_height: float`; `skill_panel_width: float`

#### CraftingWindow ← `SurvivalWindow`

`ui/survival/crafting_window.gd` · 167 ř.

Okno ruční výroby s filtrem a přehledem dostupných surovin.

| Veřejná funkce | Popis |
|---|---|
| `refresh_recipes() -> void` | Obnoví nabídku po změně inventáře a zachová zvolený recept. |
| `capture_favorites() -> PackedStringArray` | Vrátí oblíbené recepty k uložení se stavem UI. |
| `restore_favorites(state: Variant) -> void` | Obnoví pouze ID, která stále existují v katalogu. |

#### InventoryItemView ← `Control`

`ui/survival/inventory_item_view.gd` · 322 ř.

Strom inventáře se sloupci, skutečnými taškami, skupinami shodných předmětů a drag-and-drop. UI neposouvá model inventáře; pouze žádá existující časované akce.

**Signály:** `item_clicked(index: int, at_position: Vector2, button: int)`; `item_activated(index: int)`; `transfer_requested(source: InventoryComponent, target: InventoryComponent, uids: PackedStringArray, bag_uid: String)`; `sort_changed()`

| Veřejná funkce | Popis |
|---|---|
| `clear() -> void` | Přestaví data se zachováním výběru a rozbalení podle UID/skupiny, nikoli indexu řádku. |
| `add_inventory_item(item: ItemInstance, label_text: String, parent_uid: String = "") -> int` | Přidá skutečný ItemInstance; stejné kusy seskupí vizuálně, neslučuje jejich UID/stav. |
| `finish_refresh() -> void` | Dokončí obnovení skutečného vícenásobného výběru po naplnění stromu. |
| `select(index: int, single: bool = true) -> void` | Vizuálně vybere odpovídající skutečný kus, případně jeho jednočlennou skupinu. |
| `get_selected_items() -> PackedInt32Array` | Indexy skutečných kusů, včetně celé vybrané skupiny, bez duplicit. |
| `get_item_metadata(index: int) -> String` | UID je oddělené od textu a pořadí v tabulce. |
| `selected_uids() -> PackedStringArray` | Celý výběr pro přenos více kusů a drag-and-drop. |
| `sorted_items(items: Array[ItemInstance]) -> Array[ItemInstance]` | Řazení se aplikuje na každé patro stromu, model inventáře zůstává beze změn. |
| `make_transfer_payload() -> Dictionary` | Čistá data přenosu pro GUI/testy, bez okamžitého pohybu předmětů. |
| `update_activity(using: Dictionary[String,float], cooking: Dictionary[String,float]) -> void` | Průběhové pozadí zachová nativní ikony, text, výběr a drag-and-drop stromu. |

#### InventoryUiConfig ← `Resource`

`ui/survival/inventory_ui_config.gd` · 22 ř.

Rozměry a barevnost oken nad sdíleným tématem originálního rozhraní B42.

**Exportované vlastnosti:** `font_size: int`; `background: Color`; `border: Color`; `header: Color`; `left_position: Vector2`; `right_position: Vector2`; `window_size: Vector2`; `minimum_size: Vector2`; `debug_items_per_frame: int` – Rozpočet přidávání řádků ladicího katalogu, bez načítání modelů.; `use_progress_color: Color` – Průběh přes celé pozadí řádku, ne další malý widget/sloupec.; `cooking_progress_color: Color`; `progress_refresh_seconds: float`

#### ItemIconFactory ← `RefCounted`

`ui/survival/item_icon_factory.gd` · 94 ř.

Ikony původní B42 pro katalogové předměty, procedurální geometrie pro další definice.

| Veřejná funkce | Popis |
|---|---|
| `get_icon(definition: ItemDefinition) -> Texture2D` | Jednu ikonu vytvoří pouze jednou pro daný katalogový předmět. |

#### main_menu.gd ← `ColorRect`

`ui/survival/main_menu.gd` · 489 ř.

Úvod a konfigurace hry bez hráče a bez instancovaného světa.

**Exportované vlastnosti:** `menu_config: MenuConfig`

#### MoodleBadge ← `PanelContainer`

`ui/survival/moodle_badge.gd` · 49 ř.

Stavové indikátory se skutečnými bitmapami původní B42.

| Veřejná funkce | Popis |
|---|---|
| `configure(title: String, level: int, description: String) -> void` | Nastaví český popis, stupeň a vysvětlení skutečně implementovaného stavu. |

#### SandboxEditor ← `PanelContainer`

`ui/survival/sandbox_editor.gd` · 369 ř.

Hráčské nastavení nové hry: datum, čas, délka dne/akcí a loot po kategoriích. Pouze sestaví validní kopii konfigurace; nikdy samo neresetuje ani neukládá hru.

**Signály:** `apply_requested(config: SandboxConfig)`; `cancelled()`; `message_requested(text: String)`

**Exportované vlastnosti:** `ui_config: SandboxUiConfig`

| Veřejná funkce | Popis |
|---|---|
| `show_configuration(config: SandboxConfig, database: ItemDatabase) -> void` | Zobrazí kopii aktuálního nastavení; původní Resource ani běžící hru nemění. |
| `get_configuration() -> SandboxConfig` | Vrátí validní návrh nové hry; neplatný návrh vrátí null bez vedlejších účinků. |

#### SandboxUiConfig ← `Resource`

`ui/survival/sandbox_ui_config.gd` · 10 ř.

Vlastní hráčské popisky/presety pro implementované volby; netvrdí úplnou shodu s B42.

**Exportované vlastnosti:** `presets: Array[SandboxConfig]`; `rarity_labels: PackedStringArray`; `rarity_multipliers: PackedFloat32Array` – Vlastní pracovní ladění podle návrhu mechanik, nikoli převzatý preset PZ.; `category_labels: Dictionary[String, String]`

#### SkillsPanel ← `Control`

`ui/survival/skills_panel.gd` · 65 ř.

Panel B42 dovedností: původní bitmapové dílky, skutečné XP a bonusy knih/profese.

| Veřejná funkce | Popis |
|---|---|
| `refresh() -> void` | Překreslí pouze aktuální stav; seznam neobsahuje desítky každosnímkových uzlů. |

#### SurvivalHud ← `CanvasLayer`

`ui/survival/survival_hud.gd` · 1364 ř.

Survival HUD: herní hodiny, průběh akce, živý inventář a radiální kontextové menu. Inventář nezastavuje hru. Všechny texty pro hráče procházejí tr().

| Veřejná funkce | Popis |
|---|---|
| `is_open() -> bool` | Je některý survival overlay otevřený? |
| `toggle_debug_menu() -> void` | Otevře nabídku ladicích nástrojů v debug sestavení. |
| `is_world_map_open() -> bool` | Otevře nebo zavře mapu skutečného okolí hráče. |
| `toggle_minimap() -> void` | Přepne pasivní minimapu sledující hráče. |
| `toggle_world_map() -> void` | Otevře nebo zavře mapu skutečného okolí hráče. |
| `toggle_character() -> void` | Přepne panel potřeb postavy bez pozastavení hry. |
| `blocks_movement() -> bool` | Okna inventáře/postavy ponechávají WASD aktivní; formuláře a psaní ho blokují. |
| `is_inventory_open() -> bool` | Pravé tlačítko uvnitř inventáře patří nabídce předmětů. |
| `open_inventory() -> void` | Otevře inventář bez pauzy světa a bez automatického zápisu na disk. |
| `toggle_inventory() -> void` | Přepne inventář klávesou I. |
| `close() -> void` | Zavře overlay, běžící časované akce pokračují. |
| `show_game_over(reason: String) -> void` | Otevře ovládání konce hry a vrátí kurzor hráči. |
| `show_actions(entries: Array[ActionEntry]) -> void` | Radiální menu včetně nedostupných položek s vysvětlením v tooltipu. |
| `refresh() -> void` | Aktualizuje seznamy se zachováním výběru konkrétního UID. |
| `update_status() -> void` | Plynulá aktualizace hodin a průběhu bez přestavování seznamů. |
| `message(text: String) -> void` | Krátká zpráva k akci, neblokuje ovládání. |
| `begin_world_intro(town: String) -> void` | Po načtení herní scény vyhledá dům a zobrazí potvrzení vstupu. |
| `is_health_open() -> bool` | Umožní kartě zdraví obsloužit pravé kliknutí. |
| `toggle_crafting() -> void` | Přepne výrobu se zachováním ostatních oken. |
| `capture_inventory_layout() -> Dictionary` | Rozvržení je součást uložené hry, ne skrytý zápis při každém přetažení. |
| `restore_inventory_layout(state: Dictionary) -> void` | Obnoví podporované pozice a rozměry nezávislých oken. |

#### SurvivalWindow ← `Panel`

`ui/survival/survival_window.gd` · 158 ř.

Přesouvatelné, měnitelné, sbalitelné a připnutelné okno v jednom CanvasLayer.

**Signály:** `closed()`

**Exportované vlastnosti:** `config: InventoryUiConfig`

| Veřejná funkce | Popis |
|---|---|
| `set_collapsed(value: bool) -> void` | Schová obsah bez ztráty rozšířené velikosti a umístění. |
| `capture_layout() -> Dictionary` | Čistý uživatelský rozvrh pro uložení hry. |
| `restore_layout(state: Dictionary) -> void` | Obnoví validní rozvrh a udrží záhlaví na aktuální obrazovce. |

#### SurvivalWorldMap ← `Control`

`ui/survival/survival_world_map.gd` · 295 ř.

Severem nahoru orientovaná mapa využívající načtené půdorysy a dopravní linie.

| Veřejná funkce | Popis |
|---|---|
| `center_on_player() -> void` | Vycentruje mapu na skutečnou pozici hráče. |

<a id="editor"></a>
## Nástroje (hub, editor projektu, editor mapy, studia)

### `editor/`

*Editor mapy (ADR-116, návod a formát dat: `docs/MAP_EDITOR.md`).*

#### MapEditor ← `Node`

`editor/map_editor.gd` · 749 ř.

Editor mapy (ADR-116, docs/MAP_EDITOR.md): stejný procedurální svět jako ve hře (benesov_preview.tscn) s kamerou editoru, modulárními nástroji, vrstvami ručních úprav, importem modelů a exportem modů. Spuštění: hlavní menu → Editor mapy, scéna res://editor/map_editor.tscn (F6), nebo exportovaná hra s parametrem `-- --map-editor` (mod tools mimo Godot editor).

**Exportované vlastnosti:** `config: MapEditorConfig`

| Veřejná funkce | Popis |
|---|---|
| `set_preview_lighting(environment_on: bool, sun_on: bool) -> void` | Scéna má vlastní prostředí / slunce → náhledové se vypne (jako v Godotu). |
| `select_tool(tool_id: StringName) -> void` |  |
| `set_editor_active(on: bool) -> void` | Editor projektu: zapne / pozastaví editor mapy (zpracování, vstup, UI, PS1 efekt) při přepínání záložek. |
| `save_layers() -> void` | Uloží vrstvy úprav (editor projektu před spuštěním hry). |

### `editor/core/`

#### MapAssetCatalog ← `RefCounted`

`editor/core/map_asset_catalog.gd` · 176 ř.

Seznam modelů, které editor mapy umí položit: pojmenované venkovní předměty (exterior_models.json), nábytek z katalogu interiérů, všechny modely v `res://assets/models` a vlastní modely vrstev. Položka: {id, name, category, source}. ID = cesta k modelu nebo `model:<vrstva>/<id>`.

**Signály:** `changed()`

| Veřejná funkce | Popis |
|---|---|
| `build() -> void` |  |
| `add_prefabs() -> void` | Prefaby projektu (ADR-119) – kategorie „Prefaby“, asset "prefab:<id>". |
| `add_scenes() -> void` | Scény projektu (ADR-120) – kategorie „Scény“, asset "scene:<cesta>". |
| `rebuild_custom() -> void` | Obnoví vlastní modely (po importu nebo úpravě). |
| `find(asset_id: String) -> Dictionary` |  |
| `display_name(asset_id: String) -> String` | Čitelný název modelu. |
| `categories() -> PackedStringArray` | Kategorie seřazené (první = všechny). |
| `filter(category: String, query: String) -> Array[Dictionary]` | Položky podle kategorie ("" = vše) a hledaného textu. |

#### MapEditorCamera ← `Camera3D`

`editor/core/map_editor_camera.gd` · 189 ř.

Kamera editoru mapy. Ovládání jako v běžných editorech: pravé tlačítko + myš = rozhlížení, s ním WASD = let, Q/E = dolů/nahoru, Shift = rychleji, kolečko = rychlost letu; kolečko bez tlačítka = přiblížení k bodu pod kurzorem; prostřední tlačítko = posun; Alt + levé = kroužení kolem bodu; `focus` = zaměření na výběr (F). Kamera je zároveň cílem streamingu světa.

**Signály:** `moved()`

| Veřejná funkce | Popis |
|---|---|
| `setup(editor_config: MapEditorConfig) -> void` |  |
| `look_from(from: Vector3, at: Vector3) -> void` | Nastaví polohu a pohled na bod. |
| `is_navigating() -> bool` |  |
| `handle_input(event: InputEvent) -> bool` | Zpracuje vstup nad 3D oknem; true = spotřebováno. |
| `focus(bounds: AABB) -> void` | Plynule zaměří kameru na obálku (výběr). |
| `jump_to(point: Vector3, height: float) -> void` | Skok na místo (shora, ze šikma). |

#### MapEditorConfig ← `Resource`

`editor/core/map_editor_config.gd` · 52 ř.

Laditelné hodnoty editoru mapy (ADR-116). Instance: `res://data/definitions/map_editor/map_editor.tres`.

**Exportované vlastnosti:** `fly_speed_mps: float` – Rychlost letu (m/s) při startu a meze kolečka.; `fly_speed_min_mps: float`; `fly_speed_max_mps: float`; `fast_multiplier: float` – Násobek rychlosti se Shiftem.; `look_sensitivity_deg: float` – Citlivost myši (stupně na pixel).; `zoom_step: float` – Krok přiblížení kolečkem (podíl vzdálenosti k bodu pod kurzorem).; `camera_far_m: float` – Dohled kamery editoru (m).; `start_height_m: float` – Výchozí poloha kamery nad počátkem (m) a sklon pohledu (stupně).; `start_pitch_deg: float`; `snap_to_objects: bool`; `align_to_normal: bool`; `grid_enabled: bool`; `grid_sizes_m: PackedFloat32Array`; `grid_size_index: int`; `angle_snap_enabled: bool`; `angle_step_deg: float`; `brush_radius_m: float`; `brush_radius_max_m: float`; `paint_density: float` – Objektů na 100 m² za jeden tah štětce.; `paint_spacing_m: float` – Nejmenší rozestup objektů štětce (m).; `paint_scale_min: float`; `paint_scale_max: float`; `paint_interval_s: float` – Interval opakování štětce při tažení (s).; `thumbnail_size_px: int`; `thumbnails_per_frame: int` – Nejvýš tolik náhledů modelů za snímek.; `undo_limit: int`; `accent_color: Color` – Barevný akcent rozhraní.; `ps1_preview: bool` – PS1 post-proces v editoru (lze přepnout v menu Zobrazení).

#### MapEditorContext ← `Node`

`editor/core/map_editor_context.gd` · 593 ř.

Sdílený stav editoru mapy: svět, kamera, výběr, nastavení přichytávání, historie a všechny změny dat. Nástroje a panely mění data jen přes tento uzel (`commit_objects`, `commit_removals`, `commit_loot`), takže každá změna má krok zpět a správně přestaví dotčené chunky.

**Signály:** `selection_changed()`; `objects_changed(uids: PackedStringArray)`; `removals_changed()`; `loot_changed(building_id: String)`; `paint_changed()`; `layer_changed()`; `settings_changed()`; `assets_chosen()`; `status(text: String)`; `tool_requested(tool_id: StringName)`

| Veřejná funkce | Popis |
|---|---|
| `setup(editor_config: MapEditorConfig) -> void` |  |
| `layer() -> MapEditLayer` |  |
| `set_layer(target: MapEditLayer) -> void` |  |
| `get_record(uid: String) -> Dictionary` | Záznam objektu z kterékoli vrstvy (prázdný = neexistuje). |
| `is_editable(uid: String) -> bool` |  |
| `say(text: String) -> void` |  |
| `notify_settings() -> void` |  |
| `choose_assets(assets: PackedStringArray) -> void` |  |
| `set_selection(uids: PackedStringArray) -> void` |  |
| `toggle_selected(uid: String) -> void` |  |
| `selection_bounds() -> AABB` | Obálka výběru ve světě. |
| `commit_objects(title: String, after: Dictionary) -> void` | Změní objekty: `after` uid → nový záznam ({} = smazat). Stav před změnou si zjistí sám. |
| `new_object(asset: String, position: Vector3, rotation_deg: Vector3, scale: Vector3) -> Dictionary` | Nový objekt (uid dostane z aktivní vrstvy); vrací uid. |
| `commit_removals(title: String, added: Array[Dictionary], erased: Array[Dictionary]) -> void` | Přidá a odebere procedurální odebrání (záznamy {kind/kinds, at, r} nebo {building, at}). |
| `commit_loot(building_id: String, record: Dictionary) -> void` | Úprava lootu budovy ({} = procedurální loot). |
| `commit_model(model_id: String, record: Dictionary) -> void` | Popis modelu (vlastní model nebo úprava kolize/měřítka modelu z projektu). |
| `commit_paint(title: String, before: Dictionary, after: Dictionary, area: Rect2) -> void` | Malba povrchu terénu: stav chunků před a po tahu (Vector2i → Image nebo null), `area` = dotčená oblast. |
| `refresh_paint_area(area: Rect2, dependents: bool) -> void` | Promítne malbu do mapy využití a textury terénu; `dependents` = přepočítat i trávu a stromy parků. |
| `commit_building_move(building_id: String, record: Dictionary, chunks: Array[Vector2i]) -> void` | Posun budovy ({} = vrátit na původní místo); `chunks` = chunky budov k přestavění. |
| `commit_adopt(removal: Dictionary, record: Dictionary) -> void` | Převzetí procedurálního předmětu: v jednom kroku ho odebere z generátoru a vloží jako objekt vrstvy. |
| `commit_terrain(title: String, before: Dictionary, after: Dictionary, area: Rect2, live_applied: bool = false) -> void` | Úprava výšek: stav chunků před a po tahu (Vector2i → PackedFloat32Array, prázdné = bez úpravy). `live_applied` = výšky už jsou ve vrstvě i v načtených dlaždicích (živá úprava štětcem); první provedení kroku pak jen postupně postaví kolize a usadí trávu a stromy, bez nového čtení dlaždic. Zpět/znovu jdou celou cestou. |
| `refresh_terrain(coords: Array[Vector2i], area: Rect2, dependents: bool, reload_tiles: bool = true) -> void` | Znovu postaví terén chunků; `dependents` = přepočítat i trávu a stromy (stojí na terénu). `reload_tiles` = false: výšky v paměti jsou aktuální (živá úprava), přestaví se jen kolize. |
| `commit_roads(title: String, before: Dictionary, after: Dictionary, chunks: Array[Vector2i]) -> void` | Úprava silnic a mostů (celý dokument roads vrstvy před a po); `chunks` = chunky k přestavění. |
| `mouse_in_viewport() -> bool` | Je myš nad 3D oknem? |
| `mouse_position() -> Vector2` | Poloha myši v souřadnicích 3D okna. |
| `surface_hit(screen: Vector2, terrain_only: bool = false, exclude: Array[RID] = []) -> Dictionary` | Zásah povrchu světa pod bodem obrazovky: {position, normal, collider, rid}; prázdné = nic. `terrain_only` = jen terén a silnice (ignoruje budovy a objekty); `exclude` = RID těles. |
| `ray(from: Vector3, to: Vector3, terrain_only: bool = false, exclude: Array[RID] = []) -> Dictionary` | Paprsek ve světě (vrstva world), s volitelným filtrem jen na terén. |
| `is_ground(collider: Variant) -> bool` | Je těleso terén nebo silnice (ne budova ani objekt)? |
| `building_of(collider: Variant) -> Building` | Budova, k níž těleso patří (nebo null). |
| `terrain_height(x: float, z: float) -> float` | Výška terénu z dat (bez fyziky); NAN mimo načtený terén. |
| `drop(position: Vector3, bottom: float, exclude: Array[RID] = [], from_height: float = 200.0) -> Dictionary` | Položí objekt na povrch pod bodem: shora dolů na první těleso (se zapnutým přichytáváním i na objekty a střechy pod ním, jinak jen na terén). `bottom` = spodek modelu vůči jeho počátku. Vrací {position, normal} nebo prázdné. |
| `anchor_offset(asset: String, basis: Basis) -> Vector3` | Posun počátku modelu vůči středu jeho spodku (v natočení a měřítku `basis`). Modely s počátkem mimo geometrii by jinak ležely o kus vedle kurzoru: poloha objektu = bod pod kurzorem − tento posun. |
| `record_center(record: Dictionary) -> Vector3` | Střed obálky objektu ve světě (pivot gizma a otáčení). |
| `edit_bodies() -> Array[RID]` | Tělesa kolize objektů z vrstev (vyloučení při přichytávání, aby objekt nepřistál sám na sobě). |
| `snap_vector(v: Vector3) -> Vector3` |  |
| `snap_angle(degrees: float) -> float` |  |
| `rotation_for(normal: Vector3, yaw_deg: float) -> Vector3` | Natočení (stupně) ze směru normály a otočení kolem osy Y. |
| `describe_position(p: Vector3) -> String` | Text souřadnic (lokální + S-JTSK). |

#### MapEditorGhosts ← `Node3D`

`editor/core/map_editor_ghosts.gd` · 49 ř.

Náhledy objektů při pokládání a tažení (průsvitné kopie modelů). Skutečná data se mění až po puštění myši.

| Veřejná funkce | Popis |
|---|---|
| `show_items(items: Array[Array]) -> void` | Zobrazí náhledy: pole dvojic [asset_id, Transform3D]. |
| `hide_all() -> void` |  |
| `set_tint(color: Color) -> void` |  |

#### MapEditorOverlay ← `Node3D`

`editor/core/map_editor_overlay.gd` · 148 ř.

Pomocné kreslení editoru ve 3D (čáry, kruhy štětců, obálky výběru, osy gizmo). Kreslí se znovu každý snímek: `clear` → volání kreslení → `commit`. Dvě vrstvy: s hloubkovým testem a vždy navrchu.

| Veřejná funkce | Popis |
|---|---|
| `clear() -> void` |  |
| `line(a: Vector3, b: Vector3, color: Color, on_top: bool = false) -> void` |  |
| `polyline(points: PackedVector3Array, color: Color, closed: bool = false, on_top: bool = false) -> void` | Lomená čára přes body. |
| `circle(center: Vector3, radius: float, color: Color, height_at: Callable = Callable(), segments: int = 48, on_top: bool = false) -> void` | Kruh ve vodorovné rovině; `height_at` (x, z) -> y = sledování terénu (volitelné). |
| `ring(center: Vector3, axis: Vector3, radius: float, color: Color, on_top: bool = true, segments: int = 64) -> void` | Kruh v rovině s normálou `axis` (rotační gizmo). |
| `box(xform: Transform3D, aabb: AABB, color: Color, on_top: bool = false) -> void` | Obálka `aabb` v transformaci `xform`. |
| `arrow(from: Vector3, to: Vector3, color: Color, head: float = 0.25) -> void` | Šipka (osa gizmo) s hrotem. |
| `triangle(a: Vector3, b: Vector3, c: Vector3, color: Color) -> void` | Vyplněný trojúhelník (průhledná plocha, s hloubkovým testem). |
| `commit() -> void` |  |

#### MapEditorTool ← `RefCounted`

`editor/core/map_editor_tool.gd` · 111 ř.

Základ nástroje editoru mapy. Nový nástroj = skript odvozený od této třídy + řádek v `data/definitions/map_editor/tools.json` (pořadí v liště). Nástroj dostane vstup jen nad 3D oknem (pokud ho nespotřebovala kamera), každý snímek může kreslit do `MapEditorOverlay` a v levém panelu má vlastní nastavení (`build_options`).

| Veřejná funkce | Popis |
|---|---|
| `setup(editor_context: MapEditorContext) -> void` |  |
| `activate() -> void` |  |
| `deactivate() -> void` |  |
| `input(_event: InputEvent) -> bool` | Vstup nad 3D oknem; true = spotřebováno. |
| `process(_delta: float) -> void` |  |
| `draw(_overlay: MapEditorOverlay) -> void` |  |
| `build_options(_parent: VBoxContainer) -> void` | Ovládací prvky nástroje do levého panelu (kontejner je před voláním prázdný). |
| `static add_heading(parent: Control, text: String) -> Label` | Popisek s nadpisem sekce (pomocník pro panely nástrojů). |
| `static add_hint(parent: Control, text: String) -> Label` |  |
| `static add_check(parent: Control, text: String, value: bool, on_change: Callable) -> CheckBox` |  |

#### MapEditorUndo ← `RefCounted`

`editor/core/map_editor_undo.gd` · 65 ř.

Historie kroků editoru mapy (zpět / znovu). Krok = název + dvě funkce (proveď / vrať).

**Signály:** `changed()`

| Veřejná funkce | Popis |
|---|---|
| `commit(title: String, do_step: Callable, undo_step: Callable) -> void` | Provede krok a zapíše ho do historie. |
| `can_undo() -> bool` |  |
| `can_redo() -> bool` |  |
| `undo() -> String` | Vrátí poslední krok; vrací jeho název (prázdný = nic). |
| `redo() -> String` |  |
| `undo_title() -> String` |  |
| `redo_title() -> String` |  |
| `clear() -> void` |  |

#### MapThumbnailRenderer ← `Node`

`editor/core/map_thumbnail_renderer.gd` · 129 ř.

Náhledy modelů pro prohlížeč editoru: upečený model se vyfotí v samostatném SubViewportu (vlastní 3D svět) a uloží do `user://map_editor/thumbs/`. Fronta se zpracovává postupně (nejvýš N za snímek), bez grafického výstupu (headless) se náhledy nevytvářejí.

**Signály:** `thumbnail_ready(asset_id: String, texture: Texture2D)`

| Veřejná funkce | Popis |
|---|---|
| `get_thumbnail(asset_id: String) -> Texture2D` | Náhled z cache (null = zatím není, zařadí se do fronty). |
| `invalidate(asset_id: String) -> void` | Zapomene náhled (model se změnil). |
| `prioritize(asset_ids: PackedStringArray) -> void` | Přednostně vyfotí tyto modely (viditelné v prohlížeči). |

### `editor/hub/`

#### NewProjectDialog ← `ConfirmationDialog`

`editor/hub/new_project_dialog.gd` · 154 ř.

Dialog nového projektu (ADR-118): název, složka, šablona a její volby (prázdný svět: velikost, výška, kopce; reálné území: typ a název území RÚIAN).

**Signály:** `created(project: GameProject)`

#### ProjectHub ← `Control`

`editor/hub/project_hub.gd` · 506 ř.

Hub projektů (ADR-118): první obrazovka enginu. Seznam datových projektů (vestavěné, ve výchozí složce, nedávno otevřené), založení nového projektu ze šablony, otevření existujícího a spuštění hry nebo nástrojů (editor mapy, Interiérové studio, generování území geo pipeline) v daném projektu. Přepnutí na jiný projekt, když už se data předchozího načetla, aplikaci restartuje (balíky nejde odpojit). Parametry: -- --project <složka> --open play|editor|map_editor|interior_studio|scripts (hub se přeskočí).

| Veřejná funkce | Popis |
|---|---|
| `refresh() -> void` | Znovu načte seznam projektů a vybere naposledy otevřený (nebo aktivní). |

### `editor/interior_studio/`

*Návrh pravidel procedurálních interiérů s živými náhledy a kontrolou průchodnosti. Uživatelská dokumentace:*

#### InteriorStudio ← `Control`

`editor/interior_studio/interior_studio.gd` · 530 ř.

Interiérové studio (ADR-117): návrh pravidel procedurálních interiérů přímo ve hře. Vlevo galerie vzorových budov (skutečné domy z dat regionu, každý typ jednou), uprostřed 2D půdorys a 3D řez vybraného podlaží s průchodností (dostane se hráč do všech místností?), vpravo pravidla (místnosti, nábytek, témata, příběhy, typologie, JSON). Každá úprava se hned použije a všechny vzorky se přegenerují. Uloží se jako přepisy do vrstvy úprav mapy (mod). Běží samostatně (hlavní menu, `-- --interior-studio`) i jako překryv editoru mapy.

**Signály:** `closed(changed: bool)` – Studio zavřeno; `changed` = pravidla se během práce změnila (svět je má přegenerovat).

| Veřejná funkce | Popis |
|---|---|
| `setup(as_embedded: bool, focus_point: Vector2, pinned: BuildingData) -> void` | Nastavení před vložením do stromu (editor mapy). `pinned` = budova z mapy, bude v náhledech první. Bez volání = samostatné studio (hlavní menu) s výchozím bodem zájmu. |
| `pin_building(data: BuildingData) -> void` | Připne budovu z mapy (editor) jako první vzorek a vybere ji. |
| `close_studio() -> void` |  |

### `editor/interior_studio/core/`

#### InteriorStudioRules ← `RefCounted`

`editor/interior_studio/core/studio_rules.gd` · 197 ř.

Pracovní kopie pravidel interiérů v Interiérovém studiu (ADR-117). Úpravy se ukládají jako přepisy do aktivní vrstvy úprav mapy (`data/edits/<vrstva>/interior.json`) – základní katalogy (`furniture_catalog.json`, typologie) zůstávají netknuté a vrstvu lze vyexportovat jako mod. Každá změna se hned použije (`FurnitureLibrary`, `Typology`), takže náhledy i svět v editoru generují už podle nových pravidel.

**Signály:** `changed(section: String, key: String)` – Pravidla se změnila (oddíl, klíč; "" = vše, např. zpět / znovu).

| Veřejná funkce | Popis |
|---|---|
| `load_from_layers() -> void` | Načte přepisy z aktivní (zapisovatelné) vrstvy; bez ní vytvoří vrstvu „interiery“ až při uložení. |
| `effective() -> Dictionary` | Přepisy všech vrstev s pracovní kopií aktivní vrstvy navrch (+ dočasné presety náhledu). |
| `apply() -> void` | Použije pravidla na knihovnu nábytku a typologie (hlavní vlákno). |
| `set_entry(section: String, key: String, value: Variant) -> void` | Nastaví položku oddílu (null = odebrat i ze základního katalogu). |
| `reset_entry(section: String, key: String) -> void` | Vrátí položku na stav základního katalogu (zahodí přepis). |
| `is_overridden(section: String, key: String) -> bool` |  |
| `override_count() -> int` | Počet přepsaných položek (pro stavový řádek). |
| `can_undo() -> bool` |  |
| `can_redo() -> bool` |  |
| `undo() -> void` |  |
| `redo() -> void` |  |
| `save() -> Error` | Uloží přepisy do aktivní vrstvy (bez zapisovatelné vrstvy založí „interiery“). |
| `layer_title() -> String` |  |

#### InteriorStudioSamples ← `RefCounted`

`editor/interior_studio/core/studio_samples.gd` · 105 ř.

Vzorové budovy Interiérového studia (ADR-117): výběr různorodých domů z dat regionů (nejbližší chunky k bodu zájmu, každý typ domu jednou) a jejich vygenerování mimo svět. Vše statické a bez stavu – volá se z vláken studia.

| Veřejná funkce | Popis |
|---|---|
| `static prepare() -> void` | Připraví katalogy potřebné ke generování (jen hlavní vlákno, opakované volání nic nedělá). |
| `static collect(focus: Vector2, count: int, skip: int = 0) -> Array[BuildingData]` | Vybere až `count` různorodých budov blízko `focus` (lokální XZ). `skip` přeskočí prvních N typů (tlačítko „Další budovy“). Vlákno OK. |
| `static generate(data: BuildingData, archetype: BuildingArchetype, variant_seed: int) -> BuildingGeometry` | Vygeneruje budovu (geometrie + plán interiéru + nábytek) s variantou semínka. Vlákno OK; archetyp se načte předem na hlavním vlákně (`Building.get_archetype`). |
| `static describe(data: BuildingData, geometry: BuildingGeometry) -> String` | Krátký popis budovy pro seznam. |

#### InteriorStudioSession ← `Node`

`editor/interior_studio/core/studio_session.gd` · 168 ř.

Vzorové budovy studia a jejich generování ve vláknech (ADR-117): budova → geometrie s plánem a nábytkem, meshe, upečený nábytek a analýza průchodnosti. Po změně pravidel se vše přegeneruje (nejvýš `PARALLEL` úloh najednou, výsledky starších běhů se zahodí).

**Signály:** `sample_updated(index: int)`; `samples_changed()`; `batch_finished(millis: int)` – Všechny vzorky jsou vygenerované (čas posledního běhu v ms).

| Veřejná funkce | Popis |
|---|---|
| `set_samples(list: Array[BuildingData]) -> void` |  |
| `add_pinned(data: BuildingData) -> int` | Přidá budovu (z mapy) na začátek seznamu a připne ji (zůstane i po „Další budovy“). |
| `remove_sample(index: int) -> void` |  |
| `regenerate_all() -> void` |  |
| `regenerate(index: int) -> void` |  |
| `is_busy() -> bool` |  |

### `editor/interior_studio/ui/`

#### InteriorGallery ← `ScrollContainer`

`editor/interior_studio/ui/gallery.gd` · 122 ř.

Galerie vzorových budov (ADR-117): karta = popis, malý půdorys přízemí se stavem průchodnosti a souhrn (✓ vše dosažitelné / ⚠ počet problémů). Klik vybere budovu pro velký 2D a 3D náhled.

**Signály:** `sample_selected(index: int)`; `sample_removed(index: int)`

| Veřejná funkce | Popis |
|---|---|
| `rebuild() -> void` |  |
| `update_card(index: int) -> void` |  |
| `set_selected(index: int) -> void` | Jen zvýrazní kartu (bez signálu). |
| `select(index: int) -> void` |  |

#### InteriorItemPicker ← `PopupPanel`

`editor/interior_studio/ui/item_picker.gd` · 53 ř.

Výběr kusu nábytku s hledáním (ADR-117): vyskakovací okno s polem filtru a seznamem ID katalogu.

**Signály:** `picked(item_id: String)`

| Veřejná funkce | Popis |
|---|---|
| `open_at(anchor: Control) -> void` | Otevře výběr u ovládacího prvku `anchor`. |

#### InteriorPlanView ← `Control`

`editor/interior_studio/ui/plan_view.gd` · 379 ř.

2D půdorys podlaží vzorové budovy (ADR-117): místnosti podle typu, příčky s dveřmi, schodiště, půdorysy nábytku (kontejnery zvlášť), vrstva průchodnosti (zelená = hráč dojde, červená = nedojde, žlutá = těsno) a cesta od vchodu do vybrané místnosti. Kolečko = přiblížení, prostřední / pravé tlačítko = posun, klik = výběr místnosti / kusu nábytku. V režimu náhledu (galerie) je jednodušší a neinteraktivní.

**Signály:** `room_clicked(room_id: String)`; `item_clicked(item_id: String, room_id: String)`

| Veřejná funkce | Popis |
|---|---|
| `set_sample(value: InteriorStudioSession.Sample, keep_view: bool = false) -> void` |  |
| `reset_view() -> void` |  |

#### InteriorPreview3D ← `SubViewportContainer`

`editor/interior_studio/ui/preview_3d.gd` · 500 ř.

3D náhled vzorové budovy (ADR-117) ve vlastním světě: řez podlažím (domeček pro panenky – vše nad stropem vybraného podlaží se odřízne), nábytek, vrstva průchodnosti na podlaze, cesta od vchodu do vybrané místnosti a popisky místností. Ovládání: pravé / prostřední tlačítko = otáčení, Shift = posun, kolečko = přiblížení; režim „Projít“ = pohled hráče (WASD, myš), bez kolizí.

**Signály:** `room_clicked(room_id: String)`

| Veřejná funkce | Popis |
|---|---|
| `set_sample(value: InteriorStudioSession.Sample, keep_view: bool = false) -> void` |  |
| `rebuild() -> void` | Postaví scénu znovu (změna vzorku, podlaží, řezu nebo vrstev). |
| `set_level(index: int) -> void` | Přepne podlaží (kamera se posune na jeho výšku). |
| `set_walk_mode(enabled: bool) -> void` | Pohled hráče: kamera ve výšce očí u venkovních dveří (nebo uprostřed podlaží). |
| `snapshot() -> Image` | Snímek pohledu (testy, dokumentace). |

#### InteriorRuleListEditor ← `VBoxContainer`

`editor/interior_studio/ui/rule_list_editor.gd` · 287 ř.

Editor seznamu pravidel vybavení (ADR-048, ADR-117): řádek = [kus, počet, šance, {skupina, umístění, needs, theme, story}]. Pořadí je důležité (planner pokládá shora dolů, velké kusy napřed). Vedle řádku je, kolikrát kus v náhledových budovách skutečně stojí – rychlá zpětná vazba, jestli se pravidlo uplatní.

**Signály:** `rules_changed(rules: Array)`

| Veřejná funkce | Popis |
|---|---|
| `set_rules(rules: Array, usage: Dictionary = {}) -> void` | Nastaví pravidla (kopie) a četnosti kusů v náhledech (id → počet). |
| `set_usage(usage: Dictionary) -> void` |  |
| `static layout_ids(type: String) -> Array[String]` | Kusy, které v daném typu místnosti pokládá pevné rozvržení planneru (ADR-070, 081, 082) – pravidlo je jen záloha, když se rozvržení nevejde; šance a počet se u nich uplatní jen částečně. |

#### InteriorRulesPanel ← `TabContainer`

`editor/interior_studio/ui/rules_panel.gd` · 1010 ř.

Panel pravidel Interiérového studia (ADR-117): místnosti (graf pravidel vybavení), nábytek (parametry kusů, nové varianty a kusy z modelů), témata a příběhy bytů, typologie domů (dispozice) a surový JSON přepisů. Každá úprava jde přes `InteriorStudioRules` (zpět / znovu, okamžité použití, uložení do vrstvy).

**Signály:** `item_focused(item_id: String)` – Požadavek na zvýraznění kusu v náhledech.

| Veřejná funkce | Popis |
|---|---|
| `setup(studio_rules: InteriorStudioRules, studio_session: InteriorStudioSession, item_picker: InteriorItemPicker) -> void` |  |
| `refresh_all() -> void` | Obnoví všechny záložky z pravidel (po zpět / znovu nebo načtení). |
| `refresh_usage() -> void` | Obnoví jen četnosti z náhledů (po přegenerování). |
| `focus_room_type(room_type: String) -> void` | Vybere typ místnosti (klik do náhledu). |
| `focus_item(item_id: String) -> void` | Vybere kus (klik do náhledu). |

### `editor/prefabs/`

*Pracovní plocha Prefaby (ADR-119, `docs/SCRIPTING.md#prefaby`): seznam prefabů projektu, otáčivý 3D náhled*

#### PrefabWorkspace ← `HSplitContainer`

`editor/prefabs/prefab_workspace.gd` · 394 ř.

Pracovní plocha Prefaby (ADR-119): skládání entit projektu – model, měřítko, kolize, světlo, interakce, skript Studio C a vlastnosti. Prefab se pokládá v editoru mapy (kategorie „Prefaby“) nebo skriptem spawn_prefab(); ve hře ho staví `PrefabInstance`. Náhled vpravo se otáčí.

| Veřejná funkce | Popis |
|---|---|
| `activate() -> void` | Volá editor projektu při přepnutí na záložku (obnoví seznam a náhled). |
| `refresh_list() -> void` | Znovu načte seznam prefabů projektu. |
| `open(prefab_id: String) -> void` | Otevře prefab ve formuláři. |
| `save_current() -> void` | Uloží otevřený prefab. |
| `save_all() -> void` | Uloží všechny neuložené změny plochy. |
| `has_unsaved() -> bool` | Jsou v ploše neuložené změny? |

### `editor/project_editor/`

*Editor projektu – rozložení jako v Godotu (ADR-119, ADR-123).*

#### project_asset_import.gd ← `RefCounted`

`editor/project_editor/project_asset_import.gd` · 97 ř.

Kopírování externích assetů se zachováním relativních cest uvnitř složky.

| Veřejná funkce | Popis |
|---|---|
| `static copy_paths(paths: PackedStringArray, project_root: String) -> Result` | Přenese soubory do datového projektu APGE. Každá vstupní složka zůstane pohromadě. |

#### ProjectEditor ← `Node`

`editor/project_editor/project_editor.gd` · 853 ř.

Editor projektu (ADR-119, ADR-120, ADR-123) s rozložením jako Godot: - nahoře menu Scéna / Projekt / Ladění / Nápověda, hlavní obrazovky 3D · Skript · Vizuální skript a ▶ Spustit, - pod nimi záložky otevřených scén, - vlevo doky Scéna (strom uzlů) a Soubory (scény, resources, skripty, prefaby), - uprostřed hlavní obrazovka: 3D náhled scény; když scéna obsahuje uzel Svět, 3D pohled je editor mapy s jeho nástroji (terén, budovy, silnice, voda, objekty…) a uzly scény se zobrazí ve světě; interiérové studio se otevře z budovy (F7 nad budovou v mapě), - vpravo doky Inspektor a Uzel (signály, skupiny), dole panel Výstup (F8), - Projekt → Nastavení projektu: Obecné, Mapa vstupů, Autoloady. Otevírá ho hub projektů. Pracuje s dokumenty JSON (netypované slovníky) – typy hlídá kód při čtení hodnot.

| Veřejná funkce | Popis |
|---|---|
| `switch_screen(key: String) -> void` | Přepne hlavní obrazovku (2d, 3d, script, visual). 2D a 3D sdílí panel scény, liší se pohledem (ADR-124). |
| `open_script(relative: String) -> void` | Otevře skript v obrazovce Skript (.c, .h, .gd) nebo Vizuální skript (.vsc). |
| `save_all() -> void` | Uloží všechno (scény, resources, skripty, grafy, prefaby, vrstvy mapy). |
| `play() -> void` | Uloží vše a spustí projekt nebo nabídne volbu jeho hlavní scény. |

#### ProjectSettingsDialog ← `AcceptDialog`

`editor/project_editor/project_settings_dialog.gd` · 233 ř.

Dialog Projekt → Nastavení projektu (ADR-122, ADR-123) jako v Godotu: záložky Obecné (manifest, přehled), Mapa vstupů (akce a jejich klávesy / tlačítka – InputMap pro C, vizuální skripty i GDScript) a Autoloady (globální skripty a scény v pořadí načtení). Ukládá do project.json (`ProjectConfig`). Manifest je JSON (netypované slovníky) – typy hlídá kód při čtení hodnot.

#### ProjectSettingsWorkspace ← `ScrollContainer`

`editor/project_editor/project_settings_workspace.gd` · 76 ř.

Pracovní plocha Projekt (ADR-119): manifest projektu (název, popis, místo startu), přehled obsahu (regiony, vrstvy úprav, skripty, prefaby) a rychlé akce.

| Veřejná funkce | Popis |
|---|---|
| `activate() -> void` | Volá editor projektu při přepnutí na záložku (obnoví přehled). |

### `editor/scenes/`

*Scény editoru projektu (ADR-120, `docs/SCENES.md`); v režimu `docked` poskytuje panely skořápce (ADR-123).*

#### NodeDock ← `VBoxContainer`

`editor/scenes/node_dock.gd` · 326 ř.

Dok Uzel (ADR-122, ADR-123) jako v Godotu: signály vybraného uzlu scény s připojeními (připojit k funkci skriptu jiného uzlu, odpojit) a skupiny uzlu. Mění slovník uzlu v dokumentu scény ("connections", "groups") a hlásí změnu signálem `changed`; ukládání a historii řeší `SceneWorkspace`. Pracuje s dokumenty JSON (netypované slovníky) – typy hlídá kód při čtení hodnot.

**Signály:** `changed(key: String)` – Uzel se změnil (klíč pro historii: "connections" / "groups").

| Veřejná funkce | Popis |
|---|---|
| `clear_view() -> void` |  |
| `detach_tabs() -> TabContainer` | Panel signálů a skupin lze vložit přímo vedle inspektoru. |
| `show_node(node: Dictionary, own_path: String, node_paths: PackedStringArray, def_at: Callable) -> void` | Zobrazí signály a skupiny uzlu. `def_at` = func(cesta) -> uzel dokumentu (cíle signálů). |

#### SceneInspector ← `VBoxContainer`

`editor/scenes/scene_inspector.gd` · 1013 ř.

Inspektor editoru scén (ADR-120): vlastnosti vybraného uzlu (jméno, transformace, vlastnosti typu podle `SceneNodeTypes`, skript a jeho exportované proměnné) nebo hodnoty resource podle jeho typu (`resource struct`). Mění přímo předaný slovník dokumentu a hlásí změnu signálem; ukládání a historii řeší `SceneWorkspace`. Pracuje s dokumenty JSON (netypované slovníky) – typy hlídá kód při čtení hodnot.

**Signály:** `node_changed(rebuild: bool, key: String)` – Uzel se změnil; `rebuild` = přestavět náhled, `key` = klíč pro slučování kroků zpět.; `transform_axis_changed(key: String, axis: int, value: float)` – Změna jedné osy u všech vybraných uzlů.; `resource_changed()` – Resource se změnil (neuložený).; `open_script(relative: String)` – Otevřít skript v záložce skriptů.; `new_script(language: String)` – Vytvořit nový skript uzlu a připojit ho (`language` "c" nebo "gd").; `open_resource(path: String)` – Otevřít resource v inspektoru.; `open_native_resource(path: String)` – Otevřít nativní soubor v inspektoru.; `new_native_resource(hint: String, created: Callable)` – Vytvořit soubor nativního typu a použít jeho projektovou cestu.

| Veřejná funkce | Popis |
|---|---|
| `clear_view(message: String = "") -> void` |  |
| `show_selection(nodes: Array[Dictionary]) -> void` | Zobrazí společné transformace. Prázdné pole značí rozdílné hodnoty. |
| `show_node(node: Dictionary, is_root: bool, own_path: String, node_paths: PackedStringArray) -> void` | Zobrazí uzel. `node_paths` = cesty všech uzlů scény (pro export Node), `own_path` = cesta uzlu. |
| `show_resource(path: String, type_name: String, values: Dictionary) -> void` | Zobrazí resource: pole podle struktury typu (vnořené struktury jako skupiny, pole jako seznam). |
| `show_native_resource(path: String, resource: Resource) -> void` | Zobrazí nativní Resource a zachová jeho neznámé vlastnosti i podzdroje. |
| `static relative_path(from: String, to: String) -> String` | Relativní cesta mezi uzly scény ("Koren/A/B" → "Koren/C" = "../../C"; stejný uzel = "."). |

#### SceneTreeTools ← `RefCounted`

`editor/scenes/scene_tree_tools.gd` · 528 ř.

Nástroje stromu scény jako v Godotu (ADR-126, základ): dialog „Vytvořit nový uzel“ s hledáním (Ctrl+A), kontextové menu stromu (pravé tlačítko), přejmenování (F2), změna typu, kopírovat / vyjmout / vložit (Ctrl+C/X/V), uložit větev jako scénu, udělat kořenem, přepínač viditelnosti (oko) a filtr uzlů. Pracuje nad `SceneWorkspace` – všechny změny jdou přes jeho historii (_push_undo / _mark_dirty / _rebuild), takže fungují zpět/znovu. Rozšíření (další nástroje Godotu) viz docs/HANDOFF.md. Dokument scény jsou netypované slovníky (JSON).

| Veřejná funkce | Popis |
|---|---|
| `build_filter() -> LineEdit` | Pole filtru nad stromem (jako „Filtrovat uzly“ v Godotu). |
| `attach(tree: Tree) -> void` | Napojí strom: pravé tlačítko = kontextové menu, tlačítko oka = viditelnost. |
| `passes(def: Dictionary) -> bool` | Projde filtrem? (uzel nebo některý potomek obsahuje text) |
| `static decorate(item: TreeItem, def: Dictionary) -> void` | Tlačítko oka na položce stromu. |
| `open_create_dialog(change_type: bool = false) -> void` | Dialog s hledáním a stromem typů podle prostoru a kategorie; `change_type` = změnit typ vybraného uzlu. |
| `change_type_of(def: Dictionary, type_name: String) -> void` | Změní typ uzlu; zachová jméno, transformaci, děti, skript a vlastnosti, které nový typ zná. |
| `rename_dialog() -> void` |  |
| `static collect_paths(def: Dictionary, parent_path: String, out: Array) -> void` | Uzly dokumentu s jejich absolutními cestami: [[def, "Koren/A/B"], …] (pořadí stromu). |
| `static resolve_path(from_abs: String, relative: String) -> String` | Absolutní cesta z relativní ("..", ".", "A/B") od uzlu `from_abs`; "" = mimo strom. |
| `static fix_paths(root: Dictionary, before: Array) -> void` | Po přejmenování / přesunu uzlů přepočítá relativní cesty v propojeních signálů a v exportech typu Node (`before` = collect_paths před změnou). Hodnota exportu se mění, jen když vedla na existující uzel. |
| `copy_selected(cut: bool) -> void` |  |
| `paste() -> void` | Vloží schránku pod vybraný uzel (jména se zunikátní). |
| `save_branch_dialog() -> void` | Uloží vybranou větev jako novou scénu a nahradí ji instancí (jako „Save Branch as Scene“ v Godotu). |
| `make_root() -> void` | Vybraný uzel se stane kořenem; dosavadní kořen se stane jeho dítětem (jako „Make Scene Root“). |
| `toggle_visible(def: Dictionary) -> void` |  |

#### SceneViewport ← `SubViewportContainer`

`editor/scenes/scene_viewport.gd` · 720 ř.

3D náhled editoru scén (ADR-120): vlastní svět (světlo, mřížka), kamera na orbitu, výběr uzlu kliknutím a posun vybraného uzlu tažením. Ovládání: pravé tlačítko = otáčení kolem cíle, prostřední = posun pohledu, kolečko = přiblížení, levé = výběr / tažení vybraného uzlu po vodorovné rovině (Shift = nahoru/dolů), F = zaměřit výběr. Obsah staví `SceneWorkspace` přes `show_built`. Pracuje s dokumenty JSON (netypované slovníky) – typy hlídá kód při čtení hodnot.

**Signály:** `picked(entry_index: int, extend: bool, toggle: bool)` – Klik na uzel (index záznamu stavby, -1 = prázdno).; `region_picked(entries: PackedInt32Array, extend: bool, toggle: bool)` – Výběr obdélníkem ve volném prostoru pohledu.; `moved(entry_index: int, world_position: Vector3)` – Tažení skončilo: nová poloha holderu ve světě náhledu.; `group_moved(positions: Dictionary[int, Vector3])` – Nové světové polohy společně přesunutých uzlů.; `group_transformed(transforms: Dictionary[int, Transform3D])` – Nové světové transformace po otočení nebo změně měřítka kolem společného středu.; `transform_tool_changed(mode: int)` – Změna nástroje po zkratce W / E / R.

| Veřejná funkce | Popis |
|---|---|
| `show_built(built: SceneBuilder.Built) -> void` | Zobrazí postavenou scénu (nahradí předchozí obsah). |
| `show_node(node: Node3D) -> void` | Zobrazí libovolný uzel (náhled materiálu); null = prázdno. |
| `set_selected(entry_index: int, selection: PackedInt32Array = PackedInt32Array()) -> void` | Vybraný záznam (obrys). |
| `focus_selected() -> void` | Zaměří kameru na vybraný uzel (nebo celou scénu). |
| `toggle_projection() -> void` | Přepne projekci při zachování cíle a přibližného měřítka. |
| `set_grid_visible(enabled: bool) -> void` | Zapne nebo vypne referenční mřížku 3D pohledu. |
| `set_gizmo_visible(enabled: bool) -> void` | Zapne nebo vypne kreslení i chytání úchytů gizma. |
| `set_transform_tool(mode: int) -> void` | Přepne nástroj vybraných uzlů. |
| `set_axis_view(axis: int, opposite: bool = false) -> void` | Nastaví kolmý pohled z hlavní osy. Opačnou stranu volí Alt. |
| `handle_view_key(key: InputEventKey) -> bool` | Obslouží navigační zkratky pohledu. |
| `static scale_drag_factor(delta: Vector2, snap: float) -> float` | Poměr jednotného měřítka při tažení od středu výběru. |

#### SceneViewport2D ← `Control`

`editor/scenes/scene_viewport_2d.gd` · 603 ř.

2D pohled editoru scén (ADR-124) – jako obrazovka 2D v Godotu: mřížka, rámeček obrazovky (návrhová velikost 1920×1080, k ní se vztahují kotvy UI), posun prostředním / pravým tlačítkem, kolečko = zoom ke kurzoru, levé = výběr a tažení uzlu (Shift = jen vodorovně/svisle podle většího pohybu), přichytávání na mřížku. Záznamy postavené scény jsou netypované slovníky.

**Signály:** `picked(entry_index: int, extend: bool, toggle: bool)` – Klik na uzel (index záznamu [SceneBuilder.Built], -1 = nic).; `region_picked(entries: PackedInt32Array, extend: bool, toggle: bool)` – Výběr obdélníkem ve volném prostoru pohledu.; `moved(entry_index: int, delta: Vector2)` – Tažení skončilo: uzel se posunul o `delta` (px v souřadnicích rodiče).; `group_moved(deltas: Dictionary[int, Vector2])` – Posuny vybraných uzlů v souřadnicích jejich rodičů.; `group_rotated(deltas: Dictionary[int, Vector2], rotations: Dictionary[int, float])` – Posuny v souřadnicích rodičů a výsledná natočení ve stupních.; `group_scaled(deltas: Dictionary[int, Vector2], scales: Dictionary[int, Vector2])` – Posuny v souřadnicích rodičů a výsledná měřítka.; `transform_tool_changed(mode: int)` – Změna nástroje zkratkou W / E / R.; `tiles_painted(entry_index: int)` – Tah štětce dlaždic skončil (dlaždice jsou ve vrstvě – editor je zapíše do dokumentu).

| Veřejná funkce | Popis |
|---|---|
| `show_built(built: SceneBuilder.Built) -> void` | Zobrazí postavenou scénu (null = prázdno). UI kořen jde do rámečku obrazovky, 2D kořen do světa 2D. |
| `show_world_plan(on: bool) -> void` | Plán světa pod scénou (scéna s uzlem Svět, ADR-124). |
| `set_selected(entry_index: int, selection: PackedInt32Array = PackedInt32Array()) -> void` |  |
| `focus_selected() -> void` | Posune pohled na vybraný uzel (kořen / nic = celá scéna a rámeček obrazovky). |
| `set_transform_tool(mode: int) -> void` | Přepne nástroj vybraných uzlů. |

#### SceneWorkspace ← `HSplitContainer`

`editor/scenes/scene_workspace.gd` · 2103 ř.

Pracovní plocha Scény (ADR-120): skládání scén jako v Godotu – soubory scén a resources projektu, strom uzlů (přidat, instance jiné scény, duplikovat, přesunout tažením, smazat), 3D náhled s výběrem a posunem myší (`SceneViewport`) a inspektor (`SceneInspector`) s vlastnostmi uzlu, skriptem a jeho exportovanými proměnnými. Resources (`.sres`) se upravují ve stejném inspektoru podle svého typu (`resource struct` v C). Klávesy: Ctrl+S uložit, Ctrl+Z / Ctrl+Y zpět / znovu, Ctrl+D duplikovat, Delete smazat, R / Shift+R otočit o 15°, F zaměřit výběr. Pracuje s dokumenty JSON (netypované slovníky) – typy hlídá kód při čtení hodnot.

**Signály:** `open_script(relative: String)` – Otevřít skript v editoru skriptů (C nebo vizuální).; `open_prefab(prefab_id: String)` – Otevřít prefab (dok Soubory).; `world_changed(has_world: bool)` – Scéna obsahuje / přestala obsahovat uzel Svět (mapa projektu) – editor zobrazí nástroje mapy.; `scene_opened(path: String)` – Otevřela se jiná scéna (záložky scén).; `scene_moved(from: String, to: String)` – Přesunutí souboru scény, aby editor přejmenoval otevřenou záložku.; `scene_deleted(path: String)` – Odebraný soubor scény, aby editor zavřel odpovídající záložku.; `rebuilt()` – Scéna se přestavěla (náhled ve světě mapy se má obnovit).; `view_changed(view: String)` – Přepnul se pohled scény ("2d" / "3d", ADR-124) – editor projektu podle něj zvýrazní obrazovku.

| Veřejná funkce | Popis |
|---|---|
| `activate() -> void` | Volá editor projektu při přepnutí na záložku. |
| `refresh_files() -> void` | Znovu načte dok Soubory – strom složky projektu jako FileSystem v Godotu (ADR-128): res:// = kořen projektu, složky první (modře), soubory s ikonou podle přípony; dvojklik otevře scénu, resource, skript nebo prefab. |
| `open_scene(path: String) -> void` | Otevře scénu. |
| `close_scene() -> void` | Zavře pracovní scénu a vrátí dok k volbě kořenového uzlu. |
| `set_view(new_view: String) -> void` | Přepne pohled 2D / 3D (jako obrazovky 2D a 3D v Godotu). |
| `focus_view() -> void` | Po zobrazení panelu zaměří scénu podle skutečné velikosti pohledu. |
| `scene_space() -> String` | Prostor otevřené scény ("3d", "2d", "ui"; "" = žádná). |
| `open_resource(path: String) -> void` | Otevře resource v inspektoru (náhled materiálu ve 3D). |
| `open_native_resource(path: String) -> void` | Otevře nativní .tres/.res jako samostatnou pracovní kopii v inspektoru. |
| `save_current() -> void` | Uloží otevřenou scénu nebo resource. |
| `save_all() -> void` | Uloží vše neuložené. |
| `has_unsaved() -> bool` | Jsou v ploše neuložené změny? |
| `new_scene(scene_name: String, root_type: String = "Node3D") -> void` | Vytvoří (pokud neexistuje) a otevře scénu s kořenem daného typu (ADR-124). |
| `create_native_resource(cls: StringName, filename: String, open_inspector: bool = true) -> Error` | Vytvoří nový zdroj ve složce resources a otevře ho v inspektoru. |
| `save_native_resource_as_dialog() -> void` | Nabídne uložení otevřené pracovní kopie do jiného nativního souboru. |
| `save_native_resource_as(filename: String) -> Error` | Uloží pracovní kopii nativního zdroje pod novým názvem. |
| `add_node(type_name: String) -> void` | Přidá uzel daného typu pod vybraný uzel. |
| `selected_branches() -> Array[Dictionary]` | Vrátí nejvyšší vybrané větve v pořadí stromu. Kořen se jako větev nepřesouvá. |
| `duplicate_selected() -> void` | Zduplikuje vybrané větve vedle originálů. |
| `delete_selected() -> void` | Smaže vybrané větve. Kořen scény zůstane. |
| `has_world() -> bool` | Obsahuje otevřená scéna uzel Svět (mapa projektu)? |
| `current_scene() -> String` | Otevřená scéna (cesta relativní ke scenes/), "" = žádná. |
| `build_for_world() -> Node3D` | Náhled scény bez uzlů Svět pro vložení do světa mapy (ADR-123); null = žádná scéna. |
| `selected_node() -> Dictionary` | Vybraný uzel dokumentu ({} = nic). |
| `select_path(path: String) -> void` | Vybere uzel podle cesty (strom scény, editor mapy). |
| `undo() -> void` | Krok zpět. |
| `redo() -> void` | Krok znovu. |

### `editor/scripting/`

*Pracovní plochy editoru projektu pro skripty (ADR-119, `docs/SCRIPTING.md`).*

#### ScriptWorkspace ← `HSplitContainer`

`editor/scripting/script_workspace.gd` · 796 ř.

Pracovní plocha Skripty (ADR-119, ADR-121): editor skriptů projektu ve Studio C (.c, .h) a GDScriptu (.gd) – soubory, editor kódu se zvýrazněním, doplňováním API a průběžnou kontrolou chyb (i u GDScriptu s řádky), nápověda studio.h a zkušební spuštění (on_start mimo hru). Ve vývojové verzi (ne v exportu) i úpravy kódu samotného enginu (res://).

**Signály:** `open_visual(relative: String)` – Požadavek otevřít vizuální skript ve vedlejší pracovní ploše.

| Veřejná funkce | Popis |
|---|---|
| `refresh_files() -> void` | Znovu načte seznam souborů skriptů projektu. |
| `open(relative: String) -> void` | Otevře soubor skriptu v editoru. |
| `static engine_editable() -> bool` | Jde upravovat kód enginu? Jen ve vývojové verzi (běh ze zdrojových souborů, ne exportovaná hra). |
| `save_current() -> void` | Uloží právě otevřený skript. |
| `save_all() -> void` | Uloží všechny neuložené skripty. |
| `has_unsaved() -> bool` | Jsou v plochách neuložené změny? |

#### StudioCHighlighter ← `RefCounted`

`editor/scripting/studio_c_highlighter.gd` · 78 ř.

Zvýraznění syntaxe Studio C pro CodeEdit (ADR-119): klíčová slova, typy, funkce a události API, čísla, řetězce, komentáře a direktivy preprocesoru.

| Veřejná funkce | Popis |
|---|---|
| `static build() -> CodeHighlighter` | Vytvoří zvýraznění syntaxe s klíčovými slovy jazyka a jmény z API. |
| `static build_gd() -> CodeHighlighter` | Zvýraznění GDScriptu (ADR-121): klíčová slova, anotace, vestavěné typy, třídy Godotu, Studio API a události. |

#### VisualWorkspace ← `HSplitContainer`

`editor/scripting/visual_workspace.gd` · 706 ř.

Pracovní plocha Vizuální skripty (ADR-119): graf uzlů (události, volání API, tok, proměnné, operátory, vlastní C) nad stejným API jako Studio C. Graf se ukládá do <projekt>/scripts/*.vsc a průběžně překládá do C (náhled vpravo); chyby překladu se ukážou u uzlů. Pravé tlačítko / mezerník = přidat uzel, Del = smazat výběr. Pracuje s dokumenty JSON (netypované slovníky) – typy hlídá kód při čtení hodnot.

| Veřejná funkce | Popis |
|---|---|
| `refresh_files() -> void` | Znovu načte seznam vizuálních skriptů projektu. |
| `open(relative: String) -> void` | Otevře graf ze souboru .vsc. |
| `save_current() -> void` | Uloží otevřený graf. |
| `save_all() -> void` | Uloží všechny neuložené změny plochy. |
| `has_unsaved() -> bool` | Jsou v ploše neuložené změny? |

### `editor/tools/`

#### building_tool.gd ← `MapEditorTool`

`editor/tools/building_tool.gd` · 246 ř.

Posun a otočení procedurálních budov: klik = výběr budovy, tažení = posun (náhled obrysu), R / Shift+R = otočit o krok úhlu. Ukládá se jen posun a natočení podle ID z RÚIAN (buildings.json vrstvy), generátor pak budovu postaví na novém místě celou (interiér, střecha, vzdálená hmota, mapa, loot). Výška se dorovná podle terénu.

| Veřejná funkce | Popis |
|---|---|
| `build_options(parent: VBoxContainer) -> void` |  |
| `input(event: InputEvent) -> bool` |  |
| `process(_delta_time: float) -> void` |  |
| `draw(overlay: MapEditorOverlay) -> void` |  |

#### erase_tool.gd ← `MapEditorTool`

`editor/tools/erase_tool.gd` · 217 ř.

Odebrání procedurálních věcí (stromy, lampy, auta, lavičky, ploty… i celé budovy) bez zásahu do geodat: zapíše se „odebrání“ do vrstvy a generátory dané objekty přeskočí. Režim Obnovit odebrání zase ruší. Ctrl+kolečko = velikost štětce.

| Veřejná funkce | Popis |
|---|---|
| `activate() -> void` |  |
| `deactivate() -> void` |  |
| `build_options(parent: VBoxContainer) -> void` |  |
| `input(event: InputEvent) -> bool` |  |
| `process(_delta: float) -> void` |  |
| `draw(overlay: MapEditorOverlay) -> void` |  |

#### fence_tool.gd ← `MapEditorTool`

`editor/tools/fence_tool.gd` · 248 ř.

Ploty a ohraničení: klikáním se kreslí lomená čára (nebo uzavřený obrys oblasti) a podél ní se zvolený model (plot, zeď, zábradlí, živý plot, zátarasy…) opakuje po délce dílu, natočený podél úseku a usazený na terén. Volitelně sloupek v každém lomu. Enter / dvojklik = dokončit, Backspace = zpět bod, Esc = zrušit, C = uzavřít obrys. Výsledek jsou běžné objekty vrstvy se společnou skupinou (Výběr: Ctrl+klik vybere celý plot).

| Veřejná funkce | Popis |
|---|---|
| `deactivate() -> void` |  |
| `build_options(parent: VBoxContainer) -> void` |  |
| `input(event: InputEvent) -> bool` |  |
| `process(_delta: float) -> void` |  |
| `draw(overlay: MapEditorOverlay) -> void` |  |

#### loot_tool.gd ← `MapEditorTool`

`editor/tools/loot_tool.gd` · 253 ř.

Ruční loot budov: klik na budovu → v panelu se nastaví režim (procedurální, vyrabováno, jiná tabulka, násobek šancí) a vlastní předměty pro kontejnery daného typu. Ukládá se do loot.json vrstvy podle ID budovy z RÚIAN; hra to použije při prvním otevření kontejneru (LootGenerator.generate_edited).

| Veřejná funkce | Popis |
|---|---|
| `setup(editor_context: MapEditorContext) -> void` |  |
| `build_options(parent: VBoxContainer) -> void` |  |
| `input(event: InputEvent) -> bool` |  |
| `process(delta: float) -> void` |  |
| `draw(overlay: MapEditorOverlay) -> void` |  |

#### paint_objects_tool.gd ← `MapEditorTool`

`editor/tools/paint_objects_tool.gd` · 190 ř.

Štětec objektů: tažením levým tlačítkem rozsype zvolené modely v kruhu (hustota, rozestup, náhodné otočení a měřítko, dosednutí na povrch / objekty pod nimi). Ctrl + tažení = maže objekty vrstvy ve štětci. Ctrl+kolečko = velikost štětce. Jeden tah = jeden krok zpět.

| Veřejná funkce | Popis |
|---|---|
| `setup(editor_context: MapEditorContext) -> void` |  |
| `deactivate() -> void` |  |
| `build_options(parent: VBoxContainer) -> void` |  |
| `input(event: InputEvent) -> bool` |  |
| `process(delta: float) -> void` |  |
| `draw(overlay: MapEditorOverlay) -> void` |  |

#### paint_texture_tool.gd ← `MapEditorTool`

`editor/tools/paint_texture_tool.gd` · 276 ř.

Malování povrchu terénu: štětcem se mění třída mapy využití území (tráva, les, louka, pole, asfalt, štěrk, dlažba, bláto…) po 2 m. Terén ji ukáže hned, tráva a stromy parků se přepočítají po dokončení tahu. Ctrl + tažení = vrátit původní povrch, Shift + klik = kapátko (převezme povrch pod kurzorem), Ctrl+kolečko = velikost štětce. Jeden tah = jeden krok zpět.

| Veřejná funkce | Popis |
|---|---|
| `deactivate() -> void` |  |
| `build_options(parent: VBoxContainer) -> void` |  |
| `input(event: InputEvent) -> bool` |  |
| `process(delta: float) -> void` |  |
| `draw(overlay: MapEditorOverlay) -> void` |  |

#### place_tool.gd ← `MapEditorTool`

`editor/tools/place_tool.gd` · 127 ř.

Pokládání modelu zvoleného v prohlížeči: náhled sleduje kurzor a dosedá na povrch (se zapnutým přichytáváním i na objekty pod ním). Levé tlačítko = položit, R / Shift+R nebo Shift+kolečko = otočit, Ctrl+kolečko = měřítko. Při více zvolených modelech se další bere náhodně.

| Veřejná funkce | Popis |
|---|---|
| `activate() -> void` |  |
| `deactivate() -> void` |  |
| `build_options(parent: VBoxContainer) -> void` |  |
| `input(event: InputEvent) -> bool` |  |
| `process(_delta: float) -> void` |  |
| `draw(overlay: MapEditorOverlay) -> void` |  |

#### road_tool.gd ← `MapEditorTool`

`editor/tools/road_tool.gd` · 510 ř.

Silnice a mosty: nová silnice / cesta / most kreslením osy, posun celé silnice nebo mostu tažením, úprava průběhu (tažení bodů, Ctrl+klik = nový bod, Shift+klik = smazat bod) a odebrání. Linie z dat se při úpravě nahradí vlastní kopií (klíč do „removed“). Most = rovná mostovka mezi konci se zábradlím (RoadMeshBuilder). Enter / dvojklik = dokončit novou silnici.

| Veřejná funkce | Popis |
|---|---|
| `deactivate() -> void` |  |
| `build_options(parent: VBoxContainer) -> void` |  |
| `input(event: InputEvent) -> bool` |  |
| `process(_delta: float) -> void` |  |
| `draw(overlay: MapEditorOverlay) -> void` |  |

#### select_tool.gd ← `MapEditorTool`

`editor/tools/select_tool.gd` · 676 ř.

Výběr a transformace objektů z vrstev: klik = výběr (Shift = přidat/odebrat), tažení prázdnem = obdélník, tažení objektu = posun po povrchu (s přichytáváním na objekty pod ním). Gizmo: W posun po osách, E otáčení, R měřítko. Del smaže, Ctrl+D duplikuje, Ctrl+C / Ctrl+V kopíruje na místo kurzoru, F zaměří, End položí na zem.

| Veřejná funkce | Popis |
|---|---|
| `deactivate() -> void` |  |
| `build_options(parent: VBoxContainer) -> void` |  |
| `input(event: InputEvent) -> bool` |  |
| `draw(overlay: MapEditorOverlay) -> void` |  |

#### terrain_tool.gd ← `MapEditorTool`

`editor/tools/terrain_tool.gd` · 338 ř.

Úprava terénu štětcem: zvednout / snížit (Ctrl), vyrovnat na výšku, vyhladit, vrátit původní. Ukládá se jen rozdíl výšek po 1 m (terrain/<x>_<z>.bin vrstvy), geodata zůstávají. Terén i kolize se během tahu průběžně staví znovu, tráva a stromy se usadí po dokončení tahu. Shift+klik = převzít výšku pro vyrovnání, Ctrl+kolečko = velikost štětce. Jeden tah = jeden krok zpět.

| Veřejná funkce | Popis |
|---|---|
| `deactivate() -> void` |  |
| `build_options(parent: VBoxContainer) -> void` |  |
| `input(event: InputEvent) -> bool` |  |
| `process(delta: float) -> void` |  |
| `draw(overlay: MapEditorOverlay) -> void` |  |

#### water_tool.gd ← `MapEditorTool`

`editor/tools/water_tool.gd` · 400 ř.

Řeky a vodní plochy: nová plocha (obrys), nová řeka (osa + šířka), úprava obrysu existující plochy (tažení vrcholů, Ctrl+klik = nový vrchol, Shift+klik = smazat vrchol) a odebrání plochy. Volitelně se pod novou vodou vykope koryto (úprava terénu). Hladinu dopočítá vodní vrstva podle břehů jako u dat. Enter / dvojklik = dokončit.

| Veřejná funkce | Popis |
|---|---|
| `deactivate() -> void` |  |
| `build_options(parent: VBoxContainer) -> void` |  |
| `input(event: InputEvent) -> bool` |  |
| `process(_delta: float) -> void` |  |
| `draw(overlay: MapEditorOverlay) -> void` |  |

### `editor/ui/`

#### MapAssetBrowser ← `VBoxContainer`

`editor/ui/asset_browser.gd` · 152 ř.

Prohlížeč modelů: kategorie, hledání, mřížka náhledů. Klik = zvolit model (Ctrl/Shift = více modelů pro štětec), dvojklik = přepnout na pokládání, pravé tlačítko = nabídka (upravit model a kolize, zkopírovat cestu).

**Signály:** `edit_model_requested(asset_id: String)`; `import_requested()`

| Veřejná funkce | Popis |
|---|---|
| `setup(editor_context: MapEditorContext, renderer: MapThumbnailRenderer) -> void` |  |
| `rebuild_categories() -> void` |  |
| `refresh() -> void` |  |

#### editor_icons.gd ← `RefCounted`

`editor/ui/editor_icons.gd` · 67 ř.

Ikony tlačítek editoru ve stylu Godotu 4 (16 × 16, světlá kresba, ADR-139). Tlačítka zadaná znakem (⧉ ⎘ ▲ ▼ ✕ ⟳ …) dostanou místo znaku ikonu. SVG jsou v kódu a převádějí se za běhu – fungují i bez importu v Godotu.

| Veřejná funkce | Popis |
|---|---|
| `static texture(glyph: String, scale: float = 2.0) -> Texture2D` | Ikona pro znak tlačítka; null = znak nemá ikonu. |
| `static apply(button: Button, glyph: String) -> bool` | Tlačítko se znakem dostane ikonu (text zmizí, tooltip zůstane). Vrací, zda se ikona našla. |

#### EditorUiScale ← `RefCounted`

`editor/ui/editor_ui_scale.gd` · 67 ř.

Ostré a čitelné písmo nástrojů (hub, editor projektu, editor mapy, studia): nástroje vypnou zmenšování plátna (hra používá canvas_items na základ 1920×1080 – v menším okně by se text nástrojů zmenšil a rozmazal) a kreslí UI v pixelech okna s vlastním měřítkem. Měřítko: Settings video/editor_ui_scale (0 = automaticky podle DPI obrazovky), mění se Ctrl + / Ctrl − / Ctrl 0 v nástrojích. Hra (hlavní menu) vrátí herní režim.

| Veřejná funkce | Popis |
|---|---|
| `static scale() -> float` | Měřítko UI nástrojů (nastavené, jinak podle DPI obrazovky). |
| `static apply(window: Window) -> void` | Režim nástrojů: UI v pixelech okna s měřítkem `scale`. |
| `static restore_game(window: Window) -> void` | Herní režim (canvas_items na 1920×1080 podle project.godot). |
| `static change(window: Window, delta: float) -> void` | Změní měřítko o `delta` (0 = automaticky) a uloží do nastavení. |
| `static handle_key(window: Window, event: InputEvent) -> bool` | Zpracuje Ctrl + / Ctrl − / Ctrl 0; true = klávesa použita. |

#### MapInspectorPanel ← `VBoxContainer`

`editor/ui/inspector_panel.gd` · 132 ř.

Vlastnosti výběru: model, vrstva, poloha, natočení, měřítko, kolize. Každá změna pole je jeden krok zpět.

**Signály:** `edit_model_requested(asset_id: String)`

| Veřejná funkce | Popis |
|---|---|
| `setup(editor_context: MapEditorContext) -> void` |  |
| `refresh() -> void` |  |

#### MapEditorTheme ← `RefCounted`

`editor/ui/map_editor_theme.gd` · 238 ř.

Tmavé téma nástrojů (hub, editor projektu, editor mapy, studia; nezávislé na herním B42 tématu): plochy, tlačítka, pole, záložky, seznamy, stromy, editor kódu (neproporcionální písmo), posuvníky. Čitelnost: písmo 15/13 px se šedým vyhlazením a kontrastními barvami; měřítko celého UI řídí EditorUiScale. Varianty: HeaderSmall, HintLabel, AccentButton, ToolButton, StatusLabel, PanelDark, PanelBar.

| Veřejná funkce | Popis |
|---|---|
| `static build_godot() -> Theme` | Téma jako editor Godotu 4 (modrošedé plochy, modré zvýraznění) – editor projektu, ADR-127. |
| `static build(accent: Color) -> Theme` |  |

#### MapEditorUI ← `Control`

`editor/ui/map_editor_ui.gd` · 534 ř.

Rozvržení editoru mapy: horní lišta (menu, nástroje, přichytávání, vrstva, uložení), levý panel (nastavení nástroje, prohlížeč modelů), 3D okno uprostřed, vpravo vlastnosti výběru a historie, dole stavová lišta. Akce menu volá na `editor` (MapEditor); data mění jen přes kontext.

**Signály:** `menu_action(action: StringName)`; `tool_selected(tool_id: StringName)`; `tool_panel_requested()` – Vložený editor (editor projektu): nástroj byl vybrán → hostitel ukáže dok s nastavením nástroje.

| Veřejná funkce | Popis |
|---|---|
| `build(editor_context: MapEditorContext, tools: Array[MapEditorTool], renderer: MapThumbnailRenderer) -> void` |  |
| `refresh_snap() -> void` |  |
| `set_view_checked(index: int, checked: bool) -> void` |  |
| `set_active_tool(tool: MapEditorTool) -> void` |  |
| `set_status(cursor_text: String, place_text: String, stats_text: String) -> void` |  |
| `show_message(text: String) -> void` |  |
| `refresh_layers() -> void` |  |
| `log_step(text: String) -> void` | Přidá řádek do historie (posledních kroků), nejnovější nahoře. |
| `ask(title_text: String, fields: Array, on_accept: Callable, description: String = "") -> void` | Jednoduchý dialog s textovými poli; `on_accept` dostane slovník hodnot. |
| `info(title_text: String, text: String) -> AcceptDialog` |  |
| `confirm(title_text: String, text: String, on_accept: Callable) -> void` |  |
| `pick_file(title_text: String, filters: PackedStringArray, save: bool, on_pick: Callable, default_name: String = "") -> void` | Výběr souboru (nativní dialog systému, je-li k dispozici). |

#### map_tool_icons.gd ← `RefCounted`

`editor/ui/map_tool_icons.gd` · 41 ř.

Ikony nástrojů editoru mapy ve stylu editoru Godotu 4 (16 × 16, světlá kresba). SVG jsou přímo v kódu a převádí se za běhu, takže fungují i ve spuštěném APGE bez importu souborů v Godotu (ADR-136).

| Veřejná funkce | Popis |
|---|---|
| `static texture(tool_id: String, scale: float = 1.0) -> Texture2D` | Textura ikony podle ID nástroje (neznámé ID = obecná ikona); `scale` = měřítko UI. |

#### MapModelDialog ← `Window`

`editor/ui/model_dialog.gd` · 457 ř.

Okno pro import vlastního modelu (GLB/GLTF) nebo úpravu existujícího: náhled s kolizí, název, kategorie, měřítko, natočení, posun, povrch kroků a typ kolize (kvádr podle obálky, konvexní obal, přesná síť, vlastní kvádry, bez kolize). Vlastní model se při uložení zkopíruje do vrstvy jako .glb.

| Veřejná funkce | Popis |
|---|---|
| `setup(editor_context: MapEditorContext) -> void` |  |
| `open_import(path: String) -> void` | Import nového modelu ze souboru na disku. |
| `open_edit(asset_id: String) -> void` | Úprava existujícího modelu (z projektu nebo vlastního). |
| `save() -> void` | Uloží model (veřejné kvůli testům a zkratce Enter). |

#### terrain_seed_form.gd ← `RefCounted`

`editor/ui/terrain_seed_form.gd` · 106 ř.

Formulář terénu ze seedu (ADR-135): předvolby, seed s kostkou a parametry šumu. Používá ho editor mapy (Svět → Přegenerovat terén ze seedu) i dialog nového projektu. Hodnoty mají klíče vlastností uzlu Terén.

| Veřejná funkce | Popis |
|---|---|
| `build(parent: VBoxContainer, values: Dictionary) -> void` | Postaví formulář do `parent` s výchozími hodnotami `values`. |
| `values() -> Dictionary` | Hodnoty formuláře (klíče vlastností uzlu Terén). |

<a id="tools"></a>
## Offline nástroje Godotu

### `tools/asset_swap/`

*Nástroj přepojí nábytek, vegetaci a předměty na modely ze sbírky*

#### bake_civilian_animations.gd ← `SceneTree`

`tools/asset_swap/bake_civilian_animations.gd` · 84 ř.

Přenese klipy Quaternius na civilní Mixamo rig a zapíše AnimationLibrary. Běží po importu modelů.

#### bake_grass_atlas.gd ← `SceneTree`

`tools/asset_swap/bake_grass_atlas.gd` · 58 ř.

Vyrenderuje skutečný dodaný trs do dvou pohledů pro shaderové karty; bez AI textur.

#### bake_tree_impostors.gd ← `SceneTree`

`tools/asset_swap/bake_tree_impostors.gd` · 70 ř.

Dvourozměrné pohledy skutečných stromů pro vzdálený LOD, bez změny geodat.

#### bake_ual_animations.gd ← `SceneTree`

`tools/asset_swap/bake_ual_animations.gd` · 138 ř.

Přenese klipy Quaternius Universal Animation Library 1+2 (CC0, UE mannequin) na PSX rig mixamorig_* a zapíše AnimationLibrary. Spuštění: godot --headless --path . --script res://tools/asset_swap/bake_ual_animations.gd -- TARGET.glb OUTPUT.res [zombie] Bez "zombie" vznikne civilní knihovna (jména klipů jako dřív: idle, walk, run, punch …), se "zombie" doplňkové zombie klipy.

#### bake_zombie_animations.gd ← `SceneTree`

`tools/asset_swap/bake_zombie_animations.gd` · 80 ř.

Offline převod uživatelských Mixamo FBX na mužskou/ženskou PSX kostru.

#### humanoid_retarget.gd ← `RefCounted`

`tools/asset_swap/humanoid_retarget.gd` · 31 ř.

Společný offline převod mezi různou orientací postavy a A/T klidovou pózou.

| Veřejná funkce | Popis |
|---|---|
| `static alignment(from: Skeleton3D, to: Skeleton3D, indices: Dictionary[int,int]) -> Basis` |  |
| `static corrections(from: Skeleton3D, to: Skeleton3D, indices: Dictionary[int,int], align: Basis) -> Dictionary[int,Basis]` |  |

#### inspect_modular_import.gd ← `SceneTree`

`tools/asset_swap/inspect_modular_import.gd` · 17 ř.

Audit importovaného modulárního rigovaného modelu.

#### inspect_zombie_animations.gd ← `SceneTree`

`tools/asset_swap/inspect_zombie_animations.gd` · 25 ř.

Inspekce uživatelských FBX a cílové kostry bez změn assetů.

### `tools/survival/`

*`python verify.py --godot C:/cesta/godot.exe --lsp` spustí testy času, survival regresi,*

#### benchmark_building_stream.gd ← `Node3D`

`tools/survival/benchmark_building_stream.gd` · 39 ř.

Read-only benchmark dostupnosti první budovy v reálném centrálním chunku.

#### inspect_character.gd ← `SceneTree`

`tools/survival/inspect_character.gd` · 93 ř.

Importní audit stažené CC0 postavy: skutečná geometrie, kostra a animace z FBX.

### `tools/ui_assets/`

*Používá lokální instalaci hry a Python s Pillow. Spuštění je python tools/ui_assets/import_b42_ui.py.*

#### build_theme.gd ← `SceneTree`

`tools/ui_assets/build_theme.gd` · 46 ř.

Vytvoří sdílené téma z původních bitmap a fontu B42.

