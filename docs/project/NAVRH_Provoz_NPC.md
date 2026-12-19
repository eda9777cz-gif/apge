# Provoz a obyvatelé města – návrh (APGE City)

Stav: návrh 2026-12-19, nic z toho zatím není naprogramované. Rozhodnutí uživatele (19. 12. 2026):

| Otázka | Rozhodnutí |
|---|---|
| Měřítko | **Malé:** asi 50 chodců a 20 jedoucích aut kolem hráče. Za tím tisíce obyvatel jen jako data. |
| Budovy | NPC vejdou dveřmi a „zmizí“. Uvnitř žijí jen jako data, interiér se oživí, až do něj vejde hráč (fáze 2, mimo v1). |
| Rozsah v1 | Semafory, přechody, parkování, MHD. Reakce na hráče a na zločin (svědci, útěk, volání policie, paměť). |
| Mimo v1 | Policie a záchranka jako jednotky ve hře, rozhovory a vztahy mezi NPC. v1 jen vysílá signály, na které je jde později napojit. |
| Multiplayer | **Ano**, simulace řízená serverem s deterministickým základem. Singleplayer je stejný kód s místním serverem. |
| Postavy | Náhodně z nástroje **Persona** (ADR-466). Pro začátek 8 archetypů × 3 varianty = 24 testovacích postav (oddíl 11). |

Cíl: svět, který působí jako RDR2 / GTA. Každý obyvatel má domov, práci a denní rozvrh. Když hráč přijde
kamkoli a kdykoli, potká tam ty lidi, kteří tam podle svého rozvrhu zrovna mají být. Auta jezdí podle pravidel,
stojí na semaforech, parkují a autobusy jezdí podle jízdního řádu. Všechno se dá poskládat z uzlů ve scéně a každý
uzel jde použít i samostatně.

Obsah:

1. Principy a cíle výkonu
2. Co v APGE už je a co se použije
3. Architektura (vrstvy, LOD simulace, vlákna)
4. Data: silniční síť pruhů, pěší síť, místa
5. Obyvatelé: identita, archetypy, determinismus
6. Rutiny a aktivity (RDR2 / GTA)
7. Chodci (pohyb, vyhýbání, přechody)
8. Provoz (řidiči, křižovatky, semafory, parkování)
9. MHD
10. Reakce, zločin, svědci, paměť
11. Persona: knihovna davu a 24 testovacích postav
12. Multiplayer
13. Ukládání
14. Uzly a resources – kompletní API
15. Editor: nástroje, průvodce, ladění
16. Rozpočet výkonu a pravidla optimalizace
17. Testy a kritéria hotovo
18. Fáze implementace (pořadí, soubory, úkoly)
19. Grafika (prompty pro Gemini)
20. Otevřené otázky

---

## 1. Principy a cíle výkonu

1. **Data místo uzlů.** Obyvatel je záznam v poli (struktura polí, SoA) se stabilním 32bit ID. Uzel ve scéně má jen
   ten, kdo je blízko hráče, a to ještě z poolu (žádné `instantiate`/`queue_free` za hry).
2. **Rozvrh je funkce času.** Kde obyvatel je, se dá spočítat z (seed světa, ID, den, čas) bez simulace kroků.
   Proto vzdálení obyvatelé nestojí skoro nic a svět je konzistentní: kdo jede v 8:10 do práce, ten v 8:10 jede.
3. **Úrovně podrobnosti simulace (Sim LOD)** podle vzdálenosti a viditelnosti: T0 virtuální → T1 hrubý → T2 blízký
   (levný vizuál) → T3 aktivní (plná postava, vnímání, reakce). Detail v oddílu 3.2.
4. **Všechno horké v C++**, nic se nepočítá v GDScriptu po jednotlivých NPC a snímcích. GDScript je jen pro editor UI a
   volitelné „full code“ šablony (jako ADR-320).
5. **Pevné rozpočty**: počet raycastů, cest A* a uzlů na snímek. Co se nevejde, počká na další snímek
   (časové krájení, round-robin). Hlídá to APGECity a ukazuje ladicí overlay.
6. **Determinismus**: pevný krok simulace 10 Hz pro T1, celá čísla nebo fixní přesnost tam, kde to ovlivňuje
   rozhodnutí, a vlastní RNG (PCG32) se seedem z ID. Bez `randf()` a bez závislosti na FPS.
7. **Modularita**: každý uzel má rozumné výchozí hodnoty a funguje bez ostatních. Semafor bez města přepíná fáze,
   zastávka bez města ukazuje příjezdy podle jízdního řádu a postava s rutinou bez města chodí mezi body.
   APGECity jen všechno propojí.

### Cílový hardware a rozpočet (shrnutí, detail v oddílu 16)

GTX 1070 / RX 580, 6jádrový CPU (Ryzen 5 2600), 1080p, 60 FPS. Jako v `RAGE_RESEARCH.md`.

| Položka | Cíl |
|---|---|
| Hlavní vlákno, celý systém města | ≤ 2,0 ms / snímek (p95) |
| Pracovní vlákna dohromady | ≤ 3,0 ms / snímek |
| Viditelní chodci / jedoucí auta | 50 / 20 (konfigurovatelné, strop 120 / 50) |
| Obyvatelé jako data (T0) | 5 000 na region bez znatelné ceny (< 0,2 ms průměrně) |
| Zaparkovaná auta (statická) | 300 v okruhu 250 m (MultiMesh, 1–3 draw cally) |
| Draw cally města | ≤ 150 (chodci instancováni po variantách) |
| Paměť | ≤ 64 B na obyvatele T0, ≤ 250 MB celkem včetně meshí a animací |

---

## 2. Co v APGE už je a co se použije

| Existující | Kde | Jak ho systém použije |
|---|---|---|
| `APGEVehicle` (RigidBody3D, profily, AI_TRAFFIC/AI_PARKED, `follow_route`, `drive_to`, světla, zvuky, poškození) | `module/apge_vehicle.*`, `vehicles/` | Plná fyzika jen v T3 (do ~60 m). Řízení převezme nový řidič `APGEDriverBrain` místo `traffic_brain.gd`. |
| `APGETrafficSpawner` | tamtéž | Zůstává jako jednoduchý režim bez města. Když je ve scéně APGECity, spawner se vypne a varuje (konfigurační varování). |
| `APGERoadProfile` (pruhy, šířka pruhu, čáry, chodníky vlevo/vpravo, obrubník, středový pás) | `module/apge_road.*` | Zdroj počtu a šířky pruhů a chodníků pro stavbu sítě pruhů a pěší sítě. |
| `APGEWorldPath` (Path3D, KIND_ROAD) a `APGERoadJunction` (ramena, obrys) | `module/apge_world_path.*` | Ručně kreslené silnice a křižovatky → síť pruhů. |
| Silnice z dat `roads/roads.json` (`type` primary/street/residential/service/track/footway…) a `APGETerrain.get_stream_roads` | `REGION_FORMAT.md` 3.5 | Silnice z geodat → síť pruhů po buňkách 256 m. Typ určí rychlost a přednost. |
| Budovy z dat (`archetype`, `entrances`) | `REGION_FORMAT.md` 3.4 | Automatická místa APGEPlace: domov, práce, obchod, s vchody. |
| Streaming buněk 256 m, regiony 4096 m | `apge_terrain_stream.*` | Síť pruhů a místa se načítají po buňkách se stejným klíčem. |
| `APGENPC` (CharacterBody3D, chování idle/patrol/wander/follow, NavigationAgent3D, dialog) | `module/apge_story_nodes.*` | Příběhová NPC dostanou volitelnou vlastnost `routine` (stejný systém rutin). Davové NPC jsou nový lehký `APGECitizen`. |
| `APGECharacter` (hráč) | `module/apge_character.*` | Zdroj pozice hráče, cíl reakcí, „pachatel“ událostí. |
| `APGENetwork`, `APGENetworkSync` (AUTHORITY_SERVER), `APGENetworkSpawner` | `module/apge_network*.h` | Transport. Nový kanál `APGECityNetSync` posílá kompaktní snímky (oddíl 12). |
| APGEStory save (skupina `apge_save`, `_apge_save` / `_apge_load`, formát 2) | `module/apge_story.*` | Uložení delt města (oddíl 13). |
| Persona (`PeParams.random(rng)`, `PRESETS`, `blend`, `PeBuilder.build` → KlayDocument, `pe_anim` idle/walk/run/talk/wave) | `persona/core/*.gd` | Generátor variant pro knihovnu davu (oddíl 11). |
| Klay (kostra = skupiny, animace, export .tscn) | `klay/` | Export variant a animací. Bake VAT textur pro levné chodce. |
| `APGEQuality` (předvolby Potato…Ultra, adaptivní efekty) | `module/apge_quality.*` | Předvolba určí hustotu a dosahy tierů (oddíl 16.4). |
| `APGEPerfOverlay` (F2), `APGEDebug2D` (F3) | ADR-545, 541 | Vlastní overlay města na F4 a řádek v F2. |
| Čas dne | `APGEAudioAmbience.time_of_day`, herní `GameDaylight` | Nový `APGEWorldClock` je jediný zdroj času. Ostatní se na něj napojí: obloha, ambience, rutiny, semafory, MHD. |

Poučení z ADR-580: vlastní logika agenta je levná, drahá je fyzika a počet těl. Proto fyzika jen v T3 a vzdálení
agenti spí.

---

## 3. Architektura

### 3.1 Vrstvy

```
┌────────────────────────── Scéna (uzly, editor) ───────────────────────────┐
│ APGECity ─┬─ APGEWorldClock                                               │
│           ├─ APGERoadNetwork (bake → APGELaneGraph)  APGETrafficSignal…    │
│           ├─ APGEWalkNetwork (bake → APGEWalkGraph)  APGECrosswalk…        │
│           ├─ APGEPlace / APGEScenarioPoint / APGEParkingArea              │
│           ├─ APGETransitStop + APGETransitLine (resource)                 │
│           ├─ APGEPopulationZone                                           │
│           └─ APGECityDebug, APGECityNetSync                               │
├────────────────────────── Jádro (C++, bez uzlů) ──────────────────────────┤
│ CityWorld: grafy, místa, agenti (SoA), plány, události, prostorový hash   │
│ Systémy: PlanSystem · TierSystem · PedSystem · TrafficSystem ·            │
│          JunctionSystem · TransitSystem · PerceptionSystem ·              │
│          ReactionSystem · ParkingSystem · NetSystem · SaveSystem          │
├────────────────────────── Prezentace (pooly) ─────────────────────────────┤
│ CitizenPool (APGECitizen T3) · CrowdRenderer (MultiMesh + VAT, T2)        │
│ VehiclePool (APGEVehicle T3) · TrafficRenderer (MultiMesh aut, T2)        │
│ ParkedRenderer (MultiMesh zaparkovaných)                                  │
└───────────────────────────────────────────────────────────────────────────┘
```

- **Jádro** nesahá na strom scény. Pracuje nad poli a dá se testovat headless bez renderu i bez fyziky.
- **Prezentace** čte stav jádra a jednou za snímek ho přenese do uzlů a MultiMeshů.
- **Uzly ve scéně** jsou autorská data a ovládání. Při startu se zaregistrují do jádra a dál žijí samy, třeba
  semafor kreslí svou barvu.

### 3.2 Úrovně podrobnosti simulace (tiery)

Vzdálenost se měří k **nejbližšímu hráči** (v MP ke všem hráčům, oddíl 12). Hodnoty platí pro předvolbu High,
oddíl 16.4 je mění podle kvality.

| Tier | Kdo | Co se počítá | Frekvence | Reprezentace |
|---|---|---|---|---|
| **T0 virtuální** | všichni obyvatelé regionu | nic průběžně; poloha = `plan.evaluate(t)` na požádání | při povýšení, při zápisu | 48–64 B v poli |
| **T1 hrubý** | do 350 m od hráče, mimo T2 | pohyb po hraně grafu (parametr `s`), jednoduché následování vozidla (IDM bez změn pruhu), čekání na semaforu podle fáze | 10 Hz, časově krájeno (každý agent 2 Hz, 5 skupin) | jen data |
| **T2 blízký** | do 120 m, nebo viditelný do 200 m | jako T1 + plynulá interpolace, změny pruhů (MOBIL), vyhýbání chodců na hraně, levný vizuál | 10 Hz simulace, vizuál každý snímek (interpolace) | chodci: MultiMesh + VAT, auta: MultiMesh karoserie + kola |
| **T3 aktivní** | nejbližších 25 chodců do 40 m a 8 aut do 60 m (strop) | plná postava, kostra a AnimationTree, lokální vyhýbání, vnímání (zrak, sluch), reakce, interakce s hráčem, fyzika auta | 30 Hz logika, fyzika ve fyzikálním kroku | `APGECitizen` / `APGEVehicle` z poolu |

Hystereze, aby agenti neskákali mezi tiery: povýšení při `d < R`, ponížení až při `d > R × 1,15` a nejdřív po
2 s v tieru. Do T3 se povyšuje podle priority, ne jen vzdálenosti:
`priorita = 1/d² × (viditelný ? 3 : 1) × (zapojený do události ? 10 : 1) × (míří k hráči ? 1,5 : 1)`.

**Přechody bez skoků:**

- **T0→T1**: `plan.evaluate(t)` dá aktivitu, místo nebo hranu a `s`. Je-li agent podle plánu uvnitř budovy, zůstane
  T0, dokud nemá vyjít. Vyjde ze dveří (vchod místa) přesně v plánovaný čas.
- **T1→T2**: přidá se instance do MultiMeshe na pozici z `s` a laterálního offsetu. Fáze chůze ve VAT =
  `hash(id) + ujetá vzdálenost / délka kroku`, takže se nohy neresetují.
- **T2→T3**: z poolu se vezme `APGECitizen`, nastaví se varianta Persony, pozice, rychlost a fáze animace (stejná
  normalizovaná fáze cyklu chůze). Instance z MultiMeshe zmizí ve stejném snímku. Pro auto: `APGEVehicle` dostane
  `linear_velocity` podle rychlosti v pruhu a stejný směr. Na 0,3 s se zapne „měkké převzetí“ (cílová pozice pruhu
  jako pružina), aby fyzika neodskočila.
