# Předávací dokument – APGE (stav 2026-12-12 20:30, po ADR-458, vydání 2026.12.101)

Pro dalšího agenta, který projekt zná. Tento dokument tě uvede do děje: co se dělalo v posledním sezení
(ADR-433 – ADR-458), jak se teď pracuje a co je otevřené. Kompletní kontext je dál v `docs/HANDBOOK.md`,
`docs/RELEASING.md`, `docs/APGE.md` a `docs/DECISIONS.md`. Plán dalšího rozvoje (bez hotových bodů) je v
**`docs/PLAN_ROZVOJE.md`**. Starší předávací poznámky (do ADR-458 v jednom dlouhém odstavci) jsou na PC v
`docs/_archiv/PREDAVACI_DOKUMENT_do_2026-12-12.md` (do veřejného repa se nedávají).

## 1. Stav v kostce

| Co | Hodnota |
|---|---|
| Poslední vydání na GitHubu | **2026.12.121** (17. 12.) – Latest, instalátor + `APGE-update.zip` (ADR-515) |
| Poslední ADR | **510** → další volné **511** |
| Další verze | **2026.12.122** – před buildem zapsat do `tools/engine_build/apge_native/module/apge_release_version.gen.h` (teď je tam 2026.12.121); před buildem v cloudu aplikovat brand (RELEASING, ADR-475) |
| APGE.exe na PC | **nepřepisovat** – uživatel (11. 12.): „u mě na PC nepřepisuj, update to udělá“ (Tools → Check for updates) |
| Rozpracováno | **Mimikr** (mocap z videa, ADR-500–501) vydán 2026.12.110, neověřeno v GUI – viz dodatek na konci. Dříve: Mocap – fáze 0 hotová (oddíl 10 v `docs/NAVRH_Mocap.md`: BlazePose v ONNX ~11 ms/snímek, Media Foundation na video, měřicí skripty `tools/engine_build/apge_native/tests/mocap`, model `.../mocap/models`); čeká na souhlas s fází 1; nástroj Mocap z videa – návrh v `docs/NAVRH_Mocap.md` (čeká na souhlas uživatele s fází 1), cípy u koutků očí (Persona, základní síť), Brikk interiér – čeká na upřesnění, Persona prompt 46 (holá hlava) nevygenerován |
| Návrh Mocap z videa | [`docs/NAVRH_Mocap.md`](NAVRH_Mocap.md) (na GitHubu `docs/project/NAVRH_Mocap.md`) – pipeline video → póza (MediaPipe) → retarget na 15 kostí Persony → vyhlazení + foot lock → klíče Klay; fáze 0–4, rizika, licence. Fáze 0 hotová (oddíl 9 rozhodnutí uživatele, oddíl 10 výsledky); v enginu zatím nic, čeká na souhlas s fází 1 |
| Ověření v GUI | všechno z ADR-433–458 je **neověřeno v GUI** na Windows; uživatel testuje průběžně a hlásí chyby (často se screenshotem) |

## 2. Uživatel a pravidla (připomenutí)

- Píše česky, chce **stručné** odpovědi. Na doplňující otázky většinou neodpovídá – vezmi rozumný výchozí stav a napiš, co jsi zvolil.
- Po každé funkci: ADR do `docs/DECISIONS.md`, řádek „Poslední úprava“ v `docs/APGE.md`, `docs/HANDBOOK.md`
  („Stav k … (ADR-N)“, „ADR poslední N“), tento předávací dokument.
- **Vydávat jen, když řekne** („vydej“, „můžeš vydat“).
- Nikdy nepsat hesla ani tokeny. Do veřejného repa jen vydání, docs a skripty vydání – žádný zdroj enginu, projekty,
  assety, tajné údaje ani `docs/_archiv`.
