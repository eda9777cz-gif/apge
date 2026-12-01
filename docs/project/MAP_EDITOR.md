# Editor mapy

> Rozhodnutí: ADR-116. Kód: `editor/` (nástroj), `world/edits/` (data úprav ve hře).
> Stav k 2026-11-16: **Etapa 1 hotová** (jádro, objekty, odebírání, loot, import modelů a kolize, mody).

## Co to je
Editor běží nad **stejným procedurálním světem jako hra** (`tests/scenes/benesov_preview.tscn`: terén, budovy,
silnice, voda, stromy, předměty). Nic z geodat nepřepisuje – ruční úpravy ukládá jako **vrstvy** (delta nad
procedurou, stejně jako overrides), takže přežijí nové zpracování dat pipeline.

Spuštění:
- hlavní menu → **Editor mapy**,
- v Godotu otevřít `res://editor/map_editor.tscn` a **F6**,
- exportovaná hra: `BenesovZ.exe -- --map-editor` (mod tools mimo Godot editor).

## Ovládání
| Co | Jak |
|---|---|
| Rozhlížení / let | pravé tlačítko + myš; s ním WASD, Q/E dolů/nahoru, Shift rychleji, kolečko = rychlost letu |
| Přiblížení | kolečko (k bodu pod kurzorem) |
| Posun / kroužení | prostřední tlačítko / Alt + levé |
| Nástroje | 1 Výběr · 2 Pokládání · 3 Štětec objektů · 4 Ploty a ohraničení · 5 Odebrání · 6 Loot budov · 7 Malování povrchu · 8 Budovy (posun/otočení) · 9 Úprava terénu · 0 Řeky a vodní plochy · − Silnice a mosty |
| Ploty | klik = bod · Enter / dvojklik = dokončit · C = uzavřít obrys · Backspace = zpět bod · Esc = zrušit |
| Gizmo (Výběr) | W posun · E otáčení · R měřítko · tažení objektu = posun po povrchu |
| Úpravy | Ctrl+Z / Ctrl+Y · Ctrl+S uložit · Del · Ctrl+D duplikovat · Ctrl+C / Ctrl+V · F zaměřit · End položit na povrch |
| Pokládání | R / Shift+kolečko otočit · Ctrl+kolečko měřítko |
| Štětce | Ctrl+kolečko velikost · Ctrl+tažení maže (štětec objektů) |
| Svět | Ctrl+G skok na souřadnice (lokálně i S-JTSK) · F1 nápověda · **F7 Interiérové studio** (budova pod kurzorem, [INTERIOR_STUDIO.md](INTERIOR_STUDIO.md)) |

Horní lišta: **Přichytit na objekty** (objekt dosedne na to, co je pod ním – střechy, nábytek, jiné objekty;
vypnuto = jen terén a silnice), **Podle sklonu**, **Mřížka** (0,1–5 m), **krok otáčení**.

## Nástroje (modulární)
Nástroj = skript odvozený od `MapEditorTool` (`editor/core/map_editor_tool.gd`) + řádek v
`data/definitions/map_editor/tools.json`. Dostane vstup nad 3D oknem, kreslí do `MapEditorOverlay`, má vlastní
panel nastavení a data mění jen přes `MapEditorContext` (`commit_objects`, `commit_removals`, `commit_loot`,
`commit_model`) – tím má automaticky krok zpět a přestavbu dotčených chunků.