- **Ponížení** je obrácený postup. Auto ve fyzice se před ponížením „přisaje“ zpět na nejbližší pruh (projekce na
  polyline, `s` a offset). Pokud je mimo silnici (nehoda), zůstane T3, dokud ho hráč nevidí, pak se odebere a
  agent pokračuje podle plánu jinou trasou (oddíl 8.9).
- **Spawn a despawn na očích hráče je zakázaný.** Kontroluje se kužel kamery plus jeden raycast na zakrytí podle
  rozpočtu. Výjimka: dveře budovy (vyjít a vejít je přirozené).

### 3.3 Vlákna a pořadí ve snímku

Pevný simulační krok 0,1 s (10 Hz) pro T1/T2. T3 logika běží v `_physics_process` s krokem fyziky.

```
Hlavní vlákno, snímek N:
 1. CityWorld.begin_frame(): čas z APGEWorldClock, pozice hráčů, kamery (pro viditelnost)
 2. Pokud uplynul simulační krok: pošli úlohy do WorkerThreadPool (viz níže) – čtou snímek stavu S(k),
    zapisují S(k+1) (double buffer polí)
 3. Mezitím na hlavním vlákně: T3 logika (vnímání, reakce, stavové automaty), raycasty (rozpočet)
 4. wait_for_group(): výsledky úloh
 5. TierSystem: povýšení a ponížení (max 4 spawny T3 a 30 změn T2 na snímek)
 6. Prezentace: zápis instancí MultiMeshů (jeden buffer na variantu, RenderingServer::multimesh_set_buffer),
    interpolace mezi S(k) a S(k+1) podle alpha
 7. Signály do skriptů jen při změně stavu (agent vstoupil do T3, událost, nahlášený zločin)

Úlohy na pracovních vláknech (WorkerThreadPool::add_group_task, dávky po 256 agentech):
 - TrafficSystem.step_lane(lane_batch)  – IDM po pruzích (agenti seřazení podle s v pruhu)
 - PedSystem.step_edges(edge_batch)     – chodci po hranách, vyhýbání na hraně
 - PlanSystem.advance(agent_batch)      – přechody mezi úseky plánu, rezervace slotů
 - PathSystem.solve(requests)           – A* nad grafy (fronta, max 64 hledání na krok, cache)
 - JunctionSystem.update()              – fáze semaforů, rezervace konfliktních zón (1 úloha)
```

Pravidla:

- Úlohy nesahají na uzly ani na `Object`. Čtou jen neměnná data grafů (po bake jsou read-only) a starý buffer stavu.
  Zapisují jen do své dávky.
- Interakce mezi dávkami (auto na konci pruhu potřebuje leadera v dalším pruhu) jdou přes „hraniční frontu“, kterou
  hlavní vlákno vyřeší po `wait`. Pruhy se zpracují v pořadí podle topologie, závislé dvojice v jedné dávce.
- Jedno vlákno je pro determinismus stejně dobré jako osm: výsledek nesmí záviset na rozdělení dávek. Proto se
  nepoužívají atomické „kdo dřív přijde“ a rezervace se řeší v pořadí podle ID.

### 3.4 Prostorový hash

Mřížka 16 × 16 m (klíč = `int64` z buňky). Obsahuje T1–T3 agenty a slouží pro vyhýbání, vnímání a hledání
sousedů. Přestavuje se po každém simulačním kroku jen pro agenty, kteří změnili buňku (seznam „přesunutých“).
Velikost buňky jde z ProjectSettings `apge/city/spatial_cell_m`.

---

## 4. Data: silniční síť pruhů, pěší síť, místa

### 4.1 `APGELaneGraph` (Resource, výsledek bake)

Neměnná data, binární (`.citygraph` = vlastní `ResourceFormatSaver`, little-endian, verze v hlavičce). Rozdělená
po buňkách 256 m kvůli streamingu. Každá buňka má vlastní blok a globální ID = (buňka << 16) | lokální index.

```
LaneNode        { id, pos: Vector3, kind: END|SPLIT|MERGE|JUNCTION_IN|JUNCTION_OUT|DEAD_END|BORDER, cell }
Lane            { id, from_node, to_node,
                  points: PackedVector3Array  // vzorkováno po 2 m, Y = povrch
                  cum_s:  PackedFloat32Array  // kumulativní délka
                  length, width, speed_limit_ms, kind: CAR|BUS|BIKE|TRAM,
                  road_class: PRIMARY|SECONDARY|STREET|RESIDENTIAL|SERVICE|TRACK,
                  left_neighbor, right_neighbor     // sousední pruh stejného směru (-1 = není)
                  parking_side: NONE|LEFT|RIGHT      // podélné stání podél pruhu
                  next_connectors[], prev_connectors[],
                  stop_line_s                       // kde stát před křižovatkou (s od začátku)
                  flags: ONE_WAY|NO_OVERTAKE|BUS_LANE|ROUNDABOUT|BRIDGE|TUNNEL }
Connector       { id, junction, in_lane, out_lane, turn: STRAIGHT|LEFT|RIGHT|UTURN,
                  curve points + cum_s (Bézier přes křižovatku, vzorkováno po 1 m),
                  priority: MAJOR|MINOR|SIGNAL_GROUP(n)|YIELD|STOP|ROUNDABOUT_ENTRY,
                  conflicts[]: { other_connector, s_self, s_other, kind: CROSS|MERGE|DIVERGE } }
Junction        { id, center, outline, arms[], connectors[], controller: NONE|PRIORITY|SIGNAL|ALL_WAY_STOP|ROUNDABOUT,
                  signal_node_path, crosswalks[] }
BorderLink      { lane, cell_from, cell_to }      // navázání pruhů přes hranice buněk
```

**Bake (APGERoadNetwork.bake()):**

1. **Zdroje:** `APGEWorldPath` (KIND_ROAD) ve scéně, `APGERoadJunction`, silnice z `roads.json` (typ
   primary/secondary/tertiary/street/residential/service/track; `footway/path/cycleway` jdou do pěší sítě) a
   ručně položené `APGELaneOverride` (oddíl 14).
2. **Počet pruhů:** z `APGERoadProfile.lanes` u WorldPath. U dat podle typu a šířky: primary ≥ 9 m → 2+2, jinak 1+1;
   service/track 1+1 s nižší rychlostí; `oneway` z OSM, pokud je v datech (rozšíření importéru:
   `oneway`, `lanes`, `maxspeed` v `roads.json` jako volitelná pole).
3. **Offset pruhů:** osa silnice → `±(i + 0,5) × lane_width` vpravo (nebo vlevo při `drive_on_left`), vzorkování
   2 m, vyhlazení zatáček (Chaikin 2×), Y z povrchu vozovky.
4. **Křižovatky:** kde se osy potkají do 4 m (data) nebo podle `APGERoadJunction.arms`. Pruhy se zkrátí na obrys
   křižovatky. Konektory pro všechny povolené odbočky: ze sousedního pruhu vpravo jen doprava a rovně, z levého
   doleva a rovně, u jednopruhu vše. Otočka jen na slepém konci.
5. **Konflikty:** průsečíky křivek konektorů (2D úsečky po 1 m, mřížka) → `s_self`, `s_other`. MERGE, když vedou
   do stejného výstupního pruhu.
6. **Přednost:** podle tříd silnic (vyšší třída = MAJOR). Stejné třídy: pravidlo pravé ruky (YIELD pro konektory
   zleva, přepínač `apge/city/right_hand_rule`). Semafor přepíše vše na SIGNAL_GROUP podle fází.
7. **Stop line:** 1,5 m před obrysem křižovatky. Před přechodem 2 m před pruhem přechodu.
8. **Validace:** slepé pruhy bez otočky, pruhy kratší než 4 m, nedosažitelné komponenty (Tarjan SCC). Výsledek
   jde do panelu Validate (oddíl 15) s odkazem na místo.
9. **Hierarchie pro hledání cest:** shluky po buňkách, hraniční uzly a předpočítané vzdálenosti mezi hraničními uzly
   shluku (HPA*). Stejný princip jako patent US11071916B2 (hrubý graf nad detailní sítí), vlastní implementace.

Bake v editoru trvá u jedné buňky do 50 ms. Celý region 4096 m (256 buněk) se peče na pozadí s progress barem a
ukládá se vedle regionu `roads/lanes_X_Z.citygraph`. Za hry se buňka načte z disku, nepeče se. Ručně kreslené
silnice se pečou do `res://.apge/city/<scéna>.citygraph` při uložení scény (dirty flag).

### 4.2 `APGEWalkGraph` (pěší síť)

```
WalkNode { id, pos, kind: CORNER|CROSSING_END|ENTRANCE|SLOT|PLAZA_EDGE|STOP|BORDER }
WalkEdge { id, a, b, points (po 2 m), width, kind: SIDEWALK|FOOTWAY|CROSSWALK|PLAZA|STAIRS|PATH|INDOOR_LINK,
           crosswalk_id (-1), signal_group, surface, lighting(0–1 v noci), flags: NO_NIGHT|PARK }
WalkArea { id, polygon, kind: PLAZA|PARK|PARKING_LOT, entry_nodes[] }  // volný pohyb uvnitř polygonu
```

Zdroje:

- Chodníky z `APGERoadProfile.sidewalk_left/right`: hrana po obou stranách pruhů s offsetem
  `šířka vozovky/2 + obrubník + sidewalk_width/2`, šířka = sidewalk_width.
- Silnice z dat bez profilu: typ `street/residential` dostane chodníky 2 m automaticky (přepínač
  `auto_sidewalks` v APGEWalkNetwork), `primary` jen ve vybraných zónách (`APGEPopulationZone.urban`).
- `footway/path` z `roads.json`, ruční `APGEWalkPath` (Path3D) a `APGEWalkArea` (polygon).
- Rohy křižovatek se propojí obloukem chodníku. Přechody: `APGECrosswalk` ručně, nebo automaticky na každém rameni
  křižovatky s chodníky (`auto_crosswalks`), mimo křižovatky každých 250 m na ulicích typu street.
- Vchody budov (`entrances` z dat, `APGEPlace.entrances`) se připojí kolmo na nejbližší chodník (INDOOR_LINK).

### 4.3 `APGEPlace` a sloty

Místo = cíl rutiny. Uzel (Node3D) nebo záznam z dat budov.

```
Place { id, kind tags: HOME|WORK|SHOP|FOOD|BAR|SCHOOL|PARK|CHURCH|HOSPITAL|STATION|GAS|OFFICE|FACTORY|ANY,
        entrances[] (walk node + směr), capacity_inside, residents[] / workers[] (přiřadí bake populace),
        hours: týdenní maska (7 × 24 h bitů), parking: odkaz na APGEParkingArea, slots[] }
Slot  { id, pos, yaw, kind: BENCH|STAND|LEAN|SMOKE|PHONE|ATM|COUNTER|VENDOR|WINDOW_SHOP|BUS_WAIT|SEAT_TABLE|
        DOG_WALK_LOOP|JOG_LOOP|CUSTOM(name), capacity (1–n), activity_hint, animation_set, facing_target }
```

- **Z dat budov:** `archetype` → tagy (`family_house`/`apartment` → HOME s kapacitou podle plochy a počtu pater,
  `office` → WORK/OFFICE, `shop` → SHOP+WORK, `industrial` → FACTORY+WORK). Vchody z `entrances`, jinak
  `entrance_dir`.
- **Ručně:** APGEPlace s dětmi `APGEScenarioPoint` (= slot). Ve scéně se kreslí ikonou a šipkou směru.
- Rezervace slotu: `slot_reserve(slot, agent, t_from, t_to)` v plánu (oddíl 6.4). Plný slot = jiný slot stejného
  druhu do 60 m, jinak náhradní aktivita.

---

## 5. Obyvatelé: identita, archetypy, determinismus

### 5.1 Záznam obyvatele (T0, struktura polí v `CityAgents`)

| Pole | Typ | Bajty | Popis |
|---|---|---|---|
| `id` | uint32 | 4 | stabilní ID: `(region_hash << 20) | index`; v MP i v save |
| `seed` | uint32 | 4 | `pcg_hash(world_seed, id)` |
| `archetype` | uint8 | 1 | index v `APGECityPopulation.archetypes` |
| `variant` | uint16 | 2 | varianta Persony v knihovně davu (oddíl 11) |
| `tint` | uint32 | 4 | 4 × 8 bit: barva vršku, spodku, odstín pleti, vlasy (instance uniform) |
| `traits` | uint32 | 4 | 8 × 4 bit: odvaha, zvědavost, agresivita, zdvořilost, spěch, pečlivost řidiče, společenskost, poslušnost pravidel |
| `home_place`, `work_place` | uint32 ×2 | 8 | ID míst |
| `vehicle` | uint32 | 4 | ID vlastního auta (−1 = nemá), auto je také záznam (oddíl 8.7) |
| `tier` | uint8 | 1 | T0–T3 |
| `flags` | uint16 | 2 | DEAD, INJURED, ARRESTED, RELOCATED, STORY (příběhové NPC), PERSISTENT, NO_DESPAWN, IN_VEHICLE, IN_BUILDING |
| `plan_day` | uint16 | 2 | den, pro který je plán spočítaný |
| `plan_ref` | uint32 | 4 | index do sdíleného bufferu úseků plánu (oddíl 6.3) |
| `mem_ref` | uint32 | 4 | index do paměti (oddíl 10.5), −1 = prázdná |
| `override_ref` | uint32 | 4 | delta proti generovanému stavu (oddíl 13), −1 = žádná |
| rezerva | | 4–12 | zarovnání na 64 B |

T1 a vyšší mají navíc „živý“ stav v samostatných polích (index z mapy id → slot):
`edge/lane`, `s`, `lateral`, `speed`, `accel`, `heading`, `state` (stavový automat), `state_t`, `target_slot`,
`path` (odkaz na cestu v cache), `alert` (0–255), `group_id`.

### 5.2 Generování populace (`APGECityPopulation`, bake i za hry)