- Mazat jen v `zombie-survival`, jinak přesun do `temp/_to_delete/`. Do `testovaci-projekt` nechodit (přístup odepřen).
- Neobcházet zamítnutí nástrojů.
- Grafiku dělá uživatel v Gemini: ty napíšeš prompty (každý obrázek jako samostatný prompt – uživatel je tak chce),
  on uloží obrázky do `Downloads\APGE\<Nástroj>\` a ty je rozřežeš skriptem `cut_<nástroj>_gemini.py`.
- **Seznam promptů pro Gemini** (grafika a ikony nových nástrojů, stav čeká / hotovo): [`PROMPTY_GEMINI.md`](PROMPTY_GEMINI.md).
  Při každé nové funkci, která potřebuje grafiku, sem přidej prompt a řádek do přehledu.

## 3. Jak se pracuje (cloud + PC)

Zdroj enginu je jen na PC: `C:\Users\edabr\Documents\zombie-survival` (v `device_bash` `$HOME/mnt/zombie-survival`).
Nativní nástroje a C++ modul: `tools/engine_build/apge_native/` (dál `A`).

**Cloud je na začátku sezení prázdný.** Postup:
1. Stáhni z PC `A` (tar přes `device_bash` do `temp/`, `device_stage_files`) a Godot 4.7.2-stable zdroj (viz HANDBOOK).
2. V `A`: `python3 gen_<nástroj>.py` (balí GDScript nástroje do `module/apge_<nástroj>_files.gen.h`), pak
   `python3 apply_apge_native.py <godot> .` a `rm modules/register_module_types.gen.cpp`.
3. Build (`scons -j2`, společné volby):
   ```
   custom_modules=<cesta>/engine/modules target=editor production=no debug_symbols=no scu_build=yes
   module_openxr_enabled=no module_text_server_adv_enabled=no module_text_server_fb_enabled=yes
   module_mono_enabled=no module_webrtc_enabled=no module_theora_enabled=no accesskit=no
   ```
   Linux přidá `platform=linuxbsd`. Windows přidá `platform=windows use_mingw=yes winrt=no angle=no d3d12=no`
   a **předtím smaž `bin/godot.windows.editor.x86_64*.exe`** (jinak se po změně jen verze nepřelinkuje).
   Verzi v exe ověř: `grep -ao "2026\.12\.[0-9]*" exe | sort -u`.
4. Testy: `VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json xvfb-run -a godot --path <proj> -s <test.gd>`
   (lavapipe; render ikon, náhledy a screenshoty fungují). Editor: `godot -e` přes xvfb s pluginem, který dělá
   snímky (dřív projekt `edshot` s `addons/shot/plugin.gd`, proměnná `SHOT_SCREENS`, např. `Tools,tool=lootr`).
   Na `sleep` ≥ 120 s nečekej, použij `until` smyčku s timeoutem.
5. **Zápis na PC:**
   1. Zkontroluj md5 PC souboru proti originálu, ze kterého jsi vycházel. Když se liší, uživatel ho mezitím změnil – sluč.
   2. Zabal změny do tgz a spolu s ADR `.md` ho dej do `/mnt/user-data/outputs`.
   3. `device_commit_files` do `~/Documents/zombie-survival/temp/`.
   4. Na PC: `tar --overwrite -xzf temp/x.tgz -C tools/engine_build/apge_native`.
   5. ADR připoj na konec `docs/DECISIONS.md` (`cat … >>`), docs uprav Pythonem (regex).
   6. Soubory v `temp/` přesuň do `temp/_to_delete/`.
6. **Vydání** (`docs/RELEASING.md`):
   1. `tools/release/make_release.sh <exe> <verze> /tmp/relX` – dělí soubory nad 45 MB na `.partNN`.
   2. `git checkout -B upload/<verze> origin/main`.
   3. Nakopíruj soubory do `release/` a přidej `VERSION` a `NOTES.md`.
   4. Commit (trailery `Co-Authored-By` a `Claude-Session`) a push. Workflow `publish-release.yml` části spojí, ověří SHA256 a vydá.
   5. Docs: tar `docs` z PC (bez `_archiv`) → `docs/project/`, záznam do `CHANGELOG.md` a push do `main`.
   6. Ověř vydání: `gh api repos/eda9777cz-gif/apge/releases/latest`.

Poznámky k C++ / GDScriptu:
- V tomhle enginu je `String(const char*)` latin1. Pro ne-ASCII literály použij `String::utf8` a `TTR(String::utf8(...))`.
- Výchozí hodnota vlastnosti třídy nesmí být instance Resource. Jinak hlásí „Instantiated … used as default value“.
  Viz `APGEInventoryUI` – má `skin` null a interní `fallback_skin`.
- Statické `Ref<>` (textury) se musí uvolnit dřív než renderer. Napoj je na `root.tree_exiting`
  (viz `APGEItemDatabase::_hook_default_db_cleanup`).

## 4. Co se udělalo v posledním sezení (ADR-433 – ADR-458)

| ADR | Vydání | Obsah | Kde |
|---|---|---|---|
| 433–437 | .99 | Terrain editor přejmenován na **Landr**: 7 režimů, pohled shora (M), města, příroda, razítka, pokládání objektů, jedna akce Undo | `module/apge_terrain_editor.*`, `landr/core/ln_gen.gd`, `ln_props.gd` |
| 438 | .99 | Křižovatky (`APGERoadJunction`), chodník jen v úsecích | `apge_world_path.*`, `apge_road.cpp` |
| 439 | .99 | Silnice kopírují terén, srovnání jen pod vozovkou | `road_follow_ground`, `level_terrain_under` |
| 440 | .99 | Vydání po částech (> 100 MiB) | `tools/release/make_release.sh`, workflow |
| 441 | .100 | Landr: klik bez nástroje = zpět do editoru s Nodes | `_leave_after_click` |
| 442–444 | .100 | Víceproudé silnice s dělicím pásem, svodidla, mosty, vzhled a vlastní modely silnic, vypnutí vestavěných | `APGERoadProfile`, `road_bridge_spans`, `road_guardrail_spans`, Landr › Roads (Look & models, My models) |
| 445 | .100 | Mattr: uložení upraveného materiálu bez „file in use“ | `materials/core/mt_material.gd`, `mt_library.gd` |
| 446 | .100 | Klay Paint: lišta nad pohledem, větší 3D pohled | `klay/ui/klay_screen.gd` |
| 447 | .100 | Brikk: živý 3D náhled při kreslení | `brikk/ui/bk_screen.gd` `_live_preview` |
| 448–452 | .100 | Brikk: kopírování pater ×N (bytovky), světla (nástroj U), schody rovné / L / U, přesné pokládání (1 cm, šipky, 1°, Push to wall), jedna textura přes více stěn | `bk_building.gd` (`copy_level_up_n`, `lights`, `stair_parts`), `bk_builder.gd`, `bk_screen.gd` (`_span_paint`) |
| 453–454 | .100 | **Inventář v enginu** (C++ uzly, 5 stylů) | `module/apge_inventory.*`, `apge_inventory_ui.*` |
| 455–457 | .100 | **Lootr** – nový nástroj v Tools + grafika z Gemini | `lootr/`, `module/apge_lootr_editor.*`, `cut_lootr_gemini.py` |
| 458 | .101 | Lootr: inventáře se vytvářejí (dialog New inventory), předlohy jen při vytvoření | `lootr/ui/lt_screen.gd`, `lootr/core/lt_store.gd` |

## 5. Inventář a Lootr – jak to funguje (pro navázání)

**C++ uzly** (`module/apge_inventory.h/.cpp`, `apge_inventory_ui.h/.cpp`, registrace v `register_types.cpp`,
kategorie „Gameplay“ v mapě v `apply_apge_native.py`, SVG ikony v `icons/APGE*.svg`, Gemini PNG v
`icons_apge/editor/` → `gen_apge_icons.py`):
- `APGEItem` (Resource) – data předmětu. Má šablony (`make_template`), rozšíření přes `_use(user, inventory)`
  (GDVIRTUAL) a `custom_data`. Ikonu umí vyrenderovat z modelu (`get_icon_texture`, `render_icon`, signál
  `icon_rendered`). Způsob držení: `hold_mode` (Auto / None / 2D / 3D), offsety pro FPP i TPP.
- `APGEItemDatabase` – nastavení `apge/inventory/item_database` (výchozí `res://items/item_database.tres`).
  Když soubor chybí, načte všechny `APGEItem` z `res://items/`. Statický default se uvolní s koncem stromu.
