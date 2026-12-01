# Street Studio – Etapa A: audit a návrh

Zadání: `docs/prompts/STREETS_PROMPT.md`. Etapa A = audit a návrh, **žádný kód**. Rozhodnutí v ADR-055.
Odpovědi uživatele z 2026-11-03: doba hry = současnost, krev a těla střídmě (jen u barikád, nemocnice, nehod),
rozpad postupuje v čase hry, scénáře: evakuace a zácpa, vojenská zóna, nemocnice/poliklinika, rabované obchody.

---

## 1. Audit – co už je

### 1.1 Systémy (rozšíříme, nepíšeme vedle)
| Soubor | Co dělá dnes | Role ve Street Studiu |
|---|---|---|
| `tools/geo_pipeline/steps/props.py` | lampy podél ulic (á 32 m), auta podél ulic (18 %), lavičky na náměstí a v parcích, ploty zahrad (ZABAGED) | L2 pravidla (lampy, auta, lavičky) → přesun do `data/definitions/streets/rules/` |
| `tools/geo_pipeline/steps/sites.py` | hřiště, sportoviště, areály, parky, typy lamp podle místa (ADR-042, ADR-047) | L0 (OSM leisure) + L2 (vybavení hřišť, lampy) |
| `tools/geo_pipeline/steps/clearance.py` | odstraní props z vozovek, cest, kolejí a budov | zůstává jako poslední krok (validace kolizí) |
| `tools/geo_pipeline/steps/landmarks.py` | kříže, pomníky, sloupy, zdi, parkoviště, koše, květináče ze ZABAGED | L0 (ZABAGED) |
| `world/props/prop_streamer.gd` | MultiMesh bodů po chuncích, ploty a pletiva jako mesh + kolize, plochy hřišť, záznamy pro interakce (herní vrstva projektu) | základ `StreetStreamer` (rozšíření, ne nový systém) |
| `world/props/override_streamer.gd` + `data/overrides/*.json` | ruční objekty podle fotek (ploty, zdi, živé ploty, značky, sloupy s dráty, lampy, V3S, auta, popelnice, lešení, box), `suppress` | L3 – formát zůstává kompatibilní |
| `world/roads/*` | vozovky, chodníky, obrubníky, mosty, vodorovné značení | podklad pro pravidla (osy, hrany chodníků, přechody) |
| `core/util/multimesh_buffer.gd` | buffery MultiMesh z vlákna (ADR-051) | použije `StreetStreamer` |
| `ui/debug/debug_overlay.gd` | F3, F7 | F7 ukáže i ID objektu ulice |

### 1.2 Data v okrese (zpracovaná, 25 regionů)
| Typ (props.json) | Počet | Zdroj |
|---|---|---|
| lampy (5 typů: obecná, kobra, betonová, moderní, historická, parková) | 15 869 | pravidlo |
| auta | 7 715 | pravidlo |
| lavičky | 8 348 | pravidlo (hustota v parcích je zřejmě přehnaná – ověřit) |
| koše | 2 101 | ZABAGED / pravidlo |
| kontejnery a velkoobjemové kontejnery | 958 | pravidlo (areály) |
| zemědělské (balíky, traktory, přívěsy, hnůj, silo) | 1 784 | pravidlo (areály) |
| hřiště a sportoviště (branky, prolézačky, houpačky, skluzavky, pískoviště, koše, sítě, tribuny) | 266 | OSM + pravidlo |
| záhony, světlomety, rampy, palety | 1 125 | pravidlo |
| ploty (linie) / pletiva / plochy | 7 477 / 441 / 409 | ZABAGED / OSM |
| ruční místa (`data/overrides`) | 1 místo (Benešov, křižovatka u Ploučnice) | ručně |