Populace se **negeneruje náhodně za hry**. Je to deterministická funkce (seed světa, místa v regionu):

1. Pro každé HOME místo: počet obyvatel = `round(capacity × occupancy)` (occupancy ze zóny, výchozí 0,85).
   Domácnost: archetypy podle tabulky rozložení zóny (např. 35 % pracující dospělí, 15 % studenti, 15 % důchodci,
   10 % teenageři…). Rodina sdílí příjmení, home a jedno nebo dvě auta.
2. Práce: každý pracující dostane WORK místo s volnou kapacitou. Váha = `kapacita / (1 + vzdálenost_km²)`, takže
   většina pracuje blízko a pár lidí dojíždí. Studenti dostanou SCHOOL, důchodci nic.
3. Auto: pravděpodobnost z archetypu × zóny (venkov víc). Auto má domovské parkování: místo HOME → parking area
   → slot, jinak podélné stání nejblíž domovu.
4. Vzhled: `variant` z archetypu (vážený výběr z variant knihovny), `tint` z palety archetypu (seed).
5. Výsledek se dá upéct do `region/population.bin` (rychlé načtení), ale jde i spočítat při načtení buňky
   (5 000 obyvatel za ~3 ms na 1 jádře). Bake je jen cache, data se z něj musí dát vždy zrekonstruovat.

Příběhová NPC (APGENPC nebo APGECitizen s `persistent = true` ve scéně) nejsou z generátoru. Mají ručně zadaný
domov, práci a rutinu a ID z hashe cesty v projektu (`story:<scéna>:<cesta>`), aby byla stabilní.

### 5.3 RNG a determinismus

- `PCG32` (64bit stav, výstup 32 bit) v `core/city/city_rng.h`. Seed = `hash(world_seed, id, day, purpose)`,
  kde `purpose` je konstanta pro každý účel (výběr aktivity, rychlost chůze, barva…). Stejný vstup dá všude
  stejný výsledek. Nezávisí na pořadí volání ani na počtu vláken.
- Čas simulace je `int64` v milisekundách herního času (`APGEWorldClock.get_sim_ms()`). Plán pracuje v minutách
  (int32). Polohy jsou float, ale rozhodnutí (kdo projede křižovatku) se dělají na pevné mřížce času (krok
  100 ms) a s ID jako rozhodčím při shodě.
- Plovoucí výpočty pohybu se v MP nesynchronizují deterministicky (různé CPU). Řeší to autorita serveru
  (oddíl 12). Determinismus je potřeba hlavně pro T0 plány, jízdní řády a fáze semaforů. Ty klient počítá sám a
  nemusí se posílat.

---

## 6. Rutiny a aktivity (RDR2 / GTA)

Co víme veřejně: RDR2 a GTA mají rozvrhy NPC po hodinách, scénáře (body s animacemi: lavička, kouření, opření),
reakce podle povahy a paměť na hráče. Konkrétní interní implementace Rockstaru veřejná není. Níže je vlastní
návrh se stejným cílem.

### 6.1 Tři vrstvy rozhodování

1. **Denní rozvrh (Routine)** – kostra dne po časových blocích: spánek, práce, oběd, cesta domů, volno.
2. **Výběr aktivity v bloku (utility)** – blok „volno 17:00–21:00“ dá na výběr třeba obchod, park, bar, procházku
   se psem nebo zůstat doma. Vybere se podle skóre (potřeby, povaha, počasí, vzdálenost, otevírací doba) a
   deterministického šumu ze seedu.
3. **Kroky aktivity (Activity steps)** – co přesně dělá na místě: dojít ke slotu, sednout, číst noviny 5–15 min,
   vstát, odejít. Na T3 se kroky přehrávají animacemi, na T0/T1 je to jen čas.

Potřeby jsou záměrně jednoduché (4 hodnoty 0–1, lineární růst a pokles podle aktivit): energie, hlad,
společnost, zábava. Ovlivňují jen skóre ve vrstvě 2. Hlavní slovo má rozvrh, aby byl svět čitelný a
předvídatelný jako v RDR2, ne chaotický jako v The Sims.

### 6.2 Resources

**`APGERoutine`** (Resource, `.tres`), seznam bloků:

```
RoutineBlock {
  start_min, end_min          // 0–1440, může přesáhnout půlnoc (end < start)
  jitter_min                  // náhodný posun začátku ±jitter (seed agenta a dne) – lidé nevstávají všichni v 7:00
  weekdays: bitmask           // Po–Ne
  kind: FIXED | CHOICE
  // FIXED: jedna aktivita
  activity: APGEActivity, place_tag | place_ref (HOME, WORK, NEAREST:SHOP, SPECIFIC:<id>)
  // CHOICE: několik možností se skóre
  options: [ { activity, place_tag, base_weight, need_effects, conditions } ]
  conditions: weather (dry/rain/snow), temperature range, min_light, flags hráče (např. "curfew")
  travel: AUTO | WALK | CAR | BUS     // AUTO = auto, když má a je to dál než car_threshold_m
  priority                    // při kolizi bloků vyhrává vyšší
}
```

**`APGEActivity`** (Resource), krokový skript bez kódu:

```
APGEActivity {
  id, display_name, icon
  duration_min: Vector2i          // když blok nedá pevný konec
  slot_kinds: [BENCH, LEAN…]      // jaký slot potřebuje (prázdné = kdekoli v místě nebo uvnitř budovy)
  indoor: bool                    // true = proběhne uvnitř (agent zmizí ve vchodu, T0)
  steps: [ ActivityStep ]
  interruptible: 0–3              // jak snadno ji přeruší událost (0 = vůbec, sen)
  need_effects: {energy: +0.3/h, hunger: -0.1/h…}
  props: [ { scene, attach_bone, on_step } ]   // noviny, telefon, cigareta, kufřík, taška
  barks: [ "greet", "complain_rain" ]          // klíče řečí (oddíl 10.7)
}
ActivityStep {
  op: GOTO_SLOT | PLAY | LOOP | WAIT | FACE | USE_PROP | DROP_PROP | SAY | ENTER_BUILDING | EXIT_BUILDING |
      WANDER_AREA | FOLLOW_LOOP (pes, jogging) | QUEUE (fronta u pultu, bankomatu, zastávky) | CALL (signál skriptu)
  anim: StringName (z animační sady Persony), loop: bool, time_min_max: Vector2
  probability: float              // krok se může přeskočit (varianta chování)
}
```

Knihovna v1 (dodá se hotová, uživatel ji může kopírovat a upravovat): `sleep`, `home_idle` (indoor),
`work_office` (indoor), `work_shop_counter` (slot COUNTER, za pultem venku nebo uvnitř), `work_outdoor`
(zametání, stavba – slot CUSTOM), `commute`, `shopping` (indoor + WINDOW_SHOP), `eat_out` (indoor nebo
SEAT_TABLE), `sit_bench` (BENCH, noviny / telefon / krmení holubů), `smoke_break` (SMOKE u vchodu práce),
`phone_call` (STAND, chůze tam a zpět), `walk_dog` (DOG_WALK_LOOP, pes je doprovodný agent, oddíl 7.6),
`jog` (JOG_LOOP), `wait_bus` (BUS_WAIT + QUEUE), `window_shop`, `drink_bar` (indoor, v noci odchází opilý =
pomalejší chůze a vrávorání), `atm` (ATM + QUEUE), `chat_group` (skupinka 2–4 u slotu STAND, v1 jen animace bez
dialogu), `go_to_church` (neděle), `school` (indoor), `kids_play` (PARK, mimo v1 – děti nejsou v 24 variantách).

Rutiny v1 (po archetypech, oddíl 11): `office_worker`, `shop_worker`, `manual_worker`, `student`, `retiree`,
`athlete`, `night_owl` (bar, práce v noci), `homemaker`. Každá má 6–10 bloků s CHOICE ve volnu.

### 6.3 Denní plán (Plan) – srdce determinismu

Ve 00:00 herního dne (nebo při načtení buňky) PlanSystem pro každého obyvatele spočítá **plán dne** = seznam
úseků. Výpočet je líný, dělá se teprve, když je agent potřeba (T1+) nebo se na něj někdo ptá. Pak se cachuje
pro daný den.

```
PlanLeg {                     // 16 B
  t0_min, t1_min : int16
  kind : STAY | TRAVEL
  // STAY
  place_id, slot_id (−1), activity_id
  // TRAVEL
  mode : WALK | CAR | BUS | BIKE
  route_ref : index do cache tras (posloupnost hran/pruhů + délky), from_entrance, to_entrance
}
```

Algoritmus (bez hledání cest na T0, odhad časů):

1. Bloky rutiny pro den (weekday mask, jitter ze seedu, podmínky počasí z předpovědi APGEWorldClock).
2. CHOICE: skóre `w = base_weight × f(potřeby v čase bloku) × povaha × (otevřeno ? 1 : 0) × 1/(1+d/800 m)
   × šum(seed)`. Potřeby se v plánu jen odhadují integrací efektů předchozích úseků.
3. Mezi úseky STAY vloží TRAVEL. Doba cesty = vzdálenost po grafu / rychlost režimu (chůze 1,3 m/s ×
   povaha, auto průměr 8 m/s ve městě, bus podle jízdního řádu: čekání do odjezdu + jízda). Vzdálenost se
   bere z hierarchické tabulky shluků (HPA*, oddíl 4.1), přesná cesta se hledá až při T1.
4. Konflikty času (cesta se nevejde) se řeší posunem začátku další aktivity a zkrácením. Pokud blok vypadne
   úplně, zapíše se do ladicího logu (validace rutin).
5. Výsledek je pole 8–20 úseků. Sdílený buffer pro všechny agenty, `plan_ref` je offset.

`plan.evaluate(t)` → (úsek, progres 0–1). Pro TRAVEL se z progresu dopočítá `s` po trase. Při první
skutečné cestě (T1) se trasa najde přesně a časy úseku se upraví podle skutečné délky. Rozdíl se přenese do
dalšího úseku (agent přijde do práce o 2 min později). Pro T0 se dál počítá s odhadem, takže nikdy nevznikne
„teleport“.

**Pozdní změny plánu** (přepočet od teď do konce dne): událost (útěk, svědectví), zavřený obchod, uzavřená
silnice, déšť, zásah skriptu (`APGECity.set_agent_override(id, …)`).

### 6.4 Sloty a fronty

- `slot_reserve` při plánování (T0) je jen „měkká“ rezervace v tabulce (slot, interval). Kolize vyřeší pořadí ID.
  Druhý agent dostane jiný slot nebo frontu.
- Fronta (QUEUE): slot má `queue_dir` a rozestup 0,8 m. Pozice ve frontě = pořadí příchodu. Na T0 se fronta jen
  započítá do času (M/M/1 odhad s kapacitou slotu).
- Lavička s kapacitou 3: tři „sedací body“ na offsetu, agent si vybere nejvzdálenější od ostatních
  (lidé si nesedají vedle sebe, když nemusí).

### 6.5 Příběhová NPC a skripty

- `APGENPC.routine` (nové pole, volitelné) a `APGECitizen` umístěný ručně (`persistent`) používají stejné
  plánování. Story může rutinu přepsat (`APGECity.push_activity(id, activity, place, until)`), pak se vrátí.
- Signály: `agent_activity_started(id, activity)`, `agent_arrived(id, place)`, `agent_entered_building(id, place)`.
  Kvůli výkonu se vysílají jen pro agenty s příznakem `STORY` nebo `WATCHED` (`APGECity.watch(id)`).
- Rutina jde testovat v editoru: panel Routine Preview (oddíl 15.4) ukáže časovou osu dne jednoho obyvatele a
  přehraje ho na mapě zrychleně.

---

## 7. Chodci

### 7.1 Pohyb po pěší síti (T1/T2)

- Agent jde po hraně `edge` s parametrem `s` a **laterálním offsetem** `lateral` (−w/2…w/2). Při chůzi drží
  vpravo (`lateral` cíl = +w/4, podle `drive_on_left` vlevo), proti sobě jdoucí se tak míjejí sami.
- Rychlost chůze: 1,1–1,6 m/s podle archetypu a povahy (spěch), starší 0,9, běh 3,5–5. Déšť +15 % (spěch),
  bez deštníku.
- Na T1/T2 se vyhýbá jen podélně a laterálně na hraně: jednoduchý model sledování (nejbližší před sebou na hraně
  ve stejném směru → zpomal na jeho rychlost, nebo předběhni změnou offsetu, když je místo).
  O(n) na hranu se seřazením podle `s`.
- Cesty se hledají A* nad WalkGraph (vzdálenost + penalizace: přechod bez semaforu +15 m, schody +5 m,
  NO_NIGHT v noci +200 m, nevlídné osvětlení v noci × (2 − lighting)). Cache tras: klíč (from, to, den/noc),
  LRU 4 096 záznamů. Většina obyvatel chodí pořád stejně (domov ↔ práce), takže zásah cache je vysoký.

### 7.2 T3: lokální vyhýbání

- Vlastní lehký **RVO/ORCA** v C++ (bez NavigationServer avoidance, kvůli kontrole nákladů a determinismu na
  serveru): sousedé z prostorového hashe do 4 m, max 6 nejbližších, časový horizont 2 s. Překážky: hrany chodníku
  (obrubník jako úsečka), sloupy lamp a stromy z dat (statické kruhy z buněk), hráč a T3 auta (kapsle s
  predikcí 1 s).
- Pozice na zemi: výška z polyline hrany (Y vzorků), mimo hranu (útěk) raycast dolů jednou za 4 snímky.
  **Žádný CharacterBody3D a move_and_slide** u chodců. Kolize s hráčem řeší kapsle hráče a RVO a odstrčení
  (impuls) při kontaktu.
- Mimo síť (útěk, reakce, cíl hráčem) se použije navmesh buňky. `NavigationRegion3D` se peče po buňkách v editoru
  (volitelně, `APGEWalkNetwork.bake_navmesh`). Když navmesh chybí, útěk jde po pěší síti od zdroje nebezpečí.

### 7.3 Přechody a semafory pro chodce

