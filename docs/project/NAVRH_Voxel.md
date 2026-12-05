# Návrh: APGE Voxel – voxelový rendering pro nové projekty

**Stav: jen návrh (uživatel 5. 12. 2026 21:23: „udělej spíš jen dokumentaci k tomuto návrhu“), neimplementováno.**
Rozpracovaný prototyp jádra je mimo build v `tools/engine_build/apge_native/_drafts/voxel_adr367/` (přeložil se,
nebyl spuštěn). Číslo ADR se přidělí až při implementaci.

Zadání uživatele (5. 12. 2026 21:11): při zakládání projektu vybrat „custom rendering engine“ – engine má stále stejné
funkce, ale rendering je založený na extrémně rychlém renderování a voxelech (r/VoxelGameDev); světy mnohem
detailnější, ve stylu **Lay of the Land** (UE5, mikrovoxely s texturami, voxelové stavění s tvary válec / kužel,
ničitelné prostředí, fyzika: sesuvy písku, šíření ohně, tekoucí voda). Vzory obrázků: Minecraft se shadery
(odrazy ve vodě, objemové světlo, měkké stíny, husté rostliny).

## 1. Rozhodnutí uživatele

| Otázka | Odpověď |
| --- | --- |
| Základ | **Voxelová pipeline nad Vulkanem** – Forward+ enginu zůstává, takže postavy, UI, Story, částice, nástroje fungují dál (úplně vlastní renderer by je rozbil) |
| Velikost voxelu | **Mikrovoxely 10 cm** |
| Vzhled povrchu | **Materiály s texturami přes voxely** (jako Lay of the Land), textury z nástroje Materials |
| Technika | **Rasterizace + efekty** (greedy meshing, chunky, LOD); cíl RTX 2050, 1080p, 60 FPS |
| Hra | **Kopání a stavění**, **nekonečný procedurální svět**, **běžné modely zůstávají**, **převod modelů na voxely** |
| Postup | **Po fázích**, každá fáze = vydání |
| Fyzika / simulace | **Návrh do budoucna** (sekce 7) |
| Dohled | Neodpovězeno → předpoklad: voxel 10 cm do 32 m, každá další úroveň LOD 2× větší voxel ve 2× větší vzdálenosti (20 cm do 64 m … 6,4 m do ~2 km). Voxel má na obrazovce pořád ~3 px, takže působí jako plný detail. **Před implementací potvrdit.** |

## 2. Architektura

```
Project Manager › Renderer: Forward+ | Mobile | Compatibility | APGE Voxel  (nové)
   └─ APGE Voxel = rendering_method forward_plus + apge/voxel/enabled + scéna voxel_world.tscn
APGEVoxelWorld (Node3D, C++ modul)
   ├─ streaming kolem kamery: octree LOD → sada chtěných chunků (32³ voxelů na každé úrovni)
   ├─ vlákna (WorkerThreadPool): generátor → voxely chunku (34³ s okrajem) → greedy meshing + AO
   ├─ hlavní vlákno: nahrání sítí (RenderingServer, bez uzlů na chunk), kolize LOD 0 u kamery (PhysicsServer3D)
   ├─ úpravy: LOD 0 chunky s přepsanými voxely (255 = bez úpravy) → přepočet zasažených chunků všech LOD
   └─ materiály: APGEVoxelMaterial (dědí APGETerrainLayer) → Texture2DArray (APGETerrainLayerArrays, BC v editoru)
Vše ostatní (APGECharacter, vozidla, Klay modely, částice, UI, Story, světla, prostředí) beze změny.
```

### 2.1 Data
- Voxel = `uint8` číslo materiálu (0 vzduch, 1–254 materiály, 255 = „bez úpravy“ jen v datech úprav).
- Chunk = 32³ voxelů; na úrovni LOD L má voxel `0,1 m × 2^L`, chunk `3,2 m × 2^L`. Klíč = (LOD, celočíselná pozice).
- Generovaná data se po meshování zahodí (svět je čistá funkce semínka) – v paměti zůstávají jen sítě, trojúhelníky
  kolize u LOD 0 a **úpravy** (32 KB na upravený LOD 0 chunk; 1 000 chunků ≈ 32 MB).
- Úpravy v hrubších LOD: voxel se v datech úprav vzorkuje ve svém středu (vzdálené úpravy jsou zjednodušené, ale vidět).