| Nástroj | Soubor | Co dělá |
|---|---|---|
| Výběr a úpravy | `editor/tools/select_tool.gd` | klik/obdélník, gizmo posun/otáčení/měřítko, tažení po povrchu, kopírování |
| Pokládání | `place_tool.gd` | náhled u kurzoru, dosednutí na povrch, náhodné otočení/měřítko |
| Štětec objektů | `paint_objects_tool.gd` | rozsypání více modelů (hustota, rozestup, měřítko), mazání štětcem |
| Ploty a ohraničení | `fence_tool.gd` | lomená čára nebo uzavřený obrys oblasti; zvolený model (plot, zeď, zábradlí, zátaras…) se opakuje podél čáry, natáhne na délku úseku, dosedne na terén; volitelné sloupky v lomech; díly mají společnou skupinu (Ctrl+klik ve Výběru vybere celý plot) |
| Malování povrchu | `paint_texture_tool.gd` | 15 povrchů (tráva, louka, les, pole, asfalt, štěrk, dlažba, bahno…) po 2 m do mapy využití území; řídí texturu terénu, trávu, sníh a stromy parků; Ctrl = vrátit, Shift+klik = kapátko, filtr „nahrazovat jen“; uloženo v `paint/<x>_<z>.png` |
| Budovy | `building_tool.gd` | posun tažením a otočení (R) procedurální budovy podle ID z RÚIAN (`buildings.json`); budova se vygeneruje znovu na novém místě i s interiérem, výška se dorovná podle terénu |
| Úprava terénu | `terrain_tool.gd` | zvednout / snížit (Ctrl), vyrovnat na výšku (Shift+klik převezme výšku), vyhladit, vrátit původní; rozdíl výšek po 1 m v `terrain/<x>_<z>.bin`; terén i kolize se staví průběžně, tráva a stromy po tahu |
| Řeky a vodní plochy | `water_tool.gd` | nová řeka (osa + šířka), nová plocha (obrys), úprava obrysu existující vody (tažení vrcholů, Ctrl+klik přidá, Shift+klik smaže), odebrání; volitelně vykope koryto; hladina se dopočítá podle břehů; `water.json` |
| Silnice a mosty | `road_tool.gd` | nová ulice / silnice / cesta / pěšina / železnice osou, **most** = rovná mostovka mezi konci se zábradlím; posun celé silnice nebo mostu tažením (most drží výšku vůči břehům); úprava průběhu body; odebrání; `roads.json` (vlastní linie + klíče odebraných kusů z dat) |
| Odebrání | `erase_tool.gd` | odebrání stromů, lamp, aut, laviček, plotů… štětcem; celé budovy kliknutím; obnovení |
| Loot budov | `loot_tool.gd` | režim (procedurální / vyrabováno / jiná tabulka / násobek) + vlastní předměty |

## Modely a kolize
- Prohlížeč (záložka **Modely**): pojmenované venkovní předměty, nábytek z katalogu, všechny modely
  v `res://assets/models` a vlastní modely vrstev. Náhledy se vyrenderují a uloží do `user://map_editor/thumbs`.
- **Import vlastního modelu**: tlačítko **+ Import** v prohlížeči, menu Soubor → Importovat model, nebo
  **přetažení .glb/.gltf z disku do okna editoru**. Model se zkopíruje do vrstvy jako `.glb` a načítá se za běhu
  (GLTFDocument) – funguje i v exportu a v modech. Po uložení je rovnou zvolený k pokládání.
- **Úprava modelu a kolize** (pravé tlačítko na modelu nebo v Inspektoru): měřítko, natočení, posun počátku,
  povrch kroků, kolize: kvádr podle obálky, konvexní obal, přesná síť, vlastní kvádry (středy a rozměry), bez
  kolize. Platí pro objekty položené editorem; procedurální generátory zatím mají vlastní kolize (Etapa 2).

## Data
```
data/edits/<vrstva>/layer.json            název, verze
data/edits/<vrstva>/chunks/<x>_<z>.json   {objects: [...], removals: [...]} po chuncích 256 m
data/edits/<vrstva>/loot.json             {ID budovy: {mode, table, multiplier, items}}
data/edits/<vrstva>/models.json           {ID modelu: {name, category, file, scale, yaw_deg, offset, surface, collision}}
data/edits/<vrstva>/models/<id>.glb       vlastní modely (.gdignore – Godot je neimportuje)
data/edits/<vrstva>/interior.json         pravidla interiérů z Interiérového studia (ADR-117, INTERIOR_STUDIO.md)
```
Objekt: `{"uid", "asset" (res://…glb nebo model:<vrstva>/<id>), "t": [x,y,z], "r": [stupně], "s": [x,y,z] (v osách objektu), "collide", "group"?}`.
Odebrání: `{"kinds": ["tree", "lamp", …] ([] = vše), "at": [x, z], "r": m}` nebo `{"building": "RUIAN-…", "at", "r"}`.

