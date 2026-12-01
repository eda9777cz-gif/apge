# Building Studio – audit a návrh (Etapa A)

> Výstup etapy A podle `BUILDINGS_PROMPT.md` (§10). **Žádný kód**, jen audit stávajícího stavu, návrh
> architektury a rozhodnutí (ADR-024 až ADR-030 v `DECISIONS.md`). Další etapa (B) začne až po potvrzení
> uživatele a po odpovědích na otázky v §9 tohoto dokumentu.
> Stav k 2026-11-03.

---

## 1. Audit dat

### 1.1 Kde leží data Děčína a Verneřic
Svět je zpracovaný v režimu regionů (ADR-023) pro **okres Děčín**: 25 regionů po 4096 m, data jsou v
`data/packs/regions_001…047.zip` (≈ 1,08 GB, hra je připojí přes `RegionIndex.mount_packs`), index
v `data/processed/regions/index.json`. Starý jednoúzemní výstup `data/processed/buildings/` (Benešov, 1 761 budov)
se při existujícím indexu regionů **nenačítá** (fallback „legacy“) – je to mrtvá kopie.

| Místo | Lokální [x, z] (m) | Region(y) | Budov v okruhu |
|---|---|---|---|
| Benešov n. Pl., náměstí Míru | [0, 0] | r-1_-1, r0_-1, r-1_0, r0_0 (počátek je v rohu 4 regionů) | 1 365 (≤ 1,5 km) |
| Děčín, Masarykovo nám. | [−6 815, −4 528] | r-2_-2 (centrum, zámek); město zasahuje do r-2_-1, r-3_-1 (Podmokly), r-3_-2 | 9 901 (≤ 3,5 km) |
| Verneřice, náměstí | [−773, 8 858] | r-1_2 | 389 (≤ 1 km) |
| **Celý okres (25 regionů)** | | | **22 226** |

Souřadnice center jsem spočítal z WGS84 přes `LocalFrame` pipeline (přesnost ~10 m stačí na přiřazení regionu).
Drobnosti: `regions_003b/011b/013b/024b/026b/030b/032b/039b.zip` mají 22 B (prázdné ZIPy, zbytek po přebalení –
lze smazat), region r-5_-3 nemá žádnou budovu.

### 1.2 Budovy podle archetypu (z dat regionů)

| Archetyp | Benešov | Děčín | Verneřice | Zbytek okresu | Celkem |
|---|---|---|---|---|---|
| family_house | 665 | 3 928 | 163 | 6 592 | 11 348 |
| garage | 320 | 3 075 | 89 | 1 092 | 4 576 |
| shed | 181 | 1 164 | 73 | 1 576 | 2 994 |
| apartment | 95 | 801 | 18 | 280 | 1 194 |
| industrial | 72 | 498 | 25 | 496 | 1 091 |
| office | 31 | 415 | 17 | 324 | 787 |
| shop | 1 | 20 | 4 | 16 | 41 |
| default | – | – | – | 1 | 1 |

(Zbytek okresu bez r0_2: 194 budov, archetypy nespočítané – stejné rozložení.)
Archetyp `panel_house` a `villa` pipeline zatím **nepřiřazuje** (panelový dům je `apartment` + `style.kind = panel`).
Panelových domů ≥ 4 podlaží je v okresu 310, v Děčíně 169; roky dokončení se shlukují 1970–74, 1980–84
a 1990–94 (to poslední bude spíš rok rekonstrukce v RÚIAN – ověřit).

### 1.3 Co v záznamu budovy je a co chybí
- **Je:** půdorys, `base_y/floor_y/terrain_min`, výška z nDSM, podlaží (RÚIAN `pocetpodlazi` u 58 %, zbytek
  odhad z nDSM `levels_source: "ndsm"`), archetyp ze způsobu využití, `entrance_dir` (k nejbližší silnici),
  rok (chybí u ~40 %), druh konstrukce, `style {era, core, kind}`, barva střechy, `roof_parts`
  (gable 10 573 / hip 8 676 / flat 7 492 částí), `eave_y`, `landmark` (246 budov).
- **Chybí (pro interiéry klíčové):** počet bytů, podlahová plocha, obestavěný prostor, výtah, přípojky, vytápění,
  adresní místa (poloha vchodů, počet sekcí), typ přízemí z OSM/ZABAGED (`shop=*`, `amenity=*`).
  Pipeline sice stahuje vrstvu RÚIAN 3 se všemi atributy (`outFields=*`), ale ukládá jen 4 z nich a surová data
  se po regionu mažou (`cleanup: true`). **Ověřit na PC**, které atributy veřejná služba ČÚZK skutečně vyplňuje
  (z cloudu je ČÚZK nedostupný – proxy 403, viz ADR-012). Číselníky pro výtah, plyn, vodu, kanalizaci a vytápění
  ČÚZK publikuje, takže atributy ve VFR existují.