- Hrana CROSSWALK má `crosswalk_id`. Před vstupem agent zkontroluje:
  - **se semaforem:** fáze chodců zelená a zbývá aspoň `délka / rychlost + 1 s`. Jinak čeká na čekacím bodě
    (WAIT u CROSSING_END, rozestup ve shluku). Při zelené jdou všichni.
    Povaha „poslušnost pravidel“ < 0,2 = 10 % šance přejít na červenou, když nic nejede (raycast nebo dotaz na
    obsazení konfliktních pruhů v příštích 6 s).
  - **bez semaforu (zebra):** zeptá se TrafficSystem, jestli se nějaké auto v příslušných pruzích nedostane na
    přechod dřív než za `čas přechodu + 1,5 s`. Pokud ano a auto už nemůže bezpečně zastavit, počká.
    Jinak vstoupí a **zarezervuje přechod**, auta před ním zastaví (oddíl 8.4).
- Přecházení mimo přechod (jaywalking) jen T3 a jen při útěku nebo u povahy s nízkou poslušností na ulicích
  RESIDENTIAL. Vždy přes rezervaci konfliktních pruhů.

### 7.4 Vstup do budovy a výstup

- Úsek STAY s `indoor = true` začíná dojitím k vchodu (ENTRANCE). U dveří se na T3 přehraje `open_door` (0,8 s),
  na T2 jen zmizí v prahu (pokud hráč nekouká přímo, jinak počká na krok animace). Pak T0 s příznakem
  IN_BUILDING.
- Výstup v čase `t1` úseku: povýšení na T1/T2/T3 přímo ve vchodu (spawn ve dveřích je povolený i na očích hráče).
- Kapacita vchodu: max 1 osoba za 1,2 s (fronta u dveří, plynulé).

### 7.5 Skupiny (v1 minimálně)

Rodina nebo pár s úsekem plánu, který začíná na stejném místě ve stejný čas a míří stejně, se spojí do skupiny:
jeden vede (cesta), ostatní drží offset ve formaci (vedle sebe, za sebou na úzkém chodníku). Na T0/T1 se počítá jen
vedoucí. Vztahy a rozhovory mimo v1.

### 7.6 Doprovodní agenti (pes)

Aktivita `walk_dog` vytvoří doprovodného agenta (archetyp `dog`, model z APGEAnimal / Klay zvířat), který není
obyvatel. Jeho ID je odvozené od majitele, sleduje ho na vodítku (pružina 1,5 m, čichání u stromů a lamp).
Mimo v1 jde vypnout `allow_pets`.

### 7.7 Animace chodců

- **T3:** `APGECitizen` má `Skeleton3D` z Persony, `AnimationTree` s BlendSpace1D (idle → walk → run podle
  rychlosti), OneShot pro akce a vrstvu horní poloviny těla (telefon, taška, deštník). Sady animací jsou sdílené
  `AnimationLibrary` (Persona má jednu kostru pro všechny, NAVRH_Persona.md).
  Aktualizace AnimationTree: `callback_mode_process = MANUAL`, CityPresentation volá `advance()`. Do 15 m každý
  snímek, 15–40 m každý druhý snímek s dvojnásobným delta.
- **T2:** Vertex Animation Texture (VAT): pro každou variantu a animaci (idle, walk, run, sit, stand_talk,
  phone) se při exportu z Persony upeče textura pozic vrcholů (RGBA16F, 30 fps, 1 řádek = 1 snímek). Shader
  čte snímek podle `INSTANCE_CUSTOM` (animace, fáze, rychlost přehrávání). Jeden MultiMesh na variantu, takže
  všichni chodci jedné varianty jsou 1 draw call. PS1 postava má kolem 700–1 500 vrcholů, textura chůze
  1 s = 30 × 1 500 × 8 B = 360 kB.
  Alternativa bez VAT (fallback na slabém GPU nebo Compatibility rendereru): „animace podle LOD“, statická póza
  chůze na 4 fáze (4 meshe) a přepínání podle fáze.
- **Rekvizity** (taška, deštník, telefon, kufřík) na T3 jako BoneAttachment3D. Na T2 jen deštník (jednoduchý mesh
  v MultiMeshi na pozici hlavy) a taška zapečená ve variantě.

---

## 8. Provoz

### 8.1 Řidič – podélný model (IDM)

Každé auto v T1–T3 má řidiče s parametry z povahy (pečlivost řidiče, spěch) a profilu auta (`APGEVehicleProfile`:
zrychlení, brzdy, max rychlost).

Intelligent Driver Model (Treiber 2000), veřejně popsaný a deterministický:

```
a = a_max · [ 1 − (v / v0)^4 − (s*(v, Δv) / gap)^2 ]
s* = s0 + v·T + v·Δv / (2·√(a_max·b))
```

| Parametr | Rozsah (seed) | Poznámka |
|---|---|---|
| `v0` (chtěná rychlost) | limit × 0,9–1,15 | spěchající ×1,15, opatrný ×0,9; v noci +5 % |
| `T` (časový odstup) | 1,0–1,8 s | |
| `s0` (min. mezera) | 1,5–2,5 m | |
| `a_max` | z profilu × 0,7–1,0 | |
| `b` (pohodlné brzdění) | 2,0–3,0 m/s² | |

„Leader“ je nejbližší překážka před autem na jeho trase (ne jen v pruhu): auto v pruhu, auto v konektoru,
**virtuální stojící překážka** na stop line (červená, STOP, YIELD bez mezery, plný výjezd z křižovatky),
chodec na přechodu, konec trasy (parkování). Hledá se po trase dopředu do `max(50 m, v·4 s)`.

Pruhy si drží seřazený seznam aut podle `s` (vkládání při vstupu do pruhu, posun při předjetí). Leader v pruhu je
O(1), přes hranice pruhu přes seznamy navazujících konektorů a pruhů.

### 8.2 Změna pruhu (MOBIL) – jen T2 a T3

Auto zvažuje změnu, když (a) pro trasu potřebuje jiný pruh (odbočení za < 150 m: povinná změna), nebo (b) by v
sousedním pruhu jelo rychleji (volitelná změna). Kritérium MOBIL: bezpečné zpomalení nového následníka
`> −b_safe` (4 m/s²) a zisk `> práh` (0,2 m/s²) se zdvořilostí `p` z povahy (0–0,5). Manévr trvá 3–4 s
(laterální interpolace offsetu, blinkr). Na T1 se pruh mění jen „logicky“ hned, když je to nutné kvůli trase.

### 8.3 Křižovatky – přednost a rezervace konfliktů

JunctionSystem drží pro každý konektor tabulku **rezervací konfliktních bodů** (časová okna, kdy jím projede
které auto). Postup auta před stop line:

1. Spočítá předpokládaný čas vjezdu a průjezdu každým konfliktním bodem svého konektoru (podle IDM a profilu
   rychlosti v zatáčce: `v_turn = √(a_lat · r)`, `a_lat` = 2,5–3,5 m/s²).
2. **Semafor:** zelená a v okamžiku vjezdu bude ještě zelená, nebo oranžová a nestihne zastavit (`v² / 2b > vzdálenost`).
3. **Přednost:** projede, pokud žádná rezervace vyšší priority nekoliduje s jeho okny ± bezpečnostní
   odstup (1,5 s CROSS, 1,0 s MERGE). Vedlejší silnice čeká na mezeru (gap acceptance 4–7 s podle povahy).
4. **STOP:** úplné zastavení 1 s na stop line, pak jako YIELD. ALL_WAY_STOP = pořadí příjezdu.
5. **Kruhový objezd:** vjezd = YIELD vůči konektorům uvnitř.
6. Když projede, zapíše svá okna. Při zpoždění o víc než 0,5 s okna aktualizuje (posune).
7. **Zablokovaná křižovatka:** do křižovatky se nevjede, pokud výstupní pruh nemá místo na celé auto + s0
   („nevjíždět do křižovatky, když nelze projet“).
8. Deadlock pojistka: když všichni čekají déle než 20 s, vjede auto s nejnižším ID (zdvořilostní „mrknutí“).

Rezervace se dělají v pevném pořadí podle (čas příjezdu na stop line, ID), aby výsledek nezávisel na vláknech.

### 8.4 Semafory (`APGETrafficSignal`)

- Uzel na `APGERoadJunction` (nebo kdekoli s odkazem na junction). Program: seznam **fází**, každá = množina
  signálních skupin (konektory a přechody) se zelenou, doba zelené, oranžová 3 s, celá červená 1–2 s.
  Výchozí program se vygeneruje z ramen: 2 fáze (sever–jih, východ–západ), levé odbočení s podmíněnou
  zelenou (YIELD vůči protisměru), chodci zelenou souběžně s rovnoběžným směrem.
- Čas fáze = funkce `sim_ms` a `offset_ms` (koordinace zelené vlny po ulici: offset = vzdálenost / 13 m/s).
  Proto ho všichni klienti v MP spočítají stejně a nic se neposílá.
- Volitelně **adaptivní** program (detektory = počet čekajících ve frontách): prodloužení zelené max o 50 %.
  Adaptivní stav se v MP posílá (1 bajt fáze + 2 bajty času na změnu).
- Vizuál: modely semaforů (Klay, sada), světla jako emisivní materiál (instance uniform) a malé
  OmniLight3D jen do 40 m od kamery v noci. Bez světel = levné.
- Tlačítko pro chodce (`ped_button`): fáze chodců jen na požádání.
- Signály: `phase_changed(phase)`.

### 8.5 Přechody pro auta

Rezervace přechodu chodcem (7.3) vytvoří v konfliktních pruzích virtuální překážku na stop line přechodu. Auto
zastaví, pokud může (`v² / 2b_max < vzdálenost`). Jinak projede a chodec počká (to je i ochrana proti
rezervaci těsně před autem). Řidič s nízkou pečlivostí nezastaví, když chodec ještě nevstoupil (jen čeká).

### 8.6 Trasa auta

- Cíl z plánu (parking u práce, u obchodu, doma). A* nad LaneGraph s cenou = čas (délka / rychlostní limit +
  penalizace odbočení vlevo +6 s, semafor +10 s průměr, hustota z poslední minuty × 1,5). HPA* pro dlouhé trasy
  (oddíl 4.1), přesná cesta jen v aktuálním a dalším shluku. Zbytek se dohledává cestou.
- **Ambientní auta** (průjezdní provoz bez obyvatel, oddíl 8.8) mají trasu jen „náhodně dál“: na každém
  konektoru výběr podle vah (rovně 0,6, vpravo 0,2, vlevo 0,2, hlavní silnice ×2).
- Uzavřená silnice (`APGECity.close_lane(id)`, havárie, roadblock ze skriptu): přepočet tras aut, která ji mají v
  příštích 500 m. Ostatní při vjezdu do shluku.

### 8.7 Parkování a vlastní auta

- **`APGEParkingArea`** (Node3D s polygonem nebo obdélníkem): generuje řady stání (šířka 2,5, délka 5, úhel
  90/60/45/0 – podélné), vjezd a výjezd napojený na pruh (konektor typu PARKING). Stání jsou sloty.
- **Podélné stání** podél pruhu (`parking_side`) po 6 m, jen kde není křižovatka, přechod, zastávka nebo vjezd
  (bake to odstraní).
- **`APGEParkingSpot`** – jedno ruční stání (garáž u domu).
- **Zaparkovaná auta jako data:** záznam auta `{id, profile, paint, owner, spot_id, state: PARKED|DRIVING|
  ABANDONED|WRECK, damage}`. Do 250 m od hráče je kreslí ParkedRenderer jako MultiMesh (karoserie po profilech).
  Při přiblížení na 15 m nebo interakci (hráč chce nastoupit nebo do něj narazí) se nahradí plným `APGEVehicle`
  (AI_PARKED) z poolu. Plná auta po odchodu hráče a 60 s bez pozornosti zpátky do dat.
- **Manévr zaparkování a vyjetí** (T2/T3): předpočítaná Bézierova křivka ze stání do pruhu (dopředu ven z
  kolmého stání pozpátku, podélné 2 oblouky). IDM s nízkou rychlostí. Ostatní auta za ním čekají (virtuální
  překážka). T1 manévr přeskočí (30 s čas). Když je stání obsazené (hráč tam nechal auto), najde se volné do
  150 m, jinak podélné stání.
- **Řidič vystoupí** → stane se chodcem: animace `car_exit` u dveří (APGEVehicle už má nastupování dveřmi), auto
  zamkne, pípnutí a zablikání. Opačně `car_enter`. Na T0/T1 je to jen čas 15 s.
- Krádež auta hráčem = událost `VEHICLE_THEFT` s majitelem jako obětí (oddíl 10).

### 8.8 Ambientní provoz a hustota

Plány obyvatel nedají dost aut na hlavních silnicích (průjezdní doprava z jiných obcí). Proto
**`APGEPopulationZone`** (oblast, polygon nebo AABB) určuje cílovou hustotu podle typu silnice a hodiny dne
(křivka 24 bodů, výchozí špičky 7–9 a 16–18). TrafficSystem doplní T1 auta na **hranicích** oblasti zájmu
(okraj 350 m) a mimo zorné pole. Odebere je, když opustí oblast. Ambientní auta mají seed z (čas spawnu, místo),
takže jsou v MP deterministická jen přes server (posílají se jako ostatní, oddíl 12).

Strop počtu (výchozí High): T1 aut 120, viditelných (T2 + T3) 20, z toho T3 8. Když je obyvatel s autem víc, mají přednost (konzistence
světa) a ambientní se nedoplňují.

### 8.9 Nehody a odchylky

- T3 auto ve fyzice může narazit. Pak má stav CRASHED: řidič vystoupí (reakce oddíl 10), auto zůstane jako data
  WRECK, dokud ho hráč nevidí 120 s. Pak zmizí (odtah) a pruh se uvolní.
- Pomalé auto před sebou na jednopruhu (traktor) → předjíždění v protisměru jen na úsecích bez NO_OVERTAKE, s
  kontrolou protisměru (rezervace úseku).