- `APGEInventory` (Node):
  - sloty, hotbar, `MODE_GRID` (W×H, otáčení), váha, povolené kategorie, počáteční předměty
  - operace: `add_item`, `remove_item`, `move_slot`, `transfer_to`, `quick_move`, `split_slot`, `rotate_slot`, `sort_items`, `use_slot`, `drop_slot`, `to_dict` / `from_dict`, `find_for(node)`
  - truhla: inventář s `player_inventory = false` pod `APGEInteractable` se po E otevře v UI hráče (`open_as_container`)
  - vstupní akce se vytvoří samy: `apge_inventory` (Tab / I), `apge_use_item` (F / pravé tlačítko / RT), `apge_drop_item` (Q), `apge_hotbar_next` / `apge_hotbar_previous`
- `APGEItemPickup` (APGEInteractable) – E = sebrat, `auto_pickup`.
- `APGEHeldItem` – vybraný slot v ruce:
  - FPP: u kamery `APGECharacter`; TPP: v kosti ruky
  - model se automaticky zmenší podle `fit_size`, nebo se ukáže 2D jako Sprite3D
  - houpání, zpoždění za kamerou, animace výměny a použití
- `APGEItemIconBaker` (interní) – SubViewport, ikona za 3 snímky.
- `APGEInventorySkin` – celý vzhled bez kódu:
  - 5 předvoleb (`apply_preset` / `make_preset`): Blocky, Survival List, Retro Horror, Case Grid, Modern
  - `get_recommended_inventory()` vrátí sloty / sloupce / hotbar / režim / váhu pro styl
