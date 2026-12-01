# Formát regionu APGE (verze 1)

> Veřejná specifikace dat, která streamuje nativní `APGETerrain` (`stream_source`). Nezávislá na zdroji dat:
> stejný formát vyrábí ČÚZK pipeline (`build_region.py`) i univerzální import (`import_world.py`, ADR-259).
> Kdokoli může napsat vlastní exportér (QGIS, Blender, jiný engine) – stačí dodržet tento dokument.

## 1. Svět a souřadnice

- **1 jednotka = 1 m. +X = východ, +Y = nahoru, +Z = jih (−Z = zeměpisný sever v počátku).**
- Lokální Y = nadmořská výška − výška počátku (`world.json` → `frame.origin_height_m`).
- Svět = složka s regiony a souborem `world.json` (rámec). Všechny regiony jednoho světa sdílejí rámec,
  velikost regionu a rozlišení terénu.
- Rámce (`world.json` → `frame.kind`):
  - `tmerc` – příčný Mercator (WGS84, k = 1) se středem v `origin_wgs84 [lon, lat]`; pro jakoukoli zemi.
  - `krovak` – EPSG:5514 posunutý do `origin_epsg5514` a otočený o konvergenci (svět Benešov Z, ČÚZK).
  Engine rámec nepotřebuje (pracuje jen v lokálních metrech); používají ho importéry a nástroje.

## 2. Mřížka

| Pojem | Velikost | Pojmenování |
| --- | --- | --- |
| Region | `region_size_m` (výchozí 4096 m, násobek 256) | složka `r<rx>_<rz>`, jádro = [rx·S, rz·S] … [(rx+1)·S, (rz+1)·S) |
| Buňka / chunk / dlaždice | 256 m | `[cx, cz]` = floor(x / 256), floor(z / 256) – globální, ne v rámci regionu |
| Okraj regionu | 300 m | data pro zarovnání a výpočty; dlaždice a prvky se zapisují jen pro jádro |

Prvek patří do regionu podle středu (budovy) nebo středu kusu v buňce (čáry). Když dva regiony nabídnou
stejnou dlaždici/buňku, platí první nalezený; duplicitní prvky se zahodí podle `id` / `source`.

## 3. Obsah složky regionu

```
r<rx>_<rz>/
  world_meta.json            povinné – metadata, hranice, landuse
  terrain/tiles.json         povinné – index dlaždic terénu
  terrain/*.r16pack|*.r16    povinné – výšky
  terrain/landuse_map.png    volitelné – třídy povrchu
  terrain/terrain_carve.bin  volitelné – koryta řek
  buildings/index.json + buildings_<cx>_<cz>.json   volitelné
  roads/roads.json           volitelné – silnice, železnice, vodní toky
  water/water_areas.json     volitelné – vodní plochy
  vegetation/trees.bin + trees_index.json           volitelné
  vegetation/grass_mask.png, vegetation/details.json volitelné – hustota trávy, drobnosti na zemi (ADR-260)
  vegetation/shrubs.json, props/props.json, props/streets.json, landmarks/landmarks.json   volitelné (ADR-258)
  .done                      značka hotového regionu (pro importéry; engine ji nečte)
```
Engine najde regiony sám: projde `stream_source` do hloubky 4 a vezme každou složku s `terrain/tiles.json`.
Složky začínající tečkou přeskočí (cache importérů).

### 3.1 `terrain/tiles.json`

```json
{"format": "r16_le_normalized", "tile_size_m": 256.0, "resolution_m": 1.0,
 "carve_file": "terrain_carve.bin",
 "tiles": [{"tile": [cx, cz], "file": "terrain_pack_0.r16pack", "offset": 0, "size_px": 257,
            "min_height": 83.4, "max_height": 168.1, "carve_offset": 0, "carve_segments": 3}]}
```
- `resolution_m` ∈ {0.5, 1, 2, 4}, stejné v celém světě. `size_px` = 256 / resolution + 1 (sdílená hrana se sousedem).
- Data dlaždice: `size_px²` × uint16 LE, řádek = Z (sever → jih), sloupec = X; vzorek [r, c] leží přesně v
  (cx·256 + c·res, cz·256 + r·res). Výška = `min_height + v / 65535 · (max_height − min_height)` (lokální Y).
