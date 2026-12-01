# Jak spustit

## Požadavky
- Godot **4.7.2-stable** (standardní build, ne .NET)

## Spuštění
1. **Vývojová verze:** zástupce `APGE - vyvoj.lnk` (spustí `APGE.exe --path <složka repozitáře>`) – otevře
   správce projektů APGE. Pracovní soubory se čtou přímo ze složky repozitáře.
2. **Přenositelná verze:** `dist/APGE/APGE.exe` (+ `APGE.pck`). Balík obnovíš příkazem
   `APGE.exe --headless --path . --export-pack "Windows Desktop" dist/APGE/APGE.pck`.
3. V editoru projektu **F5** spustí hlavní scénu projektu, **F6** aktuální scénu, **F8** běh zastaví.

## Editor mapy
Uzel **Svět** ve scéně projektu, nebo otevřít `res://editor/map_editor.tscn` a **F6**. Exportovaná hra:
`APGE.exe -- --map-editor`. Ovládání a formát dat: `docs/MAP_EDITOR.md` (v editoru F1).
Testy: `godot --headless --path . res://tests/tools/map_editor_tests.tscn`; snímky:
`xvfb-run -s "-screen 0 1920x1080x24" godot --path . --rendering-driver opengl3 res://tests/tools/map_editor_preview.tscn -- --out /tmp/snimky`.

## Kontrola projektu
```
godot --headless --path . --import   # jen poprvé / po přidání class_name (vytvoří cache tříd)
godot --headless --path . --quit
```
Musí proběhnout bez chyb a warningů z našeho kódu.

Automatické kontroly (běží i v cloudové session, Godot 4.7.2 headless):
```
godot --headless --path . res://tests/tools/check_scripts.tscn     # všechny skripty se přeloží
godot --headless --path . res://tests/tools/spec_tests.tscn         # BuildingSpec v2 (+ "-- --bulk" = všechny budovy)
python -m pytest tools/building_studio/tests tools/geo_pipeline/tests
```
Snímky z pohledů (vizuální kontrola i bez editoru; v cloudu přes Xvfb):
```
godot --path . res://tests/tools/screenshot.tscn -- --out C:/snimky --view jih:0,1.7,28:5,8,-50 --wait 20 --settle 5
```
Pohled `nazev:x,y,z:tx,ty,tz` = kamera a bod, kam se dívá (lokální souřadnice, y nad terénem).
Warningy statického typování vypisuje jen editor (Output / Debugger → Errors) nebo Godot LSP; v cloudu je
kontroluje skript nad LSP (`godot --headless --editor --lsp-port …`).

## Geo pipeline
_(fáze 2)_

## Testovací scéna terénu (`tests/scenes/terrain_test.tscn`)
Otevři scénu a spusť **F6** (Run Current Scene). Terén jsou **syntetické** kopce (ne Benešov) – test streamingu, LOD, kolizí.
- **F3** = debug overlay (FPS, pozice, S-JTSK, chunk, počty chunků, draw calls).
- Ve scéně se chodí normálně; pro rychlé testování streamingu zvyš dočasně `sprint_speed` v `data/definitions/player/player_movement_config.tres`.

## Testovací scéna budov (`tests/scenes/buildings_test.tscn`)
Otevři a spusť **F6**. Syntetické půdorysy (ne Benešov): rodinný dům se sedlovou střechou (před tebou), vila s valbovou, činžák ve tvaru L, panelák, garáž, pětiúhelníkový obchod, otočený dům, kůlna, L s valbou (→ fallback plochá).
Do budov se vchází dveřmi (F). Okna jsou zasklená (neprůchozí). Patra zatím nejsou přístupná (interiéry TODO).