- `APGEInventoryUI` (Control):
  - kreslí vše v `_draw`: HUD hotbar, okno, kontejner, detail, 3D náhled, tooltip
  - ovládá se myší, klávesnicí i gamepadem; když se nevejde, zmenší se (`fit`)
  - v editoru ukazuje náhled s ukázkovými předměty
  - pro testy: `click_slot`, `get_slot_rect`

**Lootr** (`A/lootr`, balí `gen_lootr.py` → `apge_lootr_files.gen.h`, karta „Lootr“, záznam v
`tools_hub/core/th_registry.gd`):
- `core/lt_store.gd` – soubory:
  - `res://items/<id>.tres`: předměty
  - `res://items/item_database.tres`
  - `res://items/icons/<id>.png`: ikony z modelu
  - `res://items/inventories/<jméno>.tres`: inventáře = APGEInventorySkin s metadaty `lootr_base`, `lootr_pics`, `lootr_inventory`
  - starší `res://items/inventory_skin.tres` se ukáže jako „Inventory“
- `ui/lt_screen.gd` – tři režimy:
  - **Items**: seznam, šablony, náhled modelu s otáčením, „Make inventory icon from this view“, formulář vlastností, vlastní data
  - **Look**: seznam inventářů, dialog New inventory (`open_new_inventory`, `create_inventory`), živý náhled, karta Inventory (sloty…), barvy, obrázky, písmo, zvuky
  - **Setup**: výběr inventáře, `setup_player`, `place_pickup`, `add_chest`, ukázky kódu
- Hotové obrázky stylů `lootr/skins/<blocky|survival|horror|case|modern>/` se při vytvoření inventáře zkopírují do
  `res://items/skins/<styl>/` (hra je pak má i v exportu).
- Testy `A/tests/lootr/`:
  - `inv_core_test.gd`: logika, mřížka, váha, truhla, pickup, ruka, render ikony, screenshoty 5 stylů do `/tmp/inv_style_*.png`
  - `lootr_tool_test.gd`: předměty, ikona, inventáře, Setup, uložení scény
  - `make_sword_model.gd`: testovací model
  - spuštění: testovací projekt s `lootr/` jako `res://addons/apge_lootr` (README v té složce)
- Prompty pro Gemini: `docs/LOOTR_GEMINI_PROMPTY.md` (11 samostatných promptů, už dodané a rozřezané).

**Nápady na pokračování (nezadané):**
- napojit uložení inventáře na `APGEStory.save_game`
- obchod (cena `value`) a crafting
- sloty výbavy (`equip_slot`) s postavou
- 2D (top-down) varianta `APGEHeldItem`
- v Lootru nástroj na tvorbu truhly s obsahem a rename inventáře
- ikony předmětů bez obrázku kreslit v UI ikonou kategorie (v Lootru už je, ve hře ne)
- vlastní dlaždice stylů jsou 96 px – u Blocky při pixel_art se zmenšují metodou nejbližšího souseda

## 6. Testovací projekty (v cloudu – po restartu je znovu vytvoř)

| Projekt | K čemu | Jak |
|---|---|---|
| `vgtest` | Brikk / Klay testy | `brikk/` jako `res://addons/apge_brikk`, `klay/` jako `res://addons/apge_klay`, testy z PC `tests/brikk/*` (15 testů, vč. `brikk_v7_test` a `brikk_preview_test`) |
| `invtest` | Inventář a Lootr | `project.godot`, `models/sword.tscn`, `lootr/` jako `res://addons/apge_lootr`, testy z `A/tests/lootr/` |
| `lnshot`, `lntest` | Landr | testy `A/tests/landr/` (editor test přes `_landr_test`, env `LN_TEST=1`) |
| `mttest` | Mattr | `materials/core` jako `res://mtsrc`, `A/tests/materials/mattr_save_lock_test.gd` |
| `edshot` | Snímky editoru | plugin s `SHOT_SCREENS` (např. `tool=lootr`, `klay=paint`) |

Únik ~115 textur při ukončení editoru je opraven (ADR-459): obrázky Landr / Atlass ve statických mezipamětech uvolňuje `uninitialize_apge_module`. Nové statické mezipaměti textur v C++ vždy na úrovni souboru + úklid tam.