- Více dlaždic může být za sebou v jednom souboru (`offset` v bajtech); chybějící dlaždice = bez terénu (moře, mimo data).
- `carve_*` (volitelné): úseky `[řádek, sloupec, počet]` (3× u16) a za nimi `počet` × u16 snížení v mm.

### 3.2 `world_meta.json` (pole, která čte engine)

```json
{"terrain": {"bounds_local": [x0, z0, x1, z1],
             "landuse_map": {"file": "terrain/landuse_map.png", "resolution_m": 2.0, "origin_local": [x0, z0]}},
 "region": {"core_local": [x0, z0, x1, z1]}}
```
`bounds_local` = jádro + okraj (podle něj se rozhoduje o načtení silnic a props). Ostatní pole jsou informativní
(`frame`, `sources` s atribucí licence, `stats`, počty vrstev).

### 3.3 `terrain/landuse_map.png`

8bit šedotónový PNG, pixel = třída (počátek `origin_local`, krok `resolution_m`, řádek = Z):

| 0 grass | 1 forest | 2 meadow | 3 farmland | 4 garden | 5 water | 6 asphalt | 7 gravel |
| --- | --- | --- | --- | --- | --- | --- | --- |
| **8 rail** | **9 urban** | **10 park** | **11 cemetery** | **12 scrub** | **13 parking** | **14 paving** | |

Používá ho shader terénu (povrch), tráva (hustota) a lesy (`landuse_classes`).

### 3.4 Budovy

`buildings/index.json`: `{"tile_size_m": 256, "chunks": [{"chunk": [cx, cz], "file": "buildings_cx_cz.json", "count": n}]}`
(bez indexu se berou všechny `buildings_*.json`). Soubor buňky: `{"chunk": [cx, cz], "buildings": [ … ]}`, budova:

| Pole | Povinné | Význam |
| --- | --- | --- |
| `id` | ano | jednoznačné ve světě (duplicity mezi regiony se zahodí) |
| `footprint` | ano | vnější obrys `[[x, z], …]` bez opakování prvního bodu |
| `holes` | ne | nádvoří: `[[[x, z], …], …]` – vnitřní kruhy (ADR-263); budova s dírami má plochou střechu |
| `min_height_m` | ne | spodek objemu nad `base_y` (převis, horní patra věže, ADR-264); stěny začínají tam, zespodu víko |
| `part_of` | ne | u části budovy (`building:part`) zdroj obrysu, ke kterému patří (informativní) |
| `base_y` | ano | výška podlahy (lokální Y) |
| `height_m` | ano | od `base_y` po nejvyšší bod (hřeben) |
| `terrain_min` | ne | nejnižší terén pod budovou – stěny jdou do `terrain_min − 0,4` |
| `levels` | ne | počet podlaží (okna, výchozí okap) |
| `eave_y` | ne | výška okapu u šikmé střechy (jinak max(levels·3, 0,55·výška)) |
| `roof_parts` | ne | `[{"corners": [[x, z] ×4], "shape": "gable"\|"hip"\|"flat", "ridge_along_first_edge": bool, "pitch_deg": f}]`; bez nich plochá střecha |
| `roof_color` | ne | `[r, g, b]` 0–1 |
| `entrance_dir` | ne | `[dx, dz]` směr od středu k nejbližší silnici – strana hlavního vchodu (ADR-275) |
| `entrances` | ne | vchody z dat: `[{"pos": [x, z] na obrysu, "kind": "main"\|"service"\|"garage", "width_m"?, "source"?}]` (ADR-275) |
| `archetype` | ne | `family_house`, `apartment`, `office`, `shop`, `industrial`, `garage`, `shed`, `default` – barva a okna |
| `style.kind` | ne | `masonry`, `panel`, `light` |

### 3.5 `roads/roads.json`

`{"tile_size_m": 256, "chunks": [{"chunk": [cx, cz], "lines": [ … ]}]}`. Čára leží celá v buňce `chunk`
(dlouhé čáry se dělí na hranicích buněk, koncové body navazují):

