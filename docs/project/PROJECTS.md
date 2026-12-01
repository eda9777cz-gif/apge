# Datové projekty a hub (ADR-118)

APGE (Arnie Production Game Engine) je jedna aplikace; **hra = datový projekt**.
Projekt je složka s manifestem a daty – vestavěný (`res://projects/<id>/`) nebo kdekoli na disku. Hub projektů je
první obrazovka aplikace: zakládá, otevírá a spouští projekty a jejich nástroje.

## Hub
- **Otevřít v Godotu** spustí původní editor pro vybraný `project.godot`. Přenositelná verze APGE si při prvním použití vyžádá cestu k editoru.
- **＋ Nový projekt** – název, složka (výchozí `projects/` v repozitáři, v exportu `Dokumenty/APGE Projects`),
  šablona:
  - **Prázdný projekt** (výchozí) – pouze `project.json`. Vytvoř kořen scény v doku Scéna a při prvním F5 vyber hlavní scénu. F8 za běhu vrací do editoru.
  - **Terénová šablona** – rovný nebo zvlněný travnatý region (0,5–8 km, výška, kopce, semínko) bez budov a cest.
    Vznikne hned, bez Pythonu; vše se staví v editoru mapy.
  - **Reálné území z geodat** – typ (obec, okres, kraj, k. ú.) a název z RÚIAN; vytvoří `pipeline/config.yaml`
    a nabídne spuštění geo pipeline (Windows: `run_region.bat --project <složka>`, desítky minut až hodiny).
- **Importovat** – existující `project.json` kdekoli na disku (zapamatuje se v `user://projects.json`).
- Detail projektu: náhled, území, počet regionů a km², vrstvy úprav, balíky; **▶ Hrát**, **🗺 Editor mapy**,
  **🛋 Interiérové studio**, **⛰ Generovat / rozšířit území**, **✎ Upravit** (název, popis, místo startu),
  **📁 Otevřít složku**. Dvojklik na projekt = Hrát.
- Z hry (hlavní menu → *Projekty (hub)*), editoru mapy (*Soubor → Zpět do hubu projektů*) a studia se vrací do hubu.
- Přepnutí na jiný projekt po načtení dat předchozího **restartuje aplikaci** (připojené balíky nejde odpojit).

Příkazová řádka (hub se přeskočí): `godot --path . -- --project <složka> --open play|map_editor|interior_studio`.
Starší `-- --map-editor` / `-- --interior-studio` fungují dál (s výchozím projektem nebo `--project`).

## Struktura projektu
```
<projekt>/project.json            {format, id, name, description, template, created, engine_version, world{source, area, spawn, …}}
<projekt>/icon.png                vlastní ikona, přednost před náhledem mapy a výchozí ikonou APGE
<projekt>/pipeline/config.yaml    konfigurace geo pipeline (šablona: tools/geo_pipeline/config.yaml)
<projekt>/data/processed/         výstup pipeline: regions/index.json, regions/<id>/… (nebo v balících)
<projekt>/data/packs/*.zip        balíky regionů a modů – vnitřní cesty data/processed/…, data/edits/…
<projekt>/data/edits/<vrstva>/    vrstvy editoru mapy, interior.json (Interiérové studio)
<projekt>/data/overrides/         ruční doladění míst (docs/OVERRIDES.md)
<projekt>/data/definitions/       přepisy základního obsahu enginu (stejná relativní cesta jako res://data/definitions)
<projekt>/data/raw, data/cache    stažená data a mezivýsledky pipeline (gitignore)
```

## Jak engine najde data
Kód používá **logické cesty** `res://data/…` beze změny; `ProjectManager.remap()` je při čtení přeloží:
1. soubor/složka existuje v aktivním projektu → cesta v projektu;
2. jinak, když existuje na logické cestě (obsah připojeného balíku, základní definice enginu) → logická cesta;
3. jinak cesta v projektu (pro nové soubory).

`res://data/definitions/` je **základní obsah enginu** sdílený všemi projekty; projekt přepíše libovolný soubor
tím, že ho položí na stejnou relativní cestu do svého `data/definitions/` (katalogy po souborech, např. typologie,
se slučují – soubor projektu nahradí soubor enginu se stejným jménem). Přepisy se čtou u obsahových katalogů
(nábytek, typologie, příroda, exteriér, okna, povrchy interiérů, archetypy budov, předměty, loot, sběr, demontáž,
moodles, interakce, nástroje editoru, sandbox). Konfigurace enginu v `.tres` načtené scénami (hráč, terén, téma UI,
`world_config.tres`) jsou zatím jen enginové.

Aktivní projekt: výslovně z hubu, jinak `--project`, jinak vestavěný `projects/benesov_z`.

## Python nástroje
`tools/zs_project.py` – kořen projektu z parametru (`--project`, `--root`, `--project-root`), proměnné `ZS_PROJECT`,
jinak `projects/benesov_z`. Pipeline (`build_region.py`, `build_world.py`, `pack_regions.py`, `patch_infra.py`,
`poi_points.py`), Street Studio a Building Studio píší do projektu. `build_region.py` bez `--config` vezme
`<projekt>/pipeline/config.yaml`, jinak šablonu enginu.

## Omezení (první etapa)
- Vlastní obrázky a modely projektu se čtou za běhu (GLB přes GLTFDocument); importované zdroje Godotu (`.tres`
  odkazující na textury) mimo res:// fungují jen s cestami do enginu.
- Uložené hry jsou zatím společné (`user://saves`), nejsou oddělené po projektech.
- Export: vestavěný projekt je v .pck jen pro čtení (úpravy do `map_workspace/` vedle .exe); externí projekty
  jsou zapisovatelné. Šablona „Reálné území“ potřebuje složku `tools/` (Python pipeline) vedle enginu.
- Vlastní herní logika projektu (skripty) zatím není – projekt mění data, ne kód.