## 6b. Sezení 12. 12. večer (ADR-459, 460)

- ADR-459: únik 115 textur při zavření editoru – mezipaměti obrázků Landr / Atlass (`ln_art_cache`, `wd_art_cache`)
  se vyprázdní v `uninitialize_apge_module`. Měření: plugin editoru v `/tmp/leak` (přepne obrazovky, `tree.quit()`),
  hledat „RenderingServer is null“ ve výpisu. V editoru nečekat na `RenderingServer.frame_post_draw` (úsporný režim
  překreslování – zasekne se), stačí `process_frame`.
- ADR-460: Sky → Nimbr, Cutscenes → Scenr (nový vzhled, grafika z Gemini, `cut_nimbr_scenr_gemini.py`). Náhledy
  předvoleb oblohy jsou zapečené enginem (skript: pro každou předvolbu `apply_preset(i)` + `await bake_sky()`, výřez
  pásu nad horizontem do `sky/art/presets/<snake>.jpg`). Návrhy oken z Gemini: `Downloads\APGE\Nimbr|Scenr`
  (`myzuj5…`, `i56zbk…`) – zbývá z nich: sbalitelné sekce vlastností, záložky Editor / Atmosphere Graph / Baked
  Library (Nimbr), panel Details s kartami (Scenr).

- ADR-461: Nimbr ukazuje siluety a efekty zapečení živě – shader `FX_SHADER` na `_preview_rect` (kroky jako
  `APGESkyBaker.finish`), profily siluet v textuře 1024 × 8. Test `tests/sky/nimbr_fx_test.gd`.

- ADR-462: Landr – nástroje Edit roads / Junction +/T/L / Roundabout (`TOOL_ROAD_EDIT` 90, `TOOL_JUNCTION_PRESET` 91,
  `TOOL_ROUNDABOUT` 92), přichycení (`_road_snap`, `_road_aligned_points`), živý náhled (`_preview_*`, interní uzel
  `_LandrPreview`), `_ln_remove`. Test `apge_native/tests/landr/landr_roads_test.gd` (projekt s main.tscn z
  `landr_make_scene.gd`, plugin povolen, `RT_TEST=1 godot -e`). Snímky 3D pohledu editoru pod lavapipe silnice
  neukazují – kontrola přes uloženou scénu a `landr_roads_render.gd`.

- ADR-463: Landr – `TOOL_BLOCKS` 93 (`_blocks_lines`, `_place_blocks`), `_fillet` (ostré rohy), uzavřené smyčky
  (`ln_loop_seam`). ADR-464: panel silnic – `_fill_road_types`, `_draw_road_section`, `jp_shape_row` / `rb_arms_row`,
  karta Edit roads (`_re_update_info`, `_re_apply_type`, `_re_reverse`, `_re_delete_road`), test hook `_pick_tool`.
  Grafika z Gemini rozřezána `cut_landr_roads_gemini.py <ikony> <silnice> <apge_native>` + `gen_landr.py`.

- ADR-466 Persona: `apge_native/persona/` (core: `pe_params` předlohy / Blend / značky, `pe_base` morfy, `pe_builder`
  díly + atlas + Klay dokument, `pe_tex` textury a knihovna `res://persona_lib`, `pe_head` hlava ze 4 fotek, `pe_anim`;
  ui: `pe_screen.gd`), `gen_persona.py` přibalí i `klay/core` jako `klay_core/` – **po změně Klay core spustit i
  `gen_persona.py`**. Základ: `persona_src/make_base.py` (MakeHuman data z GitHubu `makehumancommunity/makehuman`
  `makehuman/data` – CC0, `pip install bpy`, `PE_W=0.5,0.5,4.0 python3 make_base.py ../persona/core 0.085`).
  Grafika: `cut_persona_gemini.py <Downloads/APGE/Persona> <apge_native>` (mapa souborů FILES, nové listy hlav do
  HEAD_SHEETS). Hlavní obrazovky Tools se přepínají přes `APGEToolsEditorPlugin.open_tool` (skryté tlačítko jinak
  `set_main_screen_editor` nepřepne).

## 6c. Pomůcky pro Clauda a šetření tokeny (pro další modely)