| Pole | Hodnoty |
| --- | --- |
| `category` | `road`, `rail`, `waterway` (vodní toky engine nekreslí – voda je v `water_areas`) |
| `type` | silnice: `primary` (hlavní), `street` / `residential` / `service` (ulice), `track` (polní), `path` / `footway` / `cycleway` (pěšina); železnice: `rail`, `siding` |
| `surface` | `asphalt`, jinak štěrk |
| `width_m` | šířka vozovky (1–30 m) |
| `points` | `[[x, y, z], …]` osa v lokálních metrech, `y` = povrch vozovky |
| `source` | identifikátor zdroje (duplicity) |

Terén pod silnicí má být zarovnaný ~3 cm pod `y` (importéry to dělají samy).

### 3.6 `water/water_areas.json`

`{"areas": [{"source": "…", "points": [[x, hladina_y, z], …], "level_fixed": bool, "sea": bool?}]}` – obrys plochy, Y = hladina
v daném bodě. Rozdíl hladin ≤ 0,25 m → rovná plocha (jezero), jinak svažitá (řeka). Terén uvnitř má být pod hladinou.
Plochy se stejným `source` se v enginu sloučí (první vyhrává) – plocha přes více regionů má ve všech stejný `source`,
naopak plochy oříznuté na jádro regionu (moře) potřebují `source` jedinečný na region.

### 3.7 Stromy

`trees.bin` = float32 LE po 6: `x, y, z, výška, poloměr koruny, typ`; typ: 0 listnáč, 1 jehličnan, +2 lesní strom.
Seřazeno po buňkách; `trees_index.json`: `{"file": "trees.bin", "stride_floats": 6, "chunks": [{"chunk": [cx, cz], "offset": i, "count": n}]}`
(`offset` ve stromech, ne v bajtech).

### 3.8 Tráva a drobnosti na zemi (ADR-260)

- `vegetation/grass_mask.png`: 8bit šedotónový PNG, hustota trávy 0–255 (0 = silnice, budovy, voda). Zapisuje se do
  `world_meta.json` → `vegetation.grass_mask {file, resolution_m, origin_local}` (stejná mřížka jako landuse).
  Vrstvy `APGEGrassLayer` s `use_grass_mask` jí násobí výskyt.
- `vegetation/details.json`: `{"tile_size_m": 256, "chunks": [{"chunk": [cx, cz], "items": [[model, x, y, z, yaw, měřítko], …]}]}`.
  Engine kreslí procedurální tvar podle předpony názvu modelu (`y` přepočítá z terénu):

| Předpona `model` | Tvar | Kolize |
| --- | --- | --- |
| `rock_large`, `stone_large`, `rock_tall` | balvan | ano |
| `rock*`, `stone*` | kámen | ne |
| `stump*`, `log*` | pařez, kláda | ano |
| `mushroom*` (`tan`, `Group`) | houby | ne |
| `plant_flat*`, `fern*` | kapradí | ne |
| `grass*` | trs trávy | ne |
| `flower*` (`yellow`, `purple`, `red`, jinak bílá) | květiny | ne |
| `tree_pine*`, `tree_cone*`, `tree_fir*` / `tree*` | semenáček jehličnanu / listnáče | ne |
| `plant_bush*`, `bush*`, `bramble*` | keřík | ne |

## 4. Minimální region

Stačí `world_meta.json` (může být `{}`), `terrain/tiles.json` a soubor dlaždic. Všechny ostatní vrstvy jsou volitelné
a engine bez nich prostě nic nevytvoří – tak jde kombinovat skutečný terén s ručně stavěným obsahem.

## 5. Zdroje dat (import_world.py)

| Data | Doporučený zdroj | Poznámka |
| --- | --- | --- |
| Terén celosvětově | Copernicus GLO-30 (30 m), SRTM 1″ | převzorkuje se kubicky; pro detail lepší národní lidar DMR |
| Terén národní | DMR 5G (CZ), DMR (SK), DGM 1 m (DE/AT), USGS 3DEP (US) … | jakýkoli GeoTIFF s CRS; víc zdrojů = priorita v pořadí |
| Budovy, silnice, voda, landuse, stromy | OpenStreetMap (Geofabrik .osm.pbf, Overpass) | licence ODbL – atribuce se zapíše do `world_meta.sources` |
| Ruční layout / jiný GIS | GeoJSON s vlastnostmi ve stylu OSM (WGS84 nebo lokální metry) | např. export z QGIS |