- **Chyby dat:** u pár budov nesmyslný počet podlaží z nDSM (44, 34, 32 – komíny, věže, stromy) → validace v BuildingSpec.
  Pole `roof_shape` je u šikmých střech prázdné (tvar je jen v `roof_parts`).
- **Sdílené stěny:** ≥ 2 m dlouhých hran sdílených se sousedem je ~10 800 (Děčín 7 576). Generátor na ně dnes
  dává okna (o sousedech neví, `Building` je zná jen pro přesun vchodu).

### 1.4 Rozsah pro snímky ulic (odhad)
„Hlavní“ budovy (bez garáží a kůlen) ve třech městech: 6 761; jejich volných hran ≥ 2 m: ~38 300.
Do ulice z nich odhadem míří 30–40 % → **12–15 tis. fasád**, 1–3 výřezy na fasádu → **20–40 tis. snímků**.
Při ~250 KB/výřez (1600 px, JPEG 85 %) je to 5–10 GB → limit 10 GB vyjde jen s mazáním originálů po přijetí
fasády (výchozí chování, `--keep-images` vypnuto).

---

## 2. Audit kódu (co zachovám, co rozšířím)

| Soubor | Jak funguje dnes | Co s ním |
|---|---|---|
| `steps/buildings.py` | RÚIAN vrstva 3 → půdorys, podlaží, archetyp podle `zpusobvyuzitikod`, výška z nDSM, `entrance_dir` k nejbližší silnici | **Zachovat**, doplnit uložení dalších atributů RÚIAN a adresních míst (L0) |
| `steps/building_appearance.py` | rok, konstrukce, era/core/kind, barva střechy z ortofota, rozklad na obdélníkové části střech s tvarem a sklonem, `eave_y` | **Zachovat**; L0 `massing.parts[].roof` se plní odsud. Doplnit half_hip/shed/mansard/tented, komíny a vikýře z nDSM (Etapa D) |
| `steps/landmarks.py` | dominanty z ZABAGED/OSM, věže a hodiny | Zachovat → `landmark` ve specifikaci |
| `BuildingData` | načte záznam, aplikuje geometrické overrides (`levels`, `eave_above_floor_m`, střechy) | Zachovat jako **legacy adaptér**; nově `BuildingSpec` (data) + `BuildingSpec.from_legacy()` |
| `BuildingGenerator` | 1 průchod: zdi po hranách × podlaží × modulech (`module_width_m` z archetypu), **okno = náhoda pro každý modul a podlaží** (nevznikají osy oken), 1 dveře na prostřední modul vybrané hrany, výloha v celém přízemí, šikmé střechy z `roof_parts` (obdélníky), věže | Rozšířit: fasádní mřížka ze specifikace (osy, typy otvorů), sdílené stěny bez oken, víc vchodů; **bez specifikace beze změny** (fallback) |
| `FacadeStyle` | palety podle era/core/kind + seed, overrides barev a detailů | Zachovat jako výchozí L0 „odhad stylu“; barvy/materiály ze specifikace mají přednost |
| `InteriorGenerator` | stropy s otvorem, dvouramenné schodiště v pruhu u podélné stěny, BSP příčky ≤ 5,5 m, průchody se zárubní; o oknech, vchodu ani typech místností neví | Nahradit dvojicí `InteriorPlanner` (plán = data) + `InteriorBuilder` (geometrie). Stávající kód zůstane jako bezpečný fallback (§7.2 bod 7 promptu) |
| `BuildingGeometry`, `MeshArraysBuilder`, `FootprintUtils` | meshe po materiálech (11 klíčů), kolizní trojúhelníky, transformace dveří | Zachovat; přibude `InteriorGeometry` (po buňkách) a seznam instancí kitu (MultiMesh) |
| `Building` | 1 `MeshInstance3D` exteriér (až 8 povrchů = 8 draw calls) + 1 interiér (`visibility_range_end` 70 m), kolize celé budovy jedním `ConcavePolygonShape3D` < 70 m, dveře, schody před vchody, přesun zasypaného vchodu | Zachovat logiku vchodů; rozdělit na exteriér LOD0 a líný `BuildingInterior` (Etapa G) |
| `BuildingStreamer` | index regionů → chunk → `ChunkJob` ve vlákně (JSON + generování + meshe), instanciace s rozpočtem, kolize 3/snímek < 70 m | Zachovat; přidat skládání vrstev L0/L1/L2 v jobu a HLOD na úrovni chunku |
| `SiteOverrides`, `OverrideStreamer`, `data/overrides/*.json` | ruční úpravy budov (barvy, detaily, podlaží, střechy, `door_toward`) + přidané objekty + potlačení | **Plná kompatibilita**: blok `buildings` se čte jako vrstva L2 (mapování v §4.5); objekty a `suppress` beze změny |
| `debug_overlay.gd` | F3 poloha, F7 ID budovy do schránky | F7 navíc pošle ID do editoru (§6.3) |
| `tools/overrides/site_map.py` | mapa okolí s ID | Zachovat; studio ho použije pro náhled okolí |