- Zaseknutí (rychlost < 0,5 m/s 15 s bez důvodu leadera) → teleport-oprava jen mimo zorné pole: přesun na `s + 10 m`,
  na očích nouzové objetí (T3 přepne na řízení `drive_to` APGEVehicle).

### 8.10 Prezentace aut T2

MultiMesh na profil (karoserie) + MultiMesh kol (4 instance na auto, otáčení kol přes INSTANCE_CUSTOM). Barva
laku jako instance color. Světla (brzdová, blinkry, potkávací v noci) jako emisivní oblasti v textuře řízené
instance custom bity. Žádné Light3D. Kolize na T2 nejsou potřeba (hráč T2 auto nikdy nedosáhne, převezme se
na 60 m do T3).

---

## 9. MHD

### 9.1 Data

- **`APGETransitStop`** (Node3D): pozice nástupiště u chodníku, napojení na pruh (`stop_s` na pruhu, záliv
  `bay = true` mimo jízdní pruh), čekací slot BUS_WAIT (lavička, přístřešek, cedule s jízdním řádem). Jméno.
- **`APGETransitLine`** (Resource): číslo a barva linky, profil vozidla (autobus z APGEVehicleProfile
  `bus`, později tramvaj), seznam zastávek v pořadí (NodePath nebo ID), směr (tam a zpět, okružní),
  jízdní řád jako **interval podle hodiny dne** (např. 6–9 h po 10 min, 9–15 po 20, 22–5 nejezdí), doba stání
  na zastávce 20 s, kapacita 60.
- Trasa mezi zastávkami se najde v LaneGraph (pruhy BUS mají přednost, BUS_LANE jen pro bus) při bake a uloží
  do linky jako posloupnost pruhů a konektorů s délkami.

### 9.2 Simulace

- **Každý spoj je deterministický**: odjezd z konečné `k × interval`, poloha = `f(sim_ms − odjezd)` po trase s
  profilem rychlosti (průměr 7 m/s + stání). To platí v T0/T1. Spoje existují jen jako data a každý klient je
  spočítá stejně.
- V T2/T3 jede bus jako ostatní auta (IDM, semafory, rezervace). Zpoždění proti řádu se zapamatuje a dožene
  (rychlejší výstup) nebo přenese, max 3 min. Server ho posílá v MP jako odchylku.
- Na zastávce: zastaví v zálivu nebo v pruhu (auta za ním čekají nebo objedou), otevře dveře (animace a zvuk),
  cestující vystoupí (T3: animace sestupu, T1/T2: objeví se u dveří) a nastoupí čekající podle plánu (úsek
  TRAVEL mode BUS: čekej na zastávce X na linku L směr S, vystup na Y). Pak zavře a pokračuje.
- Cestující uvnitř jsou data (počet + ID). V T3 busu se vykreslí jen 4–8 siluet u oken (statické pózy sedících,
  varianty T2). Když hráč nastoupí, zbytek plných se nespawnuje (výkon). Hráč může jet jako cestující
  (volitelné, signál `player_boarded`), řízení busu hráčem = normální APGEVehicle.
- Cedule zastávky (Label3D v textuře) ukazuje příjezdy z jízdního řádu: `APGETransitStop.next_departures(n)`.

### 9.3 Plán obyvatele s MHD

TRAVEL mode BUS se vybere, když nemá auto a cesta pěšky > 900 m (povaha může upřednostnit chůzi). Plánovač
spočítá: dojít na nejbližší zastávku linky, která vede blízko cíle (tabulka „zastávky do 400 m od místa“
předpočítaná při bake), čekání do nejbližšího odjezdu + jízda + chůze. Přestupy: max 1 v v1.

---

## 10. Reakce, zločin, svědci, paměť

### 10.1 Události (`APGECityEvent`)

Jednotná sběrnice, `APGECity.report_event(type, position, instigator, severity, radius, data)`, nebo automaticky:

| Typ | Zdroj automaticky | Slyšitelnost / viditelnost | Závažnost (0–100) |
|---|---|---|---|
| `GUNSHOT` | zbraně hry přes API (APGE nemá vlastní zbraně – skript hry volá report) | sluch 150 m, v budově 40 m | 90 |
| `EXPLOSION` | `APGEVehicle.explode()`, API | sluch 300 m, zrak 200 m | 100 |
| `ASSAULT` (rána pěstí) | APGEHealth / `APGECharacter` melee přes API | zrak 30 m, sluch 15 m | 60 |
| `KILL` | smrt obyvatele (DEAD flag) | zrak 40 m | 100 |
| `BODY` (nalezené tělo) | tělo v zorném poli | zrak 25 m | 80 |
| `VEHICLE_HIT_PED` | kolize T3 auta s chodcem (fyzika) | zrak 40 m, sluch 20 m | 85 |
| `VEHICLE_CRASH` | kolize auto–auto nad 15 km/h | sluch 80 m | 40 |
| `VEHICLE_THEFT` | hráč nastoupí do cizího auta (majitel / řidič uvnitř) | zrak 30 m | 50 |
| `RECKLESS_DRIVING` | hráč jede po chodníku, v protisměru, > 1,5× limit | zrak 30 m | 30 |
| `THREAT` (míření zbraní na NPC) | API (hra) | zrak 20 m | 70 |
| `TRESPASS` | hráč v soukromé zóně (APGEPlace `private`) mimo otevírací dobu | zrak 15 m | 20 |
| `SCREAM` / `PANIC` | sekundární, vyvolá NPC v panice | sluch 40 m | 30 |
| `LOUD_NOISE` | klakson nad 2 s, alarm auta | sluch 60 m | 10 |
| `CUSTOM` | API | podle parametrů | podle parametrů |

Události žijí v kruhovém bufferu (256) s časem, šíří se jen k agentům v dosahu (dotaz na prostorový hash).
T0/T1 agenti v dosahu dostanou jen „dozvuk“: přepočet plánu (vyhnout se oblasti 10 min) bez simulace vnímání.

### 10.2 Vnímání (jen T3, levně)

- **Sluch:** dosah × útlum (v budově, za zdí: jeden raycast k agentovi s nejvyšší prioritou, ostatní odhad podle
  vzdálenosti). Okamžité.
- **Zrak:** kužel 120° (v noci a v dešti dosah × 0,6, osvětlení místa z WalkEdge.lighting). Raycast z hlavy na
  cíl. **Rozpočet 32 raycastů na snímek** pro celé město (round-robin podle priority), výsledek platí 0,5 s.
- **Vědomí (`alert` 0–255):** roste podle závažnosti a viditelnosti, klesá 10/s. Prahy: 40 = podívá se,
  120 = reaguje, 200 = plná reakce (panika). Hráč pomalu chodící se zbraní v ruce (flag z API
  `APGECity.set_player_threat(player, 0–1)`) zvyšuje alert v okolí trvale.

### 10.3 Výběr reakce (povaha × událost)

Tabulka chování jako Resource **`APGEReactionProfile`** (výchozí dodaný, kopírovatelný). Výsledek = jedna z
reakcí, deterministicky ze seedu agenta a ID události:

| Reakce | Popis (T3) | Podmínky (typicky) |
|---|---|---|
| `IGNORE` | pokračuje v aktivitě | závažnost < 20, nebo zaneprázdněný (interruptible 0) |
| `LOOK` | zastaví, otočí hlavu / tělo na zdroj 2–4 s, poznámka (bark) | 20–40 |
| `COMMENT` | bark („Hej, pozor!“), gesto, pokračuje | malé přestupky, hráč do něj vrazil |
| `FILM` | vytáhne telefon a natáčí (zvědavost vysoká, odvaha střední) | 40–80, ve vzdálenosti > 15 m |
| `AVOID` | změní trasu, jde jinudy, zrychlí | |
| `FLEE` | běží pryč od zdroje (navmesh / pěší síť), křičí, po 30–60 s se uklidní a jde domů (přepočet plánu) | ≥ 60, nízká odvaha |
| `COWER` | přikrčí se na místě, ruce nad hlavou (když je zdroj blízko a není kam utéct) | výstřel do 10 m |
| `CONFRONT` | jde k hráči, hádka, při další provokaci boj (jen když hra povolí boj: `allow_fight`) | vysoká odvaha a agresivita, malé přestupky (srážka, krádež auta) |
| `HELP_VICTIM` | jde k oběti (zraněný na zemi), klekne | vysoká zdvořilost, malé nebezpečí |
| `CALL_POLICE` | odejde do bezpečné vzdálenosti (> 25 m), telefon 8–15 s, pak **nahlášení** (10.4) | svědek zločinu, nebyl zastrašen ani zabit |
| `DRIVER_HONK` / `DRIVER_SWERVE` / `DRIVER_FLEE` / `DRIVER_EXIT_FLEE` / `DRIVER_ROAD_RAGE` | reakce řidičů: zatroubí, uhne, ujede, vystoupí a uteče, vystoupí a jde se hádat | podle situace |

Nákaza paniky: FLEE agent vyšle `PANIC` (sluch 40 m, závažnost 30), takže se strach šíří, ale slábne
(sekundární panika už další nevyvolá).

### 10.4 Svědci a nahlášení zločinu

- **Svědek** = agent, který zločin vnímal (zrak, nebo sluch u výstřelu) a pachatele **identifikoval**
  (viděl ho z < 20 m ve dne, < 10 m v noci, aspoň 0,5 s). Svědek nemusí být T3: pokud událost proběhla v okolí
  a agent byl v T2 a dosah sedí, svědectví se dopočítá zjednodušeně (bez raycastu, 50% šance při zakrytí podle
  hustoty budov v buňce).
- `CALL_POLICE` → po dokončení hovoru (agent žije, nebyl „umlčen“ hráčem: hráč na něj zamířil nebo ho zranil
  během hovoru, `THREAT` přeruší hovor) vznikne **`APGECrimeReport`** (Resource / Dictionary):

```
{ id, type: KILL|ASSAULT|VEHICLE_THEFT|…, position, time_ms, perpetrator: player_peer_id|agent_id,
  witness_ids: [...], description: { outfit_hash, vehicle_profile, vehicle_color, plate (pokud má auto SPZ) },
  confidence: 0–1 (počet svědků, vzdálenost, světlo), district_id }
```

- Signál **`APGECity.crime_reported(report)`**. Hra si na něj napojí svůj systém hledanosti, policii a záchranku.
  v1 je nemá, oddíl 20 to navrhuje jako další krok. Volitelný jednoduchý uzel **`APGEWantedLevel`** (v1 jen
  stav: hvězdy 0–5 podle závažnosti, klesá po čase bez svědků v dosahu, signály `wanted_changed`). Bez jednotek.
- **Zastrašení a podplacení** (RDR2): `APGECity.intimidate(agent)` → odvaha < práh: svědek nenahlásí a uteče.
  Jinak zrychlí volání. Uplácení mimo v1 (API je připravené: `bribe(agent, amount) -> bool`).

### 10.5 Paměť NPC

- Na agenta max 4 záznamy (kruh) `{subject (hráč peer / agent), event_type, sentiment −128…127, time_day, place}`.
  Celková paměť je sdílený pool (např. 20 000 záznamů). LRU vytlačí nejstarší nedůležité.
- Paměť přežije ponížení do T0 a uložení hry (oddíl 13). Vyprchá podle závažnosti: drobnost za 1 herní den,
  zločin za 7 dní, vražda blízkého nikdy (flag).
- Použití: když agent v T3 potká hráče, kterého si pamatuje: negativní → AVOID nebo jde jinou stranou, bark
  („To je on!“), u CONFRONT povahy hádka. Pozitivní (hráč pomohl) → pozdrav.
- **Pověst čtvrti** (`district heat`): součet negativních pamětí a nahlášení v okrese (okres = APGEPopulationZone).
  Ovlivní výchozí alert vůči hráči a pravděpodobnost FLEE / FILM v té čtvrti. Klesá 10 % za den.

### 10.6 Interakce hráče s NPC (RDR2 „greet / antagonize“)

API, UI si dodá hra nebo volitelný uzel `APGECitizenInteract` (prompt přes stávající 3D APGEInteractable):

- `interact(agent, "greet")`: odpověď podle paměti a povahy (pozdrav, ignorace, nepříjemná poznámka).
- `interact(agent, "antagonize")`: zvýší alert a negativní sentiment, opakováním CONFRONT nebo FLEE.
- `interact(agent, "ask")`: signál pro dialog (Story). Davové NPC odpoví generickým barkem.
- Postrčení hráčem (kolize kapslí nad 2 m/s) = drobnost (COMMENT / CONFRONT).

### 10.7 Řeč (barky)

- **`APGEBarkSet`** (Resource): klíč → seznam zvukových souborů a titulků po hlasech (muž, žena, starší, mladý).
  Výběr hlasu podle archetypu a seedu. Klíče v1: `greet`, `greet_back`, `insult_back`, `startled`, `scream`,
  `flee`, `watch_out`, `call_police` (do telefonu), `comment_crash`, `comment_rain`, `horn_angry`,
  `thanks`, `remember_you`.
- Bez nahraných zvuků to funguje jen s titulky (bublina nad hlavou, Label3D do 12 m). Generování hlasů (TTS) je
  mimo v1.
- Omezení hlasů: max 3 barky současně v okruhu 30 m, priorita podle závažnosti (navazuje na zvukové omezení
  hlasů z RAGE_RESEARCH, etapa 7).

---

## 11. Persona: knihovna davu a 24 testovacích postav

### 11.1 Co Persona dodá

Nová záložka **Crowd** v nástroji Persona (`persona/ui/pe_crowd.gd`, core `persona/core/pe_crowd.gd`):

1. **Archetypy davu**: seznam (jméno, rozsahy parametrů, oblečení, palety barev, váha). Uloží se jako
   `APGECrowdArchetype` (Resource) v `res://crowd/archetypes/`.
2. **Generate N variant** na archetyp: pro každou variantu
   `PeParams.random(rng)` → oříznutí na rozsahy archetypu (tvary `shape`, věk, `fem`) → vzhled z palety
   archetypu → `PeBuilder.build(ch)` → KlayDocument.