### 2.2 Octree LOD a streaming
- Nejhrubší úroveň pokryje `view_distance` (2 km → 7 úrovní). Uzel úrovně L > 0 se rozdělí na 8 potomků, když je
  kamera blíž než `detail_distance × 2^(L−1)`. Výsledek je sada chunků bez překryvu.
- Rychlé vyřazení uzlů: 9 vzorků výšky terénu na půdorys uzlu; uzel vysoko nad terénem (+ rezerva na stromy) nebo
  hluboko pod ním (pod hloubkou jeskyní) se nepřidá.
- Výměna LOD bez děr: starý chunk zmizí, až je jeho oblast pokrytá připravenými novými chunky (předek, nebo všichni
  chtění potomci – kvůli rychlosti se pamatují rozdělené uzly octree).
- Fronta úloh: nejbližší a nejjemnější chunky první (vzdálenost / 2^L), upravené chunky přednostně; limit úloh
  ≈ 2 × jádra; nahrání nejvýš ~12 chunků za snímek.
- Přepočet chtěné sady jen při posunu kamery o > 1/8 `detail_distance` nebo po změně nastavení.

### 2.3 Generátor (nekonečný svět)
- Výška: fbm (5 oktáv) × `height_scale` + hřebeny hor (1 − |fbm|)² s maskou hor; parametry seed, frequency,
  mountains, sea_level, snow_height.
- Materiály: tráva nahoře (vrstva max(0,25 m, voxel)), hlína do 1,6 m, kámen; strmé svahy kámen + štěrk; u moře
  písek; nad sněžnou čarou sníh.
- Jeskyně: dvě 3D Perlin pole, vzduch kde se obě blíží nule (chodby), hloubka 2,5–60 m, jen LOD ≤ 3.
- Stromy: buňky 9 m, náhoda podle `tree_density`, kmen (válec) + zploštělá koruna se šumem; na strmých svazích,
  u moře a ve sněhu ne. Pro chunk se spočítá seznam stromů, které do něj zasahují (rychlé).
- Fáze 3: biomy z generátoru světa (World) místo pevných pravidel.

### 2.4 Meshing a vzhled
- **Greedy meshing** po 6 směrech: maska ploch (materiál + AO 4 rohů) → slučování obdélníků se stejným klíčem.
- **AO voxelů** (klasické 3 sousedy na roh, křivka 0,42 / 0,62 / 0,81 / 1), diagonála čtyřúhelníku podle AO.
- **Škvíry mezi LOD**: na hraně chunku se kreslí i stěna k plnému sousedovi, pokud je nad voxelem vzduch (zakryje
  rozdíl výšek mezi jemným a hrubým chunkem). Alternativa pro fázi 2: přechodové pásy (transition cells).
- **Shader**: barva materiálu × textura promítnutá podle osy plochy, vzorkovaná ve **středu voxelu** a ve správném
  mipmapu (texel ≈ voxel) → jedna barva na voxel jako Lay of the Land; náhodná odchylka barvy na voxel, horní plochy
  světlejší, AO, drsnost z HRA, emise. Textury všech materiálů v jednom Texture2DArray (stejný builder jako vlastní
  vrstvy terénu, ADR-366), výchozí 256 px na materiál.
- Výchozí materiály (bez textur): Grass, Dirt, Stone, Sand, Snow, Wood, Leaves, Gravel – jdou nahradit materiály
  z Materials (karta Materials dostane „Use as voxel material“).
- Stíny: chunky do LOD 4 vrhají stín, vzdálenější ne (výkon).

### 2.5 Kolize, úpravy, dotazy (API pro hru)
- Kolize: konkávní tvar z trojúhelníků LOD 0 chunků do `collision_distance` (24 m) od kamery, oboustranná.
- `edit_sphere(center, radius, material)` (0 = kopat), `edit_box(from, to, material)`, `set_voxel`, `get_voxel`,
  `raycast(from, dir, max)` → {hit, position, normal, voxel, voxel_center, material, distance} (DDA po voxelech),
  `get_surface_height(x, z)`, `is_area_ready(pos)` (hráč čeká ve vzduchu, než je pod ním kolize),
  `save_edits(path)` / `load_edits(path)` (soubor .apve: hlavička APVE, chunky komprimované zstd), `clear_edits`,
  `get_stats` (chunky, úlohy, trojúhelníky, LOD).