Výkon dnes (PERF_NOTES 2026-11-01): Benešov ~3 100 draw calls při 60 FPS. Každá budova má až 8 povrchů exteriéru
+ 3 interiéru → v centru Děčína (~4× hustší zástavba, vyšší domy) by to bez HLOD a slučování nevyšlo.

**Git:** záloha `.git-history/*.bundle` končí commitem z 31. 10. (21 commitů, fáze 5 streaming).
Kód na PC je o dva dny práce dál (regiony, overrides, landmarky, auto…) a novější historie v této session není.
Návrh: na začátku Etapy B udělat **baseline commit** „sync: stav PC 2026-11-03“ nad historií z bundle
(zkopíruji zdrojáky a dokumentaci z PC, bez `data/processed`, `data/packs`, `.godot`) a obnovit zálohu bundle.

---

## 3. Architektura (přehled)

```
OFFLINE (Python, PC uživatele)                                   HRA / EDITOR (Godot)
──────────────────────────────                                   ────────────────────
geo_pipeline (buildings, building_appearance, + ruian_extra)
        │  L0  data/processed/regions/<r>/buildings/spec_{x}_{z}.json
        ▼
building_studio/analyze.py  ── views → sources → rectify → segment → regularize → colors
        │  L1  data/processed/regions/<r>/studio/imagery_{x}_{z}.json   (+ náhledy data/cache/studio/<id>/)
        ▼
studio_report.md (pokrytí, confidence, fronta ke kontrole)
                                                                 SpecLoader: L0 ⊕ L1 ⊕ L2 (+ legacy overrides)
L2  data/overrides/buildings/<id>.json  ◄── Building Studio (EditorPlugin) ──┘
                                                                 BuildingSpec ─► BuildingGenerator (exteriér, LOD0)
                                                                             ─► InteriorPlanner ─► InteriorPlan
                                                                             ─► InteriorBuilder / FurnishingPlanner
                                                                 HLOD (LOD1 chunk mesh + interior mapping, LOD2 chunk box)
                                                                 BuildingInterior (líně, portály, 10 Hz viditelnost)
```

Zásady: generátory jsou čisté funkce (vlákna), stabilní ID vznikají jen z dat a seedu, Python a GDScript sdílejí
normalizaci půdorysu a pravidla skládání vrstev (testy nad stejnými fixtures v `tests/fixtures/building_spec/`).

---

## 4. BuildingSpec v2 (ADR-024)

### 4.1 Uložení vrstev
| Vrstva | Kdo píše | Soubor | Git |
|---|---|---|---|
| L0 open_data | pipeline (`buildings`, `building_appearance`, nový krok `building_spec`) | `data/processed/regions/<r>/buildings/spec_{x}_{z}.json` (seznam specifikací chunku) | ne (packs) |
| L1 imagery | `tools/building_studio/analyze.py` | `data/processed/regions/<r>/studio/imagery_{x}_{z}.json` – **zvlášť od L0**, aby ho nové zpracování pipeline nesmazalo | ne (packs) |
| L2 manual | Building Studio, ruční úpravy | `data/overrides/buildings/<id>.json` (1 soubor na budovu – čitelné diffy) + stávající `data/overrides/*.json` (blok `buildings`) | **ano** |

Komprese: JSON v regionech je nekomprimovaný na disku, ale v `data/packs/*.zip` je deflate (stávající přenos).
Cíl < 20 KB/budovu po kompresi, odhad: L0 ~1,5 KB, plná fasádní mřížka 8–15 KB nekomprimovaně (2–3 KB ve ZIPu).
Starý `buildings_{x}_{z}.json` zůstává vedle, dokud uživatel nepotvrdí přechod (fallback).

### 4.2 Skládání vrstev
- Po polích (hluboký merge slovníků); seznamy (`floors`, `bays`, `parts`, `entrances`) se nahrazují **celé**
  (částečný merge seznamu oken nedává smysl).
