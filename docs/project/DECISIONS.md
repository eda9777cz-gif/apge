# Rozhodnutí (ADR)

Formát: Kontext → Rozhodnutí → Alternativy → Důsledky.

## ADR-001: Git repozitář vedený v cloudové session
- **Kontext:** Claude nemá terminál na uživatelově PC (jen přístup k souborům), nemůže tam spustit `git` ani `godot`.
- **Rozhodnutí:** Repozitář (historie, commity, tagy) žije v pracovním prostoru Clauda; pracovní soubory se po každém kroku kopírují do `C:\Users\edabr\Documents\zombie-survival`. Složka `.git` se na PC nekopíruje.
- **Alternativy:** a) ovládat PC přes computer use a spouštět git/godot v terminálu; c) uživatel spouští příkazy ručně.
- **Důsledky:** Historie commitů je primárně v cloudu. Po každé synchronizaci se na PC ukládá záloha `.git-history/*.bundle` (gitignore); z ní lze kdykoli obnovit repo: `git clone .git-history/zombie-survival.bundle`. Ověřování `godot --headless` na PC zatím neprobíhá automaticky – viz `PROGRESS.md` → Známé problémy.

## ADR-002: Složka `core/resources/` navíc oproti struktuře 2.1
- **Kontext:** Resource třídy s `class_name` používané autoloady (např. `WorldConfigData`) nepatří do `autoload/` ani `util/`.
- **Rozhodnutí:** Přidána `core/resources/` pro sdílené datové třídy. Instance `.tres` zůstávají v `data/definitions/`.
- **Alternativy:** dát je do `core/util/` (míchá data a logiku).
- **Důsledky:** Žádné; struktura 2.1 jinak beze změny.

## ADR-004: Vynucení statického typování přes GDScript warningy
- **Kontext:** Pravidlo 2 vyžaduje statické typování všude.
- **Rozhodnutí:** V `project.godot` zapnuty warningy `untyped_declaration`, `unsafe_property_access`, `unsafe_method_access`, `unsafe_cast`, `unsafe_call_argument` (úroveň Warn). `inferred_declaration` vypnut – `var x := 1.0` je povolené.
- **Alternativy:** úroveň Error (blokuje spuštění při každém přehlédnutí – zvážit později).
- **Důsledky:** Každý netypovaný kód je vidět v editoru i v `--headless` výstupu.

## ADR-005: Gravitace a fyzika
- **Kontext:** Master prompt: „vypnutý default gravity override“.
- **Rozhodnutí:** Výchozí gravitace projektu zůstává 9,8 m/s² (nepřepisuje se v `project.godot`); hráč (`CharacterBody3D`) bude gravitaci číst z `ProjectSettings` a ne ze své vlastní konstanty. Tick 60 Hz, V-Sync a Forward+ jsou výchozí hodnoty Godotu – editor je z `project.godot` odstraňuje, platí implicitně.
- **Důsledky:** Jedna pravda o gravitaci pro celý projekt.

## ADR-006: Formát uložené hry – delty, binární store_var
- **Kontext:** Svět je deterministický (§2.2), ukládat geometrii je zbytečné.
- **Rozhodnutí:** `SaveManager` ukládá jen globální stav a per-chunk delty (`Vector2i -> {klíč -> hodnota}`) přes `FileAccess.store_var` (bez objektů – bezpečné načítání). Verze formátu `SAVE_FORMAT_VERSION`.
- **Alternativy:** JSON (čitelný, ale neumí Vector2i/Vector3 bez konverze), `ResourceSaver` (.tres může spustit kód – riziko u sdílených savů).
- **Důsledky:** Při změně formátu nutná migrace (TODO phase-7).

## ADR-009: Procedurální zvuky kroků
- **Kontext:** Pravidlo: žádné assety neznámé licence; CC0 zvuky zatím nemáme.
- **Rozhodnutí:** `ProceduralAudio` syntetizuje krátké šumové zvuky podle povrchu (deterministicky, cache). Označeno TODO pro výměnu za CC0 nahrávky.
- **Důsledky:** Žádné licence; zvuk je jen orientační.

## ADR-011: Testovací scéna stavěná v kódu
- **Kontext:** Ručně psaná .tscn s desítkami těles je křehká.
- **Rozhodnutí:** `movement_test.gd` staví geometrii procedurálně (stejné pomocné funkce se později dají použít v dalších testech). Scéna obsahuje jen prostředí, hráče a HUD.

## ADR-012: Geo pipeline běží na PC uživatele, Křovák bez pyproj
- **Kontext:** Cloudové prostředí nemá přístup k ČÚZK, OSM ani PyPI; data (LAZ) jsou velká a leží na PC.
- **Rozhodnutí:** Pipeline se spouští lokálně (venv + `requirements.txt`). Transformace EPSG:5514 ↔ WGS84 je implementovaná v čistém numpy (EPSG GN 7-2 + Helmert, parametry PROJ towgs84), aby šla testovat i v cloudu a nezávisela na PROJ.
- **Alternativy:** pyproj (nutná instalace PROJ; nelze testovat v cloudu).
- **Důsledky:** Datumová přesnost ~1 m (jen pro zarovnání OSM); geometrie z ČÚZK zůstává v S-JTSK bez ztráty. Kontrolní bod Staroměstské nám. → (−742 806, −1 043 009) odpovídá známým hodnotám.

## ADR-013: Lokální systém otočený na zeměpisný sever
- **Kontext:** Síť Křovák je vůči zeměpisnému severu natočená o konvergenci (~7–8°); slunce a orientace (fáze 7) potřebují skutečný sever.
- **Rozhodnutí:** `LocalFrame` otáčí souřadnice o konvergenci v počátku; úhel je v `world_meta.json → grid_convergence_deg`.
- **Důsledky:** Převod lokální ↔ S-JTSK (debug overlay F3) musí použít tuto rotaci.

## ADR-014: Formát dlaždic terénu
- **Rozhodnutí:** 16bit unsigned LE RAW (`.r16`), (256/res + 1)² vzorků, výška normalizovaná per dlaždice (min/max v `tiles.json`) → přesnost ~1 mm i při 60 m převýšení. EXR odloženo (Godot RAW načte bez závislostí).

## ADR-015: Vlastní terén místo Terrain3D (zatím)
- **Kontext:** §4 Fáze 3 bod 4 – rozhraní pro výměnu implementace.
- **Rozhodnutí:** Vlastní `R16TerrainProvider` + `TerrainChunk` za abstraktním `TerrainProvider`. Terrain3D neověřeno pro 4.7 (GDExtension – navíc C++/GDExtension je bez svolení zakázáno, pravidlo 2).
- **Důsledky:** Plná kontrola nad streamingem a formátem; výkon GDScriptu při dekódování .r16 (66k vzorků/dlaždici) běží ve vlákně – zapsat do PERF_NOTES po měření.

## ADR-016: Syntetická testovací data jen v tests/fixtures
- **Kontext:** Pravidlo 5 zakazuje vymyšlená geodata; streaming je ale potřeba testovat dřív, než budou reálná data.
- **Rozhodnutí:** Syntetické dlaždice (sinusové kopce) výhradně v `tests/fixtures/terrain_synthetic/`, s `synthetic: true` ve world_meta a varováním v README i v debug overlay. Hra je nikdy nenačítá.

## ADR-018: Exteriér generovaný jako vlastní geometrie (zatím bez modulárních meshů)
- **Kontext:** §4 Fáze 5 – moduly zdí/oken; ručně modelované díly zatím nejsou.
- **Rozhodnutí:** Moduly fasády se generují procedurálně (quady s otvory). Rozhraní modulu (šířka, typ otvoru) je stejné, takže půjde později nahradit MultiMesh instancemi ručních dílů.
- **Důsledky:** Žádné assety, vše deterministické; vizuálně jednoduché (TODO rámy oken, římsy, přesahy střech).

## ADR-019: Zarovnání terénu pod budovami a silnicemi v pipeline
- **Kontext:** Budovy na svahu visely/byly zapuštěné, silnice se s terénem křížily (uživatel, screenshot).
- **Rozhodnutí:** Pipeline krok `flatten` upraví výškovou mřížku: pod budovou rovina podlahy, podél silnic rovina vozovky, s plynulým přechodem 3 m; budovy dostanou podklad (plintu). Mosty mají lineární profil mezi předmostími a terén pod nimi se nemění.
- **Alternativy:** zarovnání za běhu v Godotu (složité u streamingu, nekonzistence mezi LOD), deformace meshe budovy (nereálné).
- **Důsledky:** Reliéf je v zástavbě lokálně upravený (terasy) – odpovídá reálným terénním úpravám; výšky budov a stromů se počítají z původního terénu.

## ADR-020: Procedurální textury terénu a min-pooling LOD
- **Kontext:** Uživatel chce textury terénu; síť sandboxu nedovolí stahovat CC0 balíky. Vzdálený terén vystupoval nad silnice.
- **Rozhodnutí:** Textury generuje skript `tools/texgen` (vlastní tvorba, bezešvé FFT šumy, Voronoi), načítají se za běhu jako Texture2DArray. Hrubé LOD terénu berou minimum okolních vzorků.
- **Alternativy:** CC0 textury (ambientCG/Poly Haven) – lze kdykoli nahradit vrstvy ve stejném pásu; lineární LOD s posunem dolů.
- **Důsledky:** Žádné licence; vzhled stylizovaný. Vzdálené kopce jsou o desítky cm nižší (nepostřehnutelné).

## ADR-021: Souvislé plochy silnic z 2D sjednocení
- **Kontext:** Křižovatky slepené z pásů měly díry, přesahy a chodníky končící před rohem (uživatel, screenshoty).
- **Rozhodnutí:** Pipeline krok `road_surface` počítá vozovku a chodníky jako sjednocení polygonů celé sítě (shapely, po dlaždicích s okrajem), výšky IDW z os silnic, triangulace po buňkách 4 m; z linií se v Godotu staví jen mosty a značení.
- **Alternativy:** polygony křižovatek nad pásy (z-fighting, nespojité chodníky), runtime CSG (pomalé).
- **Důsledky:** roads.json ~21 MB; domy do 0,6 m od plochy mají podlahu ve výšce chodníku; flatten zarovná terén pod plochami.

## ADR-022: Procedurální interiéry v generátoru budov
- **Kontext:** Budovy byly prázdné skořápky.
- **Rozhodnutí:** `InteriorGenerator` ve stejném vláknovém průchodu: stropy pater s otvorem, dvouramenné schodiště se střídáním pruhů, BSP příčky; zvláštní mesh s dohledem 70 m.
- **Důsledky:** Více trojúhelníků na budovu (omezeno dohledem); kolize interiéru vždy (hráč může vejít).

## ADR-023: Režim regionů pro velká území
- **Kontext:** Celý Ústecký kraj (~5 300 km²) se nevejde do jednoho průchodu pipeline (paměť, globální sjednocení silnic) ani do jednoho souboru na straně hry.
- **Rozhodnutí:** `build_region.py` dělí území (polygon okresu/kraje z RÚIAN) na čtverce 4096 m v jednom lokálním rámci s pevným počátkem (náměstí Míru, Benešov n. Pl.). Každý region běží celou pipeline s okrajem 300 m a `region_clip` uloží jen chunky, jejichž střed je v core. Hotový region má `.done` (navazování po přerušení) a zapíše se do `regions/index.json`. V Godotu `RegionIndex`, `RegionTerrainProvider` (terén všech regionů) a `RegionChunkLoader` (líné načítání souborů regionů podle polohy).
- **Důsledky:** Na hranicích regionů mohou být drobné švy (silnice se počítají zvlášť, ale z téhož okraje 300 m, takže se kryjí). Konvergence poledníků Křováku se ve větší vzdálenosti od počátku projeví mírným pootočením – pro hratelnost zanedbatelné. Nad ~50 km od počátku bude nutný floating origin (přesnost float32).

## ADR-024: BuildingSpec v2 – jeden popis budovy ve třech vrstvách
- **Kontext:** Building Studio (BUILDINGS_PROMPT §5) potřebuje jediný zdroj pravdy pro generátor, který kombinuje
  otevřená data, analýzu snímků a ruční opravy, a ruční opravy musí přežít nové zpracování dat.
- **Rozhodnutí:** Vrstvy L0 open_data (pipeline, `data/processed/regions/<r>/buildings/spec_{x}_{z}.json`),
  L1 imagery (`…/studio/imagery_{x}_{z}.json`, zvlášť, aby je pipeline nesmazala), L2 manual
  (`data/overrides/buildings/<id>.json` v gitu + stávající `data/overrides/*.json`). Skládání po polích za běhu
  (Godot `SpecLoader`) i v Pythonu se stejnými testy; seznamy se nahrazují celé, `null` maže, `locks` chrání pole
  před automatikou. Fasády jsou klíčované indexem hrany normalizovaného půdorysu + kotvou (střed, normála, délka)
  pro přemapování při změně půdorysu. Odhady nesou `source` a `confidence`.
- **Alternativy:** a) předpočítané sloučení v pipeline (ruční úprava by vyžadovala nový běh pipeline),
  b) jeden soubor se všemi vrstvami (pipeline by přepisovala ruční práci), c) binární formát (nečitelné diffy L2).
- **Důsledky:** Staré `buildings_{x}_{z}.json` a overrides zůstávají čitelné (fallback, migrace v Etapě B).
  Komprese řeší ZIP balíky regionů. Generátor dostane `generator_version` do klíče cache.

## ADR-025: Fasáda jako mřížka podlaží × os oken
- **Kontext:** Dnešní generátor losuje okno pro každý modul a podlaží zvlášť → okna nejsou ve svislých osách,
  což u skutečných domů neplatí; plánovač interiéru potřebuje znát okna předem.
- **Rozhodnutí:** Fasáda = `axes` (středy sloupců 0–1 podél hrany, společné všem podlažím) + `floors[].bays[]`
  s typem otvoru. Analyzátor i generátor pracují s osami. Sdílené stěny (soused do 0,5 m) nemají otvory.
  Bez specifikace se mřížka odvodí deterministicky z archetypu (osy, ne náhoda po modulech) – změna vzhledu
  budov bez specifikace až v Etapě C po souhlasu uživatele.
- **Důsledky:** Exteriér a interiér čtou stejný seznam oken (příčka nikdy přes okno). Okna mají stabilní ID
  `F<hrana>/W<podlaží>_<osa>`.

## ADR-026: Zdroje snímků ulic a licence
- **Kontext:** Prompt povoluje Street View a Mapy.com přes oficiální API. Podmínky Google Maps Platform
  (§3.2.3 a–c) ale zakazují hromadné stahování a ukládání Street View snímků a vytváření obsahu z nich;
  statická panoramata Mapy.com jsou podle dokumentace jen pro online zobrazení bez ukládání.
- **Rozhodnutí (potvrzeno uživatelem 2026-11-03):** automatické zpracování jen ze zdrojů s licencí, která
  analýzu dovoluje – **Mapillary** (CC-BY-SA, uvedení v CREDITS) a vlastní fotky uživatele (workflow
  OVERRIDES.md). Google/Mapy.com jen jako odkaz pro ruční porovnání v editoru, nic se z nich neukládá ani
  neanalyzuje. Adaptéry zdrojů mají společné rozhraní, takže lze přidat další otevřené zdroje.
- **Důsledky:** Pokrytí bude nižší (Mapillary v menších obcích řídké) → víc fasád `inferred` a víc ruční práce
  v editoru; nulové náklady na API.

## ADR-027: Plánovač interiérů v GDScriptu, plán jako data
- **Kontext:** Interiér se má generovat líně ve hře a zároveň ručně upravovat v editoru se stabilními ID.
- **Rozhodnutí:** `InteriorPlanner` (čistá funkce, vlákna) → `InteriorPlan` (místnosti, příčky, dveře, schodiště,
  okna, nábytek, kontejnery) → `InteriorBuilder` (geometrie po buňkách). Stejný kód používá editor; ruční plán
  se ukládá do `interior.manual_plan` (L2). Python interiéry negeneruje. Postup: jádro → chodba → jednotky po
  osách oken → dispozice dělením obdélníků s omezeními → validace, max. 8 seedů, fallback = dnešní BSP.
- **Alternativy:** plán v Pythonu offline (duplicitní logika s editorem, velká data na disku).
- **Důsledky:** Plány se cachují (klíč = hash spec + generator_version); savy se váží na ID místností a kontejnerů.

## ADR-028: HLOD na chunk a vlastní viditelnost interiérů
- **Kontext:** Dnes 1–2 MeshInstance s až 11 povrchy na budovu, ~3 100 draw calls v Benešově; Děčín je ~4×
  hustší. Godot 4 nemá vestavěné rooms & portals.
- **Rozhodnutí:** LOD0 < 60 m plná budova, LOD1 60–300 m sloučený mesh chunku s okny v materiálu a interior
  mapping shaderem, LOD2 > 300 m krabice + střechy chunku (1 draw call). Interiér jako `BuildingInterior`
  po buňkách, generovaný líně (< 40 m), viditelnost přes portály z plánu testovaná 10× za s s hysterezí,
  occludery z obálek budov. Bake vs. runtime se rozhodne po měření (Etapa G).
- **Důsledky:** Kit prvků přes MultiMesh na chunk; materiály ze sdílené knihovny (málo povrchů).

## ADR-029: Rozšíření dat RÚIAN v pipeline
- **Kontext:** Pipeline stahuje stavební objekty se všemi atributy, ale ukládá jen kód, č.d., způsob využití
  a zastavěnou plochu; surová data se po regionu mažou. Počet bytů, podlahová plocha, výtah, přípojky
  a adresní místa jsou pro interiéry a vchody klíčové.
- **Rozhodnutí:** Nový krok `building_spec` (a úprava `buildings`) uloží všechny vyplněné technické atributy
  a adresní místa (body adres → vchody, počet sekcí). Nejdřív sonda na PC: které atributy veřejná služba
  skutečně vyplňuje (podíl na vzorku Benešova a Děčína), výsledek do `DATA_SOURCES.md`.
- **Důsledky:** Nové zpracování regionů (jen kroky budov, terén se nepočítá znovu – nutno ověřit, že
  `build_region.py` umí spustit podmnožinu kroků nad hotovým regionem).

## ADR-030: Rozpočet velikosti 50 GB
- **Rozhodnutí:** Limity podle BUILDINGS_PROMPT §9, hlídá `tools/size_report.py`, výsledek v reportu každé etapy.
  Snímky jen výřezy (max 1600 px, JPEG 85 %), originály se po přijetí fasády mažou; náhledy 512 px; cache LRU.
- **Důsledky:** Dnes ~1,2 GB geodat; největší riziko jsou snímky (5–10 GB) a `.godot/` import cache.

## ADR-031: Vizuální styl budov, interiérů a nábytku – PS1
- **Kontext:** Uživatel zvolil pro budovy a nábytek styl her z PlayStationu 1 (2026-11-03). BUILDINGS_PROMPT
  §8.4 počítal s PBR texturami do 2K.
- **Rozhodnutí:** Low-poly geometrie (kus kitu fasády ≤ 100 trojúhelníků, nábytek ~30–400), textury
  64–128 px (max. 256) s filtrem nearest a omezenou paletou, jen albedo, barva z vrcholů × textura, zapečené
  stínování do vrcholů. Společný shader `ps1_surface` (přichycení vrcholů, volitelné afinní mapování, mlha) –
  parametry v Resource, vypínatelné v `Settings`. CC0 low-poly assety (Kenney, Quaternius) nebo procedurální/bpy;
  PBR zdroje jen po zmenšení a kvantizaci skriptem.
- **Alternativy:** realistické PBR (původní zadání) – výrazně větší data a práce na assetech, horší výkon.
- **Důsledky:** Rozpočet assetů klesne pod 0,5 GB, levnější HLOD a interior mapping.
- **Doplněno 2026-11-03 (uživatel):** styl PS1 platí pro **celou mapu** – terén, silnice, vegetace, auta, props
  i budoucí postavy. Shader `ps1_surface` se postupně zavede do všech materiálů světa a přibude
  vypínatelný celoobrazovkový efekt (nižší vnitřní rozlišení, 15bit barvy s ditheringem, mlha) v `Settings`.
  Stávající textury terénu (`tools/texgen`) se přegenerují v PS1 rozlišení a paletě.

## ADR-032: Ověřování Godotem 4.7.2 headless v cloudové session
- **Kontext:** ADR-001 počítal s tím, že `godot --headless` jde spustit jen u uživatele. V cloudu je dostupný
  oficiální build 4.7.2-stable (stejná verze jako editor uživatele).
- **Rozhodnutí:** Každý krok se v cloudu ověří: `tests/tools/check_scripts.tscn` (překlad všech skriptů),
  testovací scény (např. `spec_tests.tscn`, i nad skutečnými daty z `data/packs`), krátký běh hlavní scény
  (`--quit-after`) bez chyb a kontrola warningů statického typování přes Godot LSP (headless `--editor --lsp-port`).
  Uživatel dál ověřuje vzhled ve hře (screenshoty).
- **Důsledky:** Při zavedení se našlo a opravilo 50 warningů z předchozích kroků. Generované assety
  (`tools/texgen`, `tools/audio`) v cloudu nejsou → chyby jejich načítání se v cloudových bězích ignorují.

## ADR-033: Plánovač interiérů – pravoúhlé dělení v rámci budovy (Etapa E)
- **Kontext:** Etapa E (BUILDINGS_PROMPT §7) chce interiér ze skutečných omezení: jádro u vchodu, byty podle RÚIAN,
  obytné místnosti s oknem, příčky nikdy přes okno. Uživatel (2026-11-03): nejdřív celá stavba domu, nábytek až potom.
- **Rozhodnutí:** `InteriorPlanner` (GDScript, vlákna) dělí **hlavní obdélník** půdorysu (v rámci podél nejdelší
  hrany, bez malých výstupků) na obdélníky: pás jádra přes celou hloubku u hlavního vchodu (schodiště s podestami
  na obou koncích + chodba, ramena v celé výšce podlaží), boční části na byty (1 na stranu přímo z jádra, víc →
  středová chodba „dvojtrakt“), v bytě předsíň (u přístupu / středem / do hloubky podle tvaru) a místnosti řezané
  kolmo na předsíň. Každý řez a hrana pásu hledá polohu mimo okna a dveře fasády (≥ 0,45 m od otvoru).
  Obytné místnosti dostanou úseky s okny, bez okna se z nich stane komora/sklad. Dveře podle stromu přístupu
  (předsíň → jádro, místnost → předsíň), byt má jeden vstup ze společných prostor. Validace dostupnosti,
  max. 4 pokusy (seed), jinak dnešní `InteriorGenerator`. Počet bytů z RÚIAN (`pocetbytu`), jinak odhad.
  Podlaží bez vlastního bytu = pokoje k bytu pod ním (`A*`). Dvorní/členité a kosé půdorysy (výplň < 72 %,
  pokrytí obdélníku < 80 %) zatím jednoduchý interiér.
- **Alternativy:** constraint solver / graf sousednosti (§7.2 promptu) – pomalejší a hůř laditelné; BSP (dosavadní) –
  nerespektuje okna ani byty.
- **Důsledky:** Na 400 budovách u náměstí: plán u ~80 % budov s dispozicí (zbytek jednoduchý interiér),
  0,5 % obytných místností bez okna, počet bytů sedí u ~89 % budov s RÚIAN. Cena ~3,5 ms na budovu ve vlákně.
  Plán je serializovatelný (`InteriorPlan.to_dict`, stabilní ID místností). TODO: rozklad dvorních budov na křídla,
  sklep (potřebuje díry v terénu), půda/podkroví, typologie z katalogu, zábradlí u schodiště.
- **Doplněno (E2):** Půda = další podlaží plánu (`InteriorPlan.attic`), jen když hřeben ≥ 2,3 m nad stropem a podél
  posledního ramene je ≥ 1,85 m nad hlavou (přibližný model střechy od obvodu půdorysu); u domů s půdou leží ramena
  uprostřed hloubky (pod hřebenem). Kolize ramen schodiště je hladká rampa (stejně jako u vstupních schodů),
  stupně jsou jen vizuální – kapsle hráče na hranách stupňů uvízne.

## ADR-034: Nábytek – Kenney Furniture Kit (CC0), pravidlové rozmístění, pečení zblízka (Etapa F)
- **Kontext:** Uživatel (2026-11-03): nábytek z free assetů, které sedí do PS1; licence jen CC0; vybavení podle doby
  budovy, opuštěné a lehce vyrabované.
- **Rozhodnutí:** Modely Kenney Furniture Kit (CC0; v projektu jen použité GLB z balíčku, 100–800 trojúhelníků, barvy v materiálech, bez textur)
  v `assets/models/furniture/kenney/`. `FurnitureLibrary` je jednou na hlavním vlákně převede na pole trojúhelníků
  s barvou vrcholů (měřítko ×2, střed, přední strana +Z). Katalog a pravidla místností v
  `data/definitions/furniture/furniture_catalog.json` (umístění wall/corner/center/rug/around/on:/front:, kontejner,
  vysoký kus nesmí před okno, doba budovy). `FurniturePlanner` (vlákno, deterministicky) rozmístí kusy při generování
  budovy do `InteriorPlan.furniture` se stabilními ID kontejnerů `"<místnost>/C<n>"`; před dveřmi zůstává volná zóna.
  Mesh nábytku (jeden na budovu, sdílený PS1 materiál) a kolizní kvádry větších kusů se pečou ve vlákně až zblízka
  (spolu s kolizí budovy, < 70 m), viditelnost 45 m. Stažení: zabudovaným prohlížečem uživatele (cloud nemá přístup
  na kenney.nl), licence ověřena v `License.txt` balíčku.
- **Alternativy:** procedurální nábytek (kvádry) – horší vzhled; Quaternius a další – zatím nedostupné přes síť.
- **Důsledky:** Na 400 budovách u náměstí ~9 700 kusů, ~6 500 kontejnerů. Paměť: pečený nábytek jen u budov
  v okolí hráče (TODO: uvolnění při vzdálení). Převržené a posunuté židle jako znak opuštění.
- **Doplněno ADR-031 (2026-11-03):** interiéry používají variantu `ps1_surface_indoor` (unshaded, pevné stínování podle
  normály, jas `indoor_light`) – slunce s velkým normal bias prosvítalo tenkými zdmi a strop dostával barvu země
  z oblohy. Povrchy budovy se slučují (`BuildingGeometry.*_GROUPS`, barvy ve vrcholech) kvůli draw callům.

## ADR-035: Typologie budov jako data (Etapa E3)
- **Kontext:** BUILDINGS_PROMPT §7.3 – každý druh domu má jiná pravidla jádra, chodeb a dispozic.
- **Rozhodnutí:** Katalog `data/definitions/buildings/typologies/*.json` (14 typů: měšťanský dům, pavlač, činžák,
  panelák, bytový dům socialistický a moderní, rodinné domy podle doby, šumperák/kostka, vila, úřad, obchod,
  výchozí). Výběr podle archetypu, doby, konstrukce, roku, podlaží, centra a hloubky (nejvyšší priorita).
  Typologie řídí typ chodby (`middle` dvojtrakt, `facade`, `courtyard` = pavlač podél protější fasády), využití
  přízemí, odhad a strop počtu bytů, programy bytů podle plochy, dobu vybavení a půdu (`storage` / `habitable`
  s ložnicí pod hřebenem / `none`). Nesedí-li schodiště k půdě, plánuje se dům bez půdy.
- **Důsledky:** U 400 budov u náměstí: počet bytů sedí u 89 % budov s RÚIAN. Pravidla jsou odhad – ověřit na
  snímcích a s uživatelem (pavlače a panelové sekce zatím zjednodušeně).

## ADR-036: Sklepy a díry v terénu (Etapa E4)
- **Kontext:** Sklep leží pod úrovní terénu – terén (mesh i kolize HeightMapShape3D) by procházel sklepem a zavřel
  schodiště dolů.
- **Rozhodnutí:** `TerrainHoles` – registr natočených obdélníků (hlavní obdélník dispozice domu se sklepem).
  Kolize: vrcholy výškové mapy hlouběji než 1,5 m uvnitř díry dostanou NaN (Jolt = díra; ověřeno testem), takže
  díra nepřesáhne zdi. Vzhled: shader terénu zahodí pixely v dírách (32 nejbližších k hráči, parametry
  materiálu terénu). Sklep = podlaží −1 plánu (`InteriorPlan.basement`): stejné schodiště (rameno jako „podlaží −1“,
  přichází tam, kde začíná rameno z přízemí), kolem schodiště sklepní kóje s dveřmi, vnitřní líce obvodových zdí,
  podlaha; podlaha přízemí dostane otvor a zábradlí. Schodiště musí být ≥ 2 m od obvodu (jinak bez sklepa).
  Pravděpodobnost sklepa podle typologie (`basement`), jen domy do 600 m².
- **Důsledky:** U 400 budov u náměstí 60 sklepů; test `stair_test --down` 18/20 (zbylé 2 přeplánované po
  posunu vchodu). Kolize chunků s dírami se přestaví nejvýš jednou za sekundu a jen při změně děr v chunku.

## ADR-037: Mosty, tunely a nádraží – krok 'infra' nad hotovou sítí
- **Kontext:** Výšky silnic jsou z DMR 5G (terén bez staveb). Most se prokládal lineárně mezi předmostími – když
  je na mostě celá linie (estakáda I/13 v Děčíně), mostovka ležela na zemi. Tunely chyběly (koleje přes kopec),
  stanice měly jednu kolej ZABAGED, nástupiště nebyla. Mostovky jednotlivých linií se křížily a měly zábradlí
  uprostřed vozovky.
- **Rozhodnutí:** Krok `infra` po `road_surface`: (1) výška bodů na mostě = DMP 1G podél osy mostu ZABAGED
  (medián, vyhlazení, napojení na předmostí, strop podle předmostí kvůli stromům; typ mostu musí sedět k linii);
  (2) mostovky silnic jako sjednocená plocha (jako `road_surface`) se zábradlím jen po obvodu mimo napojení
  na zem, pilíře a opěry podle DMR; (3) tunely z vrstvy ZABAGED 74 – výška mezi portály, tubus v `RoadMeshBuilder`,
  díry v terénu v `TerrainHoles` (registruje `RoadStreamer` s chunkem), portály; (4) koleje a nástupiště z OSM
  (ODbL), jinak pravidla. Hotová data se opraví bez přepočtu balíkem `zz_infra_*.zip` (pozdější balík přepíše
  soubor dřívějšího).
- **Důsledky:** Data se stahují přes ČÚZK exportImage (getSamples je zakázané) a OSM API. Okraje děr v terénu
  u portálů a vegetace v nich zatím nejsou ošetřené; staniční koleje bez výhybek (jen osy z OSM).

## ADR-038: Uvolnění silnic (krok 'clearance') a schody podél fasády
- **Kontext:** Stromy z nDSM, procedurální lampy a lavičky stály i na vozovce, ploty křížily silnice, terén
  prorážel povrch silnic (příčný sklon, zakřivení), schody domů zasahovaly do chodníku.
- **Rozhodnutí:** Data se opravují v pipeline (na konci, nad hotovými vrstvami): objekty se testují proti
  pásům vozovek, chodníků, cest, kolejí a půdorysům budov (STRtree, pravidla podle typu objektu); povrch silnic
  se zvedá nad terén z dlaždic hry (nejvyšší terén ve vrcholu a 0,7 m kolem), ne terén dolů – terén je
  v balících a jeho přepočet by znamenal stovky MB. Schody řeší hra (zná polohu dveří): paprsky před dveřmi
  hledají tělesa silnic, při nedostatku místa schody podél fasády.
- **Důsledky:** Silnice v zářezu s rozdílem > 0,8 m se nezvedá (opěrná zeď je úkol Street Studia).

## ADR-039: Vegetace z CC0 modelů a drobnosti na zemi; strop podlaží malých domů
- **Kontext:** Uživatel: svět je pustý (koule a kužely místo stromů, chybí keře, kameny, květiny). Malé domy
  měly 5+ pater (RÚIAN `pocetpodlazi` i výška z nDSM, kde nad domem roste strom).
- **Rozhodnutí:** Kenney Nature Kit (CC0) – 50 modelů; `NatureLibrary` převede GLB na barvy vrcholů a listí/dřevo
  přebarví do tlumené palety (PS1). Stromy: model zblízka (do 280 m, varianta podle polohy, měřítko podle výšky
  a poloměru z nDSM), dál levné koruny (LOD přes visibility range). Drobnosti generuje pipeline (`ground_details`)
  deterministicky podle polygonů využití půdy, ne hra – stejný výsledek a kontrola kolizí se silnicemi.
  Podlaží: strop v archetypu (data), nereálná výška z DMP u malých domů se zahodí.
- **Důsledky:** +~5 MB/region (details.json). Druhové složení lesa zatím náhodné (data lesních typů chybí).

## ADR-040: Hladina vody a šířka toků z terénu
- **Kontext:** Výška vodní plochy byla terén na hraně polygonu (břeh) → voda v úrovni silnic. Toky měly pevnou
  šířku 2 m (ZABAGED šířku nemá), i řeky bez polygonu vodní plochy byly úzké. Zatrubněné toky vedly přes silnice.
- **Rozhodnutí:** Hladina = 12. percentil výšek obrysu v okolí 250 m − 0,25 m (sleduje spád, leží pod břehy).
  Šířka toku = medián šířky koryta z příčného profilu DMR (terén do 0,8 m nad dnem). Podzemní toky (`typtoku_p`)
  se vynechají.
- **Důsledky:** Koryto v DMR je hladina z lidaru interpolovaná – šířka je odhad (±50 %); pro velké řeky je
  rozhodující polygon vodní plochy.

## ADR-041: Druhy budov podle využití (průmysl, zemědělství, veřejné budovy, obchody)
- **Kontext:** Uživatel chce výrazně průmyslové budovy (cihlové továrny, sheds, haly, JZD), hasiče, policii,
  nemocnice a obchodní centra. Dosud byl jeden archetyp „industrial“ a veřejné budovy jen jako „office“.
- **Rozhodnutí:** Zpřesnění archetypu za běhu (`BuildingKinds.refine`, bez přepočtu dat): RÚIAN způsob využití
  (1, 12, 17 průmysl; 13 zemědělství; 10 obchod), plocha, podlaží, rok/doba, landmark ZABAGED a body OSM uvnitř
  půdorysu. Vzhled je v datech archetypu (palety, vrata, nápisy, pilová střecha). Nápisy jsou fiktivní.
- **Důsledky:** Vrata jsou zatím jen vzhled (TODO(phase-8): otevíratelná). Areály (ploty, rampy, sila, vozidla)
  a vnitřek hal (regály, stroje) přijdou se Street Studiem / Etapou G.

## ADR-042: Sportoviště, dětská hřiště a areály (krok `sites`)
- **Kontext:** Uživatel chce sportovní hřiště a areály. ZABAGED má areály bez druhu a sportoviště jen jako
  plochy bez sportu; OSM má druh sportu, povrch a osvětlení.
- **Rozhodnutí:** Nový krok pipeline `sites` (po `ground_details`) zapisuje do `props.json` plochy (`surfaces`),
  značení (`lines`), drátěné ploty (`wire_fences`) a objekty (`points`). Plochy a druh hřiště jsou z OSM
  (Overpass, ODbL), areály z OSM landuse a ZABAGED (druh podle převažujícího využití budov z RÚIAN). Vybavení
  uvnitř (branky, kontejnery, sila…) je pravidlové a deterministické (hash polohy), stejně jako lampy a lavičky.
  Vzhled objektů je data-driven (`site_props.json`: díly box/válec), procedurální, bez cizích assetů.
  Povrch se dělí na buňky 3 m a leží na maximu terénu v okolí 1,5 m + 0,1 m (LOD terénu jinak prosvítá).
- **Důsledky:** Patch balíky `zz_infra_*.zip` nově nesou i `sites`. Haly (hřiště pod střechou) se vynechají.
  Vrata areálů zatím nejsou (mezery v plotě u vjezdů). Parky (ZABAGED park, OSM leisure=park): mlatové
  cesty – okruh a spojky od vstupů u chodníků ke středu –, lavičky, lampy, koše, ve větších parcích záhon. OSM landuse relace se při stahování nepodařily
  (Overpass 502) – chybí několik velkých areálů, doplní se při dalším `fetch_infra`.

## ADR-043: Mosty přes hranice regionů, koryta řek, chodníky na mostech, střechy a výstup na plochou střechu
- **Kontext:** Uživatel hlásil rozbité mosty, zdi nábřeží přes silnice, napůl suchá koryta, mělké řeky, mosty bez
  chodníků, příliš špičaté střechy a valbové střechy na panelácích; chce vyjít na střechu paneláku.
- **Rozhodnutí:**
  - `patch_infra` předá kroku `infra` „duchy“ – původní linie sousedních regionů do 600 m od hranice. Výška mostu
    se tak počítá z celé linie a na hranici regionů nevzniká schod (železniční most v Benešově: 5 m).
    Železniční mostovka = spojnice předmostí ± 0,3/0,6 m (DMP nad tratí zachytí stromy a trakční vedení).
  - `clearance`: zdi z landmarků (opěrné, nábřežní) se přeruší na chodníku, cestě, trati a pod mosty.
  - `water_fix`: terén uvnitř vodních ploch se sníží pod hladinu (svah 0,3 od břehu, nejvýš 3 m; terén víc než
    2,5 m nad hladinou – ostrovy, pilíře – zůstává; silnice a tratě bez mostu zůstávají na náspu). Snížení se
    ukládá řídce do `terrain/terrain_carve.bin` (úseky řádků, mm), `tiles.json` nese `carve_file` a u dlaždic
    `carve_offset/carve_segments`; `R16TerrainProvider` i Python `Terrain` ho aplikují. Pilíře sahají na nové dno.
  - Toky široké aspoň 8 m (Ploučnice, Kamenice) se mění na vodní plochy přes celé koryto: levý a pravý okraj
    zvlášť z příčných profilů (osa ZABAGED nebývá uprostřed), bez zřetelného břehu (plochá niva) zůstává pás.
  - Mostovky silnic s chodníkem mají chodník (o obrubník výš) a obrubník, jako navazující silnice.
  - Střechy (za běhu, bez přepočtu dat): sklon z DMP omezen – sedlová 45° (historické 50°), valbová 40°, jehlan na
    téměř čtvercovém půdorysu 33°. Panelové domy (≥ 3 podlaží) a socialistické domy od 5 podlaží mají vždy plochou
    střechu (DMP čte strojovny a atiky jako valbu).
  - Plochá střecha domu s dispozicí a schodištěm (≥ 3 podlaží): schodiště pokračuje na střechu do nástavby
    (výlez/strojovna) s dveřním otvorem, atika 1 m, lepenka, strojovny dalších sekcí, antény, satelity, odvětrání.
- **Důsledky:** Patch balíky nesou i `terrain/tiles.json` a `terrain_carve.bin`. Výpočet `patch_infra` je delší.

## ADR-044: Realistické lesy, louky, pole a lesní cesty
- **Kontext:** Uživatel poslal fotky českých lesů (smrkové a bukové porosty, lesní cesty, mýtiny) a chce
  realističtější lesy, louky, pole a parky. Lidar (lokální maxima DMP) najde jen ~1 strom na 300–400 m²,
  velké části lesních ploch byly bez stromů; stromy byly „lízátka“ z Kenney modelů.
- **Rozhodnutí:**
  - `ground_details`: stromy v lesních plochách a hustých skupinách dostanou příznak „lesní“ (sloupec typu + 2);
    mapa využití dostane kanál G (varianta plochy) a B (směr delší osy); paseky (bez stromu z lidaru do 16 m):
    mladé stromky, maliní, vysoká tráva, pařezy; v lese víc kapradí a trsů, na loukách víc trávy a kvítí.
  - `VegetationStreamer` doplňuje les za běhu (uživatel zvolil husté lesy): v pixelech „les“ mapy využití po
    5 m (posun podle hashe), druh a výška podle nejbližšího změřeného stromu, malé mýtiny podle šumu. Lesní
    stromy mají vysoký kmen a korunu nahoře (smrk: 4 patra větví, buk: hrbolatá koruna), zblízka podrobné,
    od 230 m jednoduché; podzim podle polohy (uživatel: „mix“).
  - Terén: lesní hrabanka s ostrůvky mechu, pole podle varianty (zorané, osení, obilí, strniště, zelené)
    s řádky ve směru pole, louky v různých odstínech s kvítím, cesty jako hlína se štěrkem.
  - Polní a lesní cesty: dvě vyjeté koleje z hlíny těsně nad terénem (ne vystouplý štěrkový pás).
  - Parky: cesty kopírují terén (buňky 1,5 m), nevedou přes chodník, vozovku a koleje.
- **Důsledky:** Doplněné stromy nejsou geodata (stejně jako drobnosti na zemi). Výkon: tisíce stromů na chunk;
  vzdálené stromy mají jednoduchý tvar. Patch nese i `terrain/landuse_map.png` (RGB).

## ADR-045: Interiéry – povrchy místností, provozovny, dveře, nábytek a stopy útěku
- **Kontext:** Uživatel chce živější interiéry: tapety, různé podlahy, smysluplné místnosti (koupelna ne do ulice),
  dveře, rozmanitý nábytek, obchody podle skutečného druhu, hospody, bary, herny/kasina, restaurace, policie s celami,
  madla schodišť, plnější půdy, „někdo tu žil a něco se stalo“ (zvoleno: obydlené + stopy útěku).
- **Rozhodnutí:**
  - `InteriorSurfaces` + `data/definitions/buildings/interior_surfaces.json`: podlaha každé místnosti jako vlastní
    plocha, stěny obarvené podle místnosti, do které míří líc; vzor (tapety, obklad, prkna, parkety, linoleum,
    koberec, beton, dlažba) v alfě barvy vrcholů, kreslí ho shader interiéru (bez textur, PS1).
  - Provozovny z OSM (`tools/geo_pipeline/poi_points.py` → `poi_points.json`, jen typ a poloha, ODbL): dům s bodem
    dostane výlohy a přízemí podle typu (`InteriorRooms`); policie – cely a kanceláře, nemocnice – pokoje,
    úřady – kanceláře, hasičárna – garáž. Koupelna/WC v přízemí u uliční fasády se prohodí s jinou místností bytu.
  - Procedurální nábytek v katalogu (díly box/válec): výčep, herní automaty, ruleta, karetní stůl, stoly hospody
    (rozmístění v řadách), regály se zbožím, chladicí vitríny, pokladna, pult s vitrínou, stojany s oblečením,
    zrcadla, kadeřnická křesla, kartotéky, kavalec, nemocniční lůžko; stopy útěku (kufry, hromady oblečení,
    papíry, lahve, skvrny krve); křídla dveří v příčkách (pootevřená, bez kolize); madla podél ramen schodiště.
- **Důsledky:** Nápisy provozoven zůstávají fiktivní. Dveře zatím nejdou zavřít (TODO(phase-8)).

## ADR-046: Stromy ve stylu PS1 (listí na průhledných plochách)
- **Kontext:** Uživatel chce stromy jako v PS1/N64 hrách (ukázky: koruny z ploch s texturou listí, převislé
  smrkové větve, kůra). Jeho obrázky jsou jen reference (neznámá licence) – nic z nich není ve hře.
- **Rozhodnutí:** Vlastní procedurální atlas `assets/textures/foliage/foliage_atlas.png`
  (`tools/texgen/generate_foliage_textures.py`: smrková větev, borovice, buk, dub, bříza, podzimní žlutá
  a oranžová, kůra). `FoliageLibrary` staví meshe v jednotkovém prostoru: smrk z pater převislých větví,
  borovice s holým kmenem, buk/dub/bříza ze trsů zkřížených ploch; tvar „forest“ (koruna nahoře) a „open“
  (solitér). Materiál `ps1_surface_foliage` (oboustranný, alpha scissor, bez blendingu). Zblízka tyto stromy
  (les do 230 m, solitéry do 280 m), dál dosavadní jednoduché koruny. Kenney modely stromů se nepoužívají.
- **Důsledky:** Víc trojúhelníků na strom (~60–120) zblízka; vzdálené LOD beze změny.

## ADR-047: Lampy a okna podle místa a doby
- **Rozhodnutí:** Krok `sites` přeznačí body „lamp“: v okolí historických/jádrových budov (≥ 3 do 40 m) dvoulampa
  s litinovým sloupem (jako na náměstí v Benešově), u silnic I./II. třídy výložníková „kobra“ nebo LED, jinde
  betonový sloup s výložníkem / kobra / LED (deterministicky z polohy); v parcích parková lampa. Tvary jsou
  v `site_props.json`. Okna: `FacadeStyle.window_kind` podle doby (35 % domů má vyměněná plastová okna).


## ADR-048: Graf pravidel nábytku, téma a příběh bytu
- **Kontext:** interiéry působily náhodně – nábytek bez vazeb, každý pokoj jiný styl, bez „příběhu“.
- **Rozhodnutí:** inspirace přístupem z patentu US 10987587 B2 (Take-Two; uspořádaný graf objektů + lehký blok
  parametrů, který vybírá uzly a vlastnosti, zbytek doplní seed). Vlastní implementace v datech katalogu:
  pravidlo `[id, počet, šance, {group, needs, place, theme, story}]` – výlučné skupiny variant (jedna postel,
  jedna pohovka, ostatní jako záloha), závislosti (konferenční stolek jen s pohovkou, noční stolky `beside:bed`
  vedle postele). Blok parametrů jednotky = **téma** (důchodci, rodina, samotář, student) a **příběh**
  (klid, útěk, vyrabováno, boj, úkryt) – drží se pro celý byt, přidává pravidla a násobí šance; ruční bloky
  v `presets` podle ID budovy (F7).
- **Důsledky:** soukromý nekomerční projekt; jde o obecné principy, žádný kód ani data z patentu.

## ADR-049: Opotřebení nábytku, drobnosti na nábytku, obrazy mimo okna a dveře
- **Opotřebení:** každý kus má `wear` 0–1 = základ z příběhu bytu (klid 0,1 … boj 0,65) + přídavek tématu
  ± rozptyl. Při pečení se barva vrcholů ztmaví, vybledne a přimíchá špína podle šumu polohy (PS1 fleky).
  Alfa barvy zůstává (nese vzor povrchu).
- **Drobnosti:** nový způsob umístění `top` – položí se na desku nábytku z `TOP_SURFACES` (stůl, komoda,
  kuchyňská linka…) s rozestupem. ~30 procedurálních drobností (vázy, hrnky, knihy, lampičky, rádio,
  telefon, sklenice, konzervy, léky…), nástěnné dekorace (kalendář, kříž, koberec na zeď, talíře, terč)
  a varianty nábytku (obývací stěna, kredenc, komoda, truhla, železná postel, klavír, skříňka, stolička…).
- **Obrazy:** test proti dveřím místnosti (volné zóny) a oknům s rezervou 0,2 m a tolerancí 1 m od líce.

## ADR-050: Společné prostory domů, sokly, balkony panelových domů
- **Kontext:** chodby a schodiště působily jako holé krabice; panelové domy neměly balkony.
- **Rozhodnutí:**
  - Sokl (olejový nátěr do ~1,5 m, palubky, obklad) jako odsazený pás po stěnách místnosti podle typu
    (`wainscot` v `interior_surfaces.json`), jeden odstín pro celý dům, tmavší linka nahoře.
  - Nové vzory podlah a stěn ve shaderu: šachovnice dlažby 15 cm (staré činžáky), teraco, PVC „mramor“,
    palubky, olejový nátěr.
  - Vybavení jádra a chodeb: schránky a nástěnka v přízemí, elektroměry, hydrantová skříň (domy od 5 podlaží),
    hasicí přístroj, rohožky před vstupy do bytů, květiny a stolek na podestách; schodiště a podesty zůstávají
    volné. V předsíních bytů vestavěné skříně (umakart).
  - Balkony: u panelových / socialistických bytových domů od 3 podlaží na dlouhé fasádě naproti vchodu
    ve svislých sloupcích po 2–3 osách, balkonové dveře, deska a plné zábradlí přes šířku osy.
- **Zatím ne:** dvouramenné schodiště s mezipodestou u fasády a výtah (velký zásah do plánovače a stavby schodů).

## ADR-051: Výkon (occlusion culling, buffery MultiMesh), světla v interiéru s vypínači
- **Occlusion culling:** zapnuto v projektu (`rendering/occlusion_culling/use_occlusion_culling`). Každá budova
  nad 30 m² má `OccluderInstance3D` (obvodové stěny zúžené o 0,35 m + strop). Schová domy, stromy a interiéry za
  domem. Budovám blíž než 6 m od hráče se okluder vypne (zevnitř by přes okna nebylo vidět ven). Nábytek má
  `ignore_occlusion_culling` (leží uvnitř okluderu vlastního domu a jinak by zmizel z pohledu okny).
- **Záseky při načítání:** stromy, tráva a pražce plní MultiMesh jedním bufferem zabaleným ve vlákně
  (`MultiMeshBuffer`) místo tisíců volání `set_instance_transform`. Mesh silnic se staví ve vlákně. Kolize budov
  jen jedna za snímek. Vzdálené stromy, rámy oken a římsy nevrhají stín.
- **Světla:** svítidla v katalogu nábytku mají `light` ({kind ceiling | lamp, y, range, energy, color}).
  Stropní světlo, lustr, plafon, zářivka; stolní, stojací a nástěnná lampa. U dveří místnosti se stropním
  světlem je vypínač (F přepne všechna stropní světla místnosti), lampy se přepínají samy. OmniLight3D bez stínů,
  s útlumem do 38 m; vytvářejí se jen budovám do 30 m od hráče, po 24 za snímek. Výchozí stav podle příběhu bytu
  (`lights_on`). `InteriorLight.set_power(tree, false)` zhasne vše (výpadky proudu v survival vrstvě).
- Slunce a okolní světlo podle herního času řeší `GameDaylight` survival vrstvy (stíny slunce jsou zapnuté).

## ADR-052: Problikávání ploch (z-fighting) s PS1 přichycením vrcholů
- **Příčina:** přichycení vrcholů k mřížce obrazovky (`ps1_vertex_snap`) posune vrcholy o několik px, ale hloubku
  nechá; dvě skoro shodné plochy s jinou triangulací (podlaha místnosti nad deskou, sokl nad stěnou, silnice
  nad terénem) se „lámou“ různě a při šikmém pohledu se střídají.
- **Řešení:** žádné dvě vrstvy nad sebou. Desky pater jsou dělené po hranách místností a podlaha místnosti je
  jen přebarvení buněk desky; sokl rozřeže trojúhelníky stěny (spodek, linka, horní část). Terén, silnice,
  cesty a plochy hřišť jsou bez přichycení vrcholů (`vertex_snap` v ps1_surface) – leží těsně nad sebou.
- Okludery budov se vypínají podle polohy kamery (volná kamera uvnitř domu jinak neviděla nic).

## ADR-053: Chybějící příčky a interiéry všech budov
- **Chybějící stěna:** místnost bez dveří (krátký společný úsek) se slučovala se sousední místností bez příčky –
  koupelna nebo WC pak byly otevřené do pokoje. Nově dostane užší dveře (0,6 m, přednost má předsíň); sloučení
  zůstává jen tam, kde se nevejdou ani ty, a sloučená místnost převezme typ sousední (výklenek).
- **Budovy bez interiéru:** domy, kde dispozice nevyšla (členité půdorysy, velké plochy), haly, garáže, kůlny,
  zemědělské a průmyslové budovy měly jen holé místnosti. `InteriorGenerator.generate` teď vrací jednoduchý
  `InteriorPlan`: místnosti = listy dělení BSP s typy podle archetypu (obývák, kuchyň, koupelna od nejmenší…),
  u hal jedna místnost (garáž, kůlna, dílna, sklad, stodola, samoobsluha), dveře v průchodech příček. Projde
  stejnou cestou jako ostatní (povrchy, nábytek, světla, dveře). Nové kusy: ponk, nářadí na zdi, pneumatiky,
  palety, regály, stroje, sudy, lahve, balíky sena, dříví, kolečko, kolo, sekačka, pytle.
- Výsledek: plán má 100 % budov okresu (dřív 70 %), bez interiéru zůstávají jen sakrální stavby a drobné objekty.

## ADR-054: Dvouramenné schodiště s mezipodestou, terén v domech na svahu
- **Schodiště:** v domech bez půdy (paneláky, činžáky s plochou střechou, většina vícepodlažních) má každé
  podlaží dvě ramena po půl výšky a mezipodestu přes oba pruhy na vzdáleném konci; příchod i odchod je na každém
  podlaží na stejném konci (jako ve skutečnosti). Schodiště je o třetinu kratší, zbylé místo dostanou byty.
  Ramena mají šikmý podhled (hlavová výška pod ramenem vyššího podlaží), v přízemí bez sklepu je prostor pod
  podestou plný. Zábradlí kolem otvoru, madla na straně zrcadla. Domy s půdou zatím jednoramenné (kontrola hlavové
  výšky pod střechou). `InteriorPlan.switchback`, stair_test chodí obě ramena (20/20, sklep 5/5).
- **Terén v domě:** u domů zapuštěných do svahu (garáže, kůlny) trčel terén podlahou. Budova zblízka změří
  paprsky terén uvnitř půdorysu; je-li nad podlahou, vyřízne ho dírou ([TerrainHoles]) v hlavním obdélníku.

## ADR-055: Street Studio – StreetSpec, vrstvy a rozšíření PropStreameru
- **Kontext:** STREETS_PROMPT Etapa A. Ulice mají jen pravidlové lampy, auta, lavičky, koše a ploty; chybí značky,
  zastávky, cedule, čísla domů, drobný mobiliář a postapokalyptická vrstva.
- **Rozhodnutí:** kanonický `StreetSpec` po chuncích (body, linie, plochy) s vrstvami L0 data (OSM, RÚIAN, ZABAGED,
  Mapillary), L1 snímky, L2 pravidla (data v `data/definitions/streets/rules/`), L3 ruční (editor + dosavadní
  `data/overrides`, kompatibilní) a APO počítanou za běhu z (chunk, den, seed, zóna). Stabilní ID ze zdroje nebo
  z pravidla. Hra: `StreetStreamer` jako rozšíření `PropStreamer` (MultiMesh z vlákna, atlas značek přes
  `INSTANCE_CUSTOM`). Skvrny a praskliny do vertex barev / vzorů povrchu, ne decaly nad silnicí (ADR-052).
  Čísla domů a uliční cedule z RÚIAN adresních míst (už stažená). Podrobně `docs/STREET_STUDIO.md`.
- **Otevřené:** Mapillary klíč, zdroj OSM (Overpass přetížený → výřez Geofabrik), potvrzení APO zón, Blender.

## ADR-056: Street Studio Etapa C – L0 body z OSM
- **Kontext:** uživatel stáhl výřez Geofabrik (`fetch_osm`, ~36 tis. bodů v kraji). Etapa B (StreetSpec a migrace)
  se odkládá: L0 jde rovnou do existujícího formátu props.json, takže je vidět hned a migrace ho později převezme.
- **Rozhodnutí:** `tools/street_studio/build_streets.py` převede body na místní souřadnice, přiřadí je regionům
  (jádro regionu), roztřídí podle tagů (značky podle českého kódu, zastávka = označník + přístřešek + koš,
  lavičky, koše, kontejnery na tříděný odpad, schránky, výdejní boxy, automaty, stojany na kola, sloupy vedení
  dřevěné/betonové, stožáry VVN, rozcestníky, informační tabule, závory, patníky, hodiny…). Body na ose silnice
  posune na okraj (šířka a chodník z roads.json), natočí podél nebo čelem k silnici, výška = max(terén, silnice).
  Výstup `<region>/props/streets.json`, balík `data/packs/zz_streets_01.zip` (~100 kB, 5,2 tis. bodů v okrese).
  Druhy jsou v `site_props.json` (35 nových, krabice a válce, PS1).
- **Hra:** `PropStreamer` načítá streets.json druhým `RegionChunkLoader`em a ve vlákně ho přimíchá do chunku;
  pravidlové lampy (12 m), lavičky a koše (4 m) v okolí skutečného bodu stejné skupiny vynechá. Chunk se staví až
  po načtení obou souborů regionu (jinak by zůstal bez části bodů) a chunky se staví od hráče ven.
- **Licence:** © přispěvatelé OpenStreetMap, ODbL (CREDITS). Nástroj potřebuje numpy a shapely (venv pipeline);
  balík se vyrábí v cloudu, uživatel ho jen synchronizuje.
- **Zatím ne:** dráty mezi sloupy, atlas textur značek (značka je barevná deska podle skupiny), uliční cedule
  a čísla domů z RÚIAN, pravidla L2, APO. `# TODO(phase-streets)`.

## ADR-057: Čísla domů a uliční cedule z RÚIAN
- **Data:** číslo popisné má každá budova z pipeline; čísla orientační, názvy ulic (z textu adresy) a typ čísla
  (č. ev. bez štítku) z `ruian_extra/<region>.json` (všech 25 regionů, `ruian_extra.py --fetch` na PC). Okres:
  12,4 tis. č. p., 4,2 tis. č. o., 1 227 uličních cedulí, 496 ulic.
- **Umístění (`tools/street_studio/addresses.py`):** fasáda = hrana obrysu s normálou nejblíž `entrance_dir`.
  Štítek č. p. (červený) a č. o. (modrý) u rohu fasády 2 m nad podlahou (dveře bývají uprostřed, okna dál
  od rohu), uliční cedule (modrá, 3 délky podle názvu) na nároží krajních domů ulice podle hlavní osy jejích
  adresních bodů, na opačném rohu než štítek, 11 cm před zdí (před římsami). Výška pod okapem i pod nejnižší
  možnou výškou zdí ve hře (podlaží × 2,8 m).
- **Text:** bod má 6. prvek = text, druh v `site_props.json` klíč `label`. `PropStreamer` vytváří `Label3D`
  (16 px, nearest = PS1) jen do 30 m od hráče, nejvýš 24 za 0,25 s, ruší za 36 m. Velikost písma se zmenší, když
  se text nevejde na ceduli. Žádný atlas ani vlastní font (výchozí font Godotu).
- **Zatím ne:** cedule na sloupcích u křižovatek bez domů, přesné místo u dveří (pipeline nezná polohu dveří).

## ADR-058: Piktogramy dopravních značek, značky obcí a rychlosti, dráty vedení
- **Značky:** procedurální atlas 8 × 2 buněk po 64 px (`tools/texgen/generate_sign_textures.py`, vlastní kresba tvarů
  podle vyhlášky, pixelové písmo 5 × 7) – STOP, dej přednost, výstraha, hlavní, přechod, zákaz, příkaz, parkoviště,
  tabule obce + šedé ruby. Díl `quad` v `site_props.json` (`cell` = buňka) = plocha se shaderem
  `ps1_surface_cutout` (jednostranný alpha scissor, nový `PS1Materials.Kind.CUTOUT`), rub = druhá plocha otočená
  o 180°. Jeden materiál pro všechny značky.
- **Text na značkách** přes `label` (ADR-057): rychlost z `B20a[50]` / `maxspeed`, název obce z `name`
  u `city_limit`, jinak nejbližší obec z adres RÚIAN (≤ 1,5 km). Opraveno: `city_limit` padal do příkazových značek.
- **Dráty:** `fetch_osm.py` nově ukládá vedení (`power=line/minor_line`, pořadí uzlů). `build_streets.py` natočí
  sloupy konzolou napříč vedením a mezi sousedními sloupy vedení vytvoří rozpětí ze stejných úchytů (`wires`
  v `site_props.json`) s průvěsem 1,8 % (min. 0,25 m); v chunku `power_wires`. Hra: dva tenké pásy na kříž po 6 m
  úsecích paraboly, bez kolize, v síti drátěných plotů (žádné draw cally navíc). Rozpětí přes hranici regionu
  se zatím vynechá. Dokud uživatel znovu nespustí `fetch_osm`, dráty nejsou.

## ADR-060: Tma v interiérech, vypínače, podkroví podle okapu, jednoduché interiéry bez chyb
- **Světlo:** `ps1_surface_indoor` je stínovaný bez okolního světla (`ambient_light_disabled`), směrová světla
  (slunce) v `light()` přeskočí – zdmi neprojde nic. Denní světlo uvnitř = globální `indoor_ambient`
  (`InteriorAmbient`, dítě `BuildingStreamer`): podle energie a viditelnosti slunce (řídí GameDaylight) 1,0 ve dne,
  0,035 v noci (uživatel: „skoro úplná tma“). Svítí lampy, lustry, baterka. Ladění `-- --indoor-ambient 0.05`.
- **Vypínače:** každá místnost dostane stropní světlo (výchozí podle typu: plafond v koupelně a chodbě, zářivka
  v dílně, garáži, obchodě), vypínač u dveří, a když dveře nejsou (průchod), na příčce k sousední místnosti.
- **Podkroví:** RÚIAN počítá podkroví jako podlaží; když by podlaží pod okapem měla < 2,5 m, plných podlaží je
  jen tolik, kolik se pod okap vejde, zbytek je půda (šikmá střecha už neprochází horními pokoji).
- **Jednoduchý interiér** (členité domy): příčky se posunou mimo okna (±0,35 m), schodiště ve vlastní nice
  (zeď podél ramen, čela za podestami, průchod z podest), strop nad posledním podlažím, příčky zasahují do
  obvodové zdi. Plánované interiéry: konce příček přesahují o půl tloušťky a u obvodové zdi 0,2 m do ní
  (škvíry u šikmých zdí a T-styků).
- **Nástroj:** `tests/tools/plan_plot.tscn` – řez podlaží do PNG, červeně úzké mezery ve zdech.
- **Zbývá:** příliš velká schodišťová hala (core) u domů se středovým schodištěm, 306 příček u okna
  v plánovaných interiérech (dřív 353).

## ADR-062: Zrušení omezení assetů na procedurální a CC0
- **Kontext:** Uživatel (2026-11-05) dodal sbírku `ZomboidLikeAssety` (soupis `docs/ASSETY_PRO_CLAUDE.md`) s modely
  pod CC BY 4.0 i neověřenou licencí. Projekt nebude vydávat ani nijak šířit.
- **Rozhodnutí:** Ruší se pravidlo „jen procedurální nebo CC0 assety“ (AGENTS.md bod 5, MASTER_PROMPT). Lze použít
  jakékoli assety dodané uživatelem. Do `docs/CREDITS.md` se dál zapisuje původ a autor.
- **Důsledky:** Před případným zveřejněním by bylo nutné licence znovu projít. Dřívější ADR zmiňující CC0
  (034, 039, S008) platí jako historie, omezení z nich už neplyne.

## ADR-064: Textury nahrazených modelů (pole textur) a ruční výběr náhrad
- **Kontext:** Uživatel (2026-11-05): nahrazené modely ve hře nemají textury. Příčiny: (1) GLB balíků
  `psx-*-free` odkazují na `../textures/atlas.png`, `apply` kopíroval jen GLB; (2) ADR-063 převáděl textury
  nábytku a vegetace na barvu trojúhelníku. Uživatel zvolil skutečné textury (PS1, nearest).
- **Rozhodnutí:** `asset_swap.py` zapisuje každé GLB/glTF jako samostatné GLB s vloženými obrázky a buffery
  (`pack_gltf`); u FBX najde albedo (`find_albedo`) a zapíše `texture` jako zálohu. `FurnitureLibrary` drží
  UV a vrstvu textury pro každý vrchol; textury jdou do dvou `Texture2DArray` (256 px pro jednotlivé modely,
  1024 px pro atlasy psx balíků, stejný obsah = jedna vrstva), vrstva je v `UV2.x` (≥ 1000 = atlasy), barva
  vrcholu nese zapečené stínování psx balíků. Nábytek domu zůstává jeden mesh a jeden draw call
  (`ps1_surface_indoor_layers.gdshader`, `FurnitureLibrary.material()`). `NatureLibrary` dává náhradám povrch
  na texturu s listovým PS1 materiálem. `fit`: `auto` (skutečná velikost, když se od původního kusu liší
  ≤ 1,6× v každé ose) | `volume` | `height` | `none`. Ruční výběr ~80 náhrad nábytku (`CURATED`, ověřeno
  srovnávacími rendery `tests/tools/furniture_compare.tscn` a přehledy `asset_sheet.tscn`), neosvědčené
  náhrady vypíná `CURATED_OFF`; `manual: true` v mapě chrání ruční úpravy.
- **Alternativy:** atlas skládaný za běhu (složitější, UV mimo 0–1 by se rozbily); materiál na model
  (stovky draw callů na dům); zmenšit atlasy na 256 px (dlaždice psx by se rozmazaly).
- **Důsledky:** ~40 vrstev ≈ 25 MB VRAM. Balík `props/` je asi o třetinu větší a nábytek otočený přední
  stranou do +X → `volume` a `yaw −90`. Kusy bez náhrady (procedurální díly) mají bílou vrstvu 0.

## ADR-065: Textury procedurálního nábytku a rozdělené sběrné modely
- **Kontext:** Po ADR-064 uživatel (2026-11-05): v interiérech je stále mnoho procedurálních kusů a starých
  modelů, které k novým texturovaným nehodí. Dodal další sbírky (SBS Horror Texture Pack, Objects_Interior
  (Village), Pizzeria, 6twelve, Trailer_Park, Industrial_exterior, PSX_Tools).
- **Rozhodnutí:** Katalog nábytku má blok `materials` (název → detailová šedá textura 128 px, velikost v m).
  Procedurální díly dostanou materiál z pole `mat`, jinak odhadem (`_guess_material`: hnědá = dřevo,
  šedá = kov, světlá = nátěr, skupina `fabric` = látka; drobné díly bez textury) a rovinné UV v metrech;
  textura jde do stejného pole textur jako modely (ADR-064). Sběrné modely s mnoha předměty v jednom souboru
  rozdělí `tests/tools/split_model.gd` (dotýkající se díly = jeden objekt, vycentrováno, export GLB)
  do `ZomboidLikeAssety/_split/<balík>/`; `asset_swap` je pak bere jako běžné zdroje. Nový `fit: footprint`
  (vejde se do půdorysu původního kusu) pro nábytek, jehož původní výška je jiná (postele, skříně).
- **Důsledky:** Ruční výběr náhrad rozšířen o venkovský nábytek (sedačky, kredence, komody, postele, židle,
  stůl s ubrusem, rádia, lampy). Pizzeria/6twelve/Trailer_Park/Industrial/PSX_Tools zatím jen zaznamenány –
  použijí se v etapách obchodů, ulic a průmyslu.


## ADR-066: Průchodnost interiérů, úklid příček a schodiště z modelů
- **Kontext:** Etapa 2 (uživatel 2026-11-05): neprůchozí chodby, nábytek v cestě, malé místnosti nepřístupné,
  rohožky prolínající se s podlahou, zdvojené a „rozbité“ zdi (pahýly, kříže), použít modely schodů
  ze ZomboidLikeAssety a doplnit k nim zábradlí.
- **Rozhodnutí:**
  - `tests/tools/plan_audit.tscn` měří interiéry: řez geometrií 0,5 m nad podlahou (obrys stěn), nábytek
    s kolizí, eroze o poloměr hráče, záplava od vchodů a schodiště → nedosažitelné místnosti, dveře
    a kontejnery, díry v podlaze, ploché kusy (PNG mapy `--png`, ladění `--door-debug`, `--wall-debug`).
  - `WalkCheck` (mřížka 10 cm, vzdálenostní transformace, poloměr hráče 0,32 m) při rozmisťování nábytku:
    kus s kolizí se nepostaví, pokud by odřízl dveře, otevřený spoj se sousední místností stejné skupiny,
    vchod, podestu schodiště nebo přístup ke kontejneru (zkusí se 3 polohy). Volně položené kusy s kolizí
    se natáčejí jen ±12° (jejich obdélník je o 12 cm větší). U schodiště zůstává volný i boční pruh 0,9 m.
  - Ploché kusy (≤ 4 cm) leží 12 mm nad podlahou.
  - Plánovač: úklid příček – kusy, které nedělí dvě různé skupiny místností, pryč; souběžné překrývající se
    úseky na jedné přímce sloučené (otvory obou). Nejužší dveře 0,7 m. Příčky zasahují do obvodové zdi
    nejvýš do poloviny její tloušťky (u tenkých zdí nevyčnívaly z fasády).
  - Jednoduchý plán (záloha pro členité a velké domy): příčky BSP končí na hranách místností (dřív přesah
    0,5 m = kříže a pahýly), vnitřní konce jen o půl tloušťky; dveře se vyhnou stykům s jinými příčkami;
    pruh 1,2 m podél schodiště bez příček (výstup z podest).
  - Schodiště z dílů `ZomboidLikeAssety/geometry` (`assets/models/building_kit/`): v rodinných domech dřevěné
    ramena (`stairsWood3`) se zábradlím `stairsGuardWood`, jinde kamenná (`stairsStone`) s kovovým
    (`stairsGuardMetal`); zábradlí kolem otvorů z dílů `stairsRail*` (po ~2 m) se sloupky `stairsRailCorner*`.
    Díly jsou položky katalogu nábytku (`place: fixture`, `solid: false`, `origin: model` = počátek modelu
    zachován) v `InteriorPlan.fixtures`, pečou se s nábytkem. Rameno se škáluje do ramene plánu,
    zábradlí ramene se jen zkosí (madlo zůstává ve výšce). Kolize: dál rampa ramene a neviditelné stěny
    zábradlí; pod dřevěnými rameny v přízemí bez sklepu zůstává plná hmota. Bez modelů procedurální stupně.
- **Důsledky:** Audit 40 budov u počátku: nedosažitelné místnosti 300 → 84 z 728, nepřístupné kontejnery
  958 → 64 z 1661, dveře 291 → 43. Zbytek jsou hlavně záložní plány velkých/členitých budov (kancelář
  s desítkami skladů, horní patra L-domů) – vyřeší přestavba dispozic šablonami (další krok Etapy 2).


## ADR-068: Schodiště podle skutečných budov (část 1 – rodinné domy), velikosti místností
- **Kontext:** Uživatel (2026-11-05) schválil pravidla umístění schodišť podle typu budovy: rodinný dům =
  schodiště ve vstupní chodbě/hale u vchodu podél vnitřní zdi (pod ním komora/WC); panelák = dvouramenné
  schodiště v každém vchodu (sekci) na straně vchodu, okna na mezipodestách, 2–4 byty na podestě, od ~5 podlaží
  šachta s nefunkčním výtahem; činžák = schodiště u dvorní fasády, chodba od vchodu z ulice; úřady a školy =
  hlavní schodiště u vstupu, u dlouhých budov i na koncích chodby. Okna a dveře z modelů podle stáří domu.
  Audit ukázal, že pás jádra se schodištěm podél domu (varianta B, hlavně domy s půdou) byl celý chodbou –
  v rodinných domech až 50–60 m² „haly“.
- **Rozhodnutí (část 1):** V pásu jádra zůstává chodbou jen pruh 1,5 m podél schodiště (a podesty);
  vchod, který ústí do zbytku pásu, dostane průchod k chodbě (pás mimo okna). Zbytek pásu jsou další místnosti
  (v RD přízemí pokoj/spíž, patra ložnice/sklad). Koupelna, WC a spíž mají strop plochy (7,5 / 2,4 / 4,5 m²);
  větší úsek se rozdělí po šířce – mokrá část na stranu bez okna, zbytek pokoj nebo sklad. V jednoduchém plánu
  se velké „WC/spíž“ mění na sklad. Byt má aspoň 38 m² (podlaží se nedělí na víc bytů, než se vejde).
- **Důsledky:** Medián koupelny 7,5 m², chodby jádra RD ~25 m² včetně schodiště. Shoda počtu bytů s RÚIAN
  71 → 65 % (malé domy už nedostanou tři „byty“ po 25 m²). Další části: sekce paneláků s vlastním schodištěm
  u každého vchodu (víc vchodů na dlouhé domy), výtahové šachty, činžáky se schodištěm u dvora.


## ADR-069: Textury povrchů bytů a průhledná okna
- **Kontext:** Uživatel (2026-11-05): nahradit staré (procedurální) povrchy v bytech texturami z dodaných balíků;
  nezakrytá okna mají být průhledná (nebylo přes ně vidět).
- **Rozhodnutí:** Vzory povrchů z `interior_surfaces.json` (malba, tapety, obklad, prkna, parkety, linoleum,
  koberec, beton, dlažba, teraco, PVC, palubky, olejový nátěr) mají v bloku `textures` texturu a velikost dlaždice.
  Textury jsou šedé verze `ZomboidLikeAssety/geometry` (wallPlaster, wallWallpaper 1–2, wallTiles, floorWood 1–2,
  floorTiles, floorCarpet 1–2, floorStone, floorMarble, wallWood) a SBS Floor 04 (teraco) – barvu dál dává
  položka (tón tapety, barva podlahy), takže pestrost zůstává. Textury jdou do sdíleného pole textur nábytku
  (ADR-064); vrchol podlahy/stěny nese vrstvu v UV2.x a UV v dlaždicích, interiér používá stejný materiál
  jako nábytek. Bez textury (chybí soubor) kreslí vzor dál shader. Sklo: shader průhledných povrchů násobí
  průhlednost i alfou barvy vrcholu (dřív jen materiálu → sklo bylo neprůhledné), sklo je světlejší (alfa 0,22).
  Fasády: omítka = šedá `wallPlaster2` (brizolit, 2,5 m), sokl = SBS Stone 07, římsy = `wallPlaster`; panely
  dál procedurální textura panelu. Drobnosti: příčky se slučují opakovaně (kus mezi dvěma úseky je spojí),
  líc příčky se dělí ve stycích s jinými příčkami (každý kus má povrch své místnosti), čelo příčky v T-styku
  končí 1,5 cm před lícem protější zdi (žádné prolínání). Zábradlí ramene je polovina modelu
  (`keep_x`) jen na straně bez zdi; zábradlí kolem otvoru podél zdi se nestaví. Kusy `wall`/`picture`/`corner`
  musí mít za zadní stranou zeď (obvodovou nebo příčku mimo dveře) po celé šířce.
- **Důsledky:** Interiér = jeden materiál s polem textur (beze změny počtu draw callů). Okna se sklem jsou
  průhledná, závěsy/karton/prkna zůstávají neprůhledné. Nábytku je o ~10 % méně (kusy u otevřených hran
  místností se už nestaví).


## ADR-070: Kuchyňské linky a jemnější rozpad fasád
- **Kontext:** Uživatel (2026-11-05): skoro každá kuchyň má mít vybavení (linka, lednice, mikrovlnka, sem tam
  rychlovarná konvice, trouba…); porost a díry v omítce byly rozmazané (hladký šum), okraje děr měly být hrubší.
- **Rozhodnutí:** Kuchyně dostane před ostatními pravidly souvislou linku u nejdelšího volného úseku zdi (mimo
  dveře): nejdřív lednice, dřez a sporák (podle doby sporák nebo elektrický s troubou), pak skříňky, dokud
  se vejdou; moduly se škálují na standardní šířky (0,6 m, dřez 0,8 m). Co se nevejde, jde k jiné zdi (linka do L),
  případně nahradí skříňku. Nad skříňkami horní skříňky (ne přes okno), na pracovní desce mikrovlnka (85 %),
  rychlovarná konvice (60 %), topinkovač (25 %); bez volné desky konvice na sporák. Kusy hlídá [WalkCheck].
  Pravidla místnosti tytéž kusy už nepřidávají. Nové procedurální kusy `microwave`, `toaster`.
  Rozpad fasády (opadaná omítka, praskliny, šmouhy) i břečťan se počítají v „texelech“ 64 na metr (ostré, ale
  ne hrubé okraje); díra v omítce má roztřepený okraj (šum + náhoda po texelech) a tmavší lem; břečťan je
  z jednotlivých listů (32 na metr) s odstíny zelené, stínem mezi listy a šlahouny.
- **Důsledky:** Audit 25 budov: vybavených kuchyní 3 → 17 z 19, mikrovlnka v 15.


## ADR-071: Jemnější PS1 obraz, textury bez roztékání zblízka, dveře z modelů
- **Kontext:** Uživatel (2026-11-05): hra je moc rozpixelovaná; textury se zblízka nepříjemně „roztékají“;
  dveře mají být z dodaných modelů.
- **Rozhodnutí:** Výchozí virtuální výška PS1 obrazu 270 → 480 px (uložené nastavení s původní výchozí 270 se
  při načtení převede; globální `ps1_vertex_snap` v project.godot také 480). Přichycení vrcholů (třesení PS1)
  se zblízka vypíná: plně od ~8 m, pod 2 m vůbec – velké trojúhelníky zdí a podlah u kamery se už netrhají.
  Afinní mapování (`ps1_affine`) jen od 6 m dál. Křídla dveří (vchodové i vnitřní) jsou z modelů
  `doorWood`, `doorWood2`, `doorWood3` (natažená na rozměr křídla scény dveří, textura nearest): vchod
  kazetové / s proskleným obloukem, staré domy kazetové, novější bílé. Kolize a chování dveří beze změny.
- **Důsledky:** Ostřejší obraz (vnitřní 3D rozlišení až 2× virtuální výšky = plné u 1080p), o něco vyšší cena
  vykreslení. Zárubně z modelů zatím ne (otvory jsou bez rámu).


## ADR-072: Sekce dlouhých bytových domů a výtahové šachty
- **Kontext:** Uživatel (2026-11-05): v panelácích a dlouhých bytových domech má mít každý vchod vlastní
  schodiště s byty kolem něj; od ~5 podlaží šachta s nefunkčním výtahem.
- **Rozhodnutí:** `BuildingGenerator.section_count` určí počet sekcí (bytový dům/panelák, ≥ 3 podlaží, délka
  ≥ 30 m, sekce ~20 m). Vchody se rozmístí po dlouhé straně směrem k ulici (`_plan_section_doors`, fasáda
  dostane dveře v daných modulech). `InteriorSections` rozřízne půdorys napříč uprostřed mezi vchody, každou
  sekci naplánuje `InteriorPlanner` ve společném rámci budovy (byty rozdělené podle plochy, bez půdy a sklepa),
  postaví a sloučí do jednoho plánu (`prebuilt`, další schodiště v `extra_stairs`); mezi sekcemi je plná zeď.
  Když se kterákoli sekce nepovede, plánuje se dům jako celek. Od 5 podlaží `_place_elevator` dá do jádra
  šachtu 1,7 m s plnou stěnou a dveřmi výtahu (fixture `elevator_door`), před ní volný prostor 1,2 m.
- **Důsledky:** Panelák RUIAN-198072 má 2 sekce se schodištěm u každého vchodu, bez děr a nedosažitelných
  místností. Rozvržení bytů uvnitř sekcí je zatím hrubé (velké obytné pokoje) – vyřeší šablony bytů.


## ADR-073: Opotřebení vnitřních stěn, podlah a stropů
- **Kontext:** Uživatel (2026-11-05): stěny na chodbách mají staré textury; přidat viditelné opotřebení
  i na vnitřní stěny a podlahy.
- **Rozhodnutí:** Plochy budovy v interiéru mají v UV2.y příznak 1 (i bez textury), nábytek 0. Shader
  `ps1_surface` (PS1_INDOOR + PS1_LAYERS) na ně podle světové polohy a normály kreslí opotřebení kvantované po
  texelech: podlaha zašlapaná špína a tmavé skvrny, strop mapy od vody, stěna šmouhy, oprýskaná malba
  s tmavým lemem a skvrny. Síla `interior_wear` (0,8, „pár týdnů“ rozpadu). Textury omítky a olejové
  malby (chodby, schodiště) jsou nově z balíku s vyšším kontrastem.
- **Důsledky:** Bez dalších draw callů a textur; deterministické (stejné místo = stejné skvrny).


## ADR-074: Chodbová dispozice velkých budov v jednoduchém plánu
- **Kontext:** Uživatel (2026-11-05): velký komplex bez chodeb a hal, jen místnosti s průchody jedna do druhé –
  takhle by budova nikdy nevypadala. Navíc u členitých půdorysů ležely listy BSP mimo budovu (kuchyňská linka
  venku) a části podlaží byly nedosažitelné.
- **Rozhodnutí:** `InteriorGenerator` u podlaží od 220 m² (bez otevřené haly) dělí obdélník rámce na chodby
  2 m podél delší osy s pásy místností po obou stranách (perioda ~13 m, pás ≥ 3,2 m); při víc chodbách
  spojovací chodby napříč (~po 30 m, mimo schodiště); u schodiště a vchodů hala přes celou hloubku pásu.
  Řezy a chodby se posouvají mimo okna. Místnosti 2,6–5,2 m široké mají dveře do chodby, mezi sebou plné zdi
  (15 % spojovací dveře). Vnitřní pásy bez obvodové zdi jsou WC/koupelny a sklady. Chodby a haly jsou jedna
  skupina (otevřený prostor). Pro všechny jednoduché plány: listy se oříznou obrysem (každý kus = místnost,
  < 1,5 m² se zahodí), příčky těsně podél obvodové zdi se nestaví, kontrola souvislosti doplní dveře mezi
  oddělenými skupinami místností, příčky se zapisují do `lv.walls` (nábytek ke zdi) a místnosti znají počet oken.
- **Důsledky:** Audit 40 budov: nedosažitelných místností 78 → 5, prázdných velkých místností 127 → 33.
  Obytných místností bez okna 21,6 % → 6,3 % (jednoduché plány dřív nehlásily okna).



## ADR-076: Vzhled podle dostupného civilního modelu

- Současný zapojený asset poskytuje jeden střih, vlasy a proporce; místo nefunkčních voleb editor nabízí podporované palety kůže, košile a kalhot a skutečný otáčitelný náhled.
- Vzhled se přenáší v CharacterBuild jako volitelné rozšíření v1, takže profily a starší savy zůstávají kompatibilní. Žádný nový autoload ani samostatný save formát.
- Náhled používá oddělený World3D a zastaví rendering i animaci po skrytí. FP ruce mají perspektivní UV; nelze na ně použít afinní deformaci, která dříve rozbíjela rukávy u kamery.


## ADR-077: Schodiště u dvora v činžácích a kontrola průchodnosti jednoduchých plánů
- **Kontext:** Plán Etapy 2 (uživatel schválil): v činžácích je schodiště u dvorní fasády. Audit 120 budov
  ukázal 288 nedosažitelných místností, hlavně ve velkých členitých úřadech (patra bez schodiště, oddělené části).
- **Rozhodnutí:** Typologie má klíč `stair` (`auto` / `rear`); `cinzak`, `mestansky_dum` a `pavlac` mají `rear`:
  `InteriorPlanner` zkusí nejdřív ramena podél zadní fasády (varianta B bez prohození), průchod od vchodu ke
  schodišti; jinak běžné varianty. Společná chodba bytů se dá na tu stranu, kde navazuje na průchozí jádro.
  `InteriorGenerator` hledá schodiště i uvnitř půdorysu (s přirážkou), když u hrany obdélníku není místo.
  Po umístění dveří se každé podlaží zkontroluje na mřížce 0,2 m (příčky a stěny klece s okolím 0,2 m, odstup
  0,25 m od obvodové zdi) zaplavením od schodiště a vchodů; příčka mezi dosaženou a nedosaženou částí dostane
  dveře, dokud jsou nedosažené místnosti. Mřížka obrysu se počítá jednou na budovu (do 250 000 buněk).
- **Důsledky:** Audit 120 budov: nedosažitelných místností 288 → 35, kontejnerů 606 → 134, nepřístupných dveří
  253 → 52. Generování beze změny času (124 budov za ~48 s). Schodiště u dvora jen kde se vejde (u nepravidelné
  zadní fasády zůstává uprostřed).


## ADR-078: Okna z modelů podle stáří domu
- **Kontext:** Uživatel schválil (2026-11-05) okna a dveře z dodaných modelů podle stáří domu; dveře hotové
  v ADR-071. Modely oken (ZomboidLikeAssety/geometry) mají neprůhledné „mléčné“ sklo, uživatel chce průhledná okna.
- **Rozhodnutí:** `tools/assets/window_extract.py` z GLB vyřízne trojúhelníky skla (UV v oblasti emisní mapy),
  rám normalizuje na 1 × 1 a uloží do `data/definitions/buildings/window_models.json`; textury tří modelů spojí
  do atlasu `window_atlas.png`. `WindowModels` data načte na hlavním vlákně (BuildingStreamer) a generátor (vlákno)
  natáhne rám na otvor okna do nového stavitele `BuildingGeometry.WINDOW` (skupina detailů, jeden materiál
  s atlasem). Výběr podle `FacadeStyle.window_kind`: kastlová (historické) → obloukové `windowWood3`, kříž
  a venkovská → hnědé `WindowWood2`, socialistická trojdílná a plastová → bílé `WindowWood`. Výlohy obchodů
  a okna bez dat dál procedurálně; sklo, prkna, závěsy a okenice beze změny. Sekce: drobné zbytky řezu
  půdorysu dostanou podlahu a strop.
- **Důsledky:** +1 povrch (draw call) na dům v detailní vrstvě, 58–180 trojúhelníků na okno místo ~100.


## ADR-079: Venkovní modely a lak jako barva instance

- Uživatel chce použít dodané venkovní assety a 12 barev aut. Zachovává se stávající streaming a interpretace geodat; nové modely se nepřidávají jako samostatné PackedScene uzly pro každý výskyt.
- NatureLibrary umí zploštit také statický OBJ Mesh. ExteriorLibrary čte katalog, jednou vytvoří geometrii a materiály a předá streamerům hotové modely a rozměry. Barevný lak se posílá přes MultiMesh COLOR, takže počet draw calls neroste s počtem laků.
- Složené zdrojové scény se importují jen po konkrétních pojmenovaných uzlech. Relativní URI textur se opraví při kopírování. Plotové segmenty sledují původní polylinii a u vozidel se kolize přizpůsobí rozměrům zvoleného modelu.
- Vzdálené lesy ponechávají levný proxy LOD. Pro typy bez odpovídajícího modelu zůstává dosavadní geometrie, výslovně evidovaná v EXTERIOR_ASSET_COVERAGE.md; nesouvisející model se nepoužije jako předstíraná náhrada.


## ADR-080: Šablony bytů
- **Kontext:** Uživatel (2026-11-05/06): byty v sekcích a činžácích nevypadaly reálně (pruhy místností, 46m² obývák,
  tři kuchyně v jednom „bytě“ přes celé podlaží, chybějící kuchyně).
- **Rozhodnutí:** `InteriorPlanner._layout_flat`: fasáda = strana bytu s nejvíc okny (ne přístupová). Od fasády
  obytné místnosti (kuchyň a obývák mají přednost), předsíň přes celou šířku, vnitřní pás (koupelna 2,2 m, WC,
  spíž, sklad) se zádveřím ke vstupu z protější strany. Průchozí byt (vstup z boku, hluboký): obytné pásy u obou
  konců, uprostřed předsíň podél přístupové strany (posunutá k průchozí části jádra) s mokrými místnostmi; zadní
  konec bez oken → koupelna a WC. Úzký/hluboký nebo malý byt → původní `_layout_unit`. Byt v bytovém domě nejvýš
  95 m² (víc bytů, než udává RÚIAN, když by jinak vznikl byt přes celé podlaží), pruh bytu aspoň 4,2 m, každá
  použitelná strana jádra má byt. Program bytu se doplní pokoji na ~15 m² na obytnou místnost. Řez mezi pokoji
  se v nouzi smí přiblížit oknu na 0,12 m (husté fasády).
- **Důsledky:** Sekce paneláků 2–4 byty na podestu; shoda počtu bytů s RÚIAN 54 % (dřív víc, ale nereálné byty).

## ADR-081: Rozmístění koupelny a WC
- **Kontext:** Uživatel (2026-11-06): nábytek v koupelně rozmístit rozumněji.
- **Rozhodnutí:** `FurniturePlanner._bath_layout`: volné úseky zdí (mimo dveře), vana do rohu u zdi nejdál od dveří
  (jinak sprchový kout), umyvadlo, WC (odstup 0,15 m) a pračka k dalším volným úsekům, kontrola průchodnosti.
  WC místnost: záchod uprostřed zdi naproti dveřím. Pravidla katalogu tyto kusy pak nepřidávají.

## ADR-082: Základní místnosti domácnosti, kotelna, ložnice a obývák, radiátory a obrazy z modelů
- **Kontext:** Uživatel (2026-11-06): každá domácnost má mít místnosti jako skutečný dům (i kotelnu, bojler),
  stejný styl rozmístění i v ostatních místnostech, prostorové radiátory, všechny obrazy z assetů; modely
  z `home-interior-pack` (jen .blend) a PSXGasStationStarterPack (benzinky později).
- **Rozhodnutí:** `InteriorRooms`: domácnost (rodinný dům celý, byt na podlaží) bez kuchyně / koupelny dostane
  chybějící místnost z vhodné jiné; kotelna (`boiler`) ve sklepě, v rodinném domě jinak sklad/spíž v přízemí.
  `FurniturePlanner`: ložnice (postel u zdi bez okna, stolky, skříň jinde) a obývák (pohovka, stolek před ní,
  TV skříňka naproti). Katalog: radiátor z `props/radiator.glb`, obrazy `painting_1–5`, kotel (díly), bojler,
  jističe, sušička a další kusy z home-interior-pack. `tools/assets/blend_extract.py` čte meshe z .blend bez
  Blenderu (DNA, starší i nové uložení meshů) a ukládá GLB s texturou; Blender ani bpy nejsou v cloudu dostupné.
- **Důsledky:** Audit 120 budov: kuchyní 268, kotelen 31, prázdných velkých místností 127 (dřív 165).


## ADR-080: Trsy trávy jako dvoupohledový impostor

- Uživatel hlásí výrazný pokles FPS a chce zachovat dodané trsy, ale použít je v shaderu. Plný model (30 trojúhelníků) se proto použije při offline pečení atlasu, nikoli pro každý výskyt.
- Dvě zkřížené plochy (čtyři trojúhelníky) zobrazují původní pohledy na model, shader řeší vítr a útlum. Alpha scissor nahrazuje průhledné blendování. Geodata ani pravidla hustoty se nemění.
- Syntetické měření na RTX 3060 ukázalo GPU čas 3,22 → 0,86 ms při 3 600 trsech. Nevydává se za měření FPS hlavní mapy. Stejný helper používá trávník i travnaté detailové položky.


## ADR-091: Podlaha domu na úroveň chodníku před vchodem

**Kontext:** Uživatel (2026-11-07): ve městě nejde vejít do všech domů – domy se generují níž než chodník nebo silnice
(vchod v podzemí), nebo jsou vchody vysoko nad chodníkem. Výška podlahy z pipeline (DMR/flatten) nezná přesnou
úroveň chodníku; dosavadní oprava jen přesunula zasypané dveře na jinou stranu domu (u ulice to nepomůže).

**Rozhodnutí:** Při usazování vchodů (`Building._try_fit_entrances`, až je načtená kolize) se paprsky po 0,25 m do
2,5 m před dveřmi hledá chodník nebo silnice (`RoadStreamer.SURFACE_GROUP`). Jsou-li před některými dveřmi:
podlaha pod jejich úrovní (méně než 0,1 m nad) se zvedne na 0,15 m nad chodník; podlaha víc než 0,9 m nad ním se
sníží na 0,34 m (dva stupně). Posun se uloží do `BuildingData.floor_shift`, generátor ho přičte k podlaze a budova se
přegeneruje ve vlákně (příprava meshí také ve vlákně). Posuny pod 5 cm a nad 2,5 m se nedělají (dům ve svahu pod
silnicí řeší dosavadní přesun vchodu). Na silnice se čeká až 2 s (načítají se později než terén). Terén, který po
snížení zasahuje do domu, vyřízne stávající kontrola terénu uvnitř.

**Důsledky:** Vchody do ulice sedí na chodník (práh nebo jeden až dva stupně). Výška střechy se posune s podlahou
(počet a výška pater se dopočítají z okapu). Posun se počítá při každém načtení chunku znovu (deterministicky).

## ADR-089: Líné interiéry, culling drobností, antény a vstup do zimní zahrady

**Kontext:** Uživatel (2026-11-07): při načítání světa se má nejdřív postavit jen dům bez interiéru, interiér až
když je hráč blízko, a culling i pro ostatní objekty. PERF_AUDIT_2026-11-06 jmenuje rozdělení rychlého obalu
a odloženého interiéru jako další krok. Měření v cloudu (40 domů centrálního chunku, headless): plná generace
12,6 s, jen obal 1,1 s (~11× rychleji, třetina trojúhelníků). Dále: zimní zahrada neměla vstup do domu, chybělo
v ní posezení, na domy patří sem tam anténa nebo satelit.

**Rozhodnutí:**
- `BuildingGenerator.generate(..., shell)` – obal: fasády, okna, dveře, střecha, zimní zahrada, antény; bez dispozice,
  schodišť, nábytku a vnitřních dveří. Výstup na plochou střechu se u obalu jen odhadne (atika, barva střechy).
  `BuildingGeometry.shell` to označuje.
- `BuildingStreamer` (verze souběžné session s průběžným předáváním) staví chunky jako obaly (`lazy_interiors`,
  výchozí zapnuto). `InteriorJob` ve vlákně dopočítá plnou geometrii domům do `INTERIOR_RADIUS_M` = 90 m
  (nejbližší první, nejvýš 2 najednou), `Building.upgrade` pak vymění meshe a znovu postaví kolize, dveře a schody.
  Kolize obalu jen do `SHELL_PHYSICS_M` = 25 m (rychlý příjezd), jinak až s interiérem (fyzika do 70 m).
  Při načítání hry má okolí spawnu interiéry hned (start v domě, úkryt, kontejnery survival vrstvy).
  Identifikátory nábytku se nemění – plná generace je stejná jako dřív.
- Culling: zahrady se pečou po buňkách 48 m s dohledem 140 m (dřív jeden mesh na chunk bez omezení), drobné modely
  landmarků (do 8 m) mají dohled 40× velikost (nejméně 80 m), cedule 90 m. Nábytek, interiér a detaily fasád už ho
  měly; stromy, tráva a props řeší souběžná session.
- Zimní zahrada: buňka přízemí naproti jejímu středu se změní na dveře do domu (vnitřní dveře, bez schodů a stříšky;
  v otvorech interiéru jako dveře, takže před nimi nestojí nábytek). Posezení se přidá do nábytku interiéru
  (peče se zblízka): hliníková – zahradní stolek a židle, dřevěná – dvě křesla a konferenční stolek, veranda – kulatý
  stůl a dvě židle; v rohu u domu květina. Na straně od bočního vstupu.
- Antény (deterministicky z ID domu, obal i plná verze stejně): TV anténa se dvěma ráhny Yagi na nejdelším hřebeni
  u 28 % domů; na plochých střechách bytových domů 1–3 stožáry a satelity na stojanech; parabola na fasádě natočené
  k jihu u 22 % domů (bytové domy 55 %, 2–5 kusů po patrech). Míří na azimut ~167°, elevaci ~33° (družice 19,2° v.d.).
  Bez kolize, v meshi detailů (dohled 150 m).

**Důsledky:** Rychlejší načtení chunků a méně paměti za vzdálené domy; interiér se může u velkého domu objevit se
zpožděním (vlákno), proto rezerva 90 m proti dohledu interiéru 70 m. Obal plochých střech s výstupem nemá nástavbu
schodiště – přibude s interiérem. Další krok: HLOD vzdálených chunků (souběžná session) a případné vracení na obal
daleko od hráče kvůli paměti.

## ADR-088: Garáže s vraty, roubenky podle Děčínska, dřevěné zimní zahrady, zahradní kusy na terénu

**Kontext:** Uživatel: garáže s velkými vraty (ne dveřmi) podle Ústeckého kraje, roubenky přesně jako na Děčínsku
(poslal 3 fotky: tmavé trámy s bílým spárováním, bílá okna, strmá sedlová střecha z břidlice/eternitu, štíty z
tmavých svislých prken s lištami a stříškou, zděná bílá část se vstupem, kamenný sokl, většinou bez podstávky),
dřevěné varianty zimních zahrad a oprava zařezávání objektů do terénu. Podklady: NPÚ (lidová architektura Šluknovska),
podstavkove-domy.cz (Brtníky 109, Mikulášovice 24), Wikipedie (Upper Lusatian house), estav.cz (zimní zahrady).

**Rozhodnutí:**
- Garáž: na každý box (3 m) vrata 2,5 × 2,1 m; prostřední box má dvoukřídlá vrata s otevíracím pravým křídlem
  (dveře hry natažené na rozměr křídla, plech v barvě vrat, výztuhy a klika), ostatní boxy zavřená vrata. Sedm barev
  vrat (zelená, hnědá, šedá, modrá…).
- Roubenka: textura tmavých trámů s širokým bílým spárováním, zděná bílá část přízemí (vstup), patro a štíty z tmavých
  svislých prken s lištami po 0,32 m (70 % / 85 %), jinak hrázdění nebo břidlice; stříška na patě štítu; bílé
  šambrány oken; sokl ze světlého kamene; střecha z tmavé břidlice; podstávka jen u 20 %, okenice 10 %;
  obdélníkové roubenky vždy sedlová střecha.
- Zimní zahrady: hliníková (moderní), dřevěná z lepeného dřeva s prosklenou pultovou střechou a krokvemi po 0,8 m,
  stará veranda s bedněným parapetem, dělenými okny a krytou střechou; starší domy spíš verandy.
- Zahradní kusy: výška podle terénu pod rohy, středy hran a středem; ploché kusy na střed, stavby nad 1,2 m² na
  nejvyšší bod s kamennou podezdívkou dolů, tenké na nižší konec.

**Důsledky:** Vzhled garáží a roubenek odpovídá kraji; otevírat jde jen jedno křídlo vrat. Podezdívka je jednoduchý
kvádr.

## ADR-087: Zahrady, vchody, balkony domů, garáže, zimní zahrady a roubenky
- **Kontext:** Uživatel chce oživit svět: zahrady u domů (kůlny, cesty, prádlo, oplocení s brankou, hřiště
  u rodin s dětmi, ohniště, gril, záhony, skleníky, nádrže a sudy), realistické vchody, balkony, garáže,
  zimní zahrady a na vesnicích roubenky. Pipeline uživatel spouští sám – změna nemá vyžadovat nový běh.
- **Rozhodnutí:** Zahrady se plánují ve hře. `YardPlanner` (čistá funkce ve vlákně) pro dům (rodinný dům,
  vila, malý „default“, mimo centrum) spočte mřížku 1 m do 16 m od domu: místa ≥ 0,8 m od domu, ≥ 1,4 m od
  cizích budov, blíž tomuto domu než sousedním obytným, na zahradě / trávě podle mapy využití území a ≥ 1,6 m
  od silnice či dlažby, svah pod kusem ≤ 0,6 m. Kusy (katalog nábytku, `"place": "yard"`) se vybírají
  deterministicky z hashe ID s preferencí vzdálenosti a polohy „za domem“; kůlna dveřmi k domu, sud u rohu.
  Od dveří (hrana natočená k ulici) dlaždice k první buňce silnice; plot 0,6 m před ní v šířce domu + 4 m,
  branka v ose cesty, vrata u garáže (45 %, jen bez garáže z RÚIAN do 22 m). Děti: hash ID (38 %), stejný
  v `InteriorRooms._kids_room` (nejmenší ložnice/pokoj s oknem ≥ 7 m², jen když zbude jiná). `YardStreamer`
  peče chunk (okruh 1 chunk) přes `FurnitureLibrary.bake` s `outdoor_material()` (pole textur nábytku,
  shader `ps1_surface_layers` se sluncem), barvy ×1,5. Hřiště použije modely `Playground` z importu
  venkovních assetů, když existují (jinak díly). `BuildingGenerator`: vchody `_emit_entrance` (stříška 65 %
  domů, lampa, č. p., zvonek; markýza a zvonky u bytových domů), `_door_space_ok` (dveře jen tam, kde je za
  nimi ≥ 1,2 m prostoru), garáže `_garage_door` + `gate_count` řad, balkon domu (40 % dvoupodlažních, zahradní
  strana, jedno okno v 1. patře → dveře, zábradlí s příčlemi), zimní zahrada `winter_garden_quad` (12 %,
  zahradní hrana ≥ 4,5 m, 4,2 × 2,8 m, sklo s kolizí, vstup z boku; místo si vyhradí i zahrada), roubenka
  `FacadeStyle.is_log_house` (rodinný dům / statek / default mimo centrum, do 1920: 30 % přízemních, 10 %
  patrových; neznámé stáří a ≤ 140 m²: 12 %) – textura `assets/textures/facade/log.png` (procedurální),
  nároží `_log_corners`.
- **Důsledky:** Chunk zahrad ~14 tis. trojúhelníků a ~400 ms ve vlákně. Zahrady nevidí ploty z pipeline
  (ty jsou mimo uliční stranu, takže se nepřekrývají) ani stromy a keře; sousední pozemky se dělí podle
  vzdálenosti k domům, ne podle katastru. Ve cloudu ověřeno na samostatné scéně (terén DMR, mapa využití).

## ADR-086: Ořez místností členitým půdorysem, uzavřená patra bez schodiště, otevřené průchody
- **Kontext:** Audit ukázal nedosažitelné místnosti hlavně v rodinných domech: plánovač klade místnosti do hlavního
  obdélníku, který u L-půdorysů přesahuje zářez (místnost napůl venku, dveře do zdi); BSP generátor bral obálku
  průniku listu s obrysem; malé dvoupodlažní domky nemají místo na schodiště, a přesto měly zařízené patro;
  nábytek zatarasil otevřený spoj místností bez příčky.
- **Rozhodnutí:** `InteriorPlanner._clip_rooms` (před příčkami a dveřmi): obdélník místnosti, který leží mimo
  půdorys víc než 0,4 m², nahradí osové obdélníky průniku (`_rect_pieces`: mřížka ze souřadnic vrcholů zaokrouhlená
  na 15 cm, buňky se středem uvnitř, sloučené pruhy, kusy ≥ 0,6 m). Zbyde-li méně než 4 m² nebo 40 % plochy,
  připojí se k sousední místnosti téže jednotky (nejdelší společná hrana), jinak zanikne. Jádro se neořezává.
  `InteriorGenerator._clip_leaf` používá stejný rozklad, když obálka průniku přesahuje obrys o víc než 0,8 m²
  (jinak obálka); kusy užší než 1,1 m nejsou místnosti; chodby a haly zůstanou celé (obálka), prodejna jen
  největší kus. Dveře v příčkách generátoru jen tam, kde je z obou stran místnost (nebo schodiště). Patra bez schodiště
  (generátor) zůstanou bez místností. `FurniturePlanner`: společná hrana bez příčky mezi různými skupinami =
  otevřený průchod (přístupový bod pro WalkCheck a volná zóna 1,1 × 2 m). `_slab_polygon`: při selhání
  triangulace vyčištění vrcholů a Delaunay. Audit má `--kitchen-debug`.
- **Důsledky:** Audit 354 budov do 1,5 km: nedosažitelné místnosti 76 → 13, kontejnery 245 → 37, dveře 89 → 12,
  podlaží s dírami 53 → 45. Kuchyní o 20 méně (sloučené zbytky v zářezech). Zbývá: vchod do úzkého (0,5 m)
  výstupku, úzká (~1 m) křídla kanceláří, pár místností v patře nad nižší částí domu.

## ADR-085: Služebny policie a hasičů
- **Kontext:** Etapa 2 chce uvěřitelné policejní a hasičské stanice. Policie měla každou malou místnost přízemí
  jako celu a zbytek kanceláře, hasiči jen garáž.
- **Rozhodnutí:** `InteriorRooms._police` dá cely nejvýš 4 malým místnostem přízemí (nejdřív bez oken),
  `_police_program`: podatelna = místnost přízemí nejblíž vchodu (≥ 8 m²), zbrojnice = nejmenší místnost s nejméně
  okny (≥ 4 m²), šatna, výslechovna (malá kancelář přízemí ≤ 16 m²), bez cel aspoň jedna cela (≤ 30 m²).
  `_fire_program`: garáž (největší místnost přízemí), šatna (další největší), sklad výstroje (nejmenší), v patře
  ložnice (`dorm`, největší ≥ 12 m²) a kuchyňka, zbytek kanceláře. Nové typy místností s pravidly v katalogu
  nábytku a povrchy v `interior_surfaces.json` (kontejnery jen stávající – zbraně v katalogu předmětů zatím nejsou,
  `TODO(phase-8)`: tabulka kořisti zbrojnice). Plánovač dveří (`InteriorPlanner`) nepoužije úsek zdi podél ramene
  schodiště. Kotelna v přízemí jen v neprůchozí místnosti.
- **Důsledky:** Ověřeno vynuceným archetypem (`--as police` / `fire_station`) na budovách u náměstí – skutečné
  služebny jsou 6+ km daleko (regiony nejsou v cloudu). Hasičská garáž zatím bez vozidla (chybí model). Audit 354 budov do 1,5 km: nedosažitelné místnosti
  83 → 76, dveře 97 → 89, kontejnery 254 → 245.

## ADR-084: Benzinky z modelů, hospody a restaurace
- **Kontext:** Uživatel dodal PSX Gas Station Starter Pack „pro vylepšení benzinek“. Benzinky byly krabice
  (landmark `fuel_station` z OSM v `landmarks.py`). Hospody a restaurace měly nábytek rozházený pravidly katalogu.
- **Rozhodnutí:** `LandmarkStreamer._fuel_station` ponechá procedurální stříšku, sloupy a totem, ostrůvky, stojany
  a rekvizity zapíše do `ChunkJob.models` (cesta, transformace, lokální kolizní AABB). Instanciace na hlavním
  vlákně (`_instantiate_model`): PackedScene z cache, materiály nahrazené PS1 shaderem se stejnou texturou
  (sdílené podle textury), StaticBody s BoxShape3D. Bez souboru modelu zůstane jen stříška.
  `FurniturePlanner._dining_layout` (pub, restaurant ≥ 18 m²): vchodová strana (`_front_side`), výčep
  `bar_counter` / pult `counter` přes `_wall_center` na zeď naproti vchodu, jinak boční (jen když před ním zbude
  ≥ hloubka + 1,4 m + 1 m); vysoký výčep u okna nahradí nízký pult. Barové stoličky po 0,65 m. Stoly
  `pub_table` v mřížce (buňka stůl + 0,9 m ulička, židle 0,55 m na delších stranách), mimo pruh 1,3 m
  u vchodové zdi a 1,4 m před výčepem; průchodnost stolů hlídá WalkCheck, židle se posouvají.
- **Důsledky:** V auditu okolí náměstí nejsou hospody bez bodů OSM (typují se jen náhodně z FALLBACK_SHOPS
  v obchodních přízemích); ověřeno dočasným přetypováním kanceláří. Velmi úzké místnosti (< 2,8 m) stoly nedostanou.

## ADR-083: Supermarkety a prodejny
- **Kontext:** Plán Etapy 2: obchody a samoobsluhy mají vypadat jako obchody. Supermarket byl jedna prázdná hala.
- **Rozhodnutí:** `InteriorGenerator` u supermarketu (≥ 150 m², kratší strana ≥ 10 m) oddělí u zdi naproti vchodu
  pás zázemí (22 % hloubky, 4–8 m: kancelář 3,6 m, WC 1,8 m, sklad) se dveřmi; zbytek je prodejna (grocery).
  `FurniturePlanner._aisles_layout` v prodejně ≥ 40 m²: vchodová zeď podle vchodu do domu, řada pokladen 2 m od ní,
  za nimi oboustranné regály (dva kusy zády k sobě) v řadách kolmo na vchodovou zeď, ulička 1,4 m, u ostatních
  zdí 0,6 m pro regály z pravidel; průchodnost hlídá WalkCheck. Audit (`plan_audit`) nově typuje budovy podle
  bodů OSM stejně jako hra. Rekvizity z PSX Gas Station Starter Pack (licence povoluje použití v projektu,
  zakazuje redistribuci samotných assetů) v katalogu s kontejnery podle stávajících tabulek kořisti.
- **Důsledky:** Supermarket RUIAN-40682137: 4 místnosti, ~380 regálů/kontejnerů. Venkovní části benzinky (stojany,
  ostrůvky) zatím ne – v datech nejsou body čerpacích stanic.


## ADR-081: Průběžné předávání budov a priorita podle pohybu

- Reálný centrální chunk generoval 105 budov téměř 18 s, první dům přitom vznikl už asi za 0,1 s. FIFO celých chunků zbytečně zadržovalo hotové domy.
- Zachovává se stávající generátor, formát dat i Building.apply. ChunkJob předává jednotlivé hotové domy přes krátce zamčenou frontu a hlavní vlákno je instanciuje ve stávajícím rozpočtu. Populace dál dostává až úplný seznam půdorysů.
- StreamPriority sjednocuje předstih podle skutečného pohybu pro více systémů; při teleportu resetuje směr a nepřidává další okruh do paměti. Opuštěné budovy lze zrušit mezi domy; dokončený zrušený chunk se nesmí vydávat za plný.
- Úprava řeší dostupnost a pořadí práce. HLOD, merge a skutečně odložené interiéry vyžadují další samostatný krok a měření hlavní mapy.

## ADR-084: Stromové impostory a odstranění drobných uličních dekorací

- Uživatel požaduje 2D stromy za 150 m a připouští úplné vynechání malých uličních detailů.
- Ze všech 16 současných stromů se předem vyrenderuje průhledný pohled 128 × 256 px. Runtime používá jednu kamerově orientovanou kartu se dvěma trojúhelníky, alpha scissor a nearest filtrem. Zdrojová geometrie a geodata zůstávají zachována.
- TreeLodChunk dělí neměnné transformace ve WorkerThreadPool; 50m překryv kolem hranice umožňuje shaderům vybrat reprezentaci přesně podle aktuální vzdálenosti. Přerozdělení po 20 m; zcela vzdálené chunky se znovu nezpracovávají, dokud se cíl nepřiblíží. Teleport může krátce čekat na nové rozdělení.
- ExteriorConfig standardně vynechává cardboard, debris, bloodstain, trash_pile, trash_bag a tire. Neinstancuje ani jejich neviditelné překážky. Důležité vybavení a herní předměty se zachovávají.

## ADR-085: Řidší lesy a bezpečný návrat z volné kamery

- Na žádost uživatele se stromové LOD přepíná už v 80 m a dosah slunečních stínů hlavní mapy je 80 m. Les zachovává 60 % stromů stabilním hashem pozice, nikoli náhodným výběrem při každém načtení; samostatné stromy a zdrojová geodata se zachovávají.
- Přesná pozice očí volné kamery sama nezaručuje prostor pro tělo. Návrat nejprve zajistí terén, otestuje kapsli, při překryvu ji vysune nahoru nebo do bezprostředního okolí; pokud prostor nenajde, použije vstupní pozici. Obnoví původní process_mode, stav pohybu a interpolaci. Záměrné blokování vstupu survival UI se nepřepisuje.

## ADR-086: Dynamická atmosféra a datem řízený Měsíc

- Uživatel požaduje realistické přechody dne/noci, občasnou mlhu, vítr, dynamické mraky a celý měsíční cyklus. Rozšiřuje se existující GameDaylight místo paralelního správce času.
- Mraky využívají sky subpass o čtvrtinové šířce/výšce a omezený raymarch (výchozí 6 kroků); pozemní mlha zůstává levná výšková. Cube pass nepočítá objem mraků. Kvalitu lze ladit v WeatherConfig.
- Fronty i posun mraků se odvozují z absolutního času; nemají závislost na pořadí snímků ani nezavádějí další save. Procedurální počasí není tvrzením o historickém klimatu konkrétního dne.
- Měsíc vychází ze Schlyterových orbitálních rovnic s hlavními perturbacemi. Fáze byly kontrolovány proti USNO (červenec 2021). Noc se zesvětlí podle osvětleného podílu, výšky a oblačnosti, nikoli prostým nastavením hodiny. Kotouč má přibližný procedurální povrch; zatmění nejsou součástí tohoto kroku.

## ADR-092: Sdilena oblacnost, optika a proud vody (2026-11-07)

Prostorova textura 64 cubed nahrazuje opakovane 2D rezy mraku. Stejna hustota ridi oblohu a dvouvzorkovou projekci stinu ze screen depth. Paprsky/odlesky jsou screen-space s maskou jasu a hloubky, nikoli plny volumetricky rozptyl. Adaptace pouziva luminanci rendereru. Blur je omezen na otaceni kamery. Vse je autorsky vypinatelne ve VisionConfig a funguje i na free kamere.

Skutecne textury NASA pro Mesic a hvezdy jsou vyslovne pozadovanou vyjimkou z rozliseni PS1 objektu. Uhlove velikosti jsou stylizovane; faze, poloha a mistni hvezdny cas zustavaji odvozene z data a pozice.

Proud vody se odvozuje z existujicich os a koncoveho terénniho spadu. Bez osy se tok nevymysli. Rychlost je vizualni parametr, nejde o merenou hydrologii. Batymetrie a fyzikalni proud/plavani zustavaji samostatny krok.

## ADR-093: Oddeleny vzdaleny teren a hmoty budov (2026-11-07)

Dohled terenu 16 chunku (4096 m v osach) ma vlastni polomer, LOD az 32 m a beze stinu v dalce. Nezvysuje globalni polomer detailu, kolizi ani vegetace. BuildingStreamer doplnuje jedinou nizkoprioritni ulohu pro sloucene kvadry budov: jeden neotexturovany mesh na chunk, bez kolizi, interieru a stinu. Zachovava realne souradnice, obalku pudorysu a vysku. Oprava 2026-11-08: jeden MultiMesh na chunk dovoluje podle RUIAN ID skryt kazdou krabici ihned po nacteni jejiho domu; pri unloadu se obnovi. Chybejici geodata se nedoplnuji fiktivnimi domy ani terenem.

## ADR-094: HLOD domů v načtených chuncích, noční okna a lampy, lavičky na terénu

**Kontext:** Uživatel (2026-11-07): optimalizovat vykreslování domů (LOD vzdálených domů, nekreslit zbytečně
interiéry), lampy v noci nesvítí, v noci mají být zdálky vidět rozsvícená okna (iluze) – jen když funguje elektřina.
Dále odstranit květináče (kvádr s fialovou kopulí) z ulic a opravit polohu a natočení laviček (visely, stály napříč
obrubníkem). Souběžná session přidala vzdálené krabice domů mimo načtené chunky (ADR-093) – tohle je doplňuje uvnitř.

**Rozhodnutí:**
- HLOD: po dokončení chunku `HlodJob` ve vlákně slije exteriéry domů (zdi a sokl, střechy, skla) po buňkách 64 m podle
  materiálu (1 MeshInstance3D na buňku, ≤ 7 povrchů, bez stínů). Buňka se kreslí od 150 m od svého středu, jednotlivé
  domy do 200 m (rozdíl ≥ poloměr buňky → bez děr). Po změně domu (interiér, posun podlahy) se HLOD chunku za 2 s
  přepočítá. V testu v hustší zástavbě 873 → 716 draw callů na dálkovém pohledu (−18 %). Trojúhelníky se nemění
  (stejná geometrie, méně volání); zjednodušení tvaru je další krok. Vypínač `BuildingStreamer.use_hlod`.
- Interiéry: dohled 50 m (dřív 70), nábytek 35 m (dřív 45); vzdálené domy interiér vůbec nemají (líné interiéry,
  ADR-089) a zvenku ho skrývá okluder domu.
- Noční okna: generátor dá každému oknu (souvislá skla se společnými vrcholy) náhodné číslo v UV2.x, 30 % domů a
  garáže/kůlny/průmysl jsou tmavé, sklo mimo půdorys (zimní zahrada) nikdy. Shader `ps1_surface_glass_lit` (PS1_WINDOW_GLOW)
  rozsvítí okna s číslem pod podílem rozsvícených (večer 42 %, v noci 12 %, ráno 26 % podle směru slunce pod obzorem)
  – teplá žárovka, občas zářivka nebo modrá televize. Funguje i v HLOD.
- `NightLights` (jedna instance, přidá ji streamer budov nebo props): míra noci z výšky slunce × proud
  (`InteriorLight.power_on`, výpadky nastavuje survival vrstva) → parametr `night_glow` registrovaných materiálů.
- Lampy: hlavy lamp z props (u modelu dopočtené z obrysu) dostanou záři (billboard v MultiMeshi chunku, vidět zdálky),
  skutečné OmniLight3D bez stínů má jen 14 lamp nejblíž kameře (do 80 m). Ve dne a bez proudu nesvítí.
- Lavičky: `BenchPlacer` po načtení kolize terénu natočí lavičku sedákem k nejbližšímu asfaltu (do 6 m), posune ji
  ze schodu obrubníku a usadí na nejnižší roh (nohy do svahu, nikdy ve vzduchu); do té doby stojí podle dat.
  Natočení modelu (délka, opěradlo) se zjistí z jeho vrcholů.
- Květináče z landmarků vypnuty.

**Důsledky:** Méně draw callů a paměti v dálce; v noci je město vidět podle oken a lamp, s výpadkem proudu zhasne.
Okna svítí bez skutečného světla (iluze). HLOD drží kopii vrcholů exteriérů (paměť navíc).

## ADR-095: Rychlejší načítání okolí a loading screen čekající na okolí hráče

**Kontext:** Uživatel (2026-11-08): zrychlit načítání světa (hlavně domy a stromy, silnice…), hráč nemá po vstupu
chodit a čekat, až se svět dočte; loading screen má čekat na načtení okolí hráče. Měření v cloudu (2 jádra,
headless, hustší zástavba, okolí 3×3 chunky): 42,5 s do hotového okolí, z toho většinu brala plná generace domů
s interiéry v okolí spawnu.

**Rozhodnutí:**
- Domy se i při načítání generují nejdřív jako obaly (ADR-089); interiéry do 90 m dopočítají InteriorJoby paralelně.
  Okolí hotové za 10,8 s místo 42,5 s (stejné měření).
- `WorldConfig.build_budget_ms()`: při načítání (GameState.LOADING) smí instanciace zabrat 28 ms za snímek
  (`loading_build_ms_per_frame`, jinak 4 ms). `WorldConfig.stream_jobs(base)`: souběžné úlohy streamerů při
  načítání všechna jádra kromě jednoho, ve hře třetina jader (nejméně dosavadní základ) – terén, budovy, interiéry,
  silnice, stromy, tráva, předměty, dominanty, zahrady. Kolize budov (12 za snímek), dominanty a keře (8 chunků za
  snímek) a kmeny stromů (8×) mají při načítání větší dávky.
- `StreamReadiness`: streamery ve skupině `stream_readiness` hlásí `stream_progress(bod, poloměr)` (podíl hotových
  chunků s daty) a `stream_label()`. Loading screen (SurvivalHud.begin_world_intro) čeká, až je okolí v poloměru
  `loading_ready_radius_chunks` (1 chunk = 3×3) hotové dvakrát po sobě, a ukazuje „Okolí: N % – budovy, stromy…“;
  až pak hledá startovní dům. Nejdéle 5 minut.
- Lampy (dodatek k ADR-094): hlava lampy má svítící plochu jako rozsvícené okno (v noci a s proudem).

**Důsledky:** Po vstupu do hry je okolí hotové; vzdálenější chunky (poloměr 3) se dočítají během hry s větší
souběžností ve vláknech. Rozpočet hlavního vlákna ve hře se nemění (4 ms), proto plynulost hry zůstává.

## ADR-097: Roční období, sněhová pokrývka a sněžení

**Kontext:** Uživatel (2026-11-08): efekt ročních období podle data – oranžové listí na podzim, holé listnaté stromy
v zimě, sníh na střechách, silnicích a trávě, optimalizovaný objemový sníh a sněžení v počasí.

**Rozhodnutí:**
- `SeasonController` (world/environment, jedna instance – přidá ji streamer budov): z herního data (GameClock,
  jinak systémové) spočítá podzimní zbarvení (vrchol kolem 17. 10.), opad listí (konec října – konec listopadu, raší
  v dubnu), teplotu (měsíční normál Děčínska + odchylka počasí GameDaylight + denní chod). Srážky pod +1 °C jsou
  sníh: pokrývka přibývá s herním časem (0,5/h při plném sněžení), za oblevy taje; na začátku podle klimatu (leden
  ~0,6). Předává globální parametry shaderů `season_autumn`, `season_bare`, `snow_cover`, `snow_depth`.
- Shader PS1 (ps1_surface.gdshaderinc, mimo interiér): plochy natočené vzhůru se zasněží podle pokrývky (střechy,
  chodníky, schody, římsy, auta; silnice `snow_amount` 0,65 – vyjeté koleje). Listí (`season_foliage`,
  `season_deciduous`): listnaté stromy na podzim žloutnou/oranžoví/červenají (odstín podle stromu), při opadu zmizí
  většina listové plochy a zbytek je šedohnědé houští větví; jehličnany zůstávají. Listnatost: FoliageLibrary
  (buk, dub, bříza), koule a buky lesa, modely Kenney druhu „broad“ (blízké i vzdálené 2D stromy).
- Terén: sníh podle pokrývky a sklonu, na podzim a v zimě bez sněhu hnědší tráva. Objemový sníh: na zelených plochách
  mapy využití (tráva, les, louka, pole, zahrada, park, hřbitov, křoviny) se terén zvedne o vrstvu až 0,22 m (posun
  vrcholů ve shaderu, bez dalších meshí) – zasype spodek trávy, keřů a kmenů; silnice, dvory a domy zůstávají.
  Tráva (karty) se pod sněhem schová, na podzim usychá.
- Sněžení: `SnowFall` – jeden GPU emitor vloček kolem kamery (až 6000, hustota podle intenzity), pod střechou vypnutý.
  Déšť GameDaylight a zvuk deště se za mrazu potlačí (ptáci a hmyz ztichnou).

**Důsledky:** Bez nových meshí a textur, jen globální parametry a větve v shaderech (malá cena). Objemová vrstva není
v kolizi – nohy se do sněhu zaboří o její hloubku. Ladění: `-- --season-date 2021-01-15 --snow 0.8 --snowfall 1`.

## ADR-103: Úpravy nábytku jako delta plánu interiéru
Nábytek domu je upečený do jednoho meshe a kolize. Přesun a rozebrání proto nemění uzly, ale plán interiéru:
`FurnitureEdits` ukládá do chunku budovy `furniture_edits:<id>` {id nábytku: xform | removed}, plán si drží
původní seznam (meta) a při každém `Building.apply`/načtení se přepočítá. Budova pak nábytek přepeče
(`rebake_furniture`, sériové číslo ruší starší bake). Přesunutý kus si drží původní ID (`edit_id`), aby jeho obsah
a stav zůstaly navázané. Světla, schody a zahradní kusy se nepřesouvají.

## ADR-104: Duplicitní systémy z 10. 11. odstraněny místo napojení
GlobalHordeManager/HordeManager, WorldEventsManager, WaterSystem a ElectricitySystem duplikovaly existující
migraci populace (zombie_preview_spawn), vrtulník a střelbu (world_interaction/world_events.gd) a vodu/proud
ve WorldObjectService. Podle pravidla „rozšiřuj, nestav paralelní“ byly přesunuty do `_to_delete/`.
Nové věci z nich jsou ve stávajících systémech: sud na dešťovku jako role `rain_collector`. Generátory čekají
na model a návrh místního napájení (TODO fáze 12).

## ADR-107: Zjemnění dispozice po rozvržení a přírůstková kontrola průchodnosti
Plánovač dělí půdorys podle programu s pevným počtem místností, takže velký dům měl 46m² koupelnu a 70m² ložnici
a výběžky mimo hlavní obdélník zůstaly bez místností. Místo přepisu rozvržení přibyl krok nad hotovými obdélníky
(`_leftover_rooms`, `_refine_rooms`, `_house_essentials`) před ořezem a dveřmi – dveře a příčky pak vzniknou
stávajícím obecným průchodem přes sousednost. Dveře se hledají ve třech průchodech (chodby → pokoje → nouzově
mokré místnosti). `WalkCheck.try_place` udržuje pochozí a dosažitelné buňky přírůstkově: kus ubere buňky jen ve
svém okolí a když sousední dosažitelné buňky zůstanou propojené v okně kolem kusu, nic se nepřepočítává; jinak
úplné zaplavení (15 % případů). Výsledky jsou shodné s původním přepočtem celé místnosti.

## ADR-109: Vzdálený terén v blocích, dohled z nastavení a počasí
Terén do 8 km se kreslil jako tisíce chunků (každý vlastní síť, úloha a dekódování celé dlaždice). Nově má
ChunkManager jen blízký okruh (3 chunky) a za ním `TerrainFarField`: bloky 8×8 chunků, základní mřížka 16 m
čtená po řádcích z balíků, krok sítě 1/2/4 podle vzdálenosti bloku, sukně po obvodu. Obě vrstvy se nepřekrývají:
ChunkManager počítá největší čtverec hotových chunků kolem hráče, vzdálený materiál ho v shaderu vyřízne a
chunky mimo čtverec se skryjí. Les na vzdáleném terénu zvedá vrcholy o výšku korun (třída z mapy využití).
`ViewDistance` = min(nastavení, 3 / hustota mlhy); hustotu skládá GameDaylight z vlhkosti, mlhy, deště a sněžení.
Plné rozlišení terénu je vázané na vzdálenost hráče (60 m, hystereze 1,5×), ne na chunky. Terén nevrhá stín.
Zamítnuto: clipmapa v shaderu (GDScript + data po dlaždicích na to nejsou připravené).

## ADR-110: PSX stromy jako zkřížené karty z upečených pohledů
Modely stromů (3D Retro World) mají 2–6 tisíc trojúhelníků a v lese tvořily s kaskádami stínů miliony
trojúhelníků. Zblízka je nově strom tři zkřížené karty se stejnou texturou, jakou používá vzdálený 2D pohled
(`TreeImpostorLibrary._card_mesh`), s normálami vzhůru (rovnoměrné světlo, žádné tmavé ruby). Pečení pohledů
ořezává obrázek na strom a zapisuje skutečné rozměry – textura se využije celá. Kolize kmenů se nemění.
Zamítnuto: decimace modelů (pořád stovky trojúhelníků na strom a jiný vzhled než v dálce).

## ADR-111: Obsah ulic, cest a břehů generovaný za běhu z linií chunku
Surová geodata jsou jen na PC uživatele, takže obsah ulic nejde přidat do pipeline. `SceneryScatter` (čistý
výpočet, běží ve vlákně) z linií silnic a vodních toků chunku (`RoadStreamer.map_lines_at`) a z hran vodních ploch
(`WaterLayer.bank_segments_in`) deterministicky rozmístí obsah podle typu: ulice s chodníkem (auta, obtisky,
plevel, odpadky, kontejnery), silnice mimo obec (sloupky, krajnice), cesty (tráva, louže, kameny, klády) a vodu
(kameny, rákosí, keře, naplaveniny, padlé kmeny, odpadky). `SceneryStreamer` (potomek `PropStreamer`) kreslí
MultiMesh na model a jednu síť obtisků na chunk; kolize jen u velkých kusů (kontejnery, klády, kmeny, velké kameny).
Zaparkovaná auta počítá `PropStreamer.ChunkJob` ze stejného výpočtu (body `car_parked`), takže dostanou model,
lak, kolize i interakce; auta z dat (`street_cars`) zůstávají vypnutá. Velikost u rostlin znamená výšku (modely
přírody jsou ploché), jinak nejdelší rozměr. Barvy obtisků a procedurálních dílů jsou v sRGB s
`vertex_color_srgb = false` jako v `NatureLibrary` (při `true` vycházely dvakrát linearizované, téměř černé).
Zamítnuto: ruční rozmístění (mapa má stovky km cest), decaly Godotu (draw call a stínování na kus).

## ADR-112: Hladina řek podle břehů za běhu, shader vody s prouděním, břehový pás
Hladiny z pipeline (`water_fix`: 12. percentil výšek obrysu − 0,25 m) ležely po vyhloubení koryta až 3 m pod
břehy. Surová data jsou jen na PC a pipeline nejde spustit odsud, proto se hladina opravuje za běhu:
`WaterSurfaceBuilder.relevel` vezme terén 2 m za obrysem, v okruhu 35 m spočte 25. percentil − 0,35 m, omezí
na původní hladinu až +2,5 m a vyhladí prostorově v okruhu 25 m (obě strany řeky stejně). Na stycích ploch
(shodné body, nebo bod 1 m za obrysem leží v jiné ploše) převezme hladinu dřív hotového souseda a nekreslí břeh.
Síť hladiny se staví z řídkého obrysu (body po 3 m) a dělí na hrany 7–24 m; vrcholy nesou směr proudu (COLOR)
a vzdálenost od břehu (UV2.x). Shader používá flow map se dvěma fázemi, lom ze screen textury a hloubku
z depth bufferu omezenou odhadem ze vzdálenosti od břehu; pro Compatibility se hloubka převádí na NDC −1..1.
Dno má v `terrain.gdshader` vlastní vzhled třídy „voda“. Zamítnuto: zvednout všechny hladiny o konstantu
(rybníky a ploché nivy by přetekly), odrazy přes SSR/planární kameru (cena, PSX styl je nepotřebuje).

## ADR-113: Části střech se před stavbou srovnávají (RoofParts)
Proložení DMP v pipeline (`building_appearance`) dává obdélníkové části se sklonem, ale bez kontroly smyslu:
hřeben napříč dlouhou budovou, sklon 38–45° i při rozpětí 25–40 m, mezery proti půdorysu. Data jdou přegenerovat
jen na PC, proto oprava za běhu: `RoofParts.resolve` vrátí části připravené ke stavbě – hřeben podél delší strany
(rozpětí ≥ 7 m a > 1,15× délky), sklon omezený stropem výšky (2,6 m + 0,45 × výška zdí, 3,4–7 m, historické
× 1,25, kostely bez stropu, nejméně 9°), obdélník roztažený po 0,25 m až o 3 m, dokud leží v půdorysu a mimo
jiné části, přesahy jen na volných stranách a typ střechy: polovalba (rodinné domy do 12,5 m rozpětí),
mansarda (sklon by klesl pod 24° nebo velký jehlan, ne haly a ne moderní domy), pult (drobné stavby do 6 m).
Ruční úpravy (`roof_shape`, `roof_pitch_deg`, `roof_part_overrides`) se neupravují. `data.roof_parts` se nemění
(studio a specifikace vidí původní data). Zamítnuto: straight skeleton celého půdorysu (lepší výsledek, ale
velký zásah do generátoru a interiéru půdy) – možný další krok.

## ADR-114: Parky a hřiště se dotvářejí za běhu
Pipeline (`sites.py`) dává parkům mlatové cesty, lavičky, lampy a záhon a hřištím 2–4 prvky; stromy jsou jen
z detekce v DMP a v zástavbě se zmenšují. Park nejde poznat jen z mapy využití (třída 10 je ze ZABAGED, parky
z OSM chybí), proto se za park počítá i zeleň do 26 m od mlatové cesty (pozná se podle barvy povrchu z pipeline).
`VegetationStreamer.ChunkJob._park_infill` přidá záznamy stromů do dat chunku (stejné vykreslení, LOD a kolize
jako ostatní stromy): mřížka 6,5 m s rozptylem, šum skupin, pás 2,4–4,4 m od cesty vždy (stromořadí), odstup
4,5 m, zákazy = linie silnic, ploty, kruhy kolem předmětů a dílků povrchů, půdorysy budov. `SceneryScatter._park`
přidá keře, květiny, trávu a listí; `PropStreamer.ChunkJob._dress_playgrounds` dopadové plochy a další prvky
(nové druhy `seesaw`, `carousel`, `spring_rider` v `site_props.json`); `GrassStreamer` vynechá trávu na hřištích
a záhonech. Streamery kvůli tomu čekají na data regionu (`RegionChunkLoader.is_chunk_ready`), nejdéle 25 s.
Zamítnuto: úprava pipeline (data jdou přegenerovat jen na PC a trvá to hodiny).

## ADR-115: Modely scenérie z dodané sbírky a CC0 zdrojů
Procedurální díly z ADR-111/114 (pytle, lavičky, houpadlo) nahrazují modely. `tools/asset_swap/
import_scenery_models.py` je z rozbalených zdrojů rozdělí po uzlech, zmenší textury na 256 px (nearest) a uloží
do `assets/models/exterior/scenery` s `manifest.json`; nic nestahuje (zdroje se předají jako cesty). Zapojení přes
`exterior_models.json`: druhy shodné s `site_props.json` (bench, picnic_table, lamp_park, seesaw) převezmou model
automaticky, ostatní používá `SceneryScatter` klíčem `e:<id>`. Ležící dřevo jde přes `e:log`/`e:stump`
(`n:log` a `n:stump_*` nemají v katalogu přírody model). Zamítnuto: low-poly sada Playground z OGA (plochý
styl bez textur se k PSX vzhledu nehodí).

## ADR-116: Editor mapy nad procedurálním světem, ruční úpravy jako vrstvy
Kontext: uživatel chce ručně upravovat celou mapu (pokládat/mazat/malovat objekty, přichytávat na objekty pod
nimi, importovat modely a upravovat kolize, loot domů, řeky, rozšiřovat území) i mimo Godot editor (mod tools).
Rozhodnutí: runtime editor (`editor/`, scéna `editor/map_editor.tscn`) instancuje `benesov_preview.tscn`, takže
vidí přesně stejný svět jako hra a funguje i v exportu (`-- --map-editor`). Úpravy se neukládají do geodat, ale
jako vrstvy `data/edits/<vrstva>/` (objekty a odebrání po chuncích 256 m, loot podle ID budovy, popisy modelů,
vlastní GLB) – delta nad procedurou jako overrides, přežije nové zpracování pipeline. Hra je čte přes `MapEdits`
(odebrání jsou bezpečná z vláken generátorů) a `EditStreamer` (MultiMesh na model a chunk, jedno těleso kolize).
Vlastní modely se čtou za běhu přes GLTFDocument (funguje i z balíků). Mod = ZIP vrstvy s cestami `data/edits/…`,
hra ho připojí z `data/packs` stejně jako balíky regionů. Nástroje jsou moduly (`MapEditorTool` + `tools.json`),
data mění jen `MapEditorContext` (krok zpět, přestavba chunků). Nový stav `GameState.EDITOR`, vypínač
`WorldConfig.System.MAP_EDITS`. Rozšíření mapy spouští existující `run_region.bat` (žádná druhá pipeline).
Alternativy: plugin Godot editoru (nefunguje v exportu, uživatel chce mod tools mimo editor); zápis přímo do
dat pipeline (ztratilo by se novým zpracováním); vlastní souborový formát scén .tscn (nečitelné z vláken,
těžké na streaming).
Důsledky: řeky, malování textur terénu, loot po kontejnerech a odebírání trávy/keřů jsou další etapy
(docs/MAP_EDITOR.md). Statické proměnné ve skriptech s velkými preloady (main_menu) způsobují úniky v
check_scripts – příznak `--map-editor` se proto pamatuje v metadatech Engine.
Doplněno 2026-11-16 (ADR-116): malba povrchu = třída mapy využití území po 2 m (PNG L8 po chuncích, přimíchá se při
načtení mapy regionu, LanduseMapLoader ji sdílí terénu, stromům i zahradám); úprava terénu = rozdíl výšek po 1 m
(float32 po chuncích), přičítá ho R16TerrainProvider při čtení dlaždice, ChunkManager.refresh_tiles postaví síť
a kolizi znovu; vodní plochy = vlastní obrysy a klíče odebraných ploch z dat (water.json), WaterLayer.reload;
posun budovy = transformace dat budovy před generováním (půdorys, střechy, věže, výšky). Vše zůstává deltou nad daty.

## ADR-117: Interiérové studio – pravidla interiérů jako přepisy ve vrstvě úprav, živé náhledy a průchodnost
Kontext: uživatel chce ve hře přidávat nábytek a měnit pravidla generování interiérů, přidávat varianty, vidět na
několika budovách (2D i 3D), jak generace vypadá, a jestli se dá jít do všech místností (inspirace nástroji velkých
studií pro procedurální interiéry; jejich interní podobu neznáme, návrh vychází z obecných principů: pravidla jako
data, okamžitý náhled na reálných vstupech, automatická validace).
Rozhodnutí: `editor/interior_studio/` (samostatně z hlavního menu / `-- --interior-studio`, v editoru mapy F7 jako
překryv). Pravidla se neukládají do `furniture_catalog.json` ani typologií, ale jako přepisy po klíčích do
`data/edits/<vrstva>/interior.json` (oddíly rooms, items, themes, stories, presets, tints, typologies; `null` =
odebrat) – stejný princip jako ostatní úpravy mapy, exportuje se jako mod. `FurnitureLibrary.apply_overrides` a
`Typology.apply_overrides` vrací základní stav a použijí sloučené přepisy (`MapEdits.interior_rules`); slovníky se
vymění celé, vlákna generátorů dočtou starou verzi. Nové kusy: `copy` (varianta), `model` (res://, vlastní model
editoru mapy, GLB), `parts`. Vzorky = skutečné budovy z dat regionu kolem bodu zájmu (každý typ domu jednou),
generují se ve vláknech stejným `BuildingGenerator` jako ve hře. Průchodnost (`InteriorReachability`, čistá data):
mřížka 10 cm po podlažích, obvod + příčky bez otvorů dveří + nábytek s kolizí, odstup 0,27 m (kapsle hráče),
záplava od venkovních dveří přes schodiště; výstup stav místností, cesty, kontejnery mimo dosah. Panel pravidel
ukazuje u každého pravidla, kolikrát kus v náhledech opravdu stojí.
Alternativy: editace základních JSON přímo (ztráta při aktualizaci katalogu, nejde jako mod); validace fyzikou /
navigační sítí (pomalé, závislé na scéně); náhledy na syntetických půdorysech (neodpovídají reálným domům).
Důsledky: pravidla jsou laditelná bez restartu a ověřitelná; pevná rozvržení planneru (ložnice, obývák, koupelna,
linka) pravidla jen doplňují (ve studiu ⚙); analýza nezná výtahy a výstup na střechu.

## ADR-118: Engine a datové projekty, hub projektů jako první obrazovka
Kontext: uživatel chce z projektu postupně udělat modulární studio/engine pro open-world hry: hub, ze
kterého se zakládají nové projekty a otevírají staré. Rozhodnutí uživatele (dotaz 2026-11-16): projekt = datová
složka (ne kopie Godot projektu), hub = první obrazovka aplikace, šablony „prázdný svět“ a „reálné území z geodat“,
stávající data rovnou přestěhovat.
Rozhodnutí: `GameProject` (manifest `project.json`, data ve stejném rozložení jako `res://data/`), `ProjectManager`
(aktivní projekt, seznam v `user://projects.json`, `remap()` logických cest), `ProjectTemplates` (prázdný svět
generovaný v Godotu – region, dlaždice terénu r16, mapa využití území, prázdné vrstvy; reálné území – konfigurace
pipeline). Ukázková data jsou vestavěný projekt `projects/benesov_z/` (processed, packs, edits, overrides, raw, cache,
`pipeline/config.yaml`, územně vázané `civic_points.json`). Kód dál používá logické cesty `res://data/…`; přístup
k datům je přeložen na projekt (soubor v projektu > obsah balíku/enginu na logické cestě > nový soubor v projektu).
Balíky (`*.zip`) se beze změny připojují pod `res://data/…`, takže 1,2 GB balíků se nepřebaluje.
`res://data/definitions/` zůstává základním obsahem enginu; projekt ho přepisuje po souborech. Přepnutí projektu po
načtení dat = restart aplikace (`OS.set_restart_on_exit` s `-- --project … --open …`). Python nástroje berou kořen
projektu z `tools/zs_project.py` (`--project`, `ZS_PROJECT`, výchozí benesov_z). Hub (`editor/hub/`) je
`run/main_scene`; hra, editor mapy a studio se do něj vrací.
Alternativy: kopie Godot projektu ze šablony (opravy enginu by se do projektů přenášely ručně); engine jako addon
(velké přeskupení kódu); přebalit balíky s prefixem projektu (1,2 GB přebalování, nic navíc nepřinese, protože aktivní
je vždy jen jeden projekt); hledat a přepsat všech 130 literálů cest (víc změn, křehké – remap na jednom místě).
Důsledky: nová hra = nová složka projektu, engine se aktualizuje pro všechny; konfigurace `.tres` načítané scénami a
uložené hry zatím nejsou po projektech; vlastní skripty projektu zatím nejsou.

## ADR-119: Studio C, vizuální skripty, prefaby a editor projektu se záložkami
Kontext: uživatel chce upravovat fungování konkrétní hry přímo v enginu – psát funkce a skripty v jazyce C,
k tomu vizuální skriptování založené na C, skládat „scény“ (entity) a mít editor mapy i ostatní nástroje v jednom
okně otevřeného projektu (jako Godot), s cílem maximálně modulárního enginu inspirovaného RAGE v menším měřítku.
Rozhodnutí uživatele (dotaz 2026-11-16): vlastní interpret C; API pro pravidla a události, chování objektů, UI/HUD
i generování světa; projekt musí jednou běžet samostatně (export, bez editoru Godotu); jedno okno se záložkami.
Interní nástroje RAGE neznáme – návrh vychází z obecných principů (sdílená data světa, oddělené nástroje, skripty).
Rozhodnutí:
- **Studio C** = podmnožina C99 (int/float/bool/char/řetězce, Vec3, Entity, struct, enum, typedef, pole 1D/2D,
  switch, ternár, přetypování, `#define`). Lexer → parser (AST ve slovnících) → typová kontrola → **zdroj GDScriptu**
  odvozený od `StudioCRuntime`, nahraný za běhu `GDScript.new()` + `reload()`. Běží rychlostí VM, funguje
  v exportu, umožňuje horké znovunačtení a sandbox (přeložený kód vidí jen API a vlastní deklarace).
- Bezpečnost: rozpočet 2 M kroků na událost (`_tick`), hloubka 200, dělení nulou, meze polí a znaků; po 50
  chybách se skript vypne. Chyba skriptu nikdy neshodí hru.
- **API = skutečný hlavičkový soubor `studio.h`** (`StudioCApiHeader.SOURCE`): signatury, popisy `///`, kategorie,
  `@pure`, události za `// @hooks`. Z něj čte překladač, editor (nápověda, doplňování), paleta vizuálních uzlů
  i generátor dokumentace. Implementace `StudioCApiBase` (mimo hru) a `StudioCGameApi` (ve hře).
- **Vizuální skripty** (`.vsc`, JSON graf) se překládají do Studio C (`VisualScriptCompiler`, chyby mapované
  na uzly) – jeden běhový model pro text i graf.
- **Prefaby** (`<projekt>/prefabs/<id>.json`): model, kolize, světlo, interakce, vlastní skript, vlastnosti.
  V editoru mapy asset `prefab:<id>`; ve hře je `StudioCHost` staví po chuncích jako entity (on_interact).
- **StudioCHost** (uzel herní scény) překládá skripty projektu, napojuje EventBus/GameClock na háčky, spravuje
  entity, časovače a proměnné (`var_set` se ukládá do globálního stavu hry).
- **Editor projektu** (`editor/project_editor/`): jedno okno, záložky Mapa (vložený editor mapy), Interiéry,
  Prefaby, Skripty C, Vizuální skripty, Projekt; konzole, Uložit vše, Spustit hru (návrat do editoru), Hub.
  Neaktivní plochy mají vypnuté zpracování a 3D se kreslí jen na záložce Mapa.
- Dokumentace enginu: `docs/ENGINE.md` (ruční příručka), `docs/ENGINE_REFERENCE.md` a `docs/STUDIO_C_API.md`
  (generuje `tools/docs/gen_engine_docs.py` z doc-komentářů a ze studio.h).
Alternativy: vložit hotový interpret C (TinyCC/PicoC – nativní kód, GDExtension bez svolení, žádný sandbox
v exportu); C# / Lua (uživatel chce C); tree-walking interpret AST (10–30× pomalejší než VM); scény Godotu jako
„scény“ projektu (nefungují bez editoru Godotu a nejsou datové).
Důsledky: logika hry patří projektu, ne enginu; nová funkce API = deklarace v hlavičce + metoda `c_<jméno>`.
Omezení: bez ukazatelů a přiřazení uvnitř výrazů; globální proměnné skriptů se neukládají;
skripty běží na hlavním vlákně.

## ADR-120: Scény a resources jako v Godotu, skripty na uzlech
Kontext: uživatel chce stavět scény a resources přímo v enginu podobně jako v Godotu, kompatibilní se Studio C
i vizuálním skriptováním. Rozhodnutí uživatele (dotaz 2026-11-16): prefaby zůstanou vedle scén; skript se připojuje
k uzlu a dostane self (jako Godot); typy resources se definují strukturou v C; zatím jen vlastní resources
(+ vestavěný Material), katalogy enginu (předměty, loot) v další etapě. Engine musí jednou běžet sám v exportu,
proto scény ani resources nejsou soubory Godotu (.tscn/.tres), ale data projektu.
Rozhodnutí:
- **Scéna** = JSON strom uzlů `scenes/**/*.sscn` (`SceneLibrary`). Typy uzlů na jednom místě (`SceneNodeTypes`):
  Node3D, Model, Shape, Light, Sound, Label3D, Collision, Interactable, Trigger, Marker, Instance.
- **Stavba** `SceneBuilder` v režimech GAME (fyzika, interakce, spouště), EDITOR (pomocné tvary, obálky pro výběr)
  a VISUAL (náhledy, editor mapy). Uzel = Node3D „holder“ + typové části „_…“ + děti scény, takže cesty uzlů
  odpovídají stromu Godotu. **Instance** = kořen vložené scény (sloučená definice: jméno/transformace/skript/exporty
  z instance, typ/vlastnosti/děti ze scény), ochrana proti smyčce a hloubce > 8.
- **Studio C:** typ `Node` (číslo entity), kontextová slova `export` (globální proměnná nastavitelná v inspektoru)
  a `resource` (`resource struct X` = typ resource); jméno struktury jde použít i bez `struct`. Typy resources
  projektu (`scripts/**/*.c|h`) a vestavěné (`Material`) dostane překladač předem (`StudioResourceTypes` →
  prelude), takže `X r = load_resource("…");` funguje v každém skriptu (`S_X.from_dict` + kontrola typu za běhu).
  Nové API: scény a uzly (`scene_instantiate`, `node_*`, `sound_*`, `player_node`) a resources (`load_resource`,
  `res_*`). Události skriptu uzlu: `on_ready`, `on_process`, `on_used`, `on_trigger_enter/exit`, `on_message`,
  `on_exit` (+ globální události).
- **Běh** `StudioSceneRuntime` (v `StudioCHost`): uzly jako entity, jedna přeložená třída skriptu a instance na
  každý uzel (`StudioCScript.clone_instance`), exporty přes generované `_apply_export`, on_ready děti dřív než
  rodič, `node_set_*` mění definici a promítne ji do částí (nebo část přestaví). Skripty připojené k uzlům nejsou
  globální skripty projektu. Scény položené v editoru mapy (`scene:<cesta>`) staví hostitel po chuncích.
- **Resources** `resources/**/*.sres` (`StudioResources`, JSON {type, values}); chybějící pole doplní výchozí
  hodnoty typu.
- **Editor:** záložka Scény (`SceneWorkspace`: soubory, strom s tažením, historie snímků dokumentu;
  `SceneViewport`: orbit, výběr, tažení s přichytáváním; `SceneInspector`: vlastnosti, skript, exporty, resources
  včetně vnořených struktur a polí, náhled materiálu). Vizuální skripty: proměnná *export* a typ `node`; funkce
  s typy, které porty neumí (load_resource), jsou jen v C – grafy používají `res_*`.
Alternativy: scény jako `.tscn` Godotu (nefungují bez editoru Godotu, nejsou data projektu); resource typy
klikané v editoru (uživatel zvolil C struct); Instance jako obal se vloženou scénou pod sebou (jiné než Godot,
cesty o úroveň delší – zamítnuto po testu); prefaby převést na scény (uživatel chce obojí).
Důsledky: logika i obsah hry jsou data projektu (scény, resources, skripty); nový typ uzlu = záznam v
`SceneNodeTypes` + stavba v `SceneBuilder`. Omezení: stav živých scén se neukládá s hrou; přejmenování uzlu
neopraví cesty v exportech; uzly bez fyzikálního pohybu a animací.

## ADR-121: GDScript jako třetí jazyk projektu a úpravy kódu enginu z editoru
Kontext: uživatel chce kromě C programovat přímo v GDScriptu a mít engine „identický, ale rozšířený jako Godot“,
na kterém se bude dál stavět. Rozhodnutí uživatele (dotazy 2026-11-16): GDScript jako třetí jazyk vedle C
a vizuálních skriptů + úpravy kódu samotného enginu v editoru; plný přístup jako v Godotu; typy resources i
v GDScriptu; další etapy po pořadí: (2) signály, skupiny, mapa vstupů, autoloady, (3) F6, horké načítání, živý
strom hry, (4) prázdný oddělený projekt (hlavní scéna + zapínatelné moduly, vlastní kopie definic, nástroj
Nová budova z půdorysu).
Rozhodnutí:
- Skripty `scripts/**/*.gd` se načítají za běhu `ResourceLoader.load` z disku projektu (i mimo res://, relativní
  `preload` funguje, fungují v exportu). Chyby (překlad i běh) zachytává `StudioGdLoader.Capture` (Logger Godotu 4.7)
  se souborem a řádkem → kontrola v editoru při psaní a konzole.
- **Stejné API jako C:** třída `Studio` (generuje `tools/scripting/gen_studio_gd.py` ze studio.h) volá stejné
  implementace `c_*`; Entity/Node parametry přijmou číslo i uzel. Stejná jména událostí (on_start, on_hour…).
- **Globální GD skript** = `extends Node` (uzel pod StudioCHost, jako autoload) nebo objekt; **skript uzlu scény**
  = skutečný skript připojený k holderu uzlu (`set_script` + exporty před vstupem do stromu, takže `_ready` je vidí);
  události uzlu jako metody bez self (`on_used(source)`, `on_trigger_enter(body, trigger)`, `on_message`, `on_exit`).
- **@export** z inspektoru: int, float (+ range), bool, String, Vector3, Color, enum, uzel, typ resource (jméno typu
  z class_name nebo z konstanty `preload` použité jako typ).
- **Typy resources v GDScriptu:** `extends StudioResource` + `@export` → stejný registr jako `resource struct`
  (pole pro inspektor a prelude pro C); `Studio.load_resource` vrátí instanci třídy (GD typ) nebo slovník (C typ).
- **Kód enginu** (res://) v editoru skriptů: strom složek, úpravy a uložení jen ve vývojové verzi
  (`not OS.has_feature("template")`), změna po restartu (tlačítko ↻ Restartovat).
Alternativy: GDScript místo C (uživatel chtěl oba); sandbox GDScriptu zakazováním tříd (není spolehlivý, uživatel
zvolil plný přístup); skript uzlu jako samostatný objekt vedle uzlu (méně jako Godot – zamítnuto, skript je na uzlu);
class_name v projektových skriptech jako globální typy (runtime načtení je neregistruje → preload).
Důsledky: GDScript váže skripty na runtime Godotu – C zůstává přenositelný jazyk. Skripty cizích modů v GDScriptu
mohou vše (riziko jako u Godot modů). Nová funkce API = hlavička + c_* + gen_studio_gd.py.

## ADR-122: Signály, skupiny uzlů, mapa vstupů a autoloady (etapa 2 z ADR-121)
Stav: přijato 2026-11-17.
Kontext: engine má fungovat jako Godot; uživatel chtěl signály a skupiny, mapu vstupů a autoloady pro všechny tři
jazyky.
Rozhodnutí:
- **Signály:** deklarace v C `signal otevreno(int kolik);` (typy int/float/bool/string/vec3/Node), emit
  `node_emit(self, "otevreno", …)`; v GDScriptu běžný `signal`. Vestavěné: Interactable `used`, Trigger
  `body_entered/body_exited`, Sound `finished`. Propojení ukládá scéna (`"connections": [{signal, target (relativní
  cesta), method}]`), za běhu i `node_connect/node_disconnect`. Doručení: C cíl → `method(Node self, …)`, jinak
  háček `on_signal(self, source, signal, value)`; GD cíl → `method(…)` nebo `on_signal(source, signal, value)`.
  Godot/GD signály se předávají přes variadický `_relay(...args)` ve `StudioSceneRuntime`.
- **Skupiny** = skupiny Godotu (`"groups"` v uzlu, sloučené u instancí); API group_count/group_node/group_send,
  node_in_group, node_add_to_group, node_remove_from_group.
- **Mapa vstupů:** manifest `"input"` → InputMap (`ProjectConfig.apply_input`, akce enginu se nepřepisují);
  input_pressed/just_pressed/released, háček `on_input(action, pressed)`.
- **Autoloady:** manifest `"autoloads": [{name, path, enabled}]` v pořadí, skripty i scény .sscn; bez seznamu platí
  výchozí režim (globální jsou všechny nepřipojené skripty). Přístup `Studio.autoload(name)`, `autoload_node`.
Alternativy: signály jen přes zprávy `on_message` (méně jako Godot); vlastní systém skupin (Godot už je má).
Důsledky: přejmenování uzlu nepřepíše cesty v propojeních; nové typy signálů = rozšířit kontrolu v kompilátoru.

## ADR-123: Rozložení editoru projektu jako v Godotu a uzel Svět
Stav: přijato 2026-11-17.
Kontext: editor projektu měl 7 záložek vedle sebe (Mapa, Interiéry, Scény, …). Uživatel chtěl rozložení „co
nejblíž Godotu“ a nástroje mapy jen tehdy, když scéna obsahuje terén/svět; interiéry při práci s budovou.
Rozhodnutí:
- `ProjectEditor` je skořápka jako v Godotu: menu Scéna/Projekt/Ladění/Nápověda, hlavní obrazovky 3D / Skript /
  Vizuální skript (Alt+1…3), ▶ Spustit (F5), ⌂ Hub. Vlevo doky **Scéna** + **Soubory**, vpravo **Inspektor** +
  **Uzel** (`NodeDock`: signály, skupiny), dole **Výstup** (F8), nad obrazovkou záložky otevřených scén.
  `SceneWorkspace` v režimu `docked` jen vytvoří panely, které si skořápka rozmístí.
- **Uzel Svět** (typ `World`, bez vlastností) reprezentuje celý streamovaný svět projektu. Je-li ve scéně, 3D
  obrazovka je vložený `MapEditor` (UI zarovnané do středové plochy) a ostatní uzly scény se v něm zobrazují
  (`build_for_world`, EDITOR build). Bez Světa je 3D obrazovka náhled scény. Hub „Mapa“/„Interiéry“ otevře
  scénu `svet.sscn` (vytvoří ji, pokud chybí).
- Interiérové studio a prefaby se otevírají jako **dočasné obrazovky** (Projekt → …), prefaby zůstávají typem
  souboru. Nastavení projektu je dialog (`ProjectSettingsDialog`: Obecné, Mapa vstupů, Autoloady; později Moduly).
Alternativy: ponechat záložky (nepřehledné, neodpovídá Godotu); svět jako zvláštní obrazovka „Mapa“ (zamítnuto –
uživatel chtěl mapu jen při uzlu ve scéně).
Důsledky: další typy „velkých“ uzlů (Budova) přidávají vlastní nástroje stejně – podle typu ve scéně/výběru.

## ADR-124: 2D editor, UI a 2D uzly scén, dlaždice a plán světa
Stav: přijato 2026-11-17.
Kontext: uživatel chtěl „2D editor jako z Godotu“ – pro UI a HUD, 2D herní uzly, dlaždicové mapy i plán světa,
ve stejných scénách .sscn a plně skriptovatelné (C, GDScript, vizuální, signály).
Rozhodnutí:
- Typ uzlu má **prostor** (`space`: 3d / 2d / ui) a u 2D/UI **třídu Godotu** (`class`). Holder 2D/UI uzlu je
  přímo ta třída (Button, Sprite2D, CharacterBody2D, TileMapLayer…), ne Node3D s částmi – signály Godotu jsou tedy
  signály uzlu a propojení z ADR-122 funguje beze změn. Stavba v `SceneBuilder2D`, 3D zůstává v `SceneBuilder`.
- Dokument se nemění: poloha [x, y, 0], natočení [0, 0, °], měřítko [x, y, 1]. UI má společné vlastnosti kotva,
  velikost, bublina; poloha = odsazení od kotvy (vpravo/dole od okraje, u středu od středu, u roztažené osy okraj).
  V kontejneru je velikost nejmenší velikostí.
- Prostor scény určuje kořen. Editor má obrazovku **2D** (`SceneViewport2D`: SubViewport, mřížka, rámeček
  návrhové obrazovky 1920×1080, výběr podle obálky, tažení v souřadnicích rodiče); 2D a 3D sdílí panel scény
  a dok, otevření scény přepne obrazovku podle kořene.
- Ve hře se 2D/UI scény vytváří ve vrstvě rozhraní `StudioCHost.ui_root()` (CanvasLayer 20, Control přes okno):
  `ui_show(scene)`, autoload scény UI, instance v 3D scéně (Control pod Node3D se kreslí přes obraz). Entita skriptů
  je libovolný Node (`entity_node`); node_* pracují i s Node2D/Control.
- **Dlaždicová mapa**: TileMapLayer, sada z obrázku (atlas po dlaždicích) nebo vestavěná sada 8 barev, kolize celé
  dlaždice; buňky v dokumentu `"tiles": [[x, y, ax + ay·256]]`; štětec v pohledu 2D s paletou.
- **Plán světa** (`WorldPlan2D`): regiony, silnice/železnice/voda (RegionChunkLoader roads.json) a půdorysy budov
  (index BuildingSpec, čtení ve vlákně); v 2D pohledu scény se Světem a v náhledu Minimapy; Minimapa ve hře =
  `SurvivalWorldMap` sledující hráče.
Alternativy: zvláštní formát .sui pro UI (zamítnuto – uživatel chtěl jako Godot); holder Node2D s částmi i pro UI
(signály tlačítek by se musely přeposílat, kontejnery by nefungovaly).
Důsledky: nový 2D/UI typ = řádek v SceneNodeTypes + větev v SceneBuilder2D.apply_prop. Samostatná 2D hra bez 3D
světa přijde s prázdným projektem (etapa 4).

## ADR-125: Načítací okna
Stav: přijato 2026-11-17.
Kontext: přechody mezi hubem, editorem, hrou a mapou trvaly sekundy bez odezvy.
Rozhodnutí: `LoadingScreen` (CanvasLayer 128 pod kořenem stromu, přežije výměnu scény) s nadpisem, krokem
a průběhem (-1 = běžící pruh). `change_scene(tree, path, title)` načte scénu ve vlákně se skutečným průběhem;
cílová scéna okno podrží `hold()` a zavře `end()`, jinak se zavře samo po 4 snímcích. Editor projektu drží okno
do otevření startovní scény; mapa světa ukazuje průběh okolí kamery (StreamReadiness, nejdéle 30 s).
Alternativy: načítací scéna mezi scénami (zbytečný přechod navíc).
Důsledky: nová výměna scény = `LoadingScreen.change_scene` místo `change_scene_to_file`.

## ADR-126: Nástroje stromu scény jako v Godotu (základ) a předávací dokumentace
Stav: přijato 2026-11-17.
Kontext: uživatel chce všechny nástroje Godotu; zbývalo málo kapacity, proto základ + dokumentace pro pokračování
jiným asistentem.
Rozhodnutí: nástroje stromu v samostatné třídě `SceneTreeTools` (editor/scenes) nad `SceneWorkspace` – všechny
změny přes jeho historii (`_push_undo`, `_after_tree_change`). Schránka uzlů je statická (sdílená mezi scénami).
„Uložit větev jako scénu“ nahradí větev uzlem Instance. Plán dalších nástrojů a recepty v `docs/HANDOFF.md`.
Alternativy: rozšiřovat přímo `scene_workspace.gd` (už ~1200 řádků – zamítnuto).
Důsledky: nový nástroj stromu = položka v `SceneTreeTools.Menu` + funkce + zkratka + test.

## ADR-127: Vzhled editoru jako Godot 4
Stav: přijato 2026-11-17.
Kontext: uživatel chce vizuál bližší Godotu.
Rozhodnutí: paleta `MapEditorTheme` je ze statických proměnných; `build_godot()` je dočasně přepne na barvy
výchozího tmavého motivu Godotu 4 a postaví téma se zvýrazněním #70bafa. Používá ho hub, editor projektu
a nástroje vložené do něj (editor mapy s `embedded_top`, interiérové studio s `embedded`) a LoadingScreen.
Alternativy: načíst skutečné téma editoru Godotu (v exportované aplikaci není k dispozici).
Důsledky: další krok vzhledu = ikony (Godot ikony jsou MIT – lze převzít s uvedením licence).

## ADR-128: Dok Soubory jako FileSystem Godotu
Stav: přijato 2026-11-17. Rozhodnutí: dok Soubory čte přímo složku projektu (`res://` = `disk_root`), typ akce
určí přípona a složka (`SceneWorkspace._file_key`: scene:/res:/script:/prefab:/file:). Velká data pipeline jsou
skrytá (HIDDEN_DIRS). Rozbalené složky se pamatují přes obnovení.

## ADR-129: Prázdný projekt a samostatný běh APGE

Stav: přijato 2026-11-17. Výchozí šablona `empty` zapisuje jen manifest. F5 při prvním spuštění vyžádá
hlavní scénu. Běh skládá scénu a autoloady přes `StudioCHost` a `StudioSceneRuntime`.
Společný `LoadingScreen` používá malé samostatné okno, které přežívá výměnu scén.
APGE se spouští z editoru Godotu i z exportu Windows Desktop. Stávající cesta uživatelských dat je zachována kvůli uloženým hrám a nastavení.

## ADR-130: Přesun souboru scény a práce s více větvemi

Stav: přijato 2026-11-17. Přesun .sscn upravuje deklarované instance, hlavní scénu a scénové autoloady v rámci
aktivního projektu. Při chybě zápisu zkusí vrátit změněné dokumenty a původní cestu. Cesty uvnitř kódu a záznamů
mapy zůstávají k ruční úpravě. Oblíbené složky patří do uživatelského nastavení APGE po projektech.
Při výběru větve i jejího potomka operace pracují s větví jako celkem.

## ADR-131: Nativní třídy Godotu v katalogu APGE

Stav: přijato 2026-11-17. Nativní uzel se ukládá s typem `Godot/<třída>` v existujícím formátu .sscn.
Třídy, jednoduché vlastnosti a signály čte ClassDB. Původní identifikátory APGE zůstávají platné.
Soubory přetažené z Průzkumníka se kopírují do projektu. Importované skripty se spustí až po explicitní
vazbě na uzel nebo autoload. Import nativních scén a závislostí je samostatný úkol.

## ADR-132: Nativní zdroje v inspektoru a projektové skupiny

Stav: přijato 2026-11-17. Nativní uzly ukládají v `.sscn` relativní cesty ke zdrojům a řetězce
`NodePath`. Zdroje zůstávají v původním formátu Godotu. Editor upravuje oddělenou pracovní kopii,
ukládá ResourceSaverem, kontroluje konflikt obsahu a po úspěchu aktualizuje cache.
Jména a popisy globálních skupin patří do manifestu projektu, členství uzlů do dokumentů scén.

## ADR-133: Dokumentace jen k enginu APGE
- **Kontext:** Repozitář vznikl jako hra „Benešov Z“; uživatel (2026-11-17) chce dokumentaci jen k enginu.
- **Rozhodnutí:** Dokumenty a záznamy původní hry se mažou. Reálná data Benešova n. Pl. zůstávají jako ukázkový
  projekt `projects/benesov_z/`, geodetický počátek se nemění. Kód hry zatím zůstává (odstranění je samostatný krok).
- **Důsledky:** `ENGINE_REFERENCE.md` a `STUDIO_C_API.md` se generují z kódu, takže herní třídy v nich budou, dokud
  kód nezmizí.

## ADR-134: Značka APGE v prostředcích PE
- **Kontext:** Windows bere ikonu a název aplikace na hlavním panelu z prostředků `.exe` (RT_ICON, RT_VERSION).
- **Rozhodnutí:** Exporty používají vestavěnou úpravu Godotu (`application/modify_resources`, ikona a názvy „APGE“).
  Vývojový `.exe` se neupravuje: pokus o přestavbu `.rsrc` vlastním skriptem (`tools/apge_branding/brand_exe.py`)
  vytvořil nespustitelný soubor, proto byl vrácen originál a skript je označený jako nepoužitelný.
- **Alternativy:** rcedit (jen Windows), úprava pouze `.lnk` (nezmění ikonu běžícího okna ani tooltip).

## ADR-135: Terén ze seedu
- **Kontext:** Uživatel chce kromě terénu z geodat i terén generovaný ze seedu, přidatelný do libovolné 3D scény.
- **Rozhodnutí:** `NoiseTerrainSettings` (FastNoiseLite + tvarování: ostrost, terasy, ostrov) je čistá funkce souřadnic.
  `NoiseTerrainProvider` je `TerrainProvider` pro stávající `ChunkManager`, takže procedurální terén má stejné LOD,
  kolize a streaming. Uzel scény `Terrain` staví `NoiseTerrain` (top_level, streaming kolem aktivní kamery).
  Projekty šablony „flat“ zapisují šum do dlaždic r16, aby fungovaly všechny nástroje editoru mapy.
- **Důsledky:** Nové skripty se mezi sebou načítají přes `preload` (běžící APGE nemusí mít nové `class_name` v cache).
  Vodní plocha šumu je jen vizuální rovina; voda světa z polygonů (WaterLayer) se šablonou zatím nevytváří.

## ADR-136: Živá úprava terénu štětcem
- **Kontext:** Každých 0,15 s se dlaždice četla z disku, přepočítávala v GDScriptu a na hlavním vlákně se stavěla
  kolize Jolt 257 × 257 – záseky stovek ms.
- **Rozhodnutí:** Během tahu nástroj mění výšky načtené dlaždice v paměti (mřížka úprav 1:1 s dlaždicí) a síť se
  staví ve vlákně ze snímku výšek (`ChunkManager.rebuild_mesh_live`). Kolize se po tahu i po obnovení dlaždic
  vypne a `_update_collision` ji staví postupně, jedna za snímek. První provedení kroku historie (`commit_terrain`
  s `live_applied`) dlaždice znovu nečte; zpět/znovu jde celou cestou.
- **Důsledky:** Během tahu kolize (a paprsek štětce) vidí terén před tahem. Dlaždice jiné mřížky používají původní cestu.

## ADR-137: APGE GI – odražené světlo podle US12263404B2
- **Kontext:** Uživatel chce osvětlení v duchu RAGE s maximální rychlostí pro velké světy. Veřejné patenty Rockstaru
  hardwarový ray tracing nepopisují; US12263404B2 (Take-Two) popisuje bounce map a Ambient Mask Volumes.
- **Rozhodnutí:** Volba prostředí „APGE GI“ (dřív pracovně RAGE GI, přejmenováno na přání uživatele). Bounce map
  kreslí ortografická HDR kamera shora do SubViewportu, druhý SubViewport ji rozmaže a materiály čtou rozmazanou
  kopii (žádné čtení textury, do které se právě kreslí). Výška země se počítá ve vlákně z poskytovatelů terénu.
  Globální uniformy `apge_gi_*` v `project.godot`; shader `apge_gi.gdshaderinc` je v `ps1_surface`.
- **Alternativy:** CompositorEffect s výpočetním shaderem (hloubka shora, mipmapy) – přesnější podle patentu, ale
  složitější a bez možnosti ověřit D3D12 v cloudu; zvážit později.
- **Důsledky:** Výška země nezahrnuje střechy; StandardMaterial3D efekt nedostanou. Nová globální uniforma vyžaduje
  záznam v `project.godot` (jinak se shadery PS1 nezkompilují).

## ADR-138: Editor mapy v rozhraní enginu a spouštění bez survivalu
- **Kontext:** Vložený editor mapy měl vlastní menu, levý a pravý panel uvnitř 3D okna – zdvojené doky. Spuštění
  projektů se světem otevíralo původní hlavní menu hry se survivalem.
- **Rozhodnutí:** `MapEditorUI.embedded` – menu (`menu_box`) a panely (`tool_panel`, `browser`, `right_tabs`)
  převezme `ProjectEditor` do hlavní lišty a doků a skrývá je mimo editor mapy. Hlavní menu a survival jen pro
  `GameProject.is_legacy_survival()`; jinak `project_play` s hlavní scénou, uzel Svět ve hře instancuje
  `world/world_runtime.tscn` (dědí náhled světa bez survival uzlů).
- **Důsledky:** `world_runtime.tscn` zatím dědí `tests/scenes/benesov_preview.tscn` (FPS hráč a HUD) – samostatnou
  scénu světa enginu s volitelným hráčem přesunout mimo `tests/` v dalším kroku.

## ADR-139: Ikony editoru ze SVG v kódu
- **Kontext:** Editor používal znaky Unicode jako ikony; soubory SVG by spuštěné APGE bez importu v Godotu nenačetlo.
- **Rozhodnutí:** Ikony jsou řetězce SVG v kódu (`editor/ui/editor_icons.gd`, `map_tool_icons.gd`), za běhu se
  převádějí přes `Image.load_svg_from_string`. Společná funkce `_button` mapuje znak na ikonu, tooltip zůstává.

## ADR-140: APGE AMV – Ambient Mask Volumes
- **Kontext:** Druhá část US12263404B2: zapečená zakrytost oblohy (ambient cube) v objemech, terénní objem promítnutý
  na povrch, vrstvy hrubá (horizont) + jemná u kamery (sonda á 2 m), offline pečení po dlaždicích.
- **Rozhodnutí:** Místo offline pečení se objem počítá za běhu kolem kamery: výšky překážek z paprsků shora
  s rozpočtem na snímek (blízká vrstva) nebo z terénu ve vlákně (vzdálená), ambient cube na GPU ze 2D mapy výšek
  (pochod v 8 směrech) do atlasu 2N × N·8. Vrstva = výška nad zemí (promítnutí jako v patentu). Výsledek → `AO`.
- **Alternativy:** offline pečení celého světa (patent, ~2,4 mld. sond) – pro data celého kraje velké a pomalé;
  zvážit jako volitelné pečení dlaždic do projektu.
- **Důsledky:** Zakrytí vidí jen překážky s kolizí (blízko) a terén (daleko); převisy a interiéry 2,5D mapa nezachytí.

## ADR-141: Čistý svět enginu a jednoduchý hráč
- **Kontext:** Uzel Svět instancoval náhledovou scénu původní hry (prostředí, slunce, PS1, HUD, survival hráč) a ta
  přepisovala nastavení scény. Uživatel chce kontrolu jako v Godotu: nic se nepřidává samo.
- **Rozhodnutí:** `world/world_runtime.tscn` obsahuje jen streamery. Editory mají náhledové světlo a oblohu jako Godot,
  vypnuté, když je má scéna. Hráč je samostatný typ uzlu `Player` (CharacterBody3D + kamera) bez herních systémů.
- **Důsledky:** Scéna bez WorldEnvironment a světla je ve hře tmavá (stejně jako v Godotu). Benešov Z zůstává na
  původních scénách.

## ADR-142: APGE RT – hardwarový ray tracing nablízko
- **Kontext:** Uživatel chce RT s kvalitou podle vzdálenosti pro velké světy. Godot 4.7 má RT v RenderingDevice
  (jen Vulkan); veřejné patenty Rockstaru RT nepopisují.
- **Rozhodnutí:** CompositorEffect po neprůhledné geometrii; scéna jen v okruhu kamery, BLAS jednou na mesh,
  TLAS za snímek; na pixel AO (paprsky podle vzdálenosti) a kontaktní stín ke slunci, ztmavení barvy.
- **Důsledky:** Bez odšumění zrnité; na D3D12/Compatibility vypnuté s hláškou.

## ADR-143: Atmosféra jako modul WorldEnvironment
- **Kontext:** Autor projektu chce nasadit oblohu, osvětlení a mlhu přímo z inspektoru a doladit jednotlivé hodnoty.
- **Rozhodnutí:** WorldEnvironment má volitelnou komponentu se sdíleným shaderem GameDaylight, typovanými předvolbami a přepisy uloženými v dokumentu scény. Běžné vlastnosti Environment se čtou ze zdrojové instance a výsledek se vykresluje z její kopie.
- **Důsledky:** Náhled i hra používají stejné nastavení. Předvolby samostatného modulu mají pevnou denní dobu nebo volitelný opakovaný cyklus. Pohyblivé počasí a kalendář zajišťuje GameDaylight.

## ADR-144: Výškové profily a dvě vrstvy mraků
- **Kontext:** Větší jednotná vrstva dávala podobný tvar všem mrakům a samostínění vytvářelo pruhy u dlouhých paprsků.
- **Rozhodnutí:** Spodní vrstva používá lokální profil základny a vrcholu a plynulé váhy druhů. Horní vrstva má vlastní výškový interval a menší rozpočet. Obě vrstvy skládá stejný atmosférický shader. Dlouhé paprsky postupně přecházejí na hladší aproximaci světla.
- **Důsledky:** Lze porovnat a ladit typy v editoru i ve hře. Pro zakrývání objektů při letu uvnitř mraku bude potřeba průchod s hloubkou podle `CLOUD_RENDERING_DESIGN.md`.

## ADR-145: Make Local instancí a časová akumulace APGE RT
- **Kontext:** Strom scény neuměl rozbalit instanci jako Godot. RT výstup byl i po prostorovém filtru zrnitý, protože málo paprsků na pixel nemělo historii.
- **Rozhodnutí:** `SceneTreeTools.make_local_def` slučuje instanci a kořen scény stejně jako `SceneBuilder._build_node`. RT dostal compute průchod historie: reprojekce přes hloubku a minulou view-projection, odmítnutí podle vzdálenosti od minulé kamery, ořez na okolí 3×3 a klouzavý průměr do N snímků. Historie je per viewport (`RenderSceneBuffersRD`), při změně velikosti se zahodí.
- **Důsledky:** Bez vektorů pohybu objektů může pohyblivý objekt krátce táhnout stín; ořez na okolí to omezuje. UBO má 288 bajtů.

## ADR-146: RT GI, RT odrazy a SSAO detail v APGE RT
- **Kontext:** Uživatel chce barevný přenos světla (policejní majáky na zdi), odrazy na mokrých površích a kombinaci AO.
- **Rozhodnutí:** V raygen 1 difúzní paprsek GI a 1 odrazový paprsek (lesklé povrchy, drsnost z normal_roughness). Záření zásahu se bere z osvětleného obrazu (reprojekce bodu, kontrola hloubky), jinak odhad z oblohy. Historie a filtr i pro GI a odrazy. Forward+ nemá albedo buffer – albedo se odhaduje z barevnosti pixelu. SSAO Godotu s malým poloměrem jako detail.
- **Důsledky:** Zásahy mimo obraz nemají přesné světlo; kovovost není známa (Fresnel dielektrika). Plné řešení vyžaduje G-buffer (vlastní pipeline).

## ADR-147: Mraky z 3D šumu, mlžné banky, denní doba × počasí, stíny mimo Benešov
- **Kontext:** Reference RDR2/MSFS/GTA VI: ostré kupy, tmavé spodky, mlha mezi budovami, oddělené počasí a čas; uživatel neviděl dynamické stíny.
- **Rozhodnutí:** Předpočítaný dlaždicový Perlin-Worley/Worley šum (.bin, export filtr), hustota a osvětlení podle Nubis/Hillaire/Wrenninge v existujícím sky shaderu. Mlžné banky přes FogVolume + fog shader. Předvolby denní doby a počasí jako slovníky přepisující svou skupinu polí profilu. Herní nastavení stínů z `Settings` jen pro Benešov Z.
- **Důsledky:** Mraky v sky shaderu nejsou před geometrií (let nad mraky) – další krok compute průchod s hloubkou.

## ADR-148: Fyzikální atmosféra a plán render pipeline
- **Kontext:** Uživatel chce reálnou atmosféru reagující na slunce a realistické slunce; dále vlastní render pipeline.
- **Rozhodnutí:** Jednonásobný rozptyl (Rayleigh, Mie Cornette-Shanks, ozon) s pochodem paprsku přímo v sky shaderu (plné rozlišení i radiance cubemap) + aproximace vícenásobného rozptylu. CPU port pro světlo scény. Automatická expozice CameraAttributesPractical, pokud ji uživatel nemá. Pipeline podle `docs/RENDER_PIPELINE_PLAN.md`: nejdřív průchody nad Forward+, vlastní G-buffer až po rozhodnutí uživatele.
- **Důsledky:** Bez LUT tabulek je obloha dražší (20×6 vzorků na pixel oblohy); při potřebě přejít na transmittance/sky-view LUT (Hillaire 2020).

## ADR-149: Mraky a opar před geometrií, kaluže, lokální počasí
- **Kontext:** Nad mraky byl vidět terén (mraky jen v oblohovém shaderu za scénou); uživatel chce realističtější atmosféru, kaluže a lokální počasí.
- **Rozhodnutí:** Pochod mraků vyčleněn do `cloud_march.gdshaderinc`; celoobrazovkový průhledný průchod s hloubkou scény ho volá s maximální vzdáleností = povrch a přidává fyzikální leteckou perspektivu. Pixely pod mraky bez fyzikální oblohy se zahodí. Lokální počasí podle Taylorovy hypotézy (zamrzlé pole unášené větrem) nad stávajícími frontami + šum přeháněk; mapa 32×32 obnovovaná po 2 s.
- **Důsledky:** Plné rozlišení překryvu stojí čas nad mraky; další krok compute v polovičním rozlišení (RENDER_PIPELINE_PLAN). Propustnost vzduchu je šedá (průměr kanálů) kvůli míchání s alfou.

## ADR-150: Bouřkové věže, blesky a noční obloha
- **Rozhodnutí:** Věže jako lokální rozšíření výšky vrstvy (maska z šumu + bouřka z mapy počasí), pochod se prodlouží a zhustí jen když jsou věže možné. Blesk = uzel s procedurální stuhou, krátkým směrovým světlem a parametrem `lightning_flash` pro mraky. Noc = stejná fyzikální obloha se směrem Měsíce a měřítkem 0,015, bez slunečního disku.
- **Důsledky:** Při věžích dražší pochod mraků (až 128 kroků). Poloha Měsíce zatím přibližná (proti slunci), ne z LunarPosition.

## ADR-151: Déšť s kolizemi, živá voda a vítr ve scéně
- **Rozhodnutí:** GPU částice s kolizí výškovým polem (GPUParticlesCollisionHeightField3D sledující kameru) a sub-emitorem odstřiku; kapka jako lámající průhledný billboard. Vlny jako Gerstnerovy funkce vyhodnocené ve vrcholu i v pixelu (normála i na hrubé síti). Vítr z atmosféry jen tam, kde ho neřídí herní počasí.
- **Důsledky:** Kolize deště jen do 30 m kolem kamery (velikost pole); odstřik je drobný a jemný.

## ADR-152: Optika vody, kaustiky a pohled pod vodou
- **Rozhodnutí:** Optika vody jako parametry materiálu (absorpce po kanálech, rozptyl, zákal) sdílené s efektem pod vodou; kaustiky jako průchod kompozitoru po neprůhledné geometrii (aby je voda lámala), pod vodou celoobrazovkový průhledný průchod s paprsky a Snellovým oknem. RT odrazy pod hladinou zatím ne (voda nemá normal_roughness v G-bufferu) – odraz dna screen-space pochodem.
- **Důsledky:** Jedna hladina na kameru (nejbližší voda ze skupiny); Benešov potřebuje zapojit WaterLayer do skupiny.

## ADR-154: Nanite-like LOD a culling – úroveň 1 v GDScriptu
- **Rozhodnutí:** Nejdřív systém nad existujícím Godotem: generate_lods (meshoptimizer) pro všechny sítě, výběr LOD podle chyby v pixelech, visibility range z velikosti na obrazovce, ArrayOccluder3D z nejhrubšího LOD. Volitelný uzel AutoLod (kontrola jako v Godotu). Úroveň 2 se shluky a GPU cullingem jako C++ modul vlastního buildu.
- **Důsledky:** LOD po celých objektech (ne po shlucích) – u obřích sítí (terén, velké budovy) méně účinné; okludery z dynamických objektů se nevytváří jen podle rodiče (RigidBody/CharacterBody).

## ADR-155: APGE jako vlastní build Godotu
- **Kontext:** Editor APGE je GDScript kopie editoru Godotu – nikdy nebude mít všechny funkce. Uživatel chce samostatný engine se všemi funkcemi Godotu a C++ rozšířeními.
- **Rozhodnutí:** APGE se staví ze zdrojů Godot 4.7.2-stable (zdroje v `engine/godot`, mimo git a mimo import přes `.gdignore`), vlastní C++ moduly v `engine/modules/apge_*`, branding ve skriptu sestavení. Nástroje APGE se postupně převedou na pluginy skutečného editoru; duplicitní GDScript kopie editoru zaniknou.
- **Důsledky:** Sestavení na PC uživatele (MSVC, 20–40 min). Export her potřebuje vlastní exportní šablony (target=template_release).

## ADR-156: Nástroje APGE jako plugin skutečného editoru
- **Rozhodnutí:** Funkce APGE se do editoru Godot dostávají jako `addons/apge` (EditorPlugin + @tool uzly). APGEEnvironment je adaptér: pole ze SceneNodeTypes (jediný zdroj pravdy) publikuje přes `_get_property_list` a aplikuje stejnou cestou jako editor APGE – žádná duplicita logiky. Další na řadě: editor mapy / terénu jako hlavní obrazovka pluginu, import geodat jako dok.

## ADR-157: Interaktivní vlny jako simulace výškového pole
- **Rozhodnutí:** Vlnová rovnice v canvas shaderu na dvou střídaných SubViewportech (bez compute, funguje i na D3D12/Compatibility), oblast sleduje kameru, interakce přes skupinu `apge_water_interactor`. Do budoucna compute shader v pipeline APGE (víc rozlišení, obtékání překážek).

## ADR-158: Plynulé mraky a přednost autorova Environment
- **Rozhodnutí:** Vše, co hýbe mraky, se nastavuje každý snímek (analytický posun, prolínání dvou map počasí počítaných ve vlákně, vyhlazené pokrytí). Jitter vzorků v prostoru obrazovky. APGE atmosféra respektuje vlastnosti Environment, které autor změnil oproti výchozím hodnotám Godotu.
- **Důsledky:** Starší soubory Environment s nevýchozími hodnotami (např. tonemap Filmic) teď ovlivní vzhled i se zapnutou atmosférou.

## ADR-159: PBR materiály jako knihovna se dvěma balenými mapami
- **Rozhodnutí:** Každý materiál = dvě RGBA mapy (barva + výška, normála + drsnost + AO), normála v konvenci OpenGL. Terén skládá pole textur a mísí třídy podle výšky; povrchy sítí bez tečen dostanou rámec normály z derivací. Mapy se čtou za běhu (Image.load_from_file) jako dosavadní PS1 textury, protože hra běží i bez editoru a importu. PS1 vzhled zůstává jako volba (video/pbr_textures).
- **Důsledky:** ~12 vrstev terénu × 2 mapy × 1024² RGBA8 ≈ 130 MB VRAM (bez komprese); export potřebuje import do komprimovaných polí (TODO phase-3). Nové třídy bez class_name (cache tříd v .godot se bez editoru neobnoví).

## ADR-160: Načítání externích změn souborů v editoru projektu
- **Rozhodnutí:** Jako Godot: kontrola časů změn při návratu do okna a periodicky (1,5 s), bez nativních notifikací souborového systému. Znovu se načítá to, co je otevřené; neuložené úpravy v editoru vyhrávají. Kód enginu (res://) se za běhu nepřenačítá – vyžaduje restart (u vlastního buildu půjde přes editor Godotu).

## ADR-161: RT světlo v interiérech bez G-bufferu
- **Rozhodnutí:** Forward+ nedává albedo ani rozdělení přímého a ambientního světla. Proto: (1) lampy jako seznam světel v RT GI pro zásahy mimo obraz, (2) zakrytí oblohy z odraženého paprsku GI a odečet odhadnutého ambientu oblohy v uzavřených prostorech, (3) albedo z barevnosti pixelu. PS1 interiéry se s RT vzdají náhradního denního světla.
- **Důsledky:** Odečet ambientu je odhad – u lampou osvětlených stěn může ztlumit kousek světla (síla nastavitelná). Plné řešení: vlastní G-buffer v buildu APGE (C++).

## ADR-162: Optika kamery jako komponenta pod Camera3D
- **Rozhodnutí:** DOF a adaptace přes CameraAttributesPractical (odvozené z prostředí, stejná citlivost), lens flare a oslnění jako celoobrazovkový průchod s hloubkou; oslnění řízené na CPU (rozdíl jasu zdroje a adaptace oka). Hranice ostrosti zkracuje dosah RT a GI.

## ADR-163: Slunce podle zákalu z počasí
- **Rozhodnutí:** Zákal = profil + vlhkost, déšť a mlha; z něj fyzikální propustnost (barva světla, disk), aureola a záře v tenké oblačnosti.

## ADR-164: Bahno a sníh podle patentu RDR2 (trail mapa) a bahno na postavách
- **Rozhodnutí:** Jedna trail mapa kolem kamery (SubViewport ping-pong, simulace v canvas shaderu jednou za vykreslený snímek), tečení jako rozmazání, parallax v terénu místo teselace (Godot 4 ji nemá). Měkkost a mokro rozhoduje terénní shader (třída povrchu × ground_wetness), razí se všude. Bahno na postavách jako maska podle výšky od chodidel v instance uniform (bez render targetu na postavu – levné i pro desítky zombie).
- **Důsledky:** Otisky zatím jen v okolí kamery (40 m) a ze záznamů; hluboký sníh bez skutečného posunu geometrie; stav se neukládá.

## ADR-165: Nanite úroveň 1,5 (shluky v GDScriptu) a měření na PC
- **Rozhodnutí:** Před C++ (shluky ~128 trojúhelníků, DAG, GPU culling) prostorové shluky po 24 m v GDScriptu – využijí stávající LOD a occlusion culling Godotu po částech. Optimalizace řídit měřením na PC uživatele (benchmark se zapínáním systémů), ne odhadem.

## ADR-166: Okludery APGE LOD jen nízkopolygonové
- **Kontext:** Benchmark na RTX 3060: po zapnutí APGE LOD vzrostl render CPU z 1,9 na 8,1 ms při nezměněném GPU čase. Okludery se tvořily i z terénních chunků (limit byl 200 k vrcholů); occlusion culling Godotu je rasterizuje na CPU každý snímek.
- **Rozhodnutí:** Okluder nejvýše `occluder_max_triangles` = 3000 trojúhelníků (z nejhrubšího LOD), jinak se nevytvoří. Benchmark rozdělit na 8a/8b/8c, aby šel podíl LOD, okluderů a occlusion cullingu změřit zvlášť.
- **Důsledek:** Terén a husté sítě nebudou okludovat; budovy a skály s jednoduchým LOD ano. Ověřit druhým během benchmarku.

## ADR-167: Velikost shluků podle počtu trojúhelníků
- **Kontext:** Druhý benchmark (8a/8b/8c) ukázal, že render CPU nezvyšují okludery (vypnutý occlusion culling ušetřil jen 0,7 ms), ale 1089 shluků z 9 sítí terénu (pevná buňka 24 m).
- **Rozhodnutí:** Buňka shluku = max(`cluster_size_m`, √(půdorys / n)), kde n = trojúhelníky / `cluster_target_triangles` (8192), nejvýš `cluster_max_per_mesh` (16). Strop okluderu 3000 trojúhelníků (ADR-166) zůstává.
- **Důsledek:** 109 shluků, render CPU 7,45 → 2,85 ms, 72 → 116 fps na RTX 3060. Shluky jsou hrubší než v Nanite; jemnější dělení až s GPU cullingem v C++.

## ADR-168: Levnější post-procesy podle měření (SSR, glow, upscaler)
- **Kontext:** Ablace v benchmarku: GPU čas je dán počtem pixelů a post-procesy, ne geometrií. SSR ~0,9 ms, DOF ~0,7, glow ~0,5.
- **Rozhodnutí:** SSR vypnout, když APGE RT počítá odrazy (zálohovat a po vypnutí RT vrátit; kontrola při každém skenu RT, protože atmosféra SSR znovu zapíná). SSR nejvýš 40 kroků. Glow upscale lineární (projektové nastavení). Nastavení `video/upscaler` pro render_scale < 1: FSR 1 výchozí, FSR 2 volitelně, PS1 režim a Compatibility vždy bilineárně.
- **Důsledek:** S RT o 0,9 ms GPU méně (140 → 164 fps v benchmarku). DOF zůstává (0,7 ms je cena za požadovaný vzhled).

## ADR-169: Vzhled stop v bahně a sněhu jako sdílený include
- **Rozhodnutí:** Vzhled stop (bahno místo trávy, voda v kolejích, stlačený sníh, třpyt) v jednom `apge_ground_fx.gdshaderinc` pro oba terénní shadery. Otisky nohou jako dvě kapsle (pata, špička), profil s rovným dnem.
- **Důvod:** Stopy na trávě dřív vypadaly jako posunutá textura trávy; RDR2 ukazuje odhalenou hlínu, mokro a vodu.

## ADR-170: Objemový sníh – síť kolem kamery na výšce z kolize
- **Kontext:** Patent Take-Two US 11,534,688 popisuje pro hluboký sníh teselaci terénu podle trail mapy; Godot nemá teselační shadery.
- **Rozhodnutí:** Samostatná hustá síť kolem kamery (vertex shader), výška země z paprsků do statické kolize (dopočet jen nových řádků, rozpočet paprsků na snímek). Snímání výšky kamerou shora do SubViewportu zamítnuto: na lavapipe zamrzalo a potřebovalo vlastní vrstvu terénu. Screen-space SSS vypnuto (na lavapipe zamrzá, drahé) – průsvit přes BACKLIGHT. Modul řídí počasí přes globály, hra i scéna jen nastavují hodnoty a volají ensure().
- **Důsledek:** Sníh se boří i na kamenech, střechách a cestách s kolizí; bez kolize (vzdálené chunky) není objemový sníh, zůstává sníh z textury.

## ADR-171: Reliéf PBR povrchů – POM s posunem hloubky místo teselace
- **Kontext:** Crimson Desert (BlackSpace) podle rozborů používá na dlaždicových materiálech silhouette POM, jehož výsledek je i v depth bufferu, a místy displacement; RAGE (GTA VI) staví na RT GI a hybridních odrazech, RDR2 na vrstvách mokra/špíny. Godot nemá teselační shadery.
- **Rozhodnutí:** POM v pixel shaderu s posunem DEPTH, stín reliéfu v light() (vlastní Burley + GGX shodné s Godotem), dutiny z výšky (AO, špína, voda, mech). Hloubka podle druhu materiálu, mizí do 30 m. Siluety hran (SPOM s ořezem UV) zatím ne – sítě nemají ohraničené UV.
- **Důsledek:** Zápis DEPTH vypíná early-z u PBR povrchů (dražší fragment); u vzdálených povrchů se POM nepočítá. Ověřit benchmarkem na PC.

## ADR-172: 3D skeny – zpracování za běhu do cache a streamování
- **Kontext:** Hra běží bez editoru, takže nové GLB nikdo neimportuje; skeny mají miliony trojúhelníků a 8K textury.
- **Rozhodnutí:** Vlastní zpracování přes GLTFDocument (jednou, pak cache v `.apge_cache`, Godot tečkové složky neimportuje): LOD z ImporterMesh, základ z první úrovně detailu pod rozpočtem, stínová síť a kolize z nejhrubší úrovně, komprese textur do VRAM. Streamer načítá ve vláknech jen v okruhu a hlídá strop trojúhelníků. APGE LOD skeny přeskočí (meta apge_lod_skip), viditelnost nastaví streamer.
- **Důsledek:** První načtení nového skenu trvá sekundy (ve vlákně); předzpracování `tools/process_scans.bat`. Skutečné Nanite (shluky ~128 trojúhelníků, GPU culling) zůstává pro C++ modul.

## ADR-173: Objemová mlha – dohlednost jako hlavní parametr počasí
- **Kontext:** RDR2/GTA VI kombinují froxelovou objemovou mlhu (světla, stíny, paprsky) blízko a analytickou mlhu daleko; počasí mění hustotu a výšku. Homogenní mlha Godotu nemá výšku ani nehomogenitu a nesedí s dohledností.
- **Rozhodnutí:** Hustotu nese FogVolume se shaderem (útlum z meteorologické dohlednosti, výškový úbytek, přízemní mlha), globální hustota volumetrické mlhy 0. Za froxely hloubková mlha (fog_mode DEPTH, fog_density = strop neprůhlednosti 1,0) do vzdálenosti délka + 1,2 × dohlednost. Předvolby počasí mají dohlednost v metrech.
- **Důsledek:** `Environment.fog_density` už neznamená exponenciální hustotu, když je mlha APGE zapnutá (testy čtou dohlednost z ApgeFog.current.last). S fyzikální oblohou se hloubková mlha zapne až pod 15 km dohlednosti.

## ADR-174: APGE = jedna aplikace (editor Godotu + nástroje APGE)
- **Kontext:** Uživatel chce, aby Godot nebyl samostatná aplikace vedle APGE. Sestavení přes MSVC blokuje UAC.
- **Rozhodnutí:** Všechny funkce Godotu má APGE tím, že je to vlastní build editoru Godotu 4.7.2 (C++ moduly APGE, branding). Nástroje APGE jsou v editoru jako hlavní obrazovka pluginu „APGE“ a běží uvnitř editoru (vložená karta Hra). Spuštění bez argumentů vedle projektu otevře editor (patch main.cpp); spuštění s argumenty (scéna, testy, hra z editoru) zůstává beze změny. Build se dělá křížově z Linuxu (mingw-w64), bez Visual Studia.
- **Další kroky:** dokončit build a nahradit APGE.exe (se zálohou); převést herní editory APGE (mapa, interiéry) na @tool pluginy postupně, aby šly upravovat přímo ve 3D pohledu editoru; C++ části (Nanite úroveň 2, teselace sněhu) do modulů.

## ADR-175: Dočasné vyhlazování jako zdroj kvality mraků
- **Kontext:** Mraky se počítají v polovičním rozlišení s posunem vzorků po pixelech; bez skládání snímků zůstává zrno nebo vrstevnice u obzoru. RAGE/RDR2 i UE skládají mraky v čase.
- **Rozhodnutí:** Zapnout TAA Godotu (nastavení `video/taa`, výchozí ano) a při něm měnit posun vzorků každý snímek (zlatý řez, cyklus 64). Bez TAA posun stálý. Vlastní reprojekce mraků zatím ne (TAA Godotu sky zahrnuje).
- **Důsledek:** Jemné rozmazání pohybu (TAA), ~0,3 ms GPU. Zrno mraků a mlhy pryč.

## ADR-176: Bahno na autech jako překryvná vrstva
- **Rozhodnutí:** Auta mají StandardMaterial3D (lak z Exterior), proto bahno jako material_overlay se stejnými instance uniform jako u postav (mud_soiling); měkkost podle kontaktu kol (terénní chunk / skupina apge_soft_ground), ne podle kroků.
- **Důsledek:** Jeden sdílený materiál pro všechna auta, hodnoty po instancích; overlay přidá jeden průchod na mesh auta (jen tam, kde je bahno – jinde discard).

## ADR-177: APGE se spouští do rozcestníku projektů
- **Kontext:** Uživatel chce po spuštění enginu rovnou výběr projektů a vlastní editor APGE (ne editor Godotu, kde by projekt vybíral až po spuštění hry).
- **Rozhodnutí:** Zrušit výchozí otevření editoru Godotu (ADR-174) – bez argumentů běží hlavní scéna projektu enginu (rozcestník) a z něj editor APGE; editor Godotu s pluginem APGE je doplněk (tlačítko „Otevřít v Godotu“, `--editor`).

## ADR-178: Integrace enginu APGE do editoru Godotu po fázích
- **Kontext:** Uživatel chce všechny funkce svého enginu přímo v editoru Godotu (vlastní build). Editor APGE (mapa, interiéry, scény, skripty C a vizuální) je běhová aplikace s desítkami ne-@tool skriptů – v editoru Godotu by se nespustily.
- **Rozhodnutí:** Fáze 1 (hotovo): nástroje APGE běží vložené v editoru Godotu (karta Hra, celá plocha) a spouští se z hlavní obrazovky APGE pro konkrétní projekt. Fáze 2: nativní nástroje ve 3D pohledu Godotu (_forward_3d_gui_input) – kreslení terénu, silnic, umísťování budov a objektů na APGEMapPreview, ukládání do vrstev úprav projektu. Fáze 3: inspektor uzlů APGE místo vlastního, scény APGE (.sscn) jako import do .tscn, skripty C a vizuální jako editory v Godotu. Fáze 4: rozcestník jako náhrada správce projektů Godotu v C++ (vlastní build).
- **Důsledek:** Jeden exe, jedno okno; nástroje APGE zatím běží jako vložený proces (vlastní UI), nativní přepis postupně.

## ADR-179: Start enginu = rozcestník, editor = editor Godotu s APGE
- **Rozhodnutí:** APGE_vlastni.exe bez argumentů → rozcestník projektů (hlavní scéna); výběr / vytvoření projektu a „Otevřít editor“ → nový proces editoru Godotu nad enginem s pluginem APGE, projekt se předá souborem v user:// (sdílený mezi hrou a editorem enginu). Hra a nástroje APGE se z editoru spouští vložené (ADR-178).

## ADR-180: Spolehlivé předání projektu spuštěné hře a dok Soubory jen se soubory hry
- **Problém:** ▶ Hrát (rozcestník i obrazovka APGE v editoru) otevřelo nové okno znovu s rozcestníkem – restart / spuštění z editoru u vlastního buildu ztrácelo argumenty `--project`/`--open`.
- **Řešení:** žádost o otevření `user://apge_open_request.json` ({project, open, time}, platnost 60 s, spotřebuje se při prvním čtení, v editoru se nečte). `ProjectManager.cmdline_value` ji použije, když argumenty chybí. `restart_into` spouští novou instanci výslovně s `--path <engine>` (záloha: restart Godotu).
- **Dok Soubory:** `addons/apge/apge_files_filter.gd` skrývá ve stromu doku vše kromě `res://projects/<aktivní projekt>/` (soubory enginu se nepřesouvají – jen se nezobrazují). Přepínač „Soubory enginu“ na obrazovce APGE = nastavení `apge/editor/show_engine_files`.
- **Doplněk:** editor Godotu bere argumenty spuštění z dialogu „Spustit instance“, který se obnoví až odloženým signálem
  `settings_changed` → `_with_args` čeká 2 snímky před `play_main_scene`. Změny pluginu se projeví až po restartu editoru.
- **Play Godotu (▶ / F5):** `plugin._build()` před spuštěním zapíše žádost {aktivní projekt, play}, pokud nečeká čerstvá
  (<5 s) žádost z tlačítek APGE – hlavní scéna (rozcestník) pak rovnou spustí hru aktivního projektu.

## ADR-181: Projekt v enginu jako v Godotu – hlavní scéna a uzly APGE
- **Tok:** start enginu → rozcestník (výběr / nový projekt) → editor Godotu s projektem (ADR-179) → ▶ Play / F5 spustí
  hlavní scénu projektu. Hlavní scéna je v `project.json` („main_scene“): scéna Godotu `.tscn` (vůči složce projektu nebo
  res://…) nebo scéna APGE `.sscn`. Rozcestník ve hře `.tscn` načte přímo (`_main_tscn`).
- **Bez hlavní scény:** plugin pozná stisk ▶ Play (vlastní handler zařazený před vestavěný na tlačítku s tooltipem
  „Run the project's main scene.“), `_build()` spuštění zruší a otevře okno „Hlavní scéna“ (scény projektu + Vybrat jiný
  soubor…). Změna na obrazovce APGE („Hlavní scéna (▶ Play): … Změnit…“). Kód: `addons/apge/apge_main_scene.gd`.
- **Uzly:** v „Přidat uzel“ navíc APGEWorld, APGEZombieSpawner, APGEMarker, APGEInteractable, APGETrigger (obal
  `apge_typed_node.gd` nad SceneNodeTypes) a systémy APGEFog, APGESnowVolume, APGEScanStreamer, APGETrailMap. Streamery světa
  (ChunkManager, BuildingStreamer, RoadStreamer, WaterLayer, Vegetation/Grass/Shrub/Prop/LandmarkStreamer…) mají class_name,
  takže v nabídce jsou samy. Atmosféra, RT a optika kamery zůstávají jako sekce APGEEnvironment / kamery (samostatně
  potřebují kontext). Známé: všechny uzly naráz v headless testu padají až při ukončení procesu (jednotlivě OK).
- **Další fáze (pořadí):** editor mapy nativně ve 3D pohledu (silnice, budovy, voda, malování povrchu), studio interiérů
  a prefaby jako doky, editor skriptů C / vizuálních v editoru Godotu, převod .sscn ↔ .tscn, rozcestník v C++ místo
  project manageru.

## ADR-182: Budovy v APGEMapPreview (editor mapy ve 3D pohledu Godotu)
- Náhled načte budovy chunků v okruhu (`data/processed/buildings/index.json`) jako bloky podle půdorysu a `height_m`
  (`_Svet/_Budovy/Budova_<id>`, vybratelné, posun a natočení gizmy Godotu). Pivot = `pivot` záznamu, jinak těžiště půdorysu.
- „Uložit úpravy“ zapíše `data/edits/<vrstva>/buildings.json` ve formátu editoru APGE ({dx, dz, dy, yaw, pivot});
  budova vrácená na místo záznam ztratí, nezobrazené budovy zůstanou. Hra (MapEdits.apply_building_move) je načte beze změny.
- Mazání budov zatím ne (smazání uzlu se neuloží). Test `tests/tools/apge_map_preview_buildings_tests` 8/8.

## ADR-183: Mazání budov a silnice v APGEMapPreview
- Smazání uzlu budovy + Uložit = odebrání `{building: id, at: pivot}` v `chunks/<x>_<z>.json` vrstvy (apge_edit_layer_io
  drží odebrání v paměti: `removals`, `add_removal`, `is_building_removed`). Odebrané budovy se v náhledu nenačtou.
- Silnice: data `data/processed/roads/roads.json` + vlastní linie vrstvy (`roads.json`) jako pásy (`_Silnice/…`, vybratelné).
  Smazaný uzel silnice z dat → klíč (MapEdits.road_key) do „removed“, vlastní → pryč z „lines“. Nástroj lišty „Silnice“:
  levé = bod, pravé / Enter = dokončit (typ a šířka z lišty), Esc = zrušit. Test `apge_map_preview_buildings_tests` 15/15.
- **Voda:** plochy z `data/processed/water/water_areas.json` + vlastní (`water.json` vrstvy, {uid, points [[x, hladina, z]]})
  jako průhledné plochy (`_Voda/…`). Smazání → klíč (MapEdits.water_key) do „removed“ / pryč z „areas“. Nástroj „Voda“:
  obkreslení kliky, pravé / Enter = dokončit (hladina = nejnižší bod), Esc = zrušit. Test 17/17.

## ADR-184: Malování povrchu v APGEMapPreview
- apge_edit_layer_io: `paint` (Vector2i → Image L8 128², 2 m/px, 255 = beze změny), `paint_image`, `mark_paint_dirty`,
  ukládá `paint/<x>_<z>.png` (formát MapEditLayer). Náhled: dlaždice mají UV a shader `apge_map_preview_terrain.gdshader`
  (barva z vrcholů + malba obarvená paletou tříd SURFACES = třídy paint_texture_tool).
- Nástroj lišty „Malovat“ (povrch z nabídky, „Gumovat“ = vrátit původní), štětec s poloměrem lišty. Test 21/21.

## ADR-185: Úprava bodů silnic v APGEMapPreview
- Výběr silnice (plugin: selection_changed) → `edit_road`: úchyty `Marker3D` „Bod_i“ pod uzlem silnice (vlastník = scéna,
  při uložení scény se odpojí). Posun úchytu gizmem → `_process` přepíše body linie a přestaví pás (`apge_road_dirty`).
- Uložení: silnice z dat → klíč do „removed“ + nová vlastní linie (uid) s upravenými body; vlastní → nové body v „lines“.
  Jiný výběr úchyty skryje. Test 23/23.

## ADR-186: Scény APGE (.sscn) v editoru Godotu
- `addons/apge/scene/apge_sscn.gd`: `to_tree` / `to_doc`, `convert_to_tscn`, `save_back`. Uzly APGE 3D → obecný obal
  `apge_scene_node.gd` (`apge_type` + `values`, náhled SceneBuilder); „Godot/<Třída>“ → nativní třída s vlastnostmi
  (zdroje relativně k projektu); 2D/UI uzly APGE → jejich třída Godotu. Skript APGE, proměnné, spojení, vlastnosti apge_*
  a nepřevoditelné vlastnosti → meta `apge_keep`, při převodu zpět beze změny. Části postavené obalem (bez vlastníka) se neukládají.
- Obrazovka APGE: „Scény APGE (.sscn)“ → tlačítko otevře `scenes/x.tscn` vedle `x.sscn` v editoru; plugin na `scene_saved`
  zapíše scénu zpět do `.sscn` (kořen nese meta `apge_sscn`, `apge_project`). Projekt mimo res:// nejde (Godot neotevře).
- Test `tests/tools/apge_sscn_tests` 7/7 (všechny .sscn v projects + umělá scéna: APGE uzly, Camera3D, vnoření, skript, spojení, UI).

## ADR-187: Skripty Studio C v editoru Godotu
- Překladač Studio C (lexer, parser, compiler, API, hlavička, highlighter) má `@tool` – běží i v editoru Godotu
  (ve hře beze změny). Pozor: ne-@tool skripty v editoru nevytvoří instance a jejich static var nejsou
  inicializované (ProjectManager._mutex = null) → v editoru nevolat ProjectManager / StudioResourceTypes.structs().
- Plugin: „c“ do editor setting `docs/filesystem/textfile_extensions` (soubory .c se otevírají ve skriptovém editoru
  Godotu), zvýraznění „Studio C“ (`addons/apge/scripting/apge_studio_c_syntax.gd`, EditorSyntaxHighlighter),
  dok „APGE Skripty“ (`apge_scripts_dock.gd`): seznam scripts/*.c aktivního projektu, po uložení překlad, chyby a varování
  (dvojklik = soubor na řádku, chyby i do Výstupu), „Nový skript“. Typy resources počítá dok sám (`build_prelude`).
- Studio interiérů / prefaby nativně: odloženo – jejich kód (≈3 300 řádků + generátory světa) není @tool a v editoru
  by neběžel; zůstávají jako nástroje vložené do okna editoru (obrazovka APGE).

## ADR-188: POM terénu a proud řek pro hráče
- `terrain_pom()` v apge_pbr.gdshaderinc: posun čtení textur terénu po paprsku pohledu do výšky dominantní vrstvy
  (alfa pbr_albedo), 6–16 kroků, hloubka `terrain_pom_depth_m` = 0,035 m, do `terrain_pom_fade_m` = 22 m, jen na rovinách,
  bez sněhu a mimo stopy (tam posouvá trail_parallax). Bez zápisu hloubky (levné). Napojeno v terrain.gdshader (vrstva
  podle mapy využití) i noise_terrain.gdshader (tráva / suchá / písek). Ověřeno náhledem lavapipe (mudlab, před/po).
- Proud řek: `WaterLayer.current_at()` – směr z WaterFlowField (osa toku), síla CURRENT_SPEED_M_S = 0,9 m/s podle hloubky
  (po kotníky 20 %, od ~1 m plná), stojatá voda nic. Hráč ve vodě: `water_current` se přičte k cílové rychlosti.
  Test `water_current_tests` 4/4, survival 453/0.

## ADR-189: Štětec objektů a ploty v APGEMapPreview
- `scatter()` (hustota kusů / 100 m², rozestup, náhodné otočení a měřítko 0,85–1,15, dosednutí podle AABB modelu),
  `erase_objects()` (Ctrl+tažení), `finish_fence()` (díly natažené na celé úseky, natočené podél, usazené na terén,
  volitelný sloupek v lomech, společná „group“ jako fence_tool). `place_object` má měřítko a skupinu, `asset_aabb` s cache.
- Lišta: „Rozsypat“ (modely vybrané v Souborovém systému, hustota, rozestup; ~8 dávek/s), „Plot“ (body jako Silnice,
  1. model = díl, 2. = sloupek). Test 30/30.

## ADR-190: Loot budov v inspektoru a odebrání procedurálních objektů v APGEMapPreview
- Budovy náhledu mají skript `addons/apge/map/apge_map_building.gd`: v Inspektoru „Loot“ (režim default / empty / table /
  multiplier, tabulka z data/definitions/loot/tables.json, násobek, vlastní předměty [{id, count, chance, container}]).
  „Uložit úpravy“ → `loot.json` vrstvy (prázdný výchozí záznam se maže, nezobrazené budovy zůstávají).
- Nástroj „Odebrat“: klik = odebrání `{kinds, at, r}` (druh z nabídky, [] = vše) ve všech dotčených chuncích
  (io.removal_chunks / add_removal / erase_removal / object_removals). Odebrání se ukazují jako červené kruhy `_Odebrani/…`;
  smazání kruhu + Uložit odebrání zruší. Test 35/35.

## ADR-191: Vizuální skripty v editoru Godotu
- Obrazovka APGE má karty „Projekt“ a „Vizuální skripty“; druhá karta vloží pracovní plochu VisualWorkspace (graf uzlů,
  náhled C, chyby u uzlů, ukládání scripts/*.vsc) přímo do editoru Godotu.
- @tool: visual_workspace, visual_script_compiler, visual_script_nodes, studio_c_project, studio_c_script.
  `StudioCProject.editor_root` (nastaví obrazovka APGE) nahrazuje v editoru ProjectManager; `StudioCScript.build`
  v editoru nebere typy projektu ze StudioResourceTypes (ProjectManager tam neběží). Logy → Výstup editoru;
  zkušební běh grafu jen ve hře (▶ Play).
- Pozor (incident): hromadná úprava skriptem Pythonu otevřela soubor k zápisu před čtením → visual_script_compiler.gd
  na chvíli 0 B; obnoveno z kopie $HOME/p (stejný mtime 16. 11. 22:17). Vždy číst před `open(p,'w')`.

## ADR-192: Projekt APGE aktivní i v editoru Godotu; prefaby a nastavení projektu v editoru
- @tool: ProjectManager, GameProject, ProjectConfig, ProjectTemplates, Studio, StudioResourceTypes, PrefabLibrary,
  PrefabInstance, StudioCHost, prefab_workspace, project_settings_dialog / _workspace (ve hře beze změny).
- Plugin při startu: `ProjectManager.use_for_editor(root z user://apge_editor_open.json)` + `StudioCProject.editor_root`
  → nástroje APGE v editoru pracují s projektem z rozcestníku (remap res://data/…, typy resources, prefaby, project.json).
- Obrazovka APGE: karta „Prefaby“ (PrefabWorkspace), tlačítko „Nastavení projektu…“ (manifest, mapa vstupů, autoloady).
- Testy: check_scripts 437, studio_c 34, scene2d 194, survival 453, weather 265, project 34; editor bez chyb.

## ADR-193: „Mapa ve 3D (Godot)“ na obrazovce APGE
- Tlačítko založí (poprvé) a otevře `<projekt>/mapa_3d.tscn`: APGEMapPreview „MapaProjektu“ (project_dir = projekt,
  center_tile ze spawnu), slunce a prostředí; přepne na 3D a vybere náhled → lišta „Mapa APGE“ je hned k dispozici.
  Projekty bez zpracovaných geodat (tiles.json) náhled terénu nemají (varování). Projekt mimo res:// nejde.
- Doplněk ADR-193: hlavní scéna .tscn převedená z .sscn (sourozenec ve scenes/) se uloží jako .sscn (spouští se zdroj
  se skripty Studio C). Lišta mapy: nástroj „Přesunout náhled“ (klik = uložit úpravy a přecentrovat náhled na dlaždici).

## ADR-194: Lišta Mapa APGE – nabídka nástroje a jen jeho volby
- Místo 12 tlačítek nabídka „Nástroj“ (s nápovědou v tooltipu) a viditelné jen volby aktivního nástroje (poloměr, síla,
  typ a šířka silnice, povrch + Gumovat, hustota a rozestup, druh odebíraných objektů). `set_mode()` pro testy.

## ADR-195: Návod a projekty mimo složku enginu
- `docs/APGE_V_GODOTU.md` – návod „kde co v editoru je“; tlačítko „Návod“ na obrazovce APGE.
- Projekt mimo res:// (např. starší v AppData): obrazovka APGE ukáže varování a „Zkopírovat do projects/“ (rekurzivní kopie
  do res://projects/<id>, přepne user://apge_editor_open.json, ProjectManager i StudioCProject na kopii; originál zůstává).

## ADR-196: Přepnutí projektu v enginu bez restartu
- Seznam projektů na obrazovce APGE má u neaktivních „Přepnout sem“: zapíše user://apge_editor_open.json, přepne
  ProjectManager (use_for_editor) a StudioCProject, signál `project_switched` → plugin obnoví dok APGE Skripty a filtr Souborů.

## ADR-197: Ověření v GUI editoru (xvfb + OpenGL na virtuálu) a opravy
- Test editoru s oknem: `xvfb-run … Godot -e --rendering-driver opengl3` na kopii `$HOME/p`, snímek přes
  `get_viewport().get_texture()` (dočasný háček v kopii apge_main_screen.gd, env APGE_SHOT). Snímky v temp/shots/.
- Nalezeno a opraveno:
  - obrazovka APGE se po startu nepřepnula (editor obnoví rozložení až později) → přepnutí za 1,5 s;
  - výběr APGEMapPreview přepínal na obrazovku APGE (plugin s hlavní obrazovkou, který uzel „handles“) → nástroje mapy
    jsou samostatný plugin `addons/apge_map` (bez hlavní obrazovky, zapnutý v project.godot i z pluginu APGE);
  - „Mapa ve 3D“ zůstala na obrazovce APGE → přepnutí na 3D až 0,3 s po otevření scény;
  - náhled mapy byl daleko od počátku / nad kamerou → `center_at_origin` (střed náhledu v počátku, terén ve středu ve výšce 0);
  - dlouhé cesty roztahovaly obrazovku APGE (tlačítka mimo) → bez vodorovného posuvu, zkracování textu, řádek tlačítek HFlow;
  - malba z PNG v res:// varovala → načítání z bajtů.
- Doplněk ADR-197: dok „APGE Skripty“ (zalamovaný stav + ItemList s min. výškou 200) zvětšoval minimální výšku celého
  editoru → hlavní obrazovka 1490 px v okně 900 px (spodní část obrazovek i panel Výstup mimo okno). Stav bez zalamování,
  seznam bez minimální výšky → 773 px, vše vidět (ověřeno snímkem).
- Ověřeno GUI testem: ▶ Play u projektu bez hlavní scény zruší spuštění a ukáže „Hlavní scéna – <projekt>“. Godot k tomu
  do Výstupu vypíše „An EditorPlugin build callback failed.“ – je to jen hlášení o zrušeném spuštění (_build vrátil false).

## ADR-198: Nový projekt přímo v enginu
- Obrazovka APGE: „Nový projekt…“ otevře dialog rozcestníku (NewProjectDialog je @tool; ProjectTemplates, GameProject,
  ProjectManager taky) a po založení na projekt přepne engine (switch_project + rescan Souborů). Ověřeno GUI testem
  (šablona „flat“ s tvarem terénu).
- Známé: uložení libovolné scény v editoru (i prázdné) vypíše chybu Godotu `List::erase p_I->data != this` – objevuje se i s vypnutými
  pluginy APGE (jen testovací plugin), tedy chyba Godotu / prostředí xvfb, ne APGE; scéna se uloží.

## ADR-199: Stromy z dat v náhledu mapy; chybějící aktivní projekt
- APGEMapPreview `show_trees`: stromy z `vegetation/trees.bin` (+ trees_index.json, 6 floatů: x, y, z, výška, poloměr,
  jehličnan) v okruhu jako dva MultiMeshe (koule / kužel), bez výběru; stromy v kruzích odebrání (tree / vše) se nekreslí,
  po novém odebrání se přestaví. Test 37/37.
- Smazaný / přesunutý aktivní projekt (apge_editor_open.json bez project.json): obrazovka APGE i plugin ho ignorují
  (dřív hláška „Scénu mapy nejde uložit“ a ProjectManager na neexistující složce).

## ADR-200: „Vzhled hry“ v náhledu mapy
- APGEMapPreview `game_look` (lišta „Vzhled hry“, Inspektor): dlaždice sdílí materiál se shaderem terénu hry
  (`world/terrain/terrain.gdshader`), PBR texturami (pbr_library je @tool) a mapou využití z world_meta.json; malba vrstvy
  se přimíchá do mapy využití (`_blend_paint_into_landuse`, i během malování). `landuse_origin` se posouvá o posun „_Svet“
  (shader bere polohu z MODEL_MATRIX). Výchozí vypnuto – první načtení PBR textur a těžký shader; na virtuálu (llvmpipe)
  se snímek nestihl vykreslit, ověřeno jen nastavení materiálu (headless). Uživatel ověří vizuálně.
- Ověřeno GUI testem (ADR-180/181): ▶ Play v editoru u Benešova Z → hra spustí rozcestník, ten převezme žádost
  (bez argumentů) a otevře „play“ pro Benešov Z; hra běží.

## ADR-201: Prefaby v náhledu mapy
- Nástroj „Umístit model“: vybraný `prefabs/<id>.json` v Souborech se položí jako objekt `prefab:<id>` (formát editoru mapy APGE;
  ve hře ho staví StudioCHost). Náhled ukazuje model z definice prefabu s jeho měřítkem (jinak krychle). Test 39/39.

## ADR-202: Studio interiérů nativně – zamítnuto; výkon náhledu mapy
- Uzávěr závislostí InteriorStudio = 324 skriptů / 73 000 řádků (generátory světa, entity, autoloady EventBus, GameState,
  Settings, WorldConfig, SaveManager). Převod na @tool by spouštěl herní kód v editoru – riziko pádů a zápisu generovaných uzlů
  do scén. Studio zůstává jako vložený nástroj (tlačítko Interiéry).
- Náhled mapy (okruh 2 = 25 dlaždic, 652 budov, 403 silnic, 4044 stromů, 49 objektů): stavba 3,8 s na 2jádrovém virtuálu.

## ADR-203: APGE jako součást enginu, ne doplněk
- C++ (vlastní build, `tools/engine_build/apply_apge_builtin_ui.py` + `apge_builtin.h`, voláno z build_mingw.sh):
  - Projekt → Nastavení → Pluginy: pluginy s `apge_builtin=true` v plugin.cfg (APGE, APGE mapa) se neukazují (nejde je vypnout).
  - Strom scény: uzly se skriptem enginu APGE (res://addons/apge… nebo vlastní typ registrovaný pluginem) nemají ikonu skriptu.
  - Inspektor: kategorie takového skriptu má název typu (APGEMapPreview…), ne jméno souboru .gd.
- GDScript: uzly enginu mají `_hide_script_from_inspector()` → v Inspektoru chybí řádek Skript. Texty UI bez „Godot“ / „APGE
  doplněk“: lišta „Mapa“, panely „Geodata“ a „Skripty C“, tlačítko „Mapa ve 3D“, stav „Arnie Production Game Engine x.y.z“,
  rozcestník „Otevřít project.godot / Otevřít složku“.
- Nový APGE_vlastni.exe (19. 11. 19:25) nahrazen na PC (cmp OK). V oficiálním Godotu se pluginy dál ukazují (jen C++ build skrývá).

## ADR-204: Skutečný svět hry ve 3D pohledu editoru (sloučení enginů, fáze A)
- Cíl (uživatel 19. 11. 19:41): žádný oddělený „editor projektu“ – všechny funkce APGE přímo v editoru s nativním UI.
  Fáze: A) svět hry ve 3D pohledu; B) nástroje editoru mapy APGE nad skutečným světem (lišta, panel Nástroj mapy v Inspektoru);
  C) menu APGE (Mapa, Úpravy, Zobrazení, Svět) v hlavní liště editoru a nastavení APGE v Projekt → Nastavení / Editor → Nastavení;
  D) zbylé pracovní plochy (interiéry, scény .sscn, resources) a zrušení samostatného editoru projektu.
- A (hotovo): `addons/apge/nodes/apge_world_view.gd` – vnitřní instance `world/world_runtime.tscn` (všechny streamery hry),
  cíl streamingu = kamera 3D pohledu editoru (náhradní uzel, posun světa `world_offset`). APGEMapPreview `real_world`
  (výchozí zapnuto, jen v editoru): svět kreslí hra, náhled jen průhledné úchyty budov / silnic / vody a objekty; po
  „Uložit úpravy“ se svět načte znovu.
- @tool na 150 skriptech světa (uzávěr world_runtime omezený na world/, core/, systems/rendering|scenes|time|loot, prefaby)
  + EventBus, WorldConfig, GameState (v editoru pasivní, bez vstupu), SaveManager, Interactable. Settings zůstává bez @tool
  (aplikuje video na okno) – volání hlídá `Engine.is_editor_hint()` (view_distance, game_daylight, drivable_car).
- Balíky regionů (data/packs/*.zip) se v editoru nepřipojí (Godot v editoru vypíná PackedData) → RegionIndex je v editoru
  jednou rozbalí do `<projekt>/data/cache/editor_regions/` (data/cache má .gdignore; 67 balíků = 2,0 GB, 15 s na virtuálu),
  značky `.<balík>.done` podle mtime. Ve hře beze změny (balíky).
- Ověřeno headless editorem: svět se streamuje (ChunkManager 10, budovy, voda, vegetace, předměty, 49 objektů vrstvy), 0 chyb.


## ADR-205 – Nástroje editoru mapy APGE přímo v editoru enginu (fáze B sloučení)

- `addons/apge_map/apge_map_host.gd`: hostitel skutečných nástrojů editoru mapy (`editor/tools/*`, 11 nástrojů z `tools.json`) nad světem `APGEWorldView` – MapEditorContext, překryv, duchové, náhledy, katalog, zpět/znovu, `MapEdits.save_all()`.
- Paprsky: náhradní `MapEditorCamera` (interní uzel ve viewportu 3D pohledu) kopíruje každý snímek kameru editoru.
- UI (`apge_map_tools_ui.gd`): lišta nad 3D pohledem (přepínač Mapa, ikony nástrojů, Na objekty / Sklon / Mřížka + velikost / úhel, vrstva, Uložit) a dok „Nástroj mapy“ (volby aktivního nástroje + stav).
- Vstup: `set_input_event_forwarding_always_enabled()` – pravé/prostřední tlačítko a kolečko zůstávají navigaci editoru; Ctrl+Z / Ctrl+Shift+Z, zkratky nástrojů, Ctrl+S ukládá i vrstvy.
- Modely/prefaby vybrané v panelu Soubory = vybrané assety nástrojů.
- Se skutečným světem v editoru už APGEMapPreview nekreslí vlastní překryvy budov/silnic/vody (dělá to hra + nástroje); `save_edits` náhledu je no-op.
- `APGEWorldView` registrován jako vlastní uzel; `static current/generation` pro připojení nástrojů.


## ADR-206 – Žádná samostatná okna; směr „APGE jako vlastní engine“
- Rozhodnutí uživatele (19. 11. 20:45): UI celé anglicky; rebrand v C++ (název všude, vlastní ikona + splash, vlastní motiv,
  rozcestník APGE místo Project Manageru); studio interiérů nativní přepis; samostatný Editor projektu úplně odstranit.
- Obrazovka APGE: akce projektu Map (3D) / Scripts / Visual Scripts / Prefabs / ▶ Play běží uvnitř editoru
  (žádné `play_main_scene` s `--open editor|map_editor|interior_studio|scripts`). Tlačítko Rozcestník odstraněno.
- `run/window_placement/game_embed_mode = 1` – hra i testovací nástroje běží vložené v kartě Game.


## ADR-207 – Anglické UI enginu (krok 1: editor, nástroje mapy, skripty, prefaby)
- Přeloženo ~670 řetězců UI v 54 souborech (addons/apge*, editor/tools, editor/core, editor/scripting, editor/prefabs,
  nastavení projektu, nový projekt, uzly vizuálních skriptů). Překladové tabulky: `temp/i18n_en.json`, `temp/i18n_en2.json`.
- Nepřekládají se klíče dat: jména portů vizuálních skriptů (klíče `values` v uložených grafech) – zobrazení přes
  `visual_workspace._port_label`; kategorie API „Události“/„Základ“ (z `studio_c_api.gd`, další krok).
- Nové scény mapy mají uzly Map3D/ProjectMap/Sun/Environment; starý `MapaProjektu` se pořád najde.
- Zbývá: dokumentace API studio.h a kategorie, typy uzlů scén (`scene_node_types.gd`), herní UI zůstává podle projektu.


## ADR-208 – Značka APGE ve vlastním buildu + výběr projektu místo Project Manageru
- `tools/engine_build/apply_apge_brand.py` (volá `build_mingw.sh`, assety `tools/engine_build/brand/`):
  ikona aplikace a okna (apge_icon), ikony Godot/GodotMonochrome/Logo/TitleBarLogo (logo APGE, PNG v SVG),
  motiv „APGE“ (base 0.11/0.13/0.14, accent petrolejová 0.29/0.71/0.77 z loga) jako výchozí,
  texty UI editoru „Godot“ → „APGE“ (TTR/TTRC/RTR, URL zůstávají), splash = `SplashScreen` uživatele.
- Start exe bez argumentů → rovnou editor s projektem enginu vedle exe (main.cpp), žádný Project Manager ani
  běhový rozcestník v samostatném okně.
- Při startu editoru okno „APGE – Open Project“ (seznam projektů APGE, Open / New Project… / Close) – nativní
  dialog enginu (`apge_main_screen.show_project_picker`). Plugin jednou přepne preset motivu Default → APGE.


## ADR-209 – Studio interiérů nativně v enginu (karta „Interiors“), ruší ADR-202
- Po ADR-204 (svět běží v editoru) stačilo @tool na 10 skriptů `editor/interior_studio/**`; zbytek uzávěru je
  už @tool nebo se v editoru neinstancuje. Headless + GUI test: 8 vzorových budov, 710 místností, 0 chyb.
- Karta „Interiors“ na obrazovce APGE (+ akce projektu Interiors). V editoru: motiv editoru (žádný vlastní),
  bez změny škálování okna, bez tlačítka Close / Esc, klávesy jen když je karta vidět (`in_editor`).
- UI studia anglicky (`temp/i18n_en3.json` + ruční doplnění). ID vrstvy `interiery` zůstává (data).


## ADR-210 – Nabídky Map a World v hlavním menu enginu (fáze C)
- `addons/apge_map/apge_map_menus.gd` přidá do MenuBaru editoru (Scene, Project, Debug, Editor, **Map**, **World**, Help):
  - Map: Open Project Map (3D), Save Edit Layers, Undo/Redo Map Edit, New Edit Layer…, Import Model…, Export Layer as Mod…,
    Import Mod…, Open Layers Folder, Show Map Edits in World, Map Controls and Shortcuts.
  - World: Go to Coordinates… (značka GoTo + F), Regenerate Terrain from Seed…, Expand Map… (→ dok Geodata), Interior Studio.
- Dialogy jsou nativní dialogy editoru (EditorFileDialog, ConfirmationDialog, popup_dialog_centered).
- Ověřeno v GUI editoru: pořadí nabídek Scene, Project, Debug, Editor, Map, World, Help.


## ADR-211 – Samostatný editor projektu odstraněn (fáze D)
- Do `_to_delete/old_project_editor/` (uživatel smaže): `editor/project_editor/project_editor.*`, `editor/map_editor.*`,
  `editor/ui/map_editor_ui.gd`, náhledové testy `project_editor_preview`, `map_editor_preview`, `interior_studio_preview`,
  `project_preview`, `terrain_brush_perf` (stavěly na starém editoru mapy).
- Rozcestník (běhová hlavní scéna hry) má jen cíl „play“; ostatní cíle otevřou editor enginu (`_open_engine_editor`).
  Hlavní menu hry: bez tlačítek Editor mapy / Interiérové studio / Zpět do editoru a bez argumentů --map-editor/--interior-studio.
  `project_play` F8 = ukončit hru (editor enginu zůstává).
- Zůstává: nástroje (`editor/tools`, `editor/core`), studio interiérů, pracovní plochy skriptů/prefabů/nastavení – vše hostované editorem.
- Testy: check_scripts 438 (5 cizích), projekt 34, Studio C 34, sscn 7, budovy 39, survival 453; headless editor 0 chyb.


## ADR-212 – Nastavení projektu APGE v nativním Project Settings
- `addons/apge/apge_project_settings.gd`: sekce **APGE → Project** (folder, name, description, main_scene s výběrem
  souboru *.tscn/*.sscn, player_start, template) zrcadlí project.json aktivního projektu; změny se hned zapíší do manifestu.
  Hodnoty jsou initial → do project.godot se neukládají (ověřeno).
- Obrazovka APGE: „Project Settings…“ otevře nativní okno; „Input Map and Autoloads…“ = dialog APGE (mapa vstupů a
  autoloady projektu APGE). Totéž v Project → Tools → APGE Input Map and Autoloads….


## ADR-213 – Anglické výpisy enginu a skupiny Inspektoru
- 50 hlášek print/push_warning/push_error v @tool skriptech (běží i v editoru) anglicky (`temp/log_en.json`).
- Skupiny vlastností uzlů APGE v Inspektoru (`section` v SceneNodeTypes: Camera, Movement, World, Shape, Body, Appearance,
  Noise, APGE GI/RT/Atmosphere) anglicky. Hodnoty výčtů (předvolby atmosféry apod.) zůstávají – jsou to data ve scénách.


## ADR-214 – Anglické popisky výčtů v Inspektoru
- `addons/apge/nodes/apge_enum_labels.gd`: výčty uzlů APGE s českými hodnotami (předvolby atmosféry, počasí, denní doba,
  typ vody, mraky) se v Inspektoru ukazují jako int výčet s anglickými popisky (Clear Day, Golden Hour…); `values`
  ve scénách dál drží původní hodnotu (žádná migrace dat). Použito v `apge_typed_node.gd` a `apge_environment.gd`.
- Test `apge_plugin_tests`: popisky, index → hodnota, hodnota → index (0 chyb).


## ADR-215 – API editoru: stav kamery 3D pohledu
- Vlastní build (`tools/engine_build/apply_apge_editor_api.py`, voláno z build_mingw.sh): `EditorInterface.get_editor_viewport_3d_state(idx)`
  a `set_editor_viewport_3d_state(idx, state)` (position, distance, x/y_rotation…). World → Go to Coordinates přesune kameru
  rovnou; ve standardním Godotu zůstává záložní značka GoTo + F. Nový exe nasazen 01:35.


## ADR-216 – APGE přepis do C++: grafika přímo v Environment (plán + etapa 1)
Rozhodnutí uživatele (20. 11. 01:49): kompletní merge – všechny funkce APGE (grafika, svět z dat, skriptování, herní systémy)
přepsat do C++ jako součást enginu použitelnou v jakémkoli projektu; grafika ovládaná přímo v Environment.
- Etapa 1 (hotovo v kódu, build běží):
  - `tools/engine_build/apge_native/` (apply_apge_native.py, volá build_mingw.sh): Environment má sekce **APGE Atmosphere**
    (72 vlastností), **APGE GI** (10), **APGE RT** (24) – typované, s výchozími hodnotami, revert, přepínač skupiny
    (GROUP_ENABLE); CameraAttributes sekci **APGE Camera** (12). Výčty jako int s anglickými názvy. `get_apge/set_apge`.
    Tabulky generované z `SceneNodeTypes.APGE_*_FIELDS` (`temp/apge_fields.json`).
  - Environment sám počítá mlhu Godotu (froxely + dálková hloubková mlha) z polí APGE Atmosphere (ADR-173 nativně).
  - `WorldEnvironment::apge_hook` → modul `modules/apge`: `APGEEnvironmentRuntime` (interní potomek „_APGERuntime“) spravuje
    nativní efekty; první: `APGEFogRuntime` (FogVolume kolem kamery, shader vložený v C++, bez globálních parametrů projektu).
- Pořadí dalších etap (každá: C++ + shadery vložené, ověření, zápis):
  2. Atmosféra: fyzikální obloha, slunce/měsíc, denní doba a předvolby, volumetrické mraky (2 vrstvy, věže), stíny mraků,
     mlžné banky, počasí (WeatherModel/mapa), déšť, blesky, mokrost (port scene_atmosphere + physical_atmosphere + cloud_*).
  3. Sníh (objem, stopy, sněžení), bláto, pod vodou.  4. APGE GI + AMV.  5. APGE RT (CompositorEffect v C++).
  6. Kamera (DOF, adaptace, flare, oslnění) z CameraAttributes.  7. LOD/cluster LOD, skeny, PBR/POM shadery jako vestavěné.
  8. Svět z dat (terén, streaming, budovy/interiéry, silnice, voda, vegetace, editor mapy).  9. Studio C, vizuální skripty,
  prefaby, .sscn.  10. Herní systémy (hráč, zombie, survival, inventář, loot, crafting) jako obecné moduly.
- Stávající GDScript implementace v projektu zůstávají, dokud etapa nenahradí jejich funkci (hra Benešov Z běží dál).


## ADR-217 – Etapa 2: APGE atmosféra nativně (C++)
- `modules/apge/apge_atmosphere_runtime.*`: port SceneAtmosphere – profil z předvolby (9), denní doby (7), počasí (15)
  a vlastních polí (`apge_atmosphere_custom`), fyzikální obloha (CPU model `apge_physical_atmosphere.h`), slunce
  (vlastní DirectionalLight3D „Sun“, sluneční paprsky), Měsíc v noci, dynamický den a noc (`apge_atmosphere_cycle`),
  dvě vrstvy objemových mraků s věžemi, mraky před geometrií (overlay), mlžné banky, AgX/záře/SSAO/SSIL/SSR podle profilu.
- Zdrojové Environment se nemění: kreslí se kopie (`get_active_environment`), svět ji dostane z běhové vrstvy.
- Shadery vložené v enginu (`gen_shaders.py`: rozbalí #include, globální uniformy → běžné), tabulky předvoleb
  (`gen_atmosphere_tables.py`), mapa Měsíce vložená (JPG), 3D šumy mraků generované v C++ (port gen_cloud_noise.py)
  s mezipamětí `<cache>/apge/*.bin` (poprvé ~6 s, pak ~0,2 s), FastNoiseLite 2D/3D šum z modulu noise.
- `apply_apge_native.py` patchuje vždy z originálů Godotu (`*.apge_orig`, z tagu 4.7.2-stable).
- Ověřeno (vlastní linuxový headless build): 106 polí APGE v Environment, zapnutí atmosféry vytvoří Atmosphere, svět kreslí
  kopii s oblohou, zdroj beze změny, vypnutí vrátí zdroj; ukládá se jen nevýchozí pole.
- Zbývá v etapě 2: dynamické počasí (WeatherModel/mapa), déšť, blesky, stíny mraků na scéně, sníh/mokrost (globální parametry).


## ADR-218 – Etapa 2 hotová: počasí, déšť, blesky, stíny mraků nativně
- `modules/apge/apge_weather.*`: APGEWeatherModel (fronty, lokální přeháňky, mlha, posun mraků, mokrost povrchu),
  APGEWeatherMap (32×32 na 48 km kolem kamery, prolínání map), APGERain (GPU částice + odstřik + kolize výškovým polem),
  APGELightning (pulzy výboje, kanál blesku, osvětlení světa a oblohy).
- Atmosféra: `apge_atmosphere_weather` = dynamické počasí (pokrytí, typ mraků, mlha, slunce), stíny mraků na scéně
  (`ground_cloud_shadows`, shader camera_optics vložený), vítr a mokrost jako globální parametry shaderů APGE
  (`weather_wind`, `weather_phase`, `rain_intensity`, `ground_wetness`, `sun_visibility`, `snowfall`) – engine je přidá
  sám, když je projekt nemá. Objem mlhy sleduje změny počasí v kopii prostředí.
- Test (linux headless): bouřka + počasí + den/noc → Sun, CloudOverlay, Rain, Lightning, mapa počasí, 6 globálů, bez úniků.


## ADR-219 – Etapa 3: sníh a stopy nativně
- `apge_globals.*`: sdílené globální parametry shaderů APGE (počasí, mokrost, sníh, stopy) – engine je přidá sám,
  když je projekt nemá (APGEGlobals::ensure při startu běhové vrstvy).
- `apge_snow.*`: APGESnowVolume (síť kolem kamery s tloušťkou sněhu, výškové pole z paprsků do kolize v rozpočtu,
  shader s globály) a APGESnowFall (vločky, pod střechou vypnuto). Atmosféra řídí hloubku/pokrývku/tání sněhu
  (`snow_volume`, `snow_depth_override_m`, počasí pod nulou).
- `apge_trails.*`: APGETrailMap – mapa stop 40 m / 2048 px (dvě SubViewporty, simulace stárnutí/tečení/zasypání),
  otisky postav ve skupině `apge_mud_interactor`, kol VehicleWheel3D, `mud_stamps()`, `stamp()`; záznamy mimo mapu
  se dokreslí; `get_records/set_records` pro uložení hry. Vzniká s atmosférou (`_APGERuntime/Trails`).
- Pod vodou, bahno na postavách/autech → etapa světa (voda) a herních systémů.

## ADR-220 – Etapa 5: APGE RT nativně (C++ CompositorEffect)
- `APGERTEffect` (CompositorEffect v C++, POST_OPAQUE) – port `apge_rt_effect.gd`: BLAS/TLAS přes RenderingDevice,
  raygen/miss/closest-hit + časové skládání + složení (GLSL v `apge_rt_shaders.gen.h`), lokální světla (max 16).
- `APGERTRuntime` (dítě běhové vrstvy prostředí) – sken scény kolem kamery (instances_cull_aabb, MultiMesh max 512
  instancí, meta `apge_skip_rt`), slunce, lokální světla; v aktivní kopii prostředí vypne SSR (RT odrazy) a zapne
  jemné SSAO (`apge_rt_ssao_detail`).
- Zapíná se v Environment → APGE RT (`apge_rt_enabled`), jen Forward+ s ovladačem Vulkan a GPU s RT (jinak varování).
- Kompozitor světa: běhová vrstva skládá efekty autora (Compositor ve WorldEnvironment) + efekty APGE do vlastního
  Compositoru a dá ho World3D; po vypnutí vrátí původní. Patch: `CompositorEffect::_call_render_callback` je virtuální.

## ADR-221 – Etapa 4: APGE GI + AMV nativně, pro všechny materiály
- `APGEGIRuntime`: bounce map (ortho kamera shora + rozmazání, kamera má prázdný Compositor), mapa výšek země
  (vlákno, poskytovatelé terénu ze skupiny `chunk_manager`, jinak paprsek), vrstvy AMV 2 m / 8 m – paprsky shora
  s rozpočtem na snímek, ambient cube se počítá **na CPU ve vlákně** (port `apge_amv_bake.gdshader`, žádný SubViewport).
- `APGEGIEffect` (CompositorEffect): GI a AMV se skládají do obrazu z hloubky a normál → platí pro **všechny materiály**
  bez `#include`. Albedo se odhaduje z barvy stejně jako v RT; AMV odečte zakrytý podíl ambientu oblohy.
- Bez Forward+ (Mobile/Compatibility) se plní globální uniformy `apge_gi_*`/`apge_amv_*` (engine je zakládá sám) pro
  materiály s `apge_gi.gdshaderinc`; ve Forward+ mají výřezy w = 0, aby se efekt nesčítal dvakrát.
- Hranice GI podle DOF kamery: `apge_cam_dof_far_m` z APGE Camera.

## ADR-222 – Etapa 6: APGE Camera nativně
- `CameraAttributesPractical`: při `apge_cam_fx` DOF a adaptace očí přímo z polí APGE Camera (vlastní DOF hodnoty se
  zachovají pro vypnutí). `apge_cam_fx` je nově ve výchozím stavu **vypnuté** (jiné projekty se nezmění).
- Háček `Camera3D::apge_hook` (vstup do světa, `set_attributes`) → `APGECameraRuntime` (vnitřní dítě kamery):
  lens flare a oslnění od slunce a lamp (port `apge_camera_fx.gd` + `apge_lens_fx.gdshader`).

## ADR-223 – Etapa 7: APGE LOD nativně
- `APGELODSystem` – port `apge_lod.gd`: automatické LOD (ImporterMesh ve vláknech), culling podle velikosti na
  obrazovce, shluky obřích sítí, okludery z nejhrubšího LOD, drobnosti bez stínů.
- Nastavení v Project Settings `rendering/apge_lod/*` (výchozí vypnuto); ve spuštěné hře se uzel připojí sám
  (idle callback SceneTree), v editoru nikdy (LOD by se uložil do scény).

## ADR-224 – Start enginu přes výběr projektu, Vulkan bez overlayů, oprava pádů
- Spuštění exe bez argumentů → APGE Project Manager (výběr / nový projekt → otevře se editor). Projekt enginu vedle
  exe je v seznamu vždy (oblíbený; proměnná `APGE_ENGINE_PROJECT` z main.cpp → `ProjectList::load_project_list`).
  Starý výběr uvnitř editoru (`addons/apge/plugin.gd`, ADR-208) vypnut.
- Windows: `VK_LOADER_LAYERS_DISABLE` = vrstvy overlayů (OBS, Steam, Discord, RTSS, Overwolf, ReShade…), pokud ji
  uživatel nenastavil – Vulkan kvůli nim selhával a engine padal na OpenGL (hláška při startu).
- Pády map editoru: APGE GI/AMV volalo skripty terénu (`sample_height`) z vláken → nově jen hlavní vlákno po částech
  (rozpočet 1–1,5 ms/snímek). Kolize deště `UPDATE_MODE_WHEN_MOVED` (dřív kreslila scénu každý snímek).

## ADR-225 – APGE Water W1: vodní plochy nativně
- `APGEWaterBody` (Lake = obrys, River = Path3D + šířka, Ocean = mřížka kolem kamery): vlastní síť (zhuštění obrysu,
  triangulace, dělení hran, vzdálenost od břehu do UV2, směr proudu do COLOR), nativní shader (port `water.gdshader`:
  Gerstner vlny z větru, flow map, absorpce, zákal, lom, pěna, kaustiky, kroužky deště, Snellovo okno).
- Příliv: `tidal` + amplituda/perioda (12,42 h)/fáze, světový čas `apge_world_hours` z atmosféry.
- `APGEBuoyancy` (dítě RigidBody3D): měřicí body (Marker3D nebo rohy kvádru), vztlak, odpor, unášení proudem.
- Nové globály: `weather_rain`, `apge_world_hours`, `apge_ripple_tex/area`. Rozbor: dokument „APGE Voda“ (claude.ai).

## ADR-226 – FFT oceán (Tessendorf 2001, Sea of Thieves / Acerola)
- `APGEOceanFFT`: spektrum JONSWAP (vítr z počasí, rozběh omezený plně vyvinutým mořem), normalizované směrové
  rozložení (vlnobití zvlášť), konečná hloubka v disperzi, 3 kaskády 257/61/13 m × 128², každá svoje pásmo k.
  8 polí ve 4 komplexních IFFT (dvě reálná pole v jedné), CPU ve vlákně 20 Hz, dvojí buffer.
- Pěna z jakobiánu posunu (hromadí se, mizí ×0,94 za krok). Shader oceánu: posun ze 3 kaskád s útlumem malých
  kaskád do dálky, normály ze sklonů, GGX + podpovrchový rozptyl na vrcholcích (Atlas), absorpce podle hloubky.
- Vztlak čte výšku z CPU dat FFT (stejné vlny jako obraz).

## ADR-227 – APGE Water W2: mapa hladin, kaustiky, mokrý pás po odlivu, pohled pod vodu
- `APGEWaterSystem` (vznikne s první vodní plochou pod kořenem stromu): mapa 128² buněk po 2 m kolem kamery
  (rasterizace sítí ploch, oceán jako základ), paměť nejvyšší hladiny (světově pevná, osychá ~1 cm/s) → textura RG.
- `APGEWaterEffect` (CompositorEffect, Forward+): kaustiky na ponořených plochách (slábnou s hloubkou, jen plochy
  ke hladině) a tmavší mokrý pás mezi hladinou a nejvyšší hladinou – pro všechny materiály. Běhová vrstva prostředí
  ho přidá do kompozitoru světa (skupina `apge_environment_runtime`, `refresh()`).
- Pohled pod vodu: kamera pod hladinou → vnitřní quad `_APGEUnderwater` (port `underwater.gdshader`: absorpce,
  zákal, Snellovo okno, paprsky) s optikou té vodní plochy.

## ADR-228 – APGE Water W3/W4: kaluže, vlnky a brázdy, vodopády
- Kaluže (myšlenka patentu US10685152B2 na zemi): mřížka kolem kamery (Project Settings `rendering/apge_water/
  puddle_cells` 256, `puddle_cell_m` 0,25 → 64 m), výšky země paprsky shora (vrstva 1, ~1 ms/snímek, při posunu
  výřezu se známé buňky přenesou), krok ve vlákně 15 Hz: déšť (až 15 mm/h) → tok k nižším z 8 sousedů (schod
  > 30 cm nahoru ne) → vsak ~1 mm/h + odpar podle slunce a větru, čas ×`puddle_time_scale` (60 = herní čas).
  Vykreslení v `APGEWaterEffect`: tmavší povrch, odraz oblohy podle Fresnela, kroužky kapek (od 1,5 mm vody).
  `APGEWaterSystem.rain_override`, `get_puddle_depth_at()`. Systém vzniká i bez vodních ploch, když běží atmosféra.
  V editoru se kaluže ani vlnky nesimulují (výkon map editoru).
- Vlnky a brázdy: port `water_ripples.gd` – vlnová rovnice 256² na 64 m, vzruchy od skupiny `apge_water_interactor`
  a těles s `APGEBuoyancy` (skupina `apge_buoyant`, poloměr roste s rychlostí = brázda), kapky deště.
- `APGEWaterfall` (patent US8237722B2): rovina proudu, paprsky ve 48 sloupcích (horní a spodní plocha předmětů),
  hranice mezery se posouvají dolů stálou rychlostí → voda pod předmětem dopadne, po odchodu se proud plynule
  obnoví; šplíchance na dně a na místě dopadu. Pozor: Windows makra `near`/`far` – nepoužívat jako jména.

## ADR-229 – APGE Cloth (C1): XPBD látky v C++
- Rozhodnutí uživatele (20. 11.): vlasy = pramínky + karty jako LOD; látky = oblečení, prostředí, vozidla, trhání,
  mokrá látka; autoring štětcem v editoru; GPU + CPU záloha. Rozbor: dokument „APGE Látky a vlasy“ (claude.ai).
- `APGEClothData` (zdroj): po vrcholech `pin`, `max_distance`, `tear` + hmotnost/m², poddajnost natažení a ohybu,
  tlumení, odpor a vztlak větru, tloušťka, tření, substeps.
- `APGECloth` (uzel): síť povrchu 0, svaření vrcholů (švy UV), hrany + ohyby (protilehlé vrcholy) + LRA kotvy
  k připnutým bodům (patent NVIDIA long range attachments – nenatáhne se ani s málo iteracemi), skin kostry na CPU
  (Skeleton3D + Skin, jinak transformace uzlu), odtah od animace, kolize s `APGEClothCollider` (koule/kapsle,
  skupina `apge_cloth_collider`), aerodynamika po trojúhelnících (vítr počasí + nárazy), mokrost (déšť, ponoření
  v APGE Water → těžší, tlumenější, víc lepí), trhání (mez natažení, `tear_at()`), pevný krok 60 Hz (30 Hz za
  `lod_distance`), zmrazení na animaci mimo záběr / za `freeze_distance`, krok ve vlákně (1 snímek zpoždění),
  dynamická aktualizace vertex bufferu (`ARRAY_FLAG_USE_DYNAMIC_UPDATE`). V editoru jen s `simulate_in_editor`.

## ADR-230 – APGE Hair (H1): vodící vlasy, pramínky, karty
- `APGEHairData`: vodící vlasy (body v prostoru uzlu), `generate_from_mesh(skalp, počet, délka)` (hustota z R barvy
  vrcholů), pramínků na vodící vlas, šířky, tuhost tvaru (kořen → konec), barvy kořene a konce.
- `APGEHair`: sleduje kost (skeleton_path + bone_name), follow-the-leader (přesná délka) + tvar účesu (TressFX
  global shape) + kolize s APGEClothCollider + vítr + mokrost (těžší, slepené pramínky), pevný krok 60/30 Hz.
  Body do textury RGBF; pramínky (3 nejbližší vodící vlasy, váhy, rozptyl kořene) i karty počítá vertex shader,
  šířka ke kameře, Kajiya-Kay odlesky. Karty od `lod_distance` (visibility range).
- Další: E1 štětec v editoru (připnutí/tuhost/trhání, hustota/délka vlasů), G1 GPU řešič (compute).

## ADR-231 – APGE Paint (E1): štětec v 3D pohledu pro látky a vlasy
- `APGEPaintEditorPlugin` (C++, úroveň EDITOR): při výběru APGECloth / APGEHair lišta v menu 3D pohledu
  (nástroj, poloměr, hodnota, síla). Látka: Pin / Max distance / Tear – paprsek na trojúhelníky (animované polohy),
  měkký štětec, Shift = mazání; náhled barvami vrcholů (`APGECloth.set_debug_channel`, modrá 0 → červená 1).
  Vlasy: Comb (česání ve směru tahu, délky segmentů zachované) a Length (Shift = kratší) – `APGEHairData.comb()`,
  `scale_length()`. Každý tah = jedna akce Undo/Redo (vlastnost zdroje před/po).

## ADR-232 – APGE Cloth: kolize se statickou scénou
- Každých 0,2 s dotaz kvádrem kolem látky (animované i simulované polohy) na statická tělesa: koule, kapsle,
  válce (jako kapsle), kvádry (OBB, vytlačení nejkratší osou), WorldBoundary (rovina). Složité tvary (konkávní,
  heightmapa, konvexní) → rovina země z paprsku pod středem látky. Tření a tloušťka látky jako u kapslí.

## ADR-233 – APGE Benchmark (projects/apge_benchmark)
- Samostatný projekt bez assetů (svět se staví v kódu: terén s jezerem, řekou a pobřežím, městečko s lampami,
  les 4000 stromů v MultiMesh, 2500 detailních kamenů pro LOD, vodopád s lopatkou, lodě se vztlakem, vlajky,
  záclona, plášť na obíhající postavě, hlava s vlasy, chodci pro stopy).
- 11 scén s průletem kamery: atmosféra, golden hour + optika, jezero/řeka/vodopád, FFT oceán, pod vodou, déšť
  a kaluže, bouřka, látky a vlasy (roztržení vlajky), vánice a stopy, noční město (lampy, RT), zátěž LOD.
- Menu kvality: Low/Medium/High/Ultra + ruční nastavení (rozlišení, upscaler, MSAA, TAA, stíny, SSAO, SSIL, SSR,
  objemová mlha, glow, kroky mraků APGE, APGE GI, AMV, RT, kaluže, detail látek a vlasů, LOD).
- Měření po zahřátí 1,5 s: průměrné FPS, 1 % low, nejhorší snímek, ms; skóre = geom. průměr FPS × 100;
  JSON + CSV do user://. Příkazová řádka `-- --auto --preset High --quit`.

## ADR-234 – APGETerrain: viditelný v editoru + štětce terénu
- Příčina „terén se neukazuje“: NoiseTerrain streamoval kolem `get_viewport().get_camera_3d()`, což je v editoru
  null (kamera 3D pohledu je v jiném viewportu) → v editoru se bere kamera `EditorInterface.get_editor_viewport_3d(0)`.
- Úpravy výšek: `NoiseTerrainProvider.sculpt` (dlaždice → posuny 257 × 257) se přičítají v `load_tile` i
  `sample_height`; `APGETerrain.sculpt_data` (klíč "x,z") se ukládá do scény.
- Plugin `addons/apge_terrain` (zapíná ho plugin APGE): při výběru APGETerrain lišta v menu 3D pohledu – Raise, Lower,
  Smooth, Flatten, poloměr (Ctrl+kolečko), síla, Shift = opačně; kruh štětce po terénu; úpravy živě v načtených
  dlaždicích (`rebuild_mesh_live`), po tahu kolize a Undo/Redo.

## ADR-235 – Výběr projektu: projekty APGE přímo v Project Manageru
- Seznam obsahuje projekt enginu i všechny složky `projects/<název>` projektu enginu: projekty APGE (`project.json`)
  i projekty Godotu (např. `apge_benchmark`). Projekty Godotu z disku jde přidat tlačítkem Import jako dřív.
- Projekt APGE: název a popis z `project.json`, verze „APGE“. Otevření spustí editor projektu enginu
  s `-- --apge-project <složka>`; plugin APGE po startu na tento projekt přepne (`switch_project`).

## ADR-236 – Malování povrchů terénu (APGETerrain)
- Váhy povrchů na vzorek dlaždice: `TerrainTileData.paint` = RGBA8 257 × 257 × 4 (R tráva, G hlína/suchá tráva,
  B skála, A písek; nuly = bez malby). Zdroj: `NoiseTerrainProvider.paint` (dlaždice → pole), uloženo ve scéně
  v `APGETerrain.paint_data` (klíč "x,z").
- `TerrainMeshBuilder` píše váhy do `ARRAY_CUSTOM0` (jen když dlaždice malbu má; sukně dostanou nuly),
  `TerrainChunk.apply_mesh` přidá formát `ARRAY_CUSTOM_RGBA8_UNORM`. Nenamalované dlaždice jsou beze změny (žádná paměť navíc).
- Shader `noise_terrain.gdshader`: namalovaný povrch přebije automatické vrstvy silou nejsilnějšího kanálu; v PBR
  režimu míchá vrstvy PbrLibrary (tráva, suchá, skála, písek), bez PBR barvy z inspektoru. Stopy, sníh, mokro a louže
  fungují nad malbou dál.
- Plugin `addons/apge_terrain`: nástroje Paint: Grass / Dirt / Rock / Sand / Erase (Shift = guma), stejný štětec,
  živě přes `rebuild_mesh_live`, Undo/Redo přes `paint_data`.

## ADR-237 – Voda z mapy: rybníky a jezera jako nativní APGEWaterBody
- `WaterLayer._install_native`: plocha z `water_areas.json`, jejíž hladiny obrysu se liší ≤ 0,25 m, se postaví jako
  `APGEWaterBody` (Lake) – uzel ve středu obálky na průměrné hladině, obrys řídký po 3 m relativně ke středu,
  hrana sítě podle velikosti (2–16 m), kalnější voda (turbidity 0,55, clarity 2,5 m). Vlastní síť hladiny se pak nestaví.
- Řeky se spádem zůstávají jako dřív (síť s proudem z `WaterFlowField`); břehový pás, mapa, hladiny pro brodění
  a proud hráče se počítají pro všechny plochy stejně.
- Vypínač: Project Settings `rendering/apge_water/map_lakes_native` (výchozí true); bez třídy APGEWaterBody (cizí engine) starý způsob.
- Další krok: řeky jako APGEWaterBody River se svažitou hladinou (dnes River bere hladinu z výšky uzlu).

## ADR-238 – Svažitá hladina APGEWaterBody (řeky z dat mapy)
- `APGEWaterBody.polygon_levels`: výška hladiny v každém vrcholu obrysu (Lake). Síť interpoluje výšky (zhuštění obrysu,
  středy hran), směr proudu = spád hladiny (gradient trojúhelníků → barva vrcholu, shader pak teče po svahu).
- `get_level_at(bod)` (mřížka trojúhelníků 32 m, barycentricky) používají `get_height_at`, `find_at`, vlnky, látky;
  mapa hladin `APGEWaterSystem` bere výšku z vrcholů. Rovné plochy beze změny.
- `WaterLayer._install_native`: svažité plochy (řeky) se také převedou (MapRiver*, kalnější, proud 0,85), jen když engine
  má `set_polygon_levels` (jinak zůstane stará síť).

## ADR-239 – Benchmark: detailní modely a opravené menu
- `projects/apge_benchmark/bench_models.gd`: smrk (zakřivený kmen, přesleny převislých větví, karty jehličí, ~6,5 tis. △
  blízko / 560 △ daleko), listnáč (rekurzivní větvení, shluky listí), skály (šum + buňky, mech, automatické LOD), domy
  (okna s ostěním, rámy, příčle, parapety, šambrány, okenice, dveře s kazetami, schod, sokl, římsa, sedlová střecha
  s taškami, okap, štíty s okénkem, komín), trsy trávy. Textury se kreslí za běhu (projekt bez assetů).
- Les po buňkách 64 m, ruční LOD přes visibility range (140 m, prolínání), tráva 60 tis. trsů do 90 m.
- Menu: panel ukotvený k pravému okraji přes celou výšku se ScrollContainerem (dřív rostl za okraj okna).

## ADR-240 – Nativní APGETerrain v enginu (funguje v každém projektu)
- C++ `APGETerrain` + `APGETerrainData` (výšky + malba RGBA8, uložitelné jako .res): velikost a rozestup vzorků, dlaždice
  64 m s automatickým LOD (indexy po krocích 1–16, sukně), kolize HeightMapShape3D po dlaždicích, nativní shader
  (tráva/hlína/skála/písek automaticky podle sklonu a výšky, přebité malbou, vlastní textury vrstev), tlačítka
  v inspektoru: Generate (šum fbm + hřebeny, ostrov), Flatten, Import heightmap (min/max).
- `APGETerrainEditorPlugin` (C++): Raise/Lower/Smooth/Flatten/Roughen, Paint Grass/Dirt/Rock/Sand/Erase, poloměr
  (Ctrl+kolečko), síla, Shift = opak, kruh štětce, Undo/Redo; přestavba jen dotčených dlaždic.
- Herní GDScript terén (seed/geodata) se v projektu enginu přejmenoval na `APGEGameTerrain` (scény se nemění – drží cestu skriptu).

## ADR-241 – Tráva terénu (APGEGrassLayer) podle sérií Acerola
- `APGETerrain.grass_layers`: vrstvy `APGEGrassLayer` – hustota/m², váhy povrchů (kde roste), max. sklon, rozsah výšek,
  shluky ze šumu; stéblo (výška ± rozptyl, šířka, ohyb, barva kořen → špička, suchá špička) nebo vlastní mesh/textura.
- Buňky 16 m kolem kamery (editor i hra), nejvýš 6 nových za snímek od nejbližší; instance přes RenderingServer
  (MultiMesh + custom data). LOD: blízko 5 článků, dál 1 článek a ubývající hustota (visible instances), na okraji
  dohledu se stébla zmenší k nule. Vítr z posouvaného šumu + kmitání, zaoblené normály, AO u kořene, prosvícení.
- Úprava výšek/malby přestaví jen dotčené buňky.

## Plán – příroda na úrovni „Chlorophyll Engine“ (zadání uživatele)
- Rozptyl stromů/keřů po terénu (miliony instancí), cluster LOD (virtuální geometrie) s voxely pro dálku místo impostorů,
  proxy bez dat instancí pro velmi vzdálené lesy, plynulé přechody LOD.
- Hybridní GI obrazovka + voxely (bez RT) navázané na APGE GI; SSIL s bitovou maskou viditelnosti; kontaktní/mikro stíny.

## ADR-242 – Lesy na terénu: APGEFoliageLayer (úrovně podle vzdálenosti)
- `APGETerrain.foliage_layers`: vrstvy stromů – vlastní mesh (prázdné = vestavěný smrk), hustota /ha, povrchy, sklon,
  výšky, mýtiny ze šumu, měřítko, seed. Rozmístění je deterministická rozkmitaná mřížka – nic se neukládá, každá úroveň
  si stromy své oblasti spočítá sama (miliony stromů bez paměti navíc).
- Úrovně jako čtyřstrom (každé místo kreslí jen jedna): do 220 m plné modely (MultiMesh 64 m, LOD meshe, stíny),
  do 700 m voxely 12³ (≈1 170 △, zapečené z modelu), do 2 km voxely 6³ (≈340 △), do 8 km proxy – korunová pokrývka
  sloupců 8 m v buňkách 1 km bez dat instancí. Stavba od nejbližší s rozpočtem ~3 ms/snímek, staré buňky zmizí až po dostavění.
- Test: terén 4 km, 300 stromů/ha → 430 tis. instancí v okolí kamery + proxy do 8 km.
- Další: prolínání úrovní ditherem, GPU culling, hybridní GI obrazovka + voxely, kontaktní stíny.

## ADR-243 – Globální parametry shaderů bez čtení ze serveru
- `RenderingServer.global_shader_parameter_get(_list)` mimo editor hlásí chybu a je pomalé (tisíce chyb/s, vítr = 0 →
  vlajky stály). `APGEGlobals` si drží poslední zapsané hodnoty (`get`, `get_wind`); látky, vlasy, voda a oceán čtou z ní.
  `ensure()` mimo editor zjišťuje existující globály z Project Settings.

## ADR-244 – Prolínání úrovní lesa a scéna „Forest“ v benchmarku
- Úrovně lesa se prolínají: nová buňka se objeví za 0,6 s (průhlednost instance), nepotřebná začne mizet až když
  její plochu kryjí postavené buňky nové úrovně (žádné díry, žádné hromadění při pohybu kamery); po prolnutí zpět
  do neprůhledného průchodu.
- Tráva: dohled ve 3D (z výšky menší kruh, nad dohledem žádná tráva – při průletu se nic zbytečně negeneruje).
- Benchmark: scéna 11 „Forest – Millions of Trees“ – terén 8 × 8 km (rozestup 8 m) 16 km od města, smrky 340/ha
  (detailní model do 110 m) + listnáče 90/ha, mýtiny, tráva; průlet z výšky k mýtině, HUD ukazuje počet stromů a stébel.
  Headless: ~0,8–1 mil. stromů v modelech a voxelech + proxy do 9 km.
- Poznámka: jednou se headless běh benchmarku na této scéně zhroutil (SIGSEGV, build bez symbolů), další 4 běhy
  a samostatné testy bez pádu – při pádu u uživatele vyžádat log.

## ADR-245 – Kontaktní stíny ze slunce (APGE Contact Shadows)
- Environment, skupina „APGE Contact Shadows“: zapnuto (výchozí ano), délka 0,6 m, síla 0,55, dosah 150 m, tloušťka 0,25 m.
- Efekt kompozitoru po neprůhledné geometrii (Forward+): na pixel 12 kroků k slunci v hloubkovém bufferu (hustěji
  u povrchu, rozkmitané IGN šumem pro TAA), jen osvětlené plochy (N·L), délka i tloušťka rostou se vzdáleností,
  slábne k dosahu a se sluncem u obzoru. Slunce = první viditelné DirectionalLight3D (hledá se 1× za sekundu).
- Pořadí v kompozitoru: kontaktní stíny → GI/AMV → voda → RT.

## ADR-246 – Tráva: ohýbání postavami a ušlapané cestičky
- Až 8 „tlačitelů“ (uzly ve skupině `apge_grass_pusher`, poloměr v meta `apge_grass_radius`, výchozí 0,9 m) + automaticky
  CharacterBody3D, které patří aktivní kamera; stébla se pokládají od středu.
- Mapa stop (bahno/sníh, ADR-164) → v ušlapaných místech stébla polehlá a sušší. Globální parametry zajistí `APGEGlobals::ensure`.
- Benchmark: volba „APGE contact shadows“ (Medium+).

## ADR-247 – Trhání látky s dělením vrcholů
- Přetržená hrana (tahem v kroku nebo zásahem `tear_at` se silou 1) rozdělí vrchol: rovina kolmá na tah přes volný
  konec, trojúhelníky na straně tahu dostanou kopii částice a vlastní vrcholy sítě (UV z původního vrcholu); hrany na
  rozhraní se zdvojí, ohyby přes trhlinu zaniknou, přetržená hrana zase drží (při dalším přetažení se dělí dál).
  Nejvýš 8 dělení na krok. Když dělit nejde (vše na jedné straně, oba konce připnuté), zůstane díra jako dřív.
- Po dělení se přepočítají závěsy LRA jen pro body spojené živými hranami s připnutými – utržený cíp padá volně.
- Test: visící látka 2 × 2 m, řez přes šířku → 289 → 483 částic, spodní část odpadla.

## ADR-248 – Textura vlasových karet
- `APGEHairData.card_texture` (alfa = pramínky, RGB = jas; u napříč kartou, v od kořene ke konci). Prázdné =
  vestavěná procedurální 128 × 512: shluky zvlněných pramínků stočených ke konci, konce v různé délce, řidší okraje
  (krytí ~52 %). Alfa-scissor s antialiasingem hran (ALPHA_ANTIALIASING_EDGE).
- Les: barva kůry ve voxelech i pro materiály s barvou vrcholů (kůra = neprůhledný jednostranný materiál).

## ADR-249 – Streamovaný APGETerrain z dlaždic geodat (celé státy 1:1)
- `APGETerrain.stream_source`: `tiles.json` geo pipeline (formát r16_le_normalized, 256 m / 257 vzorků, balíky s offsetem),
  nebo složka – najdou se všechny `*/terrain/tiles.json` (regiony, do hloubky 4; v překryvu platí první).
  Např. `res://projects/benesov_z/data/cache/editor_regions`. Výšková mapa v paměti se pak nepoužívá.
- Čtyřstrom uzlů 64 m … 16 km kolem kamery (65 × 65 vrcholů, rozestup S/64), dělení do vzdálenosti lod_factor · S
  (`stream_lod_factor` 2,5), dohled `stream_view_distance` 20 km; sukně proti škvírám; každé místo kreslí jeden uzel,
  staré zmizí až po postavení nových; stavba od nejbližšího s rozpočtem ~4 ms/snímek. Kolize HeightMapShape u uzlů 64 m.
- Dlaždice: blízko dekódované celé (LRU 192 dlaždic ≈ 50 MB), daleko jen každý n-tý řádek přímo ze souboru (cache 8192 řídkých).
  Trojúhelníky jen nad daty (okraj geodat = okraj terénu).
- Tráva, lesy, kontaktní stíny, paprsek (kruh štětce) fungují i na streamovaném terénu; štětce výšek/malby jen v režimu mapy v paměti.
- Test: syntetická data 8 × 8 dlaždic (2 × 2 km): výška ± 1 mm proti vzorci, 137 uzlů, 116 kolizí, 21 tis. stromů.
  Skutečná data Benešov Z (region r-1_-1, 256 dlaždic): výšky 150–270 m, 170 uzlů, paprsek 55 µs.

## ADR-250 – Voxelový LOD pro všechny objekty (APGELODSystem)
- Statické MeshInstance3D (ne skinované, ne shluky, ne s vlastním visibility range, poloměr ≥ `voxel_min_radius_m` 1 m) dostanou
  dítě `_ApgeVoxelLOD`: kostky od vzdálenosti, kde objekt zabírá `voxel_pixels` (40 px) na výšku obrazovky; originál tam
  plynule zmizí, kostky plynule naběhnou (visibility range s prolnutím) a končí na vzdálenosti ořezu podle min_pixels.
- `APGEVoxelizer`: povrch vzorkovaný po trojúhelnících, barva = barva materiálu × textura albeda v UV (zmenšená na 64 px)
  × barva vrcholu (průhledné části karet vynechány), ShaderMaterial podle běžných jmen parametrů; vnitřek uzavřených tvarů
  vyplněn (flood fill zvenku); stěny jen ven, sousední stěny stejné barvy (6 bitů/kanál) sloučené do obdélníků (greedy meshing).
  Rozlišení: kostka ≈ 2,5 px v místě přepnutí, nejvýš `voxel_cell_m` 0,5 m a `voxel_resolution` 32. Sdíleno pro stejnou síť + materiály.
- Nastavení: Project Settings `rendering/apge_lod/voxel_far|voxel_pixels|voxel_cell_m|voxel_resolution|voxel_min_radius_m`.
- Test: dům benchmarku 5 110 △ → voxely 2 232 △ (40 odstínů z textur), benchmark 2 336 instancí, 114 voxelových sítí.

## ADR-251 – Hloubka ostrosti jen pro vzdálené objekty
- Patch shaderů Godotu `bokeh_dof.glsl` a `bokeh_dof_raster.glsl` (apply_apge_native.py): pixel bez geometrie (obloha, mraky,
  hloubka 0 při reverse-Z) má nulové rozmazání → nebe a mraky zůstanou ostré, rozmazávají se jen vzdálené objekty.
- APGE Camera: náběh rozmazání nejméně 3/4 vzdálenosti začátku (dřív mohl být krátký → skok do plného rozmazání).
- Benchmark „Golden Hour“: ostrost do 250 m (dřív 60 m), síla 0,05 (dřív 0,12).

## ADR-252 – Streamovaný terén: vlákna, koryta, landuse
- Uzly čtyřstromu se počítají ve WorkerThreadPool (nejvýš 6 souběžně; výšky ze dlaždic, síť, sukně, výšky kolize),
  hlavní vlákno jen přidá hotové uzly (nejvýš 16 za snímek). Staré uzly zmizí, až když jejich plochu nekryje žádný počítaný.
- Koryta řek z `terrain_carve.bin` (index `carve_file`, dlaždice `carve_offset`/`carve_segments`: [řádek, sloupec, počet]
  + snížení v mm) se odečítají při dekódování dlaždice (blízko; dálkové řídké čtení bez koryt).
- Landuse: `world_meta.json` regionu → `terrain.landuse_map` (PNG, třída v R, 2 m/px, origin_local). Každý region má vlastní
  kopii materiálu terénu s mapou; uzel dostane materiál regionu podle středu. Shader: 15 tříd → váhy povrchů
  (tráva, hlína, skála, písek) + tón (asfalt tmavý, dlažba světlá, pole hnědé…), bilineárně mezi pixely, strmé svahy skalní.
- `APGEGrassLayer.landuse_classes` / `APGEFoliageLayer.landuse_classes`: třídy, kde vrstva roste (např. les = [1]);
  `APGETerrain.get_landuse_class(bod)` pro hru.
- Test Benešov Z (r-1_-1): les 48 %, louky 36 %, pole, zahrady, zástavba…; les jen na třídě les 106 tis. vs. 308 tis. bez filtru.

## ADR-253 – Štětce nad streamovaným terénem (vrstva úprav)
- Úpravy se neukládají do geodat: `<zdroj>/_apge_edits/h_x_z.bin` (rozdíly výšek float32 257 × 257) a `s_x_z.bin`
  (malba RGBA8) po dlaždicích; přičítají se při dekódování dlaždice i při řídkém čtení pro dálku. Přegenerování
  pipeline úpravy nesmaže.
- Štětce editoru (Raise/Lower/Smooth/Flatten/Roughen, Paint 4 povrchy + guma) ve streamovaném režimu volají
  `APGETerrain.stream_brush`; sdílené okraje dlaždic se mění ve všech dlaždicích (bez švů). Malba jde do CUSTOM0 vrcholů
  blízkých uzlů (krok ≤ 4 m), shader ji přičte ke splat textuře.
- Dotčené uzly se přepočítají ve vlákně, starý uzel zůstane do výměny (bez blikání); tráva a lesy v oblasti se obnoví.
- Undo/Redo: snímky dotčených dlaždic před tahem a po něm (`stream_set_edits`), soubory se ukládají na konci tahu.
- Test: zvednutí o 9 m na hraně dlaždic (obě strany stejně), malba, Undo smaže soubory, Redo, znovunačtení z disku.

## ADR-254 – Voda z dat regionů ve streamovaném terénu
- `APGETerrain.stream_water` (výchozí zapnuto), `stream_water_distance` 2,5 km: plochy z `<region>/water/water_areas.json`
  (ZABAGED obrysy s hladinou v bodech; duplicity v překryvu regionů podle „source“) se ve streamovaném režimu postaví
  jako `APGEWaterBody` (obrys po ≥ 3 m, rovné = jezero, svažité = hladina se spádem a proudem, ADR-238), nejvýš 2 za snímek
  od nejbližší; za 1,2 × dosahem se uvolní.
- Test Benešov r-1_-1: 55 ploch v dosahu, hladina rybníka 240,9 m nad terénem 239,2 m; po přesunu kamery 32.

## ADR-255 – Hybridní GI (obrazovka + voxely) z otestovaných částí Godotu
- Environment, APGE GI: `apge_gi_hybrid` (výchozí vypnuto) + kaskády (6), nejmenší buňka 0,3 m, dosah SSIL 5 m, energie 1.
  Běhová vrstva zapne na kresleném prostředí SDFGI (voxelové kaskády SDF pro velký otevřený svět: okluze, světlo oblohy,
  odrazová zpětná vazba 0,5) a SSIL (nepřímé světlo z obrazovky, ostrost 0,98, odmítání podle normál).
- Proč ne vlastní SSIL s bitovou maskou: Forward+ nemá buffer albeda, SSIL Godotu se skládá v osvětlení – správná cesta
  je patch `ssil.glsl` (slice-based visibility bitmask), ale bez GPU ho tu nejde ověřit; odloženo, dokud nebude možné
  porovnat obraz (uživatel pošle snímky).
- Benchmark: volba „Hybrid GI (SDFGI + SSIL)“, zapnutá v Ultra.

## ADR-256 – Budovy a silnice z dat regionu nativně ve streamovaném terénu
- `APGETerrainFeatures` (apge_terrain_features.*), vlastněno `APGETerrain`; vlastnosti `stream_buildings` (+ `_distance` 1500 m),
  `stream_roads` (+ `_distance` 1200 m). Buňky 256 m kolem kamery, sítě se počítají ve WorkerThreadPool (max 4 úlohy), hlavní
  vlákno přidá MeshInstance3D (+ ConcavePolygonShape3D pod tělo terénu u budov), vzdálené (> 1,2× dosah) se uvolní.
- Budovy: `buildings/index.json` → `buildings_X_Z.json` (spec_* se nečtou), duplicity mezi regiony podle `id`. Stěny od
  terrain_min − 0,4 m po okap, střechy z `roof_parts` (sedlová se štíty, valbová, plochá; sklon z pitch_deg omezený výškou),
  pod nimi půdorys zavřený na okapu; ploché střechy s atikou nad 6 m. Barvy podle kind/archetype (hash id), střecha z roof_color.
  Shader: procedurální okna po patrech (dům / velká okna u bytovek, kanceláří, panelů; kůlny a garáže bez), soklová tma, tašky.
- Silnice: `roads/roads.json` regionu se parsuje ve vlákně, až je kamera do dosahu + 256 m od bounds_local regionu; duplicity
  podle source + počtu bodů. Pás podle width_m, okraje nesmí pod terén (height_at), druh: hlavní (krajní a střední čáry),
  ulice, polní cesta (tráva uprostřed), pěšina, železnice (pražce, kolejnice); vodní toky se vynechají (APGEWaterBody).
- Ověřeno headless na r-1_-1: 272 budov, 39 buněk silnic, stěny míří ven, hřeben 2,93 m (data ≤ 3,06), paprsek trefí střechu.

## ADR-257 – Skutečné stromy z dat regionu (trees.bin) ve foliage vrstvách
- `APGEFoliageLayer.source`: Procedural / Data Trees (All / Conifers / Broadleaf). V datovém režimu `_gather` bere stromy
  z `vegetation/trees.bin` + `trees_index.json` všech regionů (buňka 256 m z prvního regionu, který ji má; dekódované buňky
  v cache `APGETerrainFeatures`), měřítko = výška z nDSM / výška modelu (0,15–4), výška paty z terénu (i po štětci),
  natočení z hashe polohy. Všechny úrovně (model, voxely 12³/6³, proxy) fungují beze změny.
- Sloupec typu: 0 listnáč, 1 jehličnan, +2 lesní strom (geo_pipeline ground_details FOREST_FLAG) → jehličnan = (v mod 2) > 0,5.
- Lidar najde jen nejvyšší koruny (~1 strom / 300–400 m²) → pro hustý les kombinovat datovou vrstvu s procedurální vrstvou
  s `landuse_classes` lesa.
- Headless r-1_-1: 74 266 stromů v regionu, v okolí kamery 2 505 (361 jehličnanů / 2 144 listnáčů).

## ADR-258 – Props, landmarks a keře z dat regionu nativně
- `APGETerrainFeatures` má třetí druh buněk „props“ (`stream_props`, `stream_props_distance` 600 m). Region se načte ve vlákně
  (props.json, streets.json, landmarks.json, vegetation/shrubs.json), buňka bere data z prvního regionu, který ji má.
- Procedurální modely sloučené do jedné sítě na buňku (vertex barvy, StandardMaterial3D) + kolize (kromě keřů): lampa, lavička,
  auto (paleta barev) / vrak, koš, balík sena, traktor, vlek, kontejner, paleta, květináč/záhon, cedule obce, dopravní značky,
  stožár VN, kříž/kalvárie, pomník, sloup, tovární komín, stožár, hřiště, hnojiště; keře jako nepravidelné elipsoidy.
  Čáry: dřevěné ploty (sloupky ≤ 2,5 m, 2 latě), drátěné ploty, zdi 1,8 m; zříceniny jako zdi různé výšky po obvodu;
  parkoviště: auta na stáních s `car`.
- Natočení jako GDScript streamery: body `rotation.y = yaw`, stání `−yaw + π/2`; výška paty z terénu (height_at).
- Headless r-1_-1: 5 237 předmětů v 600 m, vinutí všech sítí správné.

## ADR-259 – Univerzální import světa a veřejný formát regionu
- Cíl (pilíř 4): tvůrce přidá terén, města i celé státy z jakékoli země, nejen z ČÚZK. Formát regionu je teď veřejná
  specifikace `docs/REGION_FORMAT.md` (verze 1) – přesně to, co čte nativní `APGETerrain`; engine se nemění.
- `tools/geo_pipeline/import_world.py` + balík `world_import/`:
  - DEM: libovolný rastr s CRS (rasterio + pyproj), víc zdrojů s prioritou, hrubé modely (pixel > 4× cíl) kubicky.
  - Rámec světa `world.json`: `tmerc` (příčný Mercator se středem v počátku, pro jakoukoli zemi) nebo `krovak`
    (stejný jako ČÚZK pipeline – rozšíření světa Benešov Z). Další běhy do stejné složky rámec převezmou.
  - Vektory: OSM .pbf přes pyosmium (sestavení multipolygonů), .osm XML a Overpass JSON i bez pyosmium, GeoJSON ve WGS84
    nebo v lokálních metrech (ruční layout). Jeden průchod souborem → přihrádky po regionech na disku (`.import_cache`).
  - Převod tagů: budovy (archetyp, podlaží, výška, roof:shape/angle/colour; rozklad střechy `_decompose` z ČÚZK kroku),
    silnice/železnice/toky (typy enginu, šířky z width/lanes, povrch, mosty, tunely se vynechají), vodní plochy (hladina
    z DEM: jezero 10. percentil břehu, řeka po bodech), landuse 15 tříd, stromy natural=tree a tree_row.
  - Terén se zarovná jako v ČÚZK kroku flatten: voda −1,2 m, budovy podlaha −0,12 m, silnice −0,03 m, přechod 3 m.
    Výšky prvků ze surového terénu a hladiny přímo z DEM → sousední regiony se na hranici shodují.
  - Region 4096 m při 1 m: ~19 s a ~2 GB RAM (syntetický test); pro státy `--resolution 2`/`4`, `--area` polygon hranic,
    pokračování po přerušení (`.done`), `index.json` hotových regionů.
- Odhady, když data mlčí (podlaží podle archetypu, sedlová střecha u rodinných domů ≤ 450 m²), jsou konstanty v `convert.py`.
- Neumí (zatím): díry v půdorysech, budovy z `building:part`, props/landmarks z OSM, koryta (`terrain_carve`), stromy lesů
  (les = landuse → procedurální vrstva s `landuse_classes`), moře jako vodní plocha.
- Testy: `tests/test_world_import.py` (syntetický DEM v UTM + syntetické OSM): výšky vs. DEM ±0,15 m, švy dlaždic i regionů,
  budovy, dělení silnic po buňkách a jejich výška nad terénem, voda, landuse, stromy, opakovaný běh, čtečky OSM/GeoJSON.

## ADR-260 – Maska trávy a drobnosti na zemi z dat regionu nativně
- `APGETerrainTiles` načte `vegetation/grass_mask.png` regionu (world_meta → `vegetation.grass_mask`), `grass_mask_at()`
  vrací 0–1 (−1 bez masky). `APGEGrassLayer.use_grass_mask` (výchozí zapnuto) násobí výskyt → žádná tráva na silnicích,
  v budovách a ve vodě. Region bez landuse, ale s maskou, nedostane shader landuse (`use_landuse` jen s texturou).
- `APGETerrainFeatures`: čtvrtý druh buněk „details“ (`stream_details`, `stream_details_distance` 160 m). `details.json`
  regionu se načte ve vlákně, až je kamera do dosahu + 256 m; buňka z prvního regionu, který ji má.
  Procedurální tvary podle předpony názvu modelu (kámen, balvan, pařez, kláda, houby, kapradí, trs, květiny, semenáčky,
  keřík) sloučené do jedné sítě na buňku, materiál s vertex barvami a bez cullingu (listy a stébla jsou jednostranné).
  Kolize jen balvany, pařezy a klády. Výška paty z terénu (i po štětci).
- Import (ADR-259) teď vyrábí i `grass_mask.png` (tabulka GRASS_DENSITY z ground_cover, 0 pod budovami, silnicemi, vodou)
  a `details.json` (hustoty DENSITY/GROUPS z ground_details, deterministicky po buňkách).
- Headless: Benešov r-1_-1 (ČÚZK) 1 554 drobností v 160 m, tráva s maskou 10 098 vs. bez 20 943 instancí; OSM import téhož
  regionu 269 149 drobností, v enginu 1 519 v dosahu; bez úniků při ukončení. Vzhled neověřen v GUI.

## ADR-261 – Proces enginu vždy skončí (Windows)
- Příznak: po výběru projektu v Project Manageru hláška „Unable to initialize video driver“ (Vulkan); pomohlo až ukončit
  APGE ve Správci úloh. Příčina: předchozí proces (Project Manager, zavřený editor, spadlý start) se při ukončení
  zasekl v uvolňování ovladače GPU a dál držel zařízení, takže nový proces Vulkan nenastartoval.
- Oprava (`apply_apge_native.py` → `godot_windows.cpp`, `crash_handler_windows_signal.cpp`):
  - po `Main::cleanup()` proces končí `TerminateProcess` (bez odpojování DLL ovladačů); pojistka: vlákno, které proces
    ukončí 10 s po začátku úklidu, pokud se zasekne;
  - chyba startu (`Main::setup` ≠ OK, např. ovladač Vulkanu) → po zavření hlášky okamžité ukončení;
  - pád: obsluha signálu po výpisu backtrace proces ukončí; `SetErrorMode(SEM_NOGPFAULTERRORBOX)` + vlastní
    `SetUnhandledExceptionFilter` – žádný dialog Windows Error Reporting, který by nechal proces viset.
- Neověřeno na Windows v cloudu (jen překlad a import funkcí v exe); ověřuje uživatel.

## ADR-262 – Hustota lesa z dat a oprava čtení stromů z lidaru
- Chyba (od ADR-257): `trees.bin` regionů z ČÚZK pipeline obsahoval i stromy okraje regionu (r-1_-1: 74 266), ale offsety
  `trees_index.json` byly spočítané jen pro jádro (57 464) – `region_clip` ořízl jen index a kroky `clearance`/`sites`
  pak offsety přepočítaly podle něj. Engine četl po offsetech cizí stromy a zahodil je → u kamery skoro žádné stromy.
  - Engine: `APGETerrainFeatures::_load_tree_file` čte celý `trees.bin` regionu (1–2 MB) a dělí stromy podle jejich
    polohy; bere jen buňky, které soubor podle indexu vlastní (bez duplicit se sousedem). Funguje i se starými daty.
  - Pipeline: `region_clip.clip_trees` přepíše `trees.bin` i index jen na chunky jádra (offsety podle polohy);
    `fix_trees_index.py <složka regionů>` opraví hotové regiony. Test `tests/test_region_clip_trees.py`.
  - Benešov r-1_-1, kamera v lese: stromů z dat 1 550 → 48 155.
- Doplnění lesa: `APGEFoliageLayer.data_fill` (výchozí 4), `data_fill_radius` (2,5–7,5 m), `data_fill_scale` (0,35–0,8 ×
  rodič). Kolem každého stromu s příznakem „lesní“ (+2) N menších stromů stejného druhu (filtr vrstvy platí i pro ně),
  deterministicky z polohy rodiče (zlatý úhel + náhoda) – každá úroveň LOD i buňka spočítá totéž (sběr z obdélníku
  zvětšeného o poloměr). Jen do landuse les/křoviny (bez landuse rozhoduje maska trávy ≠ 0), sklon podle vrstvy.
  Benešov: 48 155 → 193 815 stromů (×4,02) v blízké a voxelové úrovni. Podrost (keříky, kapradí) dodávají drobnosti ADR-260.
- Neověřeno v GUI: vzhled a výkon na GPU (4× víc instancí v lese).

## ADR-263 – Props a nádvoří z OSM, díry v půdorysech budov
- Import (`world_import/convert.py`, `region.py`): body OSM → `props/props.json` (typy enginu z ADR-258):
  `highway=street_lamp` lampa, `amenity=bench`/`leisure=picnic_table` lavička, `waste_basket` koš, `recycling` kontejner,
  `waste_disposal` popelnice, `historic=wayside_cross`/`man_made=cross` kříž, `memorial`/`monument` pomník,
  `man_made=chimney` komín, `mast`/`tower` stožár, `power=tower` sloup vedení, `playground=*` a `leisure=playground`
  herní prvky, `highway=bus_stop` cedule (+ lavička při `bench=yes`), dopravní značky a informační tabule cedule.
  Lampy, lavičky, cedule a koše bez `direction` se natočí čelem k nejbližší silnici do 40 m (jako ČÚZK krok props).
  `barrier=fence` → ploty (drátěné podle `fence_type`), `barrier=wall|city_wall|retaining_wall` → zdi v
  `landmarks/landmarks.json`. Čáry po buňkách 256 m, výšky z výsledného terénu. Seznam čtených klíčů OSM rozšířen
  (barrier, man_made, historic, power, playground, tourism) – nutné nové načtení vektorů (bez `--reuse-vectors`).
- Budovy: volitelné pole `holes` = vnitřní kruhy (nádvoří) z multipolygonů OSM (≥ 4 m²). Engine: stěny do nádvoří
  (normála do díry) a střecha s otvorem – díry se připojí k obrysu můstkem 2 mm k viditelnému vrcholu (od největšího x)
  a výsledek se trianguluje ear clippingem; nepřipojitelná díra se vynechá. Budova s dírou má zatím plochou střechu
  (rozklad šikmé střechy na obdélníky díry nezná).
- Headless: syntetická škola s nádvořím – paprsek v nádvoří na zem (−3,56), nad křídlem na střechu (5,56); import testy
  props (výška, natočení lavičky k silnici, kříž, drátěný plot, zeď).

## ADR-264 – Části budov (building:part) a moře z pobřeží OSM
- Části budov: import čte i plochy `building:part` (Simple 3D Buildings). Obrys budovy, ve kterém leží části
  (reprezentativní bod části uvnitř), se nekreslí; kreslí se jeho části se společnou podlahou (`base_y` z obrysu).
  `height` = od země po vrchol, `min_height` / `building:min_level` × 3 m = spodek objemu; část bez výšky i podlaží
  dostane výšku obrysu. Pole budovy: `min_height_m` (spodek nad podlahou), `part_of` (zdroj obrysu, "" = samostatná část).
- Engine: budova s `min_height_m` > 0,05 je „visící“ objem – stěny od `base_y + min_height_m`, zespodu víko (převisy,
  horní patra věží, mosty mezi budovami); terén se pod ní nezarovnává.
- Moře: `natural=coastline` (pevnina vlevo ve směru čáry). Čáry oříznuté na region + okraj se polygonizují s hranicí
  obdélníku, plocha napravo od nejbližšího úseku pobřeží je moře (ostrovy jsou díry – terén se pod nimi nesnižuje).
  Bez pobřeží v regionu je celý region moře, jen když to tvrdí DEM (medián ≤ 0,5 m a > 90 % vzorků ≤ 1 m).
  Hladina 0 m n. m., terén pod mořem −1,2 m, landuse třída voda. Vodní plocha jen pro jádro regionu se zdrojem
  `OSM coastline sea r<x>_<z>#n` (engine slučuje plochy podle zdroje – sousední regiony by se jinak zahodily).
- Headless: kostel z lodi (12 m) a věže (35 m, jehlanová střecha) – obrys se nekreslí, věž paprskem 41,35 m nad terénem
  9,09; převis min_height 6 m – paprsek zespodu narazí na 6,15 m nad terénem; syntetické pobřeží – moře jen na
  straně moře, terén pod hladinou, v enginu 4 vodní plochy.

## ADR-265 – Dokončení importu z OSM, oprava bílých stromů, snímky přes softwarový Vulkan
- Šikmé střechy u budov s nádvořím: `building_appearance._decompose` kreslí do rastru i díry polygonu (zpětně
  kompatibilní, pomůže i ČÚZK datům) → střešní obdélníky nádvoří nezakryjí; import už nevynucuje plochou střechu.
- Kopule a cibule: `roof:shape=dome|onion` → nové tvary v `roof_part` enginu (rotační plocha nad obdélníkem části,
  elipsa v půdorysu; kopule = čtvrt elipsy, cibule = baňka 1,25× se špičkou). Výška střechy: kopule ½ rozpětí (max. 20 m),
  cibule 1,3× rozpětí (max. 25 m). Dříve se kreslily jako valba.
- Potoky a řeky z čar (`waterway=river|stream|canal`, šířka ≥ 1,5 m): pás vody o šířce toku (mimo existující vodní
  plochy), hladina = průběžné minimum DEM po proudu − 0,25 m (z celé čáry → sousední regiony navazují), koryto
  0,5–2 m pod hladinou. Vodní plocha jen pro jádro, zdroj `OSM w<id> r<x>_<z>#k`, `flowing`.
- Oprava: vestavěný smrk v blízké úrovni byl **bílý** – vertex barvy nesou jen stínování a `foliage_color` se použila jen ve
  vzdálených úrovních. Vrstva bez vlastního modelu má kopii sítě s listím v barvě vrstvy (`get_near_mesh`); přepsání
  materiálu instance MultiMesh nepomohlo. Odhaleno až snímkem obrazovky.
- Nový způsob ověřování: Xvfb + mesa lavapipe (softwarový Vulkan) → `godot --rendering-driver vulkan` v cloudu,
  `tools/engine_build/tests/shot.gd` ukládá snímky. Vzhled odpovídá Forward+, výkon ne. Testy přesunuty do
  `tools/engine_build/tests/` (README).
- Ověřeno snímky: syntetický kostel (loď + věž), Benešov r-1_-1 shora (silnice, budovy, auta, ploty, les) a z lesa
  (doplnění lesa, kapradí, kameny, tráva). Headless: kopule 26 m, potok pod hladinou, předchozí testy.

## ADR-266 – FFT oceánu na GPU (compute shadery), látka zůstává na CPU
- `APGEOceanGPU` (`apge_ocean_fft_gpu.*`): 3 kaskády 256×256 (CPU má 128). Spektrum h0 a disperze se počítají na CPU
  (stejný kód a seed jako dřív, jen při změně větru) a nahrají se do textur; každý snímek 3 compute shadery přes
  RenderingDevice: h(k,t) → 4 komplexní pole ve 2 RGBA32F texturách, IFFT řádků a sloupců (Stockham radix-2 ve sdílené
  paměti, jedna pracovní skupina na řádek), dokončení (posun spektra, choppiness, derivace, pěna z jakobiánu).
  Výstup jde přímo do shaderu vody jako `Texture2DRD` – bez kopie přes CPU.
- Vztlak (`get_height_at`): výšky se čtou zpět asynchronně (`texture_get_data_async`) 10× za sekundu, CPU je má o 1–2
  snímky později, nikdy nečeká na GPU.
- Záloha: bez RenderingDevice (Compatibility, headless) nebo při chybě kompilace shaderu běží původní CPU výpočet
  (128², vlákno, 20 Hz). Vypínač `apge/water/ocean_gpu` (výchozí zapnuto).
- Ověření (lavapipe): `APGEOceanGPU.self_test(t)` porovná GPU s CPU při stejném rozlišení – max. odchylka 1·10⁻⁶ m
  při vlnách 4,5 m (t = 0; 3,7; 1234,5 s). Snímek oceánu z GPU i CPU cesty vypadá stejně, výška pro vztlak se mění v čase.
  CPU výpočet 256² trvá ~42 ms na snímek (tady 2 jádra), proto na CPU zůstává 128² / 20 Hz.
- Látka (XPBD) zůstává na CPU: měření `cloth_bench.gd` – 1 089 částic 1,1 ms, 4 225 částic 3,7 ms, 16 641 částic 11,8 ms
  na snímek (ve vlákně, 2 jádra). Běžný oděv má stovky až nízké tisíce částic. GPU verze by potřebovala barvení
  omezení, přestavbu topologie při trhání a čtení zpět kvůli síti (Godot nemá zápis compute do vertex bufferu
  ArrayMesh) – zisk by snědlo kopírování. Znovu otevřít, až bude potřeba stovek látek najednou.
- Neověřeno: výkon na skutečné GPU a vzhled ve Forward+ na PC uživatele.

## ADR-267 – Stavba buněk lesa ve vláknech místo compute shaderu
- Bod 7 sekce 7 („GPU rozmísťování lesů“) vyřešen jinak: výpočet buňky (`_gather` – rozmístění stromů, doplnění lesa,
  data MultiMeshe, síť proxy) běží ve `WorkerThreadPool`, hlavní vlákno jen vytvoří objekty RenderingServeru. Dříve
  se vše počítalo na hlavním vlákně s rozpočtem 3 ms na snímek.
- Proč ne compute shader: rozmístění čte streamovaný terén (dlaždice r16 s úpravami štětcem, landuse, maska trávy,
  stromy z lidaru) – vše je v paměti CPU po dlaždicích. GPU verze by musela tyto vrstvy nahrávat do textur a hlídat
  jejich změny; výsledek pak stejně musí do MultiMeshe. Změřeno: 194 000 stromů Benešova = ~1,2 µs na strom na CPU,
  ve vláknech se to hlavního vlákna netýká.
- Platí jen pro streamovaný terén; malá heightmapa (data se mění štětcem a `resize`) zůstává synchronní s rozpočtem.
- Bezpečnost vláken: úloha nese kopii `Ref` vrstvy; `invalidate()` (štětec) označí rozpracované úlohy v oblasti za
  zastaralé a buňka se spočítá znovu; `clear()` a `rebuild()` terénu počkají na všechny úlohy, než se dlaždice
  otevřou znovu; cache stromů z dat (`gather_trees`) má mutex. Max. úloh = 2 × počet vláken (min. 4).
- Měření (`forest_bench.gd`, data Benešova, headless, 2 jádra, hlučné): stejný počet stromů (193 815), zaplnění
  1,18 s místo 1,37–1,52 s, průměrný čas `_process` 23–44 ms místo 76–109 ms (zahrnuje i ostatní streaming).
- Neověřeno: plynulost při pohybu kamery na PC uživatele.

## ADR-268 – SSIL s viditelnostní bitovou maskou
- Patch `ssil.glsl` (přes `apply_apge_native.py`): podle Therrien, Levesque, Gilet 2023 („Screen Space Indirect
  Lighting with Visibility Bitmask“). Místo nezávislých vzorků disku se po řezech polokoule (2–4 řezy × 2 strany ×
  3–4 kroky) sleduje 32 úhlových sektorů; vzorek přidá světlo jen za sektory, které ještě nic nezakrylo, a každý
  povrch má konečnou tloušťku (max(0,15 m; 12 % poloměru)) → světlo prochází kolem tenkých předmětů a za překážkou
  se nepřičítá dvakrát. Světlo se bere jako dřív z minulého snímku (reprojekce, mip 5), stejné potlačení světlušek
  a odmítání podle normály.
- Kvalita Ultra (adaptivní) dostane 4 řezy × 8 vzorků místo adaptivní dávky; základní průchod a mapa důležitosti
  zůstávají (výstup se nepoužije – drobná zbytečná práce, kód Godotu zůstává beze změny).
- Vypínač `rendering/environment/ssil/apge_bitmask` (výchozí zapnuto, po restartu); vypnuto = původní SSIL Godotu 1:1.
- Ověřeno snímkem přes lavapipe (`tools/engine_build/tests/ssil_shot.gd`, červená stěna a krabice na bílé podlaze):
  odraz červené je soustředěný u styku s podlahou, bez halo kolem sloupků. Opraveno během ladění: znaménko úhlu
  horizontu (první verze dávala skoro nulové světlo).
- Neověřeno: výkon na GPU a vzhled v lese / ve městě na PC uživatele.

## ADR-269 – Prostorové vlny: jemná síť u kamery, vlny podle větru a rozběhu
- Problém (uživatel 26. 11.): hladina vypadala jako plocha. Jezera a řeky měly síť s hranou 12 m a vlny ve vrcholech
  ~1 cm (4 Gerstnerovy vlny bez fyzikálního měřítka); oceán měl u kamery vrchol jen každé 2 m, takže 13m kaskáda FFT
  byla jen v normálách.
- Jezera a řeky (`APGEWaterBody` Lake/River, i plochy ze streamovaných dat): kolem kamery jemné dlaždice 24 m s krokem
  0,5 m (`detail_waves`, `detail_radius_m` = 60, `detail_spacing_m` = 0,5). Dlaždice vzniká ořezem trojúhelníků hrubé
  sítě čtvercem (Sutherland–Hodgman) a dělením nejdelší hrany; atributy (proud, vzdálenost od břehu, spád hladiny)
  se interpolují. Hrubá síť kreslí vše mimo kruh, dlaždice jen uvnitř (`instance uniform detail_lod` + `discard`
  podle stejné kružnice), posun vrcholů k okraji kruhu plynule do nuly → bez švu. Střed se posouvá po 4 m až
  po postavení všech dlaždic (u kamery nikdy díra); vysoko nad vodou se dlaždice nestaví.
- Vlny: spektrum JONSWAP podle větru U (`weather_wind`) a rozběhu F: Hs = 0,0016·U²/g·√(gF/U²), ωp = 22·(g²/UF)^⅓,
  omezeno plně vyvinutým mořem; 10 Gerstnerových složek 0,75–2,6 ωp ve směrech ±70° od větru, amplitudy podle tvaru
  Pierson–Moskowitz tak, aby součet dal přesně Hs. Rozběh = úhlopříčka plochy, u úzkých ploch 8·plocha/obvod
  (řeky z dat nedostanou mořské vlny). Příklad: vítr 8 m/s, rybník 700 m → Hs ≈ 11 cm, délka vlny ≈ 1,9 m.
  Normála se počítá ze stejných vln v každém pixelu (i na hrubé síti). CPU kopie `waves_cpu` pro vztlak.
- Oceán: síť 321×321, do ±40 m od kamery přesná mřížka 0,5 m, dál spojitě řidší do 4 km; posun sítě s kamerou
  po 1 m (vrcholy u kamery na stejných místech → vlny neplavou). Daleko se normála stáčí k hladině a roste drsnost
  (textury FFT nemají mipmapy → jinak třpyt).
- Zdroj vodního shaderu je od teď `apge_water_shaders.gen.h` (staré .gdshader ve `world/` se mažou s bodem 9).
- Ověřeno snímky přes lavapipe (`tools/engine_build/tests/waves_shot.gd`, a řeka v datech Benešova přes `shot.gd`):
  oceán s viditelným vzdutím, jezero s prostorovými vlnami u kamery, řeka bez děr a švů.
- Neověřeno: výkon na GPU (dlaždice ~5–6 tis. trojúhelníků, kolem kamery ~30 dlaždic), vzhled na PC.

## ADR-270 – Pěna, odrazy scény, světlo z GI a počasí ve vodě; oprava natočení hladiny
- Oprava (zásadní): trojúhelníky jezer, řek i oceánu měly opačné pořadí vrcholů, takže se shora kreslila větev
  „pohled zespodu“ – plochá barva bez lomu, průhledu na dno a pěny (část dojmu „voda je jen plocha“). `make_mesh`
  teď natočí každý trojúhelník přední stranou nahoru.
- Společné části shaderů (`apge_water_common.h`, vkládá se do jezer/řek i oceánu):
  - pěna `water_foam`: bubliny ve 3 měřítkách (Voronoi), protažené po proudu/větru, krajka s dírami, hustá pěna
    má vnitřní strukturu; pokrytí 0–1 určuje, kolik plochy je bílé;
  - odrazy `water_ssr`: paprsek odražený od hladiny se hledá v hloubce scény a bere barvu snímku, která už obsahuje
    RT stíny, RT/APGE GI a AO (efekty běží po neprůhledné geometrii) → ve vodě se zrcadlí osvětlený svět; paprsky
    pod hladinu a ke kameře padají na odraz oblohy;
  - `water_gi`: mapa odrazů APGE GI kolem bodu zabarví rozptyl ve vodě (osluněné břehy);
  - `water_weather_tint`: zatažená obloha (`sun_visibility`) vodu zešedí a ztmaví.
- Osvětlení: rozptyl ve vodě a pěna jsou teď ALBEDO (svítí na ně slunce, GI, obloha, stíny), průhled na dno a
  odraz scény zůstávají EMISSION (už osvětlený obraz) → voda reaguje na denní dobu, GI i noc.
- Jezera a řeky: čepice podle Monahana (podíl bílé hladiny ~U^3,4) na nejvyšších hřebenech; peřeje – sklon hladiny
  se ukládá do `COLOR.a` (1 = spád ≥ 3 %), rychlejší proud, stojaté vlny ve vrcholech, bílá voda v plackách a u
  kamenů/mělčin (malá tloušťka + rychlý proud), provzdušněná voda tyrkysovější; po dešti (`ground_wetness`) řeka
  zrychlí a zkalí se.
- Oceán: pěna z jakobiánu FFT + čepice tam, kde je hřeben se sklonem nad mez strmosti (0,22–0,5) – množství podle
  Monahana (7 m/s skoro nic, 16 m/s ~6 %), stará pěna jako krajka po větru; déšť zčeří hladinu a zmatní ji.
- Nové vlastnosti vody: `foam_amount`, `whitecaps`, `reflections`.
- Ověřeno snímky přes lavapipe (`waves_shot.gd`: oceán 16 m/s, řeka se spádem 4 % a kameny, jezero 12 m/s,
  jezero v dešti při zatažené obloze). Neověřeno: vzhled s RT a APGE GI zapnutými (lavapipe nemá RT), výkon na GPU.
- Známé: čepice oceánu mají zatím dost ostré okraje (spíš bílé skvrny než krajka); dlouhé vlnobití se nepřelamuje
  (výšková mapa neumí převis vlny).

## ADR-271 – Realističtější řeky a pěna, modulární nastavení vody, řasy, odpad a plovoucí větve
- Podnět uživatele (26. 11.): voda nevypadá realisticky, hlavně pěna a řeky; chce nastavovat barvy (přechody,
  hladina, pod vodou), zákal, průhlednost a mít na hladině řasy, odpad, větve.
- Testovací scéna `tools/engine_build/tests/river_shot.gd`: koryto se štěrkovým dnem a břehy, klidný úsek a peřeje
  se spádem 4 %, kameny, smrky na březích (odrazy), modrá obloha; volby `debris`, `rain`.
- Barva hladiny: rozptyl už není osvětlená vrstva navrchu (dělala z vody mléko), ale barva vody × jas okolí
  (průměr obrazu – den/noc/zatažení/GI scény) + APGE GI; čistá voda rozptyluje málo, dno je vidět.
- Modulární barvy (Inspektor, skupina Color): `shallow_color` → `deep_color` s přechodem `color_depth_m` (barva
  hladiny shora podle hloubky), `scatter_color` = barva pod vodou (pohled zespodu, potápění), `clarity_m`
  = průhlednost (do kolika metrů je vidět dno, škáluje pohlcování), `turbidity` + `murk_tint` = zákal a jeho barva,
  `absorption` pro pokročilé. Sladká voda má výchozí zelenohnědý tón místo mořské tyrkysové.
- Pěna: textura buňkového šumu ve 3 měřítkách unášená proudem dvoufázově (plyne s vodou), měkký přechod
  (řídká pěna průsvitná), slabé pokrytí nevytváří zrnění; u břehu jen tam, kde ji tvoří vlny nebo proud.
- Kaustiky na dně: místo pravidelné sítě buněk zvlněná vlákna (iterovaná deformace, dvě natočená měřítka).
- Hladina: odraz scény s uhlazenou normálou (protažené odrazy stromů), drobné vlnky daleko slábnou (bez zrnění).
- Skupina Surface: `algae_amount`, `algae_color` (okřehek/řasy v klidné vodě u břehů, pomalu unášené),
  `debris_amount` (listí, větvičky, kousky plastu na hladině, unášené proudem), `floating_branches` + `branch_length_m`
  (3D větve v MultiMeshi, plavou po proudu a s větrem, houpou se na vlnách, v peřejích se točí; po opuštění vody se
  objeví jinde na hladině), dále `foam_amount`, `whitecaps`, `reflections`, `caustics`.
- Doladění: řasy tmavší s proměnlivým odstínem (místy hnědavé), čepice oceánu s měkčím okrajem (širší pásmo sklonu).
- Ověřeno snímky přes lavapipe. Neověřeno: vzhled s RT/GI, výkon na GPU, větve v oceánu (zatím jen jezera a řeky).

## ADR-272 – Nástroje světa: obrazovka World, kategorie uzlů, ikony
- Rozhodnutí uživatele (26. 11.): nástroje pro tvorbu světů mají být v režimu 3D pohledu i na vlastní kartě World;
  APGE uzly v seznamu „Create New Node“ ve složkách podle kategorií bez změny dědičnosti; první přednost má import
  reálných dat a optimalizace.
- Seznam uzlů a zdrojů (patch `editor/gui/create_dialog.*`): nahoře složka APGE › World / Terrain / Nature / Water /
  Weather / Physics / Rendering / Other / Internal (Internal sbalená – běhové uzly, které vytváří engine sám).
  Kategorie podle tabulky v patchi, neznámé APGE třídy podle názvu (Map/World/Region/Road/Prefab → World, jinak Other);
  platí i pro GDScript třídy s předponou APGE. Hledání funguje dál, složky nejdou vytvořit (OK zakázané).
- Ikony: 23 SVG ve stylu Godotu (`tools/engine_build/apge_native/icons/`, `apply_apge_native.py` je kopíruje do
  `editor/icons/`) – terén, voda, vodopád, bóje, počasí, látky, vlasy, LOD, vrstvy trávy a lesa, efekty, World.
- Karta World (`apge_world_editor.*`, C++ EditorPlugin s hlavní obrazovkou):
  - Overview: výběr APGETerrain ve scéně / přidání nového, složka dat světa → `stream_source` (Undo), údaje rámce
    (`world.json` / ČÚZK), počet regionů a plocha, mapa regionů s náhledem landuse (třída z červeného kanálu, oříznuto
    na jádro), poloha kamery editoru, klik = výběr regionu, dvojklik = kamera 3D pohledu nad místo.
  - Import real data: cesta k `import_world.py` (hledá se vedle exe a nad projektem), kontrola Pythonu a chybějících
    balíčků, „Install packages“ (pip --user), seznamy DEM / OSM / GeoJSON, počátek (střed DEM nebo lat/lon), výřez
    WGS84, rozlišení 0,5–4 m, jen vybrané regiony, přestavba, znovupoužití vektorů, náhled regionů (`--list`),
    stavba na pozadí (proces + vlákno čte výstup, UTF-8), průběh podle regionů, zrušení (hotové regiony zůstanou),
    „Stream result in terrain“.
  - Optimization: živé hodnoty (FPS, čas snímku, draw calls, primitiva, video paměť, objekty, dlaždice terénu, uzly
    streamingu, budovy, silnice, props, drobnosti, voda, stromy z dat, instance lesa a trávy), předvolby Low / Medium /
    High (= výchozí) / Ultra pro dohledy vrstev terénu, trávy a lesa (Undo), vypínače streamovaných vrstev.
- Ověřeno v editoru přes Xvfb + lavapipe: seznam uzlů ve složkách, karta World se všemi třemi částmi, import
  z UI postavil 4 regiony z DEM Benešova. Neověřeno na Windows (cesty, `py` launcher, pip).

## ADR-273 – Nástroje světa v 3D pohledu: sochání, malování, rozsyp
- Panel „World Tools“ vlevo v 3D pohledu (`apge_terrain_editor.*`, přepsáno), viditelný jen s vybraným APGETerrain;
  posuvný, ikony ve stylu Godotu (13 nových SVG `APGETool*`), popis nástroje a nápověda dole.
- Režimy Sculpt / Paint / Scatter; nástroj z jiného režimu se vypne. Ovládání: LMB = použít, Shift = opak
  (zvednout↔snížit, povrch→automatický, rozsyp→mazání), Alt+klik = kapátko výšky (přepne na „Set height“),
  `[` `]` a Ctrl+kolečko = poloměr. Kurzor: kruh po terénu + vnitřní kruh tvrdosti, barva podle režimu.
- Sochání: zvednout, snížit, vyhladit, srovnat (na výšku prvního kliku), rampa (tah A→B, rovný sklon pro cesty),
  nastavit výšku (přesná hodnota), zdrsnit, eroze (sesyp strmých míst + zanášení prohlubní), terasy (krok v m).
  Tvrdost štětce (0–1) mění okraj otisku. Funguje na heightmap terénu (Undo přes `heights`/`splat`) i na
  streamovaném terénu (`APGETerrainTiles::brush`, nové nástroje 20 eroze a 21 terasy, `brush_hardness`; Undo přes
  `stream_set_edits`). Výpočty eroze a vyhlazení čtou z kopie → výsledek nezávisí na pořadí průchodu.
- Malování: tráva, hlína, skála, písek, „Auto“ (zpět na automatický povrch podle sklonu/výšky/landuse).
- Rozsyp: model = Mesh nebo scéna (první MeshInstance3D); pravidla hustota na 100 m², měřítko min/max, max. sklon,
  zarovnání k terénu, zapuštění, náhodné otočení. Ukládá se do scény: `APGETerrain/Scatter/<model>/c_X_Z`
  (MultiMeshInstance3D na buňku 64 m = jeden draw call, ořez pohledem, skrytí za 1,2 km s přechodem). Shift maže
  instance modelu v kruhu. Undo celého tahu (kopie MultiMesh před/po). První klik vždy položí aspoň 1 instanci.
- Ověřeno v editoru přes Xvfb: panel ve všech režimech, simulovaný tah „Raise“ zvedl terén 27,24 → 30,40 m,
  tah „Scatter“ položil 56 instancí do 4 buněk. Neověřeno: streamovaný terén na PC, Undo v GUI, Windows.
- Další části bodu 11: štětce trávy/lesa (hustota vrstev), křivky silnic a řek.

## ADR-274 – Štětce hustoty trávy a lesa, křivky silnic, cest a řek
- Vrstva hustoty vegetace RG8 (tráva, les; 128 = výchozí, 0 = nic, 255 ≈ 2×): heightmap `APGETerrainData.vegetation`,
  streamovaný terén `_apge_edits/v_X_Z.bin` (Undo přes `stream_set_edits`, pole úprav má 3. prvek).
  `APGETerrain::vegetation_at`, `rebuild_vegetation`. Tráva nad 1× bere až 2× kandidátů, les přidá druhého kandidáta
  v buňce mřížky; pod 1× ubírá i stromy z dat (lidar) a doplněný les.
- Panel World Tools › Paint › Vegetation: „Grass density“ (40), „Forest density“ (41), cílová hustota 0–2×, Shift = odstranit.
- Uzel `APGEWorldPath` (Path3D, body gizmem): druh Road / Trail / River, šířka, krajnice/břeh, hloubka koryta,
  „follow terrain“ s vyhlazením nivelety (řeka nikdy do kopce), povrch, odstranění vegetace, voda. Lišta v 3D pohledu:
  „Apply to Terrain“ (Undo: výšky, malba, vegetace, křivka, voda) a „Snap Points to Ground“. Řeka: parabolické koryto
  pod hladinou, břehy nad hladinou (svah 1 : 1,4), body křivky = hladina, potomek APGEWaterBody (River) po křivce.
  Profil koridoru `APGEPathProfile` (segmenty v mřížce 32 m) sdílí heightmap i streamovaný terén (`path_edit`).
- Ověřeno: headless (tráva 73 k → 146 k při 2×, les 2 398 → 1 218 při 0,5×; streamovaný Benešov: tráva 15 424 → 7 534
  po vyčištění kruhu 60 m; silnice srovnala terén, řeka koryto 2,1 m pod hladinou, monotónní spád), editor přes Xvfb
  (lišta, voda vytvořena, les vyčištěn podél řeky). Neověřeno: vzhled vody v korytě, Windows GUI.


## ADR-275 – Vstupy do budov z dat (odloženo, vypnuté)
- Engine: otvor ve zdi přízemí s ostěním, zapuštěné dveře (plné / prosklené dvoukřídlé / vrata podle archetypu),
  práh a schody k terénu, stříška nebo markýza; pás bez procedurálních oken kolem dveří, dveře do sloupce oken.
  Hrana: 1. `entrances` z dat (`pos`, `kind` main/service/garage, `width_m`), 2. `entrance_dir` (strana k silnici),
  3. nejdelší stěna; přeskočí se sdílená stěna se sousedem (bod před ní v jiné budově), zasypaná stěna a úzký výstupek.
  API `APGETerrain.get_stream_building_entrances(center, radius)` (globální pozice, normála, rozměr, druh, id budovy).
- Pipeline (`import_world`): uzly OSM `entrance=*` přichycené na obrys (≤ 1,5 m) → `entrances`; `entrance_dir` k nejbližší
  silnici (≤ 60 m) i pro OSM. Formát regionu: nové volitelné pole `entrances`.
- **Uživatel 26. 11.: odloženo** – nejdřív základní funkce a vizuál. Proto `stream_building_entrances = false` (výchozí).
- Ověřeno: headless OSM Benešov 420 budov → 420 vstupů bez chyby; pytest import 14/14. Neověřeno v GUI.

## ADR-276 – Import Quixel Megascans (Bridge export i ZIP z Fab)
- Nativní `APGEMegascans` (RefCounted, i skriptem/headless) + sekce World › Megascans v editoru (složka Bridge,
  „Add Fab ZIPs…“, velikost textur 1K–8K, LOD, kolize, normály Auto/OpenGL/DirectX, cílová složka, import po assetu).
- Rozpoznání: JSON Bridge (`semanticTags.asset_type`, `categories`), jinak obsah (síť + opacity + translucency = rostlina).
  Mapy podle názvu (Albedo/BaseColor/_B, Normal/_N, Roughness/Gloss, AO, ORM/ARM, Displacement/Height, Opacity,
  Translucency, Metalness); u normál podle LOD vybraná LOD; NormalDX → převrácení G.
- Výstup do `res://assets/megascans/<název>/`: PortableCompressedTexture2D (BC v editoru, bezeztrátově bez kompresoru),
  ORM zabalené z AO/drsnosti/kovu, ORMMaterial3D (rostliny: alpha scissor + alpha to coverage, obě strany, prosvítání;
  povrchy: deep parallax), síť zvolené LOD (všechny díly, tangenty dopočítané), scéna s kolizí (auto: konvexní / trimesh
  nad 4 m), u rostlin a 3D assetů `APGEFoliageLayer` s výchozími vzdálenostmi úrovní, `megascans_asset.json`.
- Další LOD, clustery a voxelová dálková verze přes APGELODSystem (zapíná ho i předvolba kvality ADR-277).
- Ověřeno: headless na syntetických assetech ve struktuře Bridge/Fab (31 kontrol). Neověřeno: skutečné assety
  Megascans, FBX z Bridge (čte se přes FBXDocument/ufbx), vzhled na GPU.

## ADR-277 – Předvolby kvality vykreslování a dynamické rozlišení
- Nastavení projektu `rendering/apge/quality/preset`: Custom · Performance · Balanced · Realistic RTX · Cinematic RTX
  (+ `target_fps`, `dynamic_resolution`, `min/max_render_scale`, `override_environment`). Uzel `APGEQuality` se ve hře
  vloží sám (jako LOD systém).
- Viewport: FSR 2 (TAA/MSAA vypnuto), stíny 2–8K a měkkost, anizotropie, `mesh_lod_threshold`, kvalita SSAO/SSIL/SDFGI
  a objemové mlhy. Prostředí (jen v paměti hry, nebo tlačítkem „Apply to scene Environment“ s Undo v editoru):
  SSAO, SSIL, SDFGI (4/6 kaskád), SSR, objemová mlha, AgX, hybridní GI, kontaktní stíny, APGE RT (AO, stíny, odrazy;
  Cinematic + RT GI, víc paprsků).
- Dynamické rozlišení: měření času GPU, měřítko FSR 2 ~ odmocnina poměru rozpočtu, při omezení CPU se nesnižuje.
  Cílové FPS: Cinematic 30, Realistic 45, ostatní 60 (RTX 3060 = Realistic/Cinematic).
- Předvolba ≠ Custom zapíná APGELODSystem (auto LOD, clustery, okludery, voxely do dálky).
- Ověřeno headless (předvolby prostředí, FSR 2, měřítko). Neověřeno: FPS a vzhled na RTX 3060.

## ADR-278 – Ikony ve stylu Godotu pro všechny APGE uzly
- `tools/engine_build/apge_native/icons/*.svg` (16 × 16, barvy Godotu: Node3D červená, Node/Resource šedobílá):
  nově runtime uzly prostředí/atmosféry/mlhy/kamery/GI/RT, oceán GPU, Megascans, Quality, Character, Interactable,
  hlavní obrazovka APGE (`APGEScreen`) a GDScript uzly z `addons/apge` (Player, Marker, Trigger, ZombieSpawner,
  MapPreview, WorldView, GameTerrain, Environment, Fog, ScanStreamer, Lod); opraveny duplicitní ikony
  (GI = RT efekt, kontaktní stíny = voda). `plugin.gd` bere ikonu APGE, u starého exe zálohu z Godotu.

## ADR-279 – Hráč FPP/TPP ve stylu GTA (APGECharacter) a APGEInteractable
- Nativní `APGECharacter` (CharacterBody3D): kapsle, model (PackedScene), kamera TPP přes rameno se zpožděním,
  kolizí (koule od pivotu), automatickým srovnáním za záda a FOV při sprintu; FPP v kosti hlavy (tělo jen vrhá stín),
  přepnutí V / Back. Pohyb: chůze (Alt / páčka), běh, sprint (Shift / L3), skrčení (C / B, kontrola stropu), skok
  (mezera / A), přelez překážky do 1,2 m (skok proti zdi), plavání v APGEWaterBody. Akce `apge_*` se přidají do
  Input Map, jen když v projektu chybí.
- Animace: libovolný model s AnimationPlayer; názvy se rozpoznají (Quaternius UAL, Mixamo „Walking/Fast Run/Treading
  Water…“), jdou přepsat (`anim_*`). Tlačítko „Build Animation Library“: složka Mixamo FBX/GLB → `apge_animations.res`
  (posun Hips vodorovně odstraněn = „in place“).
- `APGEInteractable` (Node3D): výzva „[E] prompt“, signál `interacted`, volitelný teleport (vstup do budovy). Nahrazuje
  stejnojmenný GDScript uzel v `addons/apge`.
- Ukázka `demo/apge_character_demo.tscn` (UAL1, zeď na přelez, bazén, dveře). Ověřeno headless (20 kontrol). Neověřeno
  v GUI: pocit z ovládání, kamera, prolínání animací. Mimo rozsah 1. verze: míření a zbraně, ragdoll, auta.


## ADR-280: Pořadí stupňů RT shaderu podle enumu RD::ShaderStage (26. 11. 2026)
- Kontext: RT na RTX 3060 kreslilo vše jako zastíněné, ladicí varianty shaderu selhávaly s VkResult -3.
- Příčina: `RenderingDeviceDriverVulkan::shader_create_from_container` páruje moduly s `stages_vector` reflexe
  (řazeno podle enumu), APGE předávalo MISS před CLOSEST_HIT → prohozené moduly (validace: pName-00707).
- Rozhodnutí: zdroje předávat vždy v pořadí enumu (RAYGEN, ANY_HIT, CLOSEST_HIT, MISS, INTERSECTION); komentář v kódu.
  Jádro Godotu se nemění. Přidán ladicí režim `rendering/apge/rt_debug` (0 = vypnuto).
- Ověření: lavapipe + validační vrstva bez chyb, snímek s kontaktním AO a stíny; RTX 3060 – čeká na potvrzení v GUI.


## ADR-281: Přívětivé nástroje světa – cesty, voda, pokládání objektů, Megascans UI (26. 11. 2026)
- Kontext: požadavek na profesionálnější a jednodušší tvorbu světa (cesty, silnice, řeky s vodopády, jezera,
  výběr objektů k pokládání, přívětivější import Megascans).
- Rozhodnutí:
  - `APGETerrainEditorPlugin` – režimy Sculpt / Paint / Roads & Water / Objects. Kreslení bodů v 3D pohledu
    (Enter / dvojklik / pravé tlačítko = hotovo, Backspace, Esc), předvolby šířek, vše jako běžné uzly s Undo
    (skupiny `Roads`, `Water` pod terénem, `Props` pod kořenem scény). Hotová cesta se rovnou použije na terén
    (`apge_world_path_apply_with_undo`, sdílené s lištou APGEWorldPath).
  - Vodopády řeky v `APGEWorldPath::_profile`: prudký spád (≥ min. výška, sklon > 0,7) nebo ruční offset rozdělí
    profil na úseky vyhlazované zvlášť; hladina na vodopádu skočí, body křivky se vloží na hranu a patu.
  - Jezero „Fill“: 96 paprsků do max. poloměru, náhled břehu (červený = voda uteče). „Draw“: hladina = nejnižší
    bod obrysu, dno se vykope (heightmapa přímo, streamovaný terén otisky Flatten), nikdy nezvedá.
  - Objects: modely z EditorFileSystem (PackedScene / Mesh, bez addons a _to_delete, max. 600 zobrazených),
    náhledy EditorResourcePreview, průhledný „duch“ s náhodnou rotací a velikostí.
  - Megascans: `scan()` vrací i `slug`, `preview`, `imported`, `target`; UI ve 3 krocích s předvolbami a Cancel;
    poslední knihovna v metadatech projektu.
- Omezení: pokládání jen na APGETerrain (ne na jiné objekty); vodopád řeky je list vody + plochá šikmá hladina mezi
  hranou a patou (žádná simulace proudu); ověřeno jen headless a buildem, GUI čeká na ruční test.


## ADR-282: Vestavěný multiplayer APGENetwork; Megascans přímo v projektu (29. 11. 2026)
- Požadavek: multiplayer zapínaný v nastavení projektu, nastavitelná synchronizace včetně vlastních hodnot a funkcí;
  dedikovaný server + IP/LAN, co-op 2–16 hráčů, globální panel v Project Settings (uživatel 29. 11.).
- Rozhodnutí:
  - `APGENetwork` = Engine singleton (v GDScriptu `APGENetwork`), do `/root` se přidá jen při `apge/multiplayer/enabled`.
    ENet přes ClassDB (modul nezávisí na hlavičkách enet). Vlastní replikace místo MultiplayerSynchronizer:
    id uzlu = hash cesty od kořene (stejné u všech), stav každý tik (průběžně, nespolehlivě, keepalive 1 s) nebo
    jen změny (spolehlivě), příjemce přijme hodnoty jen od autority uzlu (server / vlastník), interpolace se
    zpožděním (lerp, slerp, úhly). Funkce z pravidel = `rpc_config` (any_peer, call_local, spolehlivě) → bez `@rpc`.
  - Spawn přes server s cestou a jménem; nově připojený dostane všechny spawny s transformací; hráč se jmenuje
    `Player_<id>`, authority = jeho peer, skupina `apge_players`, spawn body ze skupiny `apge_spawn`.
  - Spuštění: `--server` / `--headless` (dedikovaný), `--host`, `--join=IP[:port]`; LAN = UDP broadcast (port 7778,
    JSON s game_id). Vestavěné menu Host / Join / LAN (F8), lze vypnout pro vlastní UI.
  - Editor: karta Multiplayer v Project Settings (CONTAINER_PROJECT_SETTING_TAB_RIGHT), pravidla v `apge/multiplayer/
    sync_rules`, vlastnosti a funkce se načtou ze skriptu/scény (vč. vlastních proměnných), ruční názvy; `run_server.bat`.
  - Megascans: zdroj uvnitř projektu → výstup do stejné složky; soubory `<asset>_mesh.res`, `_material.tres`, …;
    automatické hledání v `res://Megascans`; po importu výběr ve FileSystemu; „Use on Selected Node“ (síť nebo scéna).
- Omezení: bez predikce pohybu klienta a bez kompenzace latence; jedna scéna (změna levelu se nesynchronizuje);
  stejné cesty uzlů na všech počítačích; Steam a WebSocket zatím ne. Ověřeno headless (server + klient), GUI ne.


## ADR-283: Zvukový systém APGE Audio (29. 11. 2026)
- Požadavek: ozvěna, útlum podle vzdálenosti, zvuky v budovách, prostorový zvuk, jednoduchá práce se zvuky (uzel, který
  ovládá všechny zvuky objektu). Volby uživatele: zóny automaticky + ručně; paprsky + šíření dveřmi; banka pojmenovaných
  zvuků + zvuky podle povrchu + ambient a hudba; vlastní jednoduché HRTF.
- Rozhodnutí: `APGESound` (varianty, dosah Quiet 12 m … Extreme 1,5 km, povrchy), `APGESoundBank`, `APGESoundEmitter`
  (pool hlasů, play/play_at/stop, detect_surface: voda → meta `apge_surface` → skupina `surface_*` → vrstva terénu),
  `APGEAudioZone` (předvolby Room … Underwater), `APGEAudioPortal`, `APGEAmbientLayer` + `APGEAmbience` (místo, čas, déšť,
  hudba). Singleton `APGEAudio`: sběrnice „APGE World“ s reverbem a dolní propustí, Fibonacciho paprsky kolem posluchače,
  zakrytí přes patch `AudioStreamPlayer3D::apge_extra_filter_db` (0 dB = Godot beze změny), zpoždění 343 m/s, HRTF stín hlavy.
  Nastavení `apge/audio/*`.
- Ověřeno: headless test `tests/audio_test.gd`. Neověřeno: poslech v GUI.

## ADR-284: Generátor světa APGEWorldGenerator, realistický shader vrstev terénu, demo projekt (29. 11. 2026)
- Generátor (Node3D, C++): fBm se zkřivením domény + hřebeny → hydraulická eroze kapkami + termální → priority flood
  (jezera 60 000 m² – 3 km², hloubka > 4 m, ostatní sníženiny srovnat) → D8 odtok, řeky (Chaikin, šířka 2–48 m,
  monotónní hladina) → vlhkost → biomy (Evropa: listnaté/smíšené lesy, smrk ve výšce, louky, pole s parcelami,
  kosodřevina, skály nad hranicí lesa) → regiony ve formátu REGION_FORMAT (r16pack, landuse a maska trávy 4 m,
  water_areas). 16 km za ~25–50 s na 2 jádrech, deterministický podle semínka; `generate_async`, `reuse_existing`.
- Terén: vrstvy mají normálovou mapu, HRA (R výška, G drsnost, B AO) a měřítko; shader: anti-tiling (pootočený druhý
  vzorek), triplanární skála, míchání podle výšky, makro variace, vlhké břehy. Bez map původní cesta (v GLSL nesmí být
  `return` ve fragment – opraveno na if/else). Barva vrstvy × 2 → demo nastavuje 0,5 šedou.
- Demo `projects/apge_world_demo`: 16 × 16 km, semínko 1848, stromy (smrk, kaštan) + 15 vrstev Megascans, tráva,
  atmosféra s cyklem dne (vlastní slunce atmosféry – scéna nesmí mít druhé DirectionalLight3D), počasí jasno/déšť/bouřka
  (hromy se zpožděním podle vzdálenosti, blesky), zvuky CC0 (CREDITS.md): ambient podle denní doby, vítr podle síly
  a výšky, řeky podle vodních ploch, ptáci, kroky podle povrchu, šustění vegetace, brodění a šplouchnutí.
  F1–F7, R, T, [ ], P; F4 ladicí panel s posuvníky času a počasí; F3 průlet s měřením FPS.
- Ověřeno: headless smoke test (generování, spawn, počasí, čas, chůze, průlet). Neověřeno: vzhled a FPS na RTX 3060.

## ADR-285: RT vidí terén a vegetaci; méně práce CPU (29. 11. 2026)
- Problém: „RT je kompletně rozbitý“ v otevřeném světě. Příčina: RT bralo jen uzly MeshInstance3D/MultiMeshInstance3D;
  terén, lesy a tráva se kreslí přímo přes RenderingServer → v TLAS chyběly, stíny/AO/GI/odrazy procházely zemí a stromy.
  Navíc se každý snímek četly transformace MultiMeshů (čtení dat z GPU).
- Rozhodnutí: `APGERTRuntime::_collect_terrain` – terén dodá výškovou záplatu kolem kamery (mřížka 2 m, přestavba po
  posunu 16 m, z dat v paměti) a blízké stromy (`APGEFoliageField::collect_rt`, kopie instancí blízkých úrovní) se
  zjednodušenou korunou (voxely 12³ z CPU, zmenšené 0,72 × 0,9, aby se listí nestínilo samo). Transformace instancí jen
  při skenu (0,25 s), za snímek jen pohyblivé uzly. Tráva: rozmístění buněk ve WorkerThreadPool (dřív hlavní vlákno,
  až 6 buněk × 40 000 vzorků za snímek), hlavní vlákno jen nahraje buffer.
- Ověřeno: lavapipe (stíny stromů na terénu, AO), headless smoke test. Neověřeno: RTX 3060 (RT_PROBE.bat → temp/rt_probe2).

## ADR-286: Třídní reference APGE v nápovědě editoru (29. 11. 2026)
- Požadavek: stejně podrobná dokumentace všech vlastních funkcí jako u Godotu, s prokliky.
- Rozhodnutí: `module/doc_classes/*.xml` (46 tříd, 168 metod, 344 vlastností, signály, konstanty) generuje
  `apge_native/doc_src/gen_docs.py` z výpisu ClassDB (`dump.gd` → `api.json`) a českých popisů (`desc1–4.py`);
  `config.py` modulu (`get_doc_classes`, `get_doc_path`). Vlastnosti `apge_*` v Environment a CameraAttributes
  a nastavení `apge/*`, `rendering/apge*` se vloží do `doc/classes` Godotu (seřazeně) a patch DocTools je převezme
  z instance (jsou dynamické). Odkazy `[ClassName]`, `[member]`, `[method]`, `[signal]`, `[constant]` ověřeny
  `doc/tools/make_rst.py --dry-run` (0 chyb v APGE). Interní editorové pluginy (7) bez dokumentace.
- Neověřeno: zobrazení v editoru (F1, Ctrl+klik, popisky v inspektoru) na Windows.

## ADR-287: Vzhled ve stylu Chlorophyll, studie fotorealismu, minimální sestava RTX 2050, úklid (30. 11. 2026)
- Požadavek: demo a engine na úrovni Chlorophyll Engine (snímky uživatele: pahorkatina, světlé louky s květy, husté
  listnaté lesy s ostrým okrajem, potoky s doprovodnou zelení, kupovité mraky, modrá dálka) se stejně efektivní
  optimalizací; nastudovat fotorealistické efekty a optimalizaci pro RTX 2050 + i5 + 16 GB (1080p 30 FPS s upscalingem,
  RT volitelný); úklid kořene enginu (staré buildy, logy, temp, starý kořenový projekt hry) do `_to_delete`.
- Rozhodnutí:
  - Studie `docs/PHOTOREALISM.md` (vrstvy realismu, techniky jiných enginů s cenou, stav APGE, rozpočet RTX 2050, plán).
  - Generátor: kopce s reliéfem ~400 m (`hills`), meandry řek (řídicí body D8 posunuté šumem + Chaikin ×3), okraje lesa
    podle sklonu na základně 48 m (les na strmých svazích údolí, louky na hřbetech), doprovodná zeleň potoků (třída 12
    podél vlhkých pásů), bez polí `farmland = 0` → souvislé louky.
  - Terén `distant_meadow`: travnatá vrstva bere barvu první vrstvy trávy – blízko zastíněná báze (bez holé hlíny mezi
    stébly), za dohledem stébel plná barva louky.
  - Tráva: trsy (Voronoi 1,6 m, sdílená výška, tón, směr od středu), při nižší kvalitě méně a širších stébel.
  - Vzdálené úrovně stromů: barva kůry z průměru textury albeda (dřív bílé albedo → bílé vzdálené lesy).
  - Performance = minimální sestava: cíl 30 FPS s FSR 2, SSAO, kontaktní stíny, bounce GI a objemová mlha 64 × 48 ve všech
    předvolbách; tráva 55 % hustoty a 75 % dohledu; bez SDFGI, SSIL a RT.
  - Demo: semínko 2024, listnatý les 460/ha, keře, solitéry, luční květy, bujnější tráva.
  - Úklid: 54 položek (2,3 GB) do `_to_delete/cleanup_20261130`; `ui/` (používá project hub) a `demo/` (ukázka postavy)
    zůstaly.
- Ověřeno: smoke test, snímky lavapipe (louka, letecký pohled – odhalily bílé vzdálené lesy a hlínu mezi stébly, opraveno),
  barva voxelů kaštanu zelená. Neověřeno: vzhled a FPS na RTX 3060 / RTX 2050.

## ADR-288: Stíny terénu z výškové mapy; světlejší zem pod trávou (30. 11. 2026)
- Problém: stínové mapy Godotu končí na `directional_shadow_max_distance` (demo 1200 m) → při nízkém slunci kopce
  nestíní údolí v dálce, krajina působí plochá (jeden z bodů plánu `docs/PHOTOREALISM.md`).
- Rozhodnutí: `APGETerrainShadow` (součást APGETerrain, vlastnost `terrain_shadows`, výchozí zapnuto): mřížka 512² po
  16 m kolem kamery (8 km), výšky přes `sample_surface` ve vlákně, paprsek ke slunci s rostoucím krokem do 4 km, měkký
  polostín podle úhlové velikosti slunce; textura L8 → shader terénu ve vlastní `light()` (Lambert + GGX jako standard)
  bere `min(ATTENUATION, stín terénu)` jen pro směrové světlo, okraj oblasti se plynule prolne. Přepočet po posunu kamery
  o 1 km nebo pohybu slunce o 0,35° (stín ~30–60 ms ve vlákně, výšky ~0,3 s). Slunce = první viditelné DirectionalLight3D.
- Louka do dálky: blízko 85 % barvy báze trávy s jasem 0,68 (dřív 70 % / 0,5 – zem mezi stébly byla tmavá).
- Ověřeno: `tests/shadow_test.gd` (headless: 15:15 h → 6,9 % terénu ve stínu, stíny protažené od slunce; kontrola
  v Pythonu na stejných výškách 8,7 %), shader přeložen ve Vulkanu (lavapipe). Pozor: dummy renderer po
  `ImageTexture.update` nevrací nový obsah (`get_image`) – test proto vytvoří novou texturu. Neověřeno na GPU.

## ADR-289: Spolehlivé ukončení procesu – pojistka už od konce hlavní smyčky, deník, úklid visících procesů (30. 11. 2026)
- Problém: po zavření projektu zůstával proces „APGE – Arnie Production Game Engine“ v pozadí (0 % CPU, 0,1 MB) a další
  start enginu nešel, dokud ho uživatel neukončil ve Správci úloh. Pojistka ADR-261 (10 s) vznikala až po `os.run()` →
  zaseknutí při rozebírání scény (`main_loop->finalize()`, EXIT_TREE uzlů) nehlídala.
- Rozhodnutí (patche `godot_windows.cpp`, `os_windows.cpp` v apply_apge_native.py):
  - Vlákno pojistky vzniká při startu a čeká na událost; `apge_exit_stage()` ji spustí hned po konci hlavní smyčky →
    od té chvíle má proces 8 s, pak `TerminateProcess`.
  - Deník `%TEMP%\apge_exit.log`: fáze ukončení s časem a PID (konec smyčky, finalize, Main::cleanup, terminate, zásah
    pojistky, úklid starých procesů) – při dalším problému je vidět, kde se zaseklo.
  - Končící proces se zapíše do `%TEMP%\apge_exiting\<pid>` (s časem vzniku proti recyklaci PID); nový start enginu
    takový proces, pokud ještě běží, ukončí dřív, než otevře Vulkan (totéž jako ruční ukončení ve Správci úloh), a počká
    až 5 s. Jiné běžící instance (editor, hra, server) se nezastaví – nezačaly končit.
- Ověřeno: build, řetězce v exe. Neověřeno na Windows (cloud nemá Windows): chování při zavření projektu.

## ADR-290 – APGE Foliage LOD (řetěz LOD místo voxelových krychlí, po vzoru Nanite Foliage) – 30. 11. 2026
- Problém: demo 2 FPS, 1,11 G trojúhelníků v záběru; plný strom (63 tis. trojúhelníků) do 170 m, keře plným modelem,
  dál voxelové krychle 12³/6³ (viditelné „kostky“), RT bral plné voxelové koruny → tmavé skvrny.
- Řešení (`modules/apge/apge_foliage_lod.cpp`): `APGEFoliageLayer.get_lod_mesh(0–3)`, za běhu z modelu, cache.
  - Listí: místo zjednodušování tvaru se snižuje počet karet (sjednocení svařených vrcholů → komponenty), ponechané
    karty se zvětší, aby koruna pokryla stejnou plochu (LOD 1 12 %, LOD 2 2,5 %, LOD 3 0,35 % karet).
  - Kůra/větve: meshoptimizer (`SurfaceTool::simplify_func`), mírnější redukce + minimum 48 trojúhelníků (kmen zůstává).
  - Normály listí stočené ven od středu koruny (`crown_normals`), u LOD ≥ 2 nižší práh alfa scissor.
  - Kaštan: 62 995 / 12 958 / 2 701 / 350 trojúhelníků; smrk 58 692 / 10 245 / 2 083 / 280; výpočet 0,1–0,3 s.
- Úrovně: blízká buňka se dělí po stromech (LOD 0 do `lod_distance`, jinak LOD 1; přepočet po posunu kamery o 6 m),
  `voxel_distance` → LOD 2, `voxel_far_distance` → LOD 3, dál proxy korun. `far_mode = Voxels` vrátí staré voxely.
- Stíny: jen blízká úroveň; stromy LOD 1 stíní kopií s LOD 2 (SHADOWS_ONLY). Kaskády slunce atmosféry 600 → 300 m
  (dál stíní terén, ADR-288).
- RT: koruna pro stíny/AO z řídkého LOD 3 (světlo prochází), kvalitativní presety AO 0,55, tma uzavřených prostor 0,35.
- Demo: stromy LOD 0 25 m / LOD 1 90 m / LOD 2 260 m / LOD 3 900 m; keře 12/45/130/380 m bez stínů; mladé smrky 15/60/180/500 m.
- Ověřeno (Linux, lavapipe, stejné místo spawnu): 1,11 G → 18,7 M trojúhelníků v záběru (z toho stíny ~2,4 M),
  snímky LOD 0–3 vedle sebe. Neověřeno na GPU: FPS na RTX 2050, vzhled přechodů LOD za pohybu, RT.

## ADR-291 – Ukončení hry bez zaseknutého ovladače GPU – 30. 11. 2026
- Příznak: po zastavení projektu zůstane proces APGE (0,1 MB ve Správci úloh), ukončení trvá 30+ s, další start hlásí
  „Unable to initialize video driver“.
- Příčina (nejpravděpodobnější, neověřeno deníkem): Stop v editoru volal `OS_Windows::kill` = `TerminateProcess` na hru
  uprostřed práce GPU; proces pak dobíhá v jádře, dokud ovladač neuklidí jeho zařízení Vulkanu (0,1 MB = uživatelská
  paměť už uvolněná). Do té doby drží GPU a nový Vulkan selže. Těžká scéna (2 FPS, 2 GB VRAM) úklid prodlužuje.
- Oprava: `kill` nejdřív nastaví pojmenovanou událost `Local\APGE_quit_<pid>`, hra ukončí hlavní smyčku řádně (finalize,
  Main::cleanup zničí zařízení Vulkanu), čeká se až 10 s, `TerminateProcess` jen jako záloha. Start počká až 60 s na
  dobíhající proces APGE (stejné exe, pracovní sada < 4 MB). Selhání Vulkanu při startu se zkusí 8× po 2,5 s, než se
  ukáže hláška. Deník ukončení i v `<složka exe>\logs\apge_exit.log` (dřív jen %TEMP%).
- Ověřeno: Windows build, řetězce v exe. Neověřeno na Windows: chování Stop / zavření / nový start.

## ADR-292 – Osvětlení a LOD podle GTA 6 / patentů Rockstaru – 30. 11. 2026
- Výzkum (Digital Foundry, vyjádření Rockstaru pro Wccftech, patenty): GTA 6 staví osvětlení na RTGI bez zapečeného
  světla (všechny konzole, rebalancované per platforma), RT odrazy, stíny filtrované stínovými mapami (RT stíny jen
  PS5 Pro), 30 FPS, 1440p → 4K vlastní TAA, světla kalibrovaná na fyzikální hodnoty, nová PBR knihovna, filmový
  obrazový řetězec. Patenty: US 11,534,688 / US 12,263,404 (odražené světlo od země z „bounce map“), US 11,978,162
  (spojité LOD, výběr podle velikosti na obrazovce, modifikátor kvality, geomorfing).
- RT kompozice: AO jen na nepřímou složku, RT stín jen na přímou. Podíl přímé složky = E_slunce / (E_slunce + E_oblohy)
  × kosinus dopadu (p3.w z energie slunce a záření oblohy). Dřív `barva × AO × stín` → tmavé skvrny i na slunci.
- Odražené světlo od země (`APGEGroundBounce`, apge_terrain_shadow): shora mapa 128² po 4 m (512 m), RGB = albedo
  povrchu (vrstvy × průměr textury, louka) × slunce × stín terénu × stín lesa (landuse 1: 0,3, 12: 0,55), A = výška;
  2× box filtr, mipmapy; ve vlákně jen když ji RT chce (`request_ground_bounce`), přepočet po 64 m / 1° / změně barvy
  slunce. Kompozice ohne normálu k zemi, protne rovinu terénu, čte mip podle kužele, váha = 0,5 (1 − n.y).
  Síla = `apge_rt_gi_strength`.
- LOD lesa podle velikosti na obrazovce: vzdálenosti úrovní pro 1080p / FOV 75°, přepočet `view_scale` (rozlišení,
  FOV kamery) × `quality_lod` (Performance 0,8 … Cinematic 1,35), krok 5 %.
- Ověřeno: build Linux/Windows, glslang (temporal, compose), headless bounce mapa na demu (zelené odražené světlo,
  výšky 347–464 m), smoke test dema. Neověřeno: vzhled RT na GPU (lavapipe RT shadery nespustí).

## ADR-293 – Ukončení podle deníku logs\apge_exit.log – 30. 11. 2026
- Deník ukázal: (1) nový proces (editor spuštěný z Project Manageru) zabil Project Manager 19 ms po začátku jeho
  řádného ukončení – úklid ADR-289 bral každý končící proces jako visící → zabití uprostřed uvolňování Vulkanu =
  proces visící v ovladači; (2) hra po Stop začala řádně končit, ale finalize nedoběhl do 8 s (headless trvá 0,4 s) –
  editor na hlavním vlákně čekal na hru a hra na ladicí spojení editoru.
- Oprava: úklid při startu ukončí jen proces, který končí déle než 20 s; Stop pošle žádost a čekání + záložní
  TerminateProcess (10 s) běží ve vlákně na pozadí; pojistka ve hře 15 s.
- Ověřeno: Windows build, řetězce v exe. Neověřeno na Windows: chování (deník při dalším spuštění).

## ADR-294 – Ikony složek kategorií v seznamu Create New Node – 30. 11. 2026
- Složky APGE › World / Terrain / … (ADR-272) měly obecnou ikonu `Folder`. Nově 12 ikon
  `tools/engine_build/apge_native/icons/APGECategory<Kategorie>.svg` (Root, World, Terrain, Nature, Water, Weather,
  Physics, Gameplay, Audio, Rendering, Other, Internal), generuje je `apge_native/gen_category_icons.py`.
- Styl Godotu: 16 × 16, složka #e0e0e0 (jako `Folder.svg`, 75 % krytí) s výřezem vpravo dole a plným barevným
  symbolem kategorie (glóbus, hora, strom, kapka, blesk, míček, osoba, reproduktor, jiskra, tečky, ozubené kolo,
  „A“ APGE). Výřez je přímo v obrysu cesty (žádná maska – jistota u ThorVG). Barvy jen z `editor_color_map.cpp`,
  světlý motiv je přebarví.
- `create_dialog.cpp`: `apge_category_icon()` vezme `APGECategory<název>` z motivu, jinak záloha `Folder`.
  Doplněny kategorie Gameplay (Character, Interactable, NetworkSync, Player, Marker, Trigger, ZombieSpawner) a Audio
  do pořadí složek (dřív mělo Audio pořadí 0 a řadilo se mezi World).
- Ověřeno: překlad `create_dialog.cpp` a `editor_icons.gen.h` (Godot 4.7.2 + patche), náhled SVG v tmavém i světlém
  motivu. Neověřeno v GUI.

## ADR-295 – Klay, APGE Model Studio: karta „Klay“ vestavěná v enginu (fáze 1) – 30. 11. 2026

- **Co:** modelovací nástroj pro low-poly / PS1 modely ve stylu Blockbenche jako hlavní obrazovka „Klay“ vedle
  2D/3D/Script/Game/Asset Store/World – v **každém** projektu, ne doplněk. Návrh, jméno a grafika: dokument
  „Klay – návrh modelovacího nástroje pro APGE“ (claude.ai/artifact/SqgoSwW3vwtEeQtmu3YFWL), značka
  v `Claude outputs/klay_brand/`.
- **Rozhodnutí uživatele (30. 11.):** jen karta v editoru APGE; UI v GDScriptu, výkonné jádro (editace sítě, retro
  filtr, skinování) v C++ od fáze 2; limity PS1 jen ukazovat a varovat; listy stromů karty i bloby (výchozí karty);
  na kartě Klay jsou doky (Scene, FileSystem, Inspector, Output…) schované, vidět je jen Klay a lišta karet.
- **Vestavění:** nativní `APGEKlayEditorPlugin` (`module/apge_klay_editor.*`, interní třída). Zdroj UI je
  `apge_native/klay/` (GDScript + SVG ikony); `gen_klay.py` ho zabalí do `module/apge_klay_files.gen.h`. Při prvním
  otevření karty se soubory rozbalí do `res://.godot/apge/klay/<hash obsahu>/` (skryté, neexportuje se, nic se
  nepřidá do projektu) a z `ui/klay_screen.gd` vznikne obrazovka. Skripty mají relativní `preload` a ikony čtou
  přímo ze SVG (bez importu). Při změně UI: upravit `apge_native/klay/`, spustit `gen_klay.py`, sestavit engine.
- **Režim celé obrazovky:** `make_visible(true)` zapne distraction-free (schová všechny sloty doků včetně
  spodního panelu Output) a skryje `EditorSceneTabs`; při odchodu z karty vrátí předchozí stav.
- **Modelování jako Blockbench (30. 11. večer, na přání uživatele):** nástroje Move (V), Resize (S), Rotate (R),
  Pivot (P) s gizmem v 3D pohledu – šipky os, úchyty na stěnách (tah stěny mění rozměr, protější zůstává), kruhy
  s krokem 22,5° (15/45/90/1° v liště), pivot po půl pixelu; Shift = bez přichycení, RMB/Esc zruší. Jednotky
  v pixelech (1 px = 1/16 m, blok 16 × 16 px = 1 m), přichycení 1 px, hustota textury 16 px/m (1 texel = 1 px),
  nová kostka 16 × 16 × 16 px v počátku, duplikace v místě. Výběr více prvků (Ctrl/Shift + klik v pohledu
  i outlineru), klik do prázdna výběr zruší, kostka pod kurzorem se zvýrazní. Rozvržení: vlevo vlastnosti prvku
  a náhled UV, uprostřed lišta nástrojů (snap, rotace, Front/Side/Top, Ortho, Focus) a pohled, vpravo outliner
  a nastavení modelu; mřížka bloku 16 × 16 px se značkou severu. G zůstává jako volný posun (Blender).
- **Úvodní obrazovka jako v Blockbenchi (`klay/ui/klay_home.gd`):** po otevření karty a po kliknutí na logo
  (File › Home). Vlevo nový model ze šablony (Blank, Block 16 px, Humanoid = Hips/Body/Head/Left|RightArm/
  Left|RightLeg se pivoty v kloubech, čelem k −Z) – zeptá se na název a složku (výchozí `res://models`) a rovnou
  uloží; Open file…. Vpravo jen modely aktuálního projektu: sken `res://` (bez `.godot`, `addons`, `_to_delete`,
  skrytých složek, max. 2 000 souborů), karta = náhled, název, cesta, stáří, počet kostek; hledání, řazení
  Recent/Name. Náhled 256 × 256 se ukládá do `.klay` (`thumbnail.png`) při každém uložení: vlastní SubViewport
  ve stejném světě, kamera vidí jen vrstvu 1 (mřížka, obrysy a gizmo jsou na vrstvě 2).
- **Datový model** `klay/core/klay_document.gd`: kostky (from/to, pivot, rotace, 6 stěn) ve skupinách (pivot +
  rotace, ve fázi 3 kosti); jedna textura RGBA s krabicovým UV (řádek up/down, pod ním south/east/north/west),
  hustota texelů (výchozí 32 px/m), automatické umístění a zvětšování textury, přenos pixelů při změně rozměru,
  duplikaci a přerovnání. Formát `.klay` = ZIP s `model.json` + `textures/0.png`.
- **Síť a export** `klay/core/klay_builder.gd`: jedna plocha = jeden materiál (nearest, alpha scissor, stínování
  per-vertex / per-pixel / bez světla), `.glb` přes `GLTFDocument` (filtr nearest jde přes vzorkovač glTF), rozpočty
  PS1 Strict / PS1 / N64 / Modern.
- **UI** `klay/ui/klay_screen.gd`, `klay_viewport.gd`, `klay_canvas.gd`: režimy Model a Paint (Rig a Animate
  připravené, fáze 3), outliner s přetahováním a skrýváním, panel vlastností, 3D pohled (orbit, posun, zoom,
  numerická klávesnice, F), modální G/R/S s osami a přichycením na mřížku, kreslení tužkou / gumou / výplní stěny /
  kapátkem na model i 2D plátno, paleta PS1, Zpět/Znovu přes snímky dokumentu (80 kroků), automatická záloha
  do `user://klay_autosave` každé 2 min.
- **Testy:** `tests/klay/klay_core_test.gd` (30 kontrol) a `tests/klay/klay_ui_test.gd` (36 kontrol + snímek: gizmo Move/Resize/Rotate/Pivot, výběr více prvků)
  v oficiálním Godotu 4.7.2 (testovací projekt mapuje `res://addons/apge_klay` na `apge_native/klay`); načtení
  z `res://.godot/apge/klay/…` (relativní preload, SVG ikony) ověřeno; C++ přeložen MinGW (`-fsyntax-only -Wall`
  bez varování) a sestaven do `APGE_vlastni.exe`. Neověřeno v GUI APGE.
- **Další:** fáze 2 – editace sítě a retro filtr v C++ (`modules/apge/klay_*`), `APGERetroMaterial`, generátor
  PS1 stromů; fáze 3 – kostra kompatibilní s `APGECharacter`, animace.

## ADR-297 – Klay: editace sítě, kopírování a zrcadlení – 30. 11. 2026

- **Síť jako nový typ prvku** (`klay/core/klay_document.gd`): vrcholy v prostoru rodiče + plochy `{v, uv (px), enabled}`,
  pořadí vrcholů proti směru hodin zvenku. Každá plocha má vlastní místo v textuře (`auto_uv_face`: průmět do roviny
  × hustota texelů), takže jde malovat i po vysunutí. Kostka se převede beze změny vzhledu (`cube_to_mesh`, UV zůstanou).
- **Operace:** vysunutí ploch (E, okraj oblasti → boční čtyřúhelníky), rozdělení čtyřúhelníků na 4, spojení vrcholů (M),
  plocha ze 3–4 vrcholů (F), otočení normál (N), mazání vrcholů / hran / ploch (X, Del); primitiva válec, kužel,
  koule, klín, rovina (16 px). Export a rozpočet počítají vějíř trojúhelníků.
- **UI:** režimy Object / Vertex / Edge / Face (1/2/3/4, lišta nástrojů); přechod na Vertex/Edge/Face kostku převede.
  Výběr částí kliknutím (Shift přidá, A vše), gizmo Move / Rotate / Resize (= měřítko podél osy) na vybrané části,
  pole „Selection“ v panelu; Resize na síti v režimu Object mění měřítko celé sítě. Drátový model sítě, UV plochy v plátně.
- **Kopírování a zrcadlení:** Ctrl+C / Ctrl+V (schránka mezi modely i s pixely), Edit › Mirror X/Y/Z (Ctrl+M) přes
  střed modelu – kostky, sítě i skupiny, pivot a rotace, u X prohození Left/Right v názvech a pixelů stěn;
  Duplicate Mirrored X (Ctrl+Shift+M) = končetina na druhou stranu jedním krokem. Duplikace jde přes schránku.
- **Testy:** `tests/klay/klay_mesh_test.gd` (25 kontrol), `klay_ui_test.gd` rozšířen o editaci sítě a zrcadlení.
  Neověřeno v GUI APGE.

## ADR-298 – Klay: tažení ploch, textury projektu, ikony lišt, šablony stromů – 30. 11. 2026

**Kontext:** Uživatel chtěl ikony pro tlačítka režimů, operací sítě a pohledů, opravit kartu modelu na úvodní obrazovce, šablony Strom/Keř, čistší výběr předloh, širší pravý panel, jednoduché vytažení jedné nebo více ploch a import textur do projektu pro použití přímo v Klay.

**Rozhodnutí:**
- Tažení ploch (Face): oranžový kosočtverec nad výběrem ve směru průměrné normály, nebo tah přímo za vybranou plochu (po 4 px) → `mesh_extrude(…, 0)` a posun nových vrcholů podél normály se snapem (Shift jemně). Nulový tah nebo Esc/PTM vrátí síť i texturu; po tahu dostanou boční plochy UV podle skutečné délky.
- Textury: panel „Textures“ vpravo (mezi Outlinerem a Modelem) prohledá obrázky v `res://` (bez `.godot`, `addons`), Import kopíruje do `res://textures` (SVG/TGA/BMP jako PNG), soubory puštěné na okno se také přidají. Nanesení: Apply (vybrané plochy v režimu Face, jinak celé tvary), přetažení na model (stěna pod kurzorem, Shift = celý tvar), štětec s texturou v Paint. Režim Tile 1:1 (pixel obrázku = texel) nebo Stretch. Textura se vypaluje do atlasu modelu (jedna textura na model zůstává, PS1).
- Rozpočet stylu přesunut do stavového řádku, lišta nástrojů se zalamuje, pravý panel min. 320 px, užší pole X/Y/Z.
- Ikony (16 px): Edit*, Mesh*, View*, Tex*, Reload; šablony Tpl* 64 px; šablony Tree/Pine/Bush z `add_lathe`.

**Ověření:** klay_core_test, klay_mesh_test, klay_ui_test OK v Godotu 4.7.2 (nové kontroly: úchyt vytažení, tah 1 a 2 ploch, klik bez tahu, import, Apply 1:1, drop na stěnu, štětec). Neověřeno v GUI APGE na Windows. Nesynchronizováno s Docs.

## ADR-299 – APGE Pixel Studio: karta pro pixel art v enginu (fáze 1) + opravy Klay – 30. 11. 2026

**Kontext:** Uživatel chce nástroj jako Aseprite přímo v enginu (vlastní karta vedle Klay, název „APGE Pixel Studio“), fáze 1 = vrstvy a nástroje, palety a indexované barvy; import i export .aseprite; export PNG + spritesheet, přímo do enginu a GIF. Aseprite není open source (EULA) – kód ani grafika se nepřebírají, formát se implementuje podle veřejné specifikace, ikony jsou vlastní.

**Rozhodnutí:**
- Nativní `APGEPixelEditorPlugin` (stejně jako Klay): skripty `tools/engine_build/apge_native/pixel/` vložené přes `gen_pixel.py` → `module/apge_pixel_files.gen.h`, rozbalení do `res://.godot/apge/pixel/<hash>/`. Společný `apge_studio_focus.h` schová doky, záložky scén i spodní panel (Output/Debugger – hlídá se každý snímek, debugger ho při spuštění hry otevírá); platí i pro Klay.
- Nativní formát sprite = `.aseprite` (`core/px_aseprite.gd`: RGBA, šedá, indexované, vrstvy vč. skupin, 19 režimů prolnutí, krytí, snímky s délkou, propojené cely, tagy, paleta 0x2019 i stará; zápis s cely oříznutými a zlib). Ověřeno nezávislým parserem podle specifikace.
- Jádro `core/px_sprite.gd`: cely přes celé plátno (RGBA8 / R8 s indexy), skládání vrstev (Normal přes `blend_rect`, ostatní po pixelech), indexovaný režim s přebarvením přes paletu, převody RGBA ↔ indexed, vrstvy/snímky/plátno/otočení/oříznutí, snímek stavu pro Zpět.
- Nástroje (`ui/px_tools.gd`): výběr obdélník/laso/hůlka, tužka (pixel-perfect), sprej, guma, kapátko, kbelík (souvislý / globální, tolerance), přechod s ditheringem 4×4, čára, obdélník, elipsa, obrys, posun (výběru nebo vrstvy, šipky po 1 px), ruka; štětec čtverec/kruh, zrcadlení X/Y (velké přepínače v panelu nástrojů, Shift+X / Shift+Y), schránka, překlopení.
- UI (`ui/px_screen.gd`): menu File/Edit/Sprite/Layer/Frame/View, panel nástrojů ve 2 sloupcích s 3× zvětšenými pixelovými ikonami, volby nástroje, plátno (zoom k myši, mřížka pixelů a dlaždic, onion skin, obrys výběru), časová osa (přehrávání, tagy, délka snímku), barvy + paleta (předlohy DB32/DB16/PICO-8/Game Boy/APGE, .gpl/.pal/.hex/.png, z barev spritu), vrstvy (oko, zámek, režim, krytí, dvojklik = přejmenovat). Úvodní obrazovka `ui/px_home.gd` se sprity projektu. Vlastní styly tlačítek (najetí, stisk v petrolejové).
- Export (`core/px_export.gd`): PNG (snímek / všechny), spritesheet + JSON ve formátu Aseprite, GIF (vlastní LZW), SpriteFrames .tres (animace podle tagů), TileSet .tres, textura pro Klay (`res://textures`), kopie .aseprite.
- Klay: přetažení textur na model opraveno (`mouse_target` na SubViewportContainer), volba Resolution (px/m) přepočte atlas i UV, předlohy na úvodní obrazovce se posouvají, `@tool` u panelu textur.
- Build na PC uživatele: `2_sestavit_apge.bat` dělá totéž co cloudový build (zdroje v `engine/godot_win`); běžně se ale exe sestavuje v cloudu a posílá po částech.

**Ověření:** pixel_core_test (32 kontrol), pixel_ui_test (47 kontrol vč. myši, zrcadlení, výběrů, vrstev, indexed, exportů), Klay testy OK v Godotu 4.7.2. GIF ověřen Pillow. Neověřeno v GUI APGE na Windows. Nesynchronizováno s Docs.

**Doplněk ADR-299 (Klay, 30. 11. 2026 22:50):** Textury: režim **Fit** (výchozí) přepočte celý obrázek na velikost stěny v rozlišení modelu (zmenšení průměrováním po polovinách, alfa 1 bit) – velká textura tak dá PS1 pixely; Tile 1:1 zůstává. Otočení 0/90/180/270° a zrcadlení při nanesení, „Rotate on model“ otočí kresbu na stěnách. PNG puštěné z Průzkumníka nad 3D pohled se naimportuje a rovnou nanese na stěnu pod kurzorem. Nové primitivum **Cards** (zkřížené svislé plochy) a rovina jsou oboustranné (`double_sided`, builder přidá zadní trojúhelníky se stejným UV). Šablona **Card Tree**: kmen + 3 karty s procedurální texturou listí s průhledností. Testy Klay UI OK (Fit, otočení, Cards, Card Tree).

## ADR-300 – Klay: přehlednější vzhled tlačítek a panelů – 30. 11. 2026

**Rozhodnutí:** Klay dostal stejný styl jako Pixel Studio: `_polish()` po stavbě UI (a průběžně u panelů vlastností) sjednotí tlačítka – režimy Model/Paint jako záložky (aktivní petrolejově plné), menu File/Edit/Add/Mesh/Group ploché s najetím, Export zvýrazněný, nástroje v liště 1,5× větší ikony s rámečkem aktivního, akce v panelech (Extrude, Apply, Repack UV…) jako jemná tlačítka. Levý a pravý sloupec mají vlastní pozadí s okraji, horní lišta tmavší s linkou, nadpisy sekcí větší s oddělovačem. Testy Klay UI OK; neověřeno v GUI APGE.

## ADR-301 – Generátor světa: každá scéna vlastní složku dat – 30. 11. 2026

**Kontext:** Nové `APGEWorldGenerator` měly výchozí semínko 1, takže víc scén psalo a četlo stejnou složku `res://world_data/seed_1`; při generování v jedné scéně Windows hlásil, že soubory dlaždic používá jiný proces (druhá scéna).

**Rozhodnutí:** Nová vlastnost `world_folder` (prázdná = `seed_<n>`, zpětně kompatibilní). Generátor projde `.tscn` projektu a zjistí, které scény používají kterou složku. Nový generátor v editoru (jeho scéna složku ještě nepoužívá) dostane náhodné volné semínko; generování do složky, kterou má i jiná scéna, přepne na vlastní podsložku `<scéna>_seed_<n>` (tvar terénu stejný, soubory vlastní). Scéna se označí jako neuložená, varování v Output. Zkompilováno; neověřeno v GUI.

## ADR-302 – Brikk (APGE Build Studio): budovy jako v Sims, fáze 1 – 30. 11. 2026

**Kontext:** Uživatel chce nástroj na budovy a interiéry jednoduchý jako Sims 4: tahání zdí, otvory pro okna a dveře, střechy, později nábytek a dekorace z Klay / importu. Volby: uzel ve scéně + vlastní karta, název Brikk, mřížka 0,25 m, priorita zdi/místnosti/otvory a střechy.

**Rozhodnutí:**
- Budova = Node3D ve scéně s metadaty `brikk` (slovník: patra, zdi s otvory, podlahy, střechy, předměty). Karta při každé změně přegeneruje potomky `BrikkMesh` (ArrayMesh po materiálech) a `BrikkCollision/Shape` (ConcavePolygonShape3D, dveřní křídlo bez kolize) – hra nepotřebuje skript. Materiály sdílené v `res://brikk/materials/<klíč>.tres`.
- Jádro (`apge_native/brikk/core`): `bk_building.gd` (zdi, místnost = 4 zdi + podlaha se sdílením společné zdi, otvory s automatickým posunem / zahozením, roztažení konců zdí s napojenými zdmi a podlahou, patra), `bk_builder.gd` (zdi jako kvádry rozdělené kolem otvorů = ostění, výchozí rámy oken se sklem a dveře, podlahy se stropem, střechy sedlová / valbová / pultová / plochá s přesahem a podhledem, řez patrem), `bk_materials.gd` (20 pixelových PS1 materiálů generovaných kódem).
- Karta (`ui/bk_screen.gd`, `bk_view.gd`): vlastní 3D pohled (pravé tlačítko otáčí, prostřední posouvá), nástroje Select/Delete/Wall/Room/Door/Window/Arch/Floor/Roof/Paint, patra (Page Up/Down), pohled zdi nahoře / řez / dole, Zpět/Znovu, výběr budovy ve scéně, nová budova (dům 6 × 4 m s dveřmi, oknem a střechou). Nativní `APGEBrikkEditorPlugin` stejně jako Klay a Pixel Studio, `gen_brikk.py`.
- Ikony a logo vlastní (cihla s očima a krystalovou korunou jako maskot Klay).

**Ověření:** brikk_core_test (20 kontrol vč. průchodu dveřmi paprskem a uložení scény) a brikk_ui_test (myší: místnost, zeď, dveře, okno, výběr a posun zdi, barva, střecha, mazání, patro, řez) OK v Godotu 4.7.2. Neověřeno v GUI APGE. Další fáze: nábytek a dekorace z Klay/importu, schodiště, okna/dveře z vlastních modelů.

**Pixel Studio (doplněk):** náhledy vrstev v seznamu; zrychlení – vrstvy pod aktivní se skládají jen jednou, krytí vrstvy zapečené v mezipaměti (C++ `blend_rect` místo skriptu: 256 px s průhlednou vrstvou 90 → 9 ms), indexovaný režim zapisuje i do mezipaměti, onion skin se nepřepočítává při každém tahu, mazání výběru jen v jeho obdélníku.

## ADR-303 – Klay: sochání jako v Nomad Sculpt a kreslení kanálů materiálu – 1. 12. 2026

**Kontext:** Uživatel chce v Klay sochat jako v Nomad Sculpt (přidat, ubrat, uhladit, nafouknout …), z husté sítě pak udělat low-poly model a kreslit i Roughness / Metallic / Emission; částečně i na low-poly.

**Rozhodnutí:**
- Nový typ prvku `sculpt` (husté pole vrcholů/trojúhelníků s barvou a RME na vrchol, v `.klay` jako base64). Jádro `core/klay_sculpt.gd`: ikosféra / krabice, mřížka bloků pro paprsek a dotaz koule (0,6–2 ms na dotek při 20k trojúhelnících), štětce Draw, Clay, Smooth, Inflate, Flatten, Pinch, Grab, Paint (barva), Material (kanál), Subdivide ×4, Smooth all, decimace shlukováním vrcholů.
- Karta: režim **Sculpt** (Ctrl = ubrat, Shift = uhladit, `[` `]` poloměr, zrcadlení X), kroužek štětce, živá síť při tahu; jeden tah = jeden krok Zpět. Add › Sculpt – sphere / box (vedle modelu), „Convert selection to sculpt“.
- **Make low-poly model**: decimace na cílový počet trojúhelníků, barvy a kanály zapečené do textury a atlasu `textures/rme.png`; socha zůstane skrytá pro další úpravy.
- Paint: výběr kanálu Color / Roughness / Metallic / Emission + hodnota – kreslí do atlasu RME (funguje i na low-poly a kostkách); náhled i export materiálu kanály čtou.

**Ověření:** klay_sculpt_test a klay_ui_test (tah štětcem myší, zpět, low-poly) OK v Godotu 4.7.2, snímek obrazovky zkontrolován. Neověřeno v GUI APGE. Chybí: štětec Mask, kanál Height/normal.

## ADR-304 – APGE LOD: hierarchie shluků po vzoru Nanite + HLOD skupin objektů – 1. 12. 2026

**Kontext:** Uživatel chce LOD jako Nanite pro husté modely/skeny, budovy a města, skály i celou scénu automaticky; priorita **maximum FPS**. Dosavadní APGE LOD (ADR-223) dělil obří sítě na mřížku 24 m s vestavěným LOD Godotu (švy mezi buňkami, jen sítě > 36 m) a malé objekty kreslil každý zvlášť.

**Rozhodnutí:**
- Nové jádro `module/apge_nanite.{h,cpp}` (čisté C++ + meshoptimizer, testovatelné samostatně): síť se rozdělí na listy ~`cluster_leaf_triangles` (4096) podle mediánu těžišť, listy se po dvou slučují; rodič = zjednodušení dětí na ~50 % se **zamčenou hranicí uzlu** (svařené pozice; hranice materiálů se zjednodušují společně jako švy). Libovolný řez stromem je proto bez děr. Kde zamčené hranice převažují (> 30 % vrcholů) nebo chyba „vybuchne“, strom končí a nahoře se staví řetěz hrubých verzí celé sítě (každá ~¼ předchozí, až ~96 trojúhelníků). Duplicitní vrcholy (neindexované sítě, póly) se před stavbou sloučí.
- Výběr za běhu nedělá CPU: uzel = `MeshInstance3D` pod `_ApgeClusters`, dítě má rodiče jako `visibility_parent`, rodič `visibility_range_begin = chyba · výška/(2·tan(fov/2)·cluster_error_pixels) + poloměr`. Renderer Godotu sám ukáže děti, jen když je kamera blíž (HLOD mechanismus Godotu, bez prolínání, s hysterezí 4 %). Velké listy = málo draw callů (priorita FPS). Kořen má okluder a konec viditelnosti podle `min_pixels`.
- Hierarchie pro každou síť ≥ `cluster_min_triangles` (20 000) s normálami, bez kostí a tvarových klíčů – nezávisle na velikosti (i 2m kámen ze skenu); podporuje CUSTOM0–3 (sochy z Klay). Menší sítě dál vestavěný LOD Godotu.
- **HLOD** (`rendering/apge_lod/hlod*`): statické objekty (ne pod RigidBody/CharacterBody/AnimatableBody/PathFollow/Skeleton, bez kostí, meta `apge_hlod_skip` vypíná) v buňce `hlod_cell_m` (48 m) se ≥ `hlod_min_objects` (6) členy se po uklidnění scény (1,5 s) sloučí do jedné zástupné sítě po materiálech (max 16), zjednodušené na `hlod_ratio` (8 %, u oddělených kusů hrubé mřížkové zjednodušení). Členové mají zástupce jako `visibility_parent` → v dálce 1 draw call za buňku místo desítek.
- Nastavení: `cluster_leaf_triangles`, `cluster_error_pixels` (1,5 px), `hlod`, `hlod_cell_m`, `hlod_min_objects`, `hlod_ratio`; `cluster_size_m` se nepoužívá. Statistiky `get_stats()` + `hlod_cells`, `hlod_objects`, `pending`.
- Terén má vlastní LOD (beze změny).

**Ověření:** samostatný test jádra (`tests/tools/apge_nanite_core_test.cpp`): koule 160 k i 2 M trojúhelníků se dvěma materiály, 300 náhodných řezů bez děr, 2 M za 2,8 s. Test v Linuxovém buildu APGE s OpenGL (`tests/tools/apge_nanite_tests.gd`): hrbolatá koule 263 k → 252 uzlů, 24 řezů bez děr, renderer zblízka kreslí 4 112 trojúhelníků v 1 uzlu (2 draw cally) místo 263 168, snímek s LOD a bez se liší jen ve 104 pixelech; 60 krabic → 1 zástupce (400 trojúhelníků, 1 draw call). Neověřeno: FPS na GPU uživatele v reálné scéně, editor (systém běží jen ve hře).

## ADR-305 – Brikk 2 (textury, malování částí, okna, schody, nábytek), Klay gizmo, Pixel Studio jako Aseprite, knihovna APGE Tools – 1. 12. 2026

**Brikk:**
- Vlastní textury: Import PNG do palety (`res://brikk/textures`), „Replace…“ nahradí výchozí texturu v celém projektu (`res://brikk/overrides/<klíč>.png`, sdílený materiál `.tres` se přepíše), Reset, velikost textury v m (`res://brikk/texture_sizes.json`).
- Malování: výběr paprskem (štítky trojúhelníků z builderu), cíle Part (úsek zdi mezi okny / pás nad a pod oknem, rám, křídlo, ostění, strop, štít, podhled), Wall side, Room (vnitřní strany zdí místnosti), Skirting (sokl); Alt+klik nahradí materiál všude, I = kapátko, zvýraznění pod kurzorem. Křídlo dveří zůstává bez kolize i s vlastním materiálem (povrch `nocol:`), klíče povrchů jdou do scény přes `builder.surface_keys` (opraveno i u vlastních textur).
- Okna/dveře: tah po rovině zdi – podél zdi i nahoru/dolů (parapet), mřížka 0,25 m, Alt = volně po 1 cm, Shift = jen svisle.
- Schody (S): přímé rameno o patro výš, otvor v podlaze/stropě patra nad, kolize jako rampa.
- Nábytek (O): katalog scén a modelů projektu (.tscn/.glb… i exporty z Klay) s náhledy, zády ke zdi, R otočení, Ctrl = na jiný předmět, Alt = volně; ve scéně instance scény pod `BrikkObjects` (skripty, kolize a interakce zůstanou, existující instance se jen přesouvají).
- Logo Brikk a Pixel Studio ve stylu Klay (fasetovaný maskot, Montserrat, jednobarevná ikona karty).

**Klay:** tah šipkou gizma = průsečík paprsku s rovinou obsahující osu (bod pod kurzorem i v perspektivě), osa mířící do kamery → klidný posun po pixelech, mrtvá zóna 3 px, mřížka relativně (objekt mimo mřížku neposkočí), tah za vybraný objekt ho posouvá pod kurzorem (dřív otáčel kamerou). Totéž pro G a osu.

**Pixel Studio:** menu Select (All, Deselect, Reselect, Inverse, Color Range…, Modify › Border/Expand/Contract), dialog „Select Color“ jako Aseprite (4 režimy, barva s hex, tolerance, náhled, kapátko z plátna, barvy obrázku); hůlka: tolerance posuvníkem, Ctrl = všechny pixely barvy, Shift+Alt průnik, vzorek ze všech vrstev. Barevný sloupec vlevo jako Aseprite: paleta, čtverec sytost/jas, pruh odstínu a průhlednosti, hex, „není v paletě“ (klik přidá), Idx. Export „PNG sequence“ (jméno_001.png…, tag, složka, první číslo, po vrstvách).

**APGE Tools:** nová karta „Tools“ (nativní `APGEToolsEditorPlugin`, `gen_tools.py`, `apge_native/tools_hub`) – knihovna nástrojů jako Steam: Recent Tools (velká karta s Open a časem použití, skupiny Today/Yesterday…), All Tools (obálky 2:3, NEW, řazení, hledání), místo pro další nástroje. Čas se měří přes `main_screen_changed` do `apge_tools_usage.json` v konfiguraci editoru. Nový nástroj = záznam v `core/th_registry.gd` + obálky `covers/<id>_capsule.svg`, `_hero.svg`.

**Ověření:** testy klay_ui, klay_sculpt, klay_gizmo (nový), pixel_core, pixel_ui, pixel_select (nový), brikk_core, brikk_ui, brikk_v2 (nový), tools_hub (nový) OK v Godotu 4.7.2; snímky obrazovky zkontrolovány. Neověřeno v GUI APGE (karta Tools v editoru, náhledy katalogu přes EditorResourcePreview, nativní dialogy souborů).

**Doplněk (lišta):** v horní liště hlavních obrazovek zůstává ze studií jen „Tools“ a naposledy použitý nástroj (Klay / Pixel Studio / Brikk / World – podle `th_registry.gd`); ostatní tlačítka plugin Tools schová (`EditorMainScreen::set_button_enabled`). Otevření nástroje z knihovny tlačítko ukáže místo předchozího (`open_tool`), poslední nástroj se pamatuje v metadatech projektu editoru (`apge_tools/last_tool`).

**Doplněk (Pixel Studio – kreslení):** vynechané pixely způsoboval pixel-perfect (zapnutý ve výchozím stavu): mazal rohy v místech, kudy myš skutečně vedla, a při křížení tahu i dříve nakreslené pixely. Pixel-perfect je teď ve výchozím stavu vypnutý (jako v Aseprite) a nikdy nesmaže pixel, přes který tah už prošel. Inkoust „Simple“ (výchozí, jako Aseprite): poloprůhledná barva se složí s pixelem pod ní (alfa se sečte, barvy smíchají) proti stavu před tahem, takže opakovaný průchod v jednom tahu neztmavuje; plně průhledná barva maže; „Copy“ pixel přepíše. Test pixel_select (kreslení) OK.

## ADR-306: Lišta World/Tools, Megascans jako nástroj, hra v okně, Landscape UI, pokládání objektů, instalátor a aktualizace (2026-12-01)

**Lišta:** plugin Tools se registruje jako první z karet APGE, takže naposledy použitý nástroj (i World) stojí vpravo od „Tools“.
**Megascans:** samostatný nástroj (karta „Megascans“, `APGEMegascansEditorPlugin` = `APGEWorldEditor` v režimu jen Megascans); v kartě World sekce zmizela; v knihovně Tools karta s obálkou.
**Hra:** výchozí `run/window_placement/game_embed_mode = -1` (samostatné okno); vložení do karty Game jde zapnout v Nastavení editoru (kdo ho má uložené explicitně, musí ho přepnout ručně).
**Landscape UI (apge_terrain_editor):** hlavička „Landscape“ (skok na mapu světa, přepínač skrytí panelů), režimy jako velké ikony, nástroje jako dlaždice s ikonou a popiskem, kompaktní posuvníky Radius/Strength/Falloff, předvolby štětců (Detail/Medium/Large + vlastní přes „+“, pravé tlačítko smaže; metadata projektu `apge_terrain/brush_presets`). Při aktivním nástroji se doky, záložky scén a spodní panel schovají (APGEStudioFocus); Esc nástroj ukončí a panely vrátí. HUD vlevo dole v 3D pohledu: nástroj, hodnoty a klávesy. Mapa: dvojklik přesune kameru editoru přes `Node3DEditorViewport::set_state` (dřív si ji pohled vracel).
**Pokládání objektů:** oblíbené modely (★, filtr „Favorites only“, `apge_terrain/favorite_assets`), velikost min/max + Alt+kolečko, náhodné otočení s krokem (1/5/15/45/90°), R/Shift+R/Shift+kolečko po kroku, T = reset; přichycení na terén nebo terén i objekty (paprsek proti trojúhelníkům viditelných MeshInstance3D, bližší vyhrává), zarovnání ke sklonu 0–1, povolený rozsah sklonu (mimo něj je náhled průhlednější a kliknutí nepoloží), výškové odsazení, mřížka (výška se dohledá svislým paprskem). Opraveny české/speciální znaky v textech (TTR z UTF-8).
**Instalátor:** `tools/engine_build/release/` – `apge_setup.nsi` (NSIS, instalace pro uživatele do `%LOCALAPPDATA%\Programs\APGE`, bez admina; zástupci Plocha + Start, odinstalace v Aplikacích; jen APGE.exe + `apge_version.txt`, žádné projekty ani assety) a `make_release.sh <exe> <verze>` → `APGE-Setup-<verze>.exe`, `APGE-update.zip`, SHA256SUMS. Nový projekt z Project Manageru obsahuje jen project.godot, icon.svg, .editorconfig (+ skrytou cache `.godot`) – ověřeno.
**Aktualizace:** v knihovně Tools vpravo nahoře „Check for updates“ (`tools_hub/core/th_updater.gd`): GitHub API `repos/eda9777cz-gif/apge/releases/latest`, porovnání s `apge_version.txt` vedle exe (bez souboru = „dev“), stažení `APGE-update.zip`, běžící exe se přejmenuje na `.old`, nové na místo, „Restart now“; `.old` se smaže při dalším startu. Automatická kontrola max. 1× denně. Vydání = tag `vRRRR.MM.N` s assety `APGE-update.zip` a `APGE-Setup-….exe`.
**Ověření:** build Linux + Windows OK; snímky editoru (Linux, OpenGL) – panel Landscape, HUD, focus, Objects; testy tools_hub a updater (13 kontrol) OK. Neověřeno v GUI na Windows: pokládání na objekty, stažení aktualizace z GitHubu (první vydání čeká na nahrání assetů).

## ADR-307: Pixel Studio Outline, Brikk – části zdí, dekály/nápisy/cedule, střechy libovolného tvaru (2026-12-01)

**Pixel Studio – Outline (Edit › Outline…, Shift+O)** jako v Aseprite: barva obrysu, pozadí Mask / barva, tvar (kruh, čtverec, vodorovně, svisle nebo vlastní matice 3×3), Outside / Inside, Preview, Tiled, OK / Apply / Cancel. Jen ve výběru (je-li), indexovaný režim přes indexy palety, OK = jeden krok Zpět (`px_tools.outline_result`, `apply_cel_image`). Test pixel_outline (15 kontrol).
**Brikk – části zdí** (malování, nové cíle): *Area* – obdélník tažením na straně zdi (`regions_a/b`, mřížka 0,25 m, Alt volně); *Band* – sokl / pás / římsa, volitelně vystupující (`bands_a/b`: y0, y1, mat, depth; Shift obě strany, Ctrl všechny zdi patra); *Brush* – měkký štětec, druhá textura prolnutá maskou (`brush_a/b`: PNG 8 px/m od s = −1 m; ShaderMaterial s UV2 v metrech zdi, `BkMaterials.blend_material`). Erase / Alt maže. Vlastnosti zdi: smazání oblastí, pásů, štětce po stranách.
**Brikk – dekály** (nástroj G, `core/bk_decals.gd`, data `building.decals`, uzly `BrikkDecals`): obrázek (PNG kopírovaný do `res://brikk/decals`, poměr stran, pixel-art filtr, průhlednost), text (Label3D: font z projektu, barva, obrys, velikost), cedule (deska s rámem z materiálu Brikku, na zdi nebo odstávající na držáku, text/obrázek z obou stran). Klik na zeď/střechu/podlahu položí, tah posune po povrchu, panel: rozměry, otočení, průhlednost, duplikace.
**Brikk – střechy** (`core/bk_roof.gd`): střecha = obrys + předvolba + nastavení hran; výška = minimum lineárních funkcí (sklon každé hrany, u mansardy/polomansardy druhý sklon nad zlomem, polovalba = posunutá rovina, strop „Cut top at“) → plochy přesně ořezané (facety), štíty po profilu hrany. Předvolby: sedlová, valbová, polovalbová, pultová, plochá, mansardová, polomansardová (gambrel), jehlan, kužel, kopule, vikýř (boky, čelo s oknem, stříška). Nekonvexní pravoúhlý obrys (i natočený) → překrývající se největší obdélníky (úžlabí L/T/U, štít v překryvu → valba), obecný → konvexní díly. Klik = střecha nad sjednocenými podlahami patra (každý samostatný obrys zvlášť); obrys lze kreslit jako mnohoúhelník. Vybraná střecha: předvolba, sklony, přesah, tloušťka, výškový posun, otočení (R / Shift+R), každá hrana Auto/Slope/Gable/Half-hip + vlastní sklon. Staré obdélníkové střechy se při načtení převedou (stejný hřeben).
**Brikk – tvary:** místnost, podlaha i střecha jako obdélník, mnohoúhelník (klikání bodů, Enter / klik na první bod, Backspace) nebo kruh (počet segmentů).
**Plná kvalita v Brikku:** pohled Brikku má `mesh_lod_threshold = 0` – nábytek a modely bez zjednodušených LOD sítí.
**Ověření:** testy brikk_core, brikk_ui (úprava: každý obrys podlah = vlastní střecha), brikk_v2, brikk_v3 (nový, 48 kontrol), pixel_*, tools_hub OK v Godotu 4.7.2; snímky (L dům se sedlovou/valbovou/mansardovou střechou, vikýři, pásy, cedulí). Neověřeno v GUI APGE na Windows.
**Vydávání (pravidlo od 2026-12-01):** po každém nasazení nového APGE.exe se automaticky vydá nová verze na GitHub (eda9777cz-gif/apge, tag vRRRR.MM.N, assety `APGE-update.zip` + `APGE-Setup-….exe` z `tools/engine_build/release/make_release.sh`), jen engine – žádný zdroják ani projekty. Potřebuje propojený GitHub účet v claude.ai (jinak se vydání připraví a čeká).

## ADR-308: Nabídka aktualizace hned ve výběru projektů (2026-12-01)

Nativní `APGEUpdater` (`module/apge_updater.{h,cpp}`, registrace na úrovni EDITOR, idle callback se připojí k `ProjectManager`): po otevření výběru projektů zjistí `releases/latest` na GitHubu; je-li novější než `apge_version.txt`, ukáže okno „APGE Update Available“ (verze, poznámky k vydání, Update Now / Later / Skip This Version – přeskočená verze v EditorSettings `apge/updates/skip_version`). Update Now: stažení `APGE-update.zip` s ukazatelem průběhu (cache OS), rozbalení vedle exe, běžící exe → `.old`, nové na místo, spuštění nové verze (`create_process … --project-manager`) a ukončení staré; `.old` se smaže při dalším startu. Vývojový build bez `apge_version.txt` nic nenabízí. Bez sítě / bez vydání tichý. Test bez sítě: proměnná prostředí `APGE_UPDATE_TEST` = cesta k JSON odpovědi.
**Ověření:** Linux build – okno ve výběru projektů (snímek), celý průběh stažení z lokálního HTTP serveru → výměna exe a zápis verze OK. Neověřeno na Windows (výměna běžícího exe, start nové verze).

## ADR-309: Landscape přes celé okno s přepnutím na uzly, oprava pádů Brikku, log editoru (2026-12-01)

**Landscape:** při vybraném terénu je editor terénu vždy přes celé okno (doky, záložky scén i spodní panel schované – hlídá se každý snímek přes `process_frame`, i když se Output sám otevře), nezávisle na zvoleném nástroji. Tlačítko **Nodes** v hlavičce (nebo **Tab** v 3D pohledu) ukáže strom uzlů, Inspector a ostatní panely; **Full screen** (Tab) vrátí plné okno.
**Brikk – pády:** panely voleb a vlastností se přestavují až po dokončení signálu tlačítka, které změnu vyvolalo (`_rebuild_options` / `_refresh_props` odložené přes `_flush_panels`) – dřív se paleta textur, rozbalovací seznam nebo tlačítko uvolnily uprostřed vlastního signálu. Uzly dekálů ve scéně se přestaví jen při změně dekálů; import obrázku dekálu dělá `scan()` místo `update_file()` (nová složka). Pád v Linux buildu nereprodukován – neověřeno na Windows.
**Log editoru:** patch `main.cpp` – editor zapisuje `user://logs/editor.log` (= `%APPDATA%\Godot\app_userdata\<projekt>\logs\`) včetně výpisu pádu; další pád půjde dohledat.
Opraveny texty s diakritikou / speciálními znaky v UI (TTR z UTF-8) v síťovém editoru, mapě světa a uzlech.

## ADR-310: Multiplayer – uzly a přepracované nastavení (2026-12-01)

Nové uzly (Add Child Node › APGE › **Multiplayer**, vlastní ikony): **APGENetworkSync** (pod uzel – synchronizuje vlastnosti rodiče, prázdný seznam = poloha a otočení; funkce = síťová volání; režim Continuous / On change; ovládá Server / Owner; vyhlazení), **APGENetworkSpawnPoint** (Marker3D, sám se přidá do skupiny spawn bodů), **APGENetworkSpawner** (server vytvoří scénu pro všechny: počet, poloměr, respawn; bez multiplayeru obyčejné instance), **APGENetworkMenu** (vestavěné Host / Join / LAN menu i při vypnutém v nastavení), **APGENetworkEvents** (signály server_started, connected, connection_failed, disconnected, player_joined, player_left, player_spawned + host/join/leave). Uzly sahají na síť až po jejím spuštění (první snímek) – dřív by `get_tree()` sítě byl null.
Project Settings › Multiplayer: **Quick start** s 5 kroky a stavem (zapnuto, scéna hráče, Sync ve scéně hráče, spawn body, menu) a tlačítky Add Spawn Point / Add Connect Menu / Sync Selected Node / Add Spawner / Add Events (do otevřené scény se Zpět; Sync ve scéně hráče = Owner) a **Launch Extra Player Window** (druhé okno hry na test). Zbytek v záložkách Connection / Players / Server / Sync Rules.
**Ověření:** Linux build – dedikovaný server + klient (headless): připojení, signály Events, spawn hráče, Spawner 2 objekty u obou; hra bez multiplayeru vytvoří objekty Spawneru lokálně; snímek nastavení. Neověřeno na Windows v GUI.

## ADR-311: Doky se vracejí, Brikk – střechy na výšce zdí a export budovy (2026-12-01)

**Doky / okno s uzly:** `APGEStudioFocus` má sdílené počítadlo – první studio (Klay, Pixel, Brikk, Story, Landscape) doky schová, až poslední je vrátí (dřív si každé ukládalo „předchozí stav“ a vracelo schovaný stav jiného studia → Scene/Inspector zůstaly pryč). Při startu editoru se zbytkový režim bez rozptýlení vypne.
**Brikk – střechy:** kreslení střechy probíhá v rovině horní hrany zdí aktuálního patra (dřív v rovině podlahy → paralaxa, střecha jinde než označení). Rohy mnohoúhelníku se přichytávají ke koncům zdí (0,4 m), pod kurzorem se zvýrazní obrys místnosti; klik = střecha přesně nad touto místností (i L/T/nepravidelný tvar), bez podlah se použije obrys ze zdí. Sjednocení podlah přes `merge_polygons`.
**Brikk – export:** tlačítko Export v horní liště: budova jako `.tscn` (samostatná scéna se sítěmi, kolizemi, dekály a nábytkem) nebo `.glb` (bez kolizí).
**Ověření:** testy brikk_core, brikk_ui (upraveno: klik = střecha nad místností), v2, v3, v4 (nový: L obrys, rovina střechy, přichycení, export) OK; Linux snímek editoru – doky se po odchodu ze Story vrátí. Neověřeno v GUI na Windows.

## ADR-312: Story – questy, dialogy, NPC, zóny, ukládání (2026-12-01)

**Runtime (C++, `module/apge_story*.{h,cpp}`):** singleton **APGEStory** (načte `apge/story/story_file`, výchozí `res://story/story.tres` = `APGEStoryData`): questy v řetězci (`next_quest`), kroky talk / dialogue / reach / interact / collect / wait / event / none, akce při startu a dokončení, proměnné a podmínky (Expression + `quest_done()` / `quest_active()`), dialogy (řeč, volby s podmínkou, podmínka, akce, konec; dabing `voice=`, animace `anim=`), zvuky, toast, jumpscare (obrázek / scéna / třes kamery), ukládání `save_game` / `load_game` (JSON v `user://saves/`, i stav NPC, zón a scény), automatické uložení po questu, signály pro vše. **Scénář** (`APGEStoryData.parse_script`): `anna: text {voice=…}`, `> volba -> návěští`, `> (podmínka) …`, `# návěští`, `-> skok`, `[if … -> x]`, `[set/add/start_quest/event/sound/dialogue/npc_goto/npc_follow/npc_anim/text/end]`.
**Uzly** (Add Child Node › APGE › **Story**, vlastní ikony): **APGENPC** (model = libovolná scéna, animace idle/walk/run/talk se najdou podle jména, chování Idle / Patrol / Wander / Follow, navmesh nebo přímá cesta, interakce → dialog; při rozhovoru se zastaví a otočí k hráči, hráč se zamkne a kamera se otočí na NPC), **APGETriggerZone** (zvuk, náhodné zvuky, šance, prodleva, cooldown, jednou, jumpscare, dialog, událost, krok questu; vždy signál `triggered`), **APGEQuestTarget** (místo „dojdi sem“, značka nad aktuálním cílem). Interaktivní objekty hlásí krok „interact“ (`story_id` nebo jméno uzlu), zóny se stejným id = sbírání.
**Vzhled dialogů:** `APGEDialogueStyle` – rozvržení Spodní panel s portrétem / Bublina / Visual novel / **Titulky** (Jméno: „text“ bez panelu, obrys písma – styl found-footage/PS1 hororů) / **Caption box** (tmavý pruh, jméno uprostřed, strojopis); předvolby `make_preset()`, písmo, barvy, rychlost psaní, zvuk psaní, okraj. Vlastní UI = scéna s `APGEDialogueUI`. **Cíl na obrazovce** (`apge/story/objective_hud`: vlevo nahoře / uprostřed / vlevo dole / vypnuto).
**Karta Story** (GDScript vložený do exe, `apge_native/story/`, `gen_story.py`, nativní `APGEStoryEditorPlugin`, záznam v knihovně Tools): osnova (příběh, kapitoly s questy v pořadí řetězce, dialogy, postavy, proměnné, hledání), tok příběhu jako karty, editor questu (kroky s výběrem cíle ze scény / vytvořením ve scéně / „Show“), dialog jako **scénář** (zvýraznění, chyby návěští) i **graf** (uzly, propojení myší, pravé tlačítko = nový uzel, start) – obojí stejná data, postavy (barva, portrét, „Add as NPC“), proměnné, šablony questů a dialogů, kontrola chyb, Zpět/Znovu, automatické ukládání, **Play from here** (F7; `res://.godot/apge/story_start.json` – hra z editoru začne vybraným questem / dialogem, předchozí questy hotové), Scene › NPC / Trigger zone / Quest target / **Bake navigation** (NavigationRegion3D ze statických kolizí scény).
**Ověření:** Linux build; runtime test (13 kontrol: načtení, cíl, zamčení hráče a kamera na NPC, volba a akce, odemčení, zóna + signál, čekání, další quest, podmínka, autosave, načtení, událost); test karty (12 kontrol: řetězec, šablony, graf↔scénář beze ztrát, podmínky, akce, přejmenování postavy, uložení, Zpět, Play from here); skripty bez varování při přísném nastavení; snímky karty v editoru, titulků a caption boxu. Neověřeno v GUI na Windows; NPC s navmesh na skutečné mapě neověřeno.

## ADR-313: Retro FX – PS1 / VHS / CRT vzhled kamery (2026-12-01)

Uzel **APGERetroFX** (Add Child Node › APGE › Rendering, kamkoli do scény): postprocess celého obrazu jedním průchodem (`module/apge_retro_fx*.{h,cpp}`, shader canvas_item přes snímek obrazovky) – **rozpixelování** (výška v px, volitelně nižší rozlišení 3D = výkon), **barvy** (méně úrovní + Bayer dithering, jas, kontrast, sytost, tónování), **CRT** (zakřivení, řádky, maska luminoforů), **chromatická aberace**, **film grain**, **VHS** (chvění řádků, pruh posunu pásky, rozmazání barev, sníh; overlay ● REC, text, čas pásky), **objektiv** (vinětace, soudkovité zkreslení, měkké rozmazání, rozmazání pohybem z otáčení kamery, bloom). **PS1 geometrie** pro všechny StandardMaterial3D: chvění vrcholů (přichycení na mřížku pixelů) a afinní textury – patch generátoru BaseMaterial3D (`scene/resources/material.cpp`, v `apply_apge_native.py`), řízené globálními parametry `apge_ps1_snap / apge_ps1_affine / apge_ps1_res` (registruje modul; vypnuto = beze změny vzhledu). Předvolby PS1, VHS, CRT TV, Lo-fi Horror, Found Footage, Clean. „Include UI“ = efekty i přes titulky a menu. Náhled i ve 3D pohledu editoru (vrstva v každém pohledu, jde vypnout).
**Ověření:** Linux build; snímky všech předvoleb (OpenGL) a CRT náhledu v editoru (Vulkan, lavapipe). Neověřeno na Windows GPU; vlastní ShaderMaterialy a terén PS1 chvění nemají.

## ADR-314: Sky – návrh a zapečení oblohy (2026-12-01)

Karta **Sky** (GDScript v exe, `apge_native/sky/`, `gen_sky.py`, nativní `APGESkyEditorPlugin`, záznam v knihovně Tools): živý náhled APGE atmosféry s objemovými mraky (vlastní svět v SubViewportu, rozhlížení myší) a nastavení – slunce (výška, směr, velikost, barva; pod 0° noc s měsícem a hvězdami), mraky (pokrytí, typ, hustota, nadýchanost, velikost, výška, věže, vysoké mraky, barva), atmosféra (fyzikální / vlastní barvy, opar), mlha u obzoru, hvězdy navíc, horizont (barva země, vrstvy siluet hory / kopce / les / město s náhledem profilu), retro (rozlišení, barvy, dithering, ostré pixely), výstup (velikost, kvalita). Předvolby Clear Day … Horror Night, PS1 Dusk. **Bake:** 6 snímků 90° → panorama (`APGESkyBaker`: `cube_to_panorama`, `finish` – hvězdy, země, opar, siluety, retro) → `res://sky/<jméno>.png` + `<jméno>.tres` (Sky + PanoramaSkyMaterial, návrh uložen v metadatech – Open ho vrátí). **Apply to scene:** WorldEnvironment s oblohou z textury (APGE atmosféra v něm vypnutá), okolní světlo z oblohy, DirectionalLight podle slunce / měsíce, se Zpět. Ve hře = jedna textura, žádný raymarching mraků.
**Ověření:** Linux build, zapečení PS1 Dusk a Horror Night (Vulkan lavapipe), snímky karty v editoru. Neověřeno na Windows GPU.

## ADR-315: Story – hudba na pozadí (2026-12-01)

Hudba pro pasáže příběhu: **quest** (hraje od startu questu), **krok** (tlačítko ♪ u kroku), **dialog** (hraje během dialogu, potom se vrátí předchozí), **Trigger zone** (skupina Music) a akce ve scénáři `[music res://…ogg 2 -6]` (prolnutí s, hlasitost dB) / `[music stop 3]`. Prázdné = beze změny, `stop` = ticho. Runtime `APGEStory.play_music / stop_music / get_music`, signál `music_changed`: dva přehrávače s prolínáním, skladba hraje dokola (i WAV), hraje i v pauze, sběrnice `apge/story/music_bus`, ukládá se do uložené hry. Karta Story: výběr souboru, Stop, hlasitost, prolnutí, poslech ▶, kontrola chybějících souborů.
**Ověření:** Linux build; runtime test (7 kontrol: quest, dialog, akce, návrat po dialogu, stop krokem, dozvuk, načtení); test karty OK. Neověřeno v GUI na Windows.

## ADR-316: Brikk – vlastní dveře, okna a schody z Klay (2026-12-01)

Dveře, okna a schody můžou být model (.glb / .tscn, typicky export z Klay): v nástroji **Model** = Standard (Brikk) nebo model ze seznamu (nejdřív `res://brikk/parts/<druh>s/`, pak vše s „door / window / stair“ v názvu), **New in Klay** založí model ze šablony a export (Ctrl+E) míří rovnou do `res://brikk/parts/<druh>s/`, **Edit in Klay** otevře .klay vedle modelu. Model se roztáhne na otvor (šířka po X, výška po Y od 0, tloušťka po Z – střed ve zdi; Flip = otočit, Model size = otvor podle modelu), schody na šířku, délku a výšku patra (stoupají po −Z, spodek na max Z). Otvor ve zdi a díra v podlaze zůstávají, vlastní okno má neviditelnou kolizi, vlastní schody mají kolizní rampu. Ve scéně instance pod `BrikkParts` (zachovají skripty), v pohledu Brikku náhled. Data: `asset`, `flip` u otvoru / schodů. **Klay šablony** Door (Brikk), Window (Brikk), Stairs (Brikk) se správnými rozměry a počátkem.
**Ověření:** test brikk_v5 (15 kontrol) + brikk_core, ui, v2, v3, v4 OK; snímek. Neověřeno v GUI na Windows.

## ADR-317: Klay – malování na model (ostřejší, bez děr) a štětce z Pixel Studia (2026-12-01)

Opravy: štětec se ořízne na plochu, na kterou se kreslí (dřív přetékal v atlasu na jiné díly → barva „jinde“ / „nikde“), tah se dopočítává mezi pozicemi myši (body po 3 px) i mezi texely na ploše (Bresenham) – žádné mezery, plocha sítě bez UV dostane UV automaticky, socha v Paint ukáže radu (malovat ji jde v Sculpt), guma vrací základní barvu dílu (průhlednost jen se zaškrtnutím – dřív dělala neviditelná místa). **Detail** 8–128 px/m přímo v panelu (ostřejší malování). Nové štětce: Spray (S, hustota), Dither (D, dvě barvy), Shade (H, tmavší / světlejší jednou za tah), čtvercový / kulatý štětec až 16 px ([ a ]), Shift+klik = rovná čára od posledního bodu.
**Ověření:** test klay_paint (12 kontrol) + klay_ui, core, mesh, gizmo, sculpt OK; snímek. Neověřeno v GUI na Windows.

## ADR-318: Cutscenes – cutscény ze záběrů a časové osy (2026-12-01)

**Runtime** (`module/apge_cutscene.{h,cpp}`): `APGECutsceneData` (Resource, `res://cutscenes/<id>.tres`, nastavení `apge/cutscenes/folder`) a singleton **APGECutscenes** (play / play_data / stop / skip / seek, signály cutscene_started / finished / event, statické `evaluate_camera` pro náhled). Záběry jdou za sebou; kamera: Still, Move (start → konec, plynulé / konstantní / zrychlení / zpomalení), Look at (pohyb s pohledem na cíl), Orbit (poloměr, výška, úhel), Follow, Rail (Path3D, pohled na cíl nebo po dráze), FOV a hloubka ostrosti od–do, třes, ruční kamera; přechod střih / přes černou. Klipy na časové ose: **dialog** (vzhled, jména a barvy postav ze Story, dabing), **postavy** (dojdi / doběhni – NPC navigací, jiné uzly lineárně – teleport, animace, otoč se, ukaž / skryj), **zvuk a hudba** (Story play_sound / play_music), **efekty** (stmívání do / z barvy, titul kapitoly, třes, zpomalení, velikost pruhů, toast), **události** (APGEStory.story_event + cutscene_event). Pruhy (letterbox), hráč zamčený (volitelně skrytý), přeskočení podržením Esc / Enter / mezerníku 1 s (události a stav postav / hudby se provedou), kamera a hráč se vrátí. **Story:** krok „Watch cutscene“, akce `[cutscene id]`, Trigger zone `cutscene`. Spuštění z editoru (`res://.godot/apge/cutscene_start.txt`) a z příkazové řádky `-- --apge-cutscene=<id> [--apge-cutscene-quit]`.
**Karta Cutscenes** (GDScript v exe, `apge_native/cutscene/`, `gen_cutscene.py`, `APGECutsceneEditorPlugin`, záznam v knihovně Tools): náhled ve světě otevřené scény (kamera cutscény, pruhy, stmívání, titul, titulky), pás záběrů (storyboard), časová osa se 6 stopami (tažení, délka, přichycení, dvojklik = nový klip, zoom), vlastnosti záběru / klipu, + Shot z 3D pohledu / z volné kamery náhledu / kopie, hotové pohyby (Push in, Pull out, Pan, Crane up, Slide, Dolly zoom, Orbit, Handheld, Shake), výběr cílů a drah ze scény, Zpět, Play (mezerník), **Play in game** (F6), **Export video** (Movie Maker: `--write-movie res://cutscenes/video/<id>.avi`, 30 fps, 1920×1080).
**Ověření:** Linux build; runtime test (12 kontrol: záběry, pohyb, přechod, orbit, kamera a zámek hráče, pohyb postavy, událost, konec, vrácení, skrytí, přeskočení) + krok questu (2); skripty bez varování; snímek karty v editoru (Vulkan lavapipe). Neověřeno v GUI na Windows, export videa neověřen.

## ADR-319: Klay – low-poly postavy, kostra a animace (2026-12-02)

**Generátor postav** (`klay/core/klay_character.gd`, Rig › New character…): člověk, zombie, zvíře na 4 nohách, pták; styl Realistic / Chibi / Blocky (lidé), výška, hlava, šířka, ruce / křídla, nohy, vlasy, lokty a kolena, obličej namalovaný do textury, barvy. Postava se rovnou skládá ze skupin = kostí s klouby (pivot) a uloží se jako nový `.klay`.
**Kostra:** kost = skupina, kloub = pivot (nástroj Pivot); díly se hýbou s kostí pevně (PS1 styl, jedna kost na vrchol). **Auto-rig humanoid** roztřídí volné díly podle polohy do Head / Body / LeftArm / RightArm / LeftLeg / RightLeg (+ Hips); **Bone from selection** udělá kost z vybraných dílů. V režimech Rig a Animate se kreslí kosti v pohledu.
**Animace** (`klay/core/klay_anim.gd`, `klay/ui/klay_anim_panel.gd`, režim Animate): animace v `.klay` (`animations`: klíče rotace / posunu po kostech), nové s názvy pro APGE NPC (idle, walk, run, talk, jump, attack, hit, death, fly, sit, wave) i vlastní, délka, smyčka, přehrávání (mezerník), časová osa s klíči po kostech (klik = čas, tažení klíčů), otočení kosti gizmem nebo čísly s automatickým klíčem, Key all (K), smazání klíče, kopírovat / vložit / vložit zrcadleně (Left ↔ Right) pózu, onion skin (předchozí a další klíč průhledně). Klik na díl vybere jeho kost.
**Export:** model s animacemi se exportuje se Skeleton3D (kost na skupinu), skinem a AnimationPlayerem (názvy animací malými písmeny) – v `.glb` i ve scéně.
**Ověření:** test `tests/klay/klay_anim_test.gd` (20 kontrol: generátor všech druhů, výška, Animate, výběr kosti, gizmo → klíč, interpolace, póza, zrcadlení, Skeleton3D, skin, AnimationPlayer, GLB tam a zpět, auto-rig) + všechny dosavadní testy Klay a Brikk OK; snímek karty. Neověřeno v GUI na Windows.

## ADR-320: Hráč a NPC – celá logika jako upravitelný GDScript (2026-12-02)

**Požadavek:** hráč (APGECharacter) a NPC (APGENPC) fungují bez skriptu stejně jako dosud (logika v C++); po připojení skriptu má skript v sobě veškerou logiku napsanou v GDScriptu, aby šla upravit, přepsat nebo rozšířit.
**Řešení:** vlastnost `native_logic` (výchozí true) u obou uzlů – false = engine přeskočí vlastní fyziku, kameru, animace, interakci a vstup myši (NPC: pohyb, hlídka, bloumání, sledování, natáčení, animace). Vestavěné **šablony skriptů** (Attach Script, předvybraná pro daný uzel): **APGE Player – full code** (`apge_native/script_templates/APGECharacter/full_player.gd`: pohyb, sprint, chůze, skrčení se stropem, skok, přelez, plavání, kamera TPP/FPP s kolizí a zpožděním, natočení na cíl dialogu, rozpoznání a přehrávání animací, interakce a výzva [E], myš a gamepad) a **APGE NPC – full code** (`APGENPC/full_npc.gd`: cíl přes navmesh / přímo, hlídka po Path3D nebo bodech, bloumání, sledování hráče, rozhovor, animace s odhadem názvů). Šablona v `_ready` nastaví `native_logic = false`; smazáním řádku se vrátí logika enginu. Uzly (kapsle, model, kamera, výzva, navigační agent) dál staví engine – skript k nim má přístup (`get_model_root`, `get_camera`, `get_animation_player`, `get_skeleton`, `get_head_bone`, `get_collision_shape`, `get_prompt_label`, `get_water_level_at`, `get_look_pitch`, `consume_scripted_jump`, `get_scripted_sprint`, `sync_runtime_state`; NPC `get_navigation_agent`, `get_goal_position`, `is_running`, `clear_goal`, `get_follow_target`, `get_face_target`, `get_home_position`, `get/set_facing_yaw`, `get_animation_player`). Příkazy Story a Cutscenes (zámek vstupu, cíl pohledu, go_to, follow, rozhovor) jdou dál přes engine a skript je čte.
**Patch Godotu:** `apply_apge_native.py` kopíruje `script_templates/*` do `modules/gdscript/editor/script_templates/` a `editor/template_builders.py` generuje texty šablon přes `String::utf8` (čeština v komentářích).
**Ověření:** Linux build; `tests/tools/scripted_logic_test.gd` (12 kontrol: native_logic, pohyb skriptem = pohyb enginem na 1 cm, kamera za hráčem, skok, NPC dojde do cíle se signálem arrived); obě šablony bez varování při přísném nastavení (untyped / unsafe jako chyby). Neověřeno v GUI na Windows (dialog Attach Script, pocit z ovládání).

## ADR-321: Budovy do knihovny objektů, srovnání terénu pod objektem, kolečko a rychlá kamera, nové obálky Tools (2026-12-03)

**Brikk – knihovna budov:** „New building“ už nevkládá budovu do otevřené scény. Uloží ji jako vlastní scénu `res://buildings/<Název>.tscn` (základní dům 6 × 4 m), otevře ji v editoru a upravuje se v Brikku; změny se ukládají samy (1 s po úpravě, `EditorInterface.save_scene`). Budova se tak objeví v Landscape › Objects a pokládá se jako ostatní modely (instance – úprava v Brikku se projeví ve všech položených kusech). Výběr budov v liště ukazuje i knihovnu („(library)“); výběr položené instance otevře její scénu. Mimo editor (testy) zůstává `new_building_in_scene()`.
**Landscape › Objects:** volba **Flatten terrain under object** + **Flatten: soft edge** (m): po položení na terén se terén pod půdorysem (obdélník z AABB modelu, natočený s objektem) srovná na výšku kliknutí, okraj se plynule prolne; vlastní krok Zpět. Streamovaný terén: razítka štětce Flatten po půdorysu. Objekt položený na jiném objektu terén nemění.
**Oprava kolečka:** Shift / Alt + kolečko (otáčení / velikost) a Ctrl + kolečko (štětec) pohltí i puštění kolečka – kamera editoru se už neoddaluje (View3DController zoomoval na uvolnění). Shift + vodorovné kolečko otáčí také.
**Kamera editoru:** Shift při létání (pravé tlačítko + WASD) = 8× rychleji místo 3× (patch `scene/debugger/view_3d_controller.cpp`).
**APGE Tools – obálky:** nové obálky všech nástrojů (capsule 600×900, hero 920×430) v jednotném stylu: tmavé pozadí s barvou nástroje, ilustrace toho, co nástroj dělá (postava s kostrou a gizmem, pixel sprite s paletou, izometrický půdorys domu, quest a dialog, obloha k zapečení, záběr a časová osa, mapa s řekou a cestami, assety s importem), logo nástroje (maskoti Klay / Brikk / Pixel ponechány), název a podtitul jako křivky (Inter) a dvouřádkový popis. Generátor `apge_native/gen_covers.py` (fontTools + Inter); staré obálky v `temp/_to_delete/old_covers_321`.
**Ověření:** Linux build; Brikk testy (6 sad) OK; obálky vykreslené přes ThorVG enginu. Neověřeno v GUI na Windows: knihovna budov (otevření / automatické ukládání), srovnání terénu, kolečko, rychlost kamery.

## ADR-322: Obálky APGE Tools z obrázků (Gemini) (2026-12-03)

**Požadavek:** použít obrázky vygenerované uživatelem v Gemini (`Downloads\APGE Tools`, 8× 848×1264, bez textu) jako obálky nástrojů.
**Řešení:** obálky jsou předem složené JPG v `tools_hub/covers/<id>_capsule.jpg` (848×1272) a `<id>_hero.jpg` (1380×645): obrázek jako pozadí + překryv s logem, názvem, podtitulem a popisem (`gen_covers.py <out> <icons> --overlays`). Hero = horní část obrázku vpravo, levý a spodní okraj lineárně prolnutý do barvy pozadí. Skládá `apge_native/compose_covers.py` (ImageMagick + rsvg-convert); zdrojové obrázky v `apge_native/cover_art/source/<id>.jpg`. `th_screen._cover` bere nejdřív `.jpg`, jinak `.svg` (zůstává „More tools“); `gen_tools.py` balí i `.jpg`. Vektorové obálky z ADR-321 v `temp/_to_delete/svg_covers_322`.
**Ověření:** Windows build; obálky zkontrolované jako obrázky; JPG se v enginu načte (848×1272). Neověřeno v GUI na Windows (karta Tools).

## ADR-323: Cutscenes – let volné kamery náhledu přes WASD (2026-12-03)

**Požadavek:** nastavování pozice kamery pro záběry bylo pomalé (jen otáčení pravým tlačítkem, kolečko dopředu/dozadu, posun prostředním); uživatel chce WASD a Shift pro zrychlení. Volby uživatele: aktivní při držení pravého tlačítka, Q/E dolů/nahoru, Shift zrychlí + kolečko mění rychlost.
**Řešení** (`apge_native/cutscene/ui/cs_screen.gd`, `gen_cutscene.py`): při držení pravého tlačítka v náhledu WASD let v rovině pohledu, Q/E po svislé ose světa, Shift 3× (`FLY_SHIFT_MUL`), kolečko při drženém pravém tlačítku mění rychlost 0,25–200 m/s (výchozí 5, krok ×1,2), rychlost a nápověda v rohu náhledu. Pravé tlačítko v náhledu zapne volnou kameru samo (zastaví přehrávání, zaškrtne Free camera). Náhled po stisku převezme fokus a klávesy letu spolkne (nepíšou do polí, nespouštějí zkratky editoru). Pohyb v `_process` přes `Input.is_physical_key_pressed` (nezávislé na rozložení klávesnice). Kolečko bez pravého tlačítka a posun prostředním beze změny.
**Ověření:** Windows build (46 min, nová session); Linux build + test `tests/cutscene/cs_fly_test.gd` (11 kontrol: zapnutí pravým tlačítkem, W/E/D, Shift 3×, kolečko = rychlost, bez pravého tlačítka WASD nic, kolečko posun; skript bez chyb a varování). Neověřeno v GUI na Windows.

## ADR-324: Cutscenes – dráha kamery z klíčů, nahrání letu, kreslení trasy shora a UI jako Unreal Sequencer (2026-12-03)

**Požadavek:** tvorba záběrů má být mnohem jednodušší, cesta kamery (např. průlet nad mapou) jde vytvořit přímo v nástroji, celé UI profesionálnější a přehlednější. Volby uživatele: klíče z volné kamery + nahrání letu + kreslení trasy shora; úprava v náhledu i v pohledu shora; vzor Unreal Sequencer; snímky UI si model dělá sám.
**Runtime** (`module/apge_cutscene.{h,cpp}`): režim kamery `path` – `camera.keys: [{t, pos, rot, fov, dof_distance, dof_blur}]`, poloha `Vector3::cubic_interpolate_in_time`, natočení `Quaternion::spherical_cubic_interpolate_in_time` (nestejné rozestupy klíčů bez zákmitů), FOV a ostření lineárně; `look`: `keys` / `along` (po směru dráhy) / `target`. Statická metoda `APGECutscenes.evaluate_path(camera, t)` (náhled kreslí dráhu z ní – jeden zdroj pravdy s hrou).
**Karta** (`apge_native/cutscene/`): rozdělena na `cs_screen.gd` (rozložení, Details, akce), `cs_view.gd` (náhled, volná kamera, dráha a tahatelné klíče), `cs_topview.gd` (ortografická mapa: dráha, klíče, značka kamery, kreslení trasy, zoom/posun, dvojklik = přesun kamery), `cs_timeline.gd` (sekvencer: stopy s ikonou a „+“, pravítko s časovým kódem, záběry jako sekce, řádek Camera keys s tahatelnými klíči), `cs_style.gd` (barvy a styly), nové ikony.
**Tvorba dráhy:** K = klíč z pohledu náhledu na ukazateli (záběr bez klíčů se převede na Camera path; po posledním klíči se ukazatel posune o Key step, výchozí 2 s, a záběr prodlouží; K na čase existujícího klíče ho přepíše). R = nahrávání letu v reálném čase (vzorky každý snímek → Ramer–Douglas–Peucker na poloze 0,35 m a úhlu 4°, `CsModel.simplify`). Draw route = klik do mapy: výška nad terénem (`APGETerrain.get_height_at`, jinak fyzikální paprsek, jinak 0), čas podle rychlosti, natočení po směru se sklonem (`aim_along`). Even speed (časy podle vzdálenosti), Trim to keys, Clear, Look through / Set from view u klíče.
**UI:** horní lišta (cutscéna, New/Duplicate/Delete, titul, stav, Zpět/Znovu, Play in game, Export video), lišta náhledu (Free camera, Key, Record, Draw route, Path, Top view, + Shot ▸ Camera path), transport s časovým kódem, Details se sbalitelnými sekcemi (Shot, Camera, Key N, Lens, Camera feel), sekvencer. Zkratky K, R, „,“ / „.“, ← →, Home/End, Del, Enter/Esc, Ctrl+Z / Ctrl+Y. Mapa se vykresluje jen při změně (UPDATE_ONCE + obnova po 2 s), ortografická kamera 300 m nad nejvyšším bodem (LOD/HLOD zůstanou vidět), vlastní prostředí bez mlhy.
**Ověření:** Linux build (s X11) + testy `tests/cutscene/cs_path_test.gd` (24 kontrol: klíče, průchod klíčem, plynulost, natočení, evaluate_camera, Zpět/Znovu, nahrání a zjednodušení, trasa – výška, čas, směr, stejná rychlost, tažení klíče myší, klik do mapy, uložení) a `cs_fly_test.gd` (11 kontrol), skripty bez chyb a varování; snímky UI přes Xvfb + lavapipe; Windows build. Neověřeno v GUI na Windows (karta v editoru, mapa velkého světa).
**Pozn. k testům:** testovací projekt má mít kopii `cutscene/`, ne symlink – Godot jinak zapíše `.uid` a `.import` do zdrojů.

## ADR-325: Pixel Studio – výběr levým / pravým tlačítkem, Ctrl přidá, nový sprite podle výběru (2026-12-03)

**Výběr (obdélník, laso, kouzelná hůlka):** levé tlačítko vybírá; **Ctrl nebo Shift** + tah přidá další oblast (zůstane i původní, více oblastí najednou); **pravé tlačítko nebo Alt** + tah ubírá z výběru; Shift+Alt = průnik (jako Aseprite). Color Range má režimy Přidat / Ubrat v dialogu jako dosud. Hůlka: Ctrl už neznamená „všechny pixely barvy“ – to dělá vypnutá volba Contiguous.
**Nový sprite:** při otevřeném spritu s výběrem předvyplní dlaždice **Custom** šířku a výšku podle obdélníku výběru (např. 36 × 24 px); hodnoty jdou přepsat (jako Aseprite). Plátno nového spritu je prázdné.
**Ověření:** `tests/pixel/pixel_select_test.gd` (+7 kontrol: obdélník, Ctrl přidá druhou oblast, pravé tlačítko ubere, nový výběr bez modifikátoru, velikost výběru, Custom 36×24, bez výběru 48) a ostatní testy Pixel Studia OK; build Windows synchronizovaný s ADR-323/324 (Cutscenes). Neověřeno v GUI na Windows.

## ADR-326: Klay – přesný a konzistentní posun gizmem (2026-12-03)

**Problém:** posun za šipku gizma byl nekonzistentní – malý tah posunul o voxel, o kousek větší tah objekt „odhodil“. Příčina: délka se počítala průsečíkem paprsku myši s rovinou přes osu; u os šikmo ke kameře roste výsledek hyperbolicky (blíž k úběžníku = obrovský skok).
**Řešení:** `_axis_amount` (klay_viewport.gd) je lineární podle obrazovky: posun myši se promítne na směr osy na obrazovce a vydělí délkou 1 m osy v pixelech (měřeno v bodě gizma na začátku tahu) – každý pixel posune stejně, v místě gizma odpovídá 1 m na obrazovce 1 m posunu. Osa skoro do kamery: délka metru se omezí zdola na 50 % (klidný posun). Mrtvá zóna 3 px, krok mřížky relativně k začátku tahu, Shift = jemně (beze změny). Platí pro posun, změnu velikosti (box), pivot, vysunutí a modální G.
**Ověření:** `tests/klay/klay_gizmo_test.gd` (nové kontroly: posun úměrný pohybu myši 20/40/80 px, 1 m na obrazovce = 1 m) + ostatní testy Klay OK. Nasazeno jako 2026.12.17 (APGE.exe; pozor: první build se nepřelinkoval – SCons nevidí změnu v tenkém archivu .a, exe bylo potřeba smazat a sestavit znovu), **nevydáno na GitHub** (na přání uživatele). Neověřeno v GUI na Windows.

## ADR-327: Particles – nástroj na efekty částic (karta „Particles“, VFX Studio) (2026-12-03)

**Cíl:** jednoduchý a modulární nástroj na částice pro úplné začátečníky (jako Unreal Niagara, ale čistší): knihovna hotových efektů + moduly, 3D i 2D, PS1/pixel vzhled, vlastní sprity z Pixel Studia.
**Karta Particles** (`apge_native/particles/`, vloženo v exe jako ostatní studia, `APGEParticlesEditorPlugin`): vlevo knihovna (32 předloh v 6 kategoriích – oheň a kouř, počasí, voda, boj, magie, 2D a UI – + „My effects“, hledání), uprostřed živý náhled (3D s orbitou, podlahou a kolizí nebo 2D; pauza, restart, rychlost 0,1–2×, pozadí tmavé/den/šedé, „Move emitter“ do kruhu, jednorázové efekty se opakují), vpravo **Quick settings** (pár hlavních posuvníků předlohy, přepínač 3D/2D) a stack modulů: Spawn, Shape, Velocity, Forces (gravitace, vítr, turbulence, orbit, tlumení), Color (barvy začátek/střed/konec, prolínání, záře), Size (křivky), Rotation, Collision, Render (sprite, natočení, blend, měkké hrany, model, stopa, sprite sheet), Light (blikání), Sound, Retro (pixely, fps, počet barev). Moduly jde zapnout/vypnout, sbalit, přidat, odebrat; Zpět/Znovu (Ctrl+Z/Y), Ctrl+S, mezerník = restart.
**Uložení:** `res://particles/<název>.tscn` – běžné uzly Godotu (GPUParticles3D/2D, OmniLight3D/PointLight2D s AnimationPlayerem na blikání, AudioStreamPlayer, GPUParticlesCollisionHeightField3D), data efektu v metadatech `apge_particles` → jde znovu otevřít a upravit; funguje bez skriptů (přetažení do scény, Landscape › Objects, „Add to scene“). Vestavěné sprity (soft, circle, smoke, spark, drop, leaf, star, square, ring) jsou procedurální 64×64 a ukládají se přímo do scény.
**Pixel Studio:** „Edit sprite in Pixel Studio“ vytvoří `res://particles/sprites/<efekt>_sprite.png`, otevře ho v Pixel Studiu; efekt pak čte `.aseprite` (snímky = sprite sheet) a po návratu na kartu se obnoví.
**Ve hře:** `APGEParticles.spawn("campfire", position[, parent])` (C++, statická) – načte efekt, vloží do aktuální scény, spustí; jednorázový efekt se po doběhnutí sám smaže.
**Trail** (stopa) jen ve Forward+/Mobile – v Compatibility se vypne (Godot ji tam nepodporuje).
**APGE Tools:** nový záznam Particles („VFX Studio“, kategorie Effects, barva #ff8a3d), obálky z obrázku z Gemini (`cover_art/source/particles.jpg`); uloženy i zdroje obálek pro další nástroje (ui_theme, food_chain, animals, vehicles).
**Ověření:** `tests/particles/particles_test.gd` – všech 32 předloh se postaví (3D/2D, process material), uložení + načtení 4 efektů, vypnutý modul světla, obrazovka (undo/redo, přepnutí 2D/3D, náhled) – OK v Godotu 4.7.2 (Compatibility, xvfb). Neověřeno v GUI na Windows (vzhled náhledu, Pixel Studio propojení, APGEParticles.spawn ve hře).

## ADR-328: UI Theme – vzhled UI hry a hotová menu (karta „UI Theme“) (2026-12-03)

**Cíl:** jedním místem nastavit vzhled celého UI hry a mít hotové obrazovky (bez skládání vlastních obrazovek a bez akcí bez kódu – nevybráno).
**Karta UI Theme** (`apge_native/ui_theme/`, `APGEUIThemeEditorPlugin`): vlevo **styl** – 6 předloh (Clean Dark, Clean Light, Horror, Retro PS1, Pixel, Sci-fi; přepnutí zachová vlastní písma a zvuky), 7 základních barev (hlavní, akcent, pozadí, panely, text, nápovědy, varování/život), písmo (Sans/Serif/Mono jako SystemFont, vlastní font textu a nadpisů, velikosti, VELKÉ nadpisy), tvar (zaoblení, okraj, stín, odsazení, průhlednost panelů, Pixel = ostré hrany a font bez vyhlazení), zvuky (najetí, klik, zpět, hlasitost); uprostřed **živý náhled** (All elements + 9 předloh) v rozlišení 1080p / 720p / široké / Steam Deck přes ukázkovou „herní“ scénu, prázdné pozadí nebo vlastní obrázek; vpravo **prvky** (tlačítko, velké tlačítko menu, panel, okno, popisek, posuvník, zaškrtávátko, pole/seznam, záložky, tooltip, progress bar) – každá hodnota „Auto“ (dopočet ze základních barev) nebo ručně. Zpět/Znovu, Ctrl+S.
**Uložení:** `res://ui/theme.tres` (běžný Godot Theme; styl v metadatech `apge_ui_style` → jde znovu otevřít) a nastaví se jako `gui/theme/custom` projektu. Varianty: Label `Title`/`Subtitle`/`Hint`, Button `BigButton`, PanelContainer `Card`, Panel `Backdrop`, ProgressBar `HealthBar`; ikony zaškrtávátek a úchytů posuvníku kreslené do obrázků (motiv je soběstačný).
**Hotové předlohy** (Add to project / Add all screens → `res://ui/<id>.tscn` + skripty v `res://ui/scripts/`, existující scéna se nepřepíše): hlavní menu (New Game přes načítací obrazovku, Continue = poslední uložení, Load, Settings, Quit), pauza (Esc, pauzne strom), nastavení (fullscreen, rozlišení, kvalita APGE `rendering/apge/quality/preset` + `APGEQuality.apply_to_environment`, render scale, FSR 2, V-Sync, hlasitosti sběrnic, přemapování kláves i gamepadu, titulky, jazyk, citlivost myši → `user://settings.cfg`), ukládání/načítání (sloty přes `APGEStory.save_game/load_game/has_save` + náhled PNG), HUD (život/stamina z vlastností hráče nebo `set_health`, kompas z kamery, cíl z `APGEStory.get_objective`, nápověda `show_prompt`), inventář (Tab / akce `inventory`, `add_item/remove_item/has_item`, signál `item_used`), načítací obrazovka (vláknové načítání, tipy), smrt (`show_screen`), titulky. Společné funkce v `ui_kit.gd` (zvuky motivu na všechna tlačítka, `goto_scene`, nastavení).
**Ověření:** v Godotu 4.7.2: všech 6 stylů postaví Theme, uložení + načtení stylu, všech 9 předloh se uloží a ve hře spustí (pauza, inventář, HUD, smrt volané z testu), obrazovka nástroje (předlohy, prvky, Zpět/Znovu), snímky náhledu (xvfb). Neověřeno v GUI na Windows.

## ADR-329: Zvířata (APGEAnimal), předlohy chování, spawn zóny a nástroj Food Chain (2026-12-03)

**Uzly a data (C++ `apge_animal.{h,cpp}`):** `APGEAnimalProfile` (Resource, `res://animals/<druh>.tres`; v inspektoru skupiny Species, Body, Senses, Needs, Personality, Group, Combat, Food, Animations, Sounds; pole **Preset** načte jednu ze 14 předloh: deer, boar, wolf, bear, rabbit, fox, cow, sheep, dog, ground_bird, bird_flock, raptor, fish, zombie_animal), `APGEAnimal` (CharacterBody3D: profile, debug_ai, skupina/vůdce, hladina vody, domov; příkazy `go_to/flee_from/follow/attack/stop_command/set_need/get_need/damage/kill`; signály `noticed/fled/attacked/hurt/died/ate/decided`; statické `get_wind` (počasí APGE), `get_world_hour`, `get_rain`, `make_noise/get_noises`), `APGEFoodChain` (Resource `res://animals/food_chain.tres`: druhy + vztahy eats/grazes/fears/defends; `get_default()` čte soubor, jinak vestavěný vyvážený příklad), `APGEAnimalSpawnEntry` + `APGEAnimalSpawner` (oblast krabice/kruh/polygon/celý svět kolem hráče, obrys v editoru, max. počet, vzdálenost objevení/zmizení, mimo pohled hráče, hodiny, déšť, výška ptáků, hladina ryb, dobíjení podle řetězce, signál `spawned`).
**Chování v GDScriptu:** `apge_native/animals/runtime/animal_brain.gd` a `spawner_brain.gd` → `gen_animals.py` → `module/apge_animal_files.gen.h`; engine je za běhu zkompiluje a připojí k uzlu bez skriptu (i v exportované hře). Stejný `animal_brain.gd` je šablona skriptu **APGE Animal – full code** (`script_templates/APGEAnimal/full_animal.gd`, generuje `gen_animals.py`). Mozek: vnímání (zrak s úhlem, čich po větru, sluch, hluk), potřeby (hlad, žízeň, únava, strach, společnost), rozhodování podle užitku (flee, fight, hunt, scavenge, graze, drink, rest, socialize, follow, wander, idle) s důvodem, pohyb po zemi / ve vzduchu (kroužení, hejno) / ve vodě, ptáci na zemi vzlétnou při strachu, poplach ve skupině, útok na zvíře/hráče (damage / take_damage / apply_damage / hit / vlastnost health), mršiny, animace podle jmen nebo odhadu, zvuky, **Debug AI** (Label3D nad zvířetem). Bez modelu/kolize doplní jednoduché tělo.
**Karta Food Chain** (`apge_native/food_chain/`, `APGEFoodChainEditorPlugin`, `gen_food_chain.py`): graf druhů (bubliny barevně podle úrovně, pravým tahem nový vztah, preference 1–5, auto rozložení do pater), + druh (předlohy, vlastní předlohy z res://animals, rostliny, hráč, lidé, vlastní), **New animal preset** (uloží APGEAnimalProfile do res://animals a otevře v inspektoru), počty ze spawn zón ve scéně, simulace populací (30 dní – 3 roky, logaritmický graf, upozornění na vymření / přemnožení / hlad dravců), Zpět/Znovu, Ctrl+S.
**Ověření:** Linux build APGE (headless + xvfb): spawn zóna doplní jeleny, vlky a hejno ptáků, mozek se připojí, vlci loví, jeleni utíkají, ptáci létají; šablona full code se zkompiluje; simulace výchozího řetězce na 1 rok „balanced“; karta Food Chain (uložení, předloha, Zpět/Znovu, snímek). Windows build nasazen jako 2026.12.19 (nevydáno – vydání až po dokončení Vozidel, přání uživatele). Neověřeno v GUI na Windows (vzhled, Debug AI v editoru, chování v reálné scéně s terénem).

## ADR-330: Vozidla (APGEVehicle), předlohy jízdních vlastností, provoz a nástroj Vehicles (2026-12-03)

**Požadavek:** vozidla podle sekce 5 návrhu (dokument na druhém účtu uživatele, tento model ho neviděl – navrženo podle zadání): APGEVehicle + APGEVehicleProfile s předvolbami, arkádové řízení jako GTA, šablona Car v Klay, nastupování dveřmi s animací, světla a zvuky, AI provoz po silnicích World, volitelné poškození, šablona „APGE Vehicle – full code“; logika ve vestavěném GDScriptu jako u zvířat; obálka `cover_art/source/vehicles.jpg`.
**Uzly a data (C++ `apge_vehicle.{h,cpp}`):** `APGEVehicleProfile` (Resource, `res://vehicles/<id>.tres`; schéma po skupinách Vehicle, Body, Engine, Handling, Doors, Lights, Sounds, Damage, Camera, AI; pole **Preset** = 12 předloh compact, sedan, sports, muscle, suv, offroad, pickup, van, truck, bus, police, taxi; `get_schema()` pro UI), `APGEVehicle` (RigidBody3D: profile, ai_mode None / Traffic / Parked, locked, paint_color, debug_info, engine_on / lights_on / siren_on; ovládání `set_controls(throttle, steer, brake, handbrake)`, `get_speed_kmh`; příkazy `enter(character)`, `exit_vehicle`, `drive_to`, `follow_route(points, loop, speed_kmh)`, `follow`, `stop`, `honk`, `damage`, `repair`, `explode`; signály entered, exited, crashed, damaged, destroyed, horn, engine_started/stopped, route_finished; skupina `apge_vehicles`), `APGETrafficSpawner` (Node3D: max aut, vzdálenosti objevení / zmizení / fyziky, mimo pohled, zdroje silnic, jízda vlevo, rychlost, předlohy / profily / scény, debug kreslení pruhů; signál spawned). `APGETerrain.get_stream_roads(center, radius)` vrací silnice ze streamovaných dat (`APGETerrainFeatures::gather_roads`, bez pěšin a železnic). Kategorie v Create New Node: vozidla Gameplay, zvířata nově Nature.
**Chování v GDScriptu:** `apge_native/vehicles/runtime/vehicle_brain.gd` a `traffic_brain.gd` → `gen_vehicles.py` → `module/apge_vehicle_files.gen.h` (engine je zkompiluje a připojí k uzlu bez skriptu, i v exportu) + šablona `script_templates/APGEVehicle/full_vehicle.gd`. **Jízda:** 4 paprsková kola s pérováním (tuhost z vlastní frekvence, tlumení z poměru, klidová poloha = počátek na zemi), boční přilnavost omezená zatížením, pohon fwd / rwd / awd ze 0–100 km/h, brzdy v g, brzdění motorem, odpor vzduchu, přítlak, rejd citlivý na rychlost, asistence stáčení (jako GTA, omezená přilnavostí), drift zadní nápravy jen s ruční brzdou nebo plným plynem v malé rychlosti, auto drží na kolech (arkáda, síly v rovině těžiště, náklon karoserie jen vizuální), ovládání ve vzduchu, samo se postaví. **Hráč:** akce `apge_move_*`, `apge_jump` (ruční brzda), `apge_interact` (E vystoupit), `apge_camera_toggle` (V: daleko / blízko / kapota), spouště gamepadu, H klakson, L světla, G maják; kamera za autem se zpožděním, rozhlížení myší s návratem, FOV podle rychlosti, kolize kamery. **Nastupování:** APGEInteractable „Drive“ u dveří řidiče; postava dojde ke dveřím (zamčené ovládání, `set_look`), animace postavy `enter_vehicle` / `enter_car` / `get_in` (pokud je), dveře se otevřou (uzly `door_*` kolem pantu), postava se schová a vypne (`PROCESS_MODE_DISABLED`, kolize 0), kamera vozidla; vystoupení jen pod `exit_max_kmh`, volné místo u dveří (jinak druhá strana / nad autem), vrácení kamery postavy; po dobu výměny výjimka kolizí auto ↔ postava. **Model:** z předlohy (`model`, PackedScene), z dětí uzlu, jinak jednoduché auto z krabic; díly podle jmen (`wheel_fl/fr/rl/rr`, `door_*`, `headlight*`, `taillight*`; lak = materiály „paint“/„body“). **Světla:** 2 SpotLight3D (stíny jen u auta hráče), brzdová / koncová / couvací, maják (police), automaticky v noci (`APGEAnimal.get_world_hour`). **Zvuky:** soubory z předlohy, jinak syntéza jedním AudioStreamGeneratorem (motor podle otáček a převodů, klakson, siréna, smyk, náraz, dveře), jen do 45 m od kamery. **Poškození** (damage_enabled): náraz z prudké změny rychlosti (teleport se nepočítá, svislé dopady menší váha), zdraví, promáčkliny (MeshDataTool, sítě do 40 000 vrcholů, ne kola), kouř / oheň (CPUParticles3D), slabší motor, výbuch (can_explode nebo `explode()`: impuls, záblesk, poškodí okolí, ohořelý materiál), `repair()`. **AI:** pure pursuit po trase, cílová rychlost z předlohy / trasy × agresivita, zpomalení v zatáčce (poloměr z úhlu), odstup od aut / hráče / zvířat a paprsek na překážky, klakson, couvání při uvíznutí; `external_controls` = řízení vlastním skriptem. **Provoz:** silnice z APGEWorldPath (druh Road) a z `get_stream_roads`, převzorkování po 6 m, dva pruhy (posun do strany o ¼ šířky, `drive_on_left`), křižovatky do 10 m od konce, jinak otočka; auta se objevují mimo pohled ve vzdálenosti min–max a mizí za despawn; dál než `physics_distance` jedou bez fyziky (kinematicky po trase).
**Klay › Car:** šablona auta čelem k −Z (karoserie, okna, nárazníky, 4 kola jako rotační tělesa ve vnořené skupině, 4 dveře s pantem vpředu, světla); export: skupiny `wheel*`, `door*`, `hood*`, `trunk*`, `headlight*`, `taillight*`… jsou samostatné uzly s pivotem (`KlayBuilder.part_groups`), zbytek jedna síť – názvy přežijí GLB.
**Karta Vehicles** (`apge_native/vehicles/ui/vh_screen.gd`, `core/vh_body.gd`, `APGEVehiclesEditorPlugin`, `gen_vehicles.py` → `module/apge_vehicles_tool_files.gen.h`): předlohy a vlastní vozidla (res://vehicles), náhled na otočném podstavci (myš = otáčení, kolečko = zoom), statistiky jako v GTA (rychlost, zrychlení, ovladatelnost, brzdy, odolnost), všechny vlastnosti po sbalitelných skupinách, + New vehicle / Save (Ctrl+S), **Test drive** (testovací dráha `res://.godot/apge/vehicles/test_drive.tscn`: rampy, kužely, zeď, okruh se silnicí a provozem, hráč sedí v autě), Add to scene / Add traffic (Zpět/Znovu, místo před 3D pohledem), Model in Klay. Záznam v knihovně Tools, obálky `tools_hub/covers/vehicles_*.jpg` z `cover_art/source/vehicles.jpg` (`gen_covers.py --overlays` + `compose_covers.py`).
**Ověření:** Linux build APGE (xvfb + lavapipe): `tests/vehicles/vehicles_runtime_test.gd` (35 kontrol: předlohy, mozek, tělo, kola, kolize, usazení na zem, AI jízda a zatáčka, nastoupení a vystoupení s APGECharacter, jízda klávesami W/D/S, náraz + poškození + promáčknutí bez zničení, výbuch, provoz 6 aut na APGEWorldPath, šablona full code), `klay_car_test.gd` (15 kontrol: díly, pivoty, GLB, model ve vozidle, kola na zemi, dveře ven), `vehicles_tool_test.gd` (12 kontrol: karta, uložení, otevření, zkušební dráha s řidičem a provozem); stávající testy Klay OK; Windows build. Neověřeno v GUI na Windows (jízdní pocit, zvuk, karta v editoru, provoz na datech Benešova).

## ADR-331: Knihovna Tools – mřížka všech nástrojů vyplní šířku okna (2026-12-03)

**Požadavek (CoPridatDoEnginu.docx, bod 5):** v knihovně Tools je vpravo moc volného místa, má se tam vejít ještě jeden nástroj.
**Příčina:** karty měly pevnou šířku 193 px × měřítko editoru v HFlowContaineru; při šířce 1911 px a měřítku 1,25 chybělo ~8 px na sedmou kartu.
**Řešení** (`tools_hub/ui/th_screen.gd`): GridContainer, `_layout_grid()` při každé změně šířky dopočítá počet sloupců (karta smí být nejvýš o 12 % užší než běžná, `GRID_MIN_SCALE`) a karty roztáhne na celou šířku (poměr obálky 2 : 3, nejvýš 125 % běžné šířky).
**Ověření:** `tests/tools_hub/tools_hub_test.gd` (+2 kontroly: 1911 px – měřítko 1,25 → 7 sloupců po 242 px, zbývá 3 px; měřítko 1,0 → 9 sloupců), snímek; Windows build. Neověřeno v GUI na Windows.



## ADR-332: Megascans – karta ve stylu ostatních nástrojů s náhledem (2026-12-03)

**Požadavek (CoPridatDoEnginu.docx, bod 2):** UI nástroje Megascans s náhledem ve stylu ostatních nástrojů. Uživatel zvolil: před importem jen náhledový obrázek z Bridge / Fab, 3D náhled až u importovaných assetů; dvě záložky Source / Project. Doplněno (23:18): karta přes celé okno jako ostatní.
**Řešení:** UI přepsané z C++ (World › Megascans) do GDScriptu `apge_native/megascans/ui/ms_screen.gd` (+ `icons/MsLogo.svg`, `MsScreen.svg`), `gen_megascans.py` → `module/apge_megascans_tool_files.gen.h`; C++ `apge_megascans_editor.{h,cpp}` = `APGEMegascansEditorPlugin` (rozbalí do `res://.godot/apge/megascans/<hash>/`, režim přes celé okno `APGEStudioFocus`). Starý plugin z `apge_world_editor` odstraněn; skrytá stránka Megascans ve World už při startu editoru neskenuje knihovnu. Import beze změny (`APGEMegascans`).
- **Source:** Find Bridge Library / Choose Folder… / Add Fab ZIPs…, hledání, filtry typů (3D, Plants, Surfaces, Decals, Atlases), skrytí importovaných, mřížka s náhledy (načítání po částech max. 8 ms za snímek, cache), velký náhledový obrázek, předvolby Scatter / Balanced / Hero / Maximum, pokročilé volby (textury, LOD, kolize, normály, parallax, komprese, foliage vrstva, cílová složka), import jeden asset za snímek s průběhem, Cancel a logem. Nastavení i poslední knihovna se pamatují v metadatech projektu.
- **Project:** importované assety z manifestů `megascans_asset.json` (cílová složka do hloubky 3), náhledy z původního obrázku, jinak render editoru (EditorResourcePreview), 3D náhled (orbit, zoom, otáčení; povrch na kouli / ploše / krychli; SubViewport se kreslí jen když je vidět), vlastnosti (typ, trojúhelníky, textury, LOD, kolize, foliage), Place in scene (instance scény před 3D pohledem, Ctrl+Z), Apply to selected (síť / instance / materiál jako Material Override), Add to terrain foliage (vrstva do `APGETerrain.foliage_layers`), Re-import, Show in FileSystem.
**Ověření:** `tests/megascans/megascans_tool_test.gd` (25 kontrol: sken syntetického Bridge exportu, náhledy, předvolby, import, Project, 3D náhled modelu a materiálu, instance scény), smoke test karty v editoru (Linux build, xvfb), Windows build. Neověřeno v GUI na Windows.

## ADR-333: Occlusion culling a face culling bez nastavování; archivy ve FileSystemu (2026-12-03)

**Okluze:** `rendering/occlusion_culling/use_occlusion_culling` je výchozím stavem **zapnuté** (patch `scene/main/scene_tree.cpp` v `apply_apge_native.py`). Occludery vyrábí APGE samo za běhu (`apge_lod.cpp`), a to i s vypnutým LOD (systém APGELOD se pak spustí jen pro okluzi a culling): `_add_occluder` – jen neprůhledné povrchy (průhlednost, alpha scissor/hash a ShaderMaterial bez meta `apge_occluder` vynechány), ne kostrou animované a pohyblivé objekty (RigidBody, CharacterBody, AnimatableBody, Skeleton3D, meta `apge_dynamic`), práh velikosti `rendering/apge/lod/occluder_min_size_m` 2,5 m (dřív 6 m), nejhrubší LOD / zjednodušení meshoptimizerem na ≤ 3000 trojúhelníků, jeden `ArrayOccluder3D` sdílený pro stejnou síť, uzel `_ApgeOccluder` jako interní dítě; vypnutí pro objekt: meta `apge_no_occluder`.
**Face culling:** `rendering/apge/occlusion/auto_backface_culling` (výchozí zapnuto) – neprůhledný oboustranný materiál (`CULL_DISABLED`, typicky import glTF s doubleSided) na **uzavřené** síti (každá hrana sdílená právě 2 trojúhelníky po svaření vrcholů) dostane při hře kopii s `CULL_BACK` (surface override). Otevřené plochy, listí, látky a průhledné materiály zůstávají oboustranné; vypnutí: meta `apge_keep_double_sided` (na objektu nebo materiálu). Statistiky: `APGELOD.get_stats()` (`created_occluders`, `backface_culled_surfaces`).
**FileSystem:** výchozí `docks/filesystem/other_file_extensions` = `ico,icns,zip,7z,rar,tar,gz,tgz` (patch `editor/settings/editor_settings.cpp`) – ZIPy z Fabu jsou vidět. Pokud má uživatel hodnotu v nastavení editoru změněnou dřív, platí jeho hodnota.
**Ověření:** `tests/tools/occlusion_test.gd` (build APGE, headless): okluze výchozí true, zeď 10×4 m dostane occluder + culling zezadu, otevřená plocha zůstane oboustranná, sklo a těleso RigidBody bez occluderu. Nasazeno jako 2026.12.23. Neověřeno v GUI / na GPU uživatele (úspora FPS, zobrazení ZIPů ve FileSystemu).

## ADR-334: Megascans – import OBJ, textury z .mtl, povrch s pomocnou plochou, jméno assetu, smazání ZIPu (2026-12-03)

**Problém (log uživatele):** ZIP z Fabu s `.obj` → „format .obj is not supported“ a „No albedo map found“; ZIP povrchu → „3D asset – 0 tris“.
**Řešení (`apge_megascans.cpp`):** vlastní načítání OBJ (`_load_obj`: v/vt/vn/f, mnohoúhelníky na trojúhelníky, plocha na `usemtl`, převrácení V, normály/tangenty, centimetry ×0,01); mapy z `.mtl` (`_mtl_maps`: map_Kd, map_Bump/norm, map_d, map_Pr; cesta relativně nebo podle jména v balíčku), když je název nenajde; jinak **albedo odhadem** (největší obrázek bez jiného kanálu, varování „Albedo guessed“). Sítě se načtou před určením typu: téměř plochá síť (výška < 2 % délky) s ≤ 2000 trojúhelníky nebo nepoužitelná síť = **povrch** (varování „Only a helper plane…“). `import_asset(source, name = "")` – vlastní jméno (složka, scéna, soubory).
**Karta Megascans (`megascans/ui/ms_screen.gd`):** pole **Name** (při výběru jednoho assetu; prázdné = jméno ze zdroje) a volba **Delete the ZIP after a successful import** (výchozí zapnuto; ZIP jde do Koše přes `OS.move_to_trash`, ne natrvalo).
**Ověření:** syntetické ZIPy (OBJ s texturami jen v .mtl, povrch s plochou OBJ, vlastní jméno) v Linux buildu APGE; `tests/megascans/megascans_tool_test.gd` OK. Skutečné ZIPy uživatele (`testovaci-projekt\Megascans`) neověřeny – přístup ke složce zamítnut. Rostlina z OBJ s více materiály (kůra + listí) dostane zatím jeden materiál. Nasazeno jako 2026.12.24 (N=40). Neověřeno v GUI.

## ADR-335: Megascans – rostliny s víc materiály (kůra, listí) (2026-12-04)

**Problém:** model z Fabu (OBJ s `usemtl`, nebo glTF/FBX) s kůrou a listím dostal jeden společný materiál.
**Řešení (`apge_megascans.cpp`):** plochy si nesou název materiálu zdroje (OBJ `usemtl`, u glTF/FBX jméno materiálu). Pro model s ≥ 2 pojmenovanými plochami se pro každou plochu hledají textury: nejdřív `.mtl` (`newmtl` → map_Kd / map_Bump / map_d), pak podle slov z názvu plochy v názvech souborů (leaves → leaf; slova společná všem plochám nebo s číslicemi, např. „eu43“, se ignorují). Každá plocha s vlastním albedem dostane vlastní materiál (`<asset>_<plocha>_material.tres`, kopie hlavního ORM): s maskou / alfou nebo s názvem leaf/foliage/needle/grass/flower → alpha scissor, obě strany, prosvítání; jinak (kůra, kmen) neprůhledný a jen zepředu. Varování v logu: „N separate materials (e.g. bark / leaves)“.
**Ověření:** syntetický ZIP OBJ (kůra + listí s maskou v .mtl) v Linux buildu: kůra CULL_BACK bez průhlednosti, listí alpha scissor + oboustranné; `tests/megascans/megascans_tool_test.gd` OK. Skutečné ZIPy uživatele neověřeny (přístup ke složce zamítnut). Nasazeno jako 2026.12.25 (N=41). Neověřeno v GUI.

## ADR-336: Materials – nástroj na materiály, textury a vrstvy terénu (fáze 1) (2026-12-04)

**Rozhodnutí uživatele:** viz `docs/NAVRH_Materials.md` (sekce Rozhodnutí): kreslení i nahrazení vrstev terénu, vlastní kategorie použitelné v Brikk a Klay, anti-repeat + makro + detail (bez triplanaru), pomocníci textur, narovnání ze screenshotu (auto + ruční rohy), povrchy z Megascans v knihovně.
**C++ `APGETextureTools` (`module/apge_texture_tools.{h,cpp}`):** make_seamless (střed původní, k okrajům prolnutá kopie posunutá o půl), normal_from_height / normal_from_albedo (Sobel, OpenGL), height_from_albedo, roughness_from_albedo, ao_from_height (dutiny), adjust (jas, kontrast, sytost, odstín), find_quad (pozadí z okrajů → největší odlišná oblast → krajní body úhlopříček), rectified_size, warp_perspective (homografie čtverec → čtyřúhelník, bilineárně), pack_rgb, seam_error, combine_alpha, flip_green.
**Karta Materials (`apge_native/materials/`, `APGEMaterialsEditorPlugin`, `gen_materials.py`):** knihovna `res://materials/<kategorie>/` (vlastní kategorie: + / pravé tlačítko smaže prázdnou), povrchy a decaly z Megascans (otevřou se jako kopie), hledání, náhledy; Import textures… (kanály podle názvu), **From photo…** (`mt_rectify.gd`: Auto rohy, tažení rohů, velikost, bezešvé, náhled; výsledek `res://materials/_photos/*.png` jako albedo + generované mapy); 3D náhled (koule, krychle, plocha, dlaždice 3×3, zeď; světlo den / západ / zataženo; orbit); sekce Textures (8 kanálů, generovat normálu / drsnost / AO, OpenGL/DirectX), Adjust (bezešvé + prolnutí, jas, kontrast, sytost, odstín), Surface, UV (měřítko, posun, otočení, World UV), Variation (anti-repeat, makro variace, detail textura + vzdálenost), Terrain (velikost dlaždice), Optimization (max velikost, komprese BC, odhad VRAM); Save (Ctrl+S), Apply to selected (undo), Zpět/Znovu. Záložka **Terrain layers**: 4 vrstvy APGETerrain (Grass, Dirt, Rock, Sand) – Use material (albedo + normála + HRA + velikost, undo), Paint (vybere terén a 3D), Reset.
**Výstup (`core/mt_material.gd`):** StandardMaterial3D / ORMMaterial3D, nebo ShaderMaterial (`res://materials/apge_material.gdshader`, `core/mt_shader.gd`) jen při anti-repeat / makro / detail / World UV; textury `<jméno>_textures/` albedo / normal / orm / hra (.res, BC komprese) + PNG albeda; nastavení v meta `apge_material`.
**Brikk / Klay:** Brikk › Textures › **From Materials…** (nabídka po kategoriích, přidá do palety přes `BkMaterials.import_texture`); Klay najde PNG albeda v panelu textur (prohledává res://).
**Fáze 2 (zbývá):** víc než 4 vrstvy terénu (Texture2DArray, splatmapa, štětec v Landscape), anti-repeat i ve shaderu terénu.
**Ověření:** Linux build APGE: `tests/materials/texture_tools_test.gd` (fasáda: rohy ±2 px, narovnání, šev 4,47 → 1,02), `materials_core_test.gd` (uložení ~0,2 s, ORM, shaderová varianta, nastavení zpět, vrstva terénu), `materials_tool_test.gd` (karta, knihovna, narovnání, snímek); Brikk testy OK. Nasazeno 2026.12.26 (N=42). Neověřeno v GUI na Windows.

## ADR-337: Megascans – textury ve vnořeném ZIPu, další formáty, výpis balíčku v logu (2026-12-04)

**Problém (snímek uživatele):** EU43 kaštan z Fabu (OBJ) – síť načtena (985 k trojúhelníků), ale „Textures 0“ a import „failed“ – v balíčku se nenašel žádný obrázek.
**Řešení (`apge_megascans.cpp`):** po rozbalení se rozbalí i vnořené ZIPy (např. `Textures.zip`, dvě úrovně, značka `.apge_done`; běží i pro balíčky rozbalené starší verzí z mezipaměti); obrázky i `.dds`, `.ktx`, `.hdr`; když se albedo nenajde, log vypíše přípony souborů v balíčku a prvních 12 souborů (kromě sítí). Skutečný ZIP uživatele neověřen (přístup ke složce zamítnut). Nasazeno 2026.12.27 (N=43).

## ADR-338: APGE Parallax – Curved Silhouette POM všude (StandardMaterial3D, Materials, Megascans, terén) (2026-12-04)

**Zadání (CoPridatDoEnginu.docx, rozhodnutí uživatele 3. 12.):** POM „všude“ – sekce ve StandardMaterial3D a volba v Materials, Megascans a terénu.
**Studium:** klasický POM (Tatarchuk 2006, deep parallax v Godotu) neumí obrys – paprsek v Godotu není dělený `view_dir.z`, takže u okraje nikdy „neprojde“ povrchem. Curved / Silhouette POM (Policarpo–Oliveira 2005/2006 „Relief mapping of non-height-field surfaces“, kvadratický pokles povrchu podle lokálního zakřivení) a ořez na hranici UV pro jednu dlaždici. Stíny reliéfu = druhý pochod paprsku k světlu (soft self-shadowing, Tatarchuk). Zakřivení odhadujeme v pixel shaderu z derivací normály a pozice (`dFdx(NORMAL)/dFdx(VERTEX)`), takže nepotřebuje předpočítaná data v síti.
**Engine (patche `scene/resources/material.{h,cpp}` v `apply_apge_native.py`):** nové vlajky BaseMaterial3D v sekci Height: `heightmap_silhouette` (ořez obrysu na hranici UV – kámen, cihla s jednou dlaždicí), `heightmap_curved` + `heightmap_curvature` (reliéf sleduje zakřivení → zubatý obrys koule / kmene; skutečný paprsek dělený z), `heightmap_self_shadow` + `heightmap_shadow_strength` (12 kroků k slunci, `textureGrad`), `heightmap_depth_offset` (zápis DEPTH podle reliéfu – správné protínání s jinými objekty). Paprsek, který reliéfem projde, se při silhouette / curved zahodí (`discard`).
**Slunce:** nový globální parametr `apge_sun_dir` (`apge_globals.cpp`); `DirectionalLight3D` se v konstruktoru přidá do nepersistentní skupiny `_apge_sun` (patch `light_3d.cpp`), idle callback každých 0,25 s zapíše směr prvního viditelného slunce (bez SKY_ONLY). Globály APGE se nově registrují už při startu (`install_sun_tracker` → `ensure()`), jinak materiály zkompilované před prvním snímkem hlásily „global parameter removed“.
**Materials (`apge_native/materials`):** sekce „Relief (parallax)“ – Depth, Self shadows, Cut silhouette, Follow curvature; výška z height mapy nebo odhad z albeda (`gen_height`); obyčejný materiál použije nové vlajky StandardMaterial3D, shaderová varianta (anti-repeat / makro / detail) má vlastní POM se stejnými volbami (při World UV vypnuto). Ukládá `height.res`.
**Megascans:** povrchy s displacement mapou mají navíc stíny reliéfu.
**Terén (`apge_terrain.cpp`):** `relief_depth` (výchozí 0,04 m, 0 = vypnuto) – posun souřadnic vrstev tráva / hlína / písek podle výšky z HRA map (13 kroků) + stín reliéfu od slunce, jen do 30 m a jen s mapami vrstev (Materials › Terrain layers); skála (triplanární) bez POM.
**Ověření:** Linux build APGE, `tests/tools/pom_test.gd` (4 kombinace vlajek na kouli / krychli, výchozí hodnoty, uložení / načtení, `apge_sun_dir` = směr slunce přes sondu ve shaderu) PASS v Compatibility (OpenGL) i Forward+ (Vulkan lavapipe), test nástrojů (Materials obě varianty + terén) bez chyb shaderů, snímek: zvlněný obrys koulí. Výkon na skutečné GPU neměřen; neověřeno v GUI na Windows.

## ADR-339: Rychlejší načítání – paralelní načítání závislostí scény (2026-12-04)

**Zadání (CoPridatDoEnginu.docx):** optimalizovat načítání (nástroje, modely, textury, zvuky), hlavně u velkých projektů.
**Rozbor:** nástroje APGE se už načítají líně (GDScript karty se rozbalí a zkompilují až při prvním otevření) a výchozí importy Godotu jsou rozumné (3D textury → VRAM komprese, WAV → QOA, komprese vrcholů). Největší rezerva: `load()` scény načítá všechny závislosti (textury, sítě, materiály, zvuky) **jedna po druhé v jednom vlákně**; Godot umí paralelní načítání (`load_threaded_request(..., use_sub_threads=true)`), ale jen když ho hra sama použije. UI Theme už má asynchronní přechod s načítací obrazovkou (`UiKit.goto_scene`).
**Řešení (patche v `apply_apge_native.py`):** `ResourceLoader::load_parallel(path, type)` – z hlavního vlákna spustí vláknové načítání s pod-vlákny a počká (`load_threaded_get` při čekání zpracovává frontu zpráv hlavního vlákna), jinak klasický `load()`. Používá ho **start hry (hlavní scéna)** a **`SceneTree.change_scene_to_file`** – existující projekty zrychlí bez změny kódu. Vypínač `application/run/apge_parallel_loading` (výchozí zapnuto, `register_types.cpp`). Editor (otevírání scén) zůstává sekvenční – jeho hlášení chybějících závislostí smí běžet jen v hlavním vlákně.
**Měření (Linux build, 2 jádra, scéna 160 sítí + 160 materiálů s texturami 512² WebP lossless + 20 zvuků, 341 MB):** `change_scene_to_file` sekvenčně 207–218 ms → paralelně 140–145 ms (~1,5×); na víc jádrech čekáme víc. Test `tests/tools/parallel_test.gd` (scéna celá, závislosti načtené, zapnuto / vypnuto) PASS, start hry se scénou z příkazové řádky bez chyb. Neověřeno v GUI na Windows.

## ADR-340: Bake Lighting – jedno tlačítko (2026-12-04)

**Zadání (CoPridatDoEnginu.docx, rozhodnutí uživatele 3. 12.):** zapečení světla do prostředí jedním tlačítkem (LightmapGI se nastaví a spočítá sám), dynamická světla (baterka, světla aut) musí dál fungovat.
**Řešení (`module/apge_bake_lighting.{h,cpp}`):** v liště 3D editoru tlačítko **Bake Lighting**. Vyžaduje uloženou scénu a renderer Forward+ / Mobile (jinak srozumitelné hlášení). `APGEBakeLighting::prepare` projde scénu: statické MeshInstance3D (vlastník ve scéně, ne pod RigidBody / CharacterBody / AnimatableBody, bez skinu, GI ne Disabled) dostanou GI Static a UV2 – primitivy `add_uv2`, vlastní sítě scény `lightmap_unwrap`, sítě z importu / jiných souborů kopie s UV2 do `<scéna>_lightmap/*.res` (originál beze změny, jedna kopie na síť). Pohyblivé dostanou GI Dynamic (osvětlí je sondy), vygenerované uzly (terén, tráva) se přeskočí. Najde nebo vytvoří `BakedLighting` (LightmapGI: kvalita Medium, denoiser, sondy subdiv 8, prostředí ze scény) a spustí `LightmapGI::bake` do `<scéna>.lmbake` s průběhem v editoru; na konci toast s počtem objektů a časem. Světla zůstávají v režimu Dynamic → zapečený odražený svit + přímé světlo a stíny v reálném čase.
**Ověření:** Linux build, `tests/tools/bake_test.gd` (rovina + vlastní síť → UV2 a Static, těleso RigidBody → Dynamic, vygenerovaný uzel přeskočen) PASS; editor s tlačítkem startuje (Vulkan lavapipe). Samotný bake v testu neproběhl (lightmapper Godotu běží jen v editoru) – neověřeno v GUI.

## ADR-341: Materials – podpovrchový rozptyl (SSS), průsvitnost a refrakce (2026-12-04)

**Zadání (grafické efekty z CoPridatDoEnginu.docx):** Subsurface scattering a Refraction, spolupráce s materiály.
**Rozbor:** renderer Forward+ už SSS (screen-space, režim kůže, transmitance) i refrakci (screen texture) má ve StandardMaterial3D; chybělo jednoduché ovládání. Měkké stíny také už existují (PCSS podle velikosti slunce, soft filtr v předvolbách kvality).
**Řešení (`apge_native/materials`):** sekce „Light & glass“: Subsurface scattering (síla, režim Skin), Translucency (průchod světla – transmitance s barvou z tónu materiálu), Refraction (lom – materiál se sám přepne na průhledný). Shaderová varianta Materials (anti-repeat / makro / detail) zapisuje `SSS_STRENGTH`; refrakce a průsvitnost jen u obyčejného materiálu. Compatibility tyto efekty ignoruje (shader se zkompiluje).
**Ověření:** Linux build, `tests/materials/sss_test.gd` (obě varianty materiálu, vlajky, kompilace) PASS ve Forward+ (Vulkan lavapipe) i Compatibility. Neověřeno v GUI na Windows.

## ADR-342: Materials – interior mapping (místnosti za okny) (2026-12-04)

**Zadání (grafické efekty z CoPridatDoEnginu.docx):** Interior Mapping.
**Studium:** technika van Dongen (2008) – za plochou fasády se v pixel shaderu spočítá průsečík paprsku pohledu s krabicí místnosti (zadní stěna, boky, podlaha, strop) v tečném prostoru; žádná geometrie interiéru. Kaustiky (voda) a Beerův zákon (mraky, mlha, voda) už engine má, refrakce a SSS viz ADR-341.
**Řešení (`apge_native/materials/core/mt_shader.gd`):** volba „Interior mapping“ v sekci „Interior (rooms behind windows)“: počet místností na dlaždici (Vector2), hloubka místnosti, podíl rozsvícených oken v noci. Každá místnost má náhodný tón; v noci (podle `apge_sun_dir` a `sun_visibility`) svítí část oken teplým světlem (EMISSION). Okna = průhledné části mapy Opacity (alfa albeda < 0,5), bez ní je oknem celá plocha (skleněná stěna). Okna jsou lesklá (drsnost 0,05). Materiál se přepne na shaderovou variantu. Zároveň: SSS z ADR-341 jen u obyčejného materiálu – `SSS_STRENGTH` ve sdíleném shaderu dával v Compatibility varování.
**Ověření:** Linux build, `tests/materials/interior_test.gd` (den / noc) PASS v Compatibility i Forward+ (Vulkan lavapipe); snímek: 4 × 3 místnosti s perspektivou, strop nahoře, podlaha dole, v noci část oken rozsvícená. Neověřeno v GUI na Windows.

## ADR-343: Environment probe automaticky s Bake Lighting (2026-12-04)

**Zadání (grafické efekty z CoPridatDoEnginu.docx):** Environment Probes pro nasvětlení.
**Řešení (`module/apge_bake_lighting.cpp` `ensure_probe`):** Bake Lighting kromě LightmapGI přidá (pokud ve scéně žádná není) `ReflectionProbe` „EnvironmentProbe“ přes obal statických objektů (+1 m, max 4 km), box projection, aktualizace Once, snímání z výšky ~1,7 m nad dnem obalu – lesklé a kovové povrchy dostanou odrazy okolí; ruční sondy uživatele se respektují. Pro scripty `APGEBakeLighting.ensure_probe(root)`.
**Ověření:** Linux build, `tests/tools/bake_test.gd` (sonda 12 × 3,5 × 12 m, vlastník scéna, druhé volání vrátí tutéž) PASS. Neověřeno v GUI.

## ADR-344: Decaly – razítko v Klay, zapečení do zdí v Brikku, knihovna Decals (2026-12-04)

**Zadání (CoPridatDoEnginu.docx):** „Decals jako node a pro Brikk a Klay (v nich se pak Bakne do Textury)“. Rozhodnutí uživatele 4. 12. 09:30: Brikk – zapéct do textury zdí; Klay – razítko z pohledu; uzel – knihovna decalů.
**Klay (`klay/core/klay_document.gd` `stamp_decal`, `ui/klay_screen.gd`, `ui/klay_viewport.gd`):** nástroj **Decal (T)** v režimu Paint: obrázek z panelu Textures, průsvitný náhled u kurzoru, `[` `]` velikost, Q/E otočení po 15°, klik vpálí obrázek do pixelů atlasu. Projekce z pohledu kamery: každý texel plochy obrácené k divákovi (kostky i sítě, vějíř trojúhelníků v UV) se převede do světa a do roviny decalu, hloubka ±½ velikosti; s průhledností, přes hrany ploch; Ctrl+Z vrací.
**Brikk (`brikk/core/bk_decals.gd` `bake`/`unbake`, `bk_builder.gd`, `ui/bk_screen.gd`):** v nástroji Decals tlačítka **Bake into walls** / **Unbake**. Obrázky a nápisy na zdech se vpálí do překryvu strany zdi (`w["decal_bake_a|b"]`: PNG, počátek a rozměr v metrech zdi, 64 px/m, max 2048); nápis se vykreslí Labelem v SubViewportu (font, barva, obrys). Zeď se na hranicích překryvu rozdělí a buňky uvnitř dostanou kopii materiálu s detail vrstvou přes UV2 (bez opakování mimo obdélník). Cedule, dekály na střechách / podlahách a zdi se štětcem (blend) zůstávají uzly. Zapečené dekály se nestaví jako uzly; po úpravě (posun, text, zeď) se samy zapečou znovu.
**Uzel Decal (`module/apge_decal_library.{h,cpp}`, patch `node_3d_editor_plugin.{h,cpp}`):** dok **Decals** (vlevo dole): mřížka náhledů `res://decals/*.tscn`, **Add image…** (obrázky z projektu) a **From material…** (albedo, normála, ORM z Materials / Megascans / StandardMaterial3D) uloží scénu s uzlem Decal (šířka 1 m, výška podle poměru stran, hloubka 0,4 m, prolínání nahoře / dole, mizení na dálku). Přetažením do 3D pohledu se Decal položí na zásah povrchu (fyzikální paprsek editoru) a osa Y se natočí podle normály, obrázek vodorovně s kamerou. Godot kreslí Decal jen ve Forward+ / Mobile.
**Ověření:** Linux build; `tests/klay/klay_decal_test.gd` (přes hranu kostky, odvrácené plochy beze změny, průhlednost, nástroj v UI), `tests/brikk/brikk_decal_bake_test.gd` (obrázek + nápis zapečeny, cedule uzlem, 1 povrch s detail vrstvou a UV2 0–1, Unbake, uložení, tlačítko s vykreslením nápisu), `tests/tools/decal_library_test.gd` – PASS; regresní testy Klay paint a Brikk core / v2–v5 / UI OK; snímek zdi: obrázek správně orientovaný, nápis čitelný; editor s dokem a tlačítkem startuje bez chyb. Přetažení decalu do 3D pohledu neověřeno v GUI.

## ADR-345: DDGI – sondy ozáření aktualizované RT paprsky (irradiance cache, víc odrazů, GI do ~200 m) (2026-12-04)

**Zadání (CoPridatDoEnginu.docx):** vylepšit GI, RTGI + DDGI, irradiance caching. Rozhodnutí uživatele 4. 12.: jen s RT (bez RT GPU zůstane APGE GI), kaskády do ~200 m, test na jeho PC po vydání.
**Studium:** DDGI (Majercik a kol. 2019, „Dynamic Diffuse Global Illumination with Ray-Traced Irradiance Fields“; RTXGI): mřížka sond, každý snímek paprsky ze sond, oktaedrické mapy ozáření a vzdáleností (střední hodnota a kvadrát → Chebyshevova viditelnost proti prosvítání zdmi), hystereze 0,97, posun sond s kamerou kruhovým adresováním, nekonečné odrazy čtením sond v bodech zásahu. Sondy = světový irradiance cache (bod „Irradiance caching“).
**Řešení (`module/apge_ddgi_shaders.h`, `apge_rt.{h,cpp}`):** 3 kaskády 16 × 8 × 16 sond, rozteč dosah / 16 / 3^(2−c) (200 m → 1,4 / 4,2 / 12,5 m); atlasy ozáření 8 × 8 a vzdáleností 16 × 16 na sondu (okraje dlaždic zrcadlené pro bilineární čtení). Každý snímek se aktualizuje polovina sond (raygen DDGI + stejné closest-hit / miss jako APGE RT, TLAS sdílený), výchozí 96 paprsků (náhodně natočená Fibonacciho sada). Zásah: je-li místo vidět na obrazovce, jeho barva; jinak slunce se stínovým paprskem, lampy a ozáření ze sond (albedo 0,5). Ukládá se E/π, obraz: albedo (odhad z osvětlené barvy jako kompozice RT) × (DDGI − ambient oblohy) – nahrazuje Godotí ambient (v uzavřeném prostoru tma, odražené světlo barevné). Zapnuté DDGI vypne jednoodrazové RT GI a „tmu v uzavřených prostorech“ (jinak dvojí započtení) a rozšíří okruh scény RT na dosah DDGI. Nové vlastnosti Environment › APGE RT: DDGI, síla, dosah (m), paprsků na sondu (`apge_environment_fields.gen.h` upraven skriptem – původní generátor se nezachoval; zdroj `systems/scenes/scene_node_types.gd` doplněn).
**Ověření:** shadery přeloženy glslangValidatorem (Vulkan 1.2); Linux build na lavapipe (Mesa 25.2, softwarový RT pipeline): `APGE DDGI: ready=1`, 240 snímků bez chyb, snímek místnosti se štěrbinou ve stropě – hladké stínování podle viditelnosti oblohy, načervenalé světlo od červené stěny na podlaze (`tests/tools/ddgi_test.gd` – on / rt / off). Drobný vzorovaný pruh u hrany stropu (pravděpodobně prosvítání sond u švu) – doladit podle testu na RTX. Výkon na skutečné GPU neměřen; neověřeno v GUI na Windows.

## ADR-346: Generátor světa – biomy (pravidla + ruční malba), karta World › Generate world (fáze A) (2026-12-04)

**Zadání (CoPridatDoEnginu.docx):** nástroj pro generování světa ve Worlds: vizualizovaný terén, tvorba / odebírání biomů, rostliny / stromy / props, barva vody, počasí a mraky podle biomu, použití na APGETerrain, létající ostrovy a jeskyně. Rozhodnutí uživatele 4. 12.: biomy = pravidla + ruční malba; ostrovy a jeskyně z 3D Perlinova šumu; hustota mraků a počasí podle biomu pod nimi; rozšířit kartu World. Rozděleno na fáze: A biomy a UI (tato), B mraky a počasí podle biomu, C létající ostrovy a jeskyně.
**Jádro (`module/apge_world_generator.{h,cpp}`):** vlastnost `biomes` (pole slovníků: jméno, barva mapy, rozsahy výšky / vlhkosti / teploty / sklonu, priorita, váhy 4 vrstev terénu, tón, tráva, porost `[{mesh, density}]`, barva vody, hustota mraků, déšť), `biome_paint` (Image L8 přes svět: 0 = pravidla, k = biom k − 1), podnebí `base_temperature_c`, `climate_gradient_c`, `humidity`. Teplota: −6,5 °C/km, sever–jih, velké skvrny šumu; vlhkost: podnebí (fbm 7 km ×1,3 + humidity) + blízkost vody z generování. Výběr biomu: měkké okraje rozsahů + šum (přirozené přechody), uvnitř bonus za blízkost středu rozsahu (u překryvu vyhraje typičtější), priorita; malba má přednost (okraj rozvlněný šumem). Landuse třída = 16 + index biomu (voda zůstává 5); `world.json` nese biomy. Výška bez eroze ve společné `_base_height` → `make_preview(size)` (384² ~0,2 s: obrázek se stínováním, výšky, id biomů). 11 předloh (`get_biome_presets`, `make_biome`). `apply_biomes(terrain)` (i automaticky po generování): `biome_layers` / `biome_tints` na terén a vrstvy porostu APGEFoliageLayer (třída 16 + i, meta `apge_biome`, ostatní vrstvy zůstanou).
**Terén (`apge_terrain.{h,cpp}`):** shader čte třídy 0–63; 16+ = `biome_w[48]` / `biome_tint[48]` z nových vlastností `biome_layers` (váhy tráva / hlína / skála / písek) a `biome_tints`.
**UI (`apge_native/worldgen/ui/` → `gen_worldgen.py` → `module/apge_worldgen_files.gen.h`; `apge_world_editor.cpp` sekce „Generate world“, metadata položek = stránka):** mapa 2D (náhled, kurzor ukazuje souřadnice, výšku a biom), 3D náhled (otáčení, zoom), malba biomu / mazání / Clear (kolečko = štětec), generátor ve scéně (New = 6 výchozích biomů a cesta k terénu), svět (seed, velikost, výška, hory, kopce, eroze, řeky), podnebí, seznam biomů (předlohy, přidat, odebrat, pořadí – malba se přečísluje), editor biomu (pravidla, vrstvy, tón, tráva, barva vody, mraky, déšť, rostliny a props s hustotou), Generate world (na pozadí s průběhem) a Apply biomes to terrain.
**Ověření:** Linux build; `tests/world/biomes_test.gd` (předlohy, náhled 256² za 32 ms, 4 biomy, chladné podnebí = sníh / alpínské 97 %, malba přebije pravidla), `wg_gen_test.gd` (generování 4 km s biomy: landuse třídy 16 a 17 + voda 5, world.json s biomy), `wg_ui_test.gd` (panel mimo editor: New, náhled, malba, Add, Apply – vrstvy a porost na terénu, 3D) – PASS; snímky 2D / 3D. Sekce v editoru a hustota porostu na skutečném světě neověřeny v GUI. Barva vody, mraky a déšť se zatím jen ukládají (fáze B).

## ADR-347: Generátor světa fáze B – mraky, déšť a barva vody podle biomu; opravy tříd a počátku světa (2026-12-04)

**Zadání (rozhodnutí uživatele 4. 12.):** hustota mraků a počasí se tvoří podle toho, nad jakým biomem jsou; barva vody podle biomu.
**Řešení:** APGETerrain má z `apply_biomes` nová pole `biome_climate` (hustota mraků, déšť) a `biome_water` (barva vody). `APGETerrain::sample_biome_climate(xz)` (skripty: `APGETerrain.get_biome_climate_at`) najde streamovaný terén s biomy, landuse třídu v bodě a vrátí podnebí biomu. `APGEWeatherModel::sample_local` (počítá mapu počasí 32 × 32 na 48 km pro mraky a stíny i déšť a mlhu u kamery) průměruje 5 vzorků v okruhu 600 m a posune pokrytí oblohy (`+ (mraky − 0,45) × 0,9`), déšť (`× déšť / 0,3` + přeháňky ve vlhkých biomech) a vlhkost – nad pouští jasno a sucho, nad pralesem zataženo a přeháňky, plynule na hranicích. Vodní plochy streamovaného terénu (`_update_water`) dostanou barvu biomu na břehu (mělčina = barva, hlubina 30 %).
**Opravy (bez nich by biomy nefungovaly):** `APGETerrainTiles::landuse_class_at` ořezávala třídy na 14 → porost, tráva a podnebí biomů nedostaly třídu 16+ (nyní 0–63); `sample_surface` bere váhy vrstev biomu (kroky, povrch). Generátor: počátek simulace = počátek regionů (`_world_origin` = −⌊n/2⌋ × 4096); dřív −size/2, takže u lichého počtu regionů (svět 4 / 12 km) byly výšky, malba a landuse posunuté o půl regionu proti souborům regionu. Náhled a malba používají stejný počátek (`get_world_origin`).
**Ověření:** Linux build; `tests/world/biome_climate_test.gd` (svět 4 km: levá polovina poušť, pravá prales namalované → podnebí v bodě 0,08 / 0,02 a 0,85 / 0,8, terén má podnebí i barvy vody), `biomes_test.gd`, `wg_gen_test.gd`, `wg_ui_test.gd` PASS. Vzhled mraků nad biomy a barva jezer neověřeny v GUI.

## ADR-348: Generátor světa fáze C – létající ostrovy a jeskyně z 3D Perlinova šumu (2026-12-04)

**Zadání (rozhodnutí uživatele 4. 12.):** „použij 3D Perlin noise a to samé pro jeskyně“.
**Řešení:** nový 3D Perlinův šum (`APGEVoxel::perlin3` / `fbm3`, vylepšený Perlin s hashovanými gradienty) a voxely → síť metodou **surface nets** (`APGEVoxel::surface_nets`: vrchol v každé buňce se změnou znaménka = průměr průsečíků hran, čtyřúhelník na každé hraně; bloky 32³ s přesahem jedné buňky a vlastnictvím hran → sousední bloky navazují bez švů). Generátor (`APGEWorldGenerator`, karta World › Generate › „Floating islands & caves“: `floating_islands`, `island_altitude_m`, `caves`, `cave_depth_m`) zapíše do regionu `voxel/index.json` + `*.vxm` (pozice, normály int8, tráva, indexy).
- **Létající ostrovy** (voxel 4 m, blok 128 m): 2D maska souostroví (vlnová délka 850 m) určí ostrov, výška kolem `island_altitude_m` ± 180 m, vždy ≥ 130 m + hloubka kuželu nad nejvyšším terénem v okolí; tvar = plochý vršek (louka) + skalní kužel dolů do 170 m, 3D Perlin dělá převisy a žebra; u okraje světa ostrovy mizí.
- **Jeskyně** (voxel 2 m, blok 64 m): „spaghetti“ chodby = průnik nulových ploch dvou 3D Perlinových šumů, y vůči povrchu → chodby sledují terén 4–10 m až `cave_depth_m` (× 1,5) pod povrchem; jen v zónách jeskyní (maska 1,6 km). **Vstupy:** mřížka 200 m, v každé buňce s pravděpodobností 0,35 + 0,5 × caves šikmá chodba 30° (schůdná) od povrchu dolů, dokud nenarazí na chodbu – vstup je vždy propojený. Povrch terénu v síti jeskyně se zahodí (kreslí ho heightmapa), kromě okolí vstupů.
- **Díry v terénu:** landuse třída 15 = vstup (4 m pixely). Streamovaný terén vynechá trojúhelníky nad dírou (uzly do 4 m/vzorek) a v kolizi dá NaN (díra v `HeightMapShape3D`) – **jen s Jolt Physics** (Godot Physics s NaN zahlcuje varováními → tam zem nad vstupem zůstane pevná, jednou se vypíše varování).
- **Streamování** (`APGETerrainVoxels`, součást `APGETerrain`): ostrovy do 9 km, jeskyně do 600 m, nejbližší bloky napřed (4 za snímek), kolize (`ConcavePolygonShape3D`) do 160 m od kamery. Materiál: triplanární skála + tráva na vodorovných plochách, textury a barvy převzaté z materiálu terénu.
**Ověření:** Linux build; `tests/world/voxel_world_test.gd` (svět 4 km: 317 bloků ostrovů, 2046 bloků jeskyní; všechny vrcholy ostrovů ≥ 20 m nad terénem; vstupy 0,012 % plochy; generátor i terén hlásí díru; Jolt: paprsek ve vstupu propadne na dno chodby 3,6 m pod povrchem, mimo vstup zasáhne povrch; Godot Physics: nad vstupem pevná zem) PASS i s `biome_climate_test`, `biomes_test`, `wg_gen_test`, `wg_ui_test`. Snímky (lavapipe): ostrovy visí, skalní spodek s převisy. Okraj díry má schody po 4 m (rozlišení landuse mapy); vzhled vstupů, chůze jeskyní a výkon na velkém světě neověřeny v GUI. Generování 4 km světa v cloudu (2 vlákna) ~28 s.

## ADR-349: Klay – export uloží i model, Merge ploch, rovné UV, textura v metrech (2026-12-04)

**Zadání (uživatel 4. 12., screenshoty):** po exportu zůstal v Klay jen původní blok (export neuložil .klay); Merge dvou ploch je slil do bodu; na štítu se cihly zkroutily; chce nastavit, jak se textury opakují a navazují (rozhodnutí: „Metry + plynule“).
**Řešení:**
- **Export uloží i .klay** – na jeho místo, a když model ještě uložený není, vedle GLB se stejným jménem (+ náhled). Neuložené úpravy z dřívějška: File › Open autosave.
- **Merge v režimu Face** (`KlayDocument.mesh_merge_faces`): sousední plochy v jedné rovině → jedna plocha. Obrys z hran, které patří jen jedné z vybraných ploch (orientace zachována), vrcholy uprostřed rovné hrany se zahodí, pokud je nepoužívá jiná plocha (jinak zůstanou → bez škvír). Odmítne plochy v různých rovinách, nesouvislé a nekonvexní výsledek (export kreslí plochu vějířem). Kresba se přenese posunem, kde byla rovně v rovině, jinak průměrná barva. Režim Vertex dál slévá vrcholy.
- **Rovné UV ploch** (`face_axes`): u = vodorovně, w = nahoru po ploše (vodorovné plochy u = +X) – dřív podle první hrany, takže šikmá hrana štítu natočila obrázek. Po slití vrcholů se změněné plochy přepočtou (`mesh_reproject_uv`, místo v atlasu zůstane, když se vejde) a Apply přepočte UV vždy → stávající zkroucené plochy opraví nové nanesení textury.
- **Tile m** (panel Textures: Fit / Tile 1:1 / **Tile m** + šířka kopie v metrech): obrázek se opakuje ve světových metrech (výška podle poměru stran), sousední plochy navazují přes společné hrany (posuny průchodem do šířky), plochy v jedné rovině vždy. Rychle: dlaždice se kopíruje `blit_rect`, ne po pixelech. Funguje i na kostkách.
**Ověření:** `tests/klay/klay_merge_tile_test.gd` (rozdělená stěna → spojení 2 i 4 čtvrtin, různé roviny odmítnuty, štít z kostky má rovné UV, Tile m navazuje přes roh (stejná barva po obou stranách hrany), opakování 2 m, kostka 6 stěn, uložení a načtení) PASS + `klay_core/mesh/sculpt/anim/decal/ui/gizmo` testy OK. Neověřeno v GUI.

## ADR-350: Materials z fotek – vyrovnání světla, navázání řezem, hloubka z fotky (2026-12-04)

**Zadání:** textury budou hlavně z Google Street View a fotek z vyhledávání; lepší seamless přechody; vygenerovat hloubku (dosud „nefungovalo“ – výška byla jen rozmazaný jas, na cihlách se světlou spárou dokonce obráceně).
**Řešení (`APGETextureTools`, sekce Adjust / Textures):**
- **Even out lighting** (`even_lighting`): barva / plynulé pole jasu (zmenšení na ~6 buněk, kubické zvětšení – bez opakování přes okraje) × průměr → pryč stín, vinětace, slunce z jedné strany. Test: rozdíl jasu levé a pravé čtvrtiny 0,33 → 0,02.
- **Seamless › Smart cut** (`make_seamless_cut`, výchozí): okraje se spojí **řezem s nejmenší chybou** (image quilting, Efros & Freeman 2001) přes překryv 15 % – řez vede spárami a okraji cihel, žádní „duchové“ jako u prolnutí. Řez určí albedo a stejný se použije na všechny mapy. Textura se zmenší o překryv. Prolnutí (Blend) zůstává pro jemné povrchy.
- **Generate depth (height) from photo** (`height_from_photo`): 5 kandidátů (3 hlavní barevné osy PCA, sytost, jas), každý pásmovou propustí; polarita podle tvaru (třída, která po erozi zmizí = úzké spáry → dole); součet s vahou podle zřetelnosti struktury; volitelný detail z jasu, S-křivka (ploché vršky). Zapnutí zapne i reliéf (POM), aby byla hloubka vidět; „Invert depth“ pro výjimky. Test na cihlové zdi se skutečnou výškovou mapou: korelace 0,57 (dřív −0,18).
**Ověření:** `tests/tools/photo_tools_test.gd` (cloudová data) PASS; snímek 2 × 2 dlaždic řez vs. prolnutí. Vzhled v editoru Materials a na fotkách ze Street View neověřen v GUI.

## ADR-351: Silnice s pruhy, čarami, chodníky a značením (Terrain editor › Road) (2026-12-04)

**Zadání (uživatel 4. 12.):** nástroj do Terrain editoru na silnice a k nim chodníky; materiál a tvar i z Brikku; textury na silnici (přechod); snadno rozdělit silnici na dva pruhy a vybrat texturu čáry mezi nimi. Rozhodnutí: kreslení klikáním bodů, profil = předvolby + Brikk.
**Řešení:** nový zdroj `APGERoadProfile` (příčný profil) a povrch silnice na `APGEWorldPath` (druh Road, skupina Inspectoru „Road surface“: `road_profile`, `road_markings`, `road_lift`).
- **Profil:** počet pruhů a šířka, okraj asfaltu; čáry **mezi směry / mezi pruhy / krajní** – styl (žádná, plná bílá, přerušovaná bílá, plná žlutá, dvojitá žlutá, dvojitá bílá) nebo **vlastní textura**; šířka čáry a délka periody (přerušování); chodníky vlevo / vpravo s obrubníkem (výška, šířka); materiály nebo textury vozovky, chodníku a obrubníku (PNG z Brikku `res://brikk/textures`, materiály z Materials, cokoliv); velikost textury v metrech; **modely podél okraje** (`edge_mesh` – sloupek, lampa, zábradlí z Brikku / Klay) s roztečí; kolize. Bez materiálu se použijí vygenerované textury (asfalt s kamenivem, dlažba, beton, čáry s opotřebením).
- **Předvolby:** Street – 2 lanes + sidewalks, Road – 2 lanes, … double yellow, Highway – 4 lanes, Boulevard – 4 lanes + sidewalks, Alley – 1 lane, One-way.
- **Síť** (`apge_build_road`): vzorky osy po 1 m, výšky z nivelety cesty (`compute_profile` – terén se po „Apply to terrain“ srovná právě na ni) + `road_lift` 4 cm; povrchy podle materiálů; čáry 1,2 cm nad vozovkou (alpha scissor), přes přechody se přeruší; obrubník (líc, horní plocha), chodník, vnější hrana 0,5 m do terénu; bez chodníku krajnice šikmo pod terén. Kolize `ConcavePolygonShape3D` (vozovka, obrubník, chodník). Šířka koridoru cesty = profil (vozovka + chodníky).
- **Značení:** přechod (pruhy po 1 m napříč, 4 m), stopčára (jen pruhy ve směru jízdy), šipky v každém pruhu (pravostranný provoz – levé pruhy otočené), vlastní textura. Lišta v 3D pohledu u vybrané silnice: druh + „Place Marking“ – klik na silnici vloží značení na nejbližší místo osy (Undo), „Clear Markings“.
- **Terrain editor › Road:** nové předvolby s povrchem + volby **Lanes**, **Line between directions** (styl / vlastní textura) a **Sidewalks with curbs**; šířka se dopočítá z profilu.
**Ověření:** `tests/world/road_test.gd` (předvolby, šířka koridoru = vozovka + chodníky, 7 povrchů, oblouk, paprsek: vozovka y = 0,04 m, chodník o obrubník výš, vlastní textura čáry mezi pruhy, změna profilu mění šířku) PASS; snímek (lavapipe): vozovka, přerušovaná čára, přechod přeruší čáru, šipky v protisměru, obrubníky a dlažba. Lišta značení, panel Terrain editoru a chování na skutečném terénu neověřeny v GUI.


## ADR-352: Nové UI karty World – přehlednější, ve stylu enginu (2026-12-04)

**Zadání (uživatel 4. 12.):** „UI Worlds ať vypadá mnohem lépe, profesionálněji a přehledněji a sedí do stylu enginu“.
**Řešení:** karta World dostala vlastní `Theme` (`we_theme()` v `apge_world_editor.cpp`) se stejným jazykem jako Klay / Brikk: akcent #4ab5c4, tmavé karty #232a2d se zaoblením 10 px a jemným okrajem, pole #161b1d s akcentovým okrajem při psaní, tlačítka s jemným rámečkem (najetí = akcent), hlavní akce plným akcentem (`APGEPrimaryButton`: Stream in terrain, Build world, Generate world), přepínače jako záložky Klay (`APGEToggle`: 3D, Paint biome, Erase paint), seznamy se zvýrazněním akcentem, průběh akcentem; zaškrtávátka bez rámečku.
- **Levý panel:** ikona + „World“ + podtitul, karta stavu terénu (jméno, „streamed“), navigace s ikonami (větší písmo, vybraná položka plným akcentem). Opravena ikona sekce Generate world (dřív dostala ikonu Megascans).
- **Stránky:** nadpis 22 px, popis tlumeně, obsah v kartách; číslované kroky a skupiny (1. Pipeline, Regions…) akcentem.
- **Generate world (GDScript):** pravý panel po kartách (World generator, Climate, Floating islands & caves, Biomes, Build), lišta mapy jako panel s přepínači; styly přes typové varianty tématu (`APGECard`, `APGESection`, `APGESubheader`, `APGEHint`), takže sedí s C++ částí.
**Ověření:** snímky editoru (xvfb, OpenGL) všech sekcí; `wg_ui_test.gd` PASS. Na skutečném monitoru a se škálováním editoru neověřeno v GUI.


## ADR-353: Materials – knihovna: pravé tlačítko, kategorie jako složky, mazání fotek (2026-12-04)

**Zadání (uživatel 4. 12.):** pravým tlačítkem na materiál menu (např. smazat), vytvářet kategorie (složky v souborech) a rovnou je nastavit materiálu, mazat obrázky, ze kterých se textury tvoří (`res://materials/_photos`).
**Řešení (`materials/core/mt_library.gd` + `mt_screen.gd`):**
- **Menu materiálu (pravé tlačítko):** Open, Duplicate, Rename…, Move to category ▸ (kategorie, „(none)“, New category…), Show in FileSystem, Delete… (potvrzení; materiál, jeho textury a fotky, ze kterých vznikl, jdou do koše). Povrch z Megascans: Open as a new material.
- **Menu kategorie:** Rename… (materiály se přesunou), Delete (materiály do „All materials“, prázdná složka pryč).
- **Kategorie = složka** `res://materials/<kategorie>/`; nová kategorie i z výběru Category ve vlastnostech („New category…“). Změna kategorie / jména a Uložit = **přesun** souboru .tres i složky `<jméno>_textures` (soubory se přejmenují, UID zůstanou → objekty ve scénách materiál dál najdou; cesty v .tres a kategorie / jméno v nastavení se upraví) – dřív vznikla kopie a stará zůstala.
- **Fotky:** zdrojové obrázky si materiál nese ve své složce (`<jméno>_textures/source_<kanál>.*`), takže jde kdykoli znovu uložit nebo přesunout. Dočasná fotka z „From photo…“ v `_photos` se po uložení smaže; při otevření karty Materials se existující materiály převezmou (přepis cesty) a nepoužité fotky smažou (do koše). Originály mimo projekt (např. Stažené soubory) se nemažou.
**Ověření:** `tests/tools/materials_library_test.gd` (kategorie = složka, uložení převezme fotku a smaže ji z _photos, přesun do kategorie i se složkou textur, cesty a kategorie v nastavení, přejmenování, duplikát, úklid nepoužité fotky, smazání) PASS; UI skript se načte bez chyb. Menu a dialogy neověřeny v GUI.


## ADR-354: Klay – výřez zóny a prohloubení / vystoupení, víc voleb Tile m, panel textur pod pohledem (2026-12-04)

**Zadání (uživatel 4. 12. večer):** jednoduše vybrat zónu na meshi a prohloubit ji nebo vytáhnout (rozhodnutí: obdélník i obkreslený tvar); víc nastavení tilování (rozhodnutí: šířka a výška zvlášť, posun X/Y, libovolný úhel, náhodný posun na plochu); přehlednější výběr textur (větší náhledy + celé jméno, složky / kategorie, vlastní panel, materiály z Materials; „viditelný, ale nepřekáží při modelování a animování“).
**Řešení:**
- **Zone (levý panel, režim Model):** „Cut zone“ = tažení obdélníku na ploše (v osách plochy, přichytávání k mřížce, Shift volně), „Cut shape“ = klikání rohů konvexního tvaru (první bod / Enter / dvojklik = hotovo, Backspace = zpět, Esc = zrušit). `KlayDocument.mesh_cut_zone`: zóna = nová plocha, okolí = trojúhelníky mezi obrysem plochy a zóny (sloučení podle úhlu kolem středu zóny, stejný oběh), UV všech z původní plochy → kresba (okno z fotky) zůstane. Zóna se vybere; táhnutím jde dovnitř / ven, nebo „Deepen“ / „Raise“ o zadanou hloubku (`mesh_push`: výklenek / výstupek s bočními stěnami, stěny výklenku míří do otvoru). Nekonvexní tvar se odmítne (rozdělit na víc zón).
- **Tile m:** šířka, výška (nebo podle poměru stran), posun X / Y v m, otočení o libovolný úhel, náhodný posun na plochu. Otočení po blocích 512 px: velký obrázek z dlaždic přes oblast bloku a nativní `APGETextureTools.warp_perspective` (bez per-pixel GDScriptu).
- **Panel textur pod 3D pohledem** (místo malého okna vpravo): kategorie vlevo (všechny, Materials / <kategorie>, složky projektu s počty), mřížka s velkými náhledy (posuvník velikosti 48–160 px) a celým jménem na 2 řádky, vpravo volby nanesení (Fit / Tile 1:1 / Tile m + volby, Apply, 90° kroky, zrcadlo, štětec, Rotate on model). Materiály z karty Materials jako textury (jejich albedo); vnitřky materiálů (`*_textures`) a `_photos` se nezobrazují. Výška tažením, ▾ sklopí na lištu; v Rig / Animate / Sculpt se sklopí sám a v Model / Paint se vrátí. Vpravo zůstal Outliner a vlastnosti modelu.
**Ověření:** `tests/klay/klay_zone_test.gd` (okno 1 × 1,2 m: plocha stěny 12 m² beze ztrát, normály ven, UV zachované, prohloubení 0,25 m, stěny výklenku do otvoru, šestiúhelník + vystoupení 0,3 m, zóna mimo plochu odmítnuta), `klay_tile2_test.gd` (výška kopie 1 m, posun, otočení 90°, náhodný posun) PASS + všechny dosavadní testy Klay; snímky (xvfb) panelu textur a výklenku. Kreslení zóny myší neověřeno v GUI.


## ADR-355: Klay export – textura uvnitř GLB (oprava „Unable to write … _albedo.png, file in use“) (2026-12-04)

**Chyba (uživatel 4. 12.):** opakovaný export upraveného modelu → „Load Errors: Unable to write to file …\\models\\Building2__albedo.png, file in use, locked or lacking permissions“.
**Příčina:** import GLB v Godotu má výchozí „Extract Textures“ – při každém reimportu přepisuje vytaženou PNG `<model>_<obrázek>.png`, kterou má editor (náhled, materiál ve scéně) otevřenou; na Windows je soubor zamčený.
**Oprava:** Klay při exportu nastaví v `<model>.glb.import` `gltf/embedded_image_handling=3` (Embed as Uncompressed) – textura zůstane uvnitř importované scény, žádná PNG vedle modelu, nic k zamknutí. Existující .import se jen upraví (ostatní volby zůstanou), nový se založí s tímto parametrem. Nekomprimovaně kvůli ostrým PS1 pixelům. Stará vytažená PNG zůstane ležet (nepoužívá se, jde smazat).
**Ověření:** export GLB + `godot --import` v cloudu: v `models/` jen `m.glb` a `.import` (žádná PNG), import bez chyb; `klay_ui_test` OK. Na Windows s otevřeným modelem neověřeno v GUI.


## ADR-356: Materials – mazání materiálu rovnou, bez okna Windows „Folder Access Denied“ (2026-12-04)

**Chyba (uživatel 4. 12.):** smazání materiálu (pravé tlačítko › Delete) vždy otevřelo okno Windows „Folder Access Denied – You'll need to provide administrator permission to delete this folder“ (složka `<materiál>_textures`).
**Příčina:** mazání šlo přes Koš Windows (`OS.move_to_trash` = SHFileOperation); u složek v Dokumentech to shell hlásí jako chybějící oprávnění (Controlled Folder Access / otevřené soubory).
**Oprava:** `mt_library.remove_file` / `remove_tree` mažou přímo (DirAccess), včetně `.import` a vygenerovaných souborů v `.godot/imported`. Co je právě zamčené, zapíše se do `materials/_pending_delete.txt` a smaže se při dalším otevření Materials (`finish_pending`). Potvrzovací okno v APGE zůstává (text: soubory se smažou, ne do Koše). Totéž pro úklid fotek z `_photos`.
**Ověření:** `library_test` (smazání materiálu i složky textur, strom s .import a podsložkou, odložené mazání) PASS. Na Windows neověřeno v GUI.


## ADR-357: Pixel Studio – pravé tlačítko na spritu; Tools – police Experimental (2026-12-04)

**Pixel Studio:** pravé tlačítko na kartě spritu na úvodní obrazovce → menu Open, Duplicate (`<jméno>_copy.aseprite`), Rename…, Show in FileSystem, Open folder in Explorer, Delete… (potvrzení v APGE; maže se rovnou, ne přes Koš Windows – viz ADR-356). Exporty PNG / textury Klay zůstávají. Otevřený sprite: po přejmenování se mu cesta přepíše, po smazání zůstane v okně jako neuložený. Kód `px_home.gd` (`duplicate_sprite`, `rename_sprite`, `delete_sprite`, signály `sprite_renamed` / `sprite_deleted`), `px_screen.gd`.
**Tools:** záznam v `th_registry.gd` může mít `"experimental": true`; takové nástroje nejsou v All Tools, ale v samostatné polici **Experimental (N)** pod ní (popisek „Work in progress…“, vlastní sbalení). Teď: UI Theme, Food Chain, Vehicles. Nedávné (Recent) je ukazují dál.
**Ověření:** test duplikát / přejmenování / obsazené jméno / smazání / 3 experimentální PASS; snímek knihovny s policí Experimental a menu spritu v cloudu. Na Windows neověřeno v GUI.


## ADR-358: Silnice – Inspector nešel roztáhnout (široký pruh v liště 3D pohledu) (2026-12-04)

**Chyba (uživatel 4. 12.):** při úpravě silnice byl Inspector úzký, obsah uříznutý a dok nešel roztáhnout.
**Příčina:** pruh nástrojů silnice (ADR-351) v liště 3D pohledu měl dlouhé popisky („Apply to Terrain“, „Snap Points to Ground“, „Place Marking“, „Clear Markings“ + výběr textury 110 px); lišta je jedna řada (kontextový panel Node3DEditoru), takže minimální šířka středu editoru narostla a boční dok neměl kam růst.
**Oprava:** krátké popisky Apply / Snap / Place / Clear (plné názvy a popis v tooltipech), výběr druhu značení bez roztažení na nejdelší položku, výběr textury 80 px. Pruh je zhruba o polovinu užší.
**Ověření:** build OK; neověřeno v GUI.

## ADR-359: Terrain editor Place – ručně nastavená velikost a rotace platí i pro další objekt (2026-12-04)

**Požadavek (uživatel 4. 12.):** po položení objektu s vlastní velikostí / rotací měl další náhled zase náhodnou velikost a otočení.
**Oprava:** `ghost_yaw_custom` / `ghost_scale_custom` – jakmile uživatel změní rotaci (R, Shift+kolečko) nebo velikost (Alt+kolečko), `_roll_ghost` je po položení (ani při výběru jiného modelu) nepřelosuje; náhodná zůstává jen ta část, kterou neměnil. T = zase náhodně podle Size min/max a Random rotation (nápověda „T = random again“).
**Ověření:** build OK; neověřeno v GUI.


## ADR-360: Brikk – textury (výběr, tilování, celé materiály), patra, budova z modelu z Klay, promítané dekály (2026-12-04)

**Požadavky (uživatel 4. 12.):** přehlednější výběr textur, tilování jako v Klay, plné materiály z Materials, textura na kus zdi; budova z modelu z Klay převedená na upravitelnou Brikk budovu se vzhledem z Klay; nastavování výšky pater; dekály se mají promítat i na vystouplé části.
**Výběr textur:** paleta = skupiny (All / Walls / Floors / Roofs / Other / Imported / Materials › kategorie), hledání, posuvník velikosti náhledů, náhled + celé jméno; materiály z nástroje Materials jsou přímo v paletě (tlačítko „From Materials…“ zrušeno). Okno výběru materiálu (Inside / Outside / Floor…) je širší a má totéž.
**Celé materiály:** klíč `res://materials/…/x.tres` – Brikk použije materiál tak, jak je (normal, roughness, hloubka, shader Materials), náhled z albeda, výchozí velikost 2 m (Default size jde změnit).
**Tilování:** klíč může nést příponu `#t=šířka,výška,posunX,posunY,úhel,náhodně`; `BkMaterials.tile_of / with_tile / tile_uv`, builder přepočítá UV v `_quad` / `_tri`; náhodný posun je stejný pro celou rovinu (strana zdi, plocha střechy). Panel Tiling (Width, Height / Same, Offset X/Y, Rotation, Random offset, Reset) mění to, čím se maluje; kapátko převezme tilování plochy. Kus zdi: existující cíle Area / Band / Brush (nápověda u tilování).
**Patra:** panel Floors v nástrojích – výška každého patra (1,5–12 m), All floors, Copy floor up (kopie zdí s okny a podlah, dveře → okna, střecha nahoru), Remove floor (střecha z nejvyššího zůstane). `BkBuilding.set_all_level_heights / copy_level_up / remove_level`.
**Budova z modelu (`core/bk_from_model.gd`, tlačítko „From model…“):** nabídka Klay modelů v projektu (.glb s .klay vedle) + jiný .glb / .gltf (načtení přes GLTFDocument, bez importu). Vodorovné řezy modelem → sjednocené obrysy; výška zdí = kde se řez přestane podobat půdorysu (> 12 % plochy); patra po ~3 m (výška = výška zdí / počet); každé patro = místnost po obrysu (osa zdi o půl tloušťky dovnitř, líc = povrch modelu, tloušťka 0,2 m). Vnější strana každé zdi dostane texturu zapečenou z modelu (rasterizace ploch modelu natočených k líci, z-buffer, doplnění děr) jako PNG v `res://brikk/textures/from_model/<model>/` s tilováním přes celou zeď. Střecha: plochy nad zdmi → plochá / pultová / sedlová / valbová podle směrů sklonů, sklon = vážený průměr, přesah = vzdálenost za hranou (ne úhlopříčka rohu), u sedlové a pultové štíty / sklony na správných hranách; textura střechy a štítu z největší plochy. Okna a dveře se nepřevádějí (zůstanou v textuře) – přidají se v Brikku.
**Promítané dekály:** obrázky a nápisy jsou uzel `Decal` (krabice šířka × Wrap depth × výška, hlavně ven, plochy otočené pryč se vynechají přes normal_fade) jen na vrstvu 20 (`BkDecals.DECAL_LAYER`), kterou má síť budovy – jdou přes římsy, pásy, rohy, ne na postavy. Nápisy se pro to vykreslí do obrázku (asynchronně, do té doby Label3D). Nová vlastnost Wrap depth. V renderu Compatibility zůstává rovinný dekál. Zapečení do zdí (ADR-344) dál jen na rovnou stranu zdi. Klay: decal (ADR-344) už se promítá přes všechny plochy v dosahu, beze změny.
**Ověření:** `tests/brikk/brikk_v6_test.gd` (tilování, .tres, patra, model domu → 2 patra, 8 zdí, sedlová 34,6°, přesah 0,4 m, 10 textur, Decal) OK + snímek (Vulkan) dekálu přes vystouplý pás a otočeného tilování; snímek panelu (paleta, Tiling, Floors); testy brikk core / decal bake / ui / v2–v5 OK. Na Windows neověřeno v GUI.


## ADR-361: Náhled prostředí se WorldEnvironment, vlastní siluety v Sky, World přes celé okno, End with v Cutscenes, výběr barvy v Pixel Studiu (2026-12-04)

**Náhled prostředí (lišta 3D):** tlačítko „Toggle preview environment“ bylo se WorldEnvironment ve scéně zašedlé. Teď zůstane aktivní: vypnuté = kamery pohledů editoru dostanou neutrální prostředí (prostředí scény se v editoru schová), zapnuté = zase vidět. Scéna se nemění. Patch v `apply_apge_native.py` (`Node3DEditor::_update_preview_environment`, `Camera3D::set_environment` u kamer pohledů, neutrální Environment v metadatech editoru).
**Sky – vlastní siluety:** typ vrstvy „custom“ (+ Add silhouette › Custom image…): PNG s průhledností (tvar = neprůhledné) nebo tmavý tvar na světlém pozadí → profil výšek (vršek tvaru ve 512 sloupcích, `SkDesign.silhouette_profile`) uložený ve vrstvě; obrázek z disku se zkopíruje do `res://sky/silhouettes`. Nastavení Height, Repeat (kolikrát dokola), Fog, Shift; `APGESkyBaker.layer_height` čte profil (lineárně).
**World přes celé okno:** karta World schová doky, spodní panel a záložky scén jako ostatní nástroje (`APGEStudioFocus`).
**Cutscenes – End with:** u záběru „End with: Cut / Fade to black“ + End fade time; `evaluate_camera` ztmaví posledních end_time sekund záběru (v náhledu i ve hře), na časové ose trojúhelník vpravo.
**Pixel Studio – výběr podle barvy / hůlka:** při vysoké toleranci se vybíralo správně víc, ale kreslil se jen obrys hranic – u výběru skoro celého obrázku jen kolem pár děr, takže to vypadalo, že se vybírá méně. Vybrané pixely jsou teď podbarvené; průhledné pixely jsou si rovny bez ohledu na barvu pod nimi a tolerance 255 vybere vše (jako Aseprite).
**Ověření:** build; snímek Pixel Studia (výběr podbarvený, tolerance 255 = 1024/1024 px); ostatní neověřeno v GUI.


## ADR-362: Klay – mazání modelů z úvodní obrazovky, přetažení textury na plochu (2026-12-04)

**Mazání:** pravé tlačítko na kartě modelu → Open, Duplicate, Rename… (přejmenuje i export .glb), Show in FileSystem, Open folder in Explorer, Delete… (potvrzení; volitelně „Also delete the exported model“ – .glb, .import, vytažené PNG). Maže se rovnou, ne přes Koš Windows (ADR-356). Otevřený model: po přejmenování nová cesta, po smazání zůstane neuložený. `klay_home.gd` (`exported_files`, `duplicate_model`, `rename_model`, `delete_model`).
**Textura přetažením (uživatel: „aplikuje se jen na vršek kostky“):** když při puštění nenašel `pick(at)` plochu, Klay nanesl texturu na aktuální výběr (u nového modelu z kostky typicky jen vybraná horní plocha / celý díl). Teď se plocha hledá podle polohy myši v pohledu (`get_local_mouse_position`), pak podle `at`, pak podle poslední plochy pod kurzorem během tahu; když nic, jen hláška (žádné nanesení na výběr). Seznam textur v panelu má minimální šířku 220 px (na menším okně se smrskl na proužek).
**Ověření:** test domovské obrazovky (export patří k modelu, duplikát, přejmenování s .glb, obsazené jméno, smazání, smazání s exportem) OK, `klay_ui_test` OK; přetažení na boční plochu neověřeno v GUI.


## ADR-363: Klay – rozdělené plochy bez děr při posunu, Split (řádky / sloupce), přehledná karta nástrojů sítě (2026-12-04)

**Chyba (uživatel 4. 12.):** plocha rozdělená na dvě (nový vrchol na hraně) – při posunu jedné části se mezi ní a sousední plochou otevřela díra / bok vypadal rozbitě. Příčina: T-spoj – sousední plocha (horní, spodní) měla v obrysu jen rohy původní hrany, nový vrchol ne.
**Oprava:** `mesh_weld_tjunctions(id)` – vrcholy ležící na hraně jiné plochy se vloží do jejího obrysu (UV interpolované). Volá se po Subdivide a Split, před každým tahem vrcholů / hran / ploch (`_begin_drag`) a po načtení modelu (staré modely se spraví samy).
**Split:** `mesh_split_faces(id, faces, horizontal, parts)` – Rows = vodorovné řezy (pruhy nad sebou), Columns = svislé řezy (vedle sebe), Pieces 2–16 stejných dílů; osy podle `face_axes` (vodorovně = po zemi i na šikmé ploše), nové vrcholy sdílené mezi sousedními vybranými plochami a vložené i do sousedů. V menu Mesh i v panelu.
**Panel:** řádky Mesh / Zone nahradila karta se skupinami EDIT (Extrude, Merge, Fill, Flip, Delete), SPLIT (Rows, Columns, Subdivide, Pieces) a ZONE (Cut zone, Cut shape, hloubka, Deepen, Raise) – stejně široká tlačítka ve sloupcích.
**Ověření:** `tests/klay/klay_split_test.gd` (split na 2 svisle / 3 vodorovně, sousedé bez T-spoje, UV, subdivide sváže sousedy) OK; snímek: rozdělená plocha posunutá ven, sousedé bez díry; `klay_ui_test` OK. Na Windows neověřeno v GUI.

## ADR-364: UI Theme – kompletní nástroj: komponenty (bary, inventář, HUD, dialogy, titulky), pojmenované styly, gamepad, přístupnost, knihovna motivů (2026-12-04)

**Zadání (uživatel 4. 12., vše zaškrtnuto):** navrhovat progress bary, inventáře, HUD, dialogy a titulky; pojmenované styly, textury a 9-slice, animace a stavy, živý náhled s testovacími hodnotami; ovládání gamepadem, škálování a přístupnost, knihovna motivů, komponenty do scény (Add Node).
**Komponenty** (`ui_theme/runtime/components/`, `@tool`, kreslí samy, skupina `apge_ui_comp`): UIBar (pruh / dílky / kruh / prstenec, gradient podle hodnoty, textury a 9-slice, ikona, číslo, „ghost“ úbytku, pulz při nízké hodnotě), UIInventory (mřížka / seznam / kufr s předměty přes více buněk, rarity, počty, karta předmětu, váha, ovládání šipkami / D-padem), UICrosshair (rozptyl, hit marker), UIDialogue (jmenovka, portrét, psací stroj se zvukem, volby), UISubtitles, UINotifications, UIPrompt (ikona tlačítka podle posledního ovladače: klávesnice / Xbox / PlayStation / Switch, držení), UICompass, UIDamageIndicator, UIMinimapFrame. Vzhled každé komponenty určuje **pojmenovaný styl** (`style_name`) v motivu – `ui_comp.gd` `DEFAULTS` (HealthBar, StaminaBar, BossBar, LoadingBar, ReloadRing, Inventory, Crosshair, Dialogue, Subtitles, Notifications, Prompt, Compass, DamageIndicator, Minimap), barvy rolí `@accent` / `@warning` / `@good`… se mění s motivem.
**Editor** (`ui/ut_screen.gd`): levý panel má záložky Theme (+ ANIMATION: hover, stisk, otevření), Components (seznam stylů, Add podle druhu / Duplicate / Rename / Delete, automatický editor vlastností z `UiComp.KINDS`), Input & access (focus pro gamepad, ikony tlačítek, výchozí přístupnost), Library (motivy v `res://ui/themes`: uložit, otevřít, použít ve hře, duplikovat, smazat, export / import JSON; Save theme ukládá i do knihovny). Náhled: předloha Components (galerie všech stylů), nová předloha Dialogue, lišta Test (život, Hit!, ikony, filtr pro barvoslepé, vysoký kontrast, plný inventář), v HUD jdou prvky táhnout myší (posun se uloží do motivu, `style.hud`), pravé tlačítko schová / ukáže; pozadí „3D view (live)“ = 3D pohled editoru. Tlačítko **Install components** zkopíruje komponenty do `res://ui/components` s `class_name` (pak jsou v Add Node) a `res://ui/scripts/ut_style.gd`.
**Hra:** HUD (`hud.gd`) je z komponent – API `set_health`, `set_stamina`, `show_prompt(action, text, hold)`, `notify`, `subtitle`, `hit_from`, `set_spread`, `hit_marker`, `add_marker`; inventář obaluje UIInventory (Use / Drop); `dialogue.gd` (`say` s await, `ask`); Settings mají záložku Accessibility (velikost UI, písma, filtr pro barvoslepé – shader, vysoký kontrast, ikony tlačítek, výběr motivu z knihovny); `UiKit.apply_access()`, `set_theme()`, `focus_first` (gamepad), animace tlačítek.
**Ověření:** parse všech skriptů; `tests/ui_theme/ui_theme_test.gd` OK, nový `tests/ui_theme/ui_theme_v2_test.gd` (styly, role, přístupnost, knihovna, install components, HUD / inventář / dialog / Settings z předloh, ikony tlačítek, editor) OK; snímky náhledu (HUD, Components, inventář, dialog) z Linux buildu. Na Windows neověřeno v GUI.

## ADR-365: UI Theme – čistší, profesionální vzhled herních komponent (minimalistický AAA) (2026-12-05)

**Zadání (uživatel 5. 12.):** „profesionálnější a víc clean vzhled“ – vybral herní komponenty a směr Minimalistický AAA (tenké linky, prostor, jemné průhledné panely, méně rámečků).
**Změny výchozích hodnot** (`ui_comp.gd` `KINDS` / `DEFAULTS`, platí pro nové styly a styly bez vlastního nastavení): HealthBar 260×5 px bílý (pod 25 % barva varování, „ghost“ jemnější), StaminaBar 3 px, BossBar 720×6 px s nápisem BOSS, LoadingBar 3 px, ReloadRing tenký prstenec; dráha pruhu = text motivu na 16 % (role `@track`), okraje `@border` jemné; nová role `@scrim` (tmavý průhledný podklad). Inventář: sloty bez rámečku, jemná výplň, rarita rohem, nadpis malými verzálkami s linkou akcentu, karta předmětu na `@slot`. Zaměřovač menší a jemnější. Dialog: průhledný podklad, tenká linka akcentu vlevo, jméno malými verzálkami v barvě akcentu (volba „Name shows as“ text / plate), volby s linkou místo barevného bloku. Titulky bez podkladu a obrysu, s jemným stínem (nová volba Soft shadow). Nápověda tlačítka bez podkladu, text se stínem. Kompas bez podkladu, delší čárky po 45°, šipka nahoře, stín. Minimapa s tenkým okrajem a „N“ bez kolečka. Oznámení 320 px na `@scrim`. Indikátor zásahu tenčí. HUD: větší okraje od kraje obrazovky (48 px), cíl questu vlevo nahoře bez karty (nadpis v barvě akcentu, text se stínem). V náhledu nástroje jsou rámečky tažení HUD slabší (1 px).
**Pomocná funkce:** `UiComp.shadow_string()` – text s měkkým stínem (čitelný bez rámečku na světlé i tmavé scéně).
**Ověření:** `tests/ui_theme/ui_theme_test.gd` a `ui_theme_v2_test.gd` OK; snímky 1920×1080 (HUD, inventář, dialog) z uložených předloh v testovacím projektu. Na Windows neověřeno v GUI.


## ADR-366: Materials fáze 2 – až 28 vlastních vrstev terénu (mapa indexů + Texture2DArray) (2026-12-05)

**Požadavek:** víc vrstev terénu než 4 (Materials fáze 2, `docs/NAVRH_Materials.md`). Uživatel zvolil „až 32 vrstev, mapa indexů“.
**Řešení:** 4 základní vrstvy (tráva, hlína, skála, písek + automatika sklonu / výšky, landuse, biomy, silnice) zůstávají beze změny; navíc **až 28 vlastních vrstev** = celkem 32.
- `module/apge_terrain_layer.{h,cpp}`: `APGETerrainLayer` (Resource: layer_name, albedo, normal, hra, tint, scale_m, source_material) a `APGETerrainLayerArrays` (Texture2DArray barvy / normál / HRA + `source_hash`; `build()` dekomprimuje, sjednotí velikost, mipmapy, v editoru BC1 / BC5).
- `APGETerrainData.layer_ctrl` (RG8 na vzorek: R = index vrstvy + 1, G = síla; prázdné = nikde, starý terén beze změny; `resize` přenáší). `APGETerrain`: `custom_layers`, `layer_texture_size` (512 / 1024 / 2048), `layer_arrays` (uloží se v editoru do `res://terrain_layers/<scéna>_<uzel>.res`, ve .tscn jen odkaz; ve hře se použije uložené, bez souboru se složí 512 px bez komprese), `remove_custom_layer` (přečísluje mapu), `bake_custom_layers`, `request_paint_layer` + signály `custom_layers_changed`, `paint_layer_requested`.
- Shader terénu: 4 sousední vzorky mapy indexů, dvě nejsilnější vlastní vrstvy, každá dvě pootočená vzorkování proti opakování, prolnutí mezi sebou i se základem podle výšky (HRA.r); pod vlastní vrstvou mizí louka do dálky a vlhkost břehů. S vlastními vrstvami jde terén vždy realistickou cestou; `base_tone` drží vzhled základních vrstev bez map jako dřív. `sample_surface` (tráva, kroky) bere překrytí v úvahu (pod štěrkem tráva neroste). Silnice (paint_channel) vlastní vrstvu přemaže.
- Landscape › Paint › **Custom layers**: tlačítko s náhledem textury pro každou vrstvu (TOOL_PAINT_CUSTOM 100–127), Shift = ubrat; jiná vrstva v bodě nejdřív vybledne, pak se přepíše (plynulý přechod); základní povrchy i Auto vlastní vrstvu přemalují; Zpět / Znovu včetně `layer_ctrl`. Na streamovaném terénu (geodata) vlastní vrstvy nejsou (tlačítka vypnutá s vysvětlením).
- Materials › Terrain layers: sekce **Custom layers n / 28** (+ Add material as layer, Texture size, karta vrstvy: Use material / Paint / Remove; vše se Zpět); Paint u základních i vlastních vrstev otevře Landscape s vybranou vrstvou. `mt_material.gd` `make_terrain_layer()`.
- Oprava `apply_apge_native.py`: druhý patch ADR-361 v `node_3d_editor_plugin.cpp` vkládal kopii bloku mimo rozsah proměnné `neutral` (build z čistého stromu selhal).
**Výkon:** bez vlastních vrstev žádná změna (custom_count = 0). S nimi +4 texelFetch a 1–2 vrstvy × 6 vzorků pole v bodech, kde jsou namalované. Paměť: 1024 px × 3 mapy ≈ 1,3 MB na vrstvu (BC).
**Ověření:** `tests/materials/terrain_layers_test.gd` (15 kontrol: Materials → vrstva, pole 2 vrstev, mapa indexů, snímek shora – červená / modrá vrstva / základ, odebrání s přečíslováním, přestavba pole); smoke test editoru (scéna s terénem: pole uložené jako `res://terrain_layers/tl_scene_Terrain.res` v BC1, Landscape › Paint › Custom layers s vybranou vrstvou po Paint, Materials › Terrain layers); Linux a Windows build. **Neověřeno v GUI na Windows** (kreslení štětcem, vzhled na reálných texturách).


## ADR-367: Brikk – Sculpt bloky (push / pull ploch myší) (2026-12-05)

**Požadavek:** v Brikku „sculpting – chytit plochu a roztáhnout ji“. Uživatel upřesnil: Push / Pull jako SketchUp, **jen na dílech určených na sculpting** (nový druh dílu „Sculpt block“, zdi / místnosti / střechy beze změny), **volně myší** (bez přichycení a zadávání čísel).
**Řešení:**
- `core/bk_building.gd`: `blocks` (id, level, shape box / cylinder / wedge / arch, pos, y nad podlahou, rot, size, mat, arch = šířka otvoru 0–1), `add_block`, `block_transform`, `block_footprint`; v `remove`, `find`, `to_dict` / `from_dict`, `bounds`.
- `core/bk_builder.gd` `_block`: síť bloku se štítkem plochy {kind: "block", id, face} – kvádr (±x ±y ±z), válec (side, ±y; elipsa podle šířky / hloubky), klín (−z, −y, slope, ±x), oblouk (čela s výřezem oblouku, +y, ±x, patky −y, vnitřek „inner“); UV v metrech, materiály Brikku, kolize jako ostatní díly. `arch_dims`.
- `ui/bk_screen.gd`: nástroj **Sculpt blocks (B)** – volby tvar / materiál / rozměry; klik na zem nebo budovu položí tvar (na vodorovnou plochu navrch, ke svislé ploše natočený od ní); tah plochy bloku = posun plochy po její normále (protější plocha zůstává, výška u ±y, poloměr u válce, výška svahu u klínu, šířka otvoru u oblouku); **Ctrl+tah** = nový blok vytažený z plochy (kvádr, z horní / spodní plochy válce válec); zvýraznění plochy pod kurzorem a duch nového tvaru; stav v metrech. Select: výběr a posun bloku, panel vlastností (tvar, materiál, šířka / výška / hloubka, nad podlahou, otočení, otvor oblouku, Duplicate, Delete), R = otočit (Shift = 15°). Zpět / Znovu přes historii budovy. Ikona `icons/BkSculpt.svg`.
- Po změně Brikku `gen_brikk.py` (hash d22dae2914e9).
**Ověření:** `tests/brikk/brikk_sculpt_test.gd` (12 kontrol: položení, tah horní a boční plochy myší, protější plocha na místě, Ctrl+tah, Zpět, štítky všech tvarů, kolize, výběr, uložení), snímek; stávající testy Brikk (core, ui, v2–v6, decal bake) OK; Windows build, nasazeno jako 2026.12.54 (N=70). **Na GitHub nevydáno – uživatel řekl, že řekne kdy.** Neověřeno v GUI na Windows.


## ADR-368: Landscape moderně + Brikk Sculpt bez sekání (2026-12-05)

**Požadavek:** „terrain editor víc moderní“ – uživatel zvolil vše: vzhled jako ostatní nástroje, plný štětec ve 3D, štětce a předvolby s náhledy, plná obrazovka jako Unreal (zkratky u nástrojů). A „v Brikku se při sculptingu seká“.
**Landscape (`module/apge_terrain_editor.{h,cpp}`):**
- Vzhled: tmavý panel 320 px, režimy Sculpt / Paint / Roads / Objects jako segmenty s akcentem, nástroje jako karty (akcent + rámeček u vybraného), nadpisy sekcí → sbalitelné sekce (`_make_collapsible`, nadpisy z `heading()` mají meta `apge_heading`), řádek **Recent** (6 posledních nástrojů napříč režimy), čísla **1–9** v rohu nástrojů = klávesové zkratky (v 3D pohledu, `_mode_tools`).
- Štětec: **tvary Circle / Square / Noise / Alpha** (`brush_falloff_shape` – čtverec s úhlem, šum ukotvený ve světě, vlastní obrázek: jas nebo alfa, úhel), tvar se pamatuje v projektu; všechny smyčky štětců (sochání, malba, vlastní vrstvy, vegetace) přes `_brush_falloff`. Streamovaný terén (geodata) dál jen kruh (štětec počítá APGETerrain).
- 3D kurzor: vyplněná plocha štětce na terénu (průhlednost = vliv podle tvaru, měkkosti a síly), obrys kruh / čtverec, vnitřní obrys měkkosti; štítek u kurzoru (poloměr · síla).
- Předvolby ukládají tvar, úhel a obrázek; tlačítko předvolby má náhled tvaru.
- Oprava: přepnutí režimu z Materials (Paint) / předvolby nechalo zvýrazněné dva režimy (`set_pressed` místo `set_pressed_no_signal`).
**Brikk (`ui/bk_view.gd`, `core/bk_builder.gd`, `ui/bk_screen.gd`):** při tahu plochy bloku se budova postaví jednou bez taženého bloku (`skip_block`) a blok se kreslí zvlášť (`build_block`, `begin/update/end_live_block`) → krok tahu ~0,2 ms místo přestavby celé budovy (16–28 ms u 30 místností); pohyb myši (tah i najetí) se v pohledu zpracuje nejvýš jednou za snímek (`_flush_motion`). Hash Brikk d4111f971ce3.
**Ověření:** `tests/brikk/brikk_sculpt_test.gd` (14 kontrol vč. rychlosti tahu), stávající testy Brikk OK; Landscape: smoke test v editoru (Linux build, xvfb) – panel, sekce, Recent, zkratky, tvary; Windows build, nasazeno jako 2026.12.55 (N=71). **Na GitHub nevydáno (čeká na pokyn uživatele).** Neověřeno v GUI na Windows (kurzor, štítek u kurzoru a tvary štětce při skutečném kreslení).

## ADR-369 Vítr pro stromy a vegetaci (sekce Wind ve StandardMaterial3D) + tráva z karet s texturou (2026-12-05)
**Zadání uživatele (22:13):** shader větru a pohybu stromů pro modely stromů a vegetace; modulární shader trávy z textur. Upřesnění: sekce „Wind“ ve StandardMaterial3D; ohyb kmene, větve, chvění listů, poryvy z počasí; tráva z karet s texturou, atlas více druhů, použití i mimo terén.
**Vítr (`apply_apge_native.py` → `scene/resources/material.h/.cpp`):** nové flagy `FLAG_APGE_WIND`, `FLAG_APGE_WIND_FIXED`, skupina inspektoru **Wind** (zapínací): `wind_strength`, `wind_height` (výška modelu v m), `wind_trunk_bend`, `wind_branches`, `wind_leaf_flutter`, `wind_speed`, `wind_fixed_direction` (+ `wind_direction`, `wind_fixed_speed`). Bez pevného směru čte globální `weather_wind` (počasí) → poryvy a směr z počasí. Vertex: ohyb kmene ∝ (výška/height)², větve podle vzdálenosti od osy s fází podle polohy, chvění listů podél normály, poryvy (šum v čase podél směru větru). Funguje pro jakýkoli model se StandardMaterial3D (Megascans, glb, Klay), stín se pohybuje s modelem.
**Tráva z karet (`module/apge_grass.{h,cpp}`):** `APGEGrassLayer` skupina **Cards (texture)**: `card_mode`, `card_planes` (1–4 zkřížené plochy), `card_width`, `atlas_columns` × `atlas_rows` (až 16 druhů), `species_weights` (pravděpodobnost druhů). Druh se vybírá v shaderu podle polohy trsu (CDF uniform), barva z textury (dole tmavší, suché trsy do barvy sucha), normála napůl vzhůru; vítr, ohyb od hráčů a stopy stejné jako u stébel. Platí pro trávu terénu (Landscape › Grass) i níže.
**Mimo terén:** nový uzel **`APGEGrassPatch`** (Node3D): `layer`, `size` (m), `density_scale`, `seed`, `max_slope_deg`, tlačítko Rebuild; trsy usadí na APGETerrain, jinak na fyzikální povrch (paprsek), jinak rovinu uzlu; v editoru se po posunu znovu usadí. Landscape › Scatter přijme i `APGEGrassLayer` (síť karet / stébel + materiál trávy, měřítko × výška trávy).
**Ověření:** `tests/vegetation/wind_grass_test.gd` (8 kontrol: vlastnosti Wind, skrývání směru, 216 trsů na 6 × 6 m, strom se hýbe, atlas 2 × 2 s vahami jen dva druhy) Vulkan i OpenGL OK; testy terrain_layers, biomes, biome_climate OK. Nasazeno jako 2026.12.56 (N=72). **Na GitHub nevydáno (čeká na pokyn uživatele).** Neověřeno v GUI (inspektor Wind, Scatter s vrstvou trávy, APGEGrassPatch v editoru).

## ADR-370 Materials: otevření bez zamrznutí + okno From photo (přesný výběr, zoom, mřížka vzoru, bezešvé řezem, náhled dlaždic) (2026-12-05)
**Hlášení uživatele (23:43):** při otevření Materials se engine strašně sekne a zamrzne. **Zadání (23:45, 23:46):** v okně tvorby textury z fotky menší rohové body a zoom pro přesný výběr; vylepšit tvorbu opakujících se textur. Odpovědi: viditelné švy / rozmazané okraje, je vidět opakování, chybí náhled dlaždic; mřížka vzoru ručně (N × M kusů).
**Příčina zamrznutí:** knihovna při otevření synchronně načítala pro každý materiál (i Megascans) plnou texturu (často 4K), dekomprimovala ji a zmenšovala na náhled 96 px. **Oprava (`materials/ui/mt_screen.gd`):** náhledy v cache `user://apge_material_thumbs/<md5(cesta|čas změny)>.png`; chybějící se dopočítají ve frontě v `_process` (nejvýš ~8 ms za snímek) z malé mip úrovně (bez dekomprese celé 4K) a doplní se do tlačítek. Druhé otevření bez načítání textur.
**Okno From photo (`materials/ui/mt_rectify.gd`):** rohy = malý kroužek s křížkem (zvýrazněný při najetí / výběru), zachycení s posunem (bod neskočí pod kurzor), Shift = jemný tah, šipky posunou vybraný roh o 1 px fotky (Shift 10, Tab další roh); zoom kolečkem k kurzoru (do 6400 %), posun pravým / prostředním tlačítkem nebo tahem mimo body, tlačítka − / + / Fit; lupa 8× v protějším rohu pohledu při tažení. **Mřížka vzoru** (Across × Down): perspektivní mřížka přes výřez (homografie), výstup zaokrouhlený na celé pixely na kus, překryv švu se zmenší pod půl kusu. **Tiling:** metoda Cut along details (min-cut po spárách, ostré – výchozí) / Blend edges (měkké), Overlap, Even out lighting (odstraní přechody světla = hlavní příčina viditelného opakování), Anti-repeat v materiálu (zapne Variation › Anti-repeat); náhled výsledku 1 × 1 / 2 × 2 / 3 × 3.
**Ověření:** `tests/materials/rectify_test.gd` (mřížka 6 × 8 = poměr po celých cihlách, šev s mřížkou ~1,0, řez šev zmenší 29,6 → 12,4, zoom, náhled 2 × 2); smoke editoru s 15 materiály 4K: přepnutí na Materials 1,5 s → 0,3 s, náhledy po snímcích, při dalším otevření z cache. Pod lavapipe zůstává ~3 s první snímek náhledu 3D (kompilace shaderů na CPU) – na GPU neověřeno. Nasazeno jako 2026.12.57 (N=73). **Na GitHub nevydáno (čeká na pokyn uživatele).** Neověřeno v GUI.

## ADR-371 Materials: náhledy z generátoru editoru, seznam mazání mimo projekt, okno From photo na obrazovku (2026-12-06)
**Hlášení uživatele (6. 12. 20:29–20:33):** Materials se načítá klidně i minutu, pak okno Load Errors s desítkou „Unable to write to file …\materials\_pending_delete.txt, file in use, locked“; okno From photo úplně rozbité (prázdná plocha, mimo obrazovku); okno se má vejít celé na obrazovku.
**Příčiny:** (1) náhled materiálu bez `<jméno>_textures/albedo.res` (Megascans, fotky) volal `settings_of` = načtení materiálu bez cache se všemi 4K texturami v hlavním vlákně, i rozložení po snímcích (ADR-370) držel editor desítky sekund; (2) `finish_pending` smazal `_pending_delete.txt` a hned ho znovu zapisoval – Windows soubor ve složce projektu po smazání drží (editor ho sleduje), každá zamčená položka hodila chybu; (3) popisek mřížky s automatickým zalomením bez šířky měl při prvním rozvržení výšku stovek řádků → okno ~3500 px, fotka vycentrovaná mimo obrazovku.
**Oprava:** náhledy přes `EditorInterface.get_resource_previewer().queue_resource_preview` (vlákno editoru; zdroj = albedo.res, jinak cesta k albedu z textu .tres, jinak koule s materiálem), výsledek do cache `user://apge_material_thumbs`; seznam mazání v `user://apge_materials_pending_delete.txt` (starý `materials/_pending_delete.txt` se jen přečte a smaže), dokončení mazání a úklid fotek jednou za spuštění a až 1 s po otevření. Okno From photo: popisek s pevnou šířkou, pravý panel v posuvníku, menší minima, `open()` otevře okno nejvýš na 92 % × 88 % plochy obrazovky.
**Ověření:** smoke editoru (15 materiálů 4K): 15 náhledů na pozadí bez dlouhých snímků, starý soubor zmizel, žádné chyby; `tests/materials/rectify_test.gd` při měřítku 1,25 na obrazovce 900 px → okno 1472 × 792. Pod lavapipe dál ~3 s první snímek 3D náhledu (kompilace shaderů na CPU). Nasazeno jako 2026.12.58 (N=74). **Na GitHub nevydáno.** Neověřeno v GUI.

## ADR-372 Pád enginu po exportu z Klay (Landscape náhled), nový generátor hloubky z fotky (2026-12-06)
**Hlášení uživatele (23:29, 23:30):** Klay shodil celý engine při exportu modelu; generátor hloubky v Materials (textury z fotky) funguje napůl a výsledek nevypadá dobře.
**Pád:** log `app_userdata/HorrorPrototype/logs/editor.log` (signal 11). Adresy přeložené přes znovu slinkovaný exe se symboly (stejná `.text`, jen bez `-s`): `SceneTree::queue_delete` ← `APGETerrainEditorPlugin::_update_ghost` ← `forward_3d_gui_input`. Export z Klay → reimport GLB → editor znovu načte scénu → terén i jeho vnitřní náhled (ghost nástroje Place) zmizí, plugin držel holý ukazatel a při dalším pohybu myši ve 3D volal `queue_free` na smazaný objekt. **Oprava (`apge_terrain_editor.{h,cpp}`):** `ghost_id` / `cursor_id` (ObjectID) a `_drop_dead_nodes()` na začátku `forward_3d_gui_input`, `_update_ghost`, `_hide_ghost`, kurzoru štětce.
**Hloubka z fotky (`APGETextureTools::height_from_photo`):** nový postup – log jasu, odečtené osvětlení (velké rozmazání), vážený součet 6 oktávových pásem (rozmazání navazuje přes okraj – dřív bílé okraje), Depth detail řídí jemná pásma; polarita podle šikmosti středního pásma (světlé tenké spáry = bílá malta → otočit). Dřív se znaménko tipovalo podle eroze tříd a u části fotek vyšla hloubka obráceně. Měření proti skutečné výšce ambientCG (1024 px): tašky −0,36 → +0,35, prkna 0,41 → 0,46, omítka −0,45 → +0,54; syntetické cihly se světlou i tmavou maltou +0,94; čas 2,1 s → 0,65 s.
**Ověření:** smoke editoru – export z Klay třikrát za sebou včetně instance GLB ve scéně bez pádu (Linux, lavapipe); měření hloubky skriptem. Nasazeno jako 2026.12.59 (N=75). Neověřeno v GUI na Windows.

## ADR-373 Ikony editoru ve stylu UE (sada z Gemini) (2026-12-07)
**Zadání uživatele (6. 12. 23:41–23:55):** ikony pro nový prohlížeč obsahu a „přegenerovat kompletně všechny ikonky v enginu“ v jednotném stylu (UE 5). Uživatel generoval listy v Gemini podle promptů `docs/APGE_ikony_prompty_Gemini.md` (+ pokračování od 09, 20, 28), mřížka 6 × 6, popisky s názvem pod ikonou.
**Zpracování (cloud):** 37 listů; popisky přečtené OCR (tesseract, celé listy i jednotlivé buňky), fuzzy shoda s 1357 názvy ikon (práh 0,8, min. 4 znaky), listy bez popisků (05, 07) podle pozice, vymyšlené listy Gemini (5 širokých 1408 × 768, „icons_39“) vyřazené. Ořez: okno nad popiskem bez textu, pozadí = převažující barva okraje (panel buňky / pozadí listu), odmíchání okrajů, odříznutí zbytků popisků, kontrola OCR (ikony s textem vyřazené). Výsledek 867 ikon (128 px) v `apge_native/icons_apge/` – `editor/` 761 (stejná jména jako SVG ikony editoru), `tools/` 106 (ikony nástrojů APGE, zatím nezapojené); sada pro prohlížeč obsahu (36) v `apge_native/content_browser/icons/`.
**Zapojení:** `gen_apge_icons.py` → `module/apge_icons_files.gen.h` (PNG 64 px, ~4,5 MB); `module/apge_editor_icons.{h,cpp}` – háček `apge_editor_icons_override` na konci `editor_register_icons` (patch v `apply_apge_native.py`) nahradí ikonu stejného jména obrázkem ve velikosti původní ikony (Lanczos); jen tmavý motiv; volba **Editor Settings › Interface › Theme › APGE Icons** (`interface/theme/apge_icons`, výchozí zapnuto, je v hash ikon → přepnutí znovu vygeneruje ikony).
**Chybí:** listy 14, 15 (Gemini je nevygeneroval) a 28–38 (uživatel generuje) – zbylé ikony zůstávají původní SVG; doplnit opakováním postupu (skripty v cloudu: OCR párování + ořez; manifest `content_browser/icon_sheets_manifest.tsv`).
**Ověření:** Linux editor (xvfb): `MeshInstance3D` = ImageTexture 16 × 16 ze sady APGE, snímek editoru bez chyb. Nasazeno jako 2026.12.60 (N=76). Neověřeno v GUI na Windows (čitelnost ikon v 16 px).

## ADR-374 Vzhled editoru UE5 + spodní lišta jako v UE (2026-12-07)
**Zadání (0:28, odpovědi):** UI enginu modernější a čistší k novým ikonám – styl Unreal Engine 5; změnit barvy, panely, rámečky, zaoblení a spodní lištu jako v UE; původní vzhled nenechávat jako volbu.
**Motiv (`apply_apge_native.py` → `editor_theme_manager.cpp`):** preset „APGE“ = neutrální tmavě šedá `Color(0.098, 0.098, 0.102)`, modrý akcent výběru `Color(0.15, 0.53, 1.0)`, kontrast vrstev 0,2 (ploché panely, jemné rozdíly). Jednorázově vynuceno i u dřívějších nastavení (`interface/theme/apge_ue5_applied`): styl Modern, preset APGE, rozestupy Default.
**Spodní lišta (`module/apge_status_bar.{h,cpp}`, `EditorBottomPanel::get_status_hbox()`):** vedle záložek **Content Drawer** (Ctrl+Mezerník, otevře prohlížeč obsahu) a **Cmd** – příkazový řádek vyhodnotí výraz třídou Expression nad EditorInterface (např. `get_selection().get_selected_nodes()`), výsledek do Output, šipky = historie.
**Ověření:** snímek editoru (Linux, xvfb) – nové barvy, ikony, lišta. Neověřeno v GUI na Windows.

## ADR-375 Prohlížeč obsahu ve stylu UE (Content Browser) (2026-12-07)
**Zadání (6. 12. 23:39–23:40, odpovědi):** nahradit FileSystem; strom složek + mřížka dlaždic, filtry a hledání, kolekce a oblíbené, velikost dlaždic + seznam, statické náhledy modelů a textur; ikony z Gemini.
**Řešení:** `content_browser/ui/cb_browser.gd` (vloženo `gen_content_browser.py` → `module/apge_content_browser_files.gen.h`, rozbalí se do `res://.godot/apge/content_browser/<hash>/`), `module/apge_content_browser.{h,cpp}` = dok „Content“ ve spodním panelu; FileSystem se při prvním spuštění zavře (`apge/content_browser/replaced_filesystem`, jde vrátit v Editor › Editor Docks). Lišta: Add (složka, scéna, skript, materiál), Import (kopie souborů z disku), Save All, zpět / vpřed, drobečková cesta, velikost dlaždic 48–256, dlaždice / seznam, rescan. Vlevo Oblíbené, strom projektu, Kolekce (klik = nová). Vpravo Filters (typy s ikonami), hledání (i v podsložkách), dlaždice s náhledy generátoru editoru, počet položek. Dvojklik otevře (scéna / model → scéna, skript / zdroj → editor). Pravé tlačítko: Open, oblíbené, Add to Collection, Copy Path, Show in File Manager, Rename, Delete (do Koše). Tažení souborů do scény / 3D pohledu (data `files`), přetažení na složku = přesun (+ .import / .uid). Stav ukládán do metadat projektu.
**Ověření:** smoke editoru – dok, navigace (30 položek v materials/Test), hledání `m1` z kořene = 12, snímek. Nasazeno spolu s ADR-374 jako 2026.12.61 (N=77). Neověřeno v GUI na Windows (tažení, přejmenování, mazání, náhledy modelů).

## ADR-376 Prohlížeč obsahu místo FileSystemu natvrdo, Content první, nabídka FileSystemu na pravém tlačítku (2026-12-07)
**Zadání (20:09, 20:11):** FileSystem má zmizet a místo něj jen nový prohlížeč; záložku Content dát úplně na začátek před Output; na pravé tlačítko všechny funkce FileSystemu (Open Scene, New Inherited Scene, Set as Main Scene, Instantiate, Edit Dependencies, View Owners, Create New, Copy Path / Absolute Path / UID, Rename, Duplicate, Move/Duplicate To, Delete, Add to Favorites, Reimport, Open Folder in Terminal, Open in External Program, Show in File Explorer).
**Příčina:** ADR-375 FileSystem jen jednou zavřel; uložené rozložení editoru ho při dalším startu znovu otevřelo.
**Řešení:** `editor_node.cpp` (profil funkcí) vypíná dok FileSystem vždy (`set_dock_enabled(…, false)`) – rozložení ho neotevře a nabídka doků ho nenabízí; háček `apge_after_docks_loaded` na konci `EditorDockManager::load_docks_from_config` → `APGEContentBrowserPlugin::arrange()` (FileSystem vypnutý, Content otevřený a první záložka spodního panelu). FileSystemDock dál existuje skrytý (operace, dialogy). `FileSystemDock::apge_fill_popup / apge_file_option / apge_rename / apge_move / apge_rename_option` (patch) + třída `APGEFileMenu` (statické metody pro GDScript): prohlížeč staví nabídku přímo z FileSystemu (stejné položky, dialogy, podnabídky Create New / Convert to), přidá Add to Collection; Rename přes vlastní dialog jména (strom FileSystemu je skrytý) se stejnou opravou závislostí; přetažení na složku = přesun FileSystemu (závislosti, cesty v projektu, oblíbené). Zkratky FileSystemu (F2, Delete, Ctrl+D, Ctrl+Shift+C…) fungují v prohlížeči přes `activate_item_by_event`. Oblíbené = oblíbené editoru.
**Ověření:** smoke editoru s rozložením, kde je FileSystem otevřený: FileSystem skrytý, záložky [Content, Output, Debugger, Audio, Animation, Shader Editor], nabídka souboru i scény shodná s FileSystemem, rename + přesun + návrat OK. Nasazeno jako 2026.12.62 (N=78). Neověřeno v GUI na Windows.

## ADR-377 Pixel Studio jako Aseprite: výběr (mravenci bez výplně, úchyty), inkoust Shading, pozadí plátna (2026-12-07)
**Zadání (21:20–21:23):** zvýraznění výběru bez bílé průhledné vrstvy jako v Aseprite; inkoust Shading jako v Aseprite; pozadí jako v Aseprite (uživatel přiložil snímky z Aseprite).
**Výběr (`pixel/ui/px_canvas.gd`):** výplň výběru zrušena; obrys = bílá čára 1 px s černými úseky 4 px (podle x + y na obrazovce, navazuje přes rohy), posun o 1 px každých 100 ms (`_process`, jen s výběrem); u Marquee / Lasso / Wand / Move 8 úchytů (bílý čtverec 7 px s černým okrajem) kolem výběru (`_sel_box`).
**Pozadí:** kolem plátna `#655761`, šachovnice průhlednosti `#808080` / `#c0c0c0` po 16 × 16 pixelech spritu (zvětšuje se se zoomem), černý rámeček plátna 1 px.
**Shading (`px_tools.gd` `ink = "shading"`, `shade_ramp`, `_ramp_index`):** pixel s barvou z rampy posune levé tlačítko o odstín dál, pravé zpět (na koncích zůstane), ostatní pixely beze změny; počítá se ze stavu před tahem → jeden tah posune pixel jen jednou; prázdná rampa = celá paleta v pořadí; funguje i u indexovaného spritu. Rampa: Shift+klik v paletě = rozsah od barvy popředí (tečkovaný rámeček, inkoust se přepne na Shading); v liště nástroje pruh rampy. Ink nabídka Simple / Copy / Shading (indexovaný Simple / Shading).
**Ověření:** `tests/pixel/shading_test.gd` (7 kontrol), `tests/pixel/ants_shot.gd` (obrys se posouvá, úchyty, snímek s pozadím), testy core / outline / select / ui OK. Nasazeno jako 2026.12.63 (N=79). Neověřeno v GUI na Windows.

## ADR-378 Pixel Studio: šachovnice průhlednosti podle zoomu (2026-12-07)
**Zadání (22:10, odpověď):** šachovnice průhlednosti – při přiblížení jednotlivé pixely, při oddalování se slučují do větších celků.
**Řešení (`pixel/ui/px_canvas.gd`):** velikost čtverce v pixelech spritu = nejmenší mocnina dvou (1, 2, 4, 8 … 256), při které má čtverec na obrazovce aspoň 8 px (`CHECKER_MIN_SCREEN`); čtverce vždy sedí na hranách pixelů. Barvy #808080 / #c0c0c0 a pozadí #655761 z ADR-377 beze změny.
**Ověření:** `tests/pixel/checker_shot.gd` – zoom 16× = čtverec 1 pixel, zoom 2× = čtverec 4 pixely (8 px na obrazovce). Nasazeno jako 2026.12.64 (N=80). Neověřeno v GUI na Windows.

## ADR-379 Pixel Studio jako Aseprite – fáze 1: transformace a úpravy (2026-12-07)
**Zadání (22:15, odpovědi):** „přidej veškeré funkce Aseprite, aby programy byly prakticky identické co se funkčnosti týče“; pořadí: transformace a úpravy → nástroje a inkousty → tilemapy a slices; klávesové zkratky přesně jako Aseprite (+ vlastní). Vrstvy a timeline zatím nevybrány.
**Transformace (`px_tools.gd` `begin_transform` / `drag_transform_scale` / `drag_transform_rotate` / `end_transform` / `cancel_transform`, `px_canvas.gd` úchyty):** tažení 8 úchytů výběru = změna velikosti (Shift u rohů zachová poměr, přetažení přes protější stranu = překlopení); tažení kousek za rohem (do 22 px) = otáčení (Shift po 15°); kurzory podle úchytu; Esc zruší. Otočení a velikost algoritmem RotSprite (`core/px_fx.gd` `rotsprite`: 3× Scale2x + nejbližší soused – žádné nové barvy, čisté diagonály); funguje pro RGBA i indexované, bez výběru na celou vrstvu. Edit › Rotate 180° / 90° CW / 90° CCW (přesně, bez RotSprite).
**Úpravy (`core/px_fx.gd`, Edit, živý náhled na plátně, OK s undo, Cancel vrátí, jen ve výběru; indexované → nejbližší barva palety):** Paste in Place (Ctrl+Shift+V), Replace Color… (Shift+R; od / do / tolerance), Invert Color (Ctrl+I), Hue/Saturation… (Ctrl+U), Brightness/Contrast…, Color Curve… (Ctrl+M; černý / bílý bod, gama, kanál), Despeckle (Median Filter)…, Convolution Matrix… (Blur, Box blur, Sharpen, Emboss, Edge detect); Outline beze změny.
**Ověření:** `tests/pixel/transform_fx_test.gd` (17 kontrol), ostatní testy Pixel Studia OK, vizuální kontrola RotSprite 30° / 45°. Nasazeno jako 2026.12.65 (N=81). Neověřeno v GUI na Windows. **Další fáze:** nástroje a inkousty, tilemapy a slices, zkratky Aseprite.

## ADR-380 Pixel Studio jako Aseprite – fáze 2: nástroje a inkousty (2026-12-07)
**Inkousty (`px_tools.gd` `_write`, nabídka Ink v pořadí Aseprite):** Simple Ink, **Alpha Compositing** (vždy skládá, průhledná barva nemaže), Copy Alpha + Color, **Lock Alpha** (barví jen neprůhledné pixely, jejich průhlednost zůstane), Shading. U indexovaných Simple / Shading.
**Nástroje (lišta, ikony `icons/PxBlur|PxJumble|PxCurve|PxPolygon|PxText|PxBrushCustom.svg`):** **Blur** (R; průměr 3 × 3 vážený průhledností pod štětcem), **Jumble** (prohazuje sousední pixely), **Curve** (Shift+L; jako Aseprite: tah = úsečka, 2. a 3. tah = řídicí body kubické Bézierovy křivky, pak se nakreslí štětcem; Esc zruší), **Polygon** (Shift+D; klikání vrcholů, klik na první bod / dvojklik / Enter vyplní polygon i s obrysem), **Text** (T; klik → dialog text / velikost / vyhlazení, písmo editoru bez vyhlazení vykreslené barvou popředí → plovoucí výběr, přepne na Move). Náhled křivky a polygonu i bez stisknutého tlačítka (`tools.hover`).
**Vlastní štětec:** Edit › New Brush (Ctrl+B) z výběru (ořízne průhledné okolí); tužka otiskuje štětec jeho barvami (pravé tlačítko = barvou pozadí), náhled tvaru u kurzoru; v liště „Custom brush ✕“ vrací kruh / čtverec.
**Ověření:** `tests/pixel/tools2_test.gd` (10 kontrol), `tests/pixel/text_test.gd` (81 ostrých pixelů barvy popředí), všechny testy Pixel Studia OK, snímek lišty. Nasazeno jako 2026.12.66 (N=82). Neověřeno v GUI na Windows. **Další fáze:** tilemapy a slices, zkratky Aseprite.
## ADR-381 Pixel Studio jako Aseprite – fáze 3: tilemapy, slices, Tiled mode, Preview, import sprite sheetu (2026-12-07)
**Tilemap vrstvy (`px_sprite.gd`):** Layer › New Tilemap Layer… (název, velikost dlaždice). Vrstva má `tileset` {name, tile, tiles: [Image], dlaždice 0 = prázdná} a `tiles` {snímek: PackedInt32Array mřížky přes celé plátno}; cel je vykreslení dlaždic. **Režim Pixels** (výchozí): tah se po skončení promítne do dlaždic (`tilemap_sync`) – úprava použité dlaždice se projeví ve všech jejích kopiích (i v jiných snímcích), do prázdné buňky vznikne nová nebo shodná existující dlaždice, vymazaná buňka = 0. **Režim Tiles** (přepínač Pixels / Tiles v panelu Tileset nebo Tab): tužka razítkuje vybranou dlaždici, guma / pravé tlačítko = 0, kapátko vybere dlaždici, kbelík vyplní souvislé buňky. Panel Tileset pod vrstvami (náhledy dlaždic, klik = výběr a režim Tiles). Plátno kreslí mřížku dlaždic aktivní tilemapy a buňku pod kurzorem. Změny velikosti, plátna, otočení, převrácení, snímků a barevného režimu přepočítají mřížku z pixelů (`retile`, existující dlaždice mají přednost). Undo tahu do tilemapy ukládá celý snímek spritu.
**Slices:** nástroj Slice (C, ikona `PxSlice.svg`): tažení vytvoří slice, tažení slice ho posune, dvojklik otevře vlastnosti (název, obdélník, 9-slice střed, pivot, barva), Del smaže. Plátno kreslí obrys v barvě slice, název, čárkovaný střed 9-slice a pivot (View › Slices přepíná). Export Spritesheet JSON obsahuje `meta.slices` ve formátu Aseprite.
**.aseprite:** čtení i zápis tilesetů (chunk 0x2023, příznaky 2|4), tilemap vrstev (typ 2 + index tilesetu), celů tilemapy (typ 3, 32 bitů/dlaždici, zlib), slices (0x2022, první klíč, 9-slice, pivot) a barvy slice (user data 0x2020).
**Tiled mode:** View › Tiled Mode (None / Both / X / Y): kreslení přes okraj pokračuje na protější straně (`tools.wrap_point`), plátno sprite opakuje kolem.
**Preview (F7):** samostatné okno přehrává tag aktuálního snímku (jinak celou animaci) podle délek snímků; Pause ukazuje aktuální snímek.
**Import Sprite Sheet:** File › Import Sprite Sheet… → obrázek, typ (po řádcích / sloupcích), velikost snímku, odsazení, mezery, částečné buňky → nový sprite se snímky (prázdné buňky na konci se vynechají, paleta z použitých barev).
**Ověření:** `tests/pixel/tilemap_test.gd` (17 kontrol: Pixels / Tiles, sdílená dlaždice, guma, kapátko, kbelík, Tiled mode, slice tažení / posun, uložení a načtení tilemapy i slices, retile, undo, import sheetu), snímek `tilemap_shot.gd`, všechny testy Pixel Studia OK. Neověřeno v GUI na Windows. **Další fáze:** klávesové zkratky přesně jako Aseprite + okno vlastních zkratek.

## ADR-382 Pixel Studio – nové ikony z Gemini (2026-12-08)
Uživatel vygeneroval v Gemini dva listy 6 × 6 (prompt: pixel-art na mřížce 16 × 16, paleta Pixel Studia #e0e0e0 / #4ab5c4, popisek pod ikonou). Rozřezání: buňky 1/6 listu, horních ~80 % buňky (bez popisku), pozadí listu → alfa podle vzdálenosti barvy, odečtení pozadí z poloprůhledných okrajů, ořez, čtverec s okrajem 4 %, 64 × 64 PNG vložené jako data URI do SVG 16 × 16 (`pixel/icons/*.svg`, `_icon()` je načítá beze změny; ThorVG v enginu vložené PNG umí). Nahrazeno 67 ikon (logo, maskot a ilustrace domovské obrazovky beze změny) + 5 nových: `PxTilemapLayer` (tlačítko nové tilemap vrstvy v hlavičce Layers), `PxTilesMode` / tužka u přepínače Pixels / Tiles, `PxTiledMode` (přepínač Tiled mode v liště voleb), `PxPreview` (tlačítko Preview na timeline), `PxImportSheet` (připraveno). Staré SVG zůstaly jen v cloudu (`/home/claude/pxicons/old`). Ověření: snímek obrazovky, testy UI a tilemap OK. Nasazeno jako 2026.12.68 (N=84). Neověřeno v GUI na Windows.

## ADR-383 Pixel Studio – čistší rozložení (2026-12-08)
Na přání uživatele („umístění nástrojů a lišty, víc clean a úhledné“, design na Claudovi): **vlevo úzký pruh nástrojů** v jednom sloupci (tlačítka 42 px, ikony 2×), příbuzné nástroje sdílí jedno tlačítko jako v Aseprite (`TOOL_SLOTS`: výběry, tužka / sprej, blur / jumble, kbelík / přechod, čára / křivka, obdélník / elipsa, kontura / polygon) – trojúhelníček v rohu, pravé tlačítko nebo podržení 0,4 s otevře nabídku skupiny, tlačítko ukazuje naposledy zvolený nástroj; zkratky beze změny. Zrcadlení jen v liště voleb. **Barvy přesunuty vpravo** nad vrstvy (sekce COLOR: popředí / pozadí, paleta, výběr barvy; pod ní LAYERS a TILESET ve VSplitContaineru), plátno má celou šířku mezi pruhy. Sjednocené pozadí panelů a lišt `#1f2629` s tenkými linkami, horní lišta tmavší `#181d1f`, nadpisy sekcí malými šedými verzálkami, ikona nástroje v liště voleb. Menší minimální výšky – vše se vejde i do 1280 × 720. Ověření: snímky 1280 × 720 a 1920 × 1080, testy UI, tilemap, nástrojů a výběru OK. Nasazeno jako 2026.12.69 (N=85). Neověřeno v GUI na Windows.

## ADR-384 Pixel Studio – pixel-art vzhled celého UI + písmo Minecraft (2026-12-08)
Podle sady prvků UI z Gemini (Panel, BarTop, Separator, SectionHeader, ButtonNormal / Hover / Pressed / Primary, InputField, Dropdown, Checkbox, Slider, ScrollBar, Tab, Tooltip, PopupMenu; barvy odečtené z listu). Dílky se nevyřezávají z JPEG, ale generují po pixelech (`pixel/ui/px_ui_theme.gd`): obraz 10 × 10 – obrys #0e1819 se zkosenými rohy, světlá horní / levá hrana, dvojitý stín dole (raised), u stisknutých a polí obráceně (inset), zvětšení nejbližším sousedem o P = max(2, round(2 × měřítko editoru)) → StyleBoxTexture s 9-slice okraji. `PxUiTheme.build()` = Theme na celé obrazovce Pixel Studia (dědí ho dialogy, nabídky, tooltipy, domovská obrazovka): tlačítka, MenuButton, OptionButton (pixelová šipka), CheckBox (pixelové zaškrtnutí), LineEdit / SpinBox, PopupMenu, PopupPanel, tooltip, dialogy, posuvníky, scrollbary, oddělovače. `_style()` používá stejné dílky (nástroje / ikony bez rámu, při najetí raised, zapnuté vmáčknuté tyrkysové; Export světle tyrkysový). Pruh nástrojů, pravý panel a domovská obrazovka (karty) jako raised panely, lišty ploché tmavé s pixelovou linkou, nadpisy sekcí v inset proužku, vybraná vrstva vmáčknutá tyrkysová.
**Písmo:** Minecraft.ttf od uživatele (CraftronGaming; `pixel/fonts/`, packer `gen_pixel.py` nově bere i .ttf) – FontFile bez vyhlazení, hintingu a subpixelů, velikost vždy násobek 16 px (1 pixel písma = 1 px), chybějící znaky (×, –, ↔ …) z výchozího písma. Karty spritů: název, cesta a meta zkrácené výpustkou (`clip_text`), meta „16×16 · 3 frames · idx“.
**Ikony šablon** PxTpl16 / 32 / 64 / 128 na přání uživatele: bílá kartička s tmavým obrysem a číslem velikosti písmem Minecraft, vycentrované, vektorové pixely na mřížce 32 × 32 (ostré); na domovské obrazovce 32 px zvětšené nejbližším sousedem na 64 px. Ostatní ikony z Gemini beze změny (pokus o převod na mřížku 32 × 32 uživatel zamítl – „rozbilo ikony“).
Licence písma: od uživatele, freeware CraftronGaming – před vydáním na GitHub ověřit podmínky. Ověření: snímky editoru, nabídky, dialogu a domovské obrazovky (1920 × 1080), testy Pixel Studia OK. Nasazeno jako 2026.12.70 (N=86). Neověřeno v GUI na Windows.

## ADR-385 Prvky UI enginu podle sady z Gemini (2026-12-08)
Uživatel: předělat UI enginu podle vygenerovaných prvků (sada 5 × 5 ve stylu UE5 + návrhy správce projektů, okna Tools a editoru); rozsah „vzhled i rozložení“, ve správci záložky Projects + Templates. Vzhled: `apge_kit_styles()` v `editor_theme_manager.cpp` po vytvoření motivu Modern přepíše styly – tlačítka (#2f2f32, obrys #3c3c40, poloměr 4, hover #3a3a3e, stisknuté #27272a), pole LineEdit / TextEdit (#141415, obrys, při zaměření modrý okraj akcentu), plně modrý výběr s bílým textem v Tree / ItemList a řádek pod kurzorem v PopupMenu, panel nabídek a tooltipu #242426 s obrysem a stínem, vybraná záložka TabBar / TabContainer s modrou linkou dole, tenké zaoblené posuvníky, ProgressBar. Hlavní editor rozložením návrhu už odpovídá. Ověření: snímek editoru (výběr, záložky, pole). Vydáno na GitHub jako 2026.12.71. Neověřeno v GUI na Windows.

## ADR-386 Okno Tools Library podle návrhu z Gemini (2026-12-08)
`tools_hub/ui/th_screen.gd` přepsán: hlavička (logo, „Tools Library“, hledání, řazení, mřížka / seznam), vlevo kategorie s počty (All Tools, Favorites, World Building, Modeling, 2D & Pixel Art, Assets & Materials, Gameplay, Effects, UI, Experimental) a dole aktualizace enginu (Check for updates), v obsahu řada RECENT TOOLS (až 5 použitých, „Last used: …“) a karty nástrojů (čtvercový výřez ilustrace z obálky, název, popis na 2 řádky, odznaky BETA = experimentální, NEW = ještě nepoužitý, hvězdička oblíbených – kreslená tvarem, ukládá se do Editor Settings `apge/tools/favorites`), najetí = modrý okraj; seznam = řádky s časem použití. Stavový řádek dole (filtr, počet nástrojů, projekt). Měření času v nástrojích beze změny. Test `tests/tools_hub/tools_hub_test.gd` (18 kontrol) OK. Vydáno na GitHub jako 2026.12.71. Neověřeno v GUI na Windows. **Další:** správce projektů podle návrhu (ADR-387).

## ADR-387 Správce projektů podle návrhu z Gemini (2026-12-08)
Patche `apply_apge_native.py` (project_list / project_manager): projekty jako karty 280 px v mřížce (HFlowContainer místo VBox; `ProjectListItemControl` je VBox – tmavý náhled s ikonou 96 px a hvězdičkou, název s výpustkou, cesta s tlačítkem složky, poslední úprava + verze, štítky; obrys modře při najetí, výběr silnějším obrysem). Vlevo modré „New Project“, Import + Scan, filtry All Projects / Recent (řazení podle úpravy) / Favorites (`ProjectList::apge_favorites_only`), dole verze APGE. Vpravo (300 px) detail vybraného projektu (ikona, název, cesta, engine, poslední úprava, hlavní scéna, štítky, popis) nad tlačítky Edit (modře) / Run / Rename / Duplicate / Manage Tags / Remove. Záložky nahoře Projects + Templates (Asset Store skrytý, volba uživatele); Templates = karty Empty 3D (Forward+), Empty 2D (Compatibility), Mobile 3D (Mobile), Web / Low-end (Compatibility) → dialog nového projektu s předvybraným rendererem. Ověření: snímek správce (Linux build); detail po výběru projektu neověřen v GUI. Vydáno jako 2026.12.72.

## ADR-388 Oprava smyčky aktualizace (2026-12-08)
Uživatel: Update Now stáhl a nainstaloval novou verzi, ale po restartu engine hlásil starou (4× dokola). Příčina: nový APGE.exe se vyměnil (přejmenování), ale `apge_version.txt` se přepsat nepodařilo (soubor vytvořený jiným účtem / nástrojem). Oprava: updatery (C++ `apge_updater.cpp` i GDScript `th_updater.gd`) zapisují ostatní soubory přes `.new` + smazání / přejmenování; verze vydání je navíc zabudovaná do exe (`module/apge_release_version.gen.h`, ProjectSettings meta `apge_release_version`) a platí, je-li novější než soubor. Postup vydání: před buildem nastavit číslo v `apge_release_version.gen.h` (RELEASING.md). Na PC soubor s verzí ručně opraven na 2026.12.71. Vydáno jako 2026.12.72.

## ADR-389 Nové logo APGE, splash, ikony nástrojů a šablon, verze APGE v liště (2026-12-08)
Logo z Gemini podle zadání uživatele (modré geometrické „A“, v jeho výřezu skrytý list konopí jako easter egg; varianty AppIcon, LogoMark, LogoHorizontal, LogoWhite) a splash (logo vlevo, low-poly krajina vpravo, „Version 2026.12“). Výroba (`/home/claude/logo/make.py`): odečtení pozadí listu (list v „A“ zůstává průhledný výřez), `brand/`: `app_icon.png` (128 px, zaoblený čtverec #1b1b1f + značka), `apge_icon.ico` (16–256 px, exe i instalátor), `Godot.svg` / `GodotMonochrome.svg` (značka, bílá), `Logo.svg` (About, 199 × 69), `TitleBarLogo.svg` (záhlaví správce, 69 × 24) – PNG vložené v SVG; `splash.png` 1920 × 1080 → `main/splash.png` (`apply_apge_brand.py` nově kopíruje splash). Pozor: `apply_apge_brand.py` po kopírování souborů skončí chybou na už upraveném motivu – potom znovu spustit `apply_apge_native.py` (obnoví soubory z `.apge_orig`); ikona exe se přeloží jen po smazání `bin/obj/platform/windows/godot_res*.o`.
Ikony nástrojů z Gemini (list 5 × 4: 13 nástrojů, 4 šablony, ToolsLibrary, AddTool, UpdateEngine): `tools_hub/icons/tool_<id>.png` (256 px, packer bere i .png) – karty, řada Recent, seznam, logo hlavičky, ikona Check for updates; obálka zůstává jako záloha. Šablony ve správci: `icons/ApgeTpl*.svg` (64 px, PNG v SVG) – ostré. `EditorVersionButton` ukazuje „APGE <verze vydání>“ (editor i správce), tlačítko Donate ve správci skryté. Ověřeno snímky (Linux build). Vydáno jako 2026.12.73. Neověřeno v GUI na Windows.

## ADR-390 Hra v samostatném okně jako v Godotu (2026-12-08)
Uživatel: hra se má spouštět v samostatném okně mimo engine. Výchozí hodnota `run/window_placement/game_embed_mode = -1` platila od ADR-306, ale u uživatele zůstala uložená starší hodnota (vložení do karty Game). `game_view_plugin.cpp` (NOTIFICATION_READY) teď jednou nastaví -1 a uloží značku `run/window_placement/apge_separate_window_applied`; u režimu „podle projektu“ je výchozí `embed_on_play = false`. Vložení jde znovu zapnout v Editor Settings › Run › Window Placement › Game Embed Mode. Vydáno jako 2026.12.74. Neověřeno v GUI.

## ADR-391 APGE Paint – fáze P1 (kreslení ve stylu Krity) + vlastní štětce (2026-12-08)
Podle `docs/NAVRH_Paint.md` (schváleno uživatelem zasláním grafiky z Gemini: návrh obrazovky, logo / ikona / obálky, 36 ikon nástrojů, 25 náhledů štětců – rozřezáno do `paint/icons/Pt*.png`, `paint/brushes/*.png`, `paint/art/`). Zdroj `apge_native/paint/` (GDScript), packer `gen_paint.py` (bere i .png / .jpg) → `module/apge_paint_files.gen.h`, plugin **`module/apge_paint_studio_editor.{h,cpp}`** (třída `APGEPaintStudioEditorPlugin`, karta „Paint“, rozbalení do `res://.godot/apge/paint/<hash>/`). Pozor: `apge_paint_editor.{h,cpp}` je jiný, starší plugin – štětec APGE Cloth / Hair (ADR-231); při vzniku Paint byl omylem přepsán a obnoven z PC.
Jádro: `core/pt_layer.gd` – vrstva = SubViewport plátna, kreslení na GPU (CLEAR_MODE_NEVER, fronta operací: otisky barvy shader blend_premul_alpha, guma blend_mul na alfu, vložení obrázku blend_disabled), barvy předem vynásobené alfou, uzly drží textury do dalšího překreslení. `core/pt_document.gd` – rozměr do 8192, papír, vrstvy, převod na přímou alfu a skládání na GPU (pomocný SubViewport), OpenRaster .ora (stack.xml, data/*.png, mergedimage.png, miniatura), export PNG / JPG / WebP, načtení obrázků. `core/pt_brush.gd` – kulatý otisk podle tvrdosti, rozestup (měkké hustěji), tlak → velikost / krytí, tok, vlastní tvar z obrázku (`tip_from_image`: tmavé = barví). `ui/pt_canvas.gd` – posun, zoom, otočení, zrcadlení pohledu, tahy s tlakem pera (pen_inverted = guma), kapátko, Zpět / Znovu (snímky vrstvy, limit 600 MB). `ui/pt_screen.gd` – rozložení jako Krita (menu, volby štětce, nástroje vlevo, Barvy / Štětce / Vrstvy vpravo, stav), domovská obrazovka (předvolby Concept / Texture / Sprite / UI, vlastní rozměr, nedávné), 7 předvoleb štětců, **vlastní štětce** (+ → uložit aktuální jako předvolbu / nový štětec z obrázku / smazat; ukládá se do `<editor config>/apge_paint_brushes/brushes.json` + tip_*.png – sdílené mezi projekty), zkratky jako Krita. Tools Library: záznam `paint` (kategorie 2D), ikona a obálky.
Ověření: `tests/paint/paint_p1_test.gd` (15 kontrol: tah, tlak, guma, Zpět / Znovu, kapátko, vrstvy, .ora uložit / načíst, složený obraz, export PNG, vlastní štětec z obrázku), snímek karty Paint v editoru, test Tools OK. Vydáno jako 2026.12.75. Neověřeno v GUI na Windows (tlak pera z tabletu neověřen).


## ADR-392 APGE Paint – fáze P2: engine štětců, 25 předvoleb, rozmazávání, stabilizace, editor štětců (2026-12-08)
Podle `docs/NAVRH_Paint.md` (fáze P2; zadání uživatele 8. 12. 3:00 „udělej ještě fázi P2, nové ikony jsou ve složce“).
- **Vrstva** (`core/pt_layer.gd`): fronta operací se skládá do „běhů“ stejného druhu a parametrů, každý běh kreslí uzel
  z poolu v pořadí → pořadí operací se zachová. Otisk = jednotkový čtverec s transformací (střed, úhel, šířka × výška).
  Druhy: `paint`, `add` (záře, čisté sčítání), `erase`, `replace`, `mix_mul` + `mix_add` (rozmazání / blur:
  D·(1−a) + s·a ve dvou průchodech, protože Godot nemá oddělené míchání barvy a alfy). Zrno papíru (buněčný šum 256 px,
  opakovatelný) ve světových souřadnicích vrstvy. **Dithering** ±½ úrovně 8 bitů (hash z FRAGCOORD + náhodný posun
  otisku ≤ 0,01 px) místo 16bitových vrstev: `use_hdr_2d` by přepnul vrstvu do lineárního prostoru (jiné míchání
  i čtení pixelů) – test: 400 otisků s krytím 0,1 % dá ~0,33–0,40 místo 0. **Oprava gumy z P1:** guma násobila jen
  alfu, u premultiplied barev musí i barvu (jinak zůstával barevný „duch“).
- **Štětec** (`core/pt_brush.gd`): enginy pixel / smudge / blur, prolnutí normal / add; 12 procedurálních tvarů
  (round, square, chalk, charcoal, bristle, grass, leaf, cloud, stone, noise, splatter, hatch), poměr stran, úhel,
  otáčení podle tahu, náhodný úhel / velikost / krytí, rozptyl kolmo k tahu, zrno, délka rozmazání (barva se bere
  ze snímku vrstvy na začátku tahu, z místa o smudge_length · size · 3 px zpět po stopě tahu), color rate, tlak →
  velikost / krytí / tok, křivka tlaku (tlak^gamma). Nastavení = slovník `to_dict` / `from_dict` (předvolby i vlastní
  štětce; staré klíče P1 psize / popacity fungují). Import štětců GIMP `.gbr` (v1 / v2, šedotónové i RGBA).
- **Stabilizace** (`core/pt_stabilizer.gd`): None, Basic, Weighted, Stabilizer (lano, délka nezávislá na zoomu),
  dotažení do posledního bodu na konci tahu. V liště voleb (Smoothing + síla).
- **25 předvoleb** podle náhledů z Gemini (`PRESETS` v `ui/pt_screen.gd`, výchozí Round Brush = `DEFAULT_PRESET`).
- **Editor štětců** (`ui/pt_brush_editor.gd`, F5 nebo ikona štětce v liště): všechna nastavení, živý náhled tahu
  (esovka s tlakem; smudge / blur přes barevné pruhy, záře na tmavém), „Save as custom brush…“.
- **Ikony:** 36 nových ikon z Gemini (`PtFilter*`, `PtLayerVector…`, `PtAssist*`, `PtAnim*`, `PtHistory`, `PtPalette`…)
  rozřezány do `paint/icons/` pro další fáze (P3–P12), zatím nezapojené.
Ověření: `tests/paint/paint_p2_test.gd` (19 kontrol: rozestup, křivka tlaku, poměr + otáčení, rozptyl se seedem,
slovník, tvary, 25 předvoleb s náhledy, plochý štětec, guma premultiplied, smudge, blur, dithering, záře, lano,
dotažení, vážený průměr, .gbr, editor otevře + mění štětec) + P1 test (15) prošly; ukázka všech předvoleb
`docs/images/paint-brushes.png`. Neověřeno v GUI na Windows (tablet, výkon smudge u velkých pláten).
Odloženo do P9: režim wash (strop krytí v tahu), Color Smudge v režimu dulling, import .abr / .kpp, štítky štětců.
Vydáno jako 2026.12.76 (jen GitHub).

## ADR-393 APGE Paint – fáze P3: vrstvy (režimy prolnutí, skupiny, masky, ořez, zámek alfy, výplň) + opravy okna a nových vrstev (2026-12-08)
Podle `docs/NAVRH_Paint.md` (P3; zadání uživatele „pokračuj“ 8. 12. 3:17). Během práce nahlásil uživatel rozbité okno
Paint ve 2026.12.76 (screenshot 3:22) – opraveno v tomtéž vydání.
- **Skládání** (`core/pt_compositor.gd`): SubViewport, který složí sourozence odspodu; každá položka čte dosud složený
  obraz přes `hint_screen_texture` (před každou BackBufferCopy) a zapíše výsledek (blend_disabled, premultiplied).
  18 režimů W3C: Normal, Multiply, Screen, Overlay, Darken, Lighten, Color Dodge, Color Burn, Hard Light, Soft Light,
  Difference, Exclusion, Add, Subtract, Hue, Saturation, Color, Luminosity (ORA `svg:*`, Subtract `krita:subtract`).
  Krytí, maska (r premultiplied = viditelnost), ořez (alfa nejbližší neořezové vrstvy pod ní, jako PSD), výplň.
  První položka nečte záložní buffer (backdrop = průhledno).
- **Engine (Godot) – ADR-393:** `TextureStorage::render_target_copy_to_back_buffer` nastavoval alfu zálohy vždy na 1 →
  ve skupině byla průhledná místa neprůhledně černá. Patch v `apply_apge_native.py`: alfa na 1 jen u neprůhledných
  render targetů (`!rt->is_transparent`). Hra (neprůhledný viewport) beze změny.
- **Dokument** (`core/pt_document.gd`): plochý seznam `layers` (odspodu), skupina = PtLayer `kind = "group"`, potomci
  (`layer.group`) leží souvisle pod ní (blok). Compositor pro kořen (s papírem) a pro každou skupinu (izolované
  skládání; pass-through zatím ne). Přeskládá se 4 snímky po změně (`touch`, signál `painted` z vrstev; pořadí
  SubViewportů Godot nezaručuje). Operace: `add_group` (Ctrl+G obalí aktivní), `add_fill`, `duplicate_layer` (i skupiny),
  `add_mask` / `remove_mask` / `edit_mask`, `move_up` / `move_down` (jako Krita: do skupiny / ven ze skupiny),
  `merge_down`, `flatten`, `remove_layer` (skupina i s potomky). `paint_target()` = maska nebo vrstva.
  ORA: skupiny jako vnořené `<stack>`, `composite-op`, atributy `apge-clip`, `apge-alpha-lock`, `apge-fill`,
  `apge-mask` (PNG masky), `apge-collapsed`.
- **Plátno:** kreslí složený obraz (`doc.composite_texture()`); do masky kreslí šedí (bílá = vidět); **zámek alfy**
  (`lock_dab`: rgb·(1−a) + barva·a·alfa ze snímku na začátku tahu; guma se zamčenou alfou nic nedělá); na skupinu
  a výplň se kreslit nedá (hláška).
- **UI panel vrstev:** režim prolnutí, zámek alfy, ořez, barva výplně, krytí; řádky s odsazením podle hloubky,
  sbalení skupiny, oko, náhled vrstvy a masky (klik na masku = kreslit do masky), značky režimu / zámku / ořezu;
  lišta: nová vrstva, skupina, výplň, maska, duplikovat, sloučit dolů, nahoru / dolů, smazat. Menu Layer rozšířeno.
  Zkratky jako Krita: Ctrl+G, Ctrl+J, Ctrl+E sloučit dolů, Ctrl+Shift+E zploštit, Ctrl+PgUp / PgDn; **export se
  přesunul na Ctrl+Alt+E**.
- **Oprava okna (hlášeno 3:22):** lišta voleb štětce (od P2 širší) roztáhla celou obrazovku Paint a pravý panel
  zmizel mimo okno. Lišta je teď ve ScrollContaineru (posun do strany), pravý panel se posouvá svisle, výběr barev
  bez posuvníků RGB (zůstává kolo + hex). Test kontroluje, že se vše vejde do okna 1152 × 648.
- **Oprava nových vrstev:** `PtLayer._render` přepínal na CLEAR_MODE_NEVER hned; když se do nové vrstvy kreslilo ve
  stejném snímku, kdy vznikla, nikdy se nevymazala (na GPU uživatele mohla obsahovat smetí z paměti). Teď zůstává
  CLEAR_MODE_ONCE z `_init` (RenderingServer ho po prvním vykreslení sám přepne).
Ověření: `tests/paint/paint_p3_test.gd` (29 kontrol: 10 režimů proti výpočtu W3C na CPU, Luminosity, krytí, maska
a kreslení do masky, ořez, zámek alfy, skupina – obalení, vložení, multiply uvnitř, krytí, posun do / ze skupiny,
výplň, duplikace a smazání skupiny, .ora tam a zpět se vším, sloučit dolů, zploštit, průhledná místa ve skupině,
nová vrstva + okamžitý tah, rozložení okna) + P1 (15) + P2 (19) prošly. Neověřeno v GUI na Windows.
Odloženo: pass-through skupin, vrstvové styly, filtrové / klonové / souborové vrstvy (P10), Zpět / Znovu pro
strukturu vrstev (zatím jen pixely), náhledy vrstev se aktualizují živě.
Vydáno jako 2026.12.77 (jen GitHub).

## ADR-394: APGE Paint fáze P4 – výběry a transformace (2026-12-08)

**Zadání:** pokračovat podle `docs/NAVRH_Paint.md` (P4: výběry, transformace, ořez a změna velikosti plátna, sekce 4b).
**Výběr** = maska v GPU vrstvě dokumentu (`PtDocument.selection`, PtLayer mimo seznam vrstev; bílá = vybráno, měkký okraj
= částečně). Nový `core/pt_select.gd`: tvar se vykreslí do pomocné vrstvy (mnohoúhelník, vyhlazení hran = 4 posunuté
průchody), volitelně prolnutí (Gauss) a kombinace s výběrem podle režimu – nahradit / přidat (Shift) / ubrat (Alt) /
průnik (Shift+Alt). Nástroje: obdélník (R), elipsa (J), laso (L), mnohoúhelník (Y; dvojklik / Enter / klik na první
bod), kouzelná hůlka (W; podobnost barvy na GPU, souvislá oblast řádkovým vyplňováním na CPU), podle barvy (celý obraz);
tolerance, vzorek z vrstvy / ze všech vrstev, prolnutí, vyhlazení. Menu **Select**: vše (Ctrl+A), zrušit (Ctrl+Shift+A,
Ctrl+D, klik bez tažení), inverze (Ctrl+I), podle alfy vrstvy, zvětšit / zmenšit (max / min ve dvou průchodech),
ohraničení, prolnutí, vyhlazení. Pochodující mravenci = shader na okraji masky (pruhy v pohybu). Výběr má Zpět / Znovu.
**Ořez výběrem:** tahy všech štětců (i rozmazání, blur, zámek alfy), výplň a guma se ořezávají ve shaderu vrstvy
(`PtLayer.COMMON` – `use_sel`, `sel_tex`; měkký okraj výběru = měkký okraj tahu). Edit: vyjmout / kopírovat /
kopírovat sloučené / vložit jako novou vrstvu (na stejné místo; jinak obrázek ze systémové schránky), vyplnit barvou
(Shift+Backspace), smazat (Del).
**Transformace** (`core/pt_transform.gd`, nástroj Transform Ctrl+T, Move T): obsah vrstvy (s výběrem jen vybrané
pixely) se rozdělí na plovoucí část a zbytek; náhled = zbytek + plovoucí část nakreslená mřížkou 16 × 16
čtyřúhelníků na GPU (bez ztráty kvality až do Apply). Režimy: volná (posun uvnitř, měřítko rohy / hranami se Shift
pro poměr, otočení tažením venku se Shift po 15°), perspektiva (4 rohy volně – homografie), warp (mřížka 4 × 4).
Zrcadlení, otočení o 90°, šipky = posun po 1 / 10 px, Enter použít, Esc zrušit; výběr se posune s obsahem.
Layer: Transform, zrcadlit, otočit vrstvu.
**Celý obraz** (menu **Image**, nástroj Crop C): ořez tažením (úchyty, ztmavené okolí), ořez na výběr, oříznout na obsah,
změna velikosti obrazu (Lanczos / Bicubic / Bilinear / Nearest, poměr stran), velikost plátna (kotva 3 × 3), otočení 90° /
180°, zrcadlení – vrstvy, masky i výběr; Zpět ukládá stav celého dokumentu.
**Ověření:** `tests/paint/paint_p4_test.gd` (43 kontrol: tvary a režimy, Zpět výběru, zvětšit / zmenšit / ohraničení /
prolnutí / inverze, ořez tahu, výplň, mazání, hůlka a podle barvy s tolerancí, podle alfy, transformace – posun, měřítko,
otočení, zrcadlení, perspektiva, warp, zrušení, s výběrem, kopírovat / vložit, ořez / velikost / plátno / otočení se Zpět,
snímek) + P1 (15) a P2 (19) prošly. P3 v cloudu vyžaduje Linux build s patchem ADR-393 (starý build: 1 kontrola).
Neověřeno v GUI na Windows. Odloženo (P9 / P10): Bézierův a magnetický výběr, výběrová maska malováním, převod výběru na
vektor, cage / liquify transformace, transformace více vrstev naráz.
Vydáno jako 2026.12.78 (jen GitHub).

## ADR-395: APGE Paint fáze P5 – barvy a filtry (2026-12-08)

**Zadání:** pokračovat podle `docs/NAVRH_Paint.md` (P5: výběr barev, historie, palety, filtry s živým náhledem).
**Filtry** (`core/pt_filters.gd`, menu **Filter** po kategoriích, Ctrl+F = zopakovat poslední s posledními parametry):
Blur – Gaussovo rozmazání (oddělitelné, 2 průchody), pohybové rozmazání; Enhance – maska rozostření (ostření: poloměr,
síla, práh), medián 3 × 3 (odstranění šumu); Noise – přidat šum (barevný / jednobarevný, semínko); Adjust – úrovně
(s histogramem), křivky (RGB + kanály R / G / B, editor `ui/pt_curve_edit.gd` s monotónní kubickou interpolací
a histogramem, LUT 256 × 1), odstín / sytost / světlost (i Colorize), jas / kontrast, vyvážení barev (stíny / střední
tóny / světla), desaturace, inverze, auto kontrast (0,5 % / 99,5 % jasu), posterizace, práh; Map – mapa přechodu
(popředí → pozadí); Edge – detekce hran (Sobel), reliéf; Artistic – pixelizace, půltón. Každý filtr je průchod
shaderem na GPU ze snímku vrstvy (náhled se vždy počítá z původních pixelů → bez ztráty kvality), výsledek se míchá
s vrstvou podle výběru (měkký okraj = částečně). Bodové filtry s přímou alfou, sousedské s předem vynásobenými barvami.
Okno filtru: posuvníky + číselná pole, živý náhled na plátně (přepínatelný), Apply / Cancel; Zpět.
**Barvy:** popředí / pozadí (klik nebo X = prohodit, D = černá / bílá, Backspace = vyplnit pozadím), tvar selektoru
(kolo, čtverec, kruh, OK HSL), posuvníky RGB / HSV / OK HSL na přání, historie posledních 20 barev tahů,
palety – stejné předlohy jako Pixel Studio + vlastní palety v `<config editoru>/apge_palettes/*.gpl` (sdílené mezi
projekty): přidat barvu (z předlohy vznikne vlastní kopie), nová paleta, import .gpl / .pal / .hex / .png, export,
smazání, klik = popředí, pravé tlačítko = pozadí, Ctrl+klik = odebrat (`core/pt_palettes.gd`).
**Ověření:** `tests/paint/paint_p5_test.gd` (37 kontrol: 8 bodových filtrů proti výpočtu na CPU, odstín, vyvážení,
křivky, rozmazání, ostření, pohybové rozmazání, hrany, reliéf, pixelizace, půltón, medián, šum, auto kontrast, filtr
ve výběru, Zpět, Ctrl+F, okno s náhledem / zrušením / Apply, okno Curves, prohození barev, historie, .gpl tam a zpět,
vlastní paleta) + P1, P2, P4 prošly. Neověřeno v GUI na Windows.
Odloženo (P11): Kuwahara, rozmazání objektivem, olejomalba, kapky, malé dlaždice, palettize / index colors, filtr jako
vrstva / maska, správa barev ICC, 16 / 32bit, soft-proofing, selektory Advanced / Artistic / Digital Mixer, .kpl / .aco.
Vydáno jako 2026.12.79 (jen GitHub).

## ADR-396: APGE Paint fáze P6 – textury a hra (2026-12-08)

**Zadání:** pokračovat podle `docs/NAVRH_Paint.md` (P6: dlaždicování, export textur, Send to Materials, export pro 2D a UI).
**Wrap Around (View, W, tlačítko v liště):** náhled 3 × 3 (okolní dlaždice mírně ztlumené, okraj prostřední),
každý otisk štětce / gumy / rozmazání se přenese do plátna (`fposmod`) a zopakuje přes okraje, kde přesahuje
(`PtCanvas._tile_offsets`) – kreslit jde i v okolních dlaždicích náhledu; kapátko čte přes okraj; sousedské filtry
(rozmazání, ostření, hrany…) čtou z druhé strany (`texture_repeat` na pomocném uzlu vrstvy, `params._repeat`).
**Image › Offset (Shift+O):** posun obrazu s přetečením (výchozí polovina – švy doprostřed), Zpět.
Kontrola okrajů `PtDocument.seam_error` (průměrný rozdíl protilehlých okrajů) – okno exportu hlásí, jestli textura navazuje.
Kouzelná hůlka se kvůli W (jako Krita) přesunula na Q.
**File › Export to Game (Ctrl+Alt+G, `core/pt_game.gd`):** textura (PNG do `res://textures`), materiál (`res://materials/Paint/<jméno>.tres`
+ albedo v `<jméno>_textures/`, volitelně normála a drsnost z obrázku přes APGETextureTools, metadata „apge_material“
s kategorií Paint → v Materials jde materiál otevřít a dál upravit; Klay / Brikk najdou PNG v `_textures`), 2D sprite
(PNG + scéna se Sprite2D do `res://sprites`), obrázek pro UI (PNG + TextureRect), prvek UI s 9-slice (PNG + StyleBoxTexture
`<jméno>_stylebox.tres` + scéna s NinePatchRect do `res://ui/paint`; okraje v okně, modrá vodítka na plátně). Soubory editor
hned naimportuje (`EditorFileSystem.update_file` + `reimport_files`).
**Ověření:** `tests/paint/paint_p6_test.gd` (28 kontrol: tah přes pravý / spodní okraj a roh, tah v sousední dlaždici,
kapátko přes okraj, bezešvý okraj, rozmazání přes okraj, Offset ± a Zpět, kontrola švu, export textury, materiálu
s mapami a metadaty, Sprite2D, TextureRect, StyleBoxTexture a NinePatchRect s okraji, okno s vodítky) + P1, P2, P4, P5 prošly.
Neověřeno v GUI na Windows.
Odloženo: export vrstev jako sady PNG, atlas spritů, dlaždicování výběrů a transformací, pracovní prostory (P8).
Vydáno jako 2026.12.80 (jen GitHub).

## ADR-397: Tlak pera z grafických tabletů a pen displejů + stabilizace (Paint, Klay, Landscape) (2026-12-08)

**Zadání:** „implementuj pressure sensitivity pro dotykové obrazovky (grafické tablety)“; uživatel zvolil Paint, Klay
malování, Landscape, přidat i stabilizaci; okno nastavení s křivkou tlaku, výběrem ovladače, testerem a náklonem pera.
**Opravené chyby v Paintu:** stisk pera ještě nenese tlak → tah začínal kapkou v plné velikosti; teď začíná až prvním
pohybem (`PtCanvas._pending`, ťuknutí bez pohybu = jeden otisk s posledním tlakem, klik myší = plný). Nulový tlak
pera se bral jako plný (`mm.pressure > 0 ? … : 1.0`) → u pera je 0 nejslabší stopa. Guma na druhém konci pera funguje
i při začátku tahu. Pero se rozpozná podle tlaku mezi 0 a 1, náklonu nebo gumy (`PtTablet.is_pen`).
**Globální křivka tlaku** (`paint/core/pt_tablet.gd`, nastavení editoru `apge/tablet/pressure_curve`; mimo editor
`user://apge_tablet.cfg`): editor křivky (PtCurveEdit, monotónní kubická) + předvolby Linear / Soft / Very soft / Hard /
S-curve / Minimum 20 %; sdílí ji Paint, Klay (`klay/core/klay_tablet.gd`) i Landscape (C++ `_load_pressure_curve`,
tabulka 257 hodnot). Okno **Paint › Settings › Tablet Settings**: křivka, **ovladač** (Default / Windows Ink / Wintab /
Off – `interface/editor/input/tablet_driver`, přepne hned přes `DisplayServer.tablet_set_current_driver`), **tester**
(tahy s šířkou podle tlaku, pruh surového a výsledného tlaku, ukazatel náklonu, guma, text). Stavový řádek Paintu
ukazuje „Pen NN %“ / „Mouse“.
**Náklon pera v Paintu:** volby štětce (F5) „Pen tilt → angle“ (otisk natočený podle směru náklonu – kaligrafie, plochý
štětec) a „Pen tilt → size“ (položené pero = větší stopa – stínování bokem tuhy); ukládají se s předvolbou.
**Klay:** malování – „Pressure → size / opacity / size + opacity“ (krytí se v jednom tahu nesčítá, drží nejvyšší),
stabilizace 0–10 (štětec se ke kurzoru jen přibližuje, po puštění se tah dotáhne), první otisk pera až s pohybem;
sochání – „Pen pressure → strength“ + Stabilizer.
**Landscape (C++ `apge_terrain_editor`):** v sekci Brush „Pressure → strength“ (výchozí zapnuto), „→ radius“, Stabilizer
0–10; síla / poloměr se násobí tlakem po křivce (i rozsyp a streamovaný terén); guma pera = obrácený štětec (jako Shift);
první dotek pera až s pohybem.
**Ověření:** `tests/paint/paint_tablet_test.gd` (18 kontrol se simulovanými událostmi pera: bez kapky na začátku,
tenká / široká stopa podle tlaku, tlak 0, tvrdá křivka, guma pera, klik myší, náklon → úhel, okno, ovladače,
předvolba, uložení křivky, tester), `tests/klay/klay_tablet_test.gd` (10 kontrol) + staré testy Paint P1, P2 a Klay
paint / sculpt prošly. Landscape: jen překlad (Windows build), chování neověřeno. Skutečný tablet neověřen v GUI.
Vydáno jako 2026.12.81 (jen GitHub).

## ADR-398: APGE Paint – nová domovská obrazovka (výběr díla) (2026-12-08)

**Zadání:** „uprav ještě vizuálně stránku výběru projektu v Paint, napiš mi prompt pro Gemini“.
**Vzhled** (`ui/pt_screen.gd` `_home_screen`): celá obrazovka v posuvníku s okraji; nahoře pás (obrázek
`art/home_hero.jpg` z Gemini, do té doby přechod) s logem, podtitulem a akcemi Open file… (hlavní), Back to painting
(jen když je rozpracované dílo) a Tablet settings; sekce NEW PAINTING – 6 karet (Concept art, Texture, Sprite / character,
UI element, Custom size, From clipboard = nové dílo z obrázku ve schránce) s obrázkem `art/home_<id>.jpg` z Gemini, do té
doby nakreslený náhled poměru stran (papír, dlaždice, šachovnice průhlednosti, ikona); sekce RECENT – karty s náhledem
díla (.ora `Thumbnails/thumbnail.png`, PNG / JPG zmenšené; mezipaměť podle času změny), jménem, formátem, rozměrem
a stářím („5 min ago“), hledání, chybějící soubor červeně, pravé tlačítko: Open / Show in file manager / Remove from
recent; prázdný stav (`art/home_empty.png` z Gemini); tip dole. Karty se zalamují podle šířky, při najetí modrý okraj a stín.
Nedávná díla mimo editor v `user://apge_paint.cfg`, seznam až 24 položek.
**Ověření:** `tests/paint/paint_home_test.gd` (10 kontrol: 4 karty nedávných, náhled a rozměr z .ora, PNG, chybějící
soubor, hledání, odebrání, tlačítko zpět, 6 karet nového díla, karta Texture, nové dílo ze schránky) + P1 a tablet
prošly; snímek. Neověřeno v GUI na Windows. Grafika z Gemini (pás, 6 karet, prázdný stav) se doplní, až ji uživatel pošle.
Vydáno jako 2026.12.82 (jen GitHub).
**Doplněno (8. 12. 15:20):** grafika z Gemini zapojena – `paint/art/home_hero.jpg` (1728 × 576), `home_concept / texture / sprite / ui / custom / clipboard.jpg` (list 3 × 2 rozřezaný podle mezer, 640 × 400), `home_empty.png` (pozadí přebarvené na #161618); vydáno jako 2026.12.83.

## ADR-399: APGE Paint – vektorové kreslení (ostré při jakémkoli přiblížení) (2026-12-08)

**Zadání:** „přidej ještě možnost vertexového kreslení“ – upřesněno: „kreslení obrázků, které budou stále stejně ostré
i při jakémkoli přiblížení“ = vektory. Na další otázky (účel, formát uložení) uživatel neodpověděl; **předpoklady:**
vektorové vrstvy přímo v Paintu (jako Krita), uložení v .ora (PNG + JSON tvarů), ostrost zajišťuje skládání
v rozlišení obrazovky.
**Datový model** (`paint/core/pt_vector.gd`): tvar = slovník (obdélník se zaoblením, elipsa, cesta z kubických
Bézierů s úchyty `hin` / `hout`, uzavřená / otevřená), transformace `xf`, výplň, barva a šířka čáry. Obrys se
dělí adaptivně podle měřítka (tolerance v pixelech obrazovky), výplň triangulací s děrami a vyhlazeným okrajem,
čára přes `Geometry2D.offset_polyline` (kulaté spoje a konce). Volná ruka: Douglas–Peucker + Catmull–Rom úchyty.
**Vrstva** (`PtLayer.kind = "vector"`, `shapes`): pixely vrstvy = rastr tvarů v rozlišení plátna (export, náhled,
filtry, sloučení); **plátno** – když dokument má vektory, `PtDocument.set_view` skládá celý obraz v rozlišení
obrazovky (vektorové vrstvy kreslené znovu s transformací pohledu, ostatní vrstvy vzorkované přes inverzní
transformaci; `PtCompositor` režim pohledu, masky / ořez / skupiny zachovány). Bez vektorů se nic nemění.
**Nástroje** (lišta, pod výběry): Vector select V (posun, rohy = měřítko, Shift = poměr, Alt = od středu, kruh =
otočení, Shift = po 15°, Shift+klik = víc tvarů, šipky = posun o 1 / 10 px, Delete; dvojklik = úprava uzlů – obdélník /
elipsa se převede na cestu, tah uzlů a úchytů, hladký uzel drží úchyty zrcadlově, Alt = zlomit, Alt+klik = roh / hladký,
Delete = smazat uzel, Esc = konec), Rectangle U, Ellipse K (Shift = čtverec / kruh, Alt = od středu), Line N (Shift =
po 15°), Pen F (klik = roh, tažení = hladká křivka, klik na první bod = uzavřít, dvojklik / Enter = dokončit), Freehand G.
Na nevektorové vrstvě vznikne nová vektorová vrstva sama. Lišta voleb: výplň / čára (zapnout, barva), šířka, zaoblení,
navrch / dospod, smazat, převést na pixely – mění i vybrané tvary. Menu Layer: New Vector Layer, Rasterize Vector Layer,
Export Vector Layer as SVG…; tlačítko vektorové vrstvy v panelu vrstev, odznak na náhledu. Štětec / guma na vektorové
vrstvě odmítnuty s nápovědou. Zpět / Znovu pro všechny úpravy tvarů. Duplikace vrstvy kopíruje tvary.
**.ora:** vrstva má PNG (pro jiné programy) + atribut `apge-vector="data/vectorN.json"` s tvary; při načtení se tvary
obnoví a vrstva překreslí.
**Ověření:** `tests/paint/paint_vector_test.gd` (24 kontrol: vznik vrstvy, výplň / čára / průhlednost v rastru, elipsa,
ostrá hrana při 16× – přechod 1 px obrazovky, pero s hladkým uzlem, volná ruka, výběr / posun / Zpět, měřítko rohem,
otočení 90°, úprava uzlů, styl, pořadí, mazání / Zpět, štětec odmítnut, .ora tam a zpět, SVG, převod na pixely)
+ regrese Paint P1, P2, P4, P5, P6, tablet, home prošly (P3 1 známá chyba jen na staré Linux binárce bez patche ADR-393).
Snímky z Linuxu. Neověřeno v GUI na Windows. Vydáno jako 2026.12.84 (jen GitHub).
**Oprava (8. 12. 16:20, 2026.12.85):** na menší obrazovce byla lišta voleb uříznutá (Smoothing) a 24 nástrojů natáhlo okno pod hlavní panel Windows (spodní vrstva nešla vidět ani po posunu). Lišta voleb se teď zalamuje do více řádků (`_flowify`: popisek + ovládací prvek drží pohromadě, ikony pohledu vpravo zvlášť), lišta nástrojů se posouvá (ScrollContainer). Ověřeno snímkem v okně 1100 × 650 (Linux); neověřeno v GUI na Windows.

## ADR-400: Content – ostré náhledy pixel artu (2026-12-08)

**Zadání:** „uprav, aby v Content byly pixel art obrázky hezky crisp a ne takto rozmazané“.
**Příčina:** náhled editoru (EditorResourcePreview) malé obrázky zvětšuje plynulou interpolací, takže 16–64px
pixel art je na dlaždici rozmazaný.
**Řešení** (`content_browser/ui/cb_browser.gd` `_pixel_preview`): textury menší než 256 px (kromě SVG / EXR / HDR) prohlížeč
zvětší sám celočíselně metodou nejbližšího souseda (nejvíc na 256 px) a použije jako ikonu; větší obrázky dál
z náhledu editoru (ty se jen zmenšují). Náhled je v mezipaměti jako ostatní.
**Ověření:** funkce otestována samostatně na Linuxu (16px šachovnice → 256 px, ostrá hrana mezi pixely). Celý dok
na Linux binárce neběží (chybí třída APGEFileMenu). Neověřeno v GUI. Vydáno jako 2026.12.86 (jen GitHub).

## ADR-401: Oprava rozbitého textu u projektů z Godotu (kerning ve fallback textovém serveru) (2026-12-08)

**Zadání:** po portu projektu z Godotu se občas rozbije text – písmena a slova se překrývají („comedAlly“, „PHOSENSITIVITY“).
**Příčina:** APGE se staví s textovým serverem Fallback (`module_text_server_adv_enabled=no`). Jeho
`_font_get_kerning` bere hodnotu z `FT_Get_Kerning(..., FT_KERNING_DEFAULT)` jako pixely, ale FreeType ji vrací
v 26.6 (1/64 px). U fontů s tabulkou `kern` byl kerning 64× větší (test: Liberation Serif 32 px, pár „AV“
−256 px místo −4 px), proto se části řádku posunuly přes sebe. Upstream Godot to běžně nevidí, protože používá
textový server Advanced (HarfBuzz).
**Řešení:** patch `modules/text_server_fb/text_server_fb.cpp` v `apply_apge_native.py` – delta / 64 před dalším
škálováním (MSDF, pevná velikost).
**Ověření:** chyba změřena na Linux binárce (`font_get_kerning` = −256 pro „AV“); oprava jen přeložena (Windows build),
neověřeno v GUI. Exportované hry: APGE nevydává vlastní šablony exportu – se šablonami Godotu (Advanced server)
chyba nenastává.
Vydáno jako 2026.12.87 (jen GitHub).

## ADR-402: Tools – průběh stahování aktualizace (2026-12-08)

**Zadání:** „když se stahuje update v Tools, ať se ukazuje, kolik se toho stáhlo“.
**Řešení:** `tools_hub/core/th_updater.gd` během stahování každou čtvrtsekundu čte `HTTPRequest.get_downloaded_bytes()`
a velikost (`get_body_size()`, jinak velikost balíku z GitHubu); nový signál `progress_changed(done, total)` a text
„Downloading 2026.12.N… 37.0 / 86.0 MB (43 %)“ (`progress_text`). `tools_hub/ui/th_screen.gd`: pod textem tenký
ukazatel průběhu v barvě akcentu, viditelný jen při stahování.
**Ověření:** `tests/tools_hub/updater_test.gd` (+3 kontroly: text průběhu, bez známé velikosti, signál s velikostí
balíku) a `tools_hub_test.gd` prošly; snímek panelu. Skutečné stahování neověřeno v GUI – projeví se až u aktualizace
na verzi po 2026.12.88 (průběh ukazuje už nainstalovaná verze). Vydáno jako 2026.12.88 (jen GitHub).

## ADR-403: APGE Paint – klávesové zkratky Krity a chybějící nástroje (výplň, přechod, tvary, multištětec, zrcadlení, pop-up paleta) (2026-12-08)
Zadání uživatele 8. 12. 22:00: „zkontroluj, co přibylo, a pak dokonči funkce a klávesové zkratky z Krity v Paint“.
Kontrola: od ADR-393 přibyly ADR-394–402 (P4–P6, tablet, domovská obrazovka, vektory, Content, kerning, průběh
stahování; 2026.12.78–88). Zbývající funkce Krity (sekce 4b NAVRH_Paint.md) se dělají po částech; tato část = zkratky
a základní nástroje. Další části: vrstvy (P10), formáty (P7), pomocníci a pohled (P8), enginy štětců (P9), filtry
(P11), animace (P12).
- **Zkratky** (`ui/pt_shortcuts.gd`): ~100 akcí s výchozími zkratkami Krity 5 (nástroje B, V, F, G, P, T, Ctrl+T, C,
  Ctrl+R, J, Q; E guma; [ ] velikost; / předchozí předvolba; K / L tmavší / světlejší; I / O krytí; X / D barvy;
  1 / 2 / 3 zoom 100 % / celé / na šířku; 4 / 5 / 6 otočení; M zrcadlení pohledu; Tab jen plátno; Ctrl+Shift+F celá
  obrazovka; Insert / Shift+Insert nová vrstva / vektorová; Shift+Delete smazat vrstvu; F2 přejmenovat; PgUp / PgDn
  aktivní vrstva; Ctrl+PgUp / PgDn posun; Ctrl+G, Ctrl+Shift+G ořezová skupina, Ctrl+J, Ctrl+E, Ctrl+Shift+E;
  Ctrl+Shift+A / D / I zrušit / znovu vybrat / invertovat výběr; Ctrl+H mravenci; Ctrl+I / U / L / M / B / Shift+U
  úpravy barev; Delete, Backspace, Shift+Backspace; Ctrl+F filtr; F5 editor štětců). Kde Krita zkratku nemá a klávesa
  byla volná, zůstala zkratka APGE (R, Y, U, N, H, W, Shift+O, Ctrl+Alt+E / G / I / C). **Změny proti 2026.12.88:**
  invertovat výběr je Ctrl+Shift+I (Ctrl+I = invertovat barvy), F = výplň (vektorové pero bez zkratky), G = přechod
  (vektor volnou rukou bez zkratky), V = čára (výběr tvarů bez zkratky), Q = multištětec, K / L = barva, Ctrl+D už
  výběr neruší. Okno **Settings › Keyboard Shortcuts…** (Ctrl+Alt+K): hledání, dvojklik = nová zkratka, kolize se
  přesune, obnovení výchozích; uloží se do `<editor config>/apge_paint_shortcuts.json` (jen odlišné od výchozích).
  Kontextové klávesy (Enter / Esc / šipky / Delete u vektorů, transformace, mnohoúhelníků) mají přednost.
- **Nové nástroje** (`ui/pt_raster_tools.gd`, `core/pt_fill.gd`): čára štětcem, obdélník, elipsa, mnohoúhelník,
  lomená čára (obrys štětcem + výplň popředím / pozadím, Shift / Alt jako Krita, jeden krok Zpět); **výplň** (souvislá
  oblast / podobná barva / celý výběr, práh, aktuální vrstva / sloučený obraz, krytí; podobnost na GPU, souvislá oblast
  řádkovým vyplňováním; výběr se přinásobí); **přechod** (8 tvarů Krity: lineární, bilineární, radiální, čtvercový,
  kuželový, kuželový symetrický, spirála, obrácená spirála; opakování žádné / dopředu / střídavě, obrácení, do
  průhledna, krytí; shader přes vrstvu s ořezem výběrem); **lupa** (Z); **multištětec** (Q: symetrie N kopií,
  zrcadlo vodorovně / svisle pod úhlem, sněhová vločka; Ctrl+klik = střed; guma); **zrcadlové kreslení** H / V pro
  všechny štětce (osy kolem středu plátna). Otisk v kopii: střed, úhel i tvar štětce (záporná šířka = zrcadlení).
- **Pop-up paleta** (pravé tlačítko na plátně): 10 předvoleb, barevné kolo, poslední barvy.
- **Plátno:** Shift+tah = velikost štětce, Ctrl+mezerník+tah = zoom, Shift+mezerník+tah = otáčení (Krita).
  Výběr předvolby při nástrojích, které kreslí štětcem (multištětec, čára, tvary), nástroj nemění.
- Nové ikony nástrojů (kreslené v Pythonu ve stylu sady): PtRasterLine, PtRasterRect, PtRasterEllipse, PtRasterPolygon, PtPolyline.
- **Oprava testu ADR-399:** `paint_vector_test.gd` počítal tmavé pole šachovnice (g 0,62) jako rozmazanou hranu
  (zelená elipsa má g 0,8 jako světlé pole) – hrana je ostrá; test teď šedé pixely nepočítá.
Ověření: `tests/paint/paint_krita_test.gd` (33 kontrol: zkratky bez kolizí, 20 zkratek Krity, vlastní zkratka uložit /
načíst / obnovit, kolize, okno, čára + Zpět, obdélník / elipsa / mnohoúhelník s výplní, výplň souvislá / podobná /
výběr, znovu vybrat, přechod lineární / radiální do průhledna / střídavě, multištětec symetrie, zrcadlení, PgUp / PgDn,
Insert, K / L, I, /, Tab, pop-up paleta, lišta voleb) + všech 9 starších testů Paintu prošlo. Neověřeno v GUI na Windows.
Vydáno jako 2026.12.89 (jen GitHub).

## ADR-404: APGE Paint – vrstvy jako Krita: Zpět pro strukturu, průchozí skupiny, zámek, další režimy, klonová vrstva, styly vrstvy, vlastnosti F3 (2026-12-08)
Pokračování zadání „dokonči funkce a klávesové zkratky z Krity“ (část 2 = P10 vrstvy).
- **Zpět / Znovu pro strukturu vrstev:** `PtDocument.capture_struct(pixels)` / `restore_struct` (pořadí, skupiny,
  vlastnosti, masky; pixely jen u vrstev, které operace mění – sloučit dolů). Smazané / sloučené / zploštěné vrstvy se
  neuvolňují, ale odpojí (`_detach`, `orphans`) – drží je historie; `PtCanvas.gc_orphans()` uvolní, na co už historie
  neodkazuje. Krok se uloží u: nová vrstva / skupina / výplň / vektor / klon, smazat, duplikovat, posun, maska přidat /
  odebrat, sloučit, zploštit (už nemaže historii), zámek alfy, ořez, zámek, viditelnost, režim, přejmenování, vlastnosti,
  styl. Tažení krytí / barvy výplně = jeden krok (`merge_key`).
- **Průchozí skupina (Pass Through):** potomci se skládají přímo do okolí (krytí skupiny přinásobené); v .ora
  `isolation="auto"`. Volba jen u skupin.
- **10 dalších režimů Krity:** Linear Burn, Vivid Light, Linear Light, Pin Light, Hard Mix, Divide, Darker Color,
  Lighter Color, Grain Extract, Grain Merge (celkem 28; .ora `krita:*`).
- **Klonová vrstva** (`kind = "clone"`, `clone_src`): živá kopie zdrojové vrstvy (i skupiny); .ora `apge-clone` = index.
- **Zámek vrstvy** (`locked`): nekreslí štětec, rastrové nástroje, transformace ani filtry (hláška); ikona v řádku.
- **Styly vrstvy** (Layer › Layer Style…, jako Krita / Photoshop): vržený stín (barva, krytí, velikost, vzdálenost,
  úhel), vnější záře, obrys vně – položka `style` v `PtCompositor` pod vrstvou (rozmazání alfy 41 vzorky, obrys
  maximem alfy na 3 kružnicích); .ora `apge-styles` (JSON). Značka „fx“ v řádku vrstvy.
- **Vlastnosti vrstvy (F3):** název, krytí, režim, viditelnost, zámek, zámek alfy, ořez, barva výplně, zdroj klonu.
- Zkratky: F3 vlastnosti, nové akce pro styl, klon a zámek (bez výchozí zkratky, nastavitelné).
Ověření: `tests/paint/paint_layers_test.gd` (32 kontrol: Zpět / Znovu u 9 operací vč. pixelů při sloučení, krytí jako
jeden krok, 7 nových režimů proti CPU + Darker Color, průchozí skupina, smazání skupiny + Zpět, klon (i se skrytým
zdrojem, živé změny), zámek, stín / obrys / záře, .ora se zámkem, styly, klonem a průchozí skupinou, F3) + 11 dalších
testů Paintu prošlo. Neověřeno v GUI na Windows. Odloženo: filtrové / transformační / colorize masky a filtrová vrstva
(s P11), souborová vrstva (P7), rozdělení vrstvy podle barev, vnitřní stín / zkosení (bevel).
Vydáno jako 2026.12.90 (jen GitHub).

## ADR-405: APGE Paint – soubory Krity (.kra) a Photoshopu (.psd), filtrové vrstvy, automatické ukládání, export vrstev (2026-12-10)
Pokračování zadání „dokonči funkce a klávesové zkratky z Krity“ (část 3 = P7 formáty + filtrové vrstvy z P11).
- **C++ kodek** `module/apge_paint_codec.{h,cpp}` (třída `APGEPaintCodec`, registrovaná v register_types): LZF,
  „delinearizace“ kanálů Krity, dekódování / kódování celé vrstvy Krity (`kra_decode_layer` / `kra_encode_layer`,
  dlaždice 64 × 64, BGRA, výchozí pixel), PackBits (RLE) dekódování / kódování, roviny ↔ RGBA. Pozor: PackedByteArray
  je copy-on-write – C++ funkce vracejí nová pole (zápis do předaného pole by se k volajícímu nedostal).
- **.kra** (`core/pt_formats.gd`): čtení paintlayer, grouplayer (passthrough), clonelayer (clonefrom), filelayer
  (obrázek vedle .kra jako pixely), shapelayer (SVG rastrované v rozlišení dokumentu), adjustmentlayer (invert,
  desaturate, hsvadjustment, posterize, threshold → filtrová vrstva + výběr jako maska), transparencymask
  (`<soubor>.pixelselection`), `.defaultpixel`, režimy (id Krity), krytí, viditelnost, zámek, zámek alfy
  (channellockflags), ořez (inheritalpha), sbalení; i starý formát Krity 1.x (`layertype`, `LAYERS`). Zápis: maindoc.xml
  jako Krita 5, nekomprimované dlaždice (Krita je čte), masky, filtrové vrstvy (známé filtry), klony, skupiny,
  pass-through, mergedimage.png, preview.png, documentinfo.xml; papír = spodní vrstva „Background“.
- **.psd** (8 bitů, RGB / šedé): čtení vrstev, skupin (lsct otevřená / zavřená / oddělovač, pass-through), 26 režimů
  (klíče 8BIM), krytí, viditelnost, zámek průhlednosti, ořez, uživatelská maska (-2, výchozí barva), unicode název
  (luni), data RAW / RLE / ZIP / ZIP s predikcí; bez vrstev = sloučený obraz. Zápis: RLE, skupiny, pass-through, masky,
  sloučený obraz. Úpravové vrstvy, text, styly a 16 / 32 bitů / CMYK / Lab se nečtou (→ prázdné / chyba).
- **Ověření proti skutečným souborům:** testovací soubory Krity (KDE/krita: libkra load_test.kra, Krita 1.x load_test,
  šablona komiksu se SVG a klonem, výchozí pixel) a Photoshopu (masks, group_layers s pass-through, RLE,
  nekomprimovaný, 100x100rgb8): PSD = pixel po pixelu shodné se sloučeným obrazem v souboru; KRA ≈ 1 % pixelů s
  rozdílem > 16 (vyhlazení hran, rasterizace SVG). Náš .psd přečetla nezávislá knihovna psd-tools (Python) se správnými
  názvy, režimy, krytím, viditelností, ořezem, maskou, skupinami a sloučeným obrazem.
- **Filtrová vrstva** (`kind = "filter"`, Layer › New Filter Layer…, parametry ve vlastnostech F3): bodové filtry
  (invert, desaturace, posterizace, práh, jas / kontrast, úrovně, odstín / sytost, vyvážení barev, mapa přechodu, šum)
  živě na vše pod ní (shader z `PtFilters._POINT` přes hint_screen_texture), maska a krytí. ORA `apge-filter`.
- **Automatické ukládání** (Settings › Autosave Interval…, výchozí 5 min): kopie .ora + .json do
  `<editor config>/apge_paint_autosave/`; dílo zůstává neuložené; po uložení se kopie smaže; při prvním zobrazení
  karty Paint (a File › Recover Autosaved Work…) nabídka obnovy (Recover / Discard).
- **File › Export Layers…**: každá vrstva do PNG („01_Název.png“ odspodu).
- Otevřít: .ora, .kra, .psd, obrázky; Uložit jako: .ora, .kra, .psd.
Ověření: `tests/paint/paint_formats_test.gd` (21 kontrol: kodek, filtrová vrstva s maskou, .kra a .psd tam a zpět –
struktura i obraz beze změny, struktura .kra jako Krita, export vrstev, automatické uložení; volitelně cizí soubory
v res://tests/data) + 11 dalších testů Paintu (celkem 306 kontrol) prošlo. Neověřeno v GUI na Windows ani v samotné
Kritě / Photoshopu (otevření našich souborů tam).
Vydáno jako 2026.12.91 (jen GitHub).

## ADR-406: APGE Paint – pomocníci pohledu jako Krita: mřížka, pravítka, vodítka, přichytávání, perspektivní pomocníci, reference, přehled (2026-12-10)
Pokračování zadání „dokonči funkce a klávesové zkratky z Krity“ (část 4 = P8).
- **Modul** `ui/pt_view_aids.gd` (plátno: `canvas.aids`): vstup, kreslení a přichytávání.
- **Mřížka** (View › Show Grid Ctrl+Shift+', Snap to Grid Ctrl+Shift+;, Grid Settings…: rozestup X / Y,
  dělení, barva); kreslí se jen viditelná část a jen když jsou čáry ≥ 4 px od sebe.
- **Pravítka** (Ctrl+Alt+R): popisky po 1 / 2 / 5 × 10ⁿ podle zoomu, značka kurzoru; kreslí je vlastní uzel bez
  materiálu plátna (plátno míchá předem vynásobenou alfou – písmo mělo rámečky).
- **Vodítka** (Ctrl+'): tažení z pravítka = nové, tažení = přesun, puštění na pravítko / mimo = smazat, zámek, Clear,
  přichytávání (Ctrl+;). Uložené v dokumentu (`doc.guides`, .ora `apge-guides`).
- **Perspektivní pomocníci** (nástroj Assistant): pravítko, nekonečné pravítko, paralelní pravítko, úběžník,
  perspektiva 4 body (2 úběžníky z protilehlých hran, vnitřní mřížka 4 × 4), elipsa (3 úchyty), soustředné elipsy.
  Klik = nový, tažení úchytů, Ctrl+klik = smazat. **Přichytávání tahů štětce** (jako Krita): útvar se vybere podle
  směru prvních ~8 px pohybu (nejmenší úhel; u absolutních pravítek / elips penalizace vzdálenosti), body se do té
  doby drží a pak se celý tah promítne. Tahy z kódu (čára, tvary) se nepřichytávají. Uložené v .ora `apge-assistants`.
- **Referenční obrázky** (nástroj Reference, View › Add Reference Image…): nad obrazem, tažení = přesun, roh =
  zvětšení, krytí, Delete; .ora `apge-references` + data/refN.png.
- **Přichytávání** bodů rastrových nástrojů (čára, tvary, přechod) k mřížce a vodítkům.
- **Přehled** (View › Overview): okno s celým obrazem a rámečkem pohledu, klik / tah = posun pohledu.
- Nové akce zkratek: mřížka, přichytávání, pravítka, vodítka, přehled, nástroje Assistant a Reference.
Ověření: `tests/paint/paint_view_test.gd` (20 kontrol: zkratky mřížky, přichycení bodu i obdélníku k mřížce,
vodítka z pravítek / přesun / smazání / přichycení, tah přichycený k úběžníku, k pravítku, perspektiva = 2 směry,
tah po elipse, volný tah bez přichytávání, reference přesun / zvětšení, .ora s vodítky / pomocníky / referencí,
přehled) + 12 dalších testů Paintu (celkem 326 kontrol) prošlo. Neověřeno v GUI na Windows. Odloženo: fish-eye,
spline, 3bodová perspektiva, víc pohledů na dokument, pracovní prostory. Dočasné ikony nástrojů z existující sady
(PtAssistPerspective, PtReference); prompt pro nové ikony poslán uživateli.
Vydáno jako 2026.12.92 (jen GitHub).

## ADR-407: APGE Paint – ikony a náhledy štětců z Gemini (2026-12-10)
Uživatel vygeneroval v Gemini podle promptů (ADR-406) arch 6 × 6 ikon a arch 5 × 3 náhledů štětců
(Downloads\APGE\PaintStudio). Rozřezané skriptem: buňky mřížky, pozadí → alfa (odečtení barvy pozadí), ořez na obsah,
128 × 128 px s okrajem; náhledy štětců 168 × 140 px na pozadí existujících náhledů.
- **Nahrazeny dočasné ikony** PtRasterLine / Rect / Ellipse / Polygon, PtPolyline.
- **Nové ikony** (35): PtMeasure, PtDynamicBrush, PtGridToggle, PtRulers, PtGuides, PtSnap, PtOverview, PtFilterLayer,
  PtLayerStyle, PtPassThrough, PtAutosave, PtExportLayers, PtAssistParallel / Concentric / Infinite, PtMirrorH / V,
  PtPopupPalette, PtSpray, PtSketch, PtParticle, PtHatchBrush, PtDeform, PtCloneStamp, PtShortcuts, PtWorkspace,
  PtRecorder, PtSymmetry, PtFrameAdd, PtFrameDelete (PtText z archu nepoužit – stávající zůstává).
- **Zapojení:** položky menu můžou mít ikonu (3. prvek v `_menu`): File (Export Layers, Recover), View (mřížka,
  přichytávání, pravítka, vodítka, pomocníci, reference, přehled, zrcadlení, dlaždice), Layer (nová vrstva / skupina /
  výplň / vektor / klon / filtr, maska, zámky, ořez, styl, sloučení), Settings (tablet, zkratky, Canvas Only, autosave);
  režim Pass Through s ikonou; typy pomocníků s ikonami (`ASSIST_ICONS`); zrcadlení H / V jako ikonová tlačítka;
  nová tlačítka vpravo nahoře: pop-up paleta a přehled.
- **Náhledy štětců** (brushes/): Spray, Sketch, Particle, Curve, Dyna, Grid, Deform, CloneStamp, TangentNormal, Shape,
  WetWash, InkBrush, Pastel, Crosshatch, PixelArt – připravené pro enginy štětců (P9), zatím nezapojené do předvoleb.
Ověření: 13 testů Paintu (326 kontrol) prošlo, snímek menu View s ikonami (Linux, xvfb). Neověřeno v GUI na Windows.
Vydáno jako 2026.12.93 (jen GitHub).

## ADR-408: Klay – moderní vzhled podle návrhu z Gemini, nové ikony, náhledy předloh a logo (2026-12-10)
Uživatel: „Upravit UI Klay a dát mu modernější vzhled, použít Gemini pro návrh UI a vygenerování všech ikon a UI
prvků.“ Podle promptů vznikly v Gemini (Downloads\APGE\Klay): návrh editoru, návrh úvodu + Sculpt, ikony A a B (6 × 6),
náhledy 12 předloh, logo. Ikony C (4 × 4) zatím nedodány – chybějící ikony zůstávají SVG.
- **Řezání:** `apge_native/cut_klay_gemini.py` (pozadí → alfa, ořez, 128 px; logo s neprůhlednými vnitřky přes
  `scipy.ndimage.label`) → `klay/icons/*.png` (72 ikon), `klay/art/` (KlayMascot, KlayLogo, KlayAppIcon, tpl_*.jpg).
  `gen_klay.py` balí i .png / .jpg. `_icon()` bere PNG před SVG (zmenšení na 18 px × měřítko), nové `_art()`.
- **Barvy:** grafit (pozadí #121315, lišta #17181b, karty #1c1d20 s okrajem 7 % bílé, zaoblení 10 px, mezery 6 px),
  akcent #3fc1c9. Motiv `_make_theme()` pro pole, rozbalovací seznamy, posuvníky (petrolejová dráha), nabídky,
  tooltipy a posuvné lišty. Pozadí 3D pohledu #1a1b1e.
- **Horní lišta:** maskot + KLAY, File / Edit / Add / Mesh / Group, uprostřed segmentový přepínač režimů,
  vpravo název souboru a Export.
- **Lišta nástrojů:** skupiny s popiskem Transform / Selection Mode / Snapping / Camera, ikona nad názvem;
  když je pohled užší než 860 px, jen ikony v jednom řádku (`_strip_compact`).
- **Outliner:** ikony skupina / díl / oko z nové sady, výběr jako petrolejový pruh, bez rámečku.
- **Sculpt:** štětce s ikonou a názvem. **Paint:** nové ikony nástrojů (tužka, guma, výplň, kapátko…).
- **Úvod (klay_home.gd):** hlavička s maskotem, „New model“ = mřížka karet s 3D náhledy předloh z Gemini,
  pod ní „Models in this project“ (hledání, řazení, obnovit); karty modelů v novém stylu, bez náhledu maskot.
Ověření: testy Klay (anim, core, decal, gizmo, paint, sculpt, split, tablet, tile2, ui, zone) prošly; klay_mesh_test
(1) a klay_merge_tile_test (2) selhávají i na původním kódu – nesouvisí, zůstává otevřené. Snímky z Linuxu (xvfb).
Neověřeno v GUI na Windows. Vydáno jako 2026.12.93 (jen GitHub).

## ADR-409: Materials – moderní vzhled podle návrhu z Gemini, ikony, náhledy kategorií a světel, logo (2026-12-10)
Uživatel: „Navrhni rework UI Materials a dej mi prompty pro Gemini.“ Z Gemini (Downloads\APGE\MaterialsTool): návrh
knihovny / editoru, návrh Terrain Layers + From photo, ikony 6 × 6, koule 12 kategorií, 6 předvoleb světla, logo.
- **Řezání:** `apge_native/cut_materials_gemini.py` → `materials/icons/*.png` (36), `materials/art/` (cat_*.jpg,
  light_*.jpg, MtLogoSphere.png s kruhovou maskou, MtAppIcon.png); `gen_materials.py` balí i .png / .jpg.
- **Vzhled:** grafit + karty jako Klay, ale **jantarový akcent #f0a640** (každý nástroj svůj akcent), motiv
  `_make_theme()` (pole, tlačítka, zaškrtávátka bez rámečku, posuvníky, nabídky).
- **Horní lišta:** koule + MATERIALS, segmentový přepínač Library / Terrain Layers, akce s ikonami, Undo / Redo
  ikonami, vpravo Save a čip VRAM (odhad z `_vram_text`).
- **Knihovna:** karta Library – hledání, kategorie s koulí z Gemini podle názvu (walls, floors, ground, rock, wood, metal,
  fabric, glass, nature, roof, concrete, megascans) a počtem, mřížka materiálů s jantarovým okrajem výběru.
- **Náhled:** karta, plovoucí lišta s tvary (ikony Sphere / Cube / Plane / Tiles / Wall) a světly (Day, Sunset,
  Overcast + nově Night, Studio, Interior s náhledy), neutrální studiové pozadí (obloha jen pro světlo a odlesky).
  **Pruh 8 kanálů** pod náhledem (Albedo … Opacity): náhled obrázku (načítá se ve vlákně, `_exit_tree` čeká na
  dokončení – jinak pád při zavření), klik = vybrat obrázek, pravé tlačítko = odebrat; prázdný kanál = ikona.
- **Vlastnosti:** sekce jako karty s ikonou a kreslenou šipkou (znaky ▸ ▾ chybí v některých písmech).
- **From photo:** jantarové úchyty. Terrain Layers: karty ve stylu.
Ověření: testy Materials (tool, terrain_layers, rectify, sss, interior) prošly (projekt s `materials/` jako
`res://addons/apge_materials` a `res://mtool`, fixtury flat.png / facade.png). Neověřeno v GUI na Windows.
Odloženo z návrhu: oblíbené (hvězdička), štítky, zobrazení jednoho kanálu v náhledu, opakování 2× / 4×, průvodce
From photo po krocích, mřížka vrstev terénu uprostřed.
Vydáno jako 2026.12.94 (jen GitHub).

## ADR-410: Materials – oprava ukládání textur, export PNG, přetažení do pruhu kanálů; Content – plné / prázdné složky (2026-12-10)
Uživatel: v Materials nefunguje Save (textury), chybí export PNG, pruh kanálů nefunguje; v Content mají být složky
s obsahem vidět jako plné.
- **Save:** `PortableCompressedTexture2D` uložil prázdný soubor (362 B, po načtení 0 × 0 px), pokud neběží editor se
  zapnutým `set_keep_all_compressed_buffers` (cloud test, hra, příkazová řádka) → v `mt_material.gd _texture()`
  `keep_compressed_buffer = true`. Ověřeno: albedo.res 106 kB, po načtení v novém procesu 460 × 460. Ve Windows editoru
  přepínač nastavuje EditorNode, takže příčinu chyby uživatele tím jistě nevysvětluji – ověřit v GUI.
- **Export PNG:** tlačítko „Export PNG“ v liště → výběr složky → `M.export_pngs()` zapíše <jméno>_albedo / _normal /
  _roughness / _metallic / _ao / _height (i odhadnutá) / _emission / _opacity / _orm.png.
- **Pruh kanálů:** klik fungoval (test kliknutím otevře dialog); doplněno přetažení obrázku z FileSystemu editoru
  (`set_drag_forwarding`) a z Průzkumníka (`files_dropped` okna – nad kartou = ten kanál, jinde = rozpoznání podle
  názvu), prázdný slot ukazuje „drop image“.
- **Content:** `_folder_icon(základ, cesta)` – `<základ>_full` když složka (rekurzivně, hloubka 6, bez .import / .uid /
  skrytých) obsahuje soubor, jinak `<základ>_empty`; cache `_dir_full` se maže v `refresh()`. Dočasné ikony
  `folder_*_full/_empty.png` odvozené z původních – nahrazeny ikonami z Gemini (viz níže).
Doplněno (15:45): ikony složek z Gemini (Downloads\APGE\Content, `cut_content_gemini.py`, 4 × 3): folder_closed / open /
favorite / locked × full / empty, collection_full / _empty (kolekce podle počtu položek), folder_new (nabídka New Folder…),
folder_root (kořen res:// ve stromu). Prázdné složky jsou obrys, plné vyplněné s papíry.
Doplněno (15:50): Tools Library – ikony karet Klay a Materials nahrazeny novými logy (klay/art/KlayMascot.png →
tools_hub/icons/tool_klay.png, materials/art/MtLogoSphere.png → tool_materials.png), `gen_tools.py`.
Ověření: testy Materials (tool, terrain_layers, rectify), test uložení + načtení, export 6 PNG, klik do pruhu,
`_has_content` na plné / prázdné složce. Neověřeno v GUI na Windows. Vydáno jako 2026.12.95 (jen GitHub).

## ADR-411: Paint – nastavení chování štětců (hustota vzoru, rozestupy, rozmanitost, barvy, průběh tahu) (2026-12-10)
Uživatel: „chci si v Paint nastavovat, jak se budou štětce chovat (jak husté budou paterny, jak daleko od sebe,
rozmanitost velikosti a ostatní), vymysli i co by se ještě hodilo.“
- **PtBrush** (`core/pt_brush.gd`), nové vlastnosti (ukládají se ve vlastních štětcích i předvolbách):
  - vzor: `count` (otisků na krok 1–32), `scatter_along` (rozptyl podél tahu; `scatter` = napříč), `spacing_px`
    (pevný rozestup), `spacing_jitter` (náhodný rozestup);
  - tvar: `ratio_jitter` (náhodná kulatost), `flip_x` / `flip_y` (náhodné zrcadlení – záporná šířka / výška otisku);
  - barva: `hue_jitter`, `sat_jitter`, `val_jitter`, `bg_mix_jitter` (přimíchání barvy pozadí), `color_per_stroke`
    (náhoda jednou za tah) – otisk má 7. prvek Vector4, barvu počítá `PtBrush.shifted_color()` (plátno, náhled editoru;
    guma a maska bez barvy);
  - průběh tahu: `fade_in` (náběh px), `fade_out` (po tolika px tah vyhasne), `speed_size` / `speed_opacity`
    (rychlost tahu → velikost / krytí, −100…100 %), `pressure_min` (nejmenší velikost při slabém tlaku, dřív pevně 8 %).
  - `_make_all()` = count otisků; rozestup se počítá dál i když vyhaslé otisky nevzniknou.
- **Editor štětců (F5)** se záložkami jako Krita: General, Shape, Pattern, Variety, Stroke, Pen, Texture.
- **Multištětec** (`map_dab`) přenáší barevný posun.
- **9 nových předvoleb** s náhledy z Gemini (ADR-407): Spray, Sketch, Particle, Dyna Ink, Ink Brush, Pastel,
  Crosshatch, Wet Wash, Pixel Art; Grass a Leaves mají jemnou náhodu odstínu a jasu (celkem 34 předvoleb).
Ověření: `tests/paint/paint_brush_dyn_test.gd` (20 kontrol: count, pevný / náhodný rozestup, rozptyl podél,
vyhasnutí, náběh, zrcadlení, kulatost, odstín / jas, barva za tah, pozadí, pressure_min, rychlost, ukládání, editor
7 záložek a posuvníky, předvolby, tah s náhodným odstínem na plátně); paint_p2_test upraven na ≥ 25 předvoleb;
všech 14 testů Paintu (346 kontrol) prošlo. Neověřeno v GUI na Windows. Vydáno jako 2026.12.95 (jen GitHub).

## ADR-412: Paint – nový editor štětců podle návrhu z Gemini, motiv Paintu (2026-12-10)
Uživatel: „upravil bych ještě UI Paint studia, hlavně brush editor“. Z Gemini (Downloads\APGE\PaintStudio): návrh
editoru štětců, návrh hlavního okna, list ikon editoru 6 × 6 (`apge_native/cut_paint_be_gemini.py` → paint/icons/Be*.png).
List tvarů hrotu Gemini nedodal – náhledy hrotů se kreslí z `PtBrush.tip_image()`.
- **Editor štětců (`ui/pt_brush_editor.gd`)**, tři sloupce:
  - vlevo hledání a předvolby po skupinách (Sketch, Ink, Paint, Texture, Effects, Erasers, Custom) jako karty s náhledem
    tahu (brushes/<id>.png); vybraná modře; klik = `preset_chosen` → obrazovka vybere předvolbu / vlastní štětec;
  - uprostřed náhled s pozadím White / Dark / Color stripes a **kreslením myší / perem do náhledu („Try it here“)**,
    název štětce, Reset (`reset_requested` = znovu vybrat předvolbu) a Save as custom brush; svislý pruh záložek
    s ikonami (General, Shape, Pattern, Variety, Stroke, Pen, Texture) a řádky posuvník + číselné pole s jednotkou;
  - vpravo mřížka 12 tvarů hrotu s náhledy a křivka tlaku (tažením nahoru / dolů), přepínače Pressure → Size /
    Opacity, Tilt → Angle. Šipka „→“ jen pokud ji písmo má.
- **Motiv Paintu** `PtBrushEditor.make_theme()` (pole, seznamy, tlačítka, zaškrtávátka, modré posuvníky, nabídky,
  tooltipy, lišty) použitý i v hlavním okně; panel #1c1d20. Obrazovka: `PRESET_GROUPS`, `_brush_list()`,
  `_current_brush_name()`.
Ověření: paint_brush_dyn_test rozšířen na 26 kontrol (záložky, hrot Leaf, číselné pole, seznam 34 štětců, výběr
Pastel z editoru, Reset); všech 14 testů Paintu (352 kontrol) prošlo. Neověřeno v GUI na Windows.
Odloženo z návrhu hlavního okna: čip štětce v liště, sbalovací karty vpravo, záložka dokumentu.
Vydáno jako 2026.12.95 spolu s ADR-410 a 411 (jen GitHub).
Oprava (16:35, uživatel: okno nebylo uprostřed a přesahovalo obrazovku při měřítku editoru): `open_centered()` –
velikost 1320 × 800 × měřítko, nejvýš 92 % okna editoru (`popup_centered_clamped`), minimum 1040 × 640, po zobrazení
znovu vystředit (nativní okno podle polohy okna editoru). Vydáno jako 2026.12.96.

## ADR-413: Paint – chytrý výběr objektu, odstranění objektu (výplň podle obsahu), vyříznutí do nové vrstvy (2026-12-10)
Uživatel: „přidej ještě nástroje smart select a odstranění / vyříznutí objektu“.
- **C++ `APGEPaintSmart`** (`module/apge_paint_smart.{h,cpp}`, registrováno v register_types.cpp):
  - `object_mask(rgba, w, h, rect, seeds)` – zjednodušený GrabCut: zmenšení na ≤ 320 px, barevné modely popředí /
    pozadí (histogram 16³ vyhlazený 3×3×3), pravděpodobnost vyhlazená podle hran (váhy exp(−β·Δbarva²)), 5–7 iterací,
    souvislé oblasti (se semínkem / největší), zaplnění děr; v plném rozlišení u hrany rozhodne barva (průměr
    objektu a pozadí v okolí 5 × 5) → měkký okraj. Obdélník prázdný = celý obraz (pozadí = 6 % pruh u okraje),
    semínko = bod kliknutí.
  - `inpaint(rgba, w, h, mask)` – výplň podle obsahu: výřez díra + okolí, díra o 2 px větší, pyramida do ~8 px,
    nejhrubší úroveň difuzí, pak na každé úrovni PatchMatch (záplata 7 × 7, jemná 5 × 5; šíření + náhodné hledání)
    a hlasování (vážený průměr překrývajících se záplat); měkký okraj masky se prolne s původními pixely.
- **GDScript:** `PtSelect.select_mask_image()`, `select_object()`, `draw_disc()`, `selection_mask()`;
  plátno `smart_select()`, `remove_with_mask()`, `remove_selection()`, `remove_stroke()`; obrazovka `cut_out_object()`.
- **Nástroje:** Smart select (obdélník kolem objektu / kliknutí na objekt, Shift = přidat, Alt = ubrat; volby: vzorek
  ze všech vrstev / aktivní, Select Subject, Remove, Cut Out to Layer) a Remove (přetřít objekt štětcem masky, puštění
  = výplň podle obsahu; velikost 4–400 px; Remove selection).
- **Menu a zkratky:** Edit › Remove Object (Content-Aware Fill) Ctrl+Shift+Backspace, Select › Select Subject,
  Layer › Cut Out Object to New Layer Ctrl+Shift+J (objekt do vrstvy „Object“ nad aktivní, díra se vyplní; jeden krok
  Zpět). Ikony PtSmartSelect (složená z PtSelRect + jiskry) a PtSmartPatch.
- Pracuje se na aktivní malířské vrstvě (Remove) / složeném obrazu nebo vrstvě (Smart select).
Ověření: `tests/paint/paint_smart_test.gd` (15 kontrol: výběr obdélníkem / kliknutím / Select Subject IoU 1,00 na
testovací scéně, Remove výběru i tahem, Zpět, Cut Out – nová vrstva s objektem, díra vyplněná, Zpět); vizuálně na
obrázcích z Gemini (koule, auto): výběr ~10–25 ms, výplň 150–300 ms. Všech 15 testů Paintu (367 kontrol) prošlo.
Neověřeno v GUI na Windows. Vydáno jako 2026.12.96 (jen GitHub), spolu s opravou polohy editoru štětců.

## ADR-414: Paint přejmenován na Tinkt – nové logo, ikona a obálky z Gemini (2026-12-11)
Uživatel: „vymysli nové jméno pro Paint Studio, něco originálního ve stylu ostatních nástrojů“. Návrhy: Tinkt
(tint + ink), Pigmo, Smeer, Gessa; uživatel vzal Tinkt a dodal grafiku (Downloads\APGE\Tinkt).
- **Grafika** (`apge_native/cut_tinkt_gemini.py`): paint/art/PaintLogo.png (logo do lišty, pozadí → alfa),
  tools_hub/icons/tool_paint.png (znak bez dlaždice), paint/art/paint_hero.jpg + paint_capsule.jpg a
  tools_hub/covers/paint_hero.jpg (1380 × 645) + paint_capsule.jpg (848 × 1272). Barvy beze změny (modrá + oranžová).
- **Jméno:** hlavní obrazovka editoru „Tinkt“ (C++ `get_plugin_name`, holder), Tools Library (th_registry name +
  screen), `pt_screen.gd` name, hlášky (obnova autosave, tablet), popis v .kra / paletách „APGE Tinkt“, odkazy
  v Klay (Tinkt › Settings › Tablet Settings). Interní názvy (složka paint/, třídy Pt*, id „paint“, testy) beze změny,
  aby se nerozbily projekty ani uložená nastavení (oblíbené v Tools Library jdou podle id).
Ověření: testy Paintu (home, p1, p6, formats, smart) prošly, snímek lišty s logem TINKT. Neověřeno v GUI na Windows.
Nevydáno – čeká na pokyn uživatele.

## ADR-415: Brikk – nový vzhled podle návrhu z Gemini, fotografické materiály (2026-12-11)
Uživatel: „stejný grafický rework pro Brikk + vylepšit a přidat, co by se hodilo“. Volby uživatele: akcent cihlově
oranžová, realistický styl, novinky a (zchátrání / ruiny), c (půdorys 2D s kótami), f (ploty, zábradlí, balkony, terasy,
sloupy, trámy), g (katalog oken a dveří ve stylech + vlastní modely i z Klay), h (tapety, obklady, lišty); začít vzhledem.
Grafika v Downloads\APGE\Brikk (návrh okna, 2 listy ikon, logo, materiály, předlohy budov, katalog oken a dveří).
- **Grafika** (`apge_native/cut_brikk_gemini.py`): 45 ikon `brikk/icons/Bk*.png` (128 px, i pro budoucí novinky:
  Fence, Railing, Balcony, Column, Beam, Porch, Tiles, Trim, CustomModel, KlayModel, Decay, Boarded, Debris, PlanView,
  Measure, Label…; SVG zůstávají jako záloha), `brikk/art/BrikkLogo.png`, `BrikkMascot.png`, `art/templates/*.jpg`
  (8 předloh budov) a `art/parts/*.jpg` (24 oken a dveří) pro další fáze, `tools_hub/icons/tool_brikk.png` (maskot),
  `tools_hub/covers/brikk_hero.jpg` + `brikk_capsule.jpg`. `gen_brikk.py` balí i .png / .jpg.
- **Vzhled karty** (`ui/bk_screen.gd`): ACCENT `#e8704a`, grafitová paleta (BG_BAR / BG_RAIL / BG_SIDE / BG_CARD),
  logo v liště, lišta nástrojů ve 3 sloupcích s ikonou a popiskem (styl „rail“), přepínače pohledu s popisky,
  štítek trojúhelníků vpravo, nadpisy sekcí verzálkami, tmavý stavový řádek, úvodní obrazovka s logem.
- **Plovoucí lišta nad pohledem:** krok přichycení 0.1 / 0.25 / 0.5 / 1 m (`BkBuilding.GRID` je teď `static var`,
  mřížka se překreslí), Angle 45° (vypnuto = libovolný úhel zdí), Grid (skrýt mřížku), Frame.
- **Náhled** (`ui/bk_view.gd`): tmavé pozadí, filmické tónování, SSAO, stíny slunce.
- **Fotografické materiály** (`core/bk_materials.gd`): 16 nových klíčů z listu Gemini (brick_red_photo, brick_old,
  plaster_white_photo, plaster_cracked, wood_siding_photo, wood_siding_weathered, concrete_photo, stone_wall,
  wallpaper_floral, floor_planks_photo, floor_tiles_terracotta, floor_carpet, floor_concrete, roof_tiles_photo,
  roof_shingles_photo, roof_metal_rusty); textury 256 px bezešvé (prolnutí s posunutou kopií), filtrované s mipmapami,
  osvětlení po pixelech. Nové budovy je mají jako výchozí; staré klíče (PS1) beze změny, existující budovy vypadají stejně.
Ověření: testy Brikku (core, decal_bake, sculpt, ui, v2–v6: 193 kontrol) prošly, snímky karty s fotografickými
materiály a řezem. Neověřeno v GUI na Windows. Nevydáno – čeká na pokyn uživatele (spolu s ADR-414 jako 2026.12.97).
Další fáze: a, c, f, g, h podle volby uživatele.

## ADR-416: Brikk – ploty, zábradlí, sloupy, trámy, terasa / veranda / balkon (2026-12-11)
Volba uživatele f. Nová data `BkBuilding.structs` (kind fence / railing / column / beam / deck, `pts` = lomená čára / bod /
obrys, výchozí vlastnosti `struct_defaults`), uložení v `to_dict` / `from_dict`, mazání, patra, `bounds`.
- **Síť** (`bk_builder.gd` `_struct`): plot (styly Picket / Boards / Rails, sloupky po `spacing`), zábradlí (Balusters /
  Bars / Glass, výška a základna), sloup (Square / Round / Classic s patkou a hlavicí, výška 0 = do stropu), trám pod
  stropem, deck (terasa a veranda plné až k zemi, balkon jako deska v patře; zábradlí jen na hranách, které neleží podél
  zdi – `deck_free_edges`; veranda se sloupky do stropu). Pomocníci `_bx`, `_bar`, `_cyl`. Štítky `{kind: "struct",
  field}` → malování štětcem (mat / post_mat / rail_mat).
- **Karta:** nástroje Fence (K), Column (C), Balcony (L) s podtypy, výběr / vlastnosti / mazání / Zpět; výchozí dům
  a štíty nových střech ve stejném materiálu jako vnější zdi (fotografické).
Test `tests/brikk/brikk_struct_test.gd` (23).

## ADR-417: Brikk – lišty a pásy (tapety, obklady, lišty) (2026-12-11)
Volba uživatele h; malování částí zdí (oblast, štětec, pás) už bylo (ADR-307). Nově: výška soklové lišty
(`trim_h_a` / `trim_h_b`, volba Skirting height), „Whole room“ – lišta i pás na všechny vnitřní zdi místnosti jedním
kliknutím, předvolby pásů Wall tiles (obklad do 1,4 m), Chair rail (0,9 m), Crown (pod stropem) vedle Plinth / Stripe /
Cornice (`BAND_PRESETS`). Test v `brikk_decay_test.gd`.

## ADR-418: Brikk – zchátrání a ruiny (2026-12-11)
Volba uživatele a. `BkBuilding.decay` {amount, dirt, broken, boarded, debris, seed}, zeď může mít vlastní `decay`.
- **Materiál** `dk|<materiál>|<procenta>` (`BkMaterials.decay_material`, shader `DECAY_SHADER`): špína a stékání,
  mech dole a na horních plochách, praskliny z fotografie popraskané omítky – vše v souřadnicích budovy (s budovou se
  nehýbe); zdi podle zdi, střechy a venkovní prvky podle budovy, podlahy 60 %.
- **Okna a dveře:** rozbitá okna (střepy v rozích), zabedněná okna a dveře (prkna zvenku, dveře křížem), sutiny u zdí
  (cihly / prkna / omítka podle materiálu zdi); náhoda podle `seed` („New random look“).
- **Karta:** nástroj Decay (J): hodnota budovy, přepínače, klik na zeď = vlastní hodnota, Alt+klik = zpět; pole Decay ve
  vlastnostech zdi. Test `tests/brikk/brikk_decay_test.gd` (13).

## ADR-419: Brikk – katalog oken a dveří ve stylech + vlastní modely (2026-12-11)
Volba uživatele g. `BkBuilder.OPENING_STYLES` – 10 oken (Modern, Wide, Floor to ceiling, Cottage s okenicemi, Small
square, Sash, Leaded, Broken glass, Boarded up, Empty frame) a 11 dveří (Modern s proskleným pruhem, Glass, Wooden
plank, Barn, Double, Victorian, Carved, Garage, Rotten, Boarded up, Kicked in); otvor má `style`, stavba
`_styled_opening` (rám, mřížka, sklo, okenice s lamelami, parapet, křídla, kazety, vzpěry, vyvrácené křídlo).
Nové barvy `paint_*` (bílá, antracit, zelená, červená, námořnická). Katalog jako dlaždice s náhledy z Gemini
(`art/parts/*.jpg`) v nastavení nástroje, styl i ve vlastnostech otvoru. Vlastní modely: dlaždice modelů z projektu
(ikona Klay, když vedle leží .klay), „Add model…“ (soubor v projektu se použije, .glb / .gltf zvenku se zkopíruje do
`res://brikk/parts/<druh>s`), „New in Klay“. Kulaté, obloukové a arkýřové okno nejsou procedurální – udělat v Klay.
Test `tests/brikk/brikk_plan_catalog_test.gd`.

## ADR-420: Brikk – půdorys 2D s kótami (2026-12-11)
Volba uživatele c. Tlačítko Plan / Tab: pravoúhlý pohled shora (`bk_view.gd` `set_plan`, pravé i prostřední tlačítko
posouvá, kolečko přibližuje), automaticky řez zdí; vrstva `_draw_plan` – kóty každé zdi zvenku (vynášecí čáry,
značky, délka v m), celkové rozměry budovy, název a plocha místnosti (pole Room name ve vlastnostech podlahy).
Nástroje fungují i v půdorysu. Test `tests/brikk/brikk_plan_catalog_test.gd` (12).
Ověření ADR-416–420: všechny testy Brikku 241 kontrol prošly, snímky (veranda, balkon, ploty, zchátralý dům, katalog,
půdorys). Neověřeno v GUI na Windows. Nevydáno – čeká na pokyn uživatele (s ADR-414 a 415).

## ADR-421: ikona nových projektů = ikona enginu (2026-12-11)
Uživatel: „defaultní ikonky nových projektů ať jsou ikonka enginu“. `tools/engine_build/brand/DefaultProjectIcon.svg`
(PNG 256 px z `apge_icon.ico` vložené do SVG 128 × 128) se při `apply_apge_brand.py` kopíruje do `editor/icons/`;
editor ji zapíše jako `icon.svg` každého nového projektu a seznam projektů ji ukáže u projektů bez ikony.
Existující projekty si ikonu nechávají (jejich `icon.svg`). Ikona Brikku v Tools je od ADR-415 maskot (domek).
Neověřeno v GUI. Nevydáno (součást 2026.12.97).

## ADR-422: Materials přejmenován na Mattr – logo, ikona, obálky z Gemini (2026-12-11)
Uživatel: „vymysli jméno a nové logo pro Materials“. Mattr (matter + material), jantarová zůstává. Grafika
z Downloads\APGE\MaterialsTool (`apge_native/cut_mattr_atlass_gemini.py`): `materials/art/MattrLogo.png` (koule ze čtyř
materiálů + nápis, v liště místo koule a textu MATERIALS; v liště zůstala jen značka „● unsaved“), `MattrMark.png`,
`tools_hub/icons/tool_materials.png`, `tools_hub/covers/materials_hero.jpg` + `materials_capsule.jpg`.
Jméno: C++ `get_plugin_name` / holder „Mattr“, Tools Library (name, screen, tagline Material Studio), `mt_screen.gd`,
odkazy v Brikku, Klay, Landscape (Terrain layers), knihovně dekálů a generátoru světa. Interně beze změny (složka
materials/, třídy Mt*, id „materials“, res://materials).

## ADR-423: World přejmenován na Atlass – nový vzhled a rozložení (2026-12-11)
Uživatel: „kompletně předělat nástroj World (grafiku a UI)“; volby: jméno Atlass, světle zelená, Megascans pryč,
rozložení: velká mapa uprostřed, lišta sekcí vlevo, vlastnosti vpravo. Grafika z Downloads\APGE\WorldTool: 36 ikon
`worldgen/icons/Wd*.png`, maskot `worldgen/art/AtlassMascot.png`, logo `AtlassLogo.png` (maskot + nápis ATLASS
v Montserrat Bold, podtitul APGE WORLD STUDIO), 12 náhledů biomů `worldgen/art/biomes/*.jpg`, `tool_world.png`,
obálky `world_hero.jpg` (návrh okna) + `world_capsule.jpg`. `gen_worldgen.py` balí i .png / .jpg; C++ je čte přímo
z vložených souborů (`wd_art`).
- **C++ `apge_world_editor.cpp`:** akcent `#7ed492`, grafitová paleta (WE_BG / WE_CARD / WE_FIELD); horní lišta
  (logo, stav terénu, rychlé akce Import / Generate / Optimize → `open_section`, svázané i pro skripty); lišta sekcí
  vlevo s ikonami nahoře a popisky (Overview, Generate, Import, Optimize; Megascans skrytá – samostatný nástroj);
  Overview = velká mapa světa v kartě + vpravo karty Terrain, World data, údaje, Regions; mapa s jemnou mřížkou
  a zeleným výběrem; nadpisy stránek s ikonou, karty Optimize s nadpisy sekcí.
- **Generate (`worldgen/ui/wg_screen.gd`):** mapa v kartě, plovoucí lišta s ikonami (Preview, 3D, Paint biome, Erase,
  Clear), karty s ikonami, seznam biomů s fotografickými náhledy (i v nabídce předvoleb).
- Jméno: `get_plugin_name` „Atlass“, Tools Library (name, screen, tagline World Studio, nový popis), tlačítko mapy
  v Landscape, hlášky. Interně beze změny (id „world“, třídy APGEWorld*).
Ověření: snímky editoru (Linux build, xvfb) – Tools Library s ikonami Atlass / Brikk / Mattr, Atlass Overview,
Generate s náhledem světa, Import, Optimize, Mattr. Neověřeno v GUI na Windows. Nevydáno (2026.12.97).

## ADR-424: Story – zjednodušené UI, nový vzhled z Gemini (2026-12-11)
Uživatel: „kompletní rework UI pro zjednodušení nástroje Story“. Jméno zůstává Story (uživatel jiné nezvolil),
akcent fialová `#a77cf2`, grafitová paleta. Grafika z Downloads\APGE\StoryTool (`apge_native/cut_story_gemini.py`):
36 ikon `story/icons/St*.png`, logo `story/art/StoryLogo.png` (maskot knížka + nápis STORY v Montserrat Bold),
`StoryMascot.png`, 10 šablon `story/art/templates/*.jpg`, 8 portrétů `story/art/portraits/*.jpg`, `tool_story.png`,
obálky `story_hero.jpg` + `story_capsule.jpg`; `gen_story.py` balí i .png / .jpg.
- **Rozložení (`ui/st_screen.gd`):** horní lišta (logo, název příběhu, Zpět / Znovu, štítek počtu problémů → Check,
  hledání, Scene, jediné fialové „+ New“ pro questy ze šablon / dialogy ze šablon / postavu / kapitolu, zelené Play from
  here, uložit); vlevo lišta režimů Story, Quests, Dialogues, Characters, Variables, Check; vpravo inspektor (původní
  stránky questu, postavy, příběhu) s patičkou posun / kopie / smazání; dole stavový řádek s počty. Osnova (strom)
  a postranní panel zrušeny.
- **Story:** storyboard – sloupce kapitol s kartami questů (obrázek podle typu prvního kroku, kroky jako štítky,
  odznaky Start / Auto / Not linked), šipky řetězce next_quest, „+ Add quest“ v kapitole, „+ New chapter“; prázdný
  příběh nabídne šablony. Klik = úprava, dvojklik = Play from here.
- **Quests:** šablony s obrázky + všechny questy jako karty v pořadí příběhu.
- **Dialogues:** seznam s portréty, uprostřed přepínač Chat / Script / Graph. Chat = scénář jako bubliny (portrét,
  jméno v barvě postavy, štítky voice / anim), volby jako tlačítka se šipkou na návěští, podmínky a akce jako pilulky;
  klik na řádek → inspektor (mluvčí, text, hlas s výběrem a poslechem, animace, kamera, smazání); spodní řádek: mluvčí,
  text + Enter (vloží za vybraný řádek, střídá mluvčího), + Choice (dvě odpovědi s návěštími), + Action (12 akcí).
  Vše se zapisuje do scénáře a čte znovu (`model.reparse`), scénář i graf zůstaly.
- **Characters:** karty s portrétem a počtem replik; 8 hotových portrétů – klik přidá postavu a portrét zkopíruje do
  `res://story/portraits/` (exportuje se s hrou). Postava bez portrétu = kruh v její barvě.
- **Variables:** stránka proměnných přes celé okno. **Check:** seznam problémů (klik otevře místo) a tahák.
Test `tests/story/story_ui_test.gd` (13 kontrol), snímky storyboardu, chatu, postav, questů a karty v editoru
(Linux, xvfb). Neověřeno v GUI na Windows. Nevydáno.

## ADR-425: Particles přejmenován na Embr – nový vzhled podle návrhu z Gemini (2026-12-11)
Uživatel: „rework a zmodernizování particles, vymysli mu moderní jméno“. Jméno **Embr** (viditelné jméno karty,
pluginu a v Tools; interně dál `particles/`, Pt*, id „particles“, `res://particles/`, `APGEParticles`), akcent
zůstává oranžová `#ff8a3d`, grafitová paleta. Grafika z Downloads\APGE\Embr (`apge_native/cut_embr_gemini.py`):
36 ikon `particles/icons/Fx*.png`, logo `particles/art/EmbrLogo.png` (maskot plamínek + EMBR + APGE VFX STUDIO),
`EmbrMascot.png`, 36 náhledů předloh `particles/art/thumbs/<id>.jpg`, `tool_particles.png`, obálky
`particles_hero.jpg` + `particles_capsule.jpg`; `gen_particles.py` balí i .png / .jpg.
- **Rozložení (`ui/pt_screen.gd`):** horní lišta (logo, název efektu, ● unsaved, New / Open / Save / Add to scene,
  Zpět / Znovu; uprostřed přehrávání: pauza, restart, smyčka jednorázových efektů, rychlost; vpravo štítek výkonu).
  Vlevo knihovna se štítky kategorií (All / Fire & Smoke / …) a kartami s obrázkem, aktuální předloha zvýrazněná.
  Uprostřed náhled s překryvem FPS · Emitters · Particles a pozadím Dark / Sky / Grid / Checker, pod ním časová osa
  emitorů (ADR-426). Vpravo karty modulů s ikonami, přepínačem zapnutí, náhledem barvy během života (pruh na
  šachovnici), křivkou velikosti a náhledem textury.
- C++ `module/apge_particles_editor.*`: plugin a holder „Embr“; Tools registry: jméno / obrazovka „Embr“.
Test `tests/particles/embr_test.gd`, snímky karty a Tools v editoru (Linux, xvfb). Neověřeno v GUI na Windows.

## ADR-426: Embr – fotografické textury, vrstvy emitorů, sub-emitory, měřič výkonu (2026-12-11)
- **Fotografické textury:** z Gemini (černé pozadí → alfa z jasu, barva bez předpronásobení, okraje buňky do
  průhledna) `particles/art/textures/`: atlasy `smoke_atlas`, `fire_atlas` (4 × 4, 512 px) + 16 samostatných
  (jiskra, uhlík, záblesk výstřelu, rázová vlna, krev ×2, kapka, koruna šplouchnutí, prach, hlína, třísky, sklo,
  list, popel, jedovatý obláček, runa). Render › Sprite má nové volby `smoke_photo`, `fire_photo`, `spark_streak` …
  (`PtSprites.PHOTO`). Atlas = každá částice náhodný snímek 4 × 4 (`PtBuilder.frames`). V náhledu se textura čte
  z doplňku; při uložení se zapíše do projektu jako `res://particles/textures/<jméno>.res`
  (PortableCompressedTexture2D bezztrátově, `keep_compressed_buffer`), scéna na ni odkazuje – žádný import, exportuje
  se s hrou. Oprava enginu (`apply_apge_native.py`): `PortableCompressedTexture2D.set_size_override` při načítání
  .res volal RenderingServer před vytvořením textury („tex is null“).
- **Vrstvy:** `effect["layers"]` = další emitory `{name, enabled, delay, sub, sub_amount, modules}`
  (`PtEffect.new_layer / layers / normalize_layer`); hlavní emitor je efekt sám (`main_name`). Builder je postaví jako
  dětské GPUParticles; zpoždění přes AnimationPlayer „LayerDelays“ (autoplay „start“, klíč `emitting`), bez skriptu.
  **Sub-emitor:** vrstva se `sub` = „end“ / „collision“ se nastaví jako `sub_emitter` hlavního emitoru
  (`sub_emitter_mode`, `sub_emitter_amount_at_end / _at_collision`), sama neemituje; jen jedna vrstva.
  UI: časová osa emitorů (oko = zapnout / vypnout, název = upravit vpravo, pruh od zpoždění po konec života,
  kosočtverec = dávka, „on death / collision“ u sub-emitoru, duplikovat, smazat), „+ Layer“ (prázdná, kopie
  vybraného, jiskry při smrti částic, kouř se zpožděním). Vpravo se upravuje vybraný emitor (`_cur()`), u vrstvy
  karta Layer (jméno, „Starts“ s effect / where particles die / where particles hit, zpoždění nebo počet na částici).
  Náhled: restart a rychlost pro všechny vrstvy, smyčka jednorázového efektu až po doběhnutí všech.
- **Výkon:** `PtEffect.cost` – součet částic všech zapnutých emitorů (sub-emitor × počet na částici), hrubý odhad ms
  (stopy dražší); štítek zelený < 3000, oranžový < 8000, jinak červený. Odhad, ne měření.
Starší efekty bez vrstev se otevírají beze změny (`normalize`).

## ADR-427: Embr – nové předlohy a fotografické verze starých (2026-12-11)
Nové: **Molotov fire** (+ vrstvy Glass a Smoke), **Flamethrower** (+ Black smoke, kolize stop), **Toxic gas**,
**Falling ash**, **Breaking glass**, **Smoke grenade** (38 předloh). Vrstvy v předlohách (`"layers"` v PRESETS,
`PtLibrary.make`): Campfire (+ Smoke se zpožděním, Embers), Explosion (+ Fireball, Shockwave, Debris sparks).
Fotografické textury dostaly Campfire, Explosion, Sparks, Chimney smoke, Car exhaust, Ground fog, Waterfall mist,
Falling leaves, Hit: dirt, Muzzle flash. Neověřeno v GUI na Windows. Nevydáno.

## ADR-428: Klay Sculpt jako v ZBrush – sochat jde cokoli, nativní jádro (2026-12-11)
Uživatel: „předělej v Klay Sculpting stejně jako to má ZBrush a abych nemusel přímo přidávat tvary na sculpting, ale
mohl to používat na cokoli, co přidám; nastuduj si, jak to funguje v ZBrush“. Podle dokumentace ZBrush (Maxon:
Sculpting Brushes, Draw palette – Draw Size / Focal Shift / Z Intensity / ZAdd–ZSub, Masking, Polygroups, DynaMesh,
Sculptris Pro, klávesové zkratky).
- **Nativní jádro `APGESculptMesh` (C++ `module/apge_sculpt.*`):** vrcholy, barva, kanály materiálu, maska ve
  vrcholech, polyskupiny a skrytí po trojúhelnících; CSR topologie, bloky trojúhelníků s obálkou (Morton). Štětce
  `dab`: standard, clay, clay_buildup, dam_standard, inflate, pinch, flatten, trim_dynamic, hpolish, layer (výška
  z pozice na začátku tahu, nesčítá se), smooth, mask, paint, channel; volby focal (Focal Shift), zsub, alpha
  (round / square / noise), backface (Backface mask). Move / Move Topological (jen souvislá část povrchu od zásahu)
  `move_begin/update/end`, SnakeHook `snake`, Sculptris Pro `tessellate` (červeno-zelené dělení dlouhých hran pod
  štětcem), `densify`, Loop `subdivide`, DynaMesh `remesh` (obsazenost mřížky paritou paprsků, otevřená síť =
  slupka, rozmazání, surface nets, promítnutí na původní povrch a přenos barvy / kanálů / masky / skupin), maska
  (fill, invert, blur, sharpen, grow / shrink), skupiny (group_masked = Ctrl+W, hide_group / izolace, show_all,
  hide_masked), `mesh_arrays` (maska ztmavená, barvy skupin). `klay/core/klay_sculpt.gd` je tenký obal se starým
  rozhraním (stroke / grab / verts…), takže starší kód i testy fungují.
- **Sochat jde cokoli:** `KlayDocument.to_sculpt` převádí kostku, síť i celou skupinu **přesně** (dřív náhradní
  koule / kvádr): `KlayBuilder.element_soup` → svaření → zhuštění na rovnoměrné hrany (Detail = dílků na nejdelší
  straně, výchozí 64) → barva a kanály z textury Klay (`transfer_texture`); každý zdrojový prvek = polyskupina,
  originály se skryjí. Přepnutí do Sculpt s vybraným objektem ho rovnou převede, klik na jiný objekt v režimu Sculpt
  ho převede / vybere (jako SubTool v ZBrush). **Import modelu** (`import_sculpt`): .glb / .gltf / .obj / .tscn /
  .res / .mesh z projektu – všechny MeshInstance3D, barva z albeda (textura po rozích nebo barva), povrch = polyskupina.
- **UI (`klay_screen.gd`, Sculpt):** 17 štětců v mřížce, ZAdd / ZSub, Draw Size, Z Intensity, Focal Shift, Alpha,
  tlak pera, Backface mask, Lazy Mouse; Symmetry X / Y / Z (střed = pivot nebo střed tvaru) + Radial 1–16×;
  Masking (Invert, Clear, All, Blur, Sharpen, Grow, Shrink); Polygroups (zobrazit, Group masked, Hide masked,
  Show all); Geometry (Sculptris Pro + Detail, DynaMesh s rozlišením, Divide, Smooth all), Import model…, Low-poly.
  Klávesy jako ZBrush: Alt = ZSub, Shift = Smooth, Ctrl = maska (Ctrl+Alt maže), Ctrl+klik na model = rozmazat
  masku (Ctrl+Alt+klik = zostřit), Ctrl+klik do prázdna = obrátit masku, Ctrl+Shift+klik na polyskupinu = jen ona
  (+Alt = skrýt ji), Ctrl+Shift+klik do prázdna = ukázat vše, Ctrl+W, Ctrl+I, Ctrl+A / Ctrl+Shift+A, Ctrl+D,
  X = symetrie, Shift+F = polyskupiny, [ ] = Draw Size. UV atlas je v Sculpt schovaný.
- Ukládání: nové pole prvku `s_mask`, `s_groups`, `s_hidden` (PackedByteArray se kóduje jako ostatní packed pole).
- Chybí proti ZBrush (možné další kroky): úrovně dělení s přenosem detailu (D / Shift+D), ZRemesher, vrstvy,
  Move se symetrií, vlastní alfy z obrázků, křivkové štětce, Clip / Insert mesh, nové ikony štětců z Gemini
  (teď se opakují ikony Klay).
Test `tests/klay/klay_zbrush_test.gd` (31 kontrol; cloud: projekt vgtest, klay jako `res://addons/apge_klay`),
všechny dosavadní testy Klay a Brikku beze změny (klay_mesh_test a klay_merge_tile_test selhávají i dřív).
Neověřeno v GUI na Windows. Nevydáno.

## ADR-429: Story – pořadí questů přetažením (2026-12-11)
Uživatel: „přidej ještě do Story možnost drag and drop přesouvání pořadí questů“. Karty questů na storyboardu
i v režimu Quests jdou chytit a pustit (`set_drag_forwarding` v `_quest_tile`): před / za jinou kartu (ve sloupci
kapitoly podle výšky, v mřížce Quests podle šířky), nebo na sloupec kapitoly = na její konec; oranžová čára ukazuje
místo. `move_quest(qid, target_id, after, chapter)`: quest převezme kapitolu cílového questu; pořadí příběhu je
řetěz next_quest od start_quest – quest puštěný vedle propojeného questu se do řetězu zapojí (puštěný na začátek se
stane prvním questem), puštěný mezi nepropojené z něj vypadne; řetěz se přepojí podle nového pořadí, pořadí questů
v datech se srovná se storyboardem. Krok jde vrátit (Zpět). Test `tests/story/story_dnd_test.gd` (10 kontrol),
`story_ui_test` beze změny. Skutečné tažení myší neověřeno v GUI. Exe sestavené jako 2026.12.99 (nevydáno).

## ADR-430: Brikk – low-poly modely stylů oken a dveří podle náhledů (2026-12-11)
Uživatel: „udělej mi nové low-poly modely pro předvolby v Brikku“. Katalog oken a dveří (ADR-419) měl náhledy
z Gemini, ale 3D modely byly jen rám + výplň a tři náhledy (oblouk, kruh, arkýř) neměly styl vůbec.
- **Nové styly** (`OPENING_STYLES`, `shape`): `w_arched` (obloukové okno – cihlový oblouk, rám po oblouku, mřížka
  2 × 3, paprsky v nadsvětlíku), `w_round` (kruhové okno – dřevěný kruh, 8 paprsků, středový kruh), `w_bay`
  (arkýř – tři prosklené stěny vystupující 0,5 m, podezdívka s kazetami, stříška, konzoly). Otvor ve zdi zůstává
  obdélník; rohy mezi ním a obloukem / kruhem vyplní zeď (materiály obou stran zdi + ostění) – `_shaped_window`,
  `_bay_window`, pomocné `_wbox` (šikmý hranol v rovině zdi), `_wtri`; `_cur_wall` = stavěná zeď.
- **Lepší stávající modely:** venkovní obložení (`casing`), pilastry s římsou (`pediment`: Victorian, Carved),
  nadsvětlík (`transom`: Victorian), dvoukřídlé dveře se sklem a příčkami a kazetou dole (`double_glazed`), prkenné
  dveře s drážkami a příčnými prkny (`planks`), stájové dveře se Z-vzpěrou a kolejnicí (`track`), garážová vrata
  s drážkami a řadou okének (`garage_windows`), kliky / koule / madlo / kruh (`handle`), posuvné okno se dvěma
  křídly (`sash`), olověné okno s kosočtverečnou mříží a kamenným ostěním (`lattice`), překlad nad malým oknem
  (`lintel`), parapety u zchátralých oken. 24 stylů.
Test `tests/brikk/brikk_styles_test.gd` (7 kontrol), všech 12 dosavadních testů Brikku beze změny; snímky všech
stylů z obou stran zdi (Linux, lavapipe). Neověřeno v GUI na Windows. Nevydáno.

## ADR-431: Embr – předlohy blíž náhledům (2026-12-11)
Uživatel: „zkus přepracovat malinko nějaké particle efekty, aby vypadaly víc jako efekty na obrázcích“. Podle
porovnání vykreslených předloh s náhledy (`art/thumbs`): `PtLibrary.TUNE` přepisuje hodnoty předloh (a vrstvy)
pro Campfire (větší jednotlivé plameny z atlasu místo bílé koule, hustší kouř, víc jisker), Torch (fotografický
plamen + jiskry), Chimney smoke, Car exhaust, Explosion (tmavý kouř, ohnivá koule, větší rázová vlna, víc
úlomků), Flamethrower (větší plameny, proud do strany), Molotov, Smoke grenade, Toxic gas, Rain, Snow, Falling ash,
Falling leaves, Fireflies, Dust, Sparks, Waterfall mist, Bubbles, PS1 fire. Nový parametr modulu Shape **Offset**
(`emission_shape_offset`): déšť, sníh, popel a listí teď padají shora (dřív vznikaly u země a v náhledu nebyly vidět).
Test `embr_test` upraven (vrstvy podle `PtEffect.layers`). Vzhled ověřen jen snímky v cloudu (lavapipe), neověřeno
v GUI na Windows. Nevydáno.

## ADR-432: Klay – šablony vypadají jako jejich náhledy (2026-12-11)
Uživatel: „teď to samé v Klay, chci, aby modely vypadaly jako na obrázku na předlohách“. Porovnání vykreslených
šablon s náhledy `klay/art/tpl_*.jpg` (snímky skriptem `vgtest/tools/render_klay.gd`), úpravy v
`KlayDocument.build_template`:
- **Block:** dál jedna kostka 16 px, stěny namalované jako kámen (2 × 2 bloky, spáry, skvrny – `_paint_stone`).
- **Humanoid:** dál 6 kostek ve skupinách (rig beze změny); namalované vlasy, oči a ústa, ruce, rukávy, pásek,
  kolena a boty (`_paint_band`, `_paint_face_px`), modré oblečení.
- **Tree:** kmen se dvěma větvemi (skupiny s rotací) a pět kulatých korun s fazetkami (`_tpl_blob`, `_tint_faces`).
- **Pine:** šest zubatých pater od tmavé po světlou zelenou. **Bush:** sedm kulatých chomáčů v několika zelených.
- **Door (Brikk):** kamenná zárubeň z kvádrů s obloukem z 7 kamenů (`_tpl_arch`), prkenné křídlo s obloukem
  (`_tpl_arched_slab`, `_paint_planks`), kovové pásové panty a klika; rozměr 0,9 × 2,1 m a počátek beze změny.
- **Window (Brikk):** dřevěný rám s křížem a příčkami, nadpraží a parapet; 1,0 m šířka beze změny.
- **Stairs (Brikk):** kamenné stupně se světlými nášlapy a stupňovitými boky; nic nad horním stupněm (2,8 m).
- **Car (Vehicle):** hatchback se šikmým čelním sklem a zádí (`_tpl_prism`), boční okna (`_tpl_side_window`),
  modrá kapota a přední dveře jako na náhledu; jména skupin pro APGEVehicle (kola, dveře, světla) beze změny.
- **Nová šablona Sculpt:** hliněná koule na podstavci k sochání (náhled `tpl_sculpt.jpg` dosud neměl šablonu).
- Plochy sítí šablon mají normály ven (`_fix_mesh_winding`). Soch: barva vrcholů se v shaderu převádí ze sRGB do
  lineární (sochy byly vybledlé).
Test `tests/klay/klay_templates_test.gd` (18 kontrol); `klay_ui_test` – strom má teď víc tvarů (≥ 3); ostatní testy
Klay beze změny (klay_mesh_test a klay_merge_tile_test selhávají i dřív). Neověřeno v GUI na Windows. Nevydáno.

## ADR-433: Landr – přepracované UI Terrain editoru (2026-12-12)
Uživatel: „… celkovému UI Terrain editoru rework, aby vše bylo přehlednější a mnohem příjemnější na práci“.
Panel „Landscape“ se jmenuje **Landr** (logo z Gemini v hlavičce, akcent `#2ec4b6`). Sedm režimů v mřížce 4 × 2
s ikonami: **Sculpt, Paint, Water, Roads, City, Nature, Objects** (dřívější „Roads“ rozdělen na Water a Roads; volby
typu a šířky cesty sdílí Roads i řeka). Nástroje mají ikony z Gemini (`landr/icons/Ln*.png`, 72 ikon), editorové
ikony jen jako záloha. Obrázky jsou vložené v exe (`gen_landr.py` → `apge_landr_files.gen.h`, loader `ln_art`).
Řez obrázků z Gemini: `cut_landr_gemini.py` (ikony, razítka, náhledy měst, pouliční vybavení, logo, obálky Tools).
Opraveno i zobrazení textů s diakritikou/pomlčkou (předvolby silnic, tipy štětců) – `String::utf8`.

## ADR-434: Landr – pohled shora (mapa) (2026-12-12)
Tlačítko mapy v hlavičce a klávesa **M**: první 3D pohled přepne na ortogonální pohled shora (přes veřejné
`Node3DEditorViewport::set_state`, bez zásahu do enginu), znovu M = zpět do 3D nad stejné místo. V mapě překryv:
mřížka po „hezkém“ kroku, měřítko (m / km) a kompas (sever = −Z), štítek s ovládáním. Všechny kreslicí nástroje
(silnice, bloky, plochy) fungují i v mapě.

## ADR-435: Landr – jednoduché pokládání objektů (2026-12-12)
Režim Objects: nástroje **Place** (jako dřív), **Paint** (rozsyp), **Line** (model podél čáry po rozestupu),
**Grid** (dva protilehlé rohy → mřížka, max 5000 ks), **Erase** (štětec maže objekty Landr / Props i instance
MultiMesh z ploch; Ctrl+Z vrací). Štítky knihovny: **Project** (modely projektu), **Street**, **Nature**,
**Buildings** (vestavěné low-poly modely `landr/core/ln_props.gd`, cesta `landr:<druh>`, sdílené sítě se ukládají
do `res://landr/props/`, náhledy z Gemini / EditorResourcePreview), **Favorites**.

## ADR-436: Landr – nástroje pro města (2026-12-12)
Režim City: **City block** (obrys čtvrti → `ln_gen.city`: ulice v mřížce podle nejdelší hrany + obvodová ulice
jako skutečné silnice APGEWorldPath se srovnáním terénu, parcely, budovy podle zóny residential / commercial /
industrial / farm / park, pouliční vybavení), 9 **předloh měst** s náhledy (vesnice … park – nastaví zónu, rozestup,
šířku a zastavěnost), **Street props** (vybavení podél čáry), **Plaza** a **Parking lot** (srovnání a vydláždění
plochy, lampy, lavičky / zábrany, fontána nebo čáry stání). Výsledek je v uzlu `Landr` ve scéně (silnice v
`Terrain/Roads`); vše z jednoho kliknutí = jedna akce Undo (uzly + výšky + povrch).

## ADR-437: Landr – příroda a razítka terénu (2026-12-12)
Režim Nature: **Fill area** (obrys → les / louka / kameny / keře jako MultiMesh, volitelně natřený povrch pod
nimi) a **Fence / wall** (dřevěný plot, kamenná zeď, živý plot podél čáry). Sculpt: **Stamp** – 16 výškových
razítek z Gemini (kopec, hora, sopka, kráter, kaňon, duny …), velikost = poloměr štětce, úhel = úhel štětce,
Shift = vtlačit; zatím jen pro terén z výškové mapy (ne streamované dlaždice).
Testy: `tests/landr/landr_gen_test.gd` (generátory headless, 0 chyb) a `tests/landr/landr_editor_test.gd`
(v editoru: město, ulice jako silnice, plocha, plot, náměstí, parkoviště, řada, mřížka, guma + Undo, razítko +
Undo – 9/9 OK, snímky panelu a mapy). Ověřeno jen v cloudu (Linux, lavapipe), neověřeno v GUI na Windows. Nevydáno.

## ADR-438: Landr – křižovatky a chodníky jen někde (2026-12-12)
Uživatel: „do Landr možnost vytvářet křižovatky (propojení silnic a chodníků), také možnost dát chodníky jen někam“.
Nový uzel **APGERoadJunction** (`apge_world_path.*`): ramena = konce silnic APGEWorldPath (`arms` [{path, end}]),
plocha se staví sama (`apge_build_junction` v `apge_road.cpp`): asfalt mezi konci ramen se zaoblenými rohy,
rohové obrubníky a chodníky, když chodník mají obě sousední ramena (jinak krajnice a čelo chodníku), kolize;
přestaví se při každé změně silnice (signál `road_rebuilt`). APGEWorldPath: `road_trim_start` / `road_trim_end`
(silnice končí před křižovatkou), `road_sidewalk_spans` [{from, to, side 0/1/2, on}] – chodník jen v úsecích
(s čelem na rozhraní), `sidewalk_at`, `get_road_end`. Landr › Roads: nástroj **Junction** (klik tam, kde se
silnice potkávají / kříží: procházející se rozdělí, konce zkrátí podle úhlu a šířky, přechody pro chodce na
ramenech, terén pod křižovatkou srovnaný) a **Sidewalk** (dva body na silnici: přidat / odebrat chodník na
kliknuté straně nebo obou). Nová silnice se při „Connect to other roads“ napojí sama (konce u jiné silnice a
křížení); City block dělá křižovatky ulic automaticky. Vše jednou akcí Undo (vlastnosti silnic přes `_ln_set`).

## ADR-439: silnice kopírují terén (bez zanořování) (2026-12-12)
Uživatel: „oprav clipování do terénu … aby silnice mohla terén kopírovat a případně si ho trošku vyrovnat pod
vozovkou“. APGEWorldPath `road_follow_ground` (výchozí zapnuto): výška vozovky = terén pod osou lehce vyhlazený
(±4 m), nikdy pod terénem v ose, a příčný sklon podle terénu po stranách (`APGERoadSample.bank`, max 12 %) –
dřív niveleta vyhlazená na 40 m a vodorovný průřez, takže se silnice zanořovala do svahů. Nové
`level_terrain_under()`: terén pod vozovkou (celá šířka s chodníky) srovnaný na její výšku s okrajem do ztracena
2,5 m, natřený povrch, tráva a les pod ní pryč (s Undo). Kreslení silnice / cesty v Landr to dělá ve výchozím
stavu; staré chování (hladká niveleta, zářezy a násypy) je volba „Smooth grade“. Ulice města taky.

## ADR-440: vydání po částech (soubory nad 100 MiB) (2026-12-12)
Balík aktualizace s Landrem má ~102 MB, git nepřijme soubor nad 100 MiB (soubory vydání jdou přes větev
`upload/<verze>`). `make_release.sh` dělí soubory nad 45 MB na `<soubor>.part00`, `.part01` …; workflow
`publish-release.yml` je před vytvořením vydání spojí a ověří `sha256sum -c SHA256SUMS.txt`. Do vydání jdou celé
soubory, instalátor ani aktualizace v enginu se nemění. Ověřeno lokálně (rozdělení + spojení + kontrola SHA);
workflow na GitHubu se ověří prvním vydáním. Testy Landr v editoru 11/11 (vč. křižovatek v městě, kříže a T),
neověřeno v GUI na Windows. Nevydáno.

## ADR-441: Landr – klik bez nástroje = zpět do editoru s Nodes (2026-12-12)
Uživatel: „když nemám vybraný nástroj, nebo mám Roads, ale žádný nástroj silnic, a kliknu někam do scény, tak jdu
z nástroje pro editování zpátky do editoru s nodes“. Bez zvoleného nástroje (v jakémkoli režimu) levý klik do 3D
pohledu (bez tažení a modifikátorů) projde editoru: vybere se uzel pod kurzorem a Landr se zavře (Scene, Inspector
a ostatní panely zpět); klik na samotný terén nebo do prázdna výběr zruší (`_leave_after_click`). Při odchodu se
vypne pohled shora (mapa) a vrátí 3D pohled. Test v editoru (`_landr_test` −2) 12/12. Neověřeno v GUI na Windows.
Nevydáno.

## ADR-442: silnice – víceproudé s dělicím pásem, svodidla, mosty v profilu (2026-12-12)
Uživatel: „… přidej možnost tvořit mosty a víceproudové silnice, možnost přidání svodidel“. `APGERoadProfile`:
**dělicí pás** (`median_m`, `median_type` natřený / obrubníky a tráva / betonová svodidla, vlastní materiál či
textura), pruhy se rozestoupí (`lane_boundary_x`), čáry po okrajích pásu, šipky a stopčáry podle pruhů;
**svodidla** (`guardrail_left/right`, typ ocelové se sloupky / betonové New Jersey / vlastní model po rozestupu,
odsazení, materiál); **most** (`bridge_deck_m`, rozestup pilířů, vlastní model pilíře – natáhne se k zemi,
zábradlí vestavěné nebo vlastní model, materiál / textura desky). Vlastní modely jdou jako MultiMesh
(`APGERoadBuild.inst_meshes`). Nové předvolby: Divided road 4 + grass median, Highway 6 + median barrier,
Expressway 4 + guardrails. Generované textury `grass`, `concrete`, ocelový materiál.

## ADR-443: Landr – mosty, svodidla v úseku, vzhled a modely silnic (2026-12-12)
APGEWorldPath: `road_bridge_spans` [{from, to}] – v úseku rovná deska mezi výškami konců (nesleduje údolí), bez
příčného sklonu, pilíře do terénu (`APGERoadSample.ground`), terén pod mostem se nesrovnává a co by most
prorazilo, se pod deskou sníží (`carve_terrain_under_bridges`); `road_guardrail_spans` – svodidla jen v úsecích.
Landr › Roads: nástroje **Bridge** a **Guardrail** (dva body na silnici, Add / Remove, strana), sekce **Look &
models**: textury vozovky, chodníku, obrubníku, dělicího pásu a mostu, dělicí pás a typ, svodidla a jejich model,
model podél silnice (lampy…) a rozestup, model pilíře a zábradlí; platí pro nové silnice a tlačítky „Apply to
selected roads“ / „Apply to all roads“ (s Undo). Vše dál upravitelné v Inspectoru (profil silnice).

## ADR-444: Landr – vlastní modely místo vestavěných (2026-12-12)
Uživatel: „… nastavování custom modelů, možnost si vypnout předem udělané modely a používat čistě ty, co si tvůrce
vytvoří“. Sekce **My models** (City, Nature, Objects): ke každému druhu (lampa, lavička…, stromy, kameny, keře,
budovy, segment plotu / zdi / živého plotu) a k budovám zón (residential / commercial / industrial / farm) jde
přiřadit vlastní scény nebo sítě (vybrané ve FileSystem; víc = náhodně); přepínač **Use built-in Landr models**
– vypnuto = používají se jen vlastní modely, druhy bez nich se přeskočí a vestavěná knihovna v Objects se schová.
Uloženo v metadatech projektu (`landr` / `slots`, `builtin`); `ln_gen.gd` (`custom`, `builtin`, `_custom_node`,
`_mesh_for`). Vlastní scény se vkládají jako instance (děti nedostanou vlastníka – opraveno i u Line / Grid).
Testy v editoru 17/17 (dálnice s pásem a svodidly, most, svodidla v úseku, jen vlastní modely v ulicích a městě).
Neověřeno v GUI na Windows. Nevydáno.

## ADR-445: Mattr – uložení upraveného materiálu bez chyby „file in use“ (2026-12-12)
Uživatel: po změně textury existujícího materiálu a Uložit hlásil editor „Unable to write to file …
building_1_textures\source_albedo.png / building_1.png, file in use, locked or lacking permissions“ a úprava se
neuložila. Příčina: Uložit přepisoval stejná jména (`source_<kanál>.png`, `<jméno>.png`), která editor zároveň
importoval (velká fotka – import drží soubor otevřený), na Windows nejde soubor nahradit. Oprava:
`own_sources` nikdy nepřepisuje – stejný obsah (MD5) použije existující soubor, jinak nové volné jméno
`source_<kanál>_<n>`; nové zdroje i PNG albeda dostanou `.import` s `importer="skip"` (Mattr, Klay i Brikk je čtou
přímo z disku, editor je zbytečně neimportuje); `prune_sources` po uložení smaže nepoužívané staré zdroje
(zamčené při dalším otevření); PNG albeda přes `save_png_safe` (když je zamčené, uloží se vedle `<jméno>_<n>.png`
a materiál se uloží i tak). `load_image` u „skip“ souborů nečte import. Existující importované PNG se nemění
(mohou být použité ve scénách). Test `tests/materials/mattr_save_lock_test.gd` (9 kontrol). Neověřeno v GUI na
Windows (zámek souboru v cloudu nejde nasimulovat). Nevydáno.

## ADR-446: Klay – rozložení režimu Paint (velký 3D pohled) (2026-12-12)
Uživatel: „uprav v Klay rozložení UI při režimu kreslení, takto nejde nic posunout a na model se nedá přímo
kreslit, okno s 3D náhledem je moc malé“. Příčina: lišta nástrojů malování byla v panelu 2D textury vedle pohledu
a její šířka vynutila široký panel – 3D pohled se smrštil na proužek a dělič nešel posunout. Nově: nástroje
malování (štětce, barvy, velikost, kanál, tvar, sprej, tlak, vyhlazení, stín, guma, detail, paleta) jsou v liště
přes celou šířku nad pohledem (zalamuje se), vedle 3D pohledu zůstane jen 2D textura (užší, poměr 1 : 0,6,
dělič táhnutelný, min. 200 px) s tlačítkem **2D texture** pro schování (celá šířka na malování po modelu); panel
knihoven textur dole má svou výšku a pohled dostane zbytek. Testy klay_ui / klay_paint / klay_decal OK, snímek
editoru. Neověřeno v GUI na Windows. Nevydáno.

## ADR-447: Brikk – živý 3D náhled při kreslení (2026-12-12)
Uživatel: „když kreslím schody nebo jakékoli jiné doplňky jako dveře a okna, chci 3D náhled v reálném čase toho,
jak to bude vypadat, kdybych to položil“. `_live_preview(sig, add)`: prvek se dočasně přidá do budovy, pohled se
přestaví se skutečnou geometrií a materiály a data se hned vrátí ze snímku (`to_dict` / `from_dict`); přestavba jen
při změně podpisu (přichycená poloha, rozměry, styl), položí se až kliknutím / puštěním. Pokrývá schody, dveře,
okna, oblouky (při najetí na zeď), zeď, místnost, podlahu, střechu (obdélník), plot, trám a balkon. Když přestavba
trvá přes 0,25 s (obří budova), náhled se vypne a zůstane průsvitná krabice. Test `tests/brikk/brikk_preview_test.gd`
(9 kontrol); ostatní testy Brikku beze změny OK. Neověřeno v GUI na Windows. Nevydáno.

## ADR-448 – Brikk: kopírování pater (bytovky) (2026-12-12)
**Kontext:** Uživatel chce stavět bytové domy – stejné patro opakovat nahoru.
**Rozhodnutí:** `BkBuilding.copy_level_up(level, opts)` a `copy_level_up_n(level, n, opts)`; volby co kopírovat (nábytek, světla, schody, konstrukce, bloky, decaly) a dveře: `inner` (vnější dveře → okna, výchozí), `all`, `none`. `is_outer_wall`. Panel Patra: „Kopírovat patro nahoru ×N“ + zaškrtávátka. Střecha se přesune na nejvyšší patro. Jeden krok zpět.
**Důsledky:** Neověřeno v GUI. Test `tests/brikk/brikk_v7_test.gd`.

## ADR-449 – Brikk: světla (2026-12-12)
**Rozhodnutí:** `building.lights` (uloženo v `to_dict`), druhy ceiling / spot / strip / wall / lamp; nástroj Světla (U) s živým náhledem, vlastnosti (barva, síla, dosah, stín). Builder kreslí svítidlo se svítícím materiálem `glow|<hex>`; náhled i export do scény vkládá `OmniLight3D`/`SpotLight3D` (uzel `BrikkLights`).
**Důsledky:** Neověřeno v GUI.

## ADR-450 – Brikk: schody rovné / L / U s větší kontrolou (2026-12-12)
**Rozhodnutí:** `stair_parts` (ramena + podesty): tvar, strana otočení, hloubka podesty, mezera mezi rameny (U), vlastní počet stupňů, zábradlí vlevo/vpravo/obě. Kolize i na podestách; `stair_rect` = obal všech dílů.
**Důsledky:** Neověřeno v GUI. U se otáčí podle volby „Otočení“ – u zdi je potřeba zvolit stranu dovnitř.

## ADR-451 – Brikk: přesné pokládání do interiéru (2026-12-12)
**Rozhodnutí:** Přichytávání nábytku 12,5 cm / 5 cm / 1 cm / volně, krok otáčení; vlastnosti X, Z, rotace po 1°, vzdálenosti ke zdem, „Přisunout ke zdi“. Šipky a , . posouvají vybraný objekt/světlo (5 cm, Shift 1 cm, Ctrl 25 cm) ve směru kamery.
**Důsledky:** Neověřeno v GUI.

## ADR-452 – Brikk: jedna textura přes více stěn (2026-12-12)
**Rozhodnutí:** Rozsah malování „Přes stěny“: Shift+klik přidává stěny do řady, offset UV navazuje (`with_tile` ox = kumulovaná délka). Volby „Souvisle kolem místnosti“ a „Jeden obrázek přes všechny stěny (nástěnná malba, bez opakování)“.
**Důsledky:** Neověřeno v GUI.

## ADR-453 – Inventář v enginu: předměty, inventář, sebrání, předmět v ruce (2026-12-12)
**Kontext:** Uživatel chce inventář přímo v enginu, napojitelný přes uzly, s držením předmětu (2D obrázek nebo 3D model) a 2D renderem 3D modelu jako ikonou; maximálně modulární.
**Rozhodnutí:** C++ (běží i v exportu), `module/apge_inventory.h/.cpp`:
- `APGEItem` (Resource): id, jméno, popis, kategorie, štítky, ikona, model, `icon_from_model` (+ úhel, zoom, velikost), stack, váha, `grid_size` (W×H), rarita, cena, použití (`usable`, `consume_on_use`, `use_action`, `use_amount`), `equip_slot`, držení (`hold_mode` Auto / žádné / 2D / 3D, offset, rotace, měřítko, ruka TPP), `world_model`, `custom_data`; rozšíření skriptem `extends APGEItem` s `_use(user, inventory)`. Šablony (`make_template`): Block, Weapon, Tool, Food, Medicine, Ammo, Key, Resource, Clothing, Note, Misc.
- `APGEItemDatabase` + nastavení `apge/inventory/item_database` (výchozí `res://items/item_database.tres`, jinak všechny APGEItem z `res://items/`).
- `APGEInventory` (Node): sloty se stacky, hotbar (1–9, kolečko, LB/RB), režim `MODE_GRID` (předměty W×H, otáčení), max. váha, povolené kategorie, počáteční předměty, přesun / sloučení / prohození, přenos mezi inventáři, rychlý přesun, půlení, řazení, použití (nepoužitelný předmět = vezmi do ruky), zahození (vytvoří `APGEItemPickup`), `to_dict` / `from_dict`, signály. Akce vstupu `apge_inventory` (Tab / I / D-pad nahoru), `apge_use_item` (F / pravé tlačítko / RT), `apge_drop_item` (Q / D-pad dolů), `apge_hotbar_next/previous`. Truhla: inventář pod `APGEInteractable` se po E otevře v UI hráče (`open_as_container`).
- `APGEItemPickup` (APGEInteractable): model nebo obrázek, točí se a pohupuje, E = sebrat (nebo `auto_pickup`).
- `APGEHeldItem` (Node3D): vybraný slot v ruce – 3D model (auto velikost `fit_size`) nebo `Sprite3D`; FPP u kamery APGECharacter, TPP v kosti ruky (RightHand / mixamorig…), houpání, zpoždění, animace výměny a použití.
- `APGEItemIconBaker`: 2D ikona z 3D modelu (SubViewport, průhledné pozadí) – automaticky, když předmět nemá ikonu.
**Důsledky:** Neověřeno v GUI. Test `tests/lootr/inv_core_test.gd` (logika, mřížka, váha, truhla, pickup, ruka, render ikony, 5 stylů).

## ADR-454 – Vzhled inventáře: APGEInventorySkin + APGEInventoryUI, 5 stylů (2026-12-12)
**Rozhodnutí:** `module/apge_inventory_ui.h/.cpp`. `APGEInventorySkin` (Resource) – vše bez kódu: styl, rozvržení (sloupce, velikost slotu, mezery, měřítko, pozice hotbaru), co ukazovat (počty, váha, tooltip, detail, 3D náhled, kategorie, nápověda), barvy, zaoblení, pixelové zkosení, vlastní obrázky (9-slice) slotů / panelu / hotbaru / pozadí, písmo, zvuky. Předvolby: **Blocky** (Minecraft), **Survival List** (Project Zomboid, seznam + váha + kontejner), **Retro Horror** (PS1, velké sloty, otáčející se 3D model, pauza), **Case Grid** (RE4 kufřík, W×H, R = otočit), **Modern** (zaoblené, rarity, záložky, detail s 3D). `get_recommended_inventory()` – sloty / sloupce / hotbar / režim pro styl. `APGEInventoryUI` (Control): HUD hotbar + okno, myš (tah, klik, pravé = půlka, Shift = rychlý přesun, dvojklik = použít, mimo okno = zahodit), klávesnice / gamepad (šipky, Enter, F, Q, R, 1–9), druhé okno kontejneru, zamkne hráče a ukáže myš, okno se zmenší, když se nevejde; náhled v editoru.
**Důsledky:** Neověřeno v GUI (screenshoty stylů ve testu OK).

## ADR-455 – Nástroj Lootr v Tools (předměty, vzhled, nastavení hráče) (2026-12-12)
**Rozhodnutí:** Nový nástroj Lootr (`apge_native/lootr`, `gen_lootr.py`, `APGELootrEditorPlugin`, karta „Lootr“, kategorie Gameplay). Režimy: **Items** (seznam s hledáním a kategoriemi, nový předmět ze šablony, duplikát, smazání, náhled ikony a 3D modelu s otáčením, „Make inventory icon from this view“ → `res://items/icons/<id>.png`, všechny vlastnosti včetně vlastních dat, automatické ukládání `res://items/<id>.tres` + databáze), **Look** (5 stylů, živý náhled s předměty projektu, rozvržení, co ukazovat, barvy, vlastní obrázky, písmo, zvuky → `res://items/inventory_skin.tres`), **Setup** (1 klik: inventář + InventoryUI + HeldItem k vybranému hráči podle stylu, předmět do scény, truhla; ukázky kódu). Undo přes EditorUndoRedoManager.
**Důsledky:** Neověřeno v GUI (editor: karta se načte, screenshot OK). Test `tests/lootr/lootr_tool_test.gd`.

## ADR-456 – Lootr: dočasná grafika a prompty pro Gemini (2026-12-12)
**Rozhodnutí:** Dočasné SVG ikony (nástroj, uzly) a obálka / ikona truhly z kódu. Prompty pro finální grafiku v `docs/LOOTR_GEMINI_PROMPTY.md` (24 ikon, 5 náhledů stylů, logo + obálky, volitelné obrázky slotů pro styly). Po dodání obrázků se napíše `cut_lootr_gemini.py`.

## ADR-457 – Lootr: grafika z Gemini, ikony uzlů, hotové obrázky stylů (2026-12-12)
**Kontext:** Uživatel dodal 11 obrázků z Gemini (prompty docs/LOOTR_GEMINI_PROMPTY.md).
**Rozhodnutí:** `cut_lootr_gemini.py` (pořadí = čas uložení): ikony uzlů → `icons_apge/editor/APGEItem*.png`, `APGEInventory*.png`, `APGEHeldItem.png`, `APGEItemIconBaker.png` (64 px, motiv UE); `lootr/icons/LootrScreen.png` (ikona karty – plugin bere PNG, jinak SVG), `LootrLogo.png`; 24 ikon `lootr/icons/Lt*.png` (popisky odříznuté podle mezery); náhledy stylů `LtStyle*.png` (tlačítka stylů v Look, 64 px); `tool_lootr.png`, `lootr_capsule.jpg`, `lootr_hero.jpg`; dlaždice stylů `lootr/skins/<blocky|survival|horror|case|modern>/slot, slot_selected, panel, hotbar_slot.png` (purpurová → průhledná, 96 px). Look: volba „Use the style's ready-made pictures“ (zapnuto) – při výběru stylu se obrázky zkopírují do `res://items/skins/<styl>/` a nastaví do vzhledu (9-slice okraj podle stylu); vypnutí je odebere. Seznam předmětů bez ikony ukazuje ikonu kategorie.
**Důsledky:** Neověřeno v GUI (test lootr_tool_test OK, screenshoty stylů s obrázky OK).

## ADR-458 – Lootr: inventáře se vytvářejí, předlohy jen při vytvoření (2026-12-12)
**Kontext:** Uživatel nechce v Look stále vidět předlohy stylů; chce inventář vytvořit (při tom vybrat základ vzhledu) a pak ho upravovat.
**Rozhodnutí:** Look = seznam inventářů (`res://items/inventories/<jméno>.tres`, APGEInventorySkin; starší `res://items/inventory_skin.tres` se ukáže jako „Inventory“) + New inventory / Duplicate / Delete. Dialog **New inventory**: jméno, 5 základních vzhledů s velkými náhledy, „Use the ready-made pictures“. Bez inventáře je uprostřed jen výzva „Create inventory“. Vpravo nová karta **Inventory**: název ve hře, počet slotů, sloupce, hotbar, max. váha, mřížka W×H (metadata `lootr_inventory`), hotové obrázky základního vzhledu (`lootr_base`, `lootr_pics`). Setup: výběr inventáře („Inventory to use“) – hráč dostane jeho vzhled i nastavení slotů; bez inventáře se otevře dialog. Oprava řezání: Blocky slot a vybraný slot byly prohozené.
**Důsledky:** Neověřeno v GUI (test lootr_tool_test OK, screenshot dialogu OK).

## ADR-459: Únik textur při ukončení editoru opraven (2026-12-12)

**Kontext:** při zavření editoru se vypisovalo 115 chyb „Parameter RenderingServer::get_singleton() is null“ v
`~ImageTexture` (známý problém z plánu, sekce 11).
**Příčina:** obrázky karet Landr (`ln_art` v `apge_terrain_editor.cpp`) a Atlass (`wd_art` v `apge_world_editor.cpp`)
se ukládaly do statických mezipamětí uvnitř funkcí. Ty se ničí až při ukončení procesu, kdy už RenderingServer neběží.
Ověřeno měřením: s vypnutým úklidem přesně 115× `~ImageTexture`, s úklidem 0.
**Řešení:** mezipaměti jsou na úrovni souboru (`ln_art_cache`, `wd_art_cache`) a vyprázdní je nové funkce
`apge_terrain_editor_free_art()` / `apge_world_editor_free_art()`, volané v `uninitialize_apge_module` (úroveň SCENE,
před ukončením RenderingServeru). Ostatní statické prostředky modulu (tráva, voda, terén, vlasy, listí…) už úklid měly.
**Ověření:** editor na Linuxu (xvfb), otevření Tools, Brikk, Cutscenes, Klay, Lootr, Mattr, Tinkt, Embr, Sky, Megascans,
Atlass, Vehicles, Food Chain a 3D, zavření – 0 chyb „RenderingServer is null“ (předtím 115). Vydáno jako 2026.12.102.

## ADR-460: Sky → Nimbr a Cutscenes → Scenr – nový vzhled, grafika z Gemini (2026-12-12)

**Zadání:** plán rozvoje (sekce 9 a 15) – Sky a Cutscenes v novém vzhledu jako ostatní nástroje. Volby uživatele:
jména **Nimbr** a **Scenr**, akcent nebeská modrá `#5ab4f0` / filmová červená `#e5484d`, grafika z Gemini.
Prompty: `docs/NIMBR_SCENR_GEMINI_PROMPTY.md` (10 promptů na grafiku + 2 na návrh oken); grafika v
`Downloads\APGE\Nimbr` a `\Scenr`, řezání `apge_native/cut_nimbr_scenr_gemini.py` (ikony z listu podle komponent
a pásů titulků, maskot GrabCut v OpenCV, logo = maskot + NÁZEV Montserrat Bold + podtitul v barvě nástroje).
- **Nimbr** (`sky/ui/sk_screen.gd`, přepsané UI, logika zapečení beze změny): horní lišta (logo, jméno, Open, Undo,
  Redo, Bake jako hlavní tlačítko, Apply to scene); lišta sekcí vlevo s ikonami (Presets, Sun & time, Clouds,
  Atmosphere, Night, Horizon, Retro look, Output – `open_section(id)`); velký náhled v zaoblené kartě s plovoucí lištou
  (Live / Baked, pohled na slunce / horizont / nahoru, „Sun height“ = rychlá denní doba); karta zapečené panoramy;
  vpravo vlastnosti vybrané sekce s nadpisem, ikonou a vysvětlením; **galerie předvoleb** s náhledy vyrenderovanými
  enginem (`sky/art/presets/*.jpg`, 9 předvoleb, `preset_thumb`, `apply_preset`); Redo (`_future`), Ctrl+Z / Ctrl+Y;
  stavový řádek s průběhem. Ikony `sky/icons/Nb*.png` (24), záloha SVG / ikony editoru (`ICON_FALLBACK`).
- **Scenr** (`cutscene/ui/cs_style.gd`, `cs_screen.gd`): grafitová paleta a červený akcent, zaoblené prvky, logo
  `art/ScenrLogo.png`, PNG ikony `cutscene/icons/Cut*.png` (36, `_icon` je bere přednostně), New / Duplicate / Delete /
  Export video jako tlačítka s textem, Play in game jako hlavní červené tlačítko, transport s popisky pod ikonami,
  velké Play a velký časový kód, stavový řádek dole. Rozložení (náhled, Top view, Details, Sequencer) beze změny.
- **Jména:** `get_plugin_name` „Nimbr“ / „Scenr“, Tools Library (název, obrazovka, Nimbr „Sky Studio“), ikony nástrojů
  `tools_hub/icons/tool_sky.png` / `tool_cutscene.png`, obálky `sky_hero/capsule.jpg`, `cutscene_hero/capsule.jpg`.
  Interně beze změny (id `sky` / `cutscene`, složky, `res://sky`, `res://cutscenes`, soubory a data).
- `gen_sky.py` / `gen_cutscene.py` balí i .png / .jpg.
**Ověření:** snímky Nimbru (Presets, Clouds, Horizon) a Scenru (Linux build, xvfb), zapečení všech 9 předvoleb,
testy `tests/cutscene/cs_fly_test.gd` a `cs_path_test.gd` OK, editor s Tools Library (15 nástrojů). Neověřeno v GUI na
Windows. Vydáno jako 2026.12.102.

## ADR-461: Nimbr – siluety a efekty zapečení živě v náhledu (2026-12-12)

**Zadání:** „v Nimbru, ať se siluety renderují v reálném čase, a to samé i FX efekty“.
**Řešení** (`sky/ui/sk_screen.gd`): na náhledu je shader (`FX_SHADER`, CanvasItem materiál `_fx_mat`), který dělá stejné
kroky jako `APGESkyBaker.finish`, ale živě v rozlišení obrazovky: ze směru pohledu kamery (báze, tan(FOV/2), poměr
stran) spočítá azimut a výšku, přidá hvězdy (jen v tmavé obloze, hustota jako při zapečení, polohy hvězd se při
zapečení liší), zemi pod obzorem, opar u obzoru, siluety (až 8 vrstev; profily výšek ve stupních z
`APGESkyBaker.layer_height` v textuře 1024 × 8, barva a mlha vrstvy, opar odspodu) a retro vzhled (pixely v mřížce
panoramy podle „Resolution“, méně barev a Bayerův dithering ve stejných buňkách jako zapečení). Každá změna siluety
(typ, výška, drsnost, mlha, posun, barva, nový tvar, přidání, odebrání, vlastní obrázek) i voleb Retro / Output se
ihned promítne (`_apply_fx` z `_apply_design`). V režimu Baked je shader vypnutý (zapečená textura efekty už má).
Texty v UI už neříkají „jen při zapečení“.
**Ověření:** `tests/sky/nimbr_fx_test.gd` (PS1 Dusk: 2 siluety a retro v náhledu, přidaná hora se hned ukáže, Baked
bez zapečení zůstane Live) + snímky. Neověřeno v GUI na Windows. Vydáno jako 2026.12.103.

## ADR-462: Landr – úprava silnic, napojování, hotové křižovatky, kruhový objezd, živý 3D náhled (2026-12-12)

**Zadání:** „v terrain editoru lépe upravovat položené silnice a napojovat na ně nové, jednoduše tvořit křižovatky
v městském prostředí“ + „3D náhled, jak bude výsledek vypadat, v reálném čase“ + oprava křižovatek ze screenshotu.
Volby uživatele: tah bodů, přidat / smazat bod, prodloužit od konce, rozdělit / smazat úsek; přichycení, zarovnání
směru, náhled; hotové křižovatky +, T, L a kruhový objezd.
**Landr › Roads – nové nástroje** (`module/apge_terrain_editor.*`):
- **Edit roads** (`TOOL_ROAD_EDIT`): klik na silnici ji vybere (osa a body v 3D pohledu), tah bodu = silnice se přestavuje
  živě (skutečný výsledek, křižovatky se přestaví s ní), „+“ mezi body = nový bod, Delete / pravé tlačítko = smazat bod,
  Shift+klik na konec = prodloužit (body za myší, Enter / dvojklik / pravé = konec, Esc = zrušit), S = rozdělit pod
  kurzorem; akce Split a Delete stretch (dva body na silnici). Konec se při tahu přichytí k jiné silnici; po puštění
  se terén pod silnicí srovná a napojí se křižovatky. Každá úprava = jedna akce Undo (`_re_begin_curve` /
  `_re_finish_curve`, kopie křivky; nové `_ln_remove` pro mazání uzlů s Undo).
- **Junction +/T/L** (`TOOL_JUNCTION_PRESET`): hotová křižovatka (+, T, L, Y) s rameny zvolené délky jako živý 3D náhled
  pod kurzorem, u silnice se sama natočí podle ní, R / Shift+kolečko = otočit po 15°, klik = položit (ramena = silnice
  podle typu / pruhů / chodníků z panelu, křižovatka přes `_make_junction`, ramena u jiných silnic se napojí).
- **Roundabout** (`TOOL_ROUNDABOUT`): prstenec (uzavřená silnice, bez středové čáry, chodník jen vně a přerušený u ramen),
  travnatý ostrůvek s obrubníkem, 3 nebo 4 ramena; náhled a otáčení jako výše; uzel `Roads/Roundabout`.
- **Road – přichycení a náhled:** bod u konce / osy jiné silnice se přichytí (v 3D pohledu kroužek a popis „Continue this
  road“ / „Connect (T junction)“); začátek nebo konec na ose dostane pomocný bod, aby silnice vycházela kolmo;
  začátek ve volném konci silnice tu silnici prodlouží (žádný nový uzel). Při kreslení je vidět **živý 3D náhled** celé
  silnice (dočasné uzly `_LandrPreview` pod terénem – interní, bez vlastníka, neukládají se, nejsou v Undo; mimo
  přichycení a hledání křižovatek).
**Opravy křižovatek:**
- `apge_road.cpp` (`apge_build_junction`): roh mezi téměř protilehlými rameny (> 150°, průjezdná silnice) je rovný –
  dřív se u ne zcela rovné silnice průsečík okrajů našel daleko před křižovatkou a obrubník s chodníkem se vyboulil
  přes vozovku (screenshot uživatele); vyboulení rohu je navíc omezené.
- Terén pod křižovatkou se srovná na výšku nejnižšího konce ramen (dřív průměr terénu – v kopcích byl asfalt uprostřed
  pod terénem); `_polygon_ground` má volitelnou cílovou výšku.
- Rozdělení silnice, která končí v křižovatce: rameno křižovatky se přepojí na novou část (dřív ukazovalo na
  zkrácenou polovinu → rozbitá plocha křižovatky).
- Nové křižovatky po kreslení / úpravě nevznikají znovu u existujících křižovatek a u konců, které už v křižovatce jsou.
**Ověření:** `apge_native/tests/landr/landr_roads_test.gd` (plugin editoru, RT_TEST=1: náhled při kreslení, T z přichyceného
začátku s kolmým bodem, pokračování z volného konce, tah konce, vložení a smazání bodu + Undo / Redo, rozdělení, smazání
úseku, náhled a položení +, T, náhled a položení kruhového objezdu, Undo – 17/17 OK) a snímky shora
(`landr_roads_render.gd`). Linux build (lavapipe); neověřeno v GUI na Windows. Nevydáno – čeká na pokyn.

## ADR-463: Landr – bloky čtvrtí, uzavřené smyčky a ostré rohy ulic (2026-12-12)

**Zadání:** „silnice kolem domů dělají strašné problémy, nejdou vytvořit bloky čtvrtí“ (smyčka kolem domu měla
obrovské zaoblené rohy). **Řešení** (`module/apge_terrain_editor.*`):
- **Street corners (tight turns)** (volba silnice, výchozí zapnuto): ostré body trasy se zaoblí malým obloukem
  (`_fillet`, poloměr = polovina šířky silnice + roh křižovatky) místo dlouhé Catmull-Rom křivky.
- **Uzavřená smyčka:** klik zpět na první bod (≥ 3 body) silnici uzavře („Close the loop“ v 3D pohledu); šev se
  přesune doprostřed nejdelší strany (`ln_loop_seam`), konce uzavřené silnice se nepřichytávají.
- **Blocks** (`TOOL_BLOCKS` 93): klik na jeden roh, pak na protější – mřížka ulic (velikost a hloubka bloku) se všemi
  křižovatkami (+ uvnitř, T na krajích, L v rozích), živý 3D náhled, R = otočit, u silnice se zarovná sama.
- Test `tests/landr/landr_roads_test.gd` rozšířen (bloky, smyčka, rohy): 21/21 OK; render bloků 2×2 a smyčky
  zkontrolován. Neověřeno v GUI.

## ADR-464: Landr – přehlednější panel silnic + prompty pro grafiku (2026-12-12)

**Zadání:** „lepší UI pro tvorbu silnic, vymysli vše co by šlo zlepšit a napiš prompt pro Gemini na grafiku a ikony“.
**Řešení** (`module/apge_terrain_editor.*`):
- Nástroje Roads ve skupinách **Draw** (Road, Blocks, Trail), **Junctions** (Junction +/T/L, Roundabout, Connect – dřív
  „Junction“) a **Edit** (Edit roads, Sidewalk, Bridge, Guardrail); volby nástroje hned pod nástroji, typ silnice pod nimi.
- **Road type** jako karty s náhledem (obrázek `landr/art/roads/<slug>.jpg`, dokud není, náhled kreslený z profilu),
  pod nimi **pohled shora** na nastavenou silnici (pruhy, čáry, chodníky, pás) s celkovou šířkou – překresluje se živě.
- Tvar křižovatky (+ / T / L / Y) a ramena objezdu (3 / 4) jako přepínací tlačítka s ikonami (záložní text).
- **Edit roads:** karta vybrané silnice (jméno, délka, body, šířka, pruhy) s akcemi **Apply type** (typ a vzhled z panelu),
  **Reverse** (obrátí směr i zkrácení konců, úseky značení a ramena křižovatek) a **Delete road**; vše s Undo.
- Ikony z Gemini zatím chybí → `icon_fallback` (stávající ikony). Prompty `docs/LANDR_SILNICE_GEMINI_PROMPTY.md`
  (24 ikon, 10 náhledů typů), řezání `cut_landr_roads_gemini.py <ikony> <silnice> <apge_native>`, pak `gen_landr.py`.
- Grafika z Gemini doplněna (24 ikon `landr/icons/`, 10 náhledů `landr/art/roads/`; ikony i u voleb Shape terrain,
  Street corners, Connect, Crosswalks a akcí Edit roads). Test: 22/22 OK + snímky panelu. Neověřeno v GUI.
- Vydáno 2026.12.104 (s ADR-462 a ADR-463).

## ADR-465: Landr – bloky čtvrtí se napojí na existující silnice (2026-12-12)

**Zadání:** „napojování silnic do bloků je stále rozbité“ (screenshot: blok položený přes existující silnici – prostřední
ulice vedle ní zdvojená, křižovatky přes sebe). **Řešení** (`_blocks_lines`, `_place_blocks`, náhled Blocks):
- Řada ulic mřížky, jejíž ulice leží skoro na existující rovnoběžné silnici (do poloviny šířek + 3 m), se posune přesně
  na ni.
- Ulice mřížky, kterou z ≥ 60 % pokrývá existující silnice, se nevytvoří (ani v náhledu); v jejích kříženích s ostatními
  ulicemi vzniknou křižovatky, existující silnice se v nich rozdělí. Platí i pro blok položený znovu přes starý.
- Test `landr_roads_test.gd`: blok 2×2 na silnici – žádná zdvojená ulice, 3 křižovatky na silnici; 24/24 OK, render
  zkontrolován. Neověřeno v GUI. Nevydáno.

## ADR-466: Persona – tvůrce PS1 postav ve stylu MetaHuman (2026-12-14)

**Zadání:** „nástroj ve stylu MetaHuman, low-poly PS1 postavy, úprava a customizace vzhledu, vzhled pak upravit v Klay“
+ „modely spíš jako ukázka (PS1 John)“, „kompletní customizace včetně textur, nahradit i výchozí a přidávat nové“.
Volby: jméno Persona, jedna základní síť + tvary, v1 = obličej a tělo, kůže / oči / vlasy / vousy, oblečení, kostra
a animace; fotografické textury v nízkém rozlišení. Návrh `docs/NAVRH_Persona.md`, prompty `docs/PERSONA_GEMINI_PROMPTY.md`.
**Řešení** (`apge_native/persona/`, karta „Persona“ v Tools, C++ `module/apge_persona_editor.*`, `gen_persona.py`):
- **Základ jako MetaHuman:** síť a morfy z MakeHuman (CC0 – síť, targety, váhy kostí; kód AGPL se nepoužívá):
  `persona_src/make_base.py` (Blender bpy decimate se symetrií → ~2 300 trojúhelníků, přenos 108 targetů na low-poly
  vrcholy barycentricky, díly pro tuhé PS1 kosti, rovné hranice trup / krk / pánev, UV po dílech, orientační vrcholy)
  → `persona/core/base.json` + `base.bin`. `pe_base.gd`: tvar = základ + Σ váha × změna (makro pohlaví × věk × svaly ×
  váha, výška; místní nos, čelist, oči, ramena…). Ruce z A-pózy dolů a nohy k sobě plynule podle vah kostí.
- **Úpravy:** předlohy (9), Blend tří předloh v trojúhelníku (celek / oblast), značky na obličeji (tah, omezení na rozsah
  předloh), slidery obličeje a těla, náhodná postava, Undo / Redo, uložení `res://characters/<jméno>.persona`.
- **Vzhled:** hlava ze 4 fotek (`pe_head.gd`: přední, oba profily, záda → rasterizace trojúhelníků hlavy v UV, každý
  pixel = bod neutrální hlavy → fotka podle úhlu), nebo fotka obličeje zepředu, nebo kreslený obličej; vrstvy vousy /
  obočí / duhovky / vrásky podle věku (`persona/overlays/`), tón pleti přebarvením, kůže těla z dlaždic (`persona/skin/`);
  vlasy = slupka z hlavy (10 účesů) + vlasová linie v textuře; oblečení z fotek (`persona/garments/`: předek z fotky,
  záda a rukávy z pásu látky z boku fotky, lem bundy podle obrysu na fotce), boty z boku, látky, barvy („Photo colours“
  vyp. = přebarvit fotku), límec, kapuce, sukně, čepice, brýle, hodinky.
- **Textury vlastní:** `res://persona_lib/<faces|heads|fabrics|garments|hair|accessories|skin|overlays>/` – stejné jméno
  nahradí výchozí, nové se přidá (tlačítka Replace / Add / Reset); sekce Textures: náhrada textury libovolného dílu,
  export celé textury do PNG a načtení namalované zpět.
- **Výstup:** Open in Klay (`.klay` – díly = sítě, kosti = skupiny, atlas 512 px, animace idle / walk / run / talk /
  wave / sit / jump; hladké stínování přes `smooth` v `klay_builder.gd`), Add to scene (`.tscn` se Skeleton3D a
  AnimationPlayer, Undo). Oprava: Brikk / Persona hledají obrazovku Klay o úroveň níž (`_klay_screen`).
- Test `tests/persona/persona_test.gd` (editor plugin, `RT_TEST=1`): obrazovka, stavba, značky, Open in Klay, Add to
  scene, animace – vše OK; náhledy `tests/persona/persona_render.gd`. Neověřeno v GUI. Nevydáno.

## ADR-467: Klay – obrázek na model s úchyty (2026-12-14)

**Zadání:** „v Klay drag & drop jakékoliv textury nebo obrázku na model a jednoduše ho posouvat, zvětšovat, roztahovat“.
**Řešení** (`klay/ui/klay_viewport.gd` `begin_place` / `_place_*` / `apply_place`, `klay_screen.gd`): puštěný obrázek
(z panelu Textures nebo soubor z Průzkumníka) se položí jako průhledný náhled s úchyty – tah uvnitř = posun po povrchu,
rohy = zvětšit, strany = roztáhnout (Shift = poměr), kroužek = otočit; kolečko = velikost, Shift+kolečko / Q / E = otočit,
F = převrátit, krytí; Enter / Apply = vpálit do textury (`stamp_decal`, Undo), Esc = zrušit. Ctrl+puštění = jako dřív na
plochu, Shift+puštění = celý díl. Test v `persona_test.gd`: OK. Neověřeno v GUI. Nevydáno.

## ADR-468: Persona – oblečení ze střihů (barva, vzor, lemy) (2026-12-15)

**Zadání:** „modely jsou stále broke, nové prompty pro oblečení, nahradí staré, chci upravovat vzhled a barvu“.
**Řešení:** grafika z Gemini (prompty 15–20 v `docs/PERSONA_GEMINI_PROMPTY.md`): každý kus bílý s tyrkysovými lemy na
purpurovém pozadí, zvlášť předek, záda a rukáv (boty bok / shora / zezadu); 16 šedých látek. `cut_persona_kits.py`
(kusy podle obrysu, bez pozadí a černého obrysu, barva okraje roztažená ven) → `persona/kits/`, `cut_persona_fabrics.py`
→ `persona/fabrics/`. Nový `persona/core/pe_kit.gd`: barva bodu = bílá látka × barva × vzor (látka) × stínování z
obrázku, tyrkysová → barva lemů (`top_trim` / `bottom_trim` / `shoe_trim`, Auto = odstín kusu); trup kolem válce
z předku a zad (šířka trupu = nejužší úsek obrysu nad lemem), rukáv z `_sleeve`, nohavice z předku / zad kalhot od
rozkroku, lem horního dílu přes pas podle vyhlazeného spodního okraje, sukně podle obrysu po řádcích, boty vršek shora a
boky z boku. Pod sukní a v překryvu trup / pánev stejná barva (bez zubů a prosvítání). Bunda je zapnutá (nový střih),
sako s košilí a kravatou ve výstřihu. UI Clothing: náhledy pohledů + Replace… (vlastní střih do `res://persona_lib/kits/`,
purpurová → průhledná) / Reset, barva, látka (vzor), barva lemů. Staré `persona/garments/` a fotky bot zrušeny
(přesunuty do `temp/_to_delete/`). Barva bez alfy se při uložení zachová (Auto lem = alfa 0).
Test: `tests/persona/persona_kits_render.gd` (10 kombinací zepředu / zezadu), `persona_test.gd` OK. Neověřeno v GUI. Nevydáno.

## ADR-469: Persona – malování a obrázky přímo na model (2026-12-15)

**Zadání:** „dokreslovat přímo na textury na modelu, přidávat detaily, nebo vkládat obrázky na textury“.
**Řešení:** sekce **Paint** v Personě (`pe_screen.gd` `_build_paint`, `pick_model`, `paint_begin/at/end`): nástroje
Brush (barva, velikost v m, krytí, měkký kulatý štětec), Eraser a Image (Choose picture… nebo obrázek přetažený
z FileSystemu / Průzkumníka na náhled; velikost, otočení, převrácení, krytí; kliknutí = vložení). Při malování stojí
postava v klidové póze, zásah = paprsek proti sítím dokumentu, promítání z pohledu kamery přes
`KlayDocument.stamp_decal_to` (nové: kreslí do vrstvy s rovnou alfou, guma snižuje alfu). Malba je **vrstva po
dílech** (`ch["paint"]`: díl atlasu → obrázek), `PeBuilder.compose_paint` ji po každé stavbě položí přes atlas podle
nových obdélníků → zůstane i po změně tvaru, barev a oblečení. Ukládá se jako PNG po dílech do
`res://characters/<jméno>_paint/` (`paint_files` v `.persona`), Undo po tazích, Clear painting. Open in Klay / Add to
scene / Export PNG malbu obsahují. Test `persona_test.gd` (zásah, tah štětcem, obrázek, vrstva po přestavbě, uložení): OK.
Neověřeno v GUI. Nevydáno.

## ADR-470: Persona – plynulé skinování, vlasy bez zubů; Klay – posun sítí gizmem (2026-12-15)

**Zadání:** „animace a samotný model jsou stále rozbité“, „v Klay oprav posouvání celého objektu pomocí gizma“.
**Klay gizmo:** při tahu se před každým pohybem myši vracel jen `from` / `to` / `pivot` / `rotation`, ne vrcholy sítí
(`verts`, `s_verts`) – síť (postava z Persony, většina modelů) se posouvala znovu s každým pohybem a „ulétala“
(3,5× víc než kostka). `klay_viewport.gd` `_restore` vrací i vrcholy (mimo úpravu vrcholů); totéž pro posun G.
Test `tests/klay/klay_gizmo_mesh_test.gd` (síť i kostka o stejný kus) OK.
**Plynulé skinování:** síť v Klay může mít `"skin"` = po vrcholech `[id skupiny, váha, …]` (až 4 kosti);
`KlayBuilder.build_mesh` pak dá vrcholům váhy místo tuhé kosti (jinak beze změny, ADR-319). Persona plní `skin`
z vah MakeHuman (váhy dílů na vrchol, normalizované) → boky, kolena, ramena a lokty se při chůzi / běhu / mávání ohýbají
bez děr. Ukládá se v `.klay`, platí i pro Add to scene a hru.
**Vlasy:** slupka se ořízne přesně podle linie vlasů (pole výšky nad linií, body na hranách sdílené) → hladký okraj
bez zubů a děr; mikádo a dlouhé vlasy = okraj slupky za ušima protažený dolů (dřív odtržený „závěs“).
**Oblečení:** tílko má hladký průramek (křivka, bez lemu z obrázku); pod sukní / šaty se pánev a stehna mírně
zmenší (neprostupují). Renderové kontroly `tests/persona/persona_anim_render.gd`, `persona_presets_render.gd`;
`persona_test.gd` OK. Neověřeno v GUI. Nevydáno.

## ADR-471: Persona – doplňky na kostech, vlastní oblečení (průvodce), účesy z Klay, živější obličeje (2026-12-15)

**Zadání:** „pohrát si s texturami oblečení, bledé obličeje, nástroj na přidávání variant oblečení / obličejů, do Klay
předlohy pro účesy a doplňky, přidat menší model (batoh, brašnu)“. Volby uživatele: doplňky z Klay / .glb připnuté ke
kosti; předlohy účesů na hlavě Persony; průvodce „Add…“ pro oblečení.
- **Doplňky (sekce Props, `core/pe_attach.gd`):** `look.attach = [{path, bone, pos, rot, scale}]` – model .klay / .glb /
  .gltf / .tscn na kosti (záda, bok, hlava, ruce, paže, nohy) přes `BoneAttachment3D`; posuvníky posun / otočení /
  velikost (živě bez přestavby), výchozí polohy (batoh na zádech, brašna na boku…). V náhledu, v Add to scene
  (.glb / .tscn jako odkaz na scénu, .klay vloženě) a ve hře; do Open in Klay se nepřenáší.
- **Průvodce Add garment (Clothing):** jméno, tvar podle existujícího kusu, obrázky předek / záda / rukáv (boty bok / shora /
  zezadu) – fotka i kresba; `PeKit.make_kit` odstraní pozadí od okrajů (barva okraje nebo purpurová), ořízne a převede
  na bílou se stínováním (tyrkysové lemy zůstanou), chybějící záda = zrcadlený předek, rukáv = z předlohy.
  Uloží `res://persona_lib/kits/<id>_*.png` + `res://persona_lib/garments.json`; `PeParams.find / all / base_of` je
  zahrnou do galerií a stavby (vlastnosti z předlohy). Tlačítko Delete pro vlastní kusy.
- **Účesy z Klay:** Hair › „Edit in Klay…“ a v Klay předloha „Hairstyle (Persona)“ (`klay_home.gd`, `klay_screen.gd`
  zavolá Persona `make_hair_template`) → `res://persona_lib/hair_models/<jméno>.klay` = hlava postavy ve skupině
  `_reference` (jen měřítko) + účes jako sítě se šedou texturou. Uložený účes je v galerii účesů jako `custom:<cesta>`;
  `PeBuilder._custom_hair` ho přizpůsobí velikosti hlavy (poměr obalů hlav) a texturu přenese do atlasu (šedá → barva
  vlasů, barevná zůstane).
- **Obličeje:** tón boků hlavy z okraje tváře (ne ze středu), okraj fotky plynule splyne s boky, pozadí fotky plynule
  pryč, `PeTex.photo_pop` (kontrast + sytost 1,12) u fotek i hlav ze 4 stran; číro jen nad čelem.
- **Oblečení:** výraznější záhyby ze střihů (`PeKit.col`: 0,26 + 0,78 · s^1,2).
- **Grafika (prompty 21–23, 32–34):** ikony účesů (`persona/icons/hair/`), vousů a obočí (`icons/beard/`), 8 nových
  obličejů m09–m12 / f09–f12, šedé textury vlasů (`persona/hair/`: straight, wavy, curly, coily, buzz, cornrows, slicked,
  messy – staré barevné zrušeny, výběr podle účesu), ikony PeProps / PeAddGarment / PeEditHair / …, náhled
  `klay/art/tpl_personahair.jpg`. `cut_persona_gemini.py` už nepřepisuje látky ani střihy ADR-468 (staré listy vyřazeny).
  Prompty 24–31 (hlavy ze 4 stran) a 27 (ikony sekcí) zatím nebyly vygenerovány.
Test `persona_test.gd` (+ průvodce, předloha účesu, vlastní účes, doplněk na kosti a v uložené scéně): vše OK.
Neověřeno v GUI. Nevydáno.

## ADR-472: Postavy z Persony animovatelné v Klay (plynulé skinování v náhledu, export všech, zachování úprav) (2026-12-15)

**Zadání:** „chci, abych mohl animovat veškeré vytvořené charaktery přímo v Klay po exportování postavy“.
- **Náhled v Klay:** v Rig / Animate se síť s `"skin"` (ADR-470) deformuje váženě i v náhledu (LBS na CPU v
  `KlayBuilder._world_verts`, normály z deformovaných ploch `_face_n`); dřív se v Klay ukazovaly tuhé díly a při pózování
  se postava trhala. Export (skinned) beze změny – deformace jen v náhledu s pózou.
- **Export:** Persona › Animation › „Animate in Klay“ (= Open in Klay) a „Export all“ (`export_all_to_klay`: každá
  `res://characters/*.persona` → `.klay` vedle ní, i s malbou). Do .klay jdou vždy všechny animace (idle, walk, run, talk,
  wave, sit, jump), nejen zaškrtnuté.
- **Úpravy se neztratí:** vygenerované animace nesou otisk klíčů (`persona_hash`); `PeBuilder.keep_klay_anims` při novém
  exportu z Persony zachová animace upravené nebo přidané v Klay (stopy přemapované podle jmen kostí), neupravené nahradí
  novými. Add to scene z Persony použije i animace z .klay postavy.
Test `persona_test.gd` (export všech, plynulá deformace v póze, zachování upravené / vlastní animace): OK.
Neověřeno v GUI. Nevydáno.

## ADR-473: Klay – okna a dveře jako v Blenderu: výřez na kostce, Inset (I), obrázek jen na vybrané plochy (2026-12-15)

**Zadání:** „jednoduše vyříznout čtverec / obdélník, prohloubit nebo vystoupit (okna…), jako v Blenderu, ale jednoduše;
obrázek na označené plochy, posouvat ho a nepřekračoval hranici (textury oken, dveří)“.
- **Výřez (Cut rectangle / Cut shape):** funguje i na kostce – při prvním tahu se kostka sama převede na síť
  (`klay_viewport.gd` `_zone_start`); dřív hláška „Convert to Mesh first“.
- **Inset (klávesa I nebo tlačítko v kartě Zone):** `KlayDocument.mesh_inset(id, plochy, d)` – v každé ploše menší plocha
  odsazená o d od okrajů (stejně široký rám, přes `mesh_cut_zone`); ve 3D pohledu `begin_inset` – tah myši ke středu =
  šířka rámu (krok 5 mm), klik / Enter = hotovo, Esc / pravé tlačítko = zpět; nová plocha je vybraná → tažení nebo
  Deepen / Raise (ikony).
- **Obrázek na vybrané plochy:** jsou-li vybrané plochy (Face mode) při puštění obrázku, `stamp_decal` maluje jen do nich
  (`KlayDocument.decal_only`), obrázek začne přesně na nich (`fit_place`: rovina a rozměr podle obrysu, nahoru = svisle),
  posun je po jejich rovině, náhled se kreslí rovnou do textury (oříznutý, `decal_quiet`), tlačítko Fit v liště.
- Ikony z Gemini (prompt 35 ve stylu Klay: bílé čáry + tyrkys #4AB5C4) → `klay/icons/MeshCutRect, MeshInset, MeshDeepen,
  MeshRaise, MeshCutShape, DecalFaces, DecalMove, WindowsDoors` (`cut_klay_gemini.py`).
Test `tests/klay/klay_inset_window_test.gd` (inset rám 0,3 m, prohloubení, obrázek jen na ploše, interaktivní inset,
Fit): OK. Neověřeno v GUI. Nevydáno.

## ADR-474: Persona – pomalý start editoru (2026-12-15)

**Zadání:** „od doby, co přibyla Persona, engine při zapnutí hrozně seká, třeba minutu“.
**Příčina:** obrazovka Persony při vzniku hned stavěla postavu (~1,1 s) a 9 náhledů předloh (~1,1 s každý, GDScript);
mezipaměť textury držela jen jednu postavu, náhledy ji vytlačily → i každá změna posuvníku malovala celou texturu znovu.
**Řešení:** stavba až při prvním zobrazení karty (`_init_screen` na `visibility_changed`); náhledy předloh na disku
`res://.godot/apge/persona_thumbs/` (podle obsahu předlohy a verze Persony) – podruhé se jen načtou; mezipaměť textur pro
16 postav (`PeBuilder._atlas_cache`); `PeTex.gen` (nahrazený obrázek → nová textura). Neověřeno v GUI. Nevydáno.

## ADR-475: Grafika APGE (ikona, logo, úvodní obrazovka) ve vydáních z cloudu (2026-12-15)

**Zadání:** „vždy zmizí grafika APGE a používá se stále ta stará (logo atd.); ve Windows ve spodní liště nová ikona a to
samé loga v enginu“.
**Příčina:** vydání se stavějí v cloudovém stromu Godotu, kam se brand aplikoval naposledy 30. 11. (stará ikona s listem
v Godot robotovi); nová grafika z 8. 12. (`tools/engine_build/brand`: modré „A“) se tam nepřenesla. Navíc scons nesleduje
změnu `.ico` → i po výměně ikony zůstal v exe starý prostředek `godot_res`.
**Řešení:** cloudový strom má nový brand (apge_icon.ico, app_icon.png, Logo / TitleBarLogo / Godot / DefaultProjectIcon
.svg, splash.png); ověřeno v exe (všech 10 velikostí ikony, logo, ikona okna, úvodní obrazovka). `apply_apge_brand.py`:
po kopii ikon smaže `bin/obj/platform/windows/godot_res*.o` a vygenerované `app_icon / splash / editor_icons .gen.h`,
pozná novější úpravy `main.cpp` a motivu (`done_if`) a nevloží je podruhé. **Postup vydání:** před buildem v cloudu
vždy stáhnout z PC `tools/engine_build/brand` + `apply_apge_*.py` a spustit `apply_apge_brand.py <strom> <brand>`
(viz RELEASING). Ikona ve spodní liště Windows se může ukázat až po odepnutí / připnutí (mezipaměť ikon Windows).
Platí od 2026.12.107. Neověřeno v GUI.

## ADR-476: Persona – plynulost, hlavy ze 4 stran místo fotek zepředu, barva pleti, okno Add garment (2026-12-15)

**Zadání:** „persona se sekne při každé změně, načítání a náhledy předloh dlouho; upravit okno přidávání oblečení;
odstranit předlohy obličejů jen zepředu; prompt na hlavy ze všech stran; normálně upravovat barvu pleti“.
- **Plynulost:** stavba postavy běží ve vlákně (`WorkerThreadPool`, `_rebuild_async` / `_pump_jobs`) – UI nezamrzne,
  rychlé změny se sloučí, náhledy předloh jdou stejnou frontou (hlavní postava má přednost); `PeTex.image` pod zámkem.
  Mezipaměť po dílech textury (`PeBuilder.RECT_DEPS` / `LOOK_GROUPS`): barva trika přemaluje jen trup a rukávy
  (1,2 s → 0,7 s, a to na pozadí), vlasy 0,3 s, boty 0,1 s, návrat k dřívější barvě ~30 ms, tvar ~40 ms.
- **Hlavy:** prompty 38–41 (2 lidé na list, 4 pohledy) → `persona/heads/h02a…h05b` (HEAD_SHEETS); předlohy mají
  každá svou hlavu; vestavěné fotky obličejů jen zepředu (m01–m12, f01–f12) zrušeny (→ `temp/_to_delete/old_faces`),
  sekce „Face photo“ se ukáže jen pro vlastní fotky v persona_lib.
- **Barva pleti:** hlavy z fotek se přebarvují plně (výchozí `face_tint` 1, posuvník „Tint photos to skin tone“);
  `PeTex.retone` pozná kůži podle odstínu (ne jasu), zachová stínování (poměr jasu^0,6) a rty / oči mění jen málo –
  dřív se při výchozím nastavení barva pleti na hlavě vůbec neprojevila.
- **Okno Add garment:** ve stylu Persony – tvar jako karty s náhledem, velká pole obrázků s náhledem bílého střihu
  (klik nebo přetažení souborů), přepínač fotka, Cancel / Add garment.
Test `persona_test.gd` (+ stavba na pozadí bez zamrznutí): 28 OK. Neověřeno v GUI. Nevydáno.

## ADR-477: Persona – vousy, obočí, brýle z Gemini podle 3D hlavy; textury těla a oblečení se neperou (2026-12-15)

**Zadání:** „pohrát si s vizuálem facial hair, pleše, brýlí, postavy víc polishnuté; textury těla a oblečení se bijí“.
- **Grafika (prompty 42–45):** `cut_persona_polish.py` → vousy zepředu i z boku (12 druhů: stubble, heavy_stubble,
  moustache, chevron, handlebar, goatee, circle, anchor, short, full, muttonchops, chinstrap) `overlays/beard_<id>[_side].png`,
  obočí 12 tvarů `overlays/brow_<id>.png`, brýle 8 druhů `accessories/glasses_<id>.png` (purpurová → průhledná,
  skla bez nádechu). Prompt 46 (pleš / strniště / póry) zatím nevygenerován.
- **Na hlavách ze 4 stran** se vrstvy kreslí podle 3D bodu neutrální hlavy (`PeTex.head_overlay`), ne podle bodů staré
  fotky zepředu: vousy kalibrované obrysem obrázku (spodní okraj = brada, u knírů horní ret; šířka podle druhu),
  zepředu a z boku plynule podle úhlu; obočí ve výšce 0,585 hlavy; brýle obroučky přes oči + stranice na boku;
  rtěnka jen na načervenalé pixely rtů; vrásky podle věku. Look: výběr druhu brýlí (`glasses_style`), galerie vousů a
  obočí ukazují nové obrázky.
- **Textury se neperou:** sukně / šaty mají plynulé skinování pánev → stehna (nohy při chůzi neprostupují látkou);
  rozkrok kalhot se hledá zespodu (kraťasy dřív mapovaly na pánev jen pas → šedé pruhy); šířka pánve u pasu; tílko bez
  zubatých výřezů zad; slabší ztmavení dílů u kloubů (pruhy u kolen a loktů).
Kontrola `tests/persona/persona_faces_render.gd`; `persona_test.gd` 28 OK. Neověřeno v GUI. Nevydáno.

## ADR-478: Klay – přehlednější UI podle návrhu (nástroje v pohledu, sklopný panel, jeden náhled textury) (2026-12-15)

**Zadání:** „pohrát si s UI Klay, pohodlnější a přehlednější, maximálně user friendly“; volby: větší 3D pohled, nástroje
svisle v pohledu (jako Blender), uklizené lišty s popisky; návrh Gemini (prompt 36, režim Model; 37 Paint nebyl).
- **Nástroje v pohledu:** svislá lišta vlevo v 3D pohledu (`_build_view_overlay`): Move / Resize / Rotate / Pivot
  (V S R P), výběr Vertex / Edge / Face / Object (1–4), v Model Cut rectangle, Inset (I), Extrude (E), Deepen, Raise;
  klávesa pod ikonou, celý popis v tooltipu. Nahoře v pohledu čipy Front / Side / Top / Ortho / Focus + přichycení;
  dřívější lišta nad pohledem skrytá → pohled je vyšší.
- **Sklopný levý panel** (‹ / ›, úzký proužek), **v Paint jen jeden náhled textury** (vlevo atlas skrytý),
  **knihovna textur ve výchozím stavu sbalená**, **lišta štětce na jednom řádku** (rozšířené volby pod „More ▾“),
  **plovoucí lišta Inset** dole v pohledu (šířka rámu, Apply, Cancel).
Test `persona_test.gd` (+ snímky Klay Model / Paint / sklopený panel, lišta v pohledu): 29 OK;
`klay_inset_window_test.gd` OK. Neověřeno v GUI. Nevydáno.

## ADR-479: Persona – holá hlava bez švů a „vejce“, oblečení na krku (2026-12-15)

**Zadání:** „lidi bez vlasů vypadají strašně divně“, „ty přechody stále vypadají hrozně“, „oblečení se na krku bugguje“.
- **Tvar lebky:** `PeBuilder._round_skull` – vrcholy hlavy nad obočím se přitáhnou k elipsoidu podle šířky a hloubky
  hlavy (temeno o 6 % níž); low-poly hlava z MakeHuman byla nahoře protáhlá do špičky.
- **Přechody pohledů (`pe_head.gd`):** vzorek mimo obrys hlavy na fotce (šedé pozadí, i okraj obrysu) má váhu 0 –
  dřív se za týlem míchalo pozadí boční fotky → ostrý světlý šev; pohledy se tónem sladí na přední fotku (průměr kůže
  v pásu čelo / temeno, `_gain`); širší prolínání (cos^1,5); temeno do průměrného tónu kůže (bez světlé skvrny).
- **Přesah textury hlavy (uscale 1,25):** nepokryté texely se doplní kopií z druhého konce obvodu a od sousedů
  (`_fill_gaps`) – dřív plná barva bez detailu.
- **Krk:** horní řádky trupu (leží na krku) jsou kůže dokola; ve výstřihu nad lemem (tyrkysový) kůže místo vnitřku zad
  ze střihu (`PeKit.is_trim_at`) – bez šedého „náhrdelníku“ a cípů oblečení na krku.
Kontrola `tests/persona/persona_bald_render.gd`; `persona_test.gd` 29 OK. Neověřeno v GUI. Nevydáno.

## ADR-480: Persona – čistá pusa (hloubkový test při rasterizaci hlavy) (2026-12-15)

**Zadání:** „zkus ještě něco udělat s tou pusou“ (bloky a skvrny kolem rtů a pod pusou).
**Příčina:** síť hlavy z MakeHuman má rty a vnitřek pusy, které sdílejí stejné místo textury; při rasterizaci
(`pe_head.gd` `raster`) vyhrál první vykreslený trojúhelník – často vnitřek pusy nebo zadní strana rtu.
**Řešení:** hloubkový test v prostoru textury – na sdíleném texelu vyhraje bod nejvíc vpředu (ten je na tváři vidět).
Zmizely i bloky pod rty a svislá linka uprostřed brady. `persona_test.gd` 29 OK. Neověřeno v GUI. Nevydáno.

## ADR-481: Persona – celistvá textura hlavy (bez švů mezi pohledy) (2026-12-15)

**Zadání:** „udělej ještě texturu více litou, celistvou“.
**Řešení:** `pe_head.gd`: váha pohledu podle vzdálenosti od okraje obrysu na fotce (chamfer, ~1,2 cm náběh) – boční
fotka ke kraji plynule slábne a přechází do zadní (dřív ostrá hrana za uchem); `PeBuilder._even_tone`: velké světlé /
tmavé skvrny (různé světlo fotek) se na bocích a vzadu hlavy z 45 % srovnají k průměru dílu, jemný detail kůže zůstane; čelo v obličejové části se na stejný tón napojí plynule k obočí (`PeTex._even_forehead`, bez vodorovného rozhraní na čele).
`persona_test.gd` 29 OK. Neověřeno v GUI. Nevydáno.

## ADR-482: Persona – oči (kontrast, barva duhovky), atlas bez průhlednosti (2026-12-15)

**Zadání:** „uprav vizuál očí“, „oči jsou stále rozbité“.
- `PeTex.head_overlay`: v očích víc kontrastu jen pro bělmo a duhovku (kůže kolem beze změny), barva duhovky z Eyes
  (`eye_color`) i u hlav ze 4 stran; `_dechecker` (střídání pixelů v textuře obličeje).
- Atlas Persony celý neprůhledný (průhledné pixely přepnuly materiál v Klay na oboustranný → zadní strany víček viditelné).
- `pe_head.raster`: šikmé plochy (spodní víčko) a přední plochy v dílu hlavy dostanou klidný tón kůže; dvojité plochy
  v důlcích (< 1,8 mm) se vynechají; přední plochy kolem očí mapované do dílu hlavy → UV na kůži tváře.
- **Zbývá:** u vnitřních koutků očí trčí z obličeje malé cípy (geometrie decimované sítě MakeHuman – vnitřek důlku
  a víčka po decimaci a deformaci vyčnívají). Pokusy v builderu (posun koutků, Laplace) nefungovaly → **další krok:
  přegenerovat `persona_src/make_base.py` s oblastí očí chráněnou před decimací (vyšší váha / odstranit vnitřek důlku
  před decimací).**
`persona_test.gd` 29 OK. Neověřeno v GUI. Vydáno 2026.12.107.

## ADR-483: Hra vždy v samostatném okně (2026-12-16)
U uživatele se hra pořád vkládala do karty Game. `game_view_plugin.cpp` (přes `apply_apge_native.py`): jednorázový reset
`game_embed_mode = -1` znovu (značka `apge_separate_window_applied_2`) a `embed_on_play` projektu na false; volba
„Embed game on next play“ při vypnutém vkládání nic nezapne. Vkládání jde zapnout v Editor Settings › Run › Window Placement.

## ADR-484: Postava z Klay / Persony jako hráč není otočená obráceně (2026-12-16)
Klay / Persona dělají postavy čelem k −Z (Godot), APGECharacter čeká +Z (Mixamo). `KlayBuilder.build_scene` dá kořeni
meta `apge_forward = "-z"`; `APGECharacter` při `model_yaw_offset_deg = 0` otočí model o 180° (podle meta nebo kostí
Persony Body + RightForearm v .glb). Ruční natočení má přednost.

## ADR-485: Klay – lišta nástrojů v pohledu se vejde (2026-12-16)
Tlačítka jen s ikonou (klávesa v tooltipu); když je lišta delší než pohled, rozdělí se do dvou sloupců.

## ADR-486: Tools – beta nástroje jen na polici Experimental (2026-12-16)
`th_screen.gd`: výběr All nezobrazuje nástroje s `experimental` (BETA) – jen police Experimental.

## ADR-487: Landr – volná kamera i s aktivním nástrojem; zaseknutý ortogonální pohled (2026-12-16)
Pravé / prostřední tlačítko (pohyb i stisk) a kolečko bez modifikátorů se propouští kameře editoru (dřív nástroj spolkl pohyb
myši → nešlo létat WASD + pravé tlačítko). M ze zaseknutého ortogonálního pohledu (bez značky mapy) vrátí perspektivu.

## ADR-488: První osoba – vidět vlastní tělo (2026-12-16)
APGECharacter v FPP: model viditelný (dřív jen stín), kost hlavy se zmenší (`_fp_head`, po AnimationPlayeru –
process_priority 10), kamera při pohledu dolů kousek dopředu (trup a nohy, ne vnitřek hrudi), near 0,03, pohled dolů až −85°.

## ADR-489: APGEAmbientZone – zóny ambientních zvuků s plynulým přechodem (2026-12-16)
Nový uzel (C++): kvádr / koule, smyčky (`sounds`, `volume_db`), náhodné jednorázové zvuky (`one_shots`, interval,
na náhodném místě v zóně), `blend_distance` (smoothstep podle vzdálenosti kamery od okraje), `priority` (vyšší ztlumí
nižší), `bus`; vyhlazení 0,4 s; v editoru drátěný obrys zóny a přechodu. Ikona `icons/APGEAmbientZone.svg`.
Test: uprostřed 0,98, v půlce přechodu 0,49, venku 0; vnitřní zóna s prioritou ztlumí vnější.

## ADR-490: Tinkt – guma / štětec na velkém obrázku nesekají (2026-12-16)
Snímek vrstvy pro Zpět se dřív četl z GPU synchronně na začátku každého tahu (desítky ms u velkého screenshotu);
teď se připraví ve volné chvíli po tahu (`PtLayer.prepare_snapshot` / `undo_snapshot`), další tah ho jen převezme.

## ADR-491: Landr – Blockout (rozvržení mapy šedými bloky) (2026-12-16)
Nový režim Blockout: Box, Wall, Floor, Ramp, Stairs, Tower, Building – tah po terénu (zeď / rampa / schody podél čáry),
výška posuvníkem nebo Shift+kolečko, přichycení 1 m, náhled obrysu se štítkem rozměrů; blok = šedý materiál s mřížkou
1 m + kolize (`ln_gen.gd` `blockout`), do uzlu „Blockout“, Undo. Ikony z Gemini (prompt 52). Test
`tests/landr/landr_blockout_test.gd`: 7 bloků, kolize, 10 × 10 × 8 m, Undo – OK.

## ADR-492: Landr – rychlejší sochání terénu (2026-12-16)
`APGETerrain.update_region` v editoru jen označí dlaždice; síť se postaví jednou za snímek (stávající uzel, jen nová síť),
kolize (HeightMapShape) až po 0,4 s klidu (štětec míří podle výšek). Dřív se po každém otisku stavěly nové uzly i kolize.

## ADR-493: Klay – Scale prvku, šipky polí bez skoků (2026-12-16)
Prvek má měřítko (`scale`, kolem pivotu, dědí se na obsah skupiny; v panelu Scale X / Y / Z; ukládá se). Pole X / Y / Z:
tah myší po stisku šipky (Godot) vypnutý – dělal skoky ±10 a zpět; šipky mění hodnotu přesně o krok.

## ADR-494: Klay / Landr – minimalistické ikony (2026-12-16)
`cut_min_icons.py` (čárové ikony z Gemini, tmavé pozadí → průhledné). Klay: transformace, výběr, pohled (prompt 47) a
malování / textury (49); Landr: blockout (52). Prompty 48, 50, 51 (modelování, sochání a režimy, ostatní) zatím nejsou.

## ADR-495: Klay – posun sochy (2026-12-16)
Posun sochy (stovky tisíc vrcholů) už vrcholy nepřepisuje: prvek má `offset` v transformaci (`world_transform`), sochání
s ním počítá; hotové pole sochy v mezipaměti (`KlayBuilder._sculpt_cache`, podle obsahu) a převod polohy hromadně
v enginu – přestavba po posunu 3 ms místo celé sochy. Test `tests/klay/klay_sculpt_move_test.gd` OK.

## ADR-496: Klay – paměť historie Zpět (2026-12-16)
Snímek pro Zpět ukládal celý dokument jako base64 text – socha s 500 tis. trojúhelníky = desítky MB na krok × 80 kroků
(uživatel: 6,5 GB). Teď `to_dict(raw)`: pole zůstanou jako pole a sdílejí paměť, dokud se nezmění; u velké sochy kratší
historie (6 mil. vrcholů / velikost sochy, 8–80 kroků).
Vše: neověřeno v GUI. Nevydáno.

## ADR-497: Landr – přehlednější ovládání, ikony Klay dokončeny (2026-12-16)
Pod režimy Landr je řádek nápovědy: název a popis vybraného nástroje, klávesa a „Esc = bez nástroje, RMB + WASD =
létání“; bez nástroje popis režimu. U nástrojů Blockout se skryje panel štětce a kruh poloměru, HUD ukazuje výšku,
přichycení a ovládání (tažení = blok, Shift+kolečko = výška, Esc, M = mapa). Doplněny minimalistické ikony Klay
z listů 48, 50 a 51 (ADR-494 tím hotové).
Test `tests/landr/landr_blockout_test.gd` OK. Vše: neověřeno v GUI. Vydáno 2026.12.108 (ADR-483–497).

## ADR-498: Landr – slučování křižovatek; Klay – výřez zóny přes okraj plochy (2026-12-16)
Landr: nová silnice nebo bloky přes existující křižovatku vytvářely druhou křižovatku na stejném místě – konec silnice
patřil dvěma křižovatkám, silnice se ořízly celé a rohové obrubníky vedly přes vozovku. `_make_junction` teď
křižovatku v dosahu sloučí (její ramena + nové silnice, staré přechody u ramen pryč), konec silnice použitý jinou
křižovatkou nepoužije znovu (silnice, která tudy vede, se rozdělí) a krátký úsek mezi dvěma křižovatkami se zkrátí
z obou stran nejvýš do poloviny. Rozbitá křižovatka z dřívějška se opraví kliknutím nástrojem Junction na ni.
Test `tests/landr/landr_roads_test.gd` (překrývající se bloky, silnice přes křižovatky) OK.
Klay: výřez zóny (dveře, okno), která se dotýká hrany plochy nebo jde přes ni či přes víc ploch po dřívějším řezu,
se už nezruší („The zone must lie inside the face“). `mesh_cut_zone_any`: uvnitř plochy čistý výřez jako dřív, jinak
ořez zóny všemi plochami ve stejné rovině (kus uvnitř + konvexní kusy kolem), body na hranách sousedních ploch se do nich
vloží (síť zůstane uzavřená, Deepen / Raise funguje). Test `tests/klay/klay_zone_edge_test.gd` OK.
Vše: neověřeno v GUI. Nevydáno.

## ADR-499: Předmět opravdu v ruce postavy (FPP i TPP) (2026-12-16)
Předmět z hotbaru visel v FPP u kamery a ruce postavy byly dole. Teď `APGECharacter` zvedne pravou ruku (IK dvou kostí
RightArm / RightForearm / RightHand, i jména Mixamo) – v FPP k místu vpravo dole před kamerou, v TPP před hrudník –
a `APGEHeldItem` dá předmět do dlaně (natočení podle pohledu, `hand_offset` / `hand_rotation_deg` předmětu).
Houpání, výměna a použití posouvají ruku i s předmětem. Plynulý náběh / pokles ruky; bez předmětu ruka zpět do animace.
Vypnutí: `APGECharacter.hold_pose = false` (pak staré chování). Postava bez kostí ruky = staré chování.
Test `tests/player/held_item_hand_test.gd` (snímky FPP / TPP). Vše: neověřeno v GUI. Vydáno 2026.12.109 (ADR-498–499).

## ADR-500: Mimikr – jádro mocapu z videa (ONNX Runtime, čtení videa, retarget) (2026-12-16)

**Kontext:** Fáze 1–2 návrhu `docs/NAVRH_Mocap.md` – uživatel chce animace postav z obyčejného videa, offline, bez Pythonu.

**Rozhodnutí:**
- C++ `APGEMocap` (modul apge_native): ONNX Runtime 1.20.1 (MIT) se načítá za běhu; knihovny (Windows: onnxruntime.dll +
  MSVC runtime vcruntime140/_1, msvcp140/_1; Linux: libonnxruntime.so) a model MediaPipe BlazePose GHUM full (Apache 2.0)
  jsou vložené v enginu zlib (`apge_mocap_data.gen.h`, model 7,6 MB, Windows 4,7 MB) a rozbalí se do
  `user cache/APGE/mocap/ort-1.20.1/`. `process(Image)` → 33 bodů v pixelech, 33 bodů ve světě (m), viditelnost,
  presence; výřez osoby (ROI) se sleduje ze snímku na snímek. ~19 ms/snímek (1 vlákno, cloud CPU).
- C++ `APGEVideoReader`: video přes Windows Media Foundation (MP4/MOV/AVI/WMV…, RGB32, posun na snímek), na všech
  platformách složka s obrázky (sekvence, nastavitelné FPS). Max šířka 960 px.
- GDScript `mocap/core/mk_solver.gd`: retarget na 15 kostí Persony/Klay (swing rodič→dítě z klidových směrů, báze pánve
  a hrudi z linií kyčlí/ramen, hlava z uší a nosu), One Euro filtr, doplnění výpadků, natočení dopředu, omezení kolen,
  uvolnění zakrytých končetin podle viditelnosti, kořen (výška nad nohou, pohyb z nohy na zemi), smyčka, zrcadlo,
  redukce klíčů (RDP). Výstup = animace formátu Klay.

**Ověření:** `tests/mk_core_test.gd` na renderované chůzi z boku (60 snímků): osoba ve všech snímcích, odchylka úhlů
kloubů proti skutečnosti P koleno 5,6°, L koleno 12,5°, P loket 5,6°, zakrytý L loket 19,7°; uložení do .klay a načtení OK.
Media Foundation (Windows) **neověřeno** (v cloudu jen sekvence obrázků); neověřeno v GUI.

## ADR-501: Mimikr – nástroj v Tools (karta „Mimikr“, Experimental) (2026-12-16)

**Rozhodnutí:** Nová karta editoru **Mimikr** (`APGEMocapEditorPlugin`, vzor Lootr; soubory rozbalené do
`res://.godot/apge/mocap/<hash>/`), v Tools jako **experimental** (ADR-486), grafika z Gemini (`docs/MIMIKR_GEMINI_PROMPTY.md`,
přirezáno `cut_mimikr_gemini.py`: 24 ikon Mk*, maskot, logo, obálky, tipy, prázdný stav).
- Horní lišta: jméno animace, Open video, **Analyze** (fialová #9B7BFF), Save to character.
- VIDEO: snímek s kostrou (zelená/žlutá/červená = jistota), tažením obdélník kolem osoby, časová osa s náhledy, úsek
  (závorky, From here / To here, I/O), přehrávání (mezerník, `,` `.`). Prázdný stav: přetáhni video + 6 tipů k natáčení.
- CHARACTER: 3D náhled postavy (KlayBuilder) s výslednou animací synchronně s videem, pohled zepředu/z boku.
- Vpravo: Target (.klay s kostrou Persony, kontrola `bind`), Capture (FPS sekvence, úsek), Cleanup (vyhlazení, foot lock,
  limity kloubů), Motion (na místě / s pohybem, natočit dopředu, smyčka, zrcadlo), Output (redukce klíčů, smazat video
  z projektu po uložení – do koše).
- Analýza běží po kouscích v `_process` (editor nezamrzne); změna nastavení přepočítá animaci bez nové analýzy.
- Uložení: animace se zapíše do .klay postavy (stejné jméno se přepíše) a otevře se Klay.
- Video lze přetáhnout z FileSystemu i z Průzkumníka (files_dropped).

**Ověření:** `tests/mk_ui_test.gd` (Linux, xvfb): prázdný stav, nalezení postavy, otevření, analýza 50 snímků (1,8 s),
přepočet, uložení do .klay – OK. Windows build přeložen. **Neověřeno v GUI** na Windows, Media Foundation neověřeno.

## ADR-502: Mimikr – video se načítá na pozadí, výběr přes okno Windows, nedávná videa (2026-12-16)

**Kontext:** Uživatel (2026.12.110): po nahrání videa editor po chvilce kompletně zamrzne. Příčina: `APGEVideoReader.get_frame`
skákal ve videu (Media Foundation `SetCurrentPosition` → dekódování od klíčového snímku, až 600 snímků v plném rozlišení,
na hlavním vlákně) – 12 náhledů časové osy = 12 skoků, u videa z mobilu (1080p/4K, H.265) to trvá minuty.
Dále chtěl náhledy videí a lepší výběr souboru „jako Průzkumník Windows“.

**Rozhodnutí:**
- `APGEVideoReader` dekóduje celé video **jednou, po sobě, ve vlákně** (vlastní COM/MF, `ENABLE_ADVANCED_VIDEO_PROCESSING`,
  RGB32 rovnou v cílové velikosti, jinak v původní; `IMF2DBuffer::Lock2D` pro správný krok řádku) do paměti jako JPG (q 0,9,
  šířka max 720 px). `open()` jen přečte údaje (ms), `get_frame(i)` vrací hotový snímek nebo null. Proměnná frekvence
  (mobil): podle časové značky se doplní vynechané snímky, aby index = čas × fps. Limit 3 min (`max_frames`).
  Nové: `is_loading`, `get_loaded_count`, `get_load_progress`, `set_max_frames`. Sekvence obrázků jde stejnou cestou.
- Mimikr: během načítání průběh ve stavovém řádku, první snímek a náhledy hned, Analyze až po načtení.
- Výběr videa: `FileDialog` s `use_native_dialog` = okno Windows (Průzkumník: náhledy videí, oblíbené, hledání);
  vybraný obrázek otevře celou složku jako sekvenci. Otevře se ve složce posledního videa.
- Nedávná videa (12, s náhledem z 30 % videa) v `cache/APGE/mocap/recent` – mřížka na úvodní obrazovce (klik = otevřít).

**Ověření:** `mk_core_test` (open() 4 ms, načtení ve vlákně, analýza OK), `mk_ui_test` (Analyze zakázané při načítání,
náhledy, nedávná videa, analýza, uložení) – OK na Linuxu; Windows build přeložen. Media Foundation a nativní okno
**neověřeno v GUI** (jen Windows). Vydáno 2026.12.111.

## ADR-503: Animace z Mimikru i do modelu hráče; oprava pádu při zadání jména animace (2026-12-16)

**Kontext:** Uživatel (2026.12.111): animaci uloženou z Mimikru do .klay hráč nemá – `APGECharacter › character_model`
je hotová scéna (.tscn z Persony nebo .glb z Klay), ne .klay. A při psaní jména animace hráči (Animations › anim_*) editor
spadl (signal 11; backtrace: `set_property` → `set_anim_name` → `_resolve_animations` → `AnimationPlayer::get_animation_list`
na uvolněném objektu). Příčina pádu: instance modelu měla cestu ke scéně, editor ji po změně souboru postavy znovu načetl
(nahradil uzel) a `anim_player` / `skeleton` / `model_instance` ukazovaly do uvolněné paměti.

**Rozhodnutí:**
- Mimikr › Save to character: kromě .klay aktualizuje i `<jméno>.tscn` / `.scn` vedle něj (animace se přidá / nahradí
  v AnimationPlayeru, `mocap/core/mk_sync.gd`) a znovu vyexportuje `.glb` z `export_path` dokumentu (stínování z předchozího
  exportu: unlit → unshaded, jinak vertex); v editoru `update_file` / `reimport_files`, načtená scéna se nahradí v mezipaměti
  a dostane signál `changed`. Stav řekne, co se aktualizovalo, a jestli jméno animace hráč použije sám (idle/walk/run…).
- `APGECharacter`: ukazatele do modelu se ověřují přes `ObjectID` (`_check_parts`) – při zániku se vynulují a model se
  odloženě postaví znovu; instance modelu nemá `scene_file_path` (editor ji nenahrazuje); změna `character_model`
  (signál `changed`) → model se postaví znovu.

**Ověření:** `tests/mocap/mk_sync_test.gd`: uložení z Mimikru → .tscn má novou animaci, APGECharacter ji má po přestavbě
modelu, `anim_walk` ji dohledá, po smazání modelu „za zády“ zadávání jmen nespadne a model se postaví znovu – OK (Linux).
Mk core / UI testy OK. Windows build přeložen. Neověřeno v GUI. Vydáno 2026.12.112.

## ADR-504: Mimikr – analýza ve vlákně, víc animací z jednoho videa, Find loop (2026-12-16)

**Kontext:** Uživatel: „zkus ještě nějak zdokonalit Mimikr“.

**Rozhodnutí:**
- Analýza běží v GDScript `Thread` (APGEMocap ve vlákně, `APGEVideoReader.get_frame` je thread-safe); hlavní vlákno jen
  sbírá výsledky přes `Mutex`, ukazuje průběh a snímek. Analyze ↔ **Stop** (výsledky zůstanou). Zavření / nové video vlákno zastaví.
- Výsledky se pamatují po snímcích: Analyze zpracuje jen chybějící snímky úseku; změna úseku nad analyzovanými snímky
  přepočítá animaci hned. Změna rámečku osoby výsledky zahodí. → Jedno video = víc animací (úsek + jméno + Save).
- Po začátku sledování (i po skoku ve snímcích) se první snímek zpracuje dvakrát (podruhé s výřezem kolem osoby).
- **Find loop**: póza = světové body ramen/loktů/zápěstí/kyčlí/kolen/kotníků vůči pánvi bez natočení; hledá dvojici
  (začátek v prvních 0,5 s, konec ≥ 0,4 s dál) s nejmenším rozdílem pózy i o 2 snímky dál (směr pohybu), z téměř
  stejně dobrých bere nejkratší (jeden cyklus); nastaví úsek a zapne Loop.

**Ověření:** `mk_ui_test`: analýza ve vlákně, doanalyzování jen 10 chybějících snímků, Find loop na renderované chůzi
najde cyklus 30 snímků (= skutečná perioda, rozdíl 0,01), uložení OK; `mk_core_test`, `mk_sync_test` OK (Linux).
Windows build přeložen. Neověřeno v GUI. Vydáno 2026.12.113.

## ADR-505: Mimikr – přehrávání animací na modelu, postava bez „pulzování“ (2026-12-16)

**Kontext:** Uživatel: „chci aby se animace dala pustit přímo na modelu (preview v Mimikru), také oprav to, že postavy
z nějakého důvodu vypadají, jako že pulzují“.

**Zjištění:** Náhled postavy v Mimikru se stavěl z dokumentu bez animací → `KlayBuilder.build_scene` u postavy z Persony
nepostavil kostru ani AnimationPlayer → model v náhledu stál bez pohybu. Render animace walk z Mimikru na postavě
uživatele (patrik.klay): první snímek propadlý do dřepu, výška pánve kolísala snímek od snímku (šum v hloubce) → „pulzování“.

**Rozhodnutí:**
- Náhled se staví s animacemi (kostra + AnimationPlayer), přehrávání zastavené; když AnimationPlayer chybí, přidá se.
- Pod modelem: Play / pauza (smyčka, nezávisle na videu) a výběr animace: výsledek Mimikru (sleduje video) nebo kterákoli
  animace postavy z .klay (převod `MkSync.make_animation`). Přehrání videa volné přehrávání na modelu vypne.
- Solver: `_reject_outliers` – snímek, jehož póza (12 kloubů vůči pánvi) se liší od průměru sousedů (±2) víc než
  max(8 cm, 4× medián), se zahodí a doplní interpolací; výška pánve: medián 5 snímků + klouzavý průměr (~0,15 s podle Smoothing,
  u smyčky přes konec).
- APGECharacter: `anim_preview` (jen editor, neukládá se) – vybraná animace hraje na modelu ve scéně.

**Ověření:** `tests/mocap/mk_pulse_test.gd` na patrik.klay: kmitání výšky pánve 0,0016 m/snímek², první snímek v normální
výšce, 3 chybné snímky zahozeny, nabídka 8 animací, výsledek i idle hrají na modelu, pauza OK; core / UI / sync testy OK.
Windows build přeložen. Neověřeno v GUI. Vydáno 2026.12.114.

## ADR-506: Mimikr – video z boku bez zkřížených nohou, jen vybrané části těla (2026-12-16)

**Kontext:** Uživatel (screenshot, video chůze z boku, kamera jede s člověkem): „proč vypadá animace tak divně z tohoto videa?“
a „ať si můžu vybrat, že si z animace vezmu třeba jen animaci ruky“.

**Zjištění:** Na jeho videu (mixkit 4855, 1280×720, 29,97 fps) MediaPipe strany nepletl, ale video je z boku (natočení 76°):
směr „do strany“ postavy je pro kameru hloubka a ta je z jedné kamery nejistá → nohy se rozjížděly / křížily do stran,
pánev a ramena se kroutily (render pohledu zezadu na patrik.klay).

**Rozhodnutí:**
- Solver: natočení pohledu se počítá vždy; síla korekce `w = clamp((|sin(yaw)| − 0,35) / 0,5) × side_view_fix`.
  Ve srovnaném prostoru (X = do strany postavy): boční odchylka kolen / kotníků / pat / špiček od své kyčle × (1 − 0,85 w),
  loktů / zápěstí / prstů od ramene × (1 − 0,4 w), hloubkový rozdíl stran pánve a ramen × (1 − 0,7 w). Volba
  „Side video fix“ (Motion, výchozí zapnuto). Bez Face forward se body otočí zpět.
- Části těla: `solver.parts` (hips + root, spine, head, arm_l/r, leg_l/r) → `_to_anim` zapíše jen vybrané kosti.
  Panel „Body parts“: zaškrtávátka + rychlé volby All / Arms / Upper body / Legs. „Merge into existing animation“
  (výchozí zapnuto): při částečném výběru zůstanou ostatní kosti z existující animace stejného jména (délka = delší z obou).

**Ověření:** `tests/mocap/mk_parts_test.gd` na videu uživatele (snímky 14–46) a patrik.klay: kotníky max. 3,6 cm do strany
od kyčle (předtím viditelně rozkročené), jen ruce → 6 kostí, sloučení do walk ponechá 9 kostí nohou / těla; core
(koleno 5,5° / 12,6°, loket 8,2° / 19,7°), UI, sync a pulse testy OK. Neověřeno v GUI. Vydáno 2026.12.115.

## ADR-507: Persona – mužské postavy méně „ženské“ (2026-12-16)

**Kontext:** Uživatel: „postavy mužů vypadají tak jako strašně zženštile“.

**Zjištění:** Render předloh Alex / Dre / Nerd zepředu, z boku a zezadu: široká pánev, plná stehna a hýždě, úzká
ramena a tenké paže – základní síť MakeHuman (macro male-young-…) působí u mužů měkce.

**Rozhodnutí:** `PeBase.weights` – pro fem < 0,5 přičte k lokálním změnám „V“ tvar o síle (0,5 − fem) × 2 × `MASC_BOOST`:
shoulders-incr 0,55, hips-decr 0,75, leg_w-decr 0,35, waist-incr 0,25, neck_w-incr 0,35, arm_w-incr 0,3 (sčítá se
s hodnotami uživatele). Ženské postavy beze změny. Náhledy předloh se přegenerují samy (klíč obsahuje hash souborů Persony).
Hotové postavy se změní až po novém uložení v Personě (Open in Klay / Add to scene).

**Ověření:** `tests/mocap/pe_masc_render.gd` – před / po (Alex, Dre, Nerd ze 3 stran): širší ramena, užší pánev a stehna,
bez artefaktů. Neověřeno v GUI. Vydáno 2026.12.116.

## ADR-508: Persona – postavy bez prohnutých zad (2026-12-16)

**Kontext:** Uživatel: „postavy mají strašně prohnutá záda“.

**Zjištění:** Profil zad základní sítě (Alex, záda = +Z): hýždě +0,096 m (0,90 m), bedra +0,021 m (1,10–1,15 m),
horní záda +0,051 m → bedra propadlá 7,5 cm za hýžděmi (silná lordóza).

**Rozhodnutí:** `PeBase._straighten_back` po vyhodnocení morfů (síla `POSTURE` × 1 u mužů … 0,6 u žen): jen zadní strana
(z > z kloubu pánve) v pásmu −0,22…+0,42 m od pánve, bez vrcholů rukou a hlavy (váhy vrcholů); hýždě: odstup od osy
× (1 − 0,25·bump), bump se středem 3 cm pod pánví; bedra: +2,2 cm·bump (střed +0,19 m) jen u zadní plochy.

**Ověření:** profil po úpravě: hýždě +0,070, bedra +0,040, horní záda +0,051 (`tests/mocap/pe_back_profile.gd`);
render z boku a ze 3/4 (`tests/mocap/pe_back_render.gd`, Dre): rovnější bedra, menší hýždě, bez artefaktů. Neověřeno v GUI.
Vydáno 2026.12.117 (ADR-507 vydáno 2026.12.116).

## ADR-509: Landr – přesnější napojování silnic (2026-12-16)

**Kontext:** Uživatel (3 screenshoty): napojení na konec silnice u křižovatky dělalo zmatek (nová silnice se napojila
na konec zakrácený do existující křižovatky), T napojení šikmo a těsně u přechodu / křižovatky; „ať můžu přesněji napojovat silnice“.

**Rozhodnutí (`apge_terrain_editor.cpp`):**
- `_road_snap`: „konec“ (kind 1) jen u volného konce (trim < 0,05 m) → „Continue this road“; konec zakrácený do křižovatky
  se nenabízí. T (kind 2): bod se drží ≥ polovina šířky nové silnice + 3 m od zakrácení do křižovatky (posune se na nejbližší
  volné místo, poloha i směr se dopočítají z křivky).
- `_road_aligned_points`: kolmý nájezd půl šířky cílové + max(6 m, šířka nové + 2 m); pomocný bod od vzdálenosti
  půl šířky + max(8, šířka + 4).
- Kreslení: Shift = směr po 15° vůči předchozímu úseku (první úsek vůči ose X) a délka po 0,5 m; Ctrl = bez přichycení.
  U kurzoru délka úseku a „turn N°“ / „90° to the road“, u T čárkované vodítko kolmého nájezdu.

**Ověření:** `tests/landr/landr_roads_test.gd` (RT_TEST, editor v xvfb) – všech 30 kontrol OK (T z přichyceného začátku,
kolmý bod, pokračování z volného konce, bloky, křižovatky bez chyb). Nové chování přichycení / Shift / Ctrl neověřeno v GUI.
Vydáno 2026.12.118.

## ADR-510: Landr – elektrické vedení (sloupy + dráty k bodům Wire…) (2026-12-16)

**Kontext:** Uživatel: „chci mít v Landr nástroj pro pokládání elektrických sloupů a samotného vedení, dráty by se dynamicky
propojovaly s body, které bych na modelu nastavil“ + prompty pro Gemini na ikony.

**Rozhodnutí:**
- Nový uzel `APGEPowerLine` (`module/apge_power_line.*`, kategorie World, ikona `icons/APGEPowerLine.svg`): sloupy = přímé
  děti Node3D (uloží se se scénou, dají se posouvat / otáčet / duplikovat); body drátů = uzly s názvem „Wire…“ (Marker3D)
  nebo ve skupině `apge_wire`, seřazené přirozeně podle jména. Dráty = vnitřní MeshInstance3D „Wires“ (neukládá se):
  trubka (5 stran) po parabole s průhybem `wire_sag` × rozpětí, `wire_segments`, `wire_thickness`, `wire_color` /
  `wire_material`, `close_loop`. V editoru se každý snímek porovná hash poloh bodů drátů → při změně přestavba.
  Sloup otočený o 180° (opačné pořadí bodů) se napojí „křížem“, aby se dráty nekřížily.
- Vestavěný sloup (bez `pole_scene`): dřevěný kůl (`pole_height`, výchozí 9 m), příčník 2,2 m, 3 izolátory, Marker3D Wire1–3.
- Landr › Roads › **Utilities › Power line** (TOOL_POWER_LINE = 94, kreslicí nástroj): sloupy v kliknutých bodech
  a rovnoměrně po rozestupu (výchozí 35 m, 0 = jen kliky), výška terénu, natočení příčníku napříč vedení (`align_poles`);
  volby: rozestup, výška, průhyb, model sloupu (PackedScene). Skupina „Utilities“ pod terénem, Undo celé vedení.
- Ikony z Gemini (`docs/LANDR_POWERLINE_GEMINI_PROMPTY.md`): LnPowerLine, LnPoleSpacing, LnWireSag (96 px); 4. ikona
  (vlastní model a body drátů) nedodána – zatím nepoužita.

**Ověření:** `tests/landr/landr_powerline_test.gd` (editor, RT_TEST): 7 sloupů na trase 3 bodů, 18 drátů, sloupy a body
uložené se scénou, sloup na terénu, posun sloupu i bodu Wire2 přestaví dráty, vlastní model se 2 body → 6 drátů, otočení
o 180° → stále 2 dráty na rozpětí; snímek z editoru OK. Neověřeno v GUI na Windows. Vydáno 2026.12.119.

## ADR-511: Landr – navázání a odbočky vedení, drát k objektu, nahrazování objektů, budova z bloku, štětec detailů, přesné pokládání (2026-12-17)

**Kontext:** Uživatel: napojovat další sloupy na položené, samostatně napojit drát z vedení na dům / objekt, lepší pokládání
objektů a nahrazování blockoutu reálnými objekty, z bloku podle velikosti vytvořit model (dům) a blok jím nahradit,
lepší nástroje na detaily a menší objekty, preciznost, rychlá výměna modelů vedení a obecně replace objektů.

**Rozhodnutí:**
- `APGEPowerLine`: `start_anchor` / `end_anchor` (NodePath na cizí sloup / objekt) – první / poslední „sloup“ vedení;
  bez bodů Wire… = jeden bod (všechny dráty do něj); `replace_poles(scene)` + tlačítko v Inspectoru
  „Replace all poles with Pole Scene“ (poloha, natočení, jména a pořadí zůstanou). Trubka drátu `add_wire_tube` sdílená.
- Nový `APGEPowerWire` (World): drát z `from_node` do `to_node`, průhyb / tloušťka / barva, v editoru sleduje polohy.
- Power line: přichycení ke sloupu (3 m, štítek u kurzoru). Začátek na posledním sloupu vedení → vedení se prodlouží
  (Undo); začátek na jiném sloupu → odbočka (`start_anchor`); konec na sloupu → `end_anchor`.
- Nástroje: **Wire to object** (Roads › Utilities, TOOL_WIRE_DROP 98): klik na sloup / bod Wire (40 px), pak na objekt →
  Marker3D „WireAnchor“ jako dítě objektu (pohybuje se s ním) + APGEPowerWire ve skupině Utilities.
  **Replace** (Objects, TOOL_REPLACE 95): klik na objekt (blok, sloup, položený model) → vybraný model ze seznamu na stejné
  místo (dno a střed půdorysu); velikost Auto (blok = vepsat se zachováním poměrů, jinak ponechat) / ponechat / vepsat /
  natáhnout; Shift = všechny stejné (stejná scéna, síť, druh bloku; u sloupu celé vedení). Výběr objektu: paprsek na sítě,
  kořen = blok / sloup / dítě skupin Props, Blockout, Landr, Utilities nebo kořene scény (silnice a terén ne).
  **Make building** (Blockout, TOOL_BLOCK_BUILD 96): blok → budova z Brikku (`bk_screen.building_from_box`: patra po ≈3 m,
  místnost w × d na každém patře, okna po 2,6 m, dveře v přízemí, sedlová / plochá střecha), uloží se do res://buildings
  a nahradí blok; Shift = všechny bloky Box / Building. Brikk obrazovka se vytvoří i bez otevření karty
  (`APGEBrikkEditorPlugin::get_screen`). Tlačítko „Replace blocks with a model…“ → Objects › Replace.
  **Details** (Objects, TOOL_DETAIL 99): štětec – po kapkách (počet na kapku) pokládá vybraný model na terén i objekty
  (paprsek shora, natočení podle normály), velikost podle Scale min / max, skupina Props/Details, jedna akce Undo na tah.
- Přesnost: Place – šipky posunou naposledy položený objekt (krok = mřížka nebo 0,1 m, Shift × 10, Alt × 0,1, ve směru
  kamery přichyceném k osám), PgUp / PgDn výška (Undo, slučuje se). Nápověda dole podle nástroje.
- Undo: `_ln_begin/_ln_add/_ln_remove/_ln_commit` + nové `ln_moves` (pořadí dětí – sloupy vedení).

**Ověření:** `tests/landr/landr_objects_test.gd` (editor, RT_TEST): prodloužení 3 → 5 sloupů (12 drátů), odbočka ze
středního sloupu (start_anchor, 6 drátů), blok → model (vepsáno, měřítko 3), blok Building → budova z Brikku (10,8 × 8,8 m,
výška 9,3 m), drát ze sloupu k budově (kotva v budově), Shift nahrazení všech sloupů vedení, náhled materiálu – vše OK.
Neověřeno v GUI na Windows.

## ADR-512: Náhledy materiálů jako 2D obrázek s malou koulí (2026-12-17)

**Rozhodnutí:** patch `editor/inspector/editor_preview_plugins.cpp` (apply_apge_native.py): `EditorMaterialPreviewPlugin`
vyrenderuje materiál na čtverec přes celý náhled (quad 2,6 × 2,6 m, líc ke kameře) a do pravého dolního rohu vloží
zmenšenou kouli (42 %) na tmavém kruhu → v Contents, FileSystemu i Inspectoru je vidět textura a zároveň je poznat,
že jde o materiál. Platí pro všechny prostorové materiály (StandardMaterial3D, ShaderMaterial). Ověřeno testem (roh vyplněný).

## ADR-513: Landr – vzhled „tmavá břidlice + tyrkys“ a jednotné ikony (2026-12-17)

**Rozhodnutí:** 108 ikon Landru přegenerováno v jednom stylu (Gemini, `docs/LANDR_IKONY_GEMINI_PROMPTY.md`, nařezáno
`cut_landr_all.py` podle `landr/icons_manifest.tsv`) + 9 ikon nových nástrojů. UI kit: uživatel zkusil cartoon kit
(tráva/kámen/dřevo, odloženo v `_drafts/landr_ui_cartoon`) a zvolil tmavý břidlicový kit s tyrkysovou
(`_drafts/landr_ui_kit_slate.png` → 43 dílů v `landr/art/ui`). `_style_cartoon()`: panel s pruhem hlavičky, kategorie
i nástroje = dlaždice (vybraná svítí tyrkysově), tlačítka/výběry/pole/zaškrtávátka/přepínače z kitu, světle šedé písmo bez
obrysu, nadpisy sekcí tyrkysově. Ikony větší (kategorie 34 px, nástroje 36 px), panel 376 px ve všech režimech, bez nástroje
se schovají volby silnic/měst a štětec (mimo Sculpt/Paint), opravené TTR s ne-ASCII znaky (String::utf8).
Zbývající ikony (16, `docs/LANDR_IKONY_ZBYVAJICI_GEMINI.md`): LnWorldMap, LnPanels, LnRefresh, LnAddPreset,
LnSurfaceGrass/Dirt/Rock/Sand/Auto, LnForestDensity, LnGuardrail, LnLakeDraw, LnModelScene, LnModelMesh, LnSearch,
LnRecent – v kódu napojené, do jejich nahrání se použije záložní ikona (meta `icon_fallback` / `icon_editor`).
Bez obrázků kitu zůstává dřívější plochý vzhled. Neověřeno v GUI (v cloudu snímky všech 8 režimů OK).

## ADR-514: Story – vzhled podle UI kitu (břidlice + tyrkys), nové ikony, zastavení náhledu zvuku (2026-12-17)

**Rozhodnutí:** Story přešla z fialové na paletu Landru (ACCENT #4cb9ca, tmavá břidlice). `_apply_theme()` dává celé
obrazovce téma z dílů kitu (`story/art/ui/kit` = kopie dílů Landru: tlačítka, pole, výběry, zaškrtávátka, tooltip),
vybraná věc (režim v liště, karta questu, tlačítko) má tyrkysový obrys (`_outline_box`). Lišta režimů má nové ikony
(StBoard, StQuests2, StDialogues2, StCharacters2, StValidate) a popisky v tooltipu; kapitoly mají nadpis s ikonou
a tyrkysovou linkou, karty questů pořadové číslo a úchyt pro přetažení (StDrag), kroky jako zaoblené štítky.
Náhled hudby / hlasu: tlačítko se při hraní změní na Stop (StStopSound), v horní liště se objeví „Stop sound“,
zastaví i Esc a odchod ze Story (dřív to nešlo vypnout). Tlačítko „Stop“ u hudby (= hudba ztichne) přejmenováno na
„No music“. Díly Story kitu (`story/art/ui/*.png`, 33 kusů) a 16 ikon nařezány z Gemini (`_drafts/sheets`); díly karet
a bublin mají v sobě vzorové čárky, proto se zatím kreslí ploše ve stejných barvách. Neověřeno v GUI (snímky v cloudu OK).

## ADR-515: Animace ve vrstvě – jen vybrané končetiny přes chůzi (Mimikr, Klay, Lootr, APGECharacter) (2026-12-17)

**Rozhodnutí:** `APGECharacter.play_layer(animace, fade, speed, loop)` / `stop_layer()` / `is_layer_playing()`, signál
`layer_finished`. Animace hraje po AnimationPlayeru (process_priority 10) jen na kostech, které má (stopy
rotace/pozice/měřítka; pozice kořene se nebere), plynule se prolne a jednorázová se na konci sama vrátí k pohybu.
Základ pod vrstvou se pamatuje, takže kost, kterou základní animace nehýbe, se po skončení vrátí. Jméno se hledá
i v knihovnách (`lib/name`) a bez ohledu na velikost písmen. Klay: v animaci „Body: …“ (celé tělo / horní polovina /
obě ruce / pravá ruka / jednotlivé části) → `anim["parts"]`; export (KlayBuilder, Mimikr MkSync) bere jen kosti
těch částí (`KlayAnim.part_of` podle jména kosti nebo nadřazené kosti – prsty patří k ruce), náhled v Klay hýbe jen
jimi. Mimikr: vybrané části těla + „Merge…“ vypnuté = uloží se `parts` (animace ve vrstvě). Lootr / APGEItem:
`use_animation` (+ `use_animation_speed`) – při použití předmětu hraje postava animaci ve vrstvě (výběr z animací
postav v otevřené scéně). Testy `tests/klay/layer_test.gd` 6/6, `mask_test.gd` (export jen RightArm/Forearm/Hand).
Neověřeno v GUI.