Chybí úplně: dopravní značky (kromě ručních), signalizace, zastávky, hydranty, poklopy a vpusti, sloupky,
stojany na kola, poštovní schránky, kontejnery na tříděný odpad, popelnice u domů, uliční cedule, čísla domů,
reklama a plakáty, sloupy s dráty (kromě ručních), praskliny a záplaty asfaltu, celá postapokalyptická vrstva.

### 1.3 RÚIAN adresní místa (už stažená, `data/processed/ruian_extra/`)
Vzorek Benešov + Děčín-západ (2 regiony): **4 925 adres, 2 198 s číslem orientačním, 245 ulic**. Každá adresa má
text (`Teplická 424/69`), kód ulice a bod `at_local`. Bod leží uvnitř budovy (medián 2,6–2,9 m od obrysu, ADR-033),
takže číslo domu se umístí na fasádu nejbližší ulici s tím názvem. Uliční cedule = rohy budov u křižovatek, kde se
mění kód ulice. RÚIAN má i **výtah v budově** (`vybavenivytahemkod` 1 = má výtah: 94 budov ve vzorku) – použije se
pro výtahy v panelácích (Building Studio).

### 1.4 OSM a Mapillary – počty
- **OSM (Overpass):** dotaz na počty uličních prvků okresu (lampy, značky, přechody, zastávky, lavičky, koše,
  tříděný odpad, schránky, stojany, hydranty, sloupky, sloupy, poklopy, reklama) z cloudu nejde (síť) a veřejné
  servery Overpass z PC dnes vracely 504 / neodpovídaly. **Doplním**: buď počkat na Overpass, nebo stáhnout výřez
  OSM z Geofabriku (Česko, ~0,9 GB .pbf) na PC a vyfiltrovat `osmium` (bez zátěže Overpassu, opakovatelné).
- **Mapillary:** detekce objektů a značek jdou jen s API klíčem uživatele (otázka 1).

---

## 2. StreetSpec – kanonický popis ulice (navrženo)

Soubor na chunk: `data/processed/regions/<r>/streets/streets_{x}_{z}.json.gz`, schéma
`tools/street_studio/schema/street_spec.schema.json`. Vrstvy L0 → L1 → L2 → L3, APO se počítá za běhu.

```jsonc
{"spec": "street/1", "chunk": [x, z], "region": "r0_0",
 "objects": [
  {"id": "c12_-3/L0/osm:node/123456", "type": "bench", "variant": "benesov_wood_1990",
   "pos": [x, y, z], "yaw_deg": 92.0,
   "attach": {"to": "ground|wall|pole|building", "ref": "RUIAN-…"},
   "params": {"sign_code": "B20a", "text": "50"},
   "source": "osm|mapillary|streetview|ruian|zabaged|rule|manual", "confidence": 0.9,
   "interactive": "seat|container|vehicle|barrier|water|none", "container": {"type": "street_bin"},
   "locks": [], "suppressed": false}],
 "lines": [{"id": "…/L0/zabaged:135/77", "type": "fence", "profile": "mesh_panel", "points": [[x, y, z], …], …}],
 "areas": [{"id": "…/L2/rule:playground/3", "type": "playground", "polygon": [[x, z], …], "scatter": "playground_cz"}]}
```
- **ID:** zdrojové ID, kde je (OSM node, Mapillary feature, RÚIAN adresní místo, ZABAGED objekt), jinak
  `chunk/vrstva/pravidlo/pořadí` v deterministickém pořadí. ID se nemění mezi zpracováními (delty savu).
- **Pořadí:** L2 doplní jen tam, kde L0/L1 nic stejného typu není (dedup 3 m podle typu, u lamp 8 m).
  L3 (editor + `data/overrides`) má přednost, zamčené objekty automatika nepřepíše ani nesmaže.
- **Migrace:** `props.json` → L2 (`source: rule`), landmark props → L0 (`zabaged`), `data/overrides/*.json` → L3.
  Starý formát se dál načítá, dokud uživatel nepotvrdí přechod (stejně jako BuildingSpec v2).