- Klíč `null` v L2 = smazat hodnotu nižší vrstvy (např. zrušit vikýř).
- `locks`: seznam cest (`facades.2.floors`, `massing.parts.0.roof.pitch_deg`). Zamčené pole: analyzátor L1 ho
  nepočítá ani neukládá, editor ho nepřepíše při „přijmout automatiku“ a dávkovém přegenerování.
- Každé pole s odhadem nese `source` (`ruian|ndsm|ortho|osm|imagery:<zdroj>:<datum>|inferred|manual`)
  a `confidence` 0–1; agregace v `sources` na kořeni. Nic odhadnutého se nevydává za změřené (pravidlo 5).

### 4.3 Stabilita klíčů fasád
Klíč fasády = index hrany **normalizovaného** půdorysu (`FootprintUtils.normalize`: CCW, sloučení bodů < 5 cm;
Python dostane identickou implementaci s testem). Protože se půdorys může při novém stažení RÚIAN změnit,
každá fasáda nese i kotvu `anchor: {"mid": [x, z], "normal_deg": a, "length_m": L}`. Migrace a načítání L1/L2
při nesouladu indexu přiřadí fasádu podle nejbližší kotvy (střed ≤ 1,5 m, normála ≤ 15°); nepřiřazené se nahlásí
v reportu, nikdy se tiše nezahodí.

### 4.4 Schéma (zkráceně; přesné JSON Schema `tools/building_studio/schema/building_spec.schema.json` v Etapě B)
Struktura podle §5 promptu, s těmito upřesněními:
- `massing.parts[]`: `polygon` (obdélník z `roof_parts` nebo celý půdorys), `levels`, `floor_heights_m[]`,
  `basement: bool`, `attic: habitable|storage|none`, `roof {shape, pitch_deg, ridge_dir, eave_y, ridge_y,
  overhang_m, dormers[], chimneys[], skylights}`. Tvary: `gable|hip|half_hip|mansard|flat|shed|tented|complex`.
- `facades["<edge>"]`: `anchor`, `shared`, `source`, `confidence`, `material`, `wall_color`, `socle`,
  `axes: [t…]` (**osy oken** – středy sloupců 0–1 podél hrany, společné všem podlažím),
  `floors[] {height_m?, bays[]}`; bay = `{axis?: i, t0, t1, type, …}` kde `type ∈ wall|window|door|shop_front|
  balcony|loggia|gate|blind`; okno: `w_m, h_m, sill_m, frame, mullions T|cross|none|grid, shutters, surround`;
  dveře: `role main_entrance|secondary|garage|shop|passage`, `w_m, h_m, steps`.
  `ornaments {cornice, belts[], pilasters, eave_band, surrounds, plaques[]}`, `extras[]`.
- `entrances[] {edge, t, role, level, from_address, source}` – víc vchodů = víc sekcí domu.
- `use {ruian_use, ground_floor, units {apartments, per_floor[], source}, elevator, heating}`.
- `interior {plan_seed, typology, manual_plan}`; `manual_plan` má formát `InteriorPlan` (§5.4).
- `landmark`, `locks`, `spec_version: 2`, `generator_version` (pro klíč cache).

### 4.5 Migrace (Etapa B)
- `buildings_{x}_{z}.json` → L0: `footprint/base_y/floor_y/terrain_min` → `massing`; `roof_parts` → `massing.parts`
  (s `eave_y`); `levels` + `levels_source` → `parts[].levels` + `sources.levels`; `entrance_dir` → `entrances[0]`
  (`source: "inferred"`, hrana podle stejného pravidla jako `_choose_door_edge`); `year/construction/style/ruian` →
  `use` + `style`; `roof_color` → `massing.parts[].roof.color`; `landmark` beze změny. Fasády v L0 jen
  `shared` (ze sousedů) a `inferred` výchozí hodnoty – mřížku dnes generuje náhoda a tu **nemigrujeme**
  (bez L1/L2 platí stávající chování generátoru, aby se vzhled nezměnil).
- `data/overrides/*.json` → L2 (čte se za běhu, soubory se nepřepisují): `wall/socle/trim/frame/roof` → barvy
  fasád všech hran/střechy; `eave_band/surrounds/belts/cornice/sills/mullions/shop_front/flower_boxes/skylights/
  chimneys/eave_overhang/window_probability` → `style_hints` (vrstva pro `FacadeStyle`); `levels`,
  `eave_above_floor_m`, `roof_shape`, `roof_pitch_deg`, `roof_part_overrides` → `massing`; `door_toward` →
  `entrances[0]`. Při konfliktu nového `data/overrides/buildings/<id>.json` se starým souborem vyhrává nový.