3. **Náhled mřížky** (4 × 6) s otáčením, výběr a přegenerování jedné varianty (zámek dobrých).
4. **Export knihovny** `res://crowd/crowd_library.tres` (`APGECrowdLibrary`):
   - každá varianta: mesh LOD0 (PS1 díly sloučené do jednoho meshe se skinem, ~700–1 500 vrcholů), LOD1
     (zjednodušený, ~350 vrcholů, pro T2 nad 60 m), atlas 256 × 256 (PS1, nearest), maska tintu (R = vršek,
     G = spodek, B = kůže, A = vlasy) pro přebarvení instancí;
   - **společná kostra** a `AnimationLibrary` (sdílená, jedna pro všechny varianty, retarget není potřeba);
   - VAT textury pro T2 (animace z 11.3) jako `Texture2DArray` na variantu;
   - metadata: archetyp, výška, `fem`, věková skupina, hlas (pro barky).
5. Varianty se dají **kombinovat** za běhu: hlava + účes + trup + nohy jsou samostatné povrchy. Pro dav ale
   doporučeno sloučit do 1 povrchu kvůli draw callům a kombinovat jen tint.

### 11.2 Archetypy pro testování (8 × 3 varianty = 24)

Hodnoty jsou rozsahy parametrů Persony (`pe_params.gd` → `shape`, `look`). `fem` 0 = muž, 1 = žena. „Předlohy“ =
indexy v `PeParams.PRESETS`, které se míchají (Blend).

| # | Archetyp (id) | Pohlaví (fem) | Věk | Postava (shape) | Oblečení (look) | Palety barev | Rutina | Auto |
|---|---|---|---|---|---|---|---|---|
| 1 | `office_worker` | 0 / 1 (50 %) | 25–45 | štíhlá–střední, svaly 0,2–0,4 | košile / sako, kalhoty, polobotky; žena halenka, sukně | šedá, tmavě modrá, bílá | office_worker | 70 % |
| 2 | `shop_worker` | 0,7 žen | 18–40 | střední | tričko nebo polo s „logem“ (jednobarevné), džíny, tenisky | firemní barva + džínová | shop_worker | 30 % |
| 3 | `manual_worker` | 0,1 žen | 25–55 | silná, svaly 0,5–0,8, tuk 0,2–0,5 | reflexní vesta / montérky, pracovní boty | oranžová, žlutá, tmavě zelená | manual_worker | 60 % (dodávka) |
| 4 | `student` | 0,5 | 16–24 | hubená–střední | mikina, džíny, tenisky, batoh | výrazné barvy, černá | student | 5 % |
| 5 | `retiree` | 0,55 | 65–85 | menší výška −5 %, tuk 0,3–0,6, shrbení | kabát / svetr, kalhoty, nízké boty, klobouk 30 % | béžová, hnědá, šedá | retiree | 20 % |
| 6 | `athlete` | 0,4 | 20–40 | štíhlá, svaly 0,5–0,8 | sportovní tričko / tílko, kraťasy nebo legíny, běžecké boty | neon, černá | athlete (jogging, posilovna) | 40 % |
| 7 | `night_owl` | 0,5 | 20–35 | střední | kožená bunda / tmavá mikina, džíny, boty | černá, tmavě červená | night_owl | 25 % |
| 8 | `homemaker` | 0,8 | 28–50 | střední, tuk 0,2–0,5 | svetr / tričko, kalhoty, taška na nákup | pastelové | homemaker (nákupy, škola dětí – bez dětí v1) | 50 % |

Postup pro dalšího modela: v `pe_crowd.gd` vytvořit tyto archetypy v kódu jako výchozí. Pro každý vygenerovat
3 varianty se seedem `hash("crowd_v1", archetyp, i)`, aby výsledek byl opakovatelný. Uložit knihovnu a upéct
VAT. Výsledek ověřit renderem mřížky (`tests/persona/persona_crowd_render.gd`, styl stávajících renderových
testů Persony) a poslat uživateli obrázek.

### 11.3 Animace potřebné pro město

Persona má idle, walk, run, talk, wave (`pe_anim.gd`). Doplnit (procedurálně v pe_anim nebo z Mimikru):
`walk_slow` (stáří), `walk_fast`, `sprint_flee`, `sit_down`, `sit_idle`, `stand_up`, `lean_wall`, `smoke`,
`phone_talk`, `phone_film` (drží telefon před sebou), `look_around`, `point`, `cower`, `scream`, `argue`,
`punch` (CONFRONT, jen pokud hra povolí boj), `fall_hit` (sražení, pak ragdoll přes Jolt), `car_enter`,
`car_exit`, `drive_sit` (řidič vidět okny), `open_door`, `queue_idle`, `bus_board`, `carry_bag`
(horní polovina), `umbrella` (horní polovina), `dog_leash` (horní polovina), `jog`.
VAT jen pro: idle, walk, walk_slow, run, sit_idle, phone_talk, lean_wall, smoke (8 × 30–60 snímků).

### 11.4 Variabilita bez ceny

Každá instance má 4 tinty (32 bit) a z variant 24 meshí. S paletami po 6 barvách je to přes 30 000 kombinací.
K tomu: rekvizity, náhodná výška ±4 % (měřítko instance), rychlost a styl chůze (rychlost přehrávání VAT ±10 %).
Opakování stejné tváře vedle sebe hlídá spawner: dvě stejné varianty se stejným tintem nesmí být do 20 m od sebe
(T2/T3), jinak se změní tint.

---

## 12. Multiplayer

### 12.1 Model autority

- **Server (hostitel) je autorita** celé simulace města. Klienti nesimulují T1–T3, jen interpolují a
  přehrávají.
- **Co klient počítá sám (deterministicky, nic se neposílá):** herní čas (synchronizovaný 1× za 5 s),
  T0 plány obyvatel (funkce seedu), fáze pevných semaforů, polohy spojů MHD v T0/T1, vzhled obyvatel
  (archetyp, varianta, tint z ID a seedu), zaparkovaná auta z generátoru (bez delt).
- **Co posílá server:** stav agentů v zájmové oblasti klienta (T2/T3 vzhledem k **tomu klientovi**),
  odchylky (delty) proti deterministickému stavu (mrtvý, přeparkované auto, zničené auto), události a reakce
  (kvůli zvuku a efektům), nahlášené zločiny a hledanost hráče.
- Tiery na serveru počítá `min(vzdálenost ke všem hráčům)`. Server tedy simuluje sjednocení okolí všech hráčů.
  Cena roste s počtem hráčů daleko od sebe. Strop T3 je globální (např. 25 chodců × počet hráčů, max 60),
  priorita podle nejbližšího hráče.

### 12.2 Zájmová oblast a snímky

- Pro každého klienta: agenti do 150 m (T2) a 40 m (T3) od jeho postavy plus všichni zapojení do události s ním.
- **Snímek** (`APGECityNetSync`, nespolehlivý kanál, 10 Hz pro T2 a 20 Hz pro T3), na agenta:

| Pole | Bity | Poznámka |
|---|---|---|
| id (index v tabulce relace, ne celé ID) | 12 | tabulka mapování se posílá spolehlivě při vstupu do oblasti |
| pozice | 3 × 16 | relativně k buňce 256 m, krok 4 mm (Y 18 bitů pro výšky) |
| heading | 8 | |
| rychlost | 8 | 0–40 m/s, krok 0,16 |
| stav animace / aktivity | 6 | id v tabulce animací města |
| fáze animace | 6 | |
| flags (blinkr, brzda, telefon, deštník, panika…) | 8 | |
| **celkem** | ~96 bitů = 12 B | delta komprese proti poslednímu potvrzenému snímku (jen změněná pole, maska 8 bit) |

  50 agentů × 12 B × 10 Hz ≈ 6 kB/s na klienta, s deltami 2–3 kB/s. Plná fyzika T3 aut: navíc rotace (quat
  smallest-three 32 bit) a úhlová rychlost (24 bit), 20 Hz.
- **Vstup agenta do zájmové oblasti klienta** (spolehlivě): `{relační index, ID, archetyp, varianta, tint,
  aktivita, auto (profil, barva)}` ≈ 16 B. Klient si postavu sestaví sám z knihovny davu.
- Klient interpoluje s bufferem 100 ms (dva snímky). U T3 aut extrapoluje max 200 ms podle rychlosti.
- Události a reakce (spolehlivě, malé): `{typ, pozice, instigator, seed reakce}`. Klient z nich přehraje zvuk,
  ale pohyb dál bere ze snímků.

### 12.3 Interakce hráče v MP

- Klient svou akci (nastoupení do auta, náraz, interakce, výstřel přes API) pošle serveru. Server ji vyhodnotí,
  vytvoří událost a reakce se rozešlou.
- Fyzika: auto, které řídí hráč, je autoritativní na jeho klientovi (stávající APGENetworkSync), kolize s NPC
  auty hlásí klient a server je ověří (vzdálenost, rychlost). NPC auta po kolizi s hráčem převezme fyzika
  serveru.
- Ragdolly sražených chodců: jen kosmetické na klientovi (seed ze serveru), výsledná pozice těla se pošle
  serverem po 3 s.

### 12.4 Vazba na stávající síťové uzly

- `APGECityNetSync` (Node) je pod APGECity a používá `APGENetwork` (RPC kanál, peer list). Nepoužívá
  `MultiplayerSynchronizer` po agentech (příliš drahé), ale vlastní binární balík `PackedByteArray` na peer.
- `APGENetworkSpawner` se pro NPC nepoužívá (klient nespawnuje uzly přes RPC, staví z poolu podle snímku).
- Singleplayer: APGECity běží jako server bez sítě, `APGECityNetSync` je neaktivní.

---

## 13. Ukládání

Ukládá se **jen to, co se liší od deterministického světa**. Integrace s APGEStory save (APGECity je ve skupině
`apge_save`, metody `_apge_save()` / `_apge_load(data)`):

```
city: {
  version: 1, world_seed, sim_ms, day,
  agents: [ { id, flags (DEAD/INJURED/RELOCATED…), override: {home?, work?, routine?}, mem: [...], pos?: (jen T3 v události) } ],
  vehicles: [ { id, spot_id | pos+rot, state, damage, owner?, paint? } ],   // jen přesunutá / poškozená / hráčem ukradená
  places: [ { id, closed_until? } ], lanes_closed: [ids], wanted: {...}, district_heat: {...},
  transit_delays: { line: s }, signals_adaptive: { junction: phase+time }
}
```

Po načtení se svět dopočítá z času (T0 plány) a delty se aplikují. Uložená hra s 2 hodinami hraní má typicky
pod 50 kB dat města. Starší save bez `city` = čistý deterministický svět.

---

## 14. Uzly a resources – kompletní API

Všechny třídy mají prefix APGE, jsou v nativním modulu (`module/apge_city_*.{h,cpp}`) a mají ikonu, F1 nápovědu
česky, konfigurační varování a výchozí hodnoty, se kterými uzel samostatně funguje. Kategorie v Create New Node:
**APGE › City**.

### 14.1 `APGECity` (Node) – koordinátor

| Vlastnost | Typ / výchozí | Popis |
|---|---|---|
| `enabled` | bool true | |
| `world_seed` | int 12345 | seed populace a plánů |
| `population` | APGECityPopulation | archetypy, rozložení, rutiny; výchozí = vestavěná v1 |
| `crowd_library` | APGECrowdLibrary | postavy z Persony; bez ní šedé kapsle (placeholder) |
| `max_pedestrians` / `max_pedestrians_t3` | 50 / 25 | viditelní chodci celkem (T2 + T3); z nich nejvýš 25 plných postav T3 |
| `max_vehicles` / `max_vehicles_t3` | 20 / 8 | jedoucí auta v T2 + T3; z nich nejvýš 8 s fyzikou |
| `t1_radius` / `t2_radius` / `t3_radius_ped` / `t3_radius_vehicle` | 350 / 120 / 40 / 60 m | přepíše předvolba kvality, pokud `follow_quality` |
| `follow_quality` | bool true | dosahy a stropy podle APGEQuality (16.4) |
| `drive_on_left` | false | |
| `right_hand_rule` | true | přednost zprava na stejných silnicích |
| `allow_pets`, `allow_fight`, `allow_jaywalking` | true / false / true | |
| `reaction_profile` | APGEReactionProfile | výchozí vestavěný |
| `bark_set` | APGEBarkSet | |
| `players` | Array[NodePath] (prázdné = všechny APGECharacter ve skupině `apge_player`) | |
| `debug_draw` | bool | F4 overlay |

Metody (výběr): `get_agent(id) -> Dictionary`, `find_agents(position, radius, filter) -> PackedInt32Array`,
`report_event(type, pos, instigator, severity, radius, data)`, `set_player_threat(player, v)`,
`push_activity(id, activity, place, until_min)`, `set_agent_override(id, dict)`, `kill_agent(id)`,
`close_lane(id)` / `open_lane(id)`, `close_place(id, until)`, `intimidate(id)`, `interact(id, kind)`,
`watch(id)` / `unwatch(id)`, `get_stats() -> Dictionary` (počty v tierech, časy systémů),
`spawn_story_citizen(scene_or_archetype, routine, home, work) -> int`.

Signály: `crime_reported(report)`, `agent_promoted(id, tier, node)`, `agent_demoted(id, tier)`,
`agent_activity_started(id, activity)` (jen watched), `event_reported(event)`, `panic_started(position)`.

### 14.2 `APGEWorldClock` (Node)

`time_of_day` (h, 0–24), `day` (int), `weekday_offset`, `time_scale` (výchozí 30 = 1 herní den za 48 min),
`paused`, `weather_source` (NodePath na počasí, volitelné). Metody `get_sim_ms()`, `get_minute_of_day()`,
`get_weekday()`, `forecast(day) -> Dictionary` (déšť / teplota pro plánování, deterministicky ze seedu).
Signály `hour_changed(h)`, `day_changed(d)`. Napojí se na oblohu (APGEEnvironment, sky, ambience): jediný zdroj
času, ostatní uzly ho najdou ve skupině `apge_world_clock`.

### 14.3 Sítě