## 3. Pravidla L2 (data v `data/definitions/streets/rules/*.json`)
| Prvek | Pravidlo (výchozí, laditelné) |
|---|---|
| lampy | podél silnic s chodníkem, 25 m (centrum) – 35 m (okraj), strana podle typu ulice; typ podle ADR-047 |
| značky | vjezd do obce (IS12a/b s názvem obce z RÚIAN), přednost na křižovatkách podle hierarchie (P2 na hlavní, P4/P6 na vedlejší; nikdy z obou stran), IP6 u přechodů, zóna 30 na sídlištích, zákazy stání v úzkých ulicích, B20a podle typu silnice |
| uliční cedule | roh budovy u křižovatky, 2,7 m, na budově (jinak na sloupku); text z RÚIAN |
| čísla domů | u vchodu každé budovy s adresou: červená tabulka č.p., modrá č.o. (ověřit podle snímků) |
| koše | u laviček, zastávek, vchodů obchodů a škol, v parcích á 40 m |
| tříděný odpad | stanoviště na sídlištích a u obchodů: žlutá (plast), modrá (papír), zelená a bílá (sklo), oranžová (kovy/nápojové kartony), hnědá (bio) |
| popelnice | u branky rodinného domu (1–2), u bytovky stanoviště 1 100 l |
| lavičky | parky, náměstí, zastávky, kostel, hřbitov (hustotu z dnešních 8 tis. zkontrolovat) |
| zastávky | z OSM `highway=bus_stop`; označník, ve městě přístřešek, lavička, koš, fiktivní jízdní řád |
| poklopy a vpusti | vpusti u obrubníku á 20–40 m a v nejnižších místech, poklopy na ose ulice |
| hydranty, sloupky, zábradlí, stojany, schránky, reklama | podle §6 zadání; plakáty fiktivní, česky |
| auta | parkovací pruhy a stání, dvory rodinných domů; modely současné (bez značek) |
| povrchy | praskliny, záplaty, skvrny, snížené obrubníky u vjezdů a přechodů – do vertex barev a vzorů silnice (žádné další vrstvy, ADR-052) |
| zahrady | sušáky, trampolíny, bazény (už z OSM), kompostéry, dříví u zdi, skleníky – podle velikosti zahrady |

## 4. Postapokalyptická vrstva (APO)
- Deterministicky z (chunk, den, seed, zóna); monotónní vývoj (co se rozbije, zůstane rozbité). Den
  a události (výpadek proudu, požár, bouřka) z `GameClock`; nenačtené chunky se dopočítají
  při načtení. Rozpad: odpadky u zdí a v rozích (podle hran budov a obrubníků), auta v zácpách ve směru z města,
  „události“ boje (mrtvola + krev + nábojnice + upuštěná taška), rez a špína přes parametry materiálu.
- **Návrh zón** (`data/definitions/streets/apo_zones.json`, potvrdí uživatel):
  | Místo | Scénář |
  |---|---|
  | Benešov n. Pl. – průtah I/13 a most přes Ploučnici u náměstí | evakuační zácpa směr Děčín, policejní zátaras na mostě |
  | Benešov – náměstí Míru | vyrabované obchody, rozbité výlohy, vozíky, vzkazy na zdech |
  | Děčín – Tyršův most a Nový most (I/13) přes Labe | vojenské kontrolní stanoviště, pytle s pískem, pletivo, opuštěná technika |
  | Děčín – nemocnice | sanitky, stany, nosítka, pytle na těla (střídmě) |
  | Děčín – Teplická / Podmokly (centrum) | rabované obchody, barikády z nábytku, spálená auta |
  | Děčín – sídliště (Bynov, Staré Město, Boletice) | zabarikádovaná přízemí, prostěradla z oken, vzkazy |
  | Děčín – hlavní tahy ven (I/13 na Ústí, I/62, I/13 na Benešov) | zácpy opuštěných aut, odtažené vraky |
  | Verneřice a venkov | opuštěné traktory, otevřená vrata stodol, zdivočelé zahrady |