Hra: `EditStreamer` (v `benesov_preview.tscn`) kreslí objekty po chuncích (MultiMesh na model, jedno těleso
kolize na chunk). Odebrání čtou `SiteOverrides.is_suppressed` (PropStreamer), `VegetationStreamer` (stromy)
a `BuildingStreamer` (budovy i vzdálené hmoty). Loot čte `ContainerComponent` → `LootGenerator.generate_edited`.
Vypínač: `WorldConfig.System.MAP_EDITS` (v editoru Zobrazení → Zobrazit úpravy).

Kde se ukládá: v Godot editoru přímo do `data/edits/` projektu; v exportu do `map_workspace/edits/` vedle .exe.

## Mody (editor mimo projekt)
1. Exportovaná hra spuštěná s `-- --map-editor` upravuje vrstvy v `map_workspace/`.
2. Soubor → **Exportovat vrstvu jako mod** → `<vrstva>.zip` (uvnitř `data/edits/<vrstva>/…`).
3. Do projektu: ZIP zkopírovat do `data/packs/` (hra ho připojí jako balíky regionů), nebo v editoru z projektu
   Soubor → **Importovat mod** (rozbalí do `data/edits/`). Mod z balíku je v editoru jen pro čtení (🔒).

## Rozšíření mapy
Svět → **Rozšířit mapu o nové území**: vybere se okres Ústeckého kraje (nebo celý kraj) a případně jen regiony
(`r1_0 …`) a editor spustí `tools/geo_pipeline/run_region.bat` (stejné procedurální zpracování z ČÚZK jako
dosud, běží v okně konzole, po přerušení pokračuje). Nové regiony se načtou po restartu editoru/hry.

## Plán dalších etap
- Hotovo (2026-11-16): malování povrchu, úprava terénu, řeky a vodní plochy, posun budov.
- Hotovo také: silnice a mosty.
- **Další:** přizpůsobení silnic a položených objektů upravenému terénu, vzdálený terén (LOD do 10 km) s úpravami,
  odebírání keřů a drobností ulic, silnice z dat jsou v datech rozdělené po chuncích (posun / odebrání mění jen kus
  v jednom chunku – dlouhou silnici je třeba upravit po kusech), mostovky z kroku infra (deck_poly) zatím nejdou posunout.
- **Etapa 4 – loot po kontejnerech a místnostech**, kontejnery z položených objektů (nábytek s lootem), přesun
  procedurálních objektů (převzetí do vrstvy), editor v běžící hře (přepnutí klávesou).
- Mapa celého území s mřížkou regionů v dialogu rozšíření (dnes výběr okresu a seznam ID).

## Převzetí procedurálních předmětů
Nástroj Výběr: klik na lampu, lavičku, koš, hydrant… (druhy z `exterior_models.json`) ji převezme do vrstvy
(odebere z generátoru a vloží jako objekt) – pak jde posouvat jako ostatní objekty. Auta a stromy zatím ne.
Mosty a silnice upravuje nástroj Silnice a mosty (klávesa −).

## Známá omezení (Etapa 1)
- Gizmo pracuje ve světových osách (ne v lokálních osách objektu).
- Odebrání neumí trávu, keře a drobnosti ulic (SceneryStreamer) – jen PropStreamer, stromy a budovy.
- Úprava kolize modelu z projektu neovlivní procedurální objekty (lampy, auta) – jen objekty z editoru.
- Položené objekty zatím nejsou kontejnery s lootem ani interaktivní (dveře, vypínače).