- Tvary stavění jako LotL (fáze 3): válec, kužel, koule, kvádr, střecha – na úrovni API `edit_*`.

### 2.6 Volba při zakládání projektu (patch `editor/project_manager/project_dialog.cpp`)
- Čtvrtý přepínač **APGE Voxel** s popisem (mikrovoxely 10 cm, nekonečný svět, kopání a stavění, Vulkan).
- Při vytvoření: `rendering/renderer/rendering_method = forward_plus`, feature „Forward Plus“,
  `apge/voxel/enabled = true`, `application/run/main_scene = res://voxel_world.tscn`; zapsat scénu:
  WorldEnvironment (nebe, mlha, SSAO, glow, ACES), DirectionalLight3D se stíny, APGEVoxelWorld,
  APGECharacter (první osoba) + skript `voxel_player.gd` (levé tlačítko kopat, pravé stavět, kolečko materiál,
  [ ] velikost štětce, zvýraznění cílového voxelu, čekání na `is_area_ready`).

## 3. Fáze (každá = ADR + build + nasazení + vydání)
1. **Základ:** APGEVoxelWorld + materiály + volba v Project Manageru + šablona scény a skript hráče + testy
   (generátor, meshing, LOD bez děr, úpravy, raycast, uložení, výkon: počet trojúhelníků a čas chunku).
2. **Světlo a efekty:** voda (hladina moře a jezera, odrazy SSR + sonda, průhlednost), objemové světlo a mlha,
   měkké stíny, SSAO / SSIL pro voxely, nebe a mraky (Sky), color grading; výkon: occlusion culling chunků
   (horizon / HZB), sdílené buffery, komprese vrcholů (pozice 8 bitů + normála jako index).
3. **Svět a nástroje:** biomy z World, voxelové štětce v editoru (kopání, stavění, tvary), převod modelů Klay / GLB
   na voxely (APGEVoxelizer), materiály voxelů v Materials, rostliny (husté trsy jako na obrázcích – instancované).

## 4. Výkonový rozpočet (odhad pro RTX 2050, 1080p)
- Chunky: ~1 500–3 000 chtěných (většina vzdálených prázdných se vyřadí rychlým testem); viditelných sítí ~800–1 500.
- Trojúhelníky: cíl < 3 M (greedy meshing zmenší plochy 5–20×).
- Generování + meshing chunku 32³: cíl < 2 ms na vlákno; obnova po úpravě < 1 snímek u hráče.
- Paměť: sítě ~200–400 MB, úpravy dle hráče, textury 8 materiálů × 256 px ≈ 2 MB (BC).

## 5. Rizika a otevřené otázky
- Potvrdit dohled / LOD (sekce 1) a cílové FPS.
- Škvíry mezi LOD u svislých stěn (stěny na hranách nemusí stačit) → přechodové pásy ve fázi 2.
- Úpravy ve vzdálených LOD jsou vzorkované (zmenšené detaily zmizí) – pro hru obvykle v pořádku.
- Voda a fyzika voxelů (sekce 7) se překrývají s odloženou vodou Fluid Flux – navrhnout společně.
- Multiplayer: synchronizace úprav (edit příkazy, ne celá data) – mimo rozsah fáze 1.

## 6. Prototyp
`tools/engine_build/apge_native/_drafts/voxel_adr367/` – jádro fáze 1 bez Project Manageru, šablony a testů
(README tam popisuje, jak ho zapojit). Navázat od testů (generátor + meshing headless, snímek přes xvfb + lavapipe).

## 7. Návrh do budoucna – fyzika a simulace voxelů
- **Padání neukotvených částí:** po úpravě flood fill od země v okolí; odtržená skupina → RigidBody s voxelovou sítí,
  při dopadu se rozbije na menší kusy (síly podle materiálu).
- **Sypké materiály:** písek, štěrk – buněčný automat jen v aktivních chuncích u hráče (pár ms za snímek).
- **Šíření ohně:** dřevo, tráva, listí hoří, oheň se šíří po sousedech podle materiálu a větru, spálené voxely
  zuhelnatí / zmizí, částice a bodová světla.
- **Tekoucí voda / plyny:** spojit s vodou Fluid Flux (odloženo uživatelem 5. 12.).
