# APGE – příručka pro AI modely (předávací dokument)

> Účel: jakýkoli model (Claude, GPT, …) po přečtení tohoto souboru hned ví, **co je APGE, co od něj uživatel chce,
> kde je kód, jak ho stavět, testovat, nasazovat a vydávat**, a může plynule navázat. Stav k 2026-12-18 (ADR-517).
> Podrobný živý stav je v `docs/project/APGE.md` (zrcadlo hlavní dokumentace), rozhodnutí v `docs/project/DECISIONS.md`.

---

## 1. Co je APGE a co uživatel chce

**APGE (Arnie Production Game Engine)** je vlastní herní engine: přímo upravený zdrojový kód **Godotu 4.7.2-stable**
(ne plugin, ne hra). Hry se v něm píší v GDScriptu jako v Godotu; engine přidává technologie pro obří otevřené světy,
AAA vizuál a vestavěné nástroje na tvorbu obsahu.

Pilíře (podle nich se posuzuje každá změna):

1. **Godot 1:1 + rozšíření.** Projekt Godotu se musí otevřít a běžet stejně. APGE funkce = nové uzly, zdroje,
   sekce Inspektoru, karty editoru.
2. **Funkce jako RAGE (Rockstar)** – streaming obřího světa, LOD/HLOD, atmosféra, počasí, voda, populace, fyzika
   látek/vlasů. Zdroj jen veřejné patenty a přednášky (`docs/project/RAGE_RESEARCH.md`), nikdy uniklý kód.
3. **Fidelita přírody jako Chlorophyll Engine** – husté lesy a tráva k horizontu, voxelové LOD, hybridní GI.
4. **Světy z reálných dat 1:1** (DEM, OSM, ČÚZK…) i ručně stavěné světy.
5. **Level design co nejjednodušší** – nástroje uvnitř editoru (World/Landscape, Brikk, Klay, Pixel Studio,
   Megascans) s ovládáním jako známé profesionální nástroje (Unreal, Blockbench, Aseprite, Sims).

Průřezově: **maximální výkon** (60 FPS / 1080p na GTX 1070, < 3 000 draw calls), **modularita** (každá funkce jde
vypnout), realistický i stylizovaný vzhled, **profesionální anglické UI** editoru se značkou APGE.

### Uživatel

- Píše **česky** a chce **stručné odpovědi**. Odpovídej česky, krátce, bez vaty.
- Dává velké dávky požadavků najednou (často se snímky obrazovky). Když je něco opravdu nejasné, zeptej se
  (nabídni volby), jinak pracuj samostatně. Často odchází a chce, aby práce běžela dál.
- Ověřuje výsledky sám v enginu. **Co jsi neověřil v GUI na Windows, napiš „neověřeno v GUI“.** Nikdy nevydávej
  placeholder za hotovou věc.
- Vzory, které má rád: Unreal (Landscape, Nanite), Aseprite (Pixel Studio), Blockbench/Nomad (Klay), The Sims
  (Brikk), Steam knihovna (Tools hub).

---

## 2. Kde co je