**Pluginy (claude.ai › plugin catalog; zapnutý zatím jen `code-review`):**
- `code-review` (Anthropic) – vícenásobná kontrola změn (`/code-review`); vhodné před vydáním.
- `session-handoff` – /handoff a /resume, hook PreCompact nedovolí shrnutí kontextu bez čerstvé předávky.
- `Cairn Memory` – udržuje CLAUDE.md / AGENTS.md / docs pravdivé a krátké (fakta do nejlevnější vrstvy).
- `token-usage` – kde se tokeny spotřebovaly (po příkazech / skillech), pro ladění postupu.
Vestavěně: skill `explain-usage` (rozpis tokenů sezení).

**Jak pracovat dlouho bez plýtvání kontextem (ověřeno na tomto projektu):**
- Číst jen potřebné části: `grep -n` + `sed -n od,do`, ne celé soubory (pe_screen.gd ~2600 řádků, DECISIONS.md ~5000).
- Výstupy buildů a testů vždy přes `| tail -N` / `grep -E "^OK|FAIL|DONE|SCRIPT ERROR"`; scons jen poslední řádek.
- Úpravy kódu dávkově jedním Python skriptem (`s.replace(a, b)` s `assert a in s`) místo mnoha malých Editů.
- Vizuální kontrola: jeden renderový skript → jeden obrázek s více pohledy (`tests/persona/persona_*_render.gd`),
  zmenšit / oříznout PIL, ne posílat celé 4K snímky.
- Grafika z Gemini: náhledy více obrázků složit do jednoho listu (PIL), ne číst každý zvlášť.
- Synchronizace na PC: jeden tar `pNNN.tgz` + jeden Python skript na dokumentaci (`dNNN.py`), ne soubor po souboru.
- Dlouhé příkazy (Godot test ~4 min, Windows build) v popředí s `timeout 540`; nespouštět stejný příkaz dvakrát.
- Po každé funkci hned zapsat ADR + předávku (tento dokument) – po zkrácení kontextu je to jediná paměť.
- Gemini prompty: jeden prompt = jeden obrázek, mřížka s mezerami #1E1E1E bez textu → řezačka `tiles()`.

## 7. Co dál

1. Počkej na hlášení uživatele z GUI (Lootr, inventář ve hře, Brikk patra / světla / schody, Landr silnice) a oprav.
2. Další práce podle `docs/PLAN_ROZVOJE.md` – pořadí fází v sekci 13. P0: ověření a stabilita, přehlednost
   (onboarding, Command Palette, Sky a Cutscenes v novém vzhledu), plnohodnotné 2D, výkon a profily.
3. Před velkou funkcí navrhni uživateli možnosti (AskUserQuestion), ale počítej s tím, že neodpoví – zvol výchozí a napiš to.

## Dodatek 2026-12-16 – Mimikr (ADR-500–501, vydáno 2026.12.110)

- Nový nástroj **Mimikr** (mocap z videa) v Tools jako Experimental. Kód: `tools/engine_build/apge_native/module/apge_mocap.*`
  (ONNX Runtime + čtení videa), `apge_mocap_editor.*` (karta), `mocap/core/mk_solver.gd` (retarget), `mocap/ui/mk_screen.gd`
  (UI), `gen_mocap.py` (balí UI + model + runtime do gen.h; spustit před buildem), runtime v `mocap/runtime/` (licence u něj).