- Akceptace B: všechny budovy se načtou jako dřív (porovnání hashů geometrie starou a novou cestou na vzorku
  500 budov), testy determinismu ID.

---

## 5. Interiéry (ADR-027)

### 5.1 Kde běží
Plánovač interiéru je **GDScript** (`world/buildings/interior/`), čistá funkce ve vláknech – běží líně ve hře
(< 40 m) a ten samý kód používá editor. Python interiéry negeneruje (žádná duplicitní logika). Plány se
cachují v `data/cache/buildings/plans/` (klíč = hash(spec + generator_version)).

### 5.2 Postup (shrnutí §7.2 promptu, upřesnění)
1. **Obálky podlaží**: z `massing.parts` (výšky podlaží, sklep, podkroví – užitná plocha jen kde je světlá
   výška ≥ 1,2 m, pod ní kolenní stěna).
2. **Okna a zakázané úseky**: z fasádní mřížky (L1/L2) nebo z fallback mřížky generátoru – generátor exteriéru
   a plánovač musí dostat **stejný** seznam oken (proto se fallback mřížka nově počítá deterministicky jako osy,
   ne náhodou po modulech; vizuální změna jen u budov bez specifikace v Etapě C, po souhlasu).
3. **Jádro**: schodiště u hlavního vchodu (typ z typologie: přímé, dvouramenné, točité, pavlačové), stejné místo
   na všech podlažích; výtah, je-li `elevator` (nebo typologie panelák ≥ 8 podlaží).
4. **Chodba/podesta** → vstupy do jednotek; pavlač na dvorní fasádě u typologie `pavlac`.
5. **Jednotky**: dělení podél fasády po osách oken na počet bytů na podlaží (RÚIAN, jinak `inferred` z plochy
   a typologie); každá jednotka sahá na fasádu s okny a má vstup z chodby.
6. **Dispozice**: program (1+kk … 4+1, rodinný dům, provozovny) → graf sousednosti → dělení obdélníků
   (slicing tree) s omezeními (min. plochy a šířky, mokré místnosti u stoupačky nad sebou, obytné místnosti
   s oknem, příčka nikdy přes okno – dosedá do mezery mezi osami, průchodnost).
7. **Dveře**, **sklep** (kóje, kotelna, prádelna, uhelna), **půda** (sušárna, kóje, obytné podkroví s vikýři).
8. **Validace a skóre**; při selhání jiný seed (max 8×), pak fallback = dnešní `InteriorGenerator`.

### 5.3 Typologie
Katalog `data/definitions/buildings/typologies/*.json`. Výběr z archetypu, roku, konstrukce, podlaží, `core`,
landmarku. První sada (ověřit na vzorcích ze snímků a s uživatelem): měšťanský dům u náměstí, činžák
dvojtrakt/trojtrakt/pavlač (1880–1938), vila a rodinný dům 1. republiky, „šumperák“, „kostka“ 60.–80. let,
novostavba RD, panelák (soustavy v okrese **ověřit** – kandidáti T06B, VVÚ-ETA), obchod, hospoda, škola,
úřad/pošta/policie/hasiči, poliklinika, hala/dílna, garáž, kůlna, kostel, zámek (`manual_plan`).

### 5.4 InteriorPlan (data)
```jsonc
{"building": "RUIAN-31712", "seed": 1234, "typology": "panel_T06B",
 "levels": [{"level": 0, "y": 149.55, "height_m": 2.8,
   "rooms": [{"id": "RUIAN-31712/L0/R3", "type": "kitchen", "unit": "U2", "polygon": [[..]], "windows": ["F2/W0_3"]}],
   "walls": [{"a": [..], "b": [..], "kind": "partition|load_bearing"}],
   "doors": [{"id": "RUIAN-31712/L0/D5", "a_room": "R3", "b_room": "R1", "at": [..], "w_m": 0.8, "swing": "R3"}],
   "stairs": [{"id": "RUIAN-31712/S0", "type": "dogleg", "rect": [..]}]}],
 "furniture": [{"room": "RUIAN-31712/L0/R3", "asset": "kitchen_counter_socialist", "xform": [..],
                "container": {"id": "RUIAN-31712/L0/R3/C1", "type": "counter"}}]}
```
Stabilní ID: místnosti se číslují v deterministickém pořadí (podlaží → jednotka → poloha od vchodu), okna
`F<hrana>/W<podlaží>_<osa>`. Ruční plán ID zmrazí. Savy (delty) se váží na tato ID.