| Co | Kde |
| --- | --- |
| **Celý vývojový repozitář** (zdroje modulu, nástroje, docs, testy, `APGE.exe`) | PC uživatele: `C:\Users\edabr\Documents\zombie-survival` (lokální git, **není na GitHubu**) |
| Projekty her | `Dokumenty\APGE Projects\` (benesov_z, apge_world_demo, apge_benchmark, nova_hra) |
| **Veřejný GitHub `eda9777cz-gif/apge`** | Jen **vydání** (instalátor + balík aktualizace), tato dokumentace a automatizace vydávání. **Žádný zdrojový kód enginu, žádné projekty, žádné assety uživatele.** |
| Zdroje Godotu | `engine/godot-4.7.2-stable.zip` na PC; v cloudu `/home/claude/eng/godot-4.7.2-stable` |
| C++ modul APGE | PC: `tools/engine_build/apge_native/module/` → do stromu Godotu jako `modules/apge/` |
| Patche Godotu | `tools/engine_build/apge_native/apply_apge_native.py` (`patch(rel, old, new)` přes `.apge_orig`) |
| Vestavěné GDScript nástroje | `tools/engine_build/apge_native/{klay,pixel,brikk,story,sky,cutscene,tools_hub}/` → generátory `gen_*.py` → `module/apge_*_files.gen.h` |
| Testy nástrojů | `tests/{klay,pixel,brikk,tools_hub}/*_test.gd` |
| Hlavní dokumentace | `docs/APGE.md` (zrcadlo artefaktu Claude Docs), rozhodnutí `docs/DECISIONS.md` (ADR-1…307) |
| Vydávání | `tools/engine_build/release/` (`apge_setup.nsi`, `make_release.sh`, `apge_icon.ico`), zde v repu také `tools/release/` |

---

## 3. Pracovní prostředí AI (jak se k tomu dostat)

Typická session (Claude): **cloudový Linux** (build, testy) + **most na PC uživatele** (nástroje
`mcp__remote-devices__*`: `device_bash` = shell v připojené složce (Linuxový sandbox nad složkou PC, cesta
`$HOME/mnt/zombie-survival`), `device_stage_files` = PC → cloud, `device_commit_files` = cloud → PC (max 25 MB/soubor,
větší dělit `split -b 20m`)). Na PC běží také **vestavěný prohlížeč** (přihlášený GitHub uživatele) a Godot pro Linux
v sandboxu: `$HOME/godot/Godot_v4.7.2-stable_linux.x86_64` + testovací projekt `$HOME/klaytest` se symlinky
`addons/apge_klay|apge_pixel|apge_brikk|apge_tools` a `tests/*` (může být nutné vytvořit znovu).

Pravidla na PC:
- **Mazání**: bez povolení nejde → přesouvat do `temp/_to_delete/` (nebo požádat o povolení mazání).
- `APGE.exe` nejde přepsat, když engine běží → požádej uživatele o zavření.
- V kořeni smí být jediný spouštěcí `APGE.exe` (+ `apge_version.txt`). Žádné zálohy `*_novy.exe`.
- Hesla, tokeny a kódy nikdy nepíšeš ty – přihlašuje se uživatel.

---

## 4. Architektura (zkráceně)

```
Hry a datové projekty (GDScript)            ◄── Python geo pipeline (DEM/OSM/ČÚZK → regiony)
Vestavěné nástroje (GDScript v exe): Klay, Pixel Studio, Brikk, Story, Sky, Cutscenes, Embr (Particles), UI Theme, Food Chain, Materials, Tools hub
Nativní modul modules/apge (C++, ~35k řádků): terén, streaming, LOD/Nanite-like, voda, atmosféra, GI/RT,
   tráva, lesy, látky, vlasy, audio, síť, hráč, editory (World/Landscape, Megascans, Tools, Klay/Pixel/Brikk/Story/Sky/Cutscenes/Particles host)
Godot 4.7.2 + patche (značka APGE, výchozí nastavení editoru)
```

- **Vestavěné nástroje**: UI v GDScriptu, generátor zabalí `.gd/.svg` do `apge_*_files.gen.h`; nativní EditorPlugin
  je při otevření karty rozbalí do `res://.godot/apge/<nástroj>/<hash>/` (skryté, nic do projektu). Karty: **Tools**
  (knihovna ve stylu Steamu, `th_registry.gd` = seznam nástrojů) + vždy jen **naposledy použitý nástroj** vpravo od ní.
- **APGEStudioFocus**: při práci v nástroji schová doky, záložky scén a spodní panel.
- **Klay** (modely/sculpt), **Pixel Studio** (pixel art jako Aseprite), **Brikk** (budovy jako Sims: zdi, místnosti,
  okna, schody, nábytek jako instance scén, části zdí, dekály, střechy libovolného tvaru), **World** (mapa světa,
  terén jako Unreal Landscape, pokládání objektů), **Megascans** (import Bridge/Fab), **Story** (questy, dialogy
  scénářem i grafem, NPC, trigger zóny, ukládání), **Sky** (návrh oblohy a zapečení do textury), uzel **Retro FX**
  (PS1 / VHS / CRT vzhled).
- Podrobně: `docs/project/APGE.md` sekce 3–6.

---

## 5. Pravidla kódu

1. Výkonově citlivé a obecné věci → **C++ modul**. Nástroje a hry → GDScript.
2. **GDScript staticky typovaný, 0 chyb a 0 varování** (projekt má varování jako chyby: netypovaná proměnná = chyba).
   Lambdy zachytávají hodnotou → pro čítače pole `[0]`. `match` uvnitř lambdy nepoužívat. Typovaná pole plnit `assign()`.
3. Nová funkce = nový uzel / zdroj / sekce Inspektoru / karta, s přepínačem a rozumnými výchozími hodnotami.
4. Godot nerozbít – patche jen přes `apply_apge_native.py`.
5. Rozšiřuj existující systémy, nestav paralelní (nejdřív hledej v modulu a nástrojích).
6. Identifikátory anglicky, komentáře a docs česky, **UI enginu anglicky**.
7. 1 jednotka = 1 m, +Y nahoru. Žádná vymyšlená geodata.
8. Windows makra `near`/`far` nikdy jako jména proměnných; `class_db.h` include pro `D_METHOD`; enumy RenderingServeru `RSE::`.
9. V C++ textech pro `TTR()` s ne-ASCII znaky používej `TTR(String::utf8("…"))`.

---

## 6. Build (cloud) – přesné kroky

Strom: `/home/claude/eng/godot-4.7.2-stable` (nová session ho nemá → rozbalit zip z PC, aplikovat
`apply_apge_native.py`, MinGW posix; první build ~1,5–2 h, pak minuty). `custom_modules` ukazuje na
`/home/claude/apge_src/engine/modules` (kopie modulu); měněné soubory kopíruj do **obou**: `modules/apge/` a
`/home/claude/apge_src/tools/engine_build/apge_native/module/`.

```bash
# Windows editor (nasazovaný APGE.exe)
scons -j2 platform=windows use_mingw=yes target=editor production=no debug_symbols=no scu_build=yes winrt=no \
  angle=no d3d12=no accesskit=no module_openxr_enabled=no module_text_server_adv_enabled=no \
  module_text_server_fb_enabled=yes module_mono_enabled=no module_webrtc_enabled=no module_theora_enabled=no \
  custom_modules=/home/claude/apge_src/engine/modules
# Linux editor (testy, snímky): stejné volby, platform=linuxbsd (bez use_mingw/winrt/angle/d3d12)
# spuštění: xvfb-run -a -s "-screen 0 1600x900x24" bin/godot.linuxbsd.editor.x86_64 -e --path P --rendering-driver opengl3
```

Postup změny: upravit zdroj na PC (nebo v cloudu a zapsat zpět na PC) → vygenerovat `gen_*.py` (u GDScript
nástrojů) → testy → build → nasazení → docs → **vydání**.

---

## 7. Nasazení na PC (dev exe)

```bash
xz -T2 -6 -c bin/godot.windows.editor.x86_64.exe > /tmp/apgeN.xz
split -b 20m /tmp/apgeN.xz /mnt/user-data/outputs/exeparts/apgeN.xz.part   # → device_commit_files do temp\exepartsN\
# na PC (device_bash):
cat temp/exepartsN/apgeN.xz.part* | xz -d > APGE_novy.exe && md5sum APGE_novy.exe && mv -f APGE_novy.exe APGE.exe
mv temp/exepartsN temp/_to_delete/
printf '<verze>' > apge_version.txt
```

**Od 2026-12-18 (pokyn uživatele): nové verze jen na GitHub, APGE.exe na PC nenahrávat – aktualizuje se sám přes update.** Zdroj a docs na PC srovnat, až bude přístup.

Číslo N roste (poslední použité: 87 (PC), GitHub 2026.12.125; ADR poslední 583; před buildem vydání nastavit module/apge_release_version.gen.h).

---

## 8. Testy

- GDScript nástroje: na PC v sandboxu `cd $HOME/klaytest && xvfb-run -a … Godot … --path . --rendering-driver opengl3
  -s res://tests/<nástroj>/<test>.gd [-- --shot /tmp/x.png]`. Testy tisknou `… TEST: OK (0 chyb)`.
  Sady: klay_ui/sculpt/gizmo, pixel_core/ui/select/outline, brikk_core/ui/v2/v3, tools_hub, updater.
- C++: headless skripty v Linux buildu, snímky přes Xvfb (OpenGL/lavapipe). GPU v cloudu není → výkon ověřuje uživatel.

---

## 9. Verze, vydání a aktualizace (DŮLEŽITÉ)

**Pravidlo uživatele (1. 12. 2026): po každém nasazení nového APGE.exe se automaticky zveřejní nová verze na GitHubu.**

- Verze: `RRRR.MM.N` (např. `2026.12.2`), tag `vRRRR.MM.N`. Nové číslo = +1 v N (nový měsíc → N=1).
- Engine zná svou verzi ze souboru `apge_version.txt` vedle exe (instalace i dev PC).
- **Nabídka ve výběru projektů (ADR-308)**: nativní `APGEUpdater` po startu zjistí poslední vydání; okno
  Update Now / Later / Skip This Version; Update Now stáhne, vymění exe a spustí novou verzi.
- **Aktualizace v enginu**: karta Tools → „Check for updates“ (`tools_hub/core/th_updater.gd`): GitHub API
  `repos/eda9777cz-gif/apge/releases/latest` → asset `APGE-update.zip` (APGE.exe + apge_version.txt) → stáhne,
  běžící exe přejmenuje na `.old`, nové na místo, „Restart now“. Kontrola sama max. 1× denně. Bez reinstalace.
- **Instalátor**: NSIS, instalace pro uživatele do `%LOCALAPPDATA%\Programs\APGE` (bez admina, aby šla výměna exe),
  zástupci Plocha + Start, odinstalace v Aplikacích. Obsahuje jen engine. Nový projekt = jen `project.godot`,
  `icon.svg`, `.editorconfig`.
- **Postup vydání** → `docs/RELEASING.md`.

---

## 10. Dokumentace – jak ji udržovat

- Hlavní dokument `docs/APGE.md` na PC (a artefakt Claude Docs, pokud jsou nástroje): sekce 7 (otevřené body,
  první řádek „Poslední úprava …“) přepisovat; hotové → sekce 8 jedním řádkem; opravy → sekce 9.
- Každá větší změna = nové **ADR** na konec `docs/DECISIONS.md` (číslo +1; poslední 307).
- Při každém vydání aktualizuj zrcadlo v tomto repu (`docs/project/`) a tuto příručku (sekce 11).

---

## 11. Aktuální stav (1. 12. 2026)

Nedávné kroky (podrobnosti v DECISIONS):
- **ADR-303** Klay sculpt · **ADR-304** Nanite-like LOD + HLOD · **ADR-305** Brikk textury/okna/schody/nábytek,
  Pixel Studio výběr barev a barevný sloupec jako Aseprite, knihovna Tools.
- **ADR-306** lišta (poslední nástroj vpravo od Tools), Megascans samostatně, hra v samostatném okně, terén jako
  Unreal Landscape (předvolby, HUD, skrytí panelů), pokládání objektů (krok otočení, přichycení na objekty, sklon,
  mřížka, oblíbené), instalátor a aktualizace z GitHubu.
- **ADR-307** Pixel Studio Outline (Shift+O), Brikk: části zdí (oblast, pás, štětec), dekály/nápisy/cedule, střechy
  libovolného tvaru (11 předvoleb, hrany po jedné, L/T/U půdorysy), místnosti z mnohoúhelníku/kruhu; Brikk pohled
  v plné kvalitě (bez mesh LOD). Vydání 2026.12.2.
- **ADR-308** nabídka aktualizace hned ve výběru projektů (stáhne, nainstaluje, spustí novou verzi). Vydání 2026.12.3.
- **ADR-309** Landscape vždy přes celé okno + tlačítko Nodes / Tab; oprava pádů Brikku (panely se přestavují až po signálu);
  log editoru `user://logs/editor.log` (výpis pádů → `%APPDATA%\Godot\app_userdata\<projekt>\logs\`).
- **ADR-310** multiplayer: uzly APGENetworkSync / SpawnPoint / Spawner / Menu / Events (kategorie Multiplayer, ikony),
  Project Settings › Multiplayer s Quick start. Vydání 2026.12.4.
- **ADR-311** doky se po studiích vracejí (sdílené počítadlo v `APGEStudioFocus`); Brikk: střechy kreslené na výšce zdí,
  klik = střecha nad místností, přichycení rohů, export budovy .tscn/.glb.
- **ADR-312** Story: runtime `APGEStory` + uzly APGENPC / APGETriggerZone / APGEQuestTarget (kategorie Story),
  styly dialogů (titulky, caption box…), cíl na obrazovce; karta Story (`apge_native/story/`, `gen_story.py`,
  `module/apge_story_files.gen.h`) – questy, scénář + graf dialogů, Play from here, Bake navigation. Vydání 2026.12.5.
- **ADR-313** Retro FX (`APGERetroFX`): postprocess PS1/VHS/CRT + PS1 geometrie ve StandardMaterial3D (patch
  `scene/resources/material.cpp` v `apply_apge_native.py`, globální parametry `apge_ps1_*`).
- **ADR-314** Sky (`apge_native/sky/`, `gen_sky.py`, `APGESkyBaker`): obloha z APGE atmosféry → panorama PNG + Sky.
  Vydání 2026.12.6. ADR-315 hudba na pozadí ve Story (vydání 2026.12.7). ADR-316 Brikk díly z Klay, ADR-317 malování v Klay (vydání 2026.12.8). ADR-318 Cutscenes (`apge_native/cutscene/`, `gen_cutscene.py`, runtime `APGECutscenes`; vydání 2026.12.9). ADR-319 Klay postavy, kostra a animace (`klay/core/klay_character.gd`, `klay_anim.gd`, `klay/ui/klay_anim_panel.gd`, test `tests/klay/klay_anim_test.gd`; vydání 2026.12.10). ADR-320 hráč a NPC: `native_logic` + šablony skriptů „full code“ (`apge_native/script_templates/`, kopíruje je `apply_apge_native.py`, `template_builders.py` přes `String::utf8`; test `tests/tools/scripted_logic_test.gd`; vydání 2026.12.11). ADR-321 knihovna budov Brikku (`res://buildings`), srovnání terénu pod objektem, oprava kolečka, Shift 8× (patch `view_3d_controller.cpp`), obálky Tools z `apge_native/gen_covers.py`; vydání 2026.12.12). ADR-322 obálky Tools z obrázků (`cover_art/source/`, `compose_covers.py`, JPG v `tools_hub/covers/`); vydání 2026.12.13. ADR-323 Cutscenes: let volné kamery náhledu (pravé tlačítko + WASD, Q/E, Shift 3×, kolečko = rychlost; `cutscene/ui/cs_screen.gd`); vydání 2026.12.14 (celý Windows build v nové session trval 46 min). ADR-324 Cutscenes: dráha kamery z klíčů, nahrání letu, kreslení trasy shora, UI jako Unreal Sequencer (`cutscene/ui/cs_view.gd`, `cs_topview.gd`, `cs_timeline.gd`, `cs_style.gd`; runtime režim `path`, `APGECutscenes.evaluate_path`; testy `tests/cutscene/cs_path_test.gd`, `cs_fly_test.gd`; snímky UI z Linux buildu s X11 přes `xvfb-run` + lavapipe); vydání 2026.12.15. ADR-325 Pixel Studio: Ctrl/Shift přidá oblast výběru, pravé tlačítko/Alt ubírá, nový sprite Custom podle výběru (`pixel/ui/px_tools.gd`, `px_home.gd`; test `tests/pixel/pixel_select_test.gd`); vydání 2026.12.16. ADR-326 Klay: lineární posun gizmem (`klay/ui/klay_viewport.gd` `_axis_amount`); nasazeno jako 2026.12.17, vydáno až s 2026.12.18. ADR-327 Particles – karta na efekty částic (`apge_native/particles/` core: `pt_effect.gd` moduly, `pt_library.gd` 32 předloh, `pt_builder.gd` stavba GPUParticles3D/2D + uložení .tscn, `pt_sprites.gd`; ui: `pt_screen.gd`; `gen_particles.py` → `module/apge_particles_files.gen.h`; C++ `apge_particles_editor.{h,cpp}` a runtime `apge_particles.{h,cpp}` = `APGEParticles.spawn`; test `tests/particles/particles_test.gd`); vydání 2026.12.18. ADR-328 UI Theme – karta „UI Theme“ (`apge_native/ui_theme/` core/ui/runtime – runtime skripty předloh se při „Add to project“ kopírují do `res://ui/scripts`; `gen_ui_theme.py` → `module/apge_ui_theme_files.gen.h`; C++ `apge_ui_theme_editor.{h,cpp}` = `APGEUIThemeEditorPlugin`; motiv `res://ui/theme.tres` jako `gui/theme/custom`; obálka `cover_art/source/ui_theme.jpg` → `tools_hub/covers/ui_theme_*.jpg`; test `tests/ui_theme/ui_theme_test.gd`). ADR-329 zvířata – C++ `module/apge_animal.{h,cpp}` (APGEAnimal, APGEAnimalProfile se 14 předlohami, APGEFoodChain, APGEAnimalSpawnEntry, APGEAnimalSpawner); mozky ve vestavěném GDScriptu `apge_native/animals/runtime/animal_brain.gd` a `spawner_brain.gd` → `gen_animals.py` = `module/apge_animal_files.gen.h` + šablona `script_templates/APGEAnimal/full_animal.gd` („APGE Animal – full code“); engine mozek zkompiluje a připojí k uzlu bez skriptu. Food Chain – `apge_native/food_chain/` (core/ui/icons), `gen_food_chain.py` → `module/apge_food_chain_files.gen.h`, C++ `apge_food_chain_editor.{h,cpp}` = `APGEFoodChainEditorPlugin`, obálka `cover_art/source/food_chain.jpg`; test `tests/animals/animals_runtime_test.gd` (potřebuje build APGE, ne stock Godot). ADR-328 a 329 nasazeny jako 2026.12.19 (N=35). ADR-330 vozidla – C++ `module/apge_vehicle.{h,cpp}` (APGEVehicleProfile s 12 předlohami a `get_schema()`, APGEVehicle, APGETrafficSpawner), `APGETerrain.get_stream_roads` (`apge_terrain_features` `gather_roads`); mozky `apge_native/vehicles/runtime/vehicle_brain.gd` a `traffic_brain.gd` → `gen_vehicles.py` = `module/apge_vehicle_files.gen.h` + šablona `script_templates/APGEVehicle/full_vehicle.gd` + karta Vehicles `module/apge_vehicles_tool_files.gen.h` (`vehicles/ui/vh_screen.gd`, `vehicles/core/vh_body.gd`, C++ `apge_vehicles_editor.{h,cpp}`); Klay › Car (`klay_document.gd` šablona „car“, `klay_builder.gd` `part_groups` = díly wheel/door/headlight… jako samostatné uzly; po změně Klay spustit `gen_klay.py`); záznam Tools + obálky `vehicles_*.jpg` (po změně registru spustit `gen_tools.py`); testy `tests/vehicles/vehicles_runtime_test.gd`, `klay_car_test.gd`, `vehicles_tool_test.gd` (build APGE s X11, projekt s kopiemi `vehicles/` jako `res://vehicles_tool` a `klay/` jako `res://addons/apge_klay`; testy krokovat v `_physics_process`, ne `_process` – pod lavapipe připadá na snímek víc fyzikálních kroků). Vydání 2026.12.20 (N=36) zahrnuje ADR-328 až 330. Sekce pro dokumentaci začátečníků: `docs/ZACATECNICI_doplneni_ADR328-330.md` (dokument pro začátečníky je na druhém účtu uživatele). ADR-331 knihovna Tools: mřížka vyplní šířku (`tools_hub/ui/th_screen.gd` `_layout_grid`; test `tests/tools_hub/tools_hub_test.gd`); vydání 2026.12.21. ADR-332 Megascans – karta v GDScriptu (`apge_native/megascans/ui/ms_screen.gd`, `gen_megascans.py` → `module/apge_megascans_tool_files.gen.h`, C++ `apge_megascans_editor.{h,cpp}`; záložky Source / Project, 3D náhled, přes celé okno; test `tests/megascans/megascans_tool_test.gd` vytváří syntetický Bridge export); vydání 2026.12.22 (N=38). ADR-333 okluze a face culling bez nastavování (`module/apge_lod.cpp` `_add_occluder`, `_fix_backface`, `_surface_closed`; patche `scene_tree.cpp` a `editor_settings.cpp` v `apply_apge_native.py`; test `tests/tools/occlusion_test.gd`). ADR-334 Megascans OBJ/.mtl/jméno/ZIP do Koše (`apge_megascans.cpp` `_load_obj`, `_mtl_maps`; `megascans/ui/ms_screen.gd`); vydání 2026.12.24 (N=40). ADR-335 Megascans materiály po plochách (kůra / listí; `mtl_maps_by_material`, `surface_keys`); vydání 2026.12.25 (N=41). ADR-336 Materials fáze 1 (C++ `apge_texture_tools`, `apge_native/materials/` core/ui, `gen_materials.py`, `apge_materials_editor`; Brikk `_pick_from_materials`; testy `tests/materials/`); vydání 2026.12.26 (N=42). ADR-337 Megascans vnořené ZIPy, .dds/.ktx/.hdr, výpis balíčku v logu (`_unzip_inner`); vydání 2026.12.27 (N=43). ADR-338 Curved Silhouette POM (patche `material.{h,cpp}` a `light_3d.cpp` v `apply_apge_native.py`, globál `apge_sun_dir` v `apge_globals.cpp`, Materials sekce Relief, terén `relief_depth`; test `tests/tools/pom_test.gd`); vydání 2026.12.28 (N=44). ADR-339 paralelní načítání závislostí scény (`ResourceLoader::load_parallel` v `apply_apge_native.py`, `main.cpp` + `scene_tree.cpp`; test `tests/tools/parallel_test.gd`); vydání 2026.12.29 (N=45). ADR-340 Bake Lighting (`module/apge_bake_lighting.{h,cpp}`, tlačítko v `CONTAINER_SPATIAL_EDITOR_MENU`; test `tests/tools/bake_test.gd`); vydání 2026.12.30 (N=46). ADR-341 Materials SSS / průsvitnost / refrakce (`materials/core/mt_material.gd`, `mt_shader.gd`, `ui/mt_screen.gd`; test `tests/materials/sss_test.gd`); vydání 2026.12.31 (N=47). ADR-342 Materials interior mapping (`mt_shader.gd` `interior_room`; test `tests/materials/interior_test.gd`); vydání 2026.12.32 (N=48). ADR-343 environment probe v Bake Lighting (`ensure_probe`); vydání 2026.12.33 (N=49). ADR-344 decaly (Klay `stamp_decal` + nástroj Decal; Brikk `BkDecals.bake` + detail vrstva zdí; `module/apge_decal_library.{h,cpp}` dok Decals + patch `node_3d_editor_plugin` v `apply_apge_native.py`; testy `tests/klay/klay_decal_test.gd`, `tests/brikk/brikk_decal_bake_test.gd`, `tests/tools/decal_library_test.gd`; po změně Klay / Brikk spustit `gen_klay.py` / `gen_brikk.py`); vydání 2026.12.34 (N=50). ADR-345 DDGI (`module/apge_ddgi_shaders.h`, `apge_rt.{h,cpp}` `_ddgi_*`; nové pole Environment v `apge_environment_fields.gen.h` – generátor chybí, upravovat skriptem a doplnit `systems/scenes/scene_node_types.gd`; RT jde zkoušet v cloudu na lavapipe – `RenderingDevice.has_feature(12)` = RT pipeline; test `tests/tools/ddgi_test.gd`); vydání 2026.12.35 (N=51). ADR-346 generátor světa fáze A (`apge_world_generator` biomy / `make_preview` / `apply_biomes`; terén `biome_layers` / `biome_tints`; `apge_native/worldgen/ui/` + `gen_worldgen.py`; sekce World › Generate world; testy `tests/world/`); vydání 2026.12.36 (N=52). ADR-347 fáze B (`APGETerrain` `biome_climate` / `biome_water` / `sample_biome_climate`, `APGEWeatherModel::sample_local`; oprava `landuse_class_at` > 14 a `_world_origin`; test `tests/world/biome_climate_test.gd`); vydáno spolu s ADR-346. ADR-348 fáze C (`apge_voxel_world.{h,cpp}`: `APGEVoxel::perlin3` / `surface_nets` / `.vxm`, `APGETerrainVoxels`; generátor `floating_islands`, `caves`, vstupy = landuse třída 15; test `tests/world/voxel_world_test.gd`), vydání 2026.12.37 (N=53). ADR-349 Klay (`mesh_merge_faces`, `face_axes` / `mesh_reproject_uv`, `apply_image_meters`; export ukládá .klay; test `tests/klay/klay_merge_tile_test.gd`) a ADR-350 Materials (`APGETextureTools.even_lighting` / `make_seamless_cut` / `height_from_photo`; test `tests/tools/photo_tools_test.gd`), vydání 2026.12.38 (N=54). ADR-351 silnice (`apge_road.{h,cpp}`: `APGERoadProfile`, `apge_build_road`; `APGEWorldPath` road_profile / road_markings, lišta značení; Terrain editor › Road: pruhy, čára, chodníky; test `tests/world/road_test.gd`), vydání 2026.12.39 (N=55). ADR-352 UI karty World (`we_theme()`, typové varianty APGECard / APGESection / APGEPrimaryButton / APGEToggle / APGENav; `wg_screen.gd` po kartách), vydání 2026.12.40 (N=56). ADR-353 Materials knihovna (`materials/core/mt_library.gd`; test `tests/tools/materials_library_test.gd`), vydání 2026.12.41 (N=57). ADR-354 Klay (`mesh_cut_zone`, `mesh_push`, `apply_image_meters` s volbami, panel textur `klay_textures.gd` pod pohledem; testy `klay_zone_test.gd`, `klay_tile2_test.gd`), vydání 2026.12.42 (N=58). ADR-355 export Klay s texturou uvnitř GLB (`_embed_textures_on_import`), vydání 2026.12.43 (N=59). ADR-356 Materials maže rovnou (`remove_tree`, odložené `_pending_delete.txt`), vydání 2026.12.44 (N=60). ADR-357 Pixel Studio menu na spritu, Tools police Experimental (`"experimental": true` v th_registry), vydání 2026.12.45 (N=61). ADR-358 užší pruh silnice v liště 3D, ADR-359 Place drží vlastní velikost / rotaci, vydání 2026.12.46 (N=62). ADR-360 Brikk textury / tilování / patra / budova z modelu (`bk_from_model.gd`) / promítané dekály, vydání 2026.12.47 (N=63). ADR-361 náhled prostředí / siluety Sky / World fullscreen / End with / výběr Pixel, vydání 2026.12.48 (N=64). ADR-362 Klay mazání modelů + přetažení textury, vydání 2026.12.49 (N=65). ADR-363 Klay T-spoje / Split / karta nástrojů, vydání 2026.12.50 (N=66). ADR-364 UI Theme kompletní (`ui_theme/runtime/components/` – `ui_comp.gd` styly / role / ikony tlačítek + 10 komponent; `ut_screen.gd` záložky Theme / Components / Input & access / Library, lišta Test, tažení HUD; `UtTemplates.install_components`; testy `tests/ui_theme/ui_theme_test.gd`, `ui_theme_v2_test.gd` – projekt s `ui_theme` jako `res://addons/apge_ui_theme`), vydání 2026.12.51 (N=67). ADR-365 UI Theme čistý vzhled komponent (výchozí hodnoty `ui_comp.gd`, role `@scrim`, `UiComp.shadow_string`), vydání 2026.12.52 (N=68). ADR-366 Materials fáze 2 – vlastní vrstvy terénu (`module/apge_terrain_layer.{h,cpp}` = APGETerrainLayer + APGETerrainLayerArrays, `APGETerrainData.layer_ctrl`, shader terénu `custom_*`, Landscape TOOL_PAINT_CUSTOM 100–127 v `apge_terrain_editor.cpp`, Materials `mt_screen.gd` sekce Custom layers + `mt_material.gd` `make_terrain_layer`; po změně Materials spustit `gen_materials.py`; test `tests/materials/terrain_layers_test.gd` – projekt s `materials/` jako `res://addons/apge_materials`), vydání 2026.12.53 (N=69). ADR-367 Brikk Sculpt bloky (`brikk/core/bk_building.gd` `blocks`, `bk_builder.gd` `_block`, `ui/bk_screen.gd` nástroj sculpt; test `tests/brikk/brikk_sculpt_test.gd`); nasazeno jako 2026.12.54 (N=70). ADR-368 Landscape moderně (`apge_terrain_editor.cpp`: `_style_panel`, `_make_collapsible`, `brush_falloff_shape`, `_mode_tools`) + Brikk živý náhled tahu (`bk_view.gd` `begin_live_block`); nasazeno jako 2026.12.55 (N=71). ADR-369 vítr ve StandardMaterial3D (patch `material.{h,cpp}` v `apply_apge_native.py`, `FLAG_APGE_WIND`) + tráva z karet (`apge_grass.{h,cpp}` `card_mode` / atlas / `species_weights`, uzel `APGEGrassPatch`; Scatter přijme `APGEGrassLayer`; test `tests/vegetation/wind_grass_test.gd`); nasazeno jako 2026.12.56 (N=72). ADR-370 Materials: cache náhledů (`mt_screen.gd` `_thumb` / `_process`, `user://apge_material_thumbs`) + okno From photo (`mt_rectify.gd`: zoom, lupa, mřížka vzoru, Cut / Blend, Even lighting, náhled dlaždic; test `tests/materials/rectify_test.gd`); nasazeno jako 2026.12.57 (N=73). ADR-371 Materials: náhledy přes `EditorResourcePreview`, seznam mazání `user://apge_materials_pending_delete.txt`, From photo `open()` (okno na obrazovku, pravý panel v posuvníku); 2026.12.58 (N=74) – engine běžel, proto `APGE_novy.exe` + `APGE_aktualizovat.bat` v kořeni. ADR-372 pád po exportu z Klay = `APGETerrainEditorPlugin` ghost / kurzor přes ObjectID (`_drop_dead_nodes`), nový `height_from_photo`; 2026.12.59 (N=75). Tip k pádům: crash log je v `%APPDATA%/Godot/app_userdata/<projekt>/logs/editor.log`; adresy `main+X` přeložit přes exe slinkovaný bez `-s` (SConstruct ř. 884 dočasně `pass`, jen relink ~1 min) a `x86_64-w64-mingw32-nm -C` + nejbližší nižší symbol. ADR-373 ikony editoru (`icons_apge/`, `gen_apge_icons.py`, `module/apge_editor_icons.cpp`, háček v `editor_icons.cpp`; postup zpracování listů z Gemini v `tools/icon_pipeline/` v cloudu); 2026.12.60 (N=76). ADR-374 vzhled UE5 (preset APGE v `editor_theme_manager.cpp`, vynucený přes `interface/theme/apge_ue5_applied`) + `module/apge_status_bar.cpp` (Content Drawer, Cmd; `EditorBottomPanel::get_status_hbox`); ADR-375 prohlížeč obsahu `content_browser/ui/cb_browser.gd` + `gen_content_browser.py` + `module/apge_content_browser.cpp`; 2026.12.61 (N=77). ADR-376 FileSystem vypnutý v `editor_node.cpp`, háček `apge_after_docks_loaded` v `editor_dock_manager.cpp`, `FileSystemDock::apge_*` + `APGEFileMenu` (nabídka FileSystemu pro GDScript); 2026.12.62 (N=78). ADR-377 Pixel Studio (`px_canvas.gd` mravenci / pozadí, `px_tools.gd` Shading, `px_palette_view.gd` Shift+klik rampa; test `tests/pixel/shading_test.gd`); 2026.12.63 (N=79). ADR-378 šachovnice podle zoomu (`px_canvas.gd` `CHECKER_MIN_SCREEN`); 2026.12.64 (N=80). ADR-379 / 380 Pixel Studio jako Aseprite (fáze 1 `core/px_fx.gd` + transformace v `px_tools.gd` / `px_canvas.gd`; fáze 2 inkousty a nástroje; testy `tests/pixel/transform_fx_test.gd`, `tools2_test.gd`, `text_test.gd`); 2026.12.65 (N=81), 2026.12.66 (N=82). ADR-379–381 Pixel Studio jako Aseprite: fáze 1 transformace a úpravy (2026.12.65), fáze 2 nástroje a inkousty (2026.12.66), fáze 3 tilemapy, slices, Tiled mode, Preview, import sprite sheetu (2026.12.67); zbývá fáze 4 zkratky. ADR-382 nové ikony Pixel Studia (2026.12.68). ADR-383 čistší rozložení Pixel Studia (2026.12.69). ADR-384 pixel-art vzhled Pixel Studia + písmo Minecraft (2026.12.70; licence písma ověřit před vydáním). ADR-373–386 vydány na GitHub (2026.12.71, ADR-387–388 jako 2026.12.72) (uživatel 8. 12.: nové verze stačí vydávat na GitHub, aktualizace v enginu přes Tools › Check for updates). **ADR-367 až 372 vydány jako 2026.12.59 – čeká na pokyn uživatele** (pak vydat poslední exe jako jednu verzi). **Další:** voda Fluid Flux – **odložena uživatelem 5. 12.** (rozsah zvolen: simulace kolem kamery, déšť / vypařování, pěna, kaustiky, mokré okraje; viz APGE.md sekce 7); DDGI (ADR-345) čeká na test uživatele na RTX; opravy chyb z GUI testů; návrh **APGE Voxel** (volba renderu při zakládání projektu, mikrovoxely) jen jako dokumentace `docs/NAVRH_Voxel.md`, prototyp mimo build v `apge_native/_drafts/voxel_adr367/`. Grafické efekty, GI a RT odlesky jsou hotové (ADR-338 až 345). Pozor: před nasazením zkontroluj `apge_version.txt` a změny v `apge_native/` od posledního sestavení – jiná session mohla mezitím vydat verzi (tak se stalo s ADR-323/324). Pozn.: v cloudu jde testovat Vulkan přes lavapipe (`apt-get install mesa-vulkan-drivers`,
  `VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json`, `--rendering-driver vulkan`) – atmosféra/mraky v OpenGL nejsou.

Otevřené / čeká na uživatele: GUI ověření většiny ADR-240+ na Windows/GPU; další funkce hráče; Megascans povrch
jako vrstva terénu; přepis zbývajících GDScript systémů do C++ (viz `docs/project/APGE.md` sekce 7).