## Náhled skutečného Benešova (`tests/scenes/benesov_preview.tscn`)
Otevři a **F6**. Spawn na náměstí Míru; kolem se streamují skutečné budovy z RÚIAN (F3 ukazuje počty a S-JTSK souřadnice).
Skutečný terén z DMR 5G, mapa využití území, budovy s výškami z nDSM, silnice s chodníky, železnice, potoky a hladina Ploučnice (ve vodě se hráč brodí – je pomalejší), stromy z výškopisu, lampy, auta, lavičky, ploty zahrad.

## Geo pipeline – spuštění
```
python tools/geo_pipeline/build_world.py --config tools/geo_pipeline/config.yaml
```
Na PC: `pip install -r tools/geo_pipeline/requirements.txt` (Python 3.11+). Stáhne data ČÚZK, zpracuje je a vytvoří `data/processed/` + `preview_map.png`.

## Celý okres / kraj (režim regionů)
Zpracuje velké území po čtvercích 4,1 km se společným počátkem v Benešově – svět je jeden souvislý.
Hra si sama načte, co je hotové (`data/processed/regions/index.json`); bez něj použije starý `data/processed/`.

Potřeba: Python 3.11+ z python.org (při instalaci zaškrtnout „Add to PATH“).
Spuštění: dvojklik na `tools\geo_pipeline\run_region.bat`. Poprvé si vytvoří prostředí Pythonu v `%USERPROFILE%\zs-venv`
(mimo projekt, aby ho Godot neprocházel) a nainstaluje balíčky. Lze kdykoli zavřít/Ctrl+C a spustit znovu – pokračuje dalším nehotovým regionem.
- Z příkazové řádky s parametry: `tools\geo_pipeline\run_region.bat --list` (seznam regionů), `--only r0_0` (jeden region).
- Jiné území: `run_region.bat --area-type okres --area "Litoměřice"` nebo `--area-type kraj --area "Ústecký kraj"` (výchozí je v `config.yaml` → `region_mode`).
- Pořadí: od Benešova ven. Po každém regionu se smaže stažená surová data (`cleanup`), na disku zůstane ~60–120 MB hotových dat na region; během zpracování je potřeba ~3 GB volného místa navíc.
- Okres Děčín = 83 regionů.

## Volná kamera (Benešov, terén)
**F4** zapne letovou kameru: myš rozhlížení, **WASD** pohyb, **mezerník** nahoru, **Ctrl** dolů, **Shift** ×5, **kolečko** mění rychlost (2–400 m/s).
Terén a budovy se streamují kolem kamery. **F4** = zpět do hráče (na původní místo), **T** = hráč se přesune na zem pod kameru. F3 ukazuje polohu kamery i v S-JTSK.

## Building Studio – BuildingSpec v2 (Etapa B)
Hra čte budovy přes BuildingSpec v2 (`BuildingStreamer.use_building_spec`, výchozí zapnuto; vypnutím se vrátí
původní načítání). Bez souborů specifikací převádí staré záznamy za běhu – vzhled je stejný.
Nástroje Building Studia (`build_specs`, `ruian_extra`, `size_report`) potřebují jen Python 3.11+ bez dalších
balíčků (geo pipeline naopak potřebuje `zs-venv` s numpy, shapely, laspy…). Spouštěč:
```
tools\building_studio\run_studio.bat ruian_extra --probe
tools\building_studio\run_studio.bat build_specs
```
nebo přímo `python tools/building_studio/ruian_extra.py --probe`.
```
python tools/building_studio/build_specs.py              # L0 specifikace všech regionů → data/packs/specs_001.zip
python tools/building_studio/ruian_extra.py --probe      # které atributy RÚIAN jsou vyplněné → data/processed/ruian_probe.md
python tools/building_studio/ruian_extra.py --fetch      # stáhne je po regionech (pak znovu build_specs.py)
python tools/size_report.py                              # rozpočet velikosti (≤ 50 GB)
```
Ruční úpravy ve formátu specifikace: `data/overrides/buildings/RUIAN-<kód>.json` (README ve složce);
starý formát `data/overrides/*.json` platí dál.