---

## 6. Ve hře a v editoru

### 6.1 Generátor a kit (Etapa C)
- `BuildingGenerator` čte `facades[edge].floors[].bays[]`; bez nich dnešní cesta. Sdílené hrany bez otvorů.
- Opakované prvky (rámy, parapety, zábradlí, balkony, nábytek) jako kit meshů v `MultiMeshInstance3D` na chunk;
  zdi a desky dál procedurálně. Kit nejdřív procedurální (GDScript → `ArrayMesh` uložené jako `.res`), CC0 modely
  postupně (manifest).
- Materiály: sdílená knihovna (omítka, cihla, kámen, panel, dřevo, obklad, beton, krytiny) parametrizovaná barvou
  z vrcholů a maskou opotřebení; textury CC0 2K → `Texture2DArray` po skupinách.

### 6.2 HLOD a viditelnost interiéru (Etapa G, ADR-028)
- LOD0 < 60 m: plná budova. LOD1 60–300 m: **jeden mesh na chunk** (sloučené zjednodušené hmoty), okna jako
  maska v materiálu fasády + interior mapping shader (atlas ~8 typů místností, noční osvětlení). LOD2 > 300 m:
  krabice + střechy chunku, 1 draw call. Přechody `visibility_range_fade_mode` dither. LOD1/LOD2 se předpočítají
  ve vlákně a cachují (`data/cache/buildings/`).
- Godot 4 nemá vestavěné rooms & portals → vlastní `InteriorVisibility`: buňky = podlaží (a velké místnosti),
  portály = okna a dveře z plánu, test 10 Hz s hysterezí (frustum obdélníku portálu + 1 raycast), hloubka 2–3
  uvnitř. Líné generování < 40 m, kolize interiéru < 25 m, uvolnění > 80 m.
- `OccluderInstance3D` z obálek budov (BoxOccluder pro LOD1 hmoty) – zapnout occlusion culling a změřit.
- Rozhodnutí bake vs. runtime až po měření (ADR v Etapě G s čísly).

### 6.3 Building Studio (Etapa H)
`addons/building_studio/` – `EditorPlugin` s dockem a hlavní obrazovkou:
- vyhledání podle ID / č.p. / kliknutí do mapy (`site_map` náhled) nebo do 3D;
- 3D náhled budovy izolovaně a v kontextu ulice (stejný streamer, omezený okruh);
- **porovnání vedle sebe**: referenční snímek ↔ render ze stejné pózy kamery (metadata snímku);
- editace fasádní mřížky (osy, typy otvorů, výšky podlaží, barvy, materiály), střechy, plánu interiéru
  (příčky, typy místností, dveře), posun nábytku, zámky polí;
- uložení do L2, dávkové přegenerování oblasti (spouští Python z venv nastaveného v EditorSettings), fronta
  „ke kontrole“ ze `studio_report.md`.
- F7 ve hře spuštěné z editoru pošle ID přes `EngineDebugger.send_message("building_studio:open", [id])`
  → `EditorDebuggerPlugin` otevře budovu. Při samostatném běhu jen schránka (jako dnes).

---

## 7. Offline nástroje `tools/building_studio/`

```
tools/building_studio/
  analyze.py              # CLI: --area benesov|decin|vernerice|bbox x0 z0 x1 z1, --resume, --only <id>, --dry-run (odhad požadavků a ceny)
  config.yaml             # prahy (confidence 0.7, vzdálenosti kamer, FOV…), oblasti, zdroje
  schema/building_spec.schema.json
  studio/
    spec.py               # model, skládání vrstev, validace (jsonschema), kotvy fasád
    footprint.py          # zrcadlo FootprintUtils.normalize (+ testy proti fixtures z Godotu)
    migrate.py            # buildings_*.json + overrides → spec v2
    neighbors.py          # sdílené stěny
    ruian_extra.py        # další atributy stavebního objektu, adresní místa → vchody/sekce
    views.py              # výběr pohledů (§4.3 promptu), raycast přes budovy
    sources/              # mapillary.py, manual.py (snímky od uživatele), [google.py, mapy.py – viz ADR-026]
    rectify.py            # homografie fasády, zpřesnění pózy
    segment/              # classic.py (hrany, opakování, autokorelace), detector.py (otevřený model), vlm.py (záloha)
    regularize.py         # linie podlaží, osy oken, sjednocení, okluze z pravidelnosti
    colors.py             # barva omítky, materiál, rámy, sokl
    report.py             # data/processed/studio_report.md
  tests/
tools/size_report.py      # hlídání 50 GB (§8)
tools/assets/fetch_assets.py + data/assets/manifest.json → CREDITS.md
```
Klíče API mimo repozitář (`%USERPROFILE%\zs-keys.json` nebo proměnné prostředí). Venv `%USERPROFILE%\zs-venv`,
modely `%USERPROFILE%\zs-models`.