- Křivky rozpadu podle §7.3 zadání v `apo_config.tres` + Sandbox (eroze).

## 5. Ve hře
- `StreetStreamer` = rozšíření `PropStreamer` (+ `OverrideStreamer` pro L3): StreetSpec a APO ve vlákně,
  MultiMesh přes `MultiMeshBuffer`, značky jedna geometrie + index do atlasu v `INSTANCE_CUSTOM`.
- Viditelnost: drobnosti 30 m, střední 120 m, velké 400 m; kolize jen do 25 m a jen kde je potřeba; odpadky bez
  kolize; popelnice a koše jako RigidBody až po interakci. Okludery budov (ADR-051) šetří i ulice.
- Krev, skvrny, praskliny bez decalů jako druhé vrstvy (problikávání, ADR-052): do vertex barev / vzorů povrchu
  silnice a chodníku; `Decal` uzly jen pro max. 32 nejbližších čerstvých skvrn – změřit.
- Interakce přes herní vrstvu projektu (`ContainerComponent`, `nearby_interaction_records` v `PropStreamer` už existuje).

## 6. Editor (Etapa I)
`EditorPlugin`: vrstvy barevně podle zdroje, výběr/posun/otočení, typ, varianta, parametry (kód značky, text, číslo
domu), scatter štětec s pravidlem, malování APO zón a hustoty odpadků, náhled APO pro den, zamčení, porovnání se
snímkem ze stejné pózy (sdílené s Building Studiem), dávkové přegenerování. Ukládá L3 do
`data/overrides/streets/*.json`. Ve hře F7 nad objektem → ID + otevření v editoru.

## 7. Rozpočet (limit 3 GB)
| Položka | Odhad | Limit |
|---|---|---|
| StreetSpec všech chunků (gz) | ~60–120 MB (≈ 3 000 chunků × 20–40 kB) | 0,5 GB |
| Assety (procedurální props, atlas značek 2K, CC0 modely) | ~150–400 MB | 2 GB |
| Cache (buffery, masky rozpadu) | ~100 MB | 0,5 GB |
Kontrola `tools/size_report.py`.

## 8. Otázky na uživatele – odpovědi 2026-11-04
1. **Mapillary:** bez Mapillary (L0 = OSM + RÚIAN + ZABAGED, zbytek pravidla).
2. **OSM data:** výřez Geofabrik → `tools/street_studio/fetch_osm.py` (`run_streets.bat fetch_osm`, potřebuje
   `python -m pip install osmium`), výstup `data/raw/streets/osm_street_nodes.json` + počty podle typu.
3. **APO zóny:** potvrzeny tak, jak jsou v §4.
4. **Blender:** uživatel ho má – české specifické objekty (koše, označníky zastávek, kontejnery na tříděný odpad)
   mohou být modely ze skriptu pro Blender (`tools/street_studio/blender/`), jinak procedurálně jako dosud.

## 8a. Etapa C – hotovo (ADR-056)
`run_streets.bat fetch_osm` (PC) → `build_streets.py` (cloud, numpy + shapely) → `<region>/props/streets.json`
+ `data/packs/zz_streets_01.zip`. V okrese 5 168 bodů: sloupy vedení 2 608, stožáry 423, označníky 350,
info tabule 264, lavičky 208, přechody 200, rozcestníky 159, lampy 142, přístřešky 141, tříděný odpad 107,
koše 101, schránky 78, značky 88, výdejní boxy 51… Ověřeno renderem u autobusového nádraží v Děčíně.

## 9. Další etapy
B (StreetSpec + migrace bez vizuální změny) → C (OSM + RÚIAN + Mapillary, katalog značek a atlas; akceptace:
náměstí Benešov a ulice v Děčíně) → D (snímky) → E (pravidla) → F (APO) → G (interakce) → H (optimalizace)
→ I (editor) → J (celé území).