- **`APGERoadNetwork`** (Node3D): `sources` (WorldPath ve scéně / data terénu / obojí), `auto_junctions`,
  `default_speed_kmh` po třídách, `graph` (APGELaneGraph, výsledek bake), tlačítko v inspektoru
  **Bake**, `debug_show_lanes`. Metody `bake()`, `get_lane_at(pos) -> int`, `project(pos) -> Dictionary`.
- **`APGEWalkNetwork`** (Node3D): `auto_sidewalks`, `auto_crosswalks`, `crosswalk_spacing_m`,
  `bake_navmesh`, `graph` (APGEWalkGraph), **Bake**.
- **`APGELaneOverride`** (Node3D na silnici): ruční přepsání počtu pruhů, jednosměrky, rychlosti, zákazu
  odbočení, BUS_LANE pro úsek.
- **`APGEWalkPath`** (Path3D, šířka, druh), **`APGEWalkArea`** (polygon v Path3D nebo `points`).

### 14.4 Řízení provozu

- **`APGETrafficSignal`** (Node3D): `junction` (NodePath), `phases` (Array of Dictionary nebo
  `APGESignalProgram` resource), `offset_s`, `adaptive`, `ped_button`, `signal_scene` (model semaforu),
  `auto_place_heads` (rozmístí hlavy semaforů na ramena). Funguje i bez APGECity (přepíná a svítí).
- **`APGEStopSign`**, **`APGEYieldSign`** (Node3D na rameni), **`APGESpeedZone`** (Area/polygon, limit,
  zpomalovací prahy), **`APGECrosswalk`** (Node3D, šířka, délka přes silnici, zebra / semafor, NodePath na
  semafor, `paint_stripes` = dekály).

### 14.5 Místa a sloty

- **`APGEPlace`** (Node3D): `tags` (flags), `capacity_inside`, `hours` (resource `APGEOpeningHours` nebo
  preset: 24/7, office 8–17 Po–Pá, shop 8–20, bar 18–2…), `entrances` (děti `APGEPlaceEntrance` Marker3D),
  `private`, `parking` (NodePath). Funguje i bez města jako cíl pro APGENPC.
- **`APGEScenarioPoint`** (Marker3D): `kind`, `capacity`, `activity_hint`, `animation_set`, `radius`
  (WANDER_AREA), `queue_dir`, `time_window` (jen v určitou dobu), `weather` (jen za sucha). Bez města: postava
  APGECitizen s aktivitou ho použije přímo (`citizen.use_point(point)`).

### 14.6 Parkování a MHD

- **`APGEParkingArea`** (Node3D): `size`, `angle_deg` (0/45/60/90), `rows`, `spot_size`, `entry`/`exit`
  (Marker3D, napojí se na nejbližší pruh), `occupancy` (výchozí obsazenost zaparkovanými auty podle hodiny,
  křivka), `owner_place`.
- **`APGEParkingSpot`** (Marker3D): jedno stání, `reserved_for` (ID agenta nebo `place`).
- **`APGETransitStop`** (Node3D): `stop_name`, `bay`, `shelter_scene`, `sign_scene`, `wait_slot` (APGEScenarioPoint).
- **`APGETransitLine`** (Resource): `line_name`, `color`, `vehicle_profile`, `stops` (Array of NodePath / ID),
  `loop`, `headway` (Curve nebo 24 hodnot minut, 0 = nejede), `dwell_s`, `capacity`.
- **`APGETransitDepot`** (Node3D, volitelně): odkud vyjíždějí a kam zajíždějí první a poslední spoje.

### 14.7 Populace a postavy

- **`APGEPopulationZone`** (Node3D, polygon / AABB): `archetype_weights` (Dictionary), `occupancy`,
  `density_curve` (24 hodnot pro chodce a auta zvlášť), `ambient_traffic` (bool), `urban` (chodníky na primary),
  `district_name` (pro pověst čtvrti).
- **`APGECityPopulation`** (Resource): `archetypes` (Array[APGECrowdArchetype]), výchozí rozložení,
  `car_threshold_m`, `walk_speed_range`.
- **`APGECrowdArchetype`** (Resource): `id`, `display_name`, rozsahy Persony (`shape_ranges`, `look_sets`,
  `palettes`), `variants` (indexy v knihovně), `routines` (Array[APGERoutine] s vahami), `traits_ranges`,
  `car_chance`, `car_profiles`, `voice`, `walk_speed`.
- **`APGECrowdLibrary`** (Resource): `variants` (mesh LOD0, LOD1, atlas, maska tintu, VAT, metadata),
  `skeleton`, `animations` (AnimationLibrary).
- **`APGERoutine`**, **`APGEActivity`** (6.2), **`APGEReactionProfile`** (10.3), **`APGEBarkSet`** (10.7),
  **`APGEOpeningHours`**, **`APGESignalProgram`**.
- **`APGECitizen`** (Node3D, ne CharacterBody3D): plná postava T3 z poolu, nebo ručně umístěná (`persistent`,
  `archetype`, `variant`, `routine`, `home`, `work`). Vlastnosti pro ruční použití: `agent_id` (jen čtení),
  `activity`, `debug_label`. Metody `use_point(point)`, `go_to(pos)`, `play(anim)`, `say(key)`,
  `flee_from(pos)`. Signály `arrived`, `reacted(kind)`. Bez APGECity funguje jako jednoduché NPC s rutinou nad
  APGEPlace a APGEScenarioPoint ve scéně (A* nad pěší sítí, pokud je, jinak NavigationAgent3D).
- **`APGEWantedLevel`** (Node, volitelný): `stars`, `decay_s`, `thresholds`. Signál `wanted_changed`.
- **`APGECitizenInteract`** (Node na hráči, volitelný): prompt greet / antagonize nad nejbližším T3 NPC.

### 14.8 Ladění a síť

- **`APGECityDebug`** (Node): overlay F4 (oddíl 15.5).
- **`APGECityNetSync`** (Node): `send_rate_t2`, `send_rate_t3`, `interest_radius`, `max_bytes_per_tick`.

### 14.9 Šablony „full code“ (jako ADR-320)

`script_templates/APGECitizen/full_code.gd` a `APGECity/hooks.gd`: GDScript, který přepíše jen rozhodování T3
(výběr reakce, vlastní aktivity). Hot loop zůstává v C++. Skript dostane `_choose_reaction(event, agent)` a
`_custom_step(step, agent, delta)`.

---

## 15. Editor: nástroje, průvodce, ladění

### 15.1 Průvodce „City Setup“ (Command Palette: „APGE: City Setup Wizard“)

Jedním dialogem do otevřené 3D scény:

1. přidá APGECity + APGEWorldClock (pokud není, napojí oblohu);
2. APGERoadNetwork ze všech zdrojů (WorldPath, data terénu) a Bake;
3. APGEWalkNetwork (auto chodníky a přechody) a Bake;
4. místa z budov (data i Brikk budovy ve scéně s `archetype` nebo tagem) → počet HOME, WORK, SHOP;
5. semafory na křižovatky se 4 rameny a třídou ≥ street (zaškrtávací, náhled seznamu);
6. jednu APGEPopulationZone přes celou scénu a výchozí populaci v1;
7. volitelně jednu linku MHD po nejdelší hlavní silnici se zastávkami po 400 m;
8. knihovna davu: vybrat existující, nebo „Otevřít Persona › Crowd“.

Na konci souhrn (pruhy, křižovatky, místa, obyvatelé, varování) a tlačítko **Play test** (spustí scénu s
volnou kamerou a F4).

### 15.2 Command Palette

„APGE: Add City“, „Add Traffic Signal (to selected junction)“, „Add Crosswalk“, „Add Parking Area“,
„Add Transit Stop“, „Add Place: Home / Shop / Work / Bar / Park“, „Add Scenario Point: Bench / Smoke / Phone /
ATM / Lean“, „Add Population Zone“, „Bake City Networks“, „Validate City“, „Open Routine Preview“.

### 15.3 Gizmy ve 3D pohledu

- Pruhy (šipky směru, barva podle třídy, číslo limitu), konektory přes křižovatku (tenké křivky, konflikty
  červenými body), stop line.
- Pěší síť (zelené hrany, přechody žluté, vchody modré).
- APGEPlace: ikona podle tagu, vchody šipkou. ScenarioPoint: silueta pózy (sedí, stojí, opřený) a šipka.
- Parking: obdélníky stání, vjezd a výjezd.
- Semafor: hlavy na ramenech, tlačítko „Preview phases“ v inspektoru přehraje cyklus.

### 15.4 Panel „City“ (spodní dok, karta)

- **Validate:** seznam problémů s kliknutím na místo (slepý pruh, křižovatka bez konektorů, přechod bez chodníku,
  místo bez vchodu, rutina, ve které se blok nevejde, linka s nedosažitelnou zastávkou, zóna bez archetypů).
- **Population:** tabulka archetypů a počtů, rozložení domov / práce na mapě (heatmapa), přegenerovat seed.
- **Routine Preview:** vybrat obyvatele (podle ID nebo kliknutím v náhledu), časová osa 24 h s bloky a úseky, tlačítko
  přehrát den 600× na mapě shora (bez fyziky, jen jádro). Úpravy rutiny se projeví hned.
- **Timetable:** jízdní řády linek, graf poloh spojů v čase.

### 15.5 Ladicí overlay za hry (F4, `APGECityDebug`)

- Barevné body agentů podle tieru (T1 šedá, T2 modrá, T3 zelená) v okolí, čáry tras T3, aktuální aktivita nad
  hlavou (do 15 m).
- Panel: počty v tierech, časy systémů (Plan, Ped, Traffic, Junction, Path, Perception, Presentation) v µs, fronta
  A*, zásah cache tras, raycasty / rozpočet, spawny a despawny za sekundu, síť (B/s na klienta).
- F4 cykluje: vypnuto → čísla → agenti → pruhy a konflikty → pěší síť → vnímání (kužele, alert).
- Řádek do F2 overlay (ADR-545): „City 1,4 ms (T3 25 / T2 48 / T1 610)“.

---

## 16. Rozpočet výkonu a pravidla optimalizace

### 16.1 Rozpočet hlavního vlákna (High, cíl p95 ≤ 2,0 ms)

| Část | Rozpočet | Jak se drží |
|---|---|---|
| T3 chodci logika + RVO (25) | 0,35 ms | 14 µs na agenta, sousedé z hashe, max 6 |
| T3 animace (AnimationTree advance, 25) | 0,40 ms | ruční advance, 15–40 m každý druhý snímek |
| T3 auta řidič (8) + fyzika APGEVehicle | 0,30 ms + fyzika | fyzika jen 8 aut |
| Vnímání (raycasty) | 0,15 ms | 32 raycastů / snímek |
| TierSystem (povýšení, ponížení) | 0,15 ms | max 4 spawny T3 a 30 změn T2 na snímek, pooly předehřáté při načtení |
| Prezentace T2 (zápis bufferů MultiMeshů) | 0,25 ms | 1 `multimesh_set_buffer` na variantu, interpolace v C++ |
| Synchronizace s úlohami, hraniční fronty | 0,10 ms | |
| Signály, události, overlay | 0,10 ms | signály jen při změně |
| **Rezerva** | 0,20 ms | |

Pracovní vlákna (≤ 3 ms celkem): T1 + T2 krok 10 Hz (~1 000 agentů × 1,5 µs = 1,5 ms za krok, tj. 0,25 ms na snímek
průměrně), A* (64 hledání × ~20 µs na krok), plány (líně, na den), bake buněk při streamingu.

### 16.2 Pravidla (závazná pro implementaci)

1. Žádné `get_node`, `find_children`, `get_nodes_in_group` v horké smyčce. Reference se drží v polích.
2. Žádná alokace za snímek v jádře (pole předalokovaná, `LocalVector` s `reserve`, pooly cest).
3. Žádné `Variant` / `Dictionary` v jádře. Jen v API a v ukládání.
4. Signály se nevysílají po agentech každý snímek. Jen při změně stavu a jen pro sledované.
5. Raycasty a hledání cest jen přes rozpočtové fronty APGECity.
6. Uzly z poolu se při vrácení jen skryjí (`visible = false`, `process_mode = DISABLED`), nemažou se.
7. Každý systém měří svůj čas (`OS::get_ticks_usec` na začátku a konci, klouzavý průměr a p95) a overlay ho ukazuje.
8. Každá funkce v jádře musí mít headless test výkonu se zaznamenanou hodnotou v ADR (jako ADR-580).
9. MultiMesh buffery: formát TRANSFORM_3D + COLOR + CUSTOM_DATA, aktualizovat jen rozsah s živými instancemi
   (`visible_instance_count`).
10. Cache: trasy (LRU), sousedé v pruhu (seřazený seznam), konflikty křižovatek (předpočítané při bake),
    tabulka „zastávky u místa“.

### 16.3 Co škálovat, když se nevejde

- Snížit T3 strop (25 → 15) dřív než frekvenci.
- T2 animace: VAT s polovičním počtem snímků (15 fps) nad 60 m.
- T1 krok na 5 Hz.
- Ambientní provoz −50 %.
- Automaticky: APGEQuality adaptivní úrovně (ADR-544) mají novou osu „city“: při p95 snímku > 16,6 ms
  2 s po sobě se sníží stropy o 20 % a po 10 s dobrého běhu se vrátí.

### 16.4 Předvolby kvality

| Předvolba | Chodci celkem / z toho T3 | Auta celkem / z toho T3 | t2_radius | VAT |
|---|---|---|---|---|
| Potato | 20 / 8 | 8 / 3 | 70 m | 4 fáze statických póz |
| Low | 30 / 12 | 12 / 4 | 90 m | 15 fps |
| Medium | 40 / 18 | 16 / 6 | 100 m | 30 fps |
| High (výchozí) | 50 / 25 | 20 / 8 | 120 m | 30 fps |
| Ultra | 80 / 35 | 35 / 12 | 160 m | 30 fps |

### 16.5 Paměť

T0: 64 B × 5 000 = 320 kB na region. Plány: ~12 úseků × 16 B na aktivního, pro 1 000 = 192 kB.
Graf pruhů: ~2 kB na 100 m silnice. Knihovna davu: 24 variant × (mesh 80 kB + atlas 128 kB + VAT 8 × 360 kB)
≈ 75 MB, VAT je největší. Při Potato jen statické pózy ≈ 8 MB.