---

## 8. Rozpočet velikosti (ADR-030)

| Položka | Limit | Dnes (odhad) | Poznámka |
|---|---|---|---|
| Geodata `data/processed` + `data/packs` | 15 GB | ~1,2 GB (packs 1,08 GB + legacy Benešov) | spec v2 přidá ~0,1 GB (ZIP) |
| Snímky `data/raw/streetview` | 10 GB | 0 | 20–40 tis. výřezů; originály mazat po přijetí |
| Náhledy `data/cache/studio` | 3 GB | 0 | 512 px, ~60 KB × ~15 tis. |
| Assety budov | 6 GB | ~0 | 2K max, VRAM komprese |
| Cache budov | 5 GB | 0 | LRU |
| Street Studio | 3 GB | 0 | rezerva |
| `.godot/` | 5 GB | neměřeno | změří `size_report.py` |
| venv + modely CV (mimo projekt) | 3 GB | 0 | podle GPU |
| **Celkem** | **50 GB** | | |

`tools/size_report.py` (Etapa B) vypíše velikosti po složkách a varuje nad limity; výsledek v každém reportu etapy.

---

## 9. Otázky na uživatele (§11 promptu + co vyplynulo z auditu)

1. **GPU a VRAM?** (lokální detektor + segmentace potřebují ~6–8 GB VRAM; jinak klasické CV + VLM záloha)
2. **Snímky ulic – licence (ADR-026, důležité):** podmínky Google Maps Platform výslovně zakazují hromadné
   stahování a ukládání Street View snímků a „vytváření obsahu z Google Maps Content“ (§3.2.3 a–c, včetně
   příkladu indexu stromů ze Street View). Statická panoramata Mapy.com jsou podle dokumentace „jen pro online
   zobrazení“ bez dlouhodobého ukládání. Automatická analýza fasád z nich by tak porušovala jejich podmínky
   i přes oficiální API a klíč. **Navrhuji:** automaticky jen **Mapillary** (CC-BY-SA, analýza povolená, uvedení
   autora v CREDITS) + snímky, které nafotíš/pošleš sám; Google a Mapy.com jen jako odkaz „otevřít v prohlížeči“
   v editoru pro tvoje vlastní ruční porovnání. Souhlasíš? Máš klíč k Mapillary API (zdarma)?
3. **Blender** – máš ho nainstalovaný?
4. **Disk** – kolik místa je na disku s projektem a smí cache/snímky ležet na jiném disku?
5. **Priority ručního doladění** – náměstí Míru v Benešově, centrum Děčína (Masarykovo nám., Podmokly), zámek…?
6. **Doba**: budovy „jako v roce snímků“, nebo podle zvoleného data projektu (ovlivní nábytek, auta, reklamy)?
7. **Stav interiérů**: čisté byty, nebo opuštěné/vyrabované (parametr stavu – výchozí hodnota)?
8. **Git baseline** (viz §2): smím na začátku Etapy B zapsat aktuální stav PC jako nový commit nad historií z bundle?
9. **RAM**: AGENTS.md říká < 4 GB, BUILDINGS_PROMPT < 6 GB – beru pro budovy 6 GB jako platný strop hry, OK?

---

### Odpovědi uživatele (2026-11-03)
- Snímky: **Mapillary + vlastní fotky uživatele**; Google a Mapy.com jen jako odkaz pro ruční porovnání (ADR-026 přijato).
- GPU: **8 GB VRAM a víc** → lokální detektor + segmentace fasád (konkrétní model po testu na 30 budovách v Etapě D).
- Interiéry: výchozí stav **opuštěné, lehce vyrabované** (parametr stavu interiéru).
- Git: **baseline commit** stavu PC na začátku Etapy B.
- Blender: **má** (úpravy a zjednodušení assetů skriptem bpy jsou možné).
- Disk: **70 GB volných** – rozpočet 50 GB se vejde, rezerva 20 GB.
- Priorita ručního doladění: **Benešov n. Pl. – centrum a zástavba ve městě** (ne okolní obce), Děčín a Verneřice potom.
- Doba: **kombinace** – exteriéry podle snímků (současný stav), vybavení a drobnosti tak, aby odpovídaly
  zvolenému datu projektu (nábytek dostane parametr „doba“).