- Testy: `tests/mocap/mk_core_test.gd`, `tests/mocap/mk_ui_test.gd` (projekt s persona/ + mocap/ + characters/*.klay).
- Neověřeno: GUI na Windows, Media Foundation (MP4) – v cloudu jen sekvence obrázků. Při chybě čtení videa zkontrolovat
  `APGEVideoReader.get_error()`; při chybě runtime `APGEMocap.get_error()` (DLL v cache `APGE/mocap/ort-1.20.1`).
- Další fáze (NAVRH_Mocap): ruce/prsty, víc osob, ruční korekce klíčů přímo v Mimikru.
- ADR-502 (2026.12.111): uživatel hlásil zamrznutí po nahrání videa – příčina skoky ve videu na hlavním vlákně; teď se video dekóduje jednou ve vlákně do paměti (JPG), výběr přes okno Windows, nedávná videa. Neověřeno v GUI.
- ADR-503 (2026.12.112): Mimikr ukládá animaci i do `<jméno>.tscn` / `.glb` postavy (to používá hráč); APGECharacter ověřuje ukazatele do modelu (pád editoru při psaní jména animace). Neověřeno v GUI. Log pádů editoru projektu: `%APPDATA%\Godot\app_userdata\<projekt>\logs\editor.log` (backtrace jen s adresami – ladit podle řetězců v exe).
- ADR-504 (2026.12.113): Mimikr – analýza ve vlákně (Analyze/Stop), výsledky po snímcích se znovu používají (víc animací z jednoho videa), Find loop. Neověřeno v GUI.
- ADR-505 (vydáno 2026.12.114): Mimikr – Play animace na modelu v náhledu, náhled Persony s kostrou, solver bez pulzování; APGECharacter `anim_preview`. Neověřeno v GUI.
- ADR-506 (vydáno 2026.12.115): Mimikr – Side video fix (končetiny pod tělem u videa z boku), Body parts + Merge into existing animation. Testovací video uživatele: Downloads/mixkit-young-man-walking-…-4855-hd-ready.mp4. Neověřeno v GUI.
- ADR-507 (vydáno 2026.12.116): Persona – mužské doladění tvaru (`PeBase.MASC_ADJUST`). Neověřeno v GUI.
- ADR-508 (vydáno 2026.12.117): Persona – narovnání zad v základní síti (`PeBase._straighten_back`, `POSTURE`). Neověřeno v GUI.
- ADR-509 (vydáno 2026.12.118): Landr – přesnější napojování silnic. Test `tests/landr/landr_roads_test.gd` (projekt: addons/rt/plugin.gd = test, main.tscn z landr_make_scene.gd, RT_TEST=1 godot -e). Neověřeno v GUI.
- ADR-510 (vydáno 2026.12.119): Landr – elektrické vedení (`APGEPowerLine`, TOOL_POWER_LINE 94). Prompty ikon `docs/LANDR_POWERLINE_GEMINI_PROMPTY.md` (4. ikona LnWirePoints zatím chybí). Test `tests/landr/landr_powerline_test.gd`. Neověřeno v GUI.
- ADR-511–513 (vydáno 2026.12.120): Landr – vedení navazuje na sloupy / odbočky, Drát k objektu (APGEPowerWire), Replace, Make building (Brikk `building_from_box`), Details, šipky = posun posledního objektu; náhled materiálu 2D + kulička; vzhled panelu podle břidlicového UI kitu, 108+9 ikon. Další: 16 ikon (prompt v docs/LANDR_IKONY_ZBYVAJICI_GEMINI.md, kód je napojený), pak Story UI (prompty + UX, stop přehrávání zvuku), pak Klay. Neověřeno v GUI.
- ADR-514–515 (vydáno 2026.12.121): Story vzhled (kit 2 `story/art/ui/kit2`, ikony, obrázky šablon q_wait/q_cutscene), stop náhledu zvuku; vrstvené animace (`APGECharacter.play_layer`, Klay `anim["parts"]` + ikony Bp*, Mimikr dlaždice částí těla, Lootr `use_animation`). Testy `tests/klay/layer_test.gd`, `mask_test.gd`. Rozpracováno: nahrávání cutscén z hraní (pohyb hráče + kamera FPP, úprava rychlosti a vyhlazení), pak Klay (volný posun, pózování jen kostmi, skupiny, pravé tlačítko, škálování jako Blender).

## Dodatek 2026-12-18 (ADR-517 – ADR-538, cloud, PC vypnuté)

- Vydáno **2026.12.123** (ADR-517 optimalizace + oprava UTF-8 textů). Další verze **2026.12.124** jen na pokyn uživatele;
  návrh poznámek a ADR-518–538 jsou v cloudu (`/mnt/user-data/outputs`), zdroj v synchronizačním balíčku `opt517_sync.tgz`
  – na PC zatím **nic** (uživatel: aktualizace jen přes GitHub, APGE.exe na PC nepřepisovat).
- 2D (ADR-518–537): APGECharacter2D (plošinovka, top-down, Grid, létání, plavání, klikání, hranice kamery), uzly
  APGEParallaxBackground, APGEWater2D, APGEInteractable2D, APGEShooter2D, APGEPickup2D, APGEHealth2D, APGEPixelPerfect;
  9 šablon ve správci projektů; Pixel Studio: Make 2D Player, autotile (16 / 47 s rohy, varianty), TileSet s kolizemi,
  plošinami, terénem a stíny, UI theme z slices, normálové mapy; Embr 8 2D efektů; Command Palette se studii.
- **Klay – Material Layers (ADR-538)**: vrstvy malování (Základ, malovací, výplňové), chytré materiály (8 vlastních
  předloh APGE), masky z generátorů (hrany, dutiny/AO, horní plochy, spodek, šum) + malovaná maska, materiálový štětec
  (barva + roughness + metallic + glow), výsledek se vždy zapéká do atlasu (export .glb beze změny). Při změně UV se
  vrstvy samy zapečou. Neověřeno v GUI na Windows.
- Grafika pro všechno výše: prompty v [`PROMPTY_GEMINI.md`](PROMPTY_GEMINI.md) (6 obrázků, čekají na vygenerování).
- **2026-12-19 (ADR-539–541, 2D):** akční animace a eventy v animaci postavy; `APGELightQuality2D` (měkké stíny,
  vypnutí, rozpočet stínů); `APGEDebug2D` (F3 ladění kolizí a paprsků i v exportu). Linux testy prošly, Windows build OK,
  neověřeno v GUI. Ikony: prompt 7 v `PROMPTY_GEMINI.md`. Testy s myší/klávesnicí spouštěj s `--path` na projekt
  (bez něj vstup zachytí správce projektů).
- **2026-12-19 (ADR-542, vydáno 2026.12.124):** všech 7 obrázků z `PROMPTY_GEMINI.md` vygenerováno v Gemini (Chrome
  uživatele, účty přepíná uživatel) a uloženo do `Downloads\APGE\Uzly2D|Klay|PixelStudio|Embr\`; rozřezáno skriptem
  `cut_2d_klay_gemini.py` a zapojeno (ikony tříd, karty šablon, Klay panel vrstev a náhledy Smart, menu Pixel Studia,
  náhledy Embru). Vydána verze **2026.12.124** (ADR-518–542). Na PC zatím nic (aktualizace přes Tools → Check for updates).
- **2026-12-19 po vydání 124 (ADR-543–557, nevydáno, Linux testy OK, Windows build OK, neověřeno v GUI):**
  APGE: Check Project (chybějící soubory + oprava přesunutých, možná nepoužité / duplicity / velké soubory),
  autosave Pixel Studia, dotaz na neuloženou práci ve studiích při zavírání editoru, adaptivní rozpočet efektů,
  přehled výkonu F2, předvolby Potato / Low, obnova scén po pádu editoru, Save System (inventáře, 2D hráč,
  skupina apge_save, sloty s náhledy, záloha .bak), APGECheckpoint2D, APGEEnemy2D, priorita interakcí a výzva podle
  ovladače, dotykové ovládání, kontrola před exportem, APGEAudioEvent, varování v editoru, opravy ne-ASCII textů
  v C++ (i šablony Puzzle / Twin-stick). ADR texty: cloud `outputs/adr543_557.md`; zdroj v `opt517_sync.tgz`.

- **2026-12-19 odpoledne (ADR-543–583, vydáno jako 2026.12.125, Linux testy OK, Windows build OK, neověřeno v GUI):**
  - APGEStylize (cel / toon / low-poly / pastel / komiks) a obrys v pixelech s mizením do dálky (ADR-574);
  - APGESceneLoader;
  - 2D:
    - dash, wall jump, pohyblivá plošina, bodáky a láva, dveře do jiné scény;
    - zamčené dveře na klíč (ADR-577);
    - sebrané předměty a schopnosti přežijí návrat do místnosti i save (ADR-575);
    - počítadla mincí a klíčů v HUD (ADR-576);
    - vestavěné sprity předmětů (ADR-578);
  - kvalita 3D pohledů editoru oddělená od hry, Editor Settings `apge/editor/viewport_quality` (ADR-573);
  - Gemini prompt 10 (ikony plošiny, nebezpečí, dveří) hotový (ADR-572);
  - spánek vzdálených nepřátel, levnější kreslení předmětů, mince v šabloně Platformer, prohození kláves (ADR-580–583).

  ADR texty jsou v cloudu v `outputs/adr543_571.md` (průběžně až po ADR-583), zdroj v `opt517_sync.tgz`. Do DECISIONS.md
  na PC se přenesou se synchronizací. Vydáno jako GitHub 2026.12.125 (na PC nenasazeno – uživatel aktualizuje sám přes Check for updates). Další vydání jen na pokyn uživatele.
- **2026-12-19 večer – návrh APGE City (provoz a obyvatelé):** `docs/project/NAVRH_Provoz_NPC.md`. Zadání uživatele:
  malé měřítko (50 chodců + 20 aut), NPC v budovách jen jako data, v1 semafory / přechody / parkování / MHD a reakce
  na zločin, multiplayer (server je autorita), postavy z Persony (8 archetypů × 3 varianty). Další model začne
  fází C0 (oddíl 18). Otevřené otázky pro uživatele jsou v oddílu 20 a nebrání začít C0–C6. Kód zatím žádný.