---

## 17. Testy a kritéria hotovo

Testy patří do `tools/engine_build/apge_native/tests/city/` (styl ostatních: `*_test.gd`, výstup `printerr`,
`FAILS=n`). Testy výkonu do `tests/city/bench_*.gd` se zápisem nejlepšího ze 3 běhů (stroj v cloudu je
hlučný, viz ADR-581).

| Test | Kontroluje | Kritérium |
|---|---|---|
| `lane_graph_bake_test` | křížení dvou WorldPath silnic, data silnic z ukázkového roads.json | správný počet pruhů, konektorů a konfliktů; žádné slepé pruhy; SCC = 1 komponenta |
| `walk_graph_bake_test` | chodníky z profilu, přechody, vchody | každý vchod dosažitelný ze všech |
| `plan_determinism_test` | 1 000 obyvatel, plán dne dvakrát a v jiném pořadí, 1 a 8 vláken | bajtově shodný |
| `plan_evaluate_test` | `evaluate(t)` po minutách | poloha spojitá (skok < 2 m mezi minutami), nikdy uvnitř silnice |
| `routine_choice_test` | déšť / sucho, zavřený obchod | v dešti méně parku, nikdo nejde do zavřeného |
| `tier_transition_test` | hráč projde ulicí tam a zpět | žádný spawn v zorném poli (kromě vchodů), žádný skok pozice > 0,3 m při povýšení / ponížení |
| `idm_follow_test` | kolona 20 aut, leader brzdí | žádná kolize, odstupy ≥ s0 |
| `junction_priority_test` | křižovatka hlavní / vedlejší, pravidlo pravé ruky, STOP | vedlejší čeká na mezeru, žádná kolize za 10 min simulace |
| `signal_test` | 4ramenná se semaforem, 30 min | nikdo nevjede na červenou (kromě oranžové bez možnosti zastavit), chodci jdou na zelenou |
| `crosswalk_test` | zebra, chodec a auta | auta zastaví, když mohou; nikdo nesrazí chodce |
| `deadlock_test` | 4 auta současně na všech ramenech ALL_WAY_STOP | do 30 s projedou všichni |
| `parking_test` | odjezd ze stání, zaparkování, obsazené stání | najde jiné; řidič vystoupí a stane se chodcem se stejným ID |
| `transit_test` | linka 5 zastávek, 2 h | spoje podle řádu ± 3 min, cestující nastupují a vystupují dle plánů |
| `reaction_test` | výstřel uprostřed 20 T3 | odvážní / zvědaví FILM, ostatní FLEE / COWER, panika slábne, po 60 s všichni zpět v plánu |
| `witness_test` | zločin před 3 svědky v noci a ve dne | počet nahlášení a confidence podle světla; zastrašený nenahlásí |
| `memory_save_test` | paměť, delty, save a load | stejný stav, velikost dat < 50 kB po simulovaných 2 h |
| `net_sync_test` | 2 instance (server + klient) v jednom procesu přes loopback | klient vidí stejné agenty (pozice ± 0,1 m po interpolaci), < 4 kB/s |
| `bench_city_high` | scéna 1 km² města, 5 000 obyvatel, hráč jede autem 60 km/h | p95 hlavního vlákna města ≤ 2,0 ms, pracovní vlákna ≤ 3,0 ms |
| `bench_city_t0_scale` | 50 000 T0 obyvatel (10 regionů) | průměr < 0,2 ms, paměť < 4 MB |

GUI ověření (uživatel, „neověřeno v GUI“, dokud neproběhne): průvodce City Setup v Benešově (region `r-1_-1`),
jízda a chůze 10 min ve dne a v noci, výstřel na náměstí, MHD.

---

## 18. Fáze implementace

Pořadí je závazné, každá fáze končí testy z oddílu 17, ADR a release jen na pokyn uživatele. Odhad v
„sezeních“ (jedno sezení modelu ≈ 4–6 h práce s buildy). Soubory jsou v `tools/engine_build/apge_native/`.

| Fáze | Obsah | Hlavní soubory | Testy | Odhad |
|---|---|---|---|---|
| **C0** Jádro a čas | `CityWorld`, SoA agenti, PCG32, prostorový hash, `APGEWorldClock`, `APGECity` (prázdný koordinátor, overlay F4 se 0), registrace a ikony | `module/city/city_world.*`, `city_rng.h`, `city_spatial.*`, `apge_world_clock.*`, `apge_city.*`, `apge_city_debug.*` | `rng`, `spatial`, `clock` | 1 |
| **C1** Síť pruhů | APGELaneGraph, bake z WorldPath / junction / roads.json, konflikty, HPA*, `.citygraph` saver/loader, gizmo pruhů, Validate | `city_lane_graph.*`, `apge_road_network.*`, `apge_lane_override.*` | `lane_graph_bake`, A* | 2 |
| **C2** Pěší síť a místa | APGEWalkGraph, chodníky, přechody, vchody, APGEPlace, ScenarioPoint, místa z dat budov | `city_walk_graph.*`, `apge_walk_network.*`, `apge_place.*`, `apge_scenario_point.*` | `walk_graph_bake` | 1–2 |
| **C3** Populace a plány | APGECityPopulation, archetypy v1 (bez Persony, kapsle), rutiny a aktivity v1, PlanSystem, `evaluate(t)`, Routine Preview (jádro) | `city_population.*`, `city_plan.*`, `apge_routine.*`, `apge_activity.*`, `city/default_routines/*.tres` | `plan_determinism`, `plan_evaluate`, `routine_choice` | 2 |
| **C4** Chodci T1–T3 | PedSystem, tiery a přechody, pool `APGECitizen` (kapsle), RVO, vstup / výstup z budov, sloty a fronty | `city_ped.*`, `city_tiers.*`, `apge_citizen.*` | `tier_transition`, bench | 2 |
| **C5** Provoz kinematicky | TrafficSystem IDM, MOBIL, junction rezervace, přednost, ambientní provoz, T2 MultiMesh aut | `city_traffic.*`, `city_junction.*`, `city_presentation_vehicles.*` | `idm_follow`, `junction_priority`, `deadlock` | 2–3 |
| **C6** Semafory a přechody | APGETrafficSignal (i samostatně), APGECrosswalk, stop / yield, koordinace, adaptivní, chodci na přechodech | `apge_traffic_signal.*`, `apge_crosswalk.*`, `apge_traffic_signs.*` | `signal`, `crosswalk` | 1–2 |
| **C7** Fyzika aut T3 a parkování | převzetí APGEVehicle (měkké), APGEDriverBrain v C++, parkování (area, spot, podélné), auta jako data, ParkedRenderer, vystupování a nastupování řidiče | `city_parking.*`, `apge_parking.*`, `apge_driver_brain.*` (+ úprava `apge_vehicle.*`) | `parking` | 2 |
| **C8** MHD | APGETransitStop / Line / Depot, deterministické spoje, cestující v plánech, cedule | `city_transit.*`, `apge_transit.*` | `transit` | 1–2 |
| **C9** Persona Crowd | záložka Crowd, 8 archetypů × 3 varianty, export knihovny, sdílená kostra, nové animace, VAT bake, T2 shader VAT, tinty | `persona/core/pe_crowd.gd`, `persona/ui/pe_crowd.gd`, `pe_anim.gd` (rozšíření), `module/city/city_vat.*`, `shaders/city_crowd_vat.gdshader` | `persona_crowd_render`, VAT | 2–3 |
| **C10** Reakce a zločin | události, vnímání, reakční profil, svědci, nahlášení, paměť, pověst čtvrti, barky (titulky), APGEWantedLevel, interakce greet / antagonize | `city_events.*`, `city_perception.*`, `city_reaction.*`, `city_memory.*`, `apge_wanted_level.*`, `apge_citizen_interact.*` | `reaction`, `witness` | 2–3 |
| **C11** Ukládání | delty, integrace APGEStory save | `city_save.*` | `memory_save` | 1 |
| **C12** Multiplayer | APGECityNetSync, zájmové oblasti, snímky, delta komprese, události, klientská prezentace | `city_net.*`, `apge_city_net_sync.*` | `net_sync` | 2–3 |
| **C13** Editor a průvodce | City Setup Wizard, Command Palette, panel City (Validate, Population, Routine Preview, Timetable), gizmy, F1 docs | `apge_city_editor.*`, `city_ui/*.gd`, `gen_city.py`, `doc_classes/APGE*.xml` | editor testy (palette jako ADR-579) | 2 |
| **C14** Optimalizační průchod | profilace, adaptivní osa „city“ v APGEQuality, předvolby, bench na High | — | `bench_city_high`, `bench_city_t0_scale` | 1–2 |

Celkem zhruba 25–33 sezení. Minimální hratelný celek (chodci + auta + semafory, bez Persony a MP) je po C6.

Poznámky k implementaci:

- Jádro (`module/city/`) nesmí includovat scene/. Jen core/ a servers/ (kvůli headless testům a vláknům).
- GDScript UI editoru se vkládá do exe stejně jako ostatní nástroje (`gen_city.py` → `apge_city_files.gen.h`).
  Po změně spustit gen.
- Vestavěné rutiny, aktivity a reakční profil jsou `.tres` vložené v exe a rozbalené do `res://city/defaults/`
  při prvním použití (jako šablony), aby je uživatel mohl upravit.
- Pozor na úskalí z PREDAVACI_DOKUMENT (C++): `String::utf8` pro české texty, `get_child_count(false)`,
  statické `Ref` uvolnit v `uninitialize` (ADR-581), Windows build: po změně jen `.a` souboru ověřit, že se exe
  znovu slinkovalo (`strings` na novou konstantu – zjištěno při vydání 2026.12.125).

---

## 19. Grafika (prompty pro Gemini)

Pro nové uzly je potřeba 1 list ikon (styl jako `PROMPTY_GEMINI.md`, prompt 10). Doplnit do `PROMPTY_GEMINI.md`
jako prompt 11 až při fázi C13:

> Create ONE image: an icon sprite sheet for a game engine editor, 16 icons for city simulation nodes. Layout:
> a perfect 4 columns × 4 rows grid, 16 equal square cells, image 1024×1024 or larger. One icon centered in each
> cell with 12% padding. No grid lines, no borders, no cell backgrounds, no text, no letters, no numbers, no
> labels. Background: one flat solid color #1E1E1E across the whole image. Style for every icon: flat, minimal,
> modern dark-UI icon; simple bold geometric silhouette; main shape light grey #D9DDE2 with ONE accent color
> #8DA5F3 (soft blue); subtle soft shading; same line weight and visual size in all cells; readable at 16×16 px.
> Icons, left to right, top to bottom: 1. City – three small buildings with a tiny person in front.
> 2. World clock – a round clock with a small sun and moon. 3. Road network – two lanes with arrows in opposite
> directions. 4. Walk network – footprints on a sidewalk strip. 5. Traffic signal – a traffic light with the
> lowest lamp in the accent color. 6. Crosswalk – zebra stripes with a walking person. 7. Stop sign – an
> octagon with a white bar. 8. Parking area – three parking bays seen from above, one car in the
> accent color. 9. Transit stop – a bus stop shelter with a pole sign.
> 10. Transit line – a bus seen from the side on a curved route line. 11. Place – a map pin over a house.
> 12. Scenario point – a bench with a seated silhouette. 13. Population zone – a dashed polygon with two
> people. 14. Citizen – a single standing person, head in the accent color. 15. Wanted level – a star with a
> small siren. 16. City debug – a magnifier over dots on a grid.

Řez do SVG: rozšířit `cut_2d_klay_gemini.py` o list `City/icons_city_1.jpeg` (4 × 4) s názvy tříd
v tomto pořadí: APGECity, APGEWorldClock, APGERoadNetwork, APGEWalkNetwork, APGETrafficSignal, APGECrosswalk,
APGEStopSign, APGEParkingArea, APGETransitStop, APGETransitLine, APGEPlace, APGEScenarioPoint,
APGEPopulationZone, APGECitizen, APGEWantedLevel, APGECityDebug.

Modely (Klay, ne Gemini): semafor (3 hlavy, chodecký), zastávka s přístřeškem, lavička, popelnice, značky
STOP / přednost / přechod, sloupek s jízdním řádem. Ve stylu PS1, sada v `res://city/props/`.

---

## 20. Otevřené otázky (pro uživatele, nebrání začít C0–C6)

1. **Policie a záchranka (po v1):** stačí signál `crime_reported` + APGEWantedLevel, nebo navrhnout i jednotky
   (výjezd aut se sirénou po síti pruhů, pátrání podle popisu, zatýkání, sanitka k zraněným)?
2. **Rozhovory a vztahy mezi NPC (po v1):** rodiny, přátelé, kolegové, kteří se zdraví a mluví spolu
   (ambientní dialogy), závazné vztahy pro Story?
3. **Interiéry (fáze 2):** oživení interiéru, když do něj vejde hráč (obyvatelé podle plánu uvnitř Brikk
   budovy: domácnost, obchod, bar). Navrhnout jako samostatný dokument?
4. **Hlasy:** nahrát / vygenerovat barky (TTS) v češtině, nebo zatím jen titulky?
5. **Děti:** v 24 variantách nejsou (rozsah Persony je dospělý). Přidat archetyp dítě a rutiny škola / hřiště?
6. **Kola a motorky:** v grafu pruhů je druh BIKE připravený, modely a lokomoce nejsou v1.
7. **Hra „zombie-survival“:** má se město umět „rozpadnout“ (apokalypsa: obyvatelé se mění v zombie, provoz
   zmizí, opuštěná auta)? Návrh s tím počítá přes příznaky agentů (DEAD, flags) a `push_activity`, ale vlastní
   režim by šel doplnit.
8. **Počet hráčů v MP:** 2–4 (rozpočet výše), nebo víc? Při 8+ hráčích daleko od sebe je potřeba omezit
   simulaci serveru (strop T3 na hráče, hrubší T1).