- RAM: strop hry **6 GB**.
- Mapillary: klíč zatím **nemá** – potřeba až v Etapě D (registrace zdarma na mapillary.com → Developers →
  Register application → Client Token; uložit do `%USERPROFILE%\zs-keys.json`, nikdy do repozitáře).
- **Vizuální styl budov a nábytku: PS1** (ADR-031, §11).

### Sonda RÚIAN (2026-11-03)
Ve veřejné službě ČÚZK jsou vyplněné: **počet bytů** (Benešov 55 %, Děčín 44 % všech objektů = většina budov
s číslem domovním), podlaží, rok, druh konstrukce, **výtah**, přípojky plynu/vody/kanalizace a způsob vytápění
(~70 / ~54 %). Podlahová plocha a obestavěný prostor jen u 12–14 % → odhad z půdorysu a podlaží. Pro interiéry
(Etapa E): `units.apartments` z RÚIAN tam, kde je, jinak `inferred` podle plochy a typologie; `elevator` z kódu
vybavení výtahem; `heating` (kotelna ve sklepě, kamna, dálkové teplo) ovlivní vybavení. Adresní místa – čeká
na další běh sondy.

## 11. Vizuální styl: PS1 (ADR-031)
Budovy, interiéry a nábytek se dělají ve stylu her z PlayStationu 1 (low-poly, nízké rozlišení textur).
Mění to zadání §8.1, §8.4 a §9 promptu takto:

| Oblast | Pravidlo |
|---|---|
| Geometrie | low-poly: okno/dveře/rám jako pár kvádrů, žádné zkosení ani zaoblení; nábytek ~30–400 trojúhelníků, kus kitu fasády ≤ 100; detail nese textura a barva, ne geometrie |
| Textury | **64–128 px** (velké plochy max. 256 px), filtr **nearest**, omezená paleta (≤ 64 barev na texturu, uspořádaný dithering), atlasy po skupinách; žádné PBR mapy (normal/roughness) – jen albedo (+ emisní okna v noci) |
| Barvy a světlo | barva z vrcholů (barva fasády ze specifikace × textura), zapečené AO a stínování do vrcholů, málo dynamických světel |
| Shader `ps1_surface` | přichycení vrcholů k mřížce v prostoru obrazovky (jitter, laditelné), volitelné afinní mapování textur (výchozí slabé kvůli čitelnosti fasád), mlha podle vzdálenosti |
| LOD | LOD0 je sám low-poly → LOD1 jen sloučení na chunk a okna v textuře; interior mapping s texturou místností 64–128 px |
| Assety | CC0 low-poly (Kenney, Quaternius) nebo vlastní procedurální/bpy modely; PBR textury z Poly Haven/ambientCG jen zmenšené a kvantizované na paletu skriptem v `tools/assets/` |
| Rozpočet | assety budov a nábytku odhadem < 0,5 GB (limit 6 GB zůstává jako strop) |

**Rozhodnuto (uživatel 2026-11-03): PS1 vzhled platí pro celou mapu** – terén, silnice, vegetace, auta, props,
postavy. Shader `ps1_surface` pro všechny materiály světa + vypínatelný celoobrazovkový efekt v `Settings`
(nižší vnitřní rozlišení, 15bit barvy s ditheringem, mlha); textury terénu z `tools/texgen` v PS1 rozlišení.
Zavedení: Etapa C (budovy + společný shader a post-process), ostatní materiály světa navazujícím krokem.

## 10. Plán etap (beze změny pořadí z promptu, upřesnění)
- **B** ✅ (2026-11-03, čeká na ověření ve hře) – baseline commit, `size_report.py`, JSON Schema, `spec.py`/`migrate.py`/`footprint.py` + testy, krok pipeline
  `building_spec` (L0 + sousedé + ověření a uložení dalších atributů RÚIAN a adresních míst – běží na PC),
  `BuildingSpec` + `SpecLoader` v Godotu, generátor čte spec bez vizuální změny. Akceptace: hash geometrie
  stará = nová cesta na vzorku, testy determinismu ID.
- **C** – fasádní mřížka v generátoru, kit, knihovna materiálů, ručně napsaná spec pro 5 domů na náměstí Míru.
- **D** – pilot 100 budov v Benešově (Mapillary + tvoje snímky), výběr segmentace po testu na 30 budovách (ADR).
- **E/F** – interiéry a nábytek (typologie, plánovač, validace, kontejnery se stabilními ID).
- **G** – HLOD, interior mapping, viditelnost interiérů, occludery, cache, měření v centru Děčína.
- **H** – EditorPlugin Building Studio. **I** – celé území.
