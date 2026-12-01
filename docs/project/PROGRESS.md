# Progress

## 2026-11-17 – Nanite úroveň 1,5, benchmark, úspory (ADR-165)

- **APGE LOD – shluky:** obří sítě se ve vlákně rozřežou na prostorové shluky (24 m) s vlastním LOD, cullingem a okluderem; drobnosti nevrhají stínové mapy. Test `apge_lod_cluster_tests` 9/9 (200×200 m → 100 shluků, 79 524 trojúhelníků zachováno), `apge_lod_tests` beze změny (12,3 mil. → 25,6 tis. primitiv).
- **Benchmark:** `tests/tools/apge_benchmark.tscn` + `tools/run_benchmark.bat` – reprezentativní scéna, 9 kroků (atmosféra, mraky, déšť, RT, GI/AMV, optika, DOF, LOD, bez RT), CPU/GPU čas snímku, p95, draw cally, primitiva, VRAM → `temp/benchmark/benchmark.json`. Čeká na spuštění na PC (RTX 3060).
- **Benchmark na RTX 3060 (1. běh, 2092×1080):** základ 5,0 ms GPU; mraky +0,6; déšť +0,5; RT +0 (malá scéna); GI/AMV +0; DOF +0,8 ms GPU. GPU není úzké hrdlo. Problém je CPU v kroku LOD: snímek 7,9 → 15,3 ms, render CPU 1,9 → 8,1 ms (draw cally 116 → 405, primitiva 2,6 M → 0,23 M). Podezření: okludery z terénu (až 200 k vrcholů) rasterizované na CPU. Oprava: strop okluderu 3000 trojúhelníků (`occluder_max_triangles`). Benchmark rozšířen o 8a (LOD bez okluderů), 8b (+ okludery, shluky), 8c (occlusion culling vyp.) a sloupce render CPU / `_process` ms; oprava chyby `!is_inside_tree()` v `apge_rt._sun_direction`. Druhý běh: viníkem nebyly okludery, ale shluky – 9 terénních sítí se rozřezalo na 1089 shluků (render CPU 7,45 ms, 72 fps). Shluky teď mají cíl ~8192 trojúhelníků a max. 16 na síť (`cluster_cell_m`) → 109 shluků, krok 8b **116 fps, render CPU 2,85 ms** (dříve 65–72 fps), krok 9 (vše kromě RT) 131 fps. GPU ~7 ms tvoří hlavně atmosféra, mraky, déšť a DOF, ne geometrie. Benchmark: log do `temp/benchmark/log_<n>.txt`, bat bez `pause`, pojistka OS.kill po ukončení, statistika LOD v logu. Testy: LOD shluky 9/9, check 406/0.
- **Rozpad GPU (benchmark A0–A9, RTX 3060, 1080p):** vypínání po jednom – SSR 0,9 ms, DOF+expozice 0,7, glow 0,5, stíny slunce 0,3, objemová mlha 0,2, stíny lamp 0,1; 75 % rozlišení −2,3 ms (scéna je omezená počtem pixelů). Úpravy: SSR se vypíná, když běží RT odrazy (`apge_rt._apply_ssr`), SSR max 40 kroků, glow upscale lineární, nové nastavení `video/upscaler` (bilineární / FSR 1 / FSR 2, výchozí FSR 1 při render_scale < 1). Výsledek: krok RT **164 fps / 5,24 ms GPU** (dříve 140 fps / 6,16 ms), A0 6,89 → 6,47 ms GPU. Testy: check 406/0, survival 453/453, weather 265/265, scene2d 194/194.
- **Vizuál bahna (ADR-169):** `world/shaders/apge_ground_fx.gdshaderinc` – dno a val stop odhalí rozryté bahno (PBR vrstva groundmud_01) místo trávy, sešlapaná tráva kolem, čerstvé otisky mokré jen za mokra, okluze v hloubce, voda v kolejích (hladina podle mokra, kroužky deště), stlačený namodralý sníh ve stopách a třpyt zrn. Otisk boty = pata + přední část chodidla, profil s rovným dnem a strmou stěnou. Napojeno do `noise_terrain.gdshader` i `terrain.gdshader`; procedurální terén má nově sníh ze `snow_cover`. Ověřeno náhledy (lavapipe): mokro, vlhko, sníh.
- **Objemový sníh (ADR-170):** modul `systems/rendering/snow/apge_snow_volume.gd` + `world/shaders/apge_snow_volume.gdshader` – síť 24 × 24 m (320² vrcholů, nastavení `video/snow_volume`) leží na zemi (výška z paprsků do statické kolize, 128² s dopočtem jen nových řádků) a má skutečnou tloušťku; stopy ji prohnou až k zemi s valem, u zdí a kamenů sníh drží spodní úroveň (závěj), svislé plochy se zahodí. Závěje protažené větrem, mokrý sníh slehlý a šedší, při sněžení se stopy zasypávají (trail mapa) a dna zesvětlí. Počasí: SeasonController (hra) – hloubka přibývá se sněžením, sesedá, taje; SceneAtmosphere (scéna) – počasí Sněžení / Vánice / Zasněženo / Obleva, teplota, přepis hloubky, vypínač objemového sněhu, vločky SnowFall i v náhledu. Globály `snowfall`, `snow_wetness`. Testy: check 407/0, weather 265, scene2d 194, survival 453; shadery terénu se kompilují.
- **PBR podle Crimson Desert / RAGE (ADR-171):** `world/shaders/apge_surface_detail.gdshaderinc` – parallax occlusion mapping (10–32 kroků podle úhlu, do 30 m) s posunem hloubky (DEPTH – reliéf je v depth bufferu jako SPOM v Crimson Desert), stín reliéfu ke světlu ve vlastním light() (Burley + GGX), tmavé spáry z výšky (AO + špína), mech ve vodorovných spárách, mokrost podle pórovitosti a voda ve spárách. Hloubka a mech podle druhu materiálu (`PbrLibrary.relief`: kámen 2,5–3,5 cm, dlažba 1,2 cm, omítka 6 mm). Terény: `surf_cavity`. Zapnuto ve všech `*_pbr` variantách ps1_surface. Náhled ruiny (lavapipe) před/po. Testy: check 407/0, survival 453, všechny ps1_surface shadery a terény se kompilují.
- **3D skeny (ADR-172):** `systems/rendering/scan/apge_scan_library.gd` – GLB/glTF bez editoru (GLTFDocument): LOD sítí, základ omezený rozpočtem (výchozí 400 k trojúhelníků – vyšší detail by na obrazovce nebyl vidět), stínová síť a kolize z nejhrubší úrovně, textury se stropem 4096 px, mipmapy, komprese BC (normály zvlášť); cache `res://.apge_cache/scans/*.scn` (binární, komprimovaná). `apge_scan_streamer.gd` – asynchronní načítání v okruhu kamery (vlákna), uvolnění za okruhem s rezervou, strop trojúhelníků v paměti, mizení podle velikosti na obrazovce; nezpracovaný sken zpracuje ve vlákně. `tools/process_scans.bat` předzpracuje `assets/scans`. Test `tests/tools/apge_scan_tests.tscn`: koule 1,2 M trojúhelníků + 8K textura → 150 k, LOD, stínová síť, 2048 px, kolize, streamování 12/12 OK.
- **Objemová mlha APGE (ADR-173):** `systems/rendering/fog/apge_fog.gd` + `world/shaders/apge_fog.gdshader` nahrazují homogenní mlhu Godotu: blízko froxelová mlha (světla, stíny, paprsky slunce, světlo oblohy, dočasná reprojekce) s hustotou z FogVolume kolem kamery – útlum z dohlednosti (Koschmieder 3,912/V), výškový úbytek nad zemí (paprsek do kolize), přízemní mlha v údolích posouvaná větrem; daleko hloubková mlha se stejnou dohledností. Počasí: každá předvolba má dohlednost, výšku vrstvy a přízemní mlhu (Mlha 220 m, Vánice 150 m, Déšť 2,5 km, Jasno 40 km…); dynamicky se útlumy mlhy, deště, sněžení a vlhkosti sčítají. Hra: GameDaylight předává dohlednost z ViewDistance. Nastavení `video/apge_fog`. Náhled jasno / opar / mlha (lavapipe). Testy: check 410/0, scene2d 194 (2 testy upraveny na dohlednost), weather 265, survival 453.
- **Sloučení s Godotem (ADR-174, rozpracováno):** plugin APGE má hlavní obrazovku „APGE“ ve skutečném editoru (vedle 2D/3D/Skript) s nástroji enginu – editor mapy, studio interiérů, rozcestník, hra, předzpracování skenů, benchmark, náhledy; spouští se uvnitř editoru (karta Hra). Vlastní build: místo MSVC (zablokované UAC) křížové sestavení na Linuxu přes mingw-w64 – `tools/engine_build/build_mingw.sh` + `apge_editor_default.patch` (spuštění APGE bez argumentů vedle projektu otevře rovnou editor; branding ikona, splash, název). Sestavení běží v cloudu (Godot 4.7.2 + modul apge_core, bez OpenXR/WebRTC/Theora/Mono, text server fallback) – ~2 500 souborů na 2 jádrech, pokračuje v dalších krocích; výsledkem bude `APGE_vlastni.exe`.
- **Benchmark nových systémů (RTX 3060, 18. 11.):** PBR na všech objektech scény +0,8 ms GPU, POM navíc +0,8 ms (zátěžová scéna – 600 objektů s reliéfem), objemová mlha 220 m a objemový sníh pod 1 ms. Kroky 10–12 v `apge_benchmark`.
- **Oprava bílého problikávání:** oslnění kamery (`apge_camera_fx`) se počítalo na CPU i ze slunce/lampy za budovou nebo mraky → při pohybu bílé záblesky přes celou obrazovku. Teď paprsek do kolize (zakrytý zdroj neoslní), slunce tlumí oblačnost (globál `sun_visibility` z atmosféry a GameDaylight), pomalejší náběh oslnění.
- **Vzdálené mraky:** zrnitý „pletený“ vzor u obzoru – dlouhé paprsky měly málo kroků a plný posun vzorků po pixelech. Teď až 4× víc kroků u obzoru (strop 224), slabší posun vzorků v dálce, mip šumu podle vzdálenosti a délky kroku (3D mipmapy šumu tvaru a detailu v `cloud_noise.gd`), měkčí okraje vzdálených mraků. Náhled (lavapipe) – zrno výrazně menší; plné odstranění potřebuje dočasné skládání snímků (TAA mraků).
- **Dok „APGE Geodata“ v editoru Godotu (ADR-174):** `addons/apge/apge_geo_dock.gd` – pipeline reálných dat (build_region.py: projekt, typ území, území, jen regiony, ponechat data, vypsat regiony) spouští přímo z editoru a průběžně vypisuje výstup (OS.execute_with_pipe, Python z zs-venv). Editor Godotu (headless) načte plugin s hlavní obrazovkou APGE a dokem bez chyb.
- **Vlastní build hotový (ADR-174):** `APGE_vlastni.exe` (142 MB) + `APGE_vlastni.console.exe` v kořeni projektu – Godot 4.7.2 editor s modulem apge_core, brandingem (název „APGE - Arnie Production Game Engine“, ikona, splash) a výchozím otevřením editoru při spuštění bez argumentů. Sestaveno křížově (mingw-w64, Linux, 50 min), závisí jen na systémových DLL Windows. Na PC zatím nespuštěno (kontrola: `tools/engine_build/3_over_build.bat` → `temp/apge_build_check.txt`). APGE.exe se zatím nenahrazuje.
- **APGEMapPreview (ADR-174):** uzel editoru Godotu `addons/apge/nodes/apge_map_preview.gd` – terén datového projektu (tiles.json + balíky r16) ve 3D pohledu editoru bez spuštění hry: dlaždice v okruhu kolem zvolené, hrubé vzorky (krok 4 m), barvy podle výšky a sklonu, výšky relativně k minimu; „Znovu načíst“ po zpracování dat v doku Geodata. Test: 25 dlaždic Benešova postaveno, editor headless bez chyb.
- **TAA a zrno mraků (ADR-175):** nastavení `video/taa` (výchozí zapnuto, ne v PS1 režimu; FSR 2 má vlastní). S dočasným skládáním (globál `apge_temporal`) se posun vzorků mraků mění po snímcích a TAA ho zprůměruje – zrno u obzoru zmizí; bez TAA zůstává stálý posun (nebliká). Náhled před/po (lavapipe, 40 snímků).
- **Bahno na autech (ADR-176):** `systems/rendering/mud/vehicle_mud.gd` (rozšiřuje mud_soiling: kola na terénu = měkké, na silnici ne; cákance výš podle rychlosti, zasychání, déšť a voda smývají) + `world/shaders/apge_vehicle_mud.gdshader` jako překryv (material_overlay) – materiály aut beze změny; víc na bocích a podběhech, nahoře jen prach; GPU cákance bahna od kol v jízdě blátem. Zapojeno v DrivableCar. Test `apge_vehicle_mud_tests` 4/4 (bláto 0,50 vs. silnice 0,00 při 20 m/s).
- **Špína a stopy v savu:** trail mapa ukládá posledních 600 otisků se stářím (`apge_trail_records`) a po načtení je dokreslí (stárnou dál), hráčova špína (`player_mud`: čára, množství, čerstvost) přes EventBus game_saving / game_loaded. Ověřeno uložením a obnovením záznamů.
- **Cákance při došlapu:** trail mapa při každém kroku za mokra vystřelí pár kapek bahna od boty (běh víc a dál), jeden sdílený GPU emitor (emit_particle); ve sněhu ne. Testy: check 415/0, survival 453, benchmark bez chyb.
- **APGE_vlastni.exe ověřen uživatelem.** Na přání: spuštění bez argumentů otevře rovnou rozcestník projektů APGE (hlavní scéna) a z něj editor projektu APGE se spouštěním scén – ne editor Godotu (patch main.cpp zrušen, build znovu, ~1 min inkrementálně). Editor Godotu s pluginem APGE zůstává přes „Otevřít v Godotu“ v rozcestníku (stejný exe s `--editor`). Okna mají název „APGE“ / „APGE – projekt“ místo „(DEBUG)“. Nová verze `APGE_vlastni_novy.exe` (starý exe byl spuštěný) – přepsat `tools/engine_build/4_aktualizovat.bat`.
- **Engine APGE v editoru Godotu – fáze 1 (ADR-178):** hlavní obrazovka „APGE“ ukazuje projekty (složka projects/ + nedávné z rozcestníku) s tlačítky Editor projektu / Mapa / Interiéry / Skripty / Hrát – spustí hlavní scénu s `--project <cesta> --open <cíl>` (dočasně `editor/run/main_run_args`) a nástroj běží vložený v editoru Godotu (karta Hra roztažená na celou plochu: project metadata game_view embed_on_play, embed_size_mode = roztáhnout). Dál nástroje (rozcestník, skeny, benchmark, RT) a popis uzlů APGE ve 3D pohledu. Editor headless bez chyb a varování.
- **Fáze 2 – mapa ve 3D pohledu Godotu (ADR-178):** APGEMapPreview načte terén s úpravami výšek vrstvy a objekty vrstvy úprav (modely), objekty jsou vybratelné a přesouvají se gizmy Godotu (do .tscn se neukládají – NOTIFICATION_EDITOR_PRE/POST_SAVE). Lišta „Mapa APGE“ ve 3D pohledu: Výběr / Umístit model (vybraný v Souborovém systému, klik na terén) / Zvednout / Snížit / Vyrovnat (štětec, poloměr, síla) / Uložit úpravy – zápis ve formátu enginu (`addons/apge/map/apge_edit_layer_io.gd`: chunks/*.json se zachováním odebrání, terrain/*.bin MEDT). Test: 9 dlaždic, štětec +1,00 m, uložení a znovunačtení (1 objekt, výška +1,00).
- **Rozcestník → engine (ADR-179):** ve vlastním buildu „Otevřít editor“ v rozcestníku spustí engine (editor Godotu s pluginem APGE) nad enginem, předá vybraný projekt (`user://apge_editor_open.json`) a zavře se; editor otevře rovnou obrazovku APGE s tímto projektem (Editor projektu, Mapa, Interiéry, Skripty, Hrát).
- **Úspory:** trail mapa simuluje jen při otisku / posunu kamery, jinak 10× za s; optika kamery kreslí průchod jen se zdrojem v záběru. Opraveno čtení světel mimo strom (kamera, RT).
- Ověřeno: check 406 skriptů 0 chyb, benchmark headless doběhne bez chyb.

## 2026-11-17 – bahno a sníh jako v RDR2 (ADR-164)

- Průzkum patentu Take-Two US 11,534,688 a dalších zdrojů, návrh a implementace: `docs/MUD_SYSTEM.md`.
- **Trail mapa** 40 m / 2048² kolem kamery (`systems/rendering/mud/apge_trail_map.gd`, `apge_trail_sim.gdshader`): otisky postav (skupina `apge_mud_interactor`), koleje kol (VehicleWheel3D), vlastní otisky `mud_stamps()`, tečení podle mokra, zarovnání v dešti, záznamy mimo mapu. Terén z geodat i procedurální: parallax stop, normála, tmavé mokré bahno, val, voda ve stopách (`apge_trail.gdshaderinc`).
- **Bahno na oblečení** (`apge_mud_soil.gdshaderinc`, `mud_soiling.gd`): přibývá chůzí po mokru, běh cáká výš, zasychá, voda a déšť ho smývají; per-instance hodnoty. Hráč a zombie Benešova ho mají.
- `systems/rendering/apge_globals.gd` – mokro/déšť/sníh pro CPU (bez global_shader_parameter_get).
- Ověřeno: check 406 skriptů 0 chyb, scene2d 194/194, weather 265/265, survival 453/453; náhled lavapipe – otisky bot a kolej v mokré trávě, bahno na oblečení (čisté / mokré na botách / zaschlé do pasu).

## 2026-11-17 – RT světlo v interiérech, optika kamery, PBR stínování, slunce podle počasí (ADR-161 až ADR-163)

- **RT interiéry (ADR-161):** RT GI u zásahů mimo obraz počítá světlo lamp (OmniLight3D/SpotLight3D, nejbližších 16, storage buffer, útlum jako Godot, kužel reflektoru, stínový paprsek) a oblohu jen tam, kam z bodu vidí obloha. Odražený paprsek GI měří zakrytí oblohy (alfa GI, časově akumulovaná) a kompozice v uzavřených prostorech odečte ambient oblohy – místnost bez světla je tma (`apge_rt_enclosed_darkness`, WorldEnvironment → APGE RT „Tma v uzavřených prostorech“). Albedo se odhaduje i z téměř černých pixelů (barevnost). Interiéry Benešova (`ps1_surface_indoor*`): s RT bez náhradního denního světla, slunce dovnitř okny se stíny (globální `apge_rt_indoor`). RT shadery ověřeny glslang (RT pipeline v lavapipe nejde) – na RTX 3060 zatím nezkoušeno.
- **DOF:** výchozí VisionConfig zeslaben (0,015 od 150 m, přechod 80 m). Kamera 3D a Hráč mají oddíl „APGE – optika a oči“ (`SceneNodeTypes.APGE_CAMERA_FIELDS`): DOF, adaptace očí (automatická expozice – tma → chvíli slepota, světlo → přepálení), lens flare, oslnění.
- **Optika kamery (ADR-162):** `systems/rendering/camera_fx/apge_camera_fx.gd` + `world/shaders/apge_lens_fx.gdshader` – halo, paprsková hvězda, duchové, prstenec, závoj oslnění od slunce a 4 nejjasnějších lamp, zakrytí z hloubky scény; oslnění naběhne hned a odezní adaptací (~1,5 s).
- **Výkon podle DOF:** RT (dosah, odrazy, sken scény) a APGE GI končí na hranici ostrosti kamery (`apge_camera_fx.sharp_limit`).
- **PBR stínování:** povrchy s PBR texturou přepnou na varianty `ps1_surface*_pbr.gdshader` (Burley difúze + GGX odlesky místo Lambertu bez odlesků).
- **Slunce (ADR-163):** zákal vzduchu roste s vlhkostí, deštěm a mlhou (barva a jas slunce, opar), aureola kolem disku podle zákalu, tenký mrak před sluncem září.
- Ověřeno: check 403 skriptů 0 chyb, scene2d 194/194, weather 265/265, survival 453/453, náhledy lavapipe (lens flare, PBR povrchy, slunce).

## 2026-11-17 – stažené PBR materiály ambientCG (ADR-159)

- Staženo z ambientCG (CC0, 2K JPG, ~150 MB) přes vestavěný prohlížeč (shell ani cloud web ambientCG nemají povolený): střešní tašky RoofingTiles013A a 015A, omítky Plaster003 a PaintedPlaster006, beton Concrete046, kočičí hlavy PavingStones142, dřevěné obložení WoodSiding009. Rozbaleno do `Downloads/Materials/<id>/`, importováno (knihovna má 55 materiálů). `import_pbr.py` zná konvence ambientCG (`_NormalGL`, `_Displacement`) a zapisuje jejich původ (CC0).
- Zapojeno: omítka fasád Plaster003 (2,5 m), panelové domy Concrete046 + spáry z PS1 textury (`pbr_keep_texture`), roubenky WoodSiding009 + trámy z PS1 textury, taškové střechy RoofingTiles015A (2 m; řady tašek podél okapu – UV střech jsou po spádu), římsy, obrubníky, mosty a tunely Concrete046, dlažba terénu (náměstí, dvory) PavingStones142, beton v interiéru Concrete046. Barvu domů a střech dál nesou vrcholy.
- Ověřeno: check 402 skriptů 0 chyb, náhled lavapipe (omítka, sokl, střecha s taškami, kočičí hlavy, podlahy).

## 2026-11-17 – PBR fasády a podlahy interiérů, oprava kontroly skriptů

- **Fasády (ADR-159):** režim „PBR detail“ v `ps1_surface.gdshaderinc` (`pbr_detail_only`): z materiálu se bere jas dělený průměrem (`PbrLibrary.mean_luminance`), normála, drsnost a AO – barvu dál nesou vrcholy (barvy domů ze specifikace). `building.gd → PBR_FACADE`: omítka Asphalt_06 (2 m, normála 0,7), sokl Rock Wall (1,5 m), římsy Asphalt_06, ploché střechy Asphalt_02. Panelové domy, roubenky a taškové střechy zůstávají (vzor spár/trámů/tašek je v PS1 textuře).
- **Interiéry:** `PbrLibrary.apply_interior` – vzory 4 prkna (walnut_wood), 5 parkety (WoodenFloor_03), 8 beton (Asphalt_06) v `FurnitureLibrary.material()`, jas + normála + AO, barva podlahy z vrcholů, opotřebení zůstává.
- **Kůra stromů:** kmeny (`FoliageLibrary._trunk`) dostaly UV2 – válcové souřadnice v dlaždicích (`BARK_TILES` = 10 na výšku stromu), materiál kůry PBR „Bark“ v režimu detailu s `pbr_use_uv2` a `pbr_keep_texture` – struktura a normála z knihovny, barva druhu (smrk, buk, bříza) dál z atlasu. Všech 40 sítí stromů má UV2.
- **`check_scripts`:** ResourceLoader vrací skript i s chybou překladu, test proto dřív hlásil 0 chyb i u rozbitého skriptu. Teď kontroluje `can_instantiate()` (ověřeno: rozbitý building.gd → 14 chyb, čistý stav 0 z 402).
- Ověřeno: scene2d 194/194, interior_tests a road_build_test bez chyb, náhled lavapipe (fasáda v barvě domu, sokl, prkna, parkety, beton, kůra smrku a břízy), tree_lod_tests bez chyb.

## 2026-11-17 – PBR materiály v pipeline APGE (ADR-159), načítání externích změn (ADR-160)

- **Knihovna PBR:** `tools/pbr/import_pbr.py` převede sady textur (48 sad z `Downloads/Materials`) do `assets/textures/pbr/<id>/` – `albedo_h.png` (barva sRGB + výška v A) a `nrm.png` (normála OpenGL v RG, drsnost B, okluze A), 1024 px; konvence normál DirectX/OpenGL se u sad bez `normalOGL` určí korelací se sklonem výšky (ověřeno na sadách s oběma mapami). Manifest `data/definitions/materials/pbr_library.json` (chybějící mapy = neutrální hodnoty, zapsané v `missing`). `.gdignore` – runtime čte mapy přímo.
- **Runtime:** `systems/rendering/pbr/pbr_library.gd` (bez class_name – hra běží i bez editoru; `const Pbr = preload(...)`): pole textur s mipmapami pro terén, textury pro povrchy, `apply_terrain`, `apply_surface`. Nastavení `video/pbr_textures` (výchozí zapnuto, „PBR textury (vysoká kvalita)“).
- **Terén z geodat** (`terrain.gdshader`) a **procedurální terén** (uzel Terén, `noise_terrain.gdshader`): společný `world/shaders/apge_pbr.gdshaderinc` – struktura povrchu (barva, výška, normála, drsnost, AO), výškové prolínání tříd, dvě měřítka proti opakování, skála trojrovinně s normálami, sníh nejdřív v prohlubních, mokro hladí drsnost. Vrstvy: tráva Grass 01, les Ground Leaves, louka Grass Leaves, pole GroundDirt_05, asfalt Asphalt_01, štěrk GroundDirt_01, dlažba StoneFloor_04, skála StoneSurface_01, hlína GroundDirt_03, písek GroundDirt_04, suchá tráva GroundDirt_06, bahno GroundMud_01. Barvy z inspektoru terénu PBR tónují. PS1 cesta beze změny (pbr_textures vypnuto).
- **Silnice:** `ps1_surface.gdshaderinc` umí PBR (normála přes rámec z derivací – sítě nemají tečny, drsnost, AO, metal); `road_streamer.gd` → asfalt Asphalt_01, chodník/nástupiště StoneFloor_04, obrubník/mosty/tunely Asphalt_06, štěrk/kolejové lože GroundDirt_01, polní cesty GroundDirt_03.
- **Externí změny (ADR-160):** `editor/project_editor/project_file_watcher.gd` – po návratu do okna a každých 1,5 s porovná časy změn souborů projektu (scenes, scripts, resources, assets, prefabs, addons, kořen). Editor projektu znovu načte otevřenou scénu (výběr zůstane, krok jde vrátit Ctrl+Z), otevřený .tres, skripty (kurzor zůstane), vyhodí z cache změněné assety a přestaví náhled. Neuložené úpravy v editoru mají přednost – změna z disku se jen ohlásí ve Výstupu.
- Ověřeno: check 401 skriptů 0 chyb, scene2d 194/194, weather 265/265, hlídač 6/6; náhledy lavapipe – procedurální terén (tráva, skála), geodatový terén (pole, asfalt, štěrk, přechody), všechny varianty ps1_surface s PBR.
- **Další krok:** PBR fasády (old_brick_wall, stone_dirt_wall, rock_wall, stonewall_01), interiéry (dřevěné a kamenné podlahy místo procedurálních vzorů), kůra stromů (Bark); komprimované pole textur (BPTC) přes import pro export; atmosféra – doladit vliv PBR na expozici.

## 2026-11-17 – plynulé mraky, nastavení Environment se drží (ADR-158)

- **Mraky:** posun větrem (`cloud_offset`) se nastavuje každý snímek ze spojitého času (dřív 10–20× za s, v GameDaylight po celých sekundách → poskakování o metry). Mapa lokálního počasí má dvě vrstvy (teď a o krok dál), shader mezi nimi plynule prolíná (`weather_map_next`, `weather_map_area_next`, `weather_map_blend`); další mapa se počítá ve WorkerThreadPool (bez záseku). Pokrytí a typ mraků se vyhlazují (0,6 s). Náhodný posun vzorků z pixelu obrazovky (interleaved gradient noise) místo hashe směru paprsku (blikání při pohybu). Poloha pozorovatele pro oblohu každý snímek (dřív po 1 m). `GameClock.unix_seconds()`.
- **Environment:** APGE atmosféra přepisovala vlastnosti Environment (tonemap, glow, mlha, ambient, SSAO, SSIL, SSR) – úpravy se „vracely“. Teď hodnota, kterou autor nastaví jinak než výchozí hodnota Godotu, platí i se zapnutou atmosférou (`MANAGED_ENVIRONMENT`, `_apply_user_environment`).
- Ověřeno: check 400 skriptů 0 chyb, shadery přeloženy (lavapipe), funkční test 7/7 (posun každý snímek, prolínání map, tonemap a glow z Environment).

## 2026-11-17 – interaktivní vlny na hladině (ADR-157, rozpracováno)

- `systems/rendering/underwater/water_ripples.gd` + `world/shaders/water_ripples_sim.gdshader`: vlnová rovnice 256×256 na 64 m kolem kamery (dva SubViewporty HDR, R = výška, G = minulá výška, posun mřížky s kamerou), vzruchy od uzlů ve skupině `apge_water_interactor` (APGEPlayer automaticky) podle rychlosti u hladiny. Globální `apge_ripple_tex` / `apge_ripple_area` (project.godot) čte `water.gdshader` (výška + normála, plynulý okraj oblasti). Vlny přidává efekt pod vodou každé vodní ploše.
- Stav: simulace běží (hodnoty v rozsahu ±0,5), ale brázda za předmětem v náhledu zatím není zřetelná – **doladit** (síla vzruchu, rozlišení, tlumení, viditelnost v normále) a ověřit v pohybu.

## 2026-11-17 – plugin APGE pro skutečný editor Godot, oprava skriptů sestavení (ADR-156)

- `addons/apge/` – EditorPlugin (zapnutý v `project.godot → [editor_plugins]`): uzly **APGETerrain** a **APGEPlayer** (obecný adaptér `apge_typed_node.gd`: pole ze SceneNodeTypes.props, stavba přes SceneBuilder.build_parts), **APGEEnvironment** (potomek WorldEnvironment; v nativním inspektoru všechna pole APGE atmosféry, RT, GI a AMV, náhled v editoru) a **APGELod** (automatické LOD a culling). Test `tests/tools/apge_plugin_tests.tscn` 0 chyb, načtení editoru s pluginem bez chyb.
- `SceneNodeTypes.native_color` přijímá i trojici RGB a Color (barvy atmosféry se dřív převáděly na bílou).
- Sestavení: první běh na PC – Python a SCons nainstalované, **Git a VS Build Tools zrušené v UAC** (kód 2 / 1602). Skripty upraveny: zdroje Godotu jako zip (Git netřeba), kontrola MSVC s jasnou chybou, PowerShell skripty s BOM (čeština).
- Voda Benešova (`WaterLayer`) je ve skupině `apge_water_surface` s `water_height_at` (výška z nejbližšího vrcholu obrysu plochy) a přidá si efekt pod vodou + kaustiky.
- Zdroje Godot 4.7.2 už jsou rozbalené v `engine/godot` (zip stažený přes device VM).
- **Přesný další krok:** uživatel spustí `tools/engine_build/1_nastroje.bat` a potvrdí UAC pro Visual Studio Build Tools; pak `2_sestavit_apge.bat` → `APGE_vlastni.exe`; ověřit `APGE_vlastni.exe -e --path .` (skutečný editor s pluginem APGE).

## 2026-11-17 – start vlastního buildu Godotu (ADR-155)

- Uživatel schválil přechod na vlastní build Godot 4.7.2 (APGE = Godot ze zdrojů + C++ moduly + branding + pluginy) a zásahy do C++.
- `engine/modules/apge_core` – první C++ modul (singleton `APGE`: název, verze, `is_custom_build`), `engine/.gdignore` (zdroje Godotu se neimportují do projektu).
- `tools/engine_build/`: `1_nastroje.bat` (Git, Python, VS 2022 Build Tools, SCons přes winget), `2_sestavit_apge.bat` (klon `4.7.2-stable` do `engine/godot`, ikona, splash, název, `scons platform=windows target=editor production=yes custom_modules=engine/modules`, výstup `APGE_vlastni.exe`).
- **Přesný další krok:** spustit 1 a 2 na PC uživatele, ověřit `APGE_vlastni.exe --path .` a `Engine.has_singleton("APGE")`, pak nahradit APGE.exe (se zálohou), přidat `._sc_`, převést editor mapy a nástroje APGE na pluginy skutečného editoru Godotu.

## 2026-11-17 – APGE LOD a culling, úroveň 1 Nanite (ADR-154)

- Nový typ uzlu **AutoLod** („APGE LOD a culling“, kategorie Optimalizace): automatické úrovně detailu pro všechny modely ve scéně (vlákna, sdílení mezi instancemi), skrytí objektů menších než N px, okluzní geometrie z velkých statických objektů. Nic se nepřidává samo – uzel přidá autor scény.
- Měření (`apge_lod_tests`, lavapipe): 12 293 900 → 25 580 vykreslených primitiv, 2 sítě, 401 instancí, 1 okluder; koule zůstávají kulaté.
- Noc: slunce v noci zhasne (měsíční svit nese ambient) – scene2d 194/194.
- **Přesný další krok:** úroveň 2 v C++ (vlastní build Godotu 4.7.2: shluky ~128 trojúhelníků s DAG zjednodušení, GPU culling po shlucích s Hi-Z, výběr úrovně po shlucích) – uživatel povolil zásahy do C++. Nejdřív zprovoznit sestavení zdrojů Godotu pro Windows a ověřit APGE na vlastní binárce.

## 2026-11-17 – pod vodou: paprsky, hlubiny, hladina zespodu; noční nebe (ADR-153)

- **Pod vodou:** objemové paprsky ze hladiny (měkké pruhy podle vln, 12 vzorků s rovnoměrným posunem), tmavší hlubiny při pohledu dolů a do dálky, hladina zespodu se Snellovým oknem, tlumeným odrazem dna a světlejšími skvrnami vln, plovoucí částice prachu (víc při zákalu). Kaustiky organičtější (dvojité zvlnění sítě).
- **Noční nebe:** procedurální hvězdy (dvě vrstvy, barvy, třpyt), Mléčná dráha, záře kolem Měsíce; texturovaný Měsíc zůstává.
- Ověřeno: check 393 skriptů, náhledy pod vodou (vodorovně, nahoru) a noc.
- **Přesný další krok:** proudy v řekách s obtékáním, interaktivní vlny, voda Benešova ve skupině apge_water_surface; pak Nanite-like LOD a culling.

## 2026-11-17 – tmavší noc, klidnější expozice

- Automatická expozice atmosféry pomalejší a v užším rozsahu (mraky už „nepumpují“ jas, noc se nevytahuje na den). Noc: slabší měsíční obloha, záře nebe, měsíční světlo a ambient.

## 2026-11-17 – optika vody, kaustiky na dně, pod vodou (ADR-152)

- **Voda:** pohlcování světla po kanálech (Beer–Lambert), rozptyl a **zákal**; průhled jako emise (bez dvojího osvětlení). Předvolby `systems/rendering/underwater/water_presets.gd`: Horská bystřina, Tropická tyrkysová, Jezero, Řeka, Rybník, Bažina, Moře. Uzel Terrain: **Druh vody** a **Zákal vody**.
- **Kaustiky na dně:** `water_caustics_effect.gd` (CompositorEffect po neprůhledné geometrii na kameře) – síť světelných žilek na dně a předmětech pod hladinou, promítnutá podle slunce a zeslabená hloubkou; voda je pak láme jako skutečné dno.
- **Pod vodou:** `underwater_fx.gd` + `world/shaders/underwater.gdshader` – zabarvení a dohlednost podle optiky vody, světlo slábne s hloubkou, objemové paprsky ze hladiny, vlnění obrazu, hladina zespodu se Snellovým oknem a odrazem dna (screen-space pochod). Hladina zespodu i ve water.gdshader. Vodní plochy se hlásí skupinou `apge_water_surface` (`water_height_at`).
- Rockstar nemá veřejný patent na vodu (ověřeno vyhledáním); vzhled podle referencí GTA VI a veřejných technik (Gerstner, Beer–Lambert, kaustiky, Snellovo okno).
- Ověřeno: check, `apge_water_preview` nad a pod vodou (tyrkysová, rybník).
- **Přesný další krok:** proudění v řekách s obtékáním břehů a překážek (simulace výškového pole / flow map z kolizí), interaktivní vlny od hráče a lodí, částice prachu pod vodou, kaustiky a pod vodou pro vodu Benešova (WaterLayer → skupina apge_water_surface).

## 2026-11-17 – déšť, voda, vlny, vítr a tráva (ADR-151)

- **Déšť:** `systems/time/rain_fx.gd` + `world/shaders/rain_drop.gdshader` – kapky lámou obraz za sebou (průhledná protažená kapka s odleskem), různé velikosti, kolize přes výškové pole kolem kamery (terén, střechy, hráč) a odstřik korunky kapiček při dopadu.
- **Voda:** Gerstnerovy vlny podle větru (výška i délka), poryvy (zčeřené skvrny putující po jezeře), proud s proměnlivou rychlostí (pomalu u břehu, víry), příboj – hladina u břehu rytmicky stoupne a ustoupí a pěna „dýchá“ s ním, kroužky kapek z deště. Terén ze seedu používá stejnou vodu.
- **Vítr:** APGE atmosféra nastavuje `weather_wind`/`weather_phase` (pole „Vítr (m/s)“, podle počasí 0,6–14 m/s), pokud vítr neřídí GameDaylight.
- **Tráva:** nižší, trsy hustší a řidší místa, náhodná šířka a náklon, vlny větru přecházející přes louku a chvění stébel.
- Ověřeno: check 390 skriptů, náhled vody (`apge_water_preview`), deště (`apge_clouds_preview --only 15`).
- **Přesný další krok:** Nanite-like automatické LOD a culling (viz RENDER_PIPELINE_PLAN.md – návrh a první krok), test všeho v editoru mapy Benešova na RTX 3060.

## 2026-11-17 – bouřkové věže, blesky, noční obloha, cirry (ADR-150)

- **Bouřkové věže:** `tower_amount` / `tower_ratio` – v buňkách mraky rostou až ~10 km s kovadlinou (počasí Kupovitá oblačnost, Před bouřkou, Bouřka, Po dešti; lokálně i z mapy počasí). Pruhy z vrstvení kroků nahrazeny šumem (náhodný posun vzorků).
- **Blesky:** `systems/time/lightning.gd` – rozvětvený kanál s HDR září, 2–3 pulzy, záblesk osvětlí svět (směrové světlo + ambient) podle vzdálenosti a rozsvítí mraky kolem výboje. Počasí Bouřka / Před bouřkou, pole „Četnost blesků“.
- **Noc:** fyzikální obloha osvětlená Měsícem (slabý rozptyl), záře nočního nebe a světelné znečištění u obzoru, hvězdy, měsíční světlo scény; opravena bílá geometrie v noci (opar bral denní světlo).
- **Cirry:** vláknité chomáče z 3D šumu místo plochých pruhů; mraky neutrálně bílé (ambient z oblohy odbarven).
- Ověřeno: check 389 skriptů, weather 265/265, náhledy 12–14.
- **Přesný další krok:** realistické kapky a dopady do kaluží (kolize částic), nový shader vody (proudění řek, vítr, příboj na březích), pak Nanite-like LOD a culling (plán v RENDER_PIPELINE_PLAN.md).

## 2026-11-17 – mraky před geometrií, letecká perspektiva, kaluže, lokální počasí (ADR-149)

- **Nad mraky:** `systems/time/cloud_overlay.gd` + `world/shaders/cloud_overlay.gdshader` – celoobrazovkový průchod pochoduje stejnými mraky (`cloud_march.gdshaderinc`, sdílené s oblohou) od kamery k hloubce scény. Mraky zakryjí terén pod sebou; přidává ho GameDaylight (svět Benešova, editor mapy) i APGE atmosféra.
- **Fyzikální letecká perspektiva** ve stejném průchodu (`pa_aerial`): vzdálené povrchy splývají s oblohou, proti slunci jasný opar. Inspektor: **Hloubka oparu** (výchozí 4). Vzdálenostní mlha Godotu se při fyzikální obloze vypne.
- **Kaluže:** tři oktávy prohlubní, mokrý lem, tmavé zrcadlo vody s rovnou hladinou a kroužky dopadů kapek (nová globální `rain_intensity` v `project.godot`). Řídí ji APGE atmosféra i herní počasí Benešova.
- **Mraky:** proměnlivá výška základny (`base_variation`), počasí **Jasno** opravdu bez mraků.
- **Lokální počasí:** `WeatherModel.sample_local` (fronty unášené větrem + buňky přeháněk) → `systems/time/weather_map.gd` (mapa 48 km kolem kamery) → oblačnost a bouřkové mraky podle místa, déšť a mokro podle polohy kamery (při **Dynamickém počasí**).
- Ověřeno: check 388 skriptů, weather 265/265, náhledy nad mraky, západ proti slunci, poledne.
- **Přesný další krok:** doladit vzhled atmosféry podle referencí (sytost země při západu, velikost záře slunce, opar ve městě), god rays z propustnosti mraků, otestovat v editoru mapy Benešova na RTX 3060.

## 2026-11-17 – fyzikální atmosféra Země a slunce (ADR-148)

- WorldEnvironment → APGE atmosféra → **Fyzikální atmosféra Země** (výchozí zapnuto): obloha z Rayleighova a Mieova rozptylu a ozonu (`world/shaders/physical_atmosphere.gdshaderinc`), sluneční disk s ztmavením okraje a útlumem atmosféry. **Zákal vzduchu** mění barvu slunce a oparu (čisto → smog / letní večer).
- Stejný model na CPU (`systems/time/physical_atmosphere.gd`) nastavuje barvu a sílu slunce, barvy mraků, oparu a mlhy; ambient a odrazy z radiance oblohy, AgX, záře a automatická expozice (siluety proti slunci).
- Plán vlastní render pipeline: `docs/RENDER_PIPELINE_PLAN.md`.
- Ověřeno: check 386 skriptů, weather 265/265, náhledy `apge_clouds_preview --only 10/11` (západ se smogem, poledne).
- **Přesný další krok:** mraky v compute průchodu s hloubkou a mapa propustnosti mraků → god rays (plán, úroveň 1). Doladit sytost oparu při západu.

## 2026-11-17 – RT GI a odrazy, nové mraky z 3D šumu, denní doba × počasí, déšť, stíny (ADR-146, ADR-147)

- **APGE RT:** jeden odražený paprsek GI (barevný přenos světla z osvětleného obrazu), RT odrazy lesklých povrchů do `far_m` (dál SSR prostředí), SSAO jako jemný detail k RT AO. Opraveno vzorkování AO: oba rozměry náhodné i pro 1 paprsek (dříve mřížkový vzor). Ověřeno na RTX 3060 (Vulkan) – `tests/tools/apge_lighting_lab` (policejní světla, mokrá silnice, lak, chrom), `tools/run_lighting_lab.bat`.
- **Mraky:** 3D šum Perlin-Worley 128³ + Worley 32³ (`tools/clouds/gen_cloud_noise.py` → `data/definitions/clouds/*.bin`, načítá `systems/time/cloud_noise.gd`). Hustota podle Nubis (tvar, výšková obálka, pokrytí, eroze okrajů), osvětlení s vícenásobným rozptylem, powder efektem, tmavými spodky a energeticky správnou integrací.
- **Denní doba × počasí:** v inspektoru dvě nezávislé volby (`apge_atmosphere_time_of_day`, `apge_atmosphere_weather_preset`) nad původní předvolbou. Počasí: Jasno, Polojasno, Kupovitá oblačnost, Zataženo, Mlha, Mlžné banky, Mrholení, Déšť, Bouřka, Po dešti, Před bouřkou.
- **Mlžné banky:** FogVolume kolem kamery s fog shaderem z 3D šumu (`world/shaders/fog_banks.gdshader`) – správně mezi budovami. **Déšť:** GPU částice kolem kamery, mokrost `ground_wetness` (kaluže PS1 materiálů), SSR zapnuté.
- **Stíny:** `Settings` přepisoval každé DirectionalLight3D na 80 m (herní nastavení Benešova) – teď jen v projektu Benešov Z. Slunce atmosféry má 4 kaskády do 600 m.
- Ověřeno: check 385 skriptů bez chyb, `apge_clouds_preview` (9 záběrů, s/bez 3D šumu), lab na RTX 3060.
- **Přesný další krok:** mraky v compute průchodu s hloubkou (let nad mraky, mraky před horami), god rays z mapy propustnosti mraků do volumetrické mlhy, realističtější kapky a dopady do kaluží, PBR terén; atmosféra ve světě Benešova (GameDaylight vs. WorldEnvironment). Návrh vlastní render pipeline: `docs/RENDER_PIPELINE_PLAN.md` (připravit).

## 2026-11-17 – Make Local u instancí a časová akumulace RT (ADR-145)

- Strom scény: u uzlu Instance kontextové menu **↗ Otevřít v editoru** a **⇲ Udělat lokálním (Make Local)**. Instance se nahradí kopií kořene vložené scény. Zachová jméno, transformaci, viditelnost, skript, exporty, skupiny, signály a vlastní děti. Vnořené instance zůstanou instancemi, krok jde vrátit (undo).
- APGE RT: nový compute průchod **časové akumulace**. Dvě střídané RGBA16F historie, reprojekce přes hloubku a minulou matici kamery. Historie se odmítne při nesouhlasu vzdálenosti, ořízne na okolí aktuálních vzorků a rotace vzorků se mění po snímcích. Prostorový filtr se s nasbíranou historií zeslabí. Inspektor: **Časová akumulace** a **Snímků historie** (12).
- Ověřeno: scene2d 193/193 (+4 Make Local), check 384 skriptů bez chyb. `apge_rt_preview` na Vulkanu (lavapipe) bez chyb: 1 paprsek bez filtru je zrnitý, s historií hladký, při posunu kamery bez duchů (`rt_raw/rt_temporal/rt_temporal_moving.png`).
- **Přesný další krok:** na RTX 3060 v editoru mapy změřit GPU čas RT + historie + filtru a zkontrolovat duchy u pohyblivých objektů (historie nemá vektory pohybu objektů, jen kamery). Pak editovatelné děti instance (`overrides`) podle `HANDOFF.md` §9 bod 4.

## 2026-11-17 – nativní projekty Godotu a import složek

- Hub otevře soubor `project.godot` nebo kořenovou složku v nativním editoru Godotu. Původní kořen a jeho importéry zůstávají zdrojem pravdy.
- Editor APGE má příkazy Importovat soubory a Importovat složku. Tažení i dialog používají společné kopírování se zachováním podsložek, postranních souborů a bezpečným přejmenováním při kolizi.
- Ověřeno: scene2d 189/189 včetně struktury složky, `.import` a `.uid`. Binárka APGE.exe otevřela samostatný dočasný nativní projekt příkazem `--import` a Godot vytvořil cache a `.import` pro SVG.
- **Přesný další krok:** ověřit nativní projekt se scénou, glTF, zvukem a EditorImportPlugin. Potom navrhnout režim nativních projektů APGE nad stejným `project.godot` a `res://`, včetně využití nativního doku Import.

## 2026-11-17 – odšumění RT, tráva a stíny oblačnosti

- APGE RT zapisuje AO a stíny do samostatné textury. Prostorový filtr zohledňuje normály a hloubku a dá se ladit v inspektoru. Trávové karty jsou vynechány z RT geometrie, protože výřez atlasu paprskový průchod nepoužívá.
- APGE atmosféra umožňuje ztmavení geometrie stínem mraků. Čtyři nové předvolby odpovídají referencím noční ulice, slunné ulice, autosalonu a pobřeží. Základní PBR materiály jsou v `data/definitions/materials/`.
- Ověřeno: kombinovaný náhled Vulkan Forward+ s 2× MSAA, zachycený rozdíl při zapnutí RT i stínů mraků a kontrola vynechání trávy z RT.
- **Přesný další krok:** ověřit kombinaci stínů a trávy za pohybu v editoru mapy a změřit GPU cenu filtru. Podrobnosti a další neuzavřené úkoly jsou v [předání pro Claudea](HANDOFF_CLAUDE.md).

## 2026-11-17 – osvětlení podle rešerše RDR2 a GTA VI

- APGE RT vzorkuje AO stratifikovanými paprsky se stabilní rotací v souřadnicích světa. Blízký kontaktní stín bere úhlovou velikost světla a má 1–4 paprsky. V dálce používá jeden.
- APGE atmosféra má volitelné světlo oblohy, SSAO, SSIL, zesílení paprsků nízkého slunce v nativní volumetrické mlze a samostatný rozptyl v dálkovém oparu.
- Ověřeno: společný Vulkan Forward+ náhled s 2× MSAA, nízkým sluncem, mlhou, SSIL a RT. Podklady a hranice implementace jsou v `RAGE_RESEARCH.md`.
- **Přesný další krok:** zachytit RT viditelnost do samostatného bufferu a porovnat hloubkově a normálově řízené odšumění při pohybu kamery. Pak napojit mapu sluneční propustnosti mraků na osvětlení a mlhu.

## 2026-11-17 – RT, světlo a dynamické počasí v APGE atmosféře

- RT požaduje rozlišenou barvu a hloubku při MSAA. Vadné vstupy přeskočí a kontaktní stín čeká na viditelné směrové světlo s nenulovou energií.
- WorldEnvironment → APGE atmosféra nabízí průměr slunce, jeho příspěvek ve volumetrické mlze, směrovost rozptylu a optickou hustotu mraků. Hustota se počítá při průchodu paprsku kamerou i ke slunci.
- Dynamické počasí používá deterministické fronty WeatherModel a rychlost času z inspektoru. Mění pokrytí a pohyb mraků, intenzitu slunce a obě hustoty mlhy. Samostatný modul zatím nevykresluje částice srážek.
- Ověřeno na RTX 3060 a Vulkanu: RT s 2× MSAA změnil pixely u geometrie bez chyb, scene2d 187/187. Weather prošlo 265/265.
- **Přesný další krok:** ve skutečné mapě porovnat osvětlení a GPU čas za denního světla a při přechodu fronty. Navázat mapou sluneční propustnosti podle návrhu mraků pro prostorově proměnlivé stíny na terénu.

## 2026-11-17 – kamera při spuštění a první krok nových mraků

- 3D projekt bez aktivní kamery dostane při spuštění náhradní pohled na startovní bod nad terénem. Kamera hráče a vlastní aktivní kamera mají přednost. RT sleduje ID instancí a přeskočí objekty uvolněné při streamování.
- Ověřeno: world_player 12/12. Samostatný běh uložené scény bez kamery s GI, AMV, RT a dynamickou atmosférou skončil ve Vulkanu s kódem 0 a bez chyb v logu.
- [Rozbor a návrh objemových mraků](CLOUD_RENDERING_DESIGN.md) vychází z originálních slidů RDR2, veřejných patentů, Nubis a obrazových referencí GTA. První průchozí krok má výškově proměnnou spodní vrstvu, kupovitý, vrstevnatý a bouřkový profil a samostatné vysoké mraky. Ladění je v APGE atmosféře.
- Mraky se integrují v polovičním rozlišení. Počet vzorků závisí na délce paprsku a přímý stín se na vzdálených bodech plynule aproximuje. Ověřeno: scene2d 185/185, weather 265/265 a GPU náhledy tří profilů. Na RTX 3060 při 65% pokrytí spodní vrstvy činil průměr celého syntetického náhledu 2,19 ms GPU.
- **Přesný další krok:** zavést společnou prostorovou mapu počasí pro základnu, vrchol, pokrytí a typ podle § Data počasí a typů. Ověřit plynulost přes hranici regionu a porovnat GPU čas stávajícího vnořeného pochodu se samostatnou mapou sluneční propustnosti.

## 2026-11-17 – měření cyklu v Benešově

- `perf_probe --atmosphere-cycle --route-to 650,0 --wait 12` zapíná stejnou komponentu jako WorldEnvironment, s předvolbou Mlhavé ráno od 5:30. Na RTX 3060 (Vulkan Forward+) průjezd přešel dva chunky. Z 2 259 snímků byl medián GPU 1,80 ms a p95 GPU 3,39 ms. p95 času celého snímku byl 13,79 ms, p99 28,28 ms, maximum 13,08 s.
- `--cycle-stills --out soubor.png` ukládá 5:30, 12:00 a 18:00 ze stejné kamery v samostatném běhu. Průjezd neposílá obraz zpět z GPU.
- **Přesný další krok:** rozdělit nejdelší zásek na aktivaci atmosféry, první vykreslení a práci streamerů. Změřit stejnou trasu bez zapnutého modulu a prověřit čekání při ukončení sondy.

## 2026-11-17 – dynamický den a noc

- WorldEnvironment → **APGE atmosféra → Dynamický den a noc**. Počáteční hodina a rychlost v herních hodinách za skutečnou minutu fungují v náhledu i ve hře. Nula ponechá počáteční hodinu.
- Cyklus mění směr a sílu slunce, oblohu, hvězdy, zbarvení mraků, nepřímé světlo a mlhu. Používá dráhu slunce při rovnodennosti na šířce Benešova.
- Ověřeno: scene2d 185/185 včetně přechodu přes půlnoc a obnovy denního světla.
- **Přesný další krok:** v reálné mapě spustit zrychlený cyklus od 5:30 a porovnat východ, poledne a soumrak s předvolbou Mlhavé ráno. Změřit GPU čas při souběžném streamování.

## 2026-11-17 – předvolby a modul atmosféry (ADR-143)

- WorldEnvironment → **APGE atmosféra** přidává objemovou oblohu, dálkovou a volumetrickou mlhu a volitelné slunce v náhledu i ve hře. Předvolby: Jasný den, Zlatá hodina, Mlhavé ráno, Před bouřkou, Noc.
- Vlastní hodnoty přepisují zvolenou předvolbu po jednotlivých parametrech. Nativní postprocessing se přebírá z přiřazeného Environment i při jeho úpravě v inspektoru.
- Ověřeno: project 34/34, scene2d 183/183 včetně návratu k původnímu Environment, weather 265/265.
- **Přesný další krok:** otevřít mapový editor s uzlem Svět a porovnat předvolby Jasný den, Mlhavé ráno a Před bouřkou ve stejné poloze kamery. Změřit dobu snímku při streamování a posoudit doladění barev a hustoty mlhy.

## 2026-11-17 – živé prostředí a atmosféra

- APGE inspektor sdílí Environment, Sky a vestavěné materiály oblohy s náhledem scény a mapy. Změna hodnoty se projeví před uložením. Přestavba náhledu odpojí předchozí prostředí dřív, než připojí nové.
- Atmosféra GameDaylight používá barvu slunce pro nasvícení objemových mraků a nastavitelný vliv dálkové i objemové mlhy na oblohu.
- HANDOFF §9 bod 3: nabídka Pohled obsahuje drátěný model.
- Ve výšce mraků a nad nimi shader vzorkuje jen úsek paprsku, který prochází oblačností.
- Ověřeno: project 34/34, scene2d 179/179 včetně živé změny pozadí bez zápisu na disk. `sky_preview -- 12 0.65 2026-11-17 --up --benchmark` naměřil na RTX 3060 (Vulkan Forward+) průměr za 60 snímků 0,247 ms bez mraků a 0,257 ms s oblačností 65 %. Jde o GPU čas celého viewportu v syntetickém náhledu.
- **Přesný další krok:** ověřit změnu prostředí v mapovém editoru v otevřeném projektu a přes `perf_probe --weather` porovnat GPU čas v reálné scéně při jasné obloze a volumetrické mlze. Pro přesné grafické menu doplnit snímky samotného rozhraní RAGE.

## 2026-11-17 – APGE RT: hardwarový ray tracing nablízko (ADR-142)

- WorldEnvironment → oddíl **APGE RT** (okruh, plná kvalita do, dosah, AO paprsky/poloměr/síla, kontaktní stíny).
- `systems/rendering/apge_rt/`: CompositorEffect (RenderingDevice ray tracing Godotu 4.7: BLAS na mesh, TLAS každý
  snímek, raygen/miss/closest hit), scéna z `RenderingServer.instances_cull_aabb` kolem kamery.
- Ověřeno: Vulkan (lavapipe) – AO pod předměty a kontaktní stíny, bez úniků RID; Compatibility se jen ohlásí.
- Známé: zrnitý výsledek (bez odšumění); Windows projekt běží na D3D12 → RT vyžaduje přepnout ovladač na Vulkan.
- **Přesný další krok:** viz `docs/HANDOFF_CHATGPT.md` §4 (přepnutí na Vulkan s potvrzením uživatele, odšumění RT).

## 2026-11-17 – čistý svět enginu a jednoduchý hráč (ADR-141)

- `world/world_runtime.tscn` + `.gd`: uzel Svět (hra i editor mapy) = jen streamování mapy. Žádné prostředí, slunce,
  PS1 filtr, HUD ani hráč – vše přidává autor do scény (jako v Godotu). Streaming sleduje hráče (skupina
  `apge_player`), jinak aktivní kameru; hráče položeného pod terén postaví na povrch.
- Nový uzel **Hráč (jednoduchý)** (`entities/apge_player/`): kapsle, kamera, chůze/sprint/skok/myš, nastavení
  pohybu, kamery a těla v inspektoru.
- Editor scény i editor mapy mají jen náhledové prostředí a slunce (Preview Environment / Sun), které se vypnou,
  když má scéna vlastní WorldEnvironment / DirectionalLight3D. PS1 filtr v editoru mapy jen u Benešova Z.
- Benešov Z (hlavní menu, survival) dál používá původní `tests/scenes/benesov_preview.tscn` / `survival_preview.tscn`.
- Ověřeno (cloud): world_player 10/10, map_editor 68/68, scene2d 176/176, načtení 379 skriptů.
- **Přesný další krok:** ray tracing nablízko – vrstva hardwarového RT přes RenderingDevice (Vulkan).

## 2026-11-17 – APGE AMV: Ambient Mask Volumes (ADR-140)

- WorldEnvironment → oddíl APGE GI má **Ambient Mask Volumes** (síla, vzdálená vrstva). Funguje i bez bounce map.
- Podle US12263404B2: objem „ambient cube“ (zakrytí oblohy v 6 směrech) promítnutý na terén, ve vrstvách podle
  vzdálenosti – blízká 128² buněk po 2 m (výšky překážek z paprsků shora, 250/500/1000 paprsků za snímek podle
  kvality, takže zahrnuje budovy) a vzdálená 128² po 8 m (1 km, jen terén). Ambient cube spočte GPU do atlasu,
  materiály PS1 ho čtou jako AO; vzorek je o buňku před povrchem. Vrstva se přepočítá po posunu kamery o 15 %
  plochy a stará platí, dokud není nová hotová.
- Ověřeno v Godotu 4.7.2 (Forward+ Vulkan i Compatibility): ulička mezi budovami ztmavne, u paty stěn kontaktní stín,
  volné stěny beze změny; načtení 377 skriptů, scene2d 175/175, test APGE GI beze změny.
- Známé: detailní objemy u míst zájmu a objemy interiérů z patentu zatím nejsou; AO dostávají jen materiály PS1.
- **Přesný další krok:** ray tracing nablízko (Vulkan, RenderingDevice) jako třetí vrstva osvětlení, nebo detailní
  objemy AMV u budov.

## 2026-11-17 – ikony editoru jako v Godotu, terén viditelný v editoru scény (ADR-139)

- `editor/ui/editor_icons.gd`: tlačítka zadaná znakem (⧉ ⎘ ▲ ▼ ✕ ⟳ ↶ ↷ ↺ ✎ ＋ − ↗ ⌂ 📁 … 🎲) dostanou SVG ikonu ve stylu
  Godotu 4 (mazání červeně). Napojeno ve společných `_button` (ScriptWorkspace, ProjectEditor, hub, Interiérové studio).
- Uzel Terén má volbu **Ukotvit k počátku** (výchozí): v počátku je terén v nejnižší výšce, takže je hned vidět u mřížky
  (dřív ležel nad kamerou editoru). Kamera editoru scény dohlédne 6 km.
- Ověřeno: načtení 376 skriptů, noise_terrain 23/23, snímek editoru projektu s ikonami a terénem.
- **Přesný další krok:** ikony záložek obrazovek a doků, Ambient Mask Volumes (APGE GI).

## 2026-11-17 – editor mapy v rozhraní enginu, spouštění projektů bez survivalu (ADR-138)

- Vložený editor mapy (uzel Svět ve scéně) nemá vlastní menu ani panely: menu Mapa / Úpravy / Zobrazení / Svět /
  Nápověda mapy jsou v hlavní liště, „Nástroj mapy“, „Objekt mapy“ a „Historie mapy“ v pravém doku, „Modely“
  vedle Souborů. Ve 3D zůstává lišta nástrojů (zalamuje se) a stavový řádek. Doky se skryjí mimo editor mapy.
- Původní hlavní menu a survival se spouštějí jen pro Benešov Z (`GameProject.is_legacy_survival`: id benesov_z
  nebo manifest `"game": "survival"`). Ostatní projekty (i Terénová šablona a geodata) běží přes hlavní scénu
  (`project_play`). Uzel Svět ve hře postaví `world/world_runtime.tscn` (terén, budovy, silnice, voda, vegetace,
  hráč, F3/F4) bez survival systémů. Nové projekty ze šablon dostanou `svet.sscn` jako hlavní scénu.
- Místa Benešov/Děčín/Verneřice v menu Svět jen u Benešova Z.
- Ověřeno v Godotu 4.7.2 (cloud): načtení 375 skriptů, map_editor 68/68, scene2d 175/175; běh projektu ze šablony
  načetl 32 chunků bez SurvivalRuntime; snímek editoru projektu s vloženou mapou.
- **Přesný další krok:** grafické úpravy editoru podle Godotu – ikony SVG v liště stromu scény a doků místo znaků.

## 2026-11-17 – APGE GI: odražené světlo podle patentu Take-Two (ADR-137)

- WorldEnvironment má oddíl **APGE GI – odražené světlo** (zapnout, kvalita low/medium/high, síla, plocha mapy,
  plná kvalita do, dosah, rozmazání). Zapnutí vytvoří dítě `_ApgeGI` (`systems/rendering/apge_gi/`).
- Postup podle US12263404B2: HDR kamera shora vykreslí odražené sluneční světlo (bounce map), box blur, materiál
  PS1 ohne normálu k zemi, spočte průsečík s rovinou země a vzorkuje mapu; plochy otočené vzhůru se vynechají.
  Vzorky podle vzdálenosti od kamery: do „plná kvalita“ 2/4/8 podle kvality, do poloviny dosahu nejvýš 4, dál 1,
  za dosahem efekt plynule mizí. Mapa sleduje kameru po texelech a obnovuje se 5/10/20× za sekundu.
- Ověřeno v Godotu 4.7.2 (cloud): Compatibility i Forward+ (Vulkan lavapipe) – šedé zdi na oranžové zemi dostanou
  teplý odraz, vnitřní roh je tmavší; načtení 375 skriptů, scene2d 175/175, noise_terrain 22/22. Okno
  „Přegenerovat terén ze seedu“ má pevnou šířku a tlačítka jsou vidět.
- Známé: světlo dostávají jen materiály PS1 (`ps1_surface*`, ne interiéry); výška země je z terénu (bez střech).
- **Přesný další krok:** Ambient Mask Volumes (zapečená zakrytost oblohy ve vrstvách podle vzdálenosti, druhá část
  patentu), potom vrstva hardwarového ray tracingu nablízko (Vulkan, `RenderingDevice`).

## 2026-11-17 – terén ze seedu, plynulý štětec terénu, vzhled editoru mapy (ADR-135, ADR-136)

- Uzel scény **Terén (procedurální)** (`world/terrain/procedural/`): seed, šum Perlin/Simplex/Value/Cellular,
  fraktál fbm/ridged/pingpong, velikost útvarů, převýšení, ostrost, zkroucení, terasy, velikost světa (0 = nekonečný),
  ostrov, voda, barvy povrchu. Streamuje ho `ChunkManager` přes `NoiseTerrainProvider` (LOD, kolize, vlákna).
- Šablona **Terénová šablona** zakládá svět ze seedu (formulář `editor/ui/terrain_seed_form.gd` s předvolbami);
  editor mapy → Svět → **Přegenerovat terén ze seedu…** přepíše výšky projektu (`ProjectTemplates.regenerate_terrain`).
- Štětec terénu mění výšky načtených dlaždic přímo v paměti a síť staví ve vlákně (`ChunkManager.rebuild_mesh_live`);
  kolize se staví až po tahu, jedna za snímek. Měření `tests/tools/terrain_brush_perf.tscn` (headless, CPU):
  nejdelší snímek během tahu 174 ms → 24 ms.
- Editor mapy používá téma Godotu (`MapEditorTheme.build_godot`), ikony nástrojů `editor/ui/map_tool_icons.gd`
  (SVG v kódu) a hlavičku nástroje s ikonou, klávesou a ovládáním.
- Oprava: nové `class_name` nejsou v cache tříd spuštěného APGE bez reimportu → nové skripty se navzájem načítají
  přes `preload` (jinak se nezkompiloval `SceneBuilder` a strom scény zůstal prázdný).
- Ověřeno v Godotu 4.7.2 (cloud): noise_terrain 22/22, map_editor 68/68, načtení 374 skriptů, otevření scény se
  starou cache tříd, snímky terénu a editoru mapy.
- **Přesný další krok:** uživatel ověří štětec terénu na Windows; pak APGE GI (bounce map + AMV podle US12263404B2)
  jako volba osvětlení prostředí a vrstva hardwarového RT nablízko (Vulkan).

## 2026-11-17 – ikona APGE ve Windows a dokumentace jen k enginu (ADR-133, ADR-134)

- `apge_icon.ico` má 16–256 px, projekt nastavuje `windows_native_icon` a export sám upravuje prostředky
  (`application/modify_resources`). Přímá úprava `.exe` skriptem `tools/apge_branding/brand_exe.py` soubor poškodila
  („This app can't run on your PC“) – oba `.exe` jsou vrácené z `temp/apge_exe_backup/`, skript se nesmí používat.
  Uživatel ikonu exe zatím neřeší.
- Dokumentace obsahuje jen engine: smazány dokumenty původní hry (SURVIVAL_*, MASTER_PROMPT, ASSETY_PRO_CLAUDE,
  audity postav, zadání BUILDINGS/STREETS_PROMPT), z PROGRESS/CHANGELOG/DECISIONS vypuštěny herní záznamy,
  přepsány AGENTS.md, ENGINE.md, HANDOFF.md, ARCHITECTURE.md a HOW_TO_RUN.md. Výchozí složka projektů exportu je
  `Dokumenty/APGE Projects` (stará složka se dál použije, pokud existuje).
- Rešerše osvětlení RAGE v `docs/RAGE_RESEARCH.md` (patent Take-Two US12263404B2: bounce map a AMV).
- Známé: kód původní hry (`systems/`, `entities/zombie`, `ui/survival`, uzel ZombieSpawner, funkce `spawn_zombie`)
  v repozitáři zůstává, generovaná `ENGINE_REFERENCE.md` ho proto dál popisuje. Neověřeno spuštěním na Windows.
- **Přesný další krok:** uživatel ověří ikonu a název na panelu; pak rozhodnout o podobě „APGE GI“ / ray tracingu
  ve WorldEnvironment (návrh v RAGE_RESEARCH.md) a o odstranění herního kódu z enginu.

## 2026-11-17 – nativní zdroje a cesty uzlů

- Podpora `NodePath` a nativních odkazů na zdroje, otevření a uložení `.tres/.res` a vytvoření nativního `.tres` z vyhledávání tříd Godotu.
- Nativní inspektor umí celočíselné vektory, 4D vektory, obdélníky a vybraná typovaná pole. Respektuje rozsahy a jednotky z metadat a nabízí reset na výchozí hodnotu.
- Existující vložené podzdroje lze upravit a uložit spolu s rodičem.
- Nativní pole zdroje umí vytvořit a přiřadit kompatibilní typ. Při změně souboru mimo editor se dá pracovní kopie uložit pod novým názvem.
- Dok Skupiny zobrazuje i globální skupiny s popisy z manifestu projektu.
- Ověřeno: projekt 34/34, scény 174/174, signály 21/21 a načtení 374 skriptů. Grafický běh ověřil skupinu a otevření vytvořeného zdroje.
- **Přesný další krok:** mapování `res://` pro externí nativní závislosti a test `.tres` s externí texturou. Předání implementace je v HANDOFF.

## 2026-11-17 – výčty a příznaky v inspektoru

- Nativní celočíselné vlastnosti s metadaty enum nebo flags se zobrazují jako pojmenované volby. Ukládají se původní hodnoty a bitové masky Godotu.
- Ověřeno: 152 kontrol scén a 373 skriptů bez chyb načtení.
- **Přesný další krok:** výběr nativních Resource a editor referencí NodePath.

## 2026-11-17 – rozložení inspektoru a ikona plochy

- Inspektor uzlů a resources má hlavičku objektu, filtr vlastností a sbalitelné oddíly. Nativní vlastnosti jsou seskupené podle deklarující třídy a skupin Godotu, vlastní typy APGE zachovávají své definice.
- **Přesný další krok:** doplnit editory složených nativních hodnot a Resource a jemnější rozdělení položek podle metadat editoru Godotu.

## 2026-11-17 – otevírání nativních projektů v Godotu

- Tlačítko Otevřít v Godotu ve správci projektů spustí originální editor nad vybraným `project.godot`. Vývojové APGE použije vlastní Godot s editorem, přenositelný APGE si vyžádá cestu k editoru.
- Dialog Přidat uzel řadí nativní třídy podle dědičnosti, zachovává vlastní kategorie APGE a pamatuje si oblíbené a naposledy použité typy.
- **Přesný další krok:** prověřit oba směry integrace vybraných scén mezi nativním editorem a APGE; import .tscn se závislostmi do .sscn zatím chybí.

## 2026-11-17 – nativní uzly, import a skupiny

- Otevření 2D scény zobrazí její panel i z dočasné obrazovky a zaměří ji po rozložení pohledu. Přetažení z Průzkumníka kopíruje soubory do projektu bez přepisování stejně pojmenovaných souborů.
- Katalog vedle typů APGE ukazuje instanciovatelné třídy Node z Godotu s originálními ikonami nebo ikonou předka. Inspektor nativních uzlů podporuje jednoduché vlastnosti. Doky Signály a Skupiny jsou vedle Inspektoru a skupiny scény lze zaškrtávat.
- Editor GDScriptu nabízí globální funkce Godotu a členy známých tříd za tečkou (třída, self nebo příjemce s explicitním typem).
- Ověřeno: 149 kontrol scén včetně nativního signálu `ready`, 22 kontrol GDScriptu, 21 kontrol signálů a 31 kontrol projektů. Grafický běh zobrazil nativní 2D uzel, tři pravé doky a dvě importované kopie se samostatnými názvy.
- **Přesný další krok:** import závislostí a otevírání .tscn, nativní Resource a složené vlastnosti v inspektoru a diagnostika cest `res://` pro externí GDScript projekty.

## 2026-11-17 – měřítko po osách ve 2D a 3D

- R nabízí úchyty X/Y ve 2D a X/Y/Z ve 3D vedle středového úchytu jednotného měřítka. Při skupinovém tažení se rozestupy mění podél světové osy a každý uzel mění příslušnou složku svého lokálního měřítka.
- **Přesný další krok:** přepínač lokálních os a úchyty velikosti UI.

## 2026-11-17 – pohledy a skupinové gizmo

- 2D a 3D: Shift přidává do výběru, Ctrl přepíná a tažení z prázdného místa vybírá obdélníkem. Výběr je společný se stromem a inspektorem.
- W posouvá po osách, E otáčí a R mění jednotné měřítko kolem společného středu. Celé gesto je jedna položka historie. Vybraný potomek následuje vybraného rodiče.
- 3D: menu Pohled, kolmé pohledy Num 1/3/7 (Alt pro protější stranu), přepínání projekce Num 5, zaměření celého výběru přes F.
- Menu Pohled umožňuje vypnout mřížku a gizmo. Dialog přichytávání nastavuje kroky posunu, rotace a měřítka.
- Ověřeno v Godotu 4.7.2: 141 kontrol scén včetně gest gizma v obou pohledech, synchronizace výběru a kolmého pohledu.
- **Přesný další krok:** měřítko po jednotlivých osách a přepínač lokálních os, potom nástroj úchytů velikosti UI.

## 2026-11-17 – společné transformace v inspektoru

- Výběr několika uzlů stejného prostoru ve stromu zpřístupní společnou polohu, natočení a měřítko. Pole s rozdílnými hodnotami zobrazí „Různé“. Úprava mění pouze zadanou osu a má jeden krok Zpět/Znovu.
- **Přesný další krok:** hromadný výběr ve 2D/3D pohledu a společný gizmo posunu.

## 2026-11-17 – práce se soubory a stromem scény

- Soubory: otevření dvojklikem, kontextové menu pro nové složky, oblíbené a správce souborů. Přetažení scény do stromu vloží instanci. Přetažení do složky nebo příkaz v menu přesune soubor a opraví instance, hlavní scénu a autoloady.
- Scéna: vícenásobný výběr pro duplikování, mazání, přesun a schránku. Přesun zachová pořadí a opraví cesty signálů a exportů Node v dokumentu. Zavření poslední záložky vyčistí strom i pohled.
- Ověřeno v Godotu 4.7.2: projekty 31/31, scény 2D a strom 119/119.
- **Přesný další krok:** společné transformace v inspektoru pro výběr ze stromu. Při přesunech datových souborů doplnit odkazy z mapy a dalších typů souborů.

## 2026-11-17 – spuštění jako v Godotu

- F5 spouští projekt v samostatném procesu. F6 spouští otevřenou scénu a F8 zastaví běh z editoru. Start aplikace používá vlastní logo APGE.
- Ověřeno na Windows: F6 z editoru spustilo otevřenou testovací scénu v samostatném grafickém procesu. Testovací manifest ukazoval na jinou hlavní scénu.
- **Přesný další krok:** vícenásobný výběr ve stromu scény a společná úprava transformací v inspektoru podle plánu v HANDOFF §9.

## 2026-11-17 – ikona a průhledné logo APGE

- Hotovo: správce projektů používá průhledné logo. APGE a nové projekty sdílejí ikonu maskota. Vlastní `icon.png` v kořeni projektu má přednost.
- **Přesný další krok:** sjednotit další ikony doků a přidat spuštění aktuální scény přes F6.

## 2026-11-17 – APGE, prázdný projekt a Windows (ADR-129)

- Hotovo: výchozí projekt zapíše jen manifest. Prázdný dok Scéna nabízí 2D/3D/UI kořen. F5 vybere hlavní scénu a spustí ji s projektovými autoloady. Malé okno obsluhuje přechody scén a import projektu. Vestavěná nápověda otevře dokumentaci přes F1.
- Správce projektů zobrazuje dodaný art APGE. Vývojový `APGE.exe` v kořeni spouští pracovní soubory, přenositelný export je v `dist/APGE/`. V obou režimech ověřeno spuštění hlavní scény testovacího projektu. Projekty 21/21, načítání 9/9, scény 2D 109/109 s hláškou Godotu o uvolněné hodnotě v lambda funkci.
- **Přesný další krok:** sjednotit další ikony a záhlaví doků s Godotem, přidat F6 pro aktuální scénu a prohledávání nápovědy napříč dokumenty.

## 2026-11-17 – porovnání volumetrické mlhy

- Hotovo: sonda `perf_probe` umí `--weather` a `--no-volumetric-fog`. Zapojí herní atmosféru s pevným časem a vypíše aktivní renderer a stav počasí. Při slučování mapových dekorací se počet vah nastavuje před zahájením práce se `SurfaceTool`.
- Ověřeno: Forward+/D3D12, RTX 3060, 1280 × 720, (240, 0) → (270, 0), bez srážek. Čas snímků p95/p99 s mlhou 6,12/7,92 ms, bez mlhy 5,21/7,09 ms. Oba běhy zaznamenaly přechod chunku, 4 čekající položky terénu a 5 úloh budov. Po zapsání výsledků byly procesy sondy ukončeny ručně.
- **Přesný další krok:** změřit hustou mlhu a déšť, doplnit samostatné GPU časy a vyzkoušet projekci stínů mraků ze stejné hustoty jako shader oblohy.

## 2026-11-17 – nasvícení atmosféry

- Hotovo: při zapnutém počasí používá Forward+ vedle dálkového oparu blízkou volumetrickou mlhu s nastavitelným dosahem 96 m a časovou reprojekcí.
- Ověřeno headless: počasí 265 kontrol bez selhání, 370 skriptů bez chyb načtení. Grafický vzhled a GPU čas zbývá ověřit.
- **Přesný další krok:** v grafickém běhu porovnat jasné ráno, mlhu a déšť v centru s volumetrickou mlhou zapnutou a vypnutou. Změřit GPU čas a ověřit stopy reprojekce za pohybu. Pak prototypovat stín oblačnosti a prostorově vzorkované nepřímé světlo oblohy podle rešerše RAGE.

## 2026-11-17 – měřená trasa přes hranici chunku

- Hotovo: `perf_probe` umí `--route-to x,z`. Zapisuje změny chunku, p95/p99 a maximum času snímku, špičku čekajícího terénu a front budov.
- Ověřeno headless v Godotu 4.7.2 na trase (0, 0) → (300, 0): jeden přechod chunku, 1 632 snímků, p95 19,56 ms, p99 30,85 ms, maximum 102,79 ms. Špičky: 4 čekající položky terénu, 5 úloh budov, 0 publikovaných budov čekajících ve frontě při vzorkování. Běh hlásil chyby při slučování meshů v `MapAssetLibrary` a neplatné UID v `fire.tres`.
- **Přesný další krok:** zopakovat měření v grafickém běhu a přidat trasu přes hranici dvou regionů s ověřenými podklady na obou stranách.

## 2026-11-17 – plán otevřeného světa a měření streamingu

- Hotovo: [rešerše RAGE a etapy pro APGE](RAGE_RESEARCH.md). Benchmark budov započítává i dávku převzatou po dokončení workeru a hlásí neúspěch při nulovém výsledku.
- Ověřeno v Godotu 4.7.2: streaming 34 kontrol, 0 selhání. Jeden headless běh pro chunk (0, 0) převzal 105 budov, první dávku za 239 ms a všechny výsledky za 13,98 s. Oba běhy hlásily existující neplatné UID skriptu v `fire.tres`.
- **Přesný další krok pro otevřený svět:** změřit výchozí stav na reálných datech a rozšířit stávající `perf_probe` o opakovatelnou trasu z centra přes hranici chunku s časy snímků a stavem front. Poté přidat průjezd přes hranici regionu.
- Plán editoru souborů je v [předání editoru](HANDOFF.md).

## 2026-11-17 – dok Soubory jako FileSystem v Godotu (ADR-128)
- Hotovo: dok Soubory = strom složky projektu od `res://` (kořen projektu), složky první (modře, 📁), soubory
  s ikonou podle přípony, řádek s cestou vybraného souboru, filtr souborů, ⟳ znovu načíst; klik rozbalí složku,
  skript/scénu otevře, dvojklik otevře resource a prefab. Skryté: data/raw, data/cache, data/processed, .git.
- Ověřeno: scene 31/0, scene2d 109/0, LSP 0; snímek editoru.
- **Přesný další krok:** kontextové menu souborů (nová složka, přejmenovat/přesunout s opravou odkazů v .sscn,
  smazat, otevřít ve správci souborů), Oblíbené, tažení souboru do stromu scény (instance) – viz `docs/HANDOFF.md`.

## 2026-11-17 – vzhled jako editor Godotu 4 (ADR-127)
- Hotovo: `MapEditorTheme.build_godot()` – paleta výchozího tmavého motivu Godotu 4 (plochy #1d2229 / #2a2f39 /
  #363d4a, zvýraznění #70bafa) pro hub, editor projektu, vložený editor mapy a vložené interiérové studio
  a načítací okno. Samostatný editor mapy a studia mimo editor projektu mají dál původní oranžové téma.
- Ověřeno v cloudu: check_scripts 0 chyb, map_editor 68/0, interior_studio 12/0, LSP 0; snímky editoru.
- **Přesný další krok:** vzhled dál k Godotu – ikony místo emoji (SVG ikony v `editor/ui/icons/`, licence
  Godotu MIT – uvést v docs/CREDITS.md), lišta obrazovek s ikonami, záhlaví doků jako v Godotu; pak
  `docs/HANDOFF.md` §9 bod 1 (vícenásobný výběr).

## 2026-11-17 – přejmenování a přesun uzlů opraví cesty (ADR-126)
- Hotovo: přejmenování (F2) i přesun tažením ve stromu přepočítají relativní cesty v propojeních signálů
  (`connections[].target`) a v exportech typu Node (`vars`) – `SceneTreeTools.collect_paths / fix_paths /
  resolve_path`.
- Ověřeno v cloudu: scene2d_tests 109/0, scene 31/0, signals 21/0, check_scripts 0 chyb, LSP 0.
- **Přesný další krok:** `docs/HANDOFF.md` §9 bod 1 – vícenásobný výběr uzlů, pak bod 2 gizmo W/E/R.

## 2026-11-17 – strom scény jako v Godotu (základ, ADR-126) a předávací dokumentace
- Hotovo: `SceneTreeTools` – dialog Vytvořit nový uzel s hledáním a stromem kategorií (Ctrl+A; i Změnit typ),
  kontextové menu stromu (přidat, instance, přejmenovat F2, změnit typ, připojit skript C/GD, otevřít skript,
  duplikovat, kopírovat/vyjmout/vložit Ctrl+C/X/V, uložit větev jako scénu, udělat kořenem, skrýt/zobrazit,
  smazat), oko viditelnosti u položek, filtr uzlů. GDScript skript 2D/UI uzlu dědí ze třídy uzlu.
  **`docs/HANDOFF.md`** – předávací dokumentace pro dalšího asistenta (ChatGPT): pravidla, mapa kódu, formáty,
  toky, recepty, testy, plán zbývajících nástrojů Godotu.
- Ověřeno v cloudu: scene2d_tests 106/0, scene 31/0, signals 21/0, gdscript 22/0, check_scripts 0 chyb, LSP 0.
- Známé: jen jeden vybraný uzel; přejmenování neopraví cesty v propojeních signálů.
- **Přesný další krok:** podle `docs/HANDOFF.md` §9 bod 1 – vícenásobný výběr uzlů (strom i pohledy), pak bod 2
  gizmo W/E/R ve 3D a 2D.

## 2026-11-17 – 2D editor jako v Godotu, UI, dlaždice, plán světa, načítací okna (ADR-124, ADR-125)
- Hotovo: obrazovka **2D** (vedle 3D, Skript, Vizuální skript) – mřížka, rámeček obrazovky 1920×1080, posun/zoom,
  výběr a tažení, přichytávání 8 px; otevření scény přepne na její obrazovku. **UI uzly** (Control, Panel,
  ColorRect, Label, Button, CheckBox, TextureRect, ProgressBar, Slider, LineEdit, VBox, HBox, Grid, Margin,
  Minimapa) s kotvami a velikostí jako v Godotu; **2D uzly** (Node2D, Sprite2D, Tvar 2D, Dlaždicová mapa,
  Kolize 2D, Oblast 2D, Postava 2D s ovládáním shora/plošinovka, Kamera 2D, Světlo 2D, Zvuk 2D). Holder je přímo
  třída Godotu → signály pressed/toggled/value_changed/text_submitted/body_entered fungují v doku Uzel pro C,
  GDScript i vizuální skripty. Nová scéna volí kořen 3D / 2D / UI. API `ui_show`, `ui_mouse`, `ui_focus`;
  node_* (poloha, natočení, měřítko, viditelnost) i pro 2D/UI. **Dlaždicová mapa**: paleta, levé kreslí, pravé
  maže, vestavěná sada barev nebo vlastní atlas, kolize. **Plán světa**: scéna s uzlem Svět v pohledu 2D ukazuje
  regiony, silnice, železnici, vodu a půdorysy budov; uzel Minimapa ve hře sleduje hráče.
  **Načítací okna** (`LoadingScreen`): hub → projekt / hra, editor ↔ hra, menu → svět, editor mapy s průběhem
  okolí kamery, návraty do menu.
- Ověřeno v cloudu: scene2d_tests 99/0, loading_tests 9/0, signals 21/0, gdscript 22/0, scene 31/0, studio_c 34/0,
  project 19/0, map_editor 68/0, world_features 352/0, interior_studio 12/0, streaming 34/0,
  check_scripts 0 chyb, LSP 0; snímky 2D (UI scéna, tlačítko, 2D hřiště, paleta dlaždic, plán světa, načítání).
- Známé: vytvoření editoru mapy (~18 s v testovacím projektu) běží na hlavním vlákně – okno je vidět, ale pruh
  během toho stojí; plán světa ověřen jen na plochém testovacím projektu (bez silnic a budov); 2D/UI scény běží
  ve hře jako vrstva nad 3D světem (samostatná 2D hra = etapa 4 prázdného projektu).
- **Přesný další krok:** uživatel na PC vyzkouší Scéna → Nová scéna → „Rozhraní UI“ (tlačítko + signál pressed →
  skript), Dlaždicovou mapu ve 2D a Svět v pohledu 2D na reálných datech. Pak **uzel Budova** (půdorys → procedurální
  budova s interiérem, „Upravit interiér“).

## 2026-11-17 – rozložení editoru jako v Godotu, signály, skupiny, mapa vstupů, autoloady (ADR-122, ADR-123)
- Hotovo: editor projektu přestavěn podle Godotu – menu Scéna/Projekt/Ladění/Nápověda, hlavní obrazovky
  3D / Skript / Vizuální skript, vlevo doky Scéna + Soubory, vpravo Inspektor + Uzel (signály, skupiny), dole
  Výstup, záložky otevřených scén. Nový typ uzlu **Svět (🌍)**: když je ve scéně, 3D obrazovka je editor mapy
  celého světa projektu (nástroje mapy jen tehdy); scéna „svet.sscn“ přes Scéna → Otevřít svět. Interiérové studio
  a prefaby se otevírají jako dočasné obrazovky. Dialog **Nastavení projektu** (Obecné, Mapa vstupů, Autoloady).
  Etapa 2: signály v C (`signal x(int);`, `node_emit`), GDScriptu i vestavěné (used, body_entered/exited,
  finished), propojení v doku Uzel (uložená ve scéně), skupiny uzlů a group_*, mapa vstupů (`input_*`, `on_input`),
  autoloady s pořadím (skripty i scény).
- Ověřeno v cloudu: signals_tests 21/0, gdscript 22/0, scene 31/0, studio_c 34/0, project 19/0, map_editor 68/0,
  world_features 352/0, interior_studio 12/0, streaming 34/0, check_scripts 0 chyb, LSP 0;
  snímky nového rozložení (3D scéna, dok Uzel, skript, vizuální skript, nastavení, scéna se Světem = mapa).
- Známé: uzel Budova zatím není (interiéry přes Projekt → Interiérové studio); mapa v režimu Svět ukazuje
  ostatní uzly scény jen jako náhled; dok Uzel u uzlů bez skriptu nabízí jen vestavěné signály.
- **Přesný další krok:** uživatel na PC vyzkouší nové rozložení (Scéna → Otevřít svět, dok Uzel → připojit signál,
  Projekt → Nastavení projektu → Mapa vstupů). Pak **uzel Budova**: půdorys kreslený v 3D → procedurální budova
  s interiérem, v inspektoru „Upravit interiér“ (otevře Interiérové studio); totéž pro budovy z geodat ve Světě.

## 2026-11-16 – GDScript jako jazyk projektu, úpravy kódu enginu (ADR-121, etapa 1 ze 4)
- Hotovo: skripty `scripts/*.gd` – globální (extends Node, jako autoload), skripty uzlů scén (skutečný skript uzlu,
  @export v inspektoru, on_used/on_trigger_enter/on_message/on_exit + globální události), typy resources
  `extends StudioResource` (sdílené s C). Třída `Studio` = stejné API jako studio.h (generátor
  `tools/scripting/gen_studio_gd.py`). Editor skriptů: GDScript se zvýrazněním, doplňováním (Studio., třídy Godotu),
  kontrolou chyb s řádky, kostrami událostí, zkušebním on_start; sekce Kód enginu (res://) s úpravami ve vývojové
  verzi a restartem. Záložka se jmenuje Skripty.
- Ověřeno v cloudu: gdscript_tests 22/0, scene_tests 31/0, studio_c_tests 34/0, project_tests 19/0, map_editor 68/0,
  world_features 352/0, interior_studio 12/0, streaming 34/0, check_scripts 0 chyb, LSP 0;
  snímek editoru s GDScriptem a kódem enginu.
- Známé: GDScript bez sandboxu; class_name projektových skriptů není globální (preload); úpravy enginu po restartu.
- **Přesný další krok:** uživatel na PC vyzkouší Skripty → Nový → GDScript (uzel scény) a připojení v záložce Scény
  (＋ GDScript). Pak **etapa 2**: signály a skupiny uzlů (propojení v inspektoru), mapa vstupů a autoloady v nastavení
  projektu – pro C, vizuální i GDScript.

## 2026-11-16 – scény a resources jako v Godotu (ADR-120)
- Hotovo: záložka Scény v editoru projektu – strom uzlů (12 typů: Node3D, Model, Shape, Light, Sound, Label3D,
  Collision, Interactable, Trigger, Marker, Instance), přesun tažením, instance scén s ochranou proti
  smyčce, 3D náhled s výběrem a posunem myší, inspektor s exporty skriptu, zpět/znovu. Resources (`resources/*.sres`)
  s typy z `resource struct` v C a vestavěným Material (náhled). Studio C: typ Node, `export`, `resource struct`,
  `load_resource`, API scén a uzlů, události skriptu uzlu se `self`; vizuální skripty s export proměnnými a typem
  node. Scény se pokládají v editoru mapy (kategorie Scény) a ve hře běží živě (StudioSceneRuntime).
  Dokumentace `docs/SCENES.md`, doplněné `docs/ENGINE.md` a `docs/SCRIPTING.md`.
- Ověřeno v cloudu: scene_tests 31/0, studio_c_tests 34/0, project_tests 19/0, map_editor 68/0, world_features 352/0, interior_studio 12/0, streaming 34/0, check_scripts 0 chyb, LSP 0; snímky záložky Scény
  (scéna, instance, resource, materiál).
- Známé: stav živých scén se neukládá s hrou; přejmenování uzlu neopraví cesty v exportech; náhled scén bez PS1
  efektu.
- **Přesný další krok:** uživatel na PC: Project → Reload Current Project, F5 → hub → Otevřít editor → Scény:
  ＋ Scéna, přidat uzly, ＋ Nový skript u uzlu, Ctrl+S; v Mapě položit scénu z kategorie Scény; ▶ Spustit hru.
  Pak ukládání stavu scén do uložené hry a katalogy enginu (předměty, loot) jako resources.

## 2026-11-16 – Studio C, vizuální skripty, prefaby, editor projektu, příručka enginu (ADR-119)
- Hotovo: editor projektu jako jedno okno se záložkami (Mapa, Interiéry, Prefaby, Skripty C, Vizuální skripty,
  Projekt), konzole (F8), Spustit hru (F5) s návratem do editoru, hub otevírá editor. Jazyk Studio C (podmnožina
  C99) překládaný do GDScriptu se sandboxem a rozpočtem, API `studio.h` (~75 funkcí, 14 událostí), editor kódu
  (zvýraznění, doplňování, průběžné chyby, nápověda API), vizuální skripty (.vsc → C), prefaby (pokládají se
  v editoru mapy, ve hře entity s interakcí), StudioCHost v herní scéně. Dokumentace: `docs/ENGINE.md` (příručka
  celého enginu), `docs/SCRIPTING.md`, generované `docs/ENGINE_REFERENCE.md` a `docs/STUDIO_C_API.md`
  (`python tools/docs/gen_engine_docs.py`).
- Ověřeno v cloudu: studio_c_tests 21/0, project_tests 19/0, map_editor 68/0, world_features 352/0,
  interior_studio 12/0, streaming 34/0; snímky všech záložek editoru projektu.
- Známé: bez ukazatelů a přiřazení ve výrazech; globální proměnné skriptů se neukládají;
  uložené hry nejsou po projektech.
- **Přesný další krok:** uživatel na PC: Project → Reload Current Project, F5 → hub → benesov_z → Otevřít editor;
  vyzkoušet záložky Skripty C (Nový → Uložit → ▶ Spustit hru) a Prefaby (položit prefab v Mapě) a poslat
  připomínky; pak ukládání stavu skriptů a entit do uložené hry a další funkce API podle potřeb hry.

## 2026-11-16 – engine a datové projekty, hub projektů (ADR-118)
- Hotovo: hub projektů jako první obrazovka (seznam, nový projekt ze šablony, otevřít, Hrát / Editor mapy /
  Interiérové studio / Generovat území, úprava manifestu, restart při přepnutí). Šablony: prázdný svět (vznikne hned
  v Godotu) a reálné území (konfigurace pipeline + spuštění run_region.bat --project). ukázková data přestěhována do
  `projects/benesov_z/` (processed, packs, edits, overrides, raw, cache, pipeline/config.yaml); kód čte data přes
  `ProjectManager.remap`, definice enginu lze v projektu přepsat; Python nástroje mají `--project` / `ZS_PROJECT`.
- Ověřeno v cloudu: project_tests 19/0, map_editor 68/0, streaming 34/0, water 19/0, scenery 84/0, world_features 352/0, interior_studio 12/0, check_scripts 0 chyb, LSP 0 (spec_tests 5 dřívějších selhání beze
  změny); snímky hubu, dialogu nového projektu a editoru mapy v prázdném světě.
- Známé: uložené hry a konfigurace `.tres` načítané scénami nejsou po projektech; projekt zatím nemá vlastní skripty.
- **Přesný další krok:** uživatel otevře projekt v Godotu (Project → Reload Current Project; reimport přesunutých
  souborů), F5 → hub → benesov_z → Hrát / Editor mapy; pak uložené hry po projektech a přepisy konfigurací `.tres`.

## 2026-11-16 – Interiérové studio (ADR-117)
- Hotovo: nástroj na pravidla procedurálních interiérů (hlavní menu → Interiérové studio, `-- --interior-studio`,
  v editoru mapy F7 nad budovou). Galerie 8 vzorových budov z dat regionu, 2D půdorys + 3D řez podlaží, průchodnost
  (InteriorReachability: nedostupné / zastavěné místnosti, cesty od vchodu, kontejnery mimo dosah), režim Projít.
  Pravidla: místnosti (s četností kusů v náhledech), nábytek (parametry, varianty, kusy z modelů), témata, příběhy,
  typologie, JSON; zpět/znovu, okamžité přegenerování; ukládá se jako `interior.json` do vrstvy úprav (mod).
- Ověřeno v cloudu: interior_studio_tests 12/0, map_editor_tests 68/0, check_scripts 0 chyb, LSP 0, interior_tests
  beze změny (22 907 kusů / 250 budov jako před úpravou); snímky studia samostatně i z editoru mapy.
- Zjištěno studiem: noční stolek se v ložnicích nepokládá vůbec (×0, pevné rozvržení ho nevpustí), v paneláku
  RUIAN-197785 je na každém podlaží nedostupná ložnice R32 (kandidáti na opravu planneru).
- **Přesný další krok:** uživatel vyzkouší studio na PC (Project → Reload Current Project, hlavní menu →
  Interiérové studio) a pošle připomínky; pak oprava nočních stolků a nedostupných místností v planneru.

## 2026-11-16 – editor mapy: silnice a mosty (ADR-116)
- Hotovo: nástroj Silnice a mosty (klávesa −) – nová ulice/silnice/cesta/pěšina/železnice osou, most jako rovná
  mostovka se zábradlím mezi konci, posun silnice i mostu tažením (most drží výšku vůči břehům), úprava průběhu body,
  odebrání; roads.json vrstvy, RoadStreamer.lines_for/rebuild_chunk s přednostní přestavbou (~0,1 s).
- Ověřeno v cloudu: map_editor_tests 68/0, streaming 34/0, water 19/0, LSP 0; snímek nového mostu.
- Známé: silnice z dat jsou rozdělené po chuncích (posun/odebrání mění kus v jednom chunku); mostovky z kroku infra
  (deck_poly) se s linií neposunou; silnice ani objekty se samy nepřizpůsobí upravenému terénu.
- **Přesný další krok:** uživatel vyzkouší editor na PC (Project → Reload Current Project, hlavní menu → Editor mapy)
  a pošle připomínky; pak přizpůsobení silnic upravenému terénu a posun celých silnic přes hranice chunků.

## 2026-11-16 – editor mapy: úprava terénu, řeky a vodní plochy (ADR-116)
- Hotovo: Úprava terénu (9) – zvednout/snížit, vyrovnat na výšku, vyhladit, vrátit; rozdíl výšek po 1 m se přičítá při
  čtení dlaždice (R16TerrainProvider), ChunkManager.refresh_tiles přestaví síť i kolizi. Řeky a vodní plochy (0) – nová
  řeka z osy a šířky, nová plocha z obrysu, úprava obrysu existující vody (vrcholy), odebrání; volitelně vykope koryto;
  WaterLayer.reload. Kompaktnější horní lišta.
- Ověřeno v cloudu: map_editor_tests 59/0, water_tests 19/0, streaming_tests 34/0, LSP 0; snímek kopce; výpočtem
  bez grafiky: koryto −1,5 m, nová řeka se objeví po ~10 s a zmizí po kroku zpět.
- Známé: silnice, budovy a položené objekty se upravenému terénu samy nepřizpůsobí; vzdálený terén (LOD) úpravy
  neukazuje; znovunačtení vody trvá ~10 s (načítá všechny plochy).
- **Přesný další krok:** silnice a mosty v editoru (osy RoadStreamer, mostovky), přizpůsobení silnic upravenému terénu.

## 2026-11-16 – editor mapy: malování povrchu, posun budov (ADR-116)
- Hotovo: Malování povrchu (7) do mapy využití území po 2 m (textura terénu, tráva, sníh, stromy parků), Budovy (8)
  posun a otočení podle ID z RÚIAN (generuje se znovu na novém místě), převzetí lamp/laviček/košů… nástrojem Výběr,
  objekty dosedají středem spodku pod kurzor (modely s počátkem mimo geometrii).
- Ověřeno v cloudu: map_editor_tests 54/0, LSP 0, snímky malby, kroku zpět a posunu budovy.
- **Přesný další krok:** úprava terénu (zvedání, snižování, vyrovnání – delta výšek po chuncích, přestavba meshe
  a kolize v ChunkManager), potom řeky (WaterLayer) a mosty/silnice (RoadStreamer).

## 2026-11-16 – editor mapy, Etapa 1 (ADR-116, docs/MAP_EDITOR.md)
- Hotovo: editor nad procedurálním světem, nástroje Výběr/gizmo, Pokládání, Štětec objektů, Ploty a ohraničení,
  Odebrání (objekty i budovy), Loot budov; přichytávání na objekty pod sebou (přepínač); import GLB/GLTF
  a úprava kolizí; vrstvy `data/edits`, export/import modu (ZIP), spuštění geo pipeline pro nové území.
- Ověřeno v cloudu: map_editor_tests 41/0, check_scripts 308/0, LSP 0 warningů v nových a změněných skriptech,
  streaming/tree_lod testy beze změny, snímky editoru přes Xvfb (region r-1_-1).
- Neověřeno na PC: plynulost (FPS) a ovládání myší ve skutečném okně, nativní dialogy souborů ve Windows,
  spuštění `run_region.bat` z editoru, export hry s parametrem `--map-editor`.
- **Přesný další krok:** uživatel otevře hlavní menu → Editor mapy, vyzkouší nástroje a pošle připomínky.
  Pak Etapa 2 (řeky a vodní plochy) nebo 3 (malování textur terénu, tráva/keře) podle jeho priority.

## 2026-11-16 – modely scenérie (ADR-115)
- Hotovo: 18 modelů v assets/models/exterior/scenery, zapojené přes exterior_models.json a SceneryScatter.
- Ověřeno v cloudu: hřiště (lavičky, houpadlo), náhled cest (pařez). Neověřeno zblízka: pytle, popelnice, parková
  lampa, piknikový stůl, sud, pneumatiky.
- Chybí modely: kolotoč, pružinové houpadlo, kontejnery na tříděný odpad, směrové sloupky, skládka klád, květiny.

## 2026-11-16 – parky a hřiště (ADR-114)
- Hotovo: stromy parků (VegetationStreamer), keře/květiny/listí (SceneryScatter), výbava hřišť a vyklizení trávy.
- Ověřeno v cloudu: park na sídlišti v Benešově (shora i ze země) a hřiště u (-777, 206).
- Neověřeno: FPS (stromů přibylo řádově desítky až 200 na chunk s parkem), sportovní hřiště beze změny.
- Známé: model lavičky vypadá jako stůl (starší asset), pískoviště na svahu trčí; hřbitovy stromy nedostaly.

## 2026-11-16 – střechy (ADR-113)
- Hotovo: RoofParts (směr hřebene, strop výšky, dotažení k obrysu, přesahy, typy), stavitel polovalby, mansardy
  a pultu, opravy chyb z debuggeru (voda, dveře, okna, limit těles).
- Ověřeno v cloudu na Benešově (pohledy shora, polovalba zblízka). Neověřeno: mansarda a pult zblízka ve hře,
  ostatní regiony mapy.
- Zbývá: členité půdorysy bez částí střechy mají plochou střechu; části, které se v datech překrývají, se
  prostupují (správné řešení = průnik rovin / straight skeleton).

## 2026-11-15 – řeky (ADR-112)
- Hotovo: hladina podle břehů, shader vody s prouděním, textura koryta, břehový pás, postupná příprava.
- Ověřeno v cloudu u mostu přes Ploučnici v Benešově (řeka plná, vede pod mostem). Neověřeno na PC: vzhled ve
  Forward+ (lom a odlesky), FPS (hladina ~0,5 M trojúhelníků na celé mapě, po blocích 256 m).
- Známé nedostatky: stromy z dat rostoucí v korytě teď stojí ve vodě (vyřadit stromy uvnitř vodních ploch);
  úzké potoky (linie) mají starý vzhled; plavání a hloubka pro brodění chybí.

## 2026-11-15 – obsah ulic, cest a břehů (ADR-111)
- Hotovo: zaparkovaná auta, špína a odpadky ulic, kontejnery, směrové sloupky, výbava cest a břehů (viz CHANGELOG).
- Ověřeno v cloudu na mapě Benešova (ulice) a na syntetickém náhledu (cesty, potok, břeh); testy
  `scenery_tests` 73/0.
- Neověřeno: skutečné FPS na PC (auta přidávají trojúhelníky – omezeno dohledem 260 m), vzhled břehů Ploučnice
  v regionech z balíků. Další možnosti: vlastní PSX modely odpadků (karty), sezónní listí v nánosu, graffiti.

## 2026-11-15 – PSX styl (část: stromy, stíny, detaily)
- Hotovo: karty stromů, ostré stíny, kratší dohled detailů, měření CPU/GPU v ladicím panelu.
- Další kroky ke stylu z referencí uživatele: jednodušší obloha (pruhy barev, nízké rozlišení mraků), tlumenější
  paleta terénu, vývěsní štíty obchodů, PSX keře z karet, nižší výchozí ps1_height.

## 2026-11-15 – dohled a výkon
- Hotovo: vzdálený terén do 10 km, dohlednost podle počasí, úspory ve městě (viz CHANGELOG, ADR-109).
- Neověřeno na PC uživatele: skutečné FPS (v cloudu jen softwarový renderer – měřeny trojúhelníky a draw
  calls), vzhled obzoru na 10 km s regiony z balíků, šev mezi blízkým a vzdáleným terénem ve svahu.
- Další kandidáti: 3D stromy mají 2–6 tisíc trojúhelníků (v lese 0,9 M + stíny), nábytek až 340 tisíc na dům,
  vzdálené hmoty budov jsou MultiMesh na chunk (při 10 km stovky draw calls) – sloučit do bloků.

## 2026-11-14 – interiéry a výkon generování
- Hotovo: dělení velkých místností, místnosti ve výběžcích, základní místnosti domu, pořadí dveří, typy
  v jednoduchém plánu, škálování nábytku plochou, regály ve skladech, přírůstkový WalkCheck, chyby z editoru.
- Zbývá: ~1 % místností/dveří fyzicky nedosažitelných (hlavně jednoduchý plán u členitých půdorysů), koupelny
  s mnoha okny nad 10 m² (36 z 449), velké haly působí prázdně u stěn; spec_tests má 5 dřívějších selhání
  (Python L0 data), stair_test potřebují terén z geo pipeline (v cloudu chybí).

## 2026-11-08 – tma v domech v noci bez proudu (oprava)

- InteriorAmbient a NightLights braly jako slunce první DirectionalLight3D ve scéně – často měsíc GameDaylight. Za úplňku (např. 18. 1. 2022) pak byl v domech i bez elektřiny skoro den a okna/lampy nesvítily. Slunce se teď bere z `GameDaylight.sun` (jinak první směrové světlo mimo „Moonlight“), `NightLights.find_sun`.

## 2026-11-08 – roční období, sníh a sněžení (ADR-097)

- Podle herního data: na podzim listnaté stromy žloutnou, oranžoví a červenají, od konce října opadávají a v zimě jsou holé (jehličnany zelené); tráva a terén na podzim hnědnou.
- Sníh na střechách, silnicích (méně – koleje), chodnících, schodech, autech, trávě a terénu; na zelených plochách objemová vrstva až 22 cm (posun terénu ve shaderu), tráva pod sněhem zmizí.
- Za mrazu se srážky mění ve sněžení (vločky u kamery), pokrývka přibývá, při oblevě taje; déšť a jeho zvuk se potlačí.
- Ověřeno: LSP 0 chyb/warningů, kompilace shaderů, rendery léta, podzimu a zimy (stromy, domy, silnice).

## 2026-11-08 – rychlejší načítání a loading screen čeká na okolí (ADR-095)

- Okolí hráče (3×3 chunky: terén, budovy, interiéry u hráče, silnice, stromy, keře, předměty, dominanty, zahrady) je v měření hotové za 10,8 s místo 42,5 s: domy se i při startu staví nejdřív jako obaly a interiéry se dopočítají paralelně.
- Při načítání větší rozpočet hlavního vlákna (28 ms/snímek) a všechna jádra pro streamery; ve hře třetina jader pro generování ve vláknech, hlavní vlákno dál 4 ms.
- Loading screen čeká na hotové okolí a ukazuje průběh („Okolí: 63 % – budovy, stromy“), teprve pak hledá startovní dům.
- Hlavy lamp v noci svítí jako rozsvícená okna (svítící plocha + záře), jen s elektřinou.
- Ověřeno: LSP 0 chyb/warningů, check_scripts, měření načítání.
- Další krok: změřit načtení na PC uživatele (víc jader) a ve hře projít, jestli se při chůzi a jízdě nic nedočítá před očima.

## 2026-11-08 – oprava krabic překrývajících načtené domy

- Chyba: zástupná hmota čekala na dokončení celého chunku, takže překrývala už hotové sousední domy.
- Vzdálené domy nyní používají jeden MultiMesh na chunk a stabilní RÚIAN ID každé instance. Každý hotový dům okamžitě skryje pouze vlastní krabici; po unloadu se vrátí původní transformace. Nenahrané domy si zástupnou hmotu ponechají. Navazující HLOD detailních domů se nemění.
- Regrese: částečně načtený chunk a opětovné zobrazení po unloadu; ověření také přes skutečný renderer, protože headless Dummy nepodporuje čtení transformací MultiMesh.
- Ověřeno: streaming 22 kontrol headless / 24 kontrol D3D12, bez selhání; exterior test bez selhání po aktualizaci na nové usazování laviček. LSP 159 skriptů, 0 chyb/warningů.

## 2026-11-08 – HLOD domů, noční okna a lampy, lavičky na terénu, bez květináčů (ADR-094)

- Vzdálené domy (nad 200 m) zastoupí sloučený HLOD po buňkách 64 m (jeden objekt a ≤ 7 povrchů na buňku); test: 873 → 716 draw callů. Interiér se kreslí do 50 m, nábytek do 35 m.
- V noci svítí náhodná okna (večer víc, v noci méně, ráno zase víc; 30 % domů tmavých) – i na HLOD, takže město je vidět zdálky. Jen s elektřinou (InteriorLight.power_on).
- Lampy v noci svítí: záře hlav zdálky, skutečné světlo u 14 nejbližších. Ve dne a při výpadku proudu zhasnuté.
- Lavičky se po načtení terénu usadí na zem (žádné visení), natočí sedákem k silnici a posunou z obrubníku.
- Odstraněny květináče (kvádr s fialovou kopulí) z ulic.
- Ověřeno: LSP 0 chyb/warningů, check_scripts, kompilace shaderů, render dne a noci (okna, záře lamp), 115 laviček usazených.
- Další krok: ve hře zkontrolovat noc v Benešově (počet rozsvícených oken, jas lamp) a přechod dům ↔ HLOD na 150–200 m; zjednodušit geometrii HLOD (méně trojúhelníků).

## 2026-11-08 – optika, astronomická obloha, voda a vzdálený svět

- Adaptace očí podle jasu rendereru, screen-space paprsky/odlesky a omezený blur při otáčení. Autorské ladění ve VisionConfig; stejná komponenta i na free kameře.
- Větší Slunce se září, větší Měsíc s NASA/LROC texturou a skutečná hvězdná mapa. Čas/fáze zůstávají synchronizované s datem. Původ textur: CREDITS a assets/textures/sky/README.md.
- Stejná prostorová hustota mraků řídí oblohu a levný stín. Stín/paprsky jsou obrazové aproximace, ne plná objemová simulace.
- Voda rozlišuje tok podle reálných os/spádu od stojatých ploch; vlnění větrem, odstín podle dna, Fresnel a kontaktní pěna. Brodění zachováno. Kaluže vznikají/vysychají podle historie deště v materiálech silnic/plochého terénu, bez dalších meshů.
- Samostatný dohled terénu 16 chunků (~4 km v osách), LOD až 32 m. Vzdálené domy jsou sloučené neotexturované kvádry bez stínů/kolizí; část nočních oken zhasne po výpadku sítě. Dálkový opar 1,4–3,8 km a u obálky dat zakrývá konec mapy.
- Další krok: ověřit jízdu/přepínání kamer na hlavní mapě v noci, dešti a u okraje dat; změřit celkový výkon na cílové GPU. Potom navázat FPS rukávy a hráčovo tělo/reanimaci na modulární inventář.

## 2026-11-07 – nepravidelnější oblačnost a mírnější DOF

- Mraky používají prostorovou 64³ šumovou texturu, dvě měřítka detailu a širokou masku oblačných front. Odstraněno diagonální posouvání stejné 2D mapy; měřítko celků zvýšeno na 10 km. Zachován čtvrtinový průchod a šest kroků raymarchingu.
- Posun větrem je spojitý bez modulo skoků, vztažený k 1. 1. 2021. Rozložení zůstává deterministické podle seedu a času.
- DOF: základní síla 0,08 → 0,05, složka špatného zraku 0,18 → 0,14. Ladění zůstává ve VisionConfig, bez položky v herním nastavení.
- Render ověřen v Godotu/D3D12 při 1080p. Izolovaná obloha na RTX 3060: přibližně 0,14 ms bez mraků / 1,94 ms při pokrytí 0,65; nejde o měření FPS celé mapy. Nízký počet kroků stále omezuje detail u horizontu.
- Další krok: posoudit přechody oblačnosti při jízdě na hlavní mapě; navazující práce postav: FPS rukávy a hráčovo tělo/reanimace podle stejného inventáře.

## 2026-11-07 – vchody na úroveň chodníku (ADR-091)

- Domy ve městě se při usazení vchodů posunou výškou k chodníku nebo silnici před dveřmi: dům pod chodníkem se zvedne (práh 0,15 m nad chodníkem), vchod víc než 0,9 m nad chodníkem se sníží na dva stupně. Posun do 2,5 m, přegenerování ve vlákně; na načtení silnic se čeká až 2 s.
- Ověřeno: LSP 0 chyb/warningů; v centru zástavby (43 domů s kolizí) žádný vchod pod chodníkem ani víc než 1 m nad ním, render posunutého domu (práh v úrovni cesty).
- Další krok: projít ve hře náměstí a ulice v Benešově, jestli některý vchod nezůstal mimo dosah (ulice dál než 2,5 m od dveří).

## 2026-11-07 – líné interiéry, culling, antény a satelity, vstup a posezení v zimní zahradě (ADR-089)

- Svět se načítá nejdřív jako obaly domů (fasáda, okna, dveře, střecha) bez interiéru; dispozice, schody, nábytek a vnitřní dveře se dopočítají ve vlákně až domům do 90 m od hráče a vymění se za obal (kolize a dveře se postaví znovu). Obal je v měření ~11× rychlejší (40 domů: 1,1 s místo 12,6 s headless). Při načítání hry má okolí spawnu interiéry hned. Vypínač: BuildingStreamer.lazy_interiors.
- Culling: zahrady po buňkách 48 m s dohledem 140 m, drobné modely landmarků podle velikosti (nejméně 80 m), cedule 90 m.
- Zimní zahrada má dveře do domu (naproti jejímu středu) a posezení: stolek se židlemi, u dřevěné dvě křesla s konferenčním stolkem, u verandy kulatý stůl; v rohu květina.
- Na domech TV antény na hřebeni (28 %), na plochých střechách paneláků stožáry a satelity, parabola na jižní fasádě (22 %, bytové domy 55 %) mířící na družice 19,2° v.d.
- Sloučeno s verzí souběžné session (průběžné předávání budov, StreamPriority, LOD stromů, ExteriorConfig).
- Ověřeno: LSP 0 chyb/warningů, interior_tests, běh streameru (obaly → upgrade, přesun cíle o 600 m bez chyb), render zimní zahrady (dveře, křesla uvnitř) a antén.
- Další krok: ve hře ověřit plynulost načítání a dobu doskočení interiéru při chůzi a jízdě; případně vracet vzdálené domy na obal kvůli paměti.

## 2026-11-07 – garáže s vraty, roubenky podle Děčínska, dřevěné zimní zahrady (ADR-088)

- Garáže mají na každý box velká vrata, prostřední dvoukřídlá s otevíracím křídlem.
- Roubenky: tmavé trámy s bílým spárováním, bílá zděná část, patro a štíty z tmavých prken s lištami, stříška na patě štítu, bílá okna, kamenný sokl, břidlicová střecha, podstávka jen výjimečně.
- Zimní zahrady: hliníková, dřevěná s krokvemi a stará veranda.
- Zahradní kusy se usazují na terén (nejvyšší bod + podezdívka u staveb, střed u plochých).

## 2026-11-07 – obloha, počasí, vítr a lunární cyklus

- Rozšířen stávající GameDaylight: astronomické Slunce dál používá datum a souřadnice Benešova, obloha nově plynule přechází přes teplý soumrak do tmavé noci s procedurálními hvězdami. Bez automatického zesvětlování noci na den.
- WeatherModel vytváří deterministické plynulé fronty po čtyřech herních hodinách podle data a world_seed. Oblačnost tlumí Slunce, srážky ovlivňují teplotu a promočení postavy. Stejný čas/seed obnoví stejné počasí bez dalšího save stavu.
- Výšková mlha má prostorově proměnlivé pásy a roste za vlhkých rán; bez drahé celosvětové volumetrické mlhy. Déšť používá omezený GPU emitor u kamery, kontrolu střechy a 30Hz simulaci. Promočení se přidává pouze venku.
- Mraky jsou skutečně objemově vzorkovaná procedurální vrstva, nikoli 3D meshe: čtvrtinové rozlišení (1/16 pixelů), šest kroků, analytický odhad stínění, mipmapy u horizontu, levná větev pro radiance. Integrál stejného větru pohybuje mraky; tráva a 3D i 2D stromy reagují na vítr shaderem bez CPU animace jednotlivých instancí.
- LunarPosition počítá místní směr, velikost, fázi a osvětlený podíl Měsíce z UTC data, včetně hlavních perturbací a přibližné paralaxy. Kotouč se osvětluje směrem ke Slunci. Jas světa závisí na fázi, výšce Měsíce, soumraku a oblačnosti; nov či Měsíc pod obzorem prakticky nesvítí. Měsíční stíny přebírají 80m dosah Slunce.
- Ladění: data/definitions/time/weather.tres, benesov_daylight.tres a NeedsConfig.rain_wetness_per_minute. WorldConfig.System.ATMOSPHERE nebo DaylightConfig.enabled obnoví původní prostředí; WeatherConfig.enabled vypne fronty/mlhu/déšť/vítr, Měsíc lze vypnout samostatně.
- Ověřeno: 262 weather/lunar regresí (USNO nov/čtvrtě/úplněk, spojitost front, společný vítr, mlha, přístřešek, promočení, vypnutí WorldConfig), 249 world_features, 18 streaming, 55 LOD a 9 approach + exterior bez selhání. Načteno 218 skriptů, smoke 120 snímků, LSP 144 skriptů bez chyb/warningů. Graficky ověřeny den, večer, noc, čtvrť/úplněk, déšť a shadery trávy/stromů ve Forward+/D3D12.
- Syntetická sky_preview, 1080p RTX 3060: poslední běh GPU 0,52 ms bez mraků a 3,13 ms při coverage 0,65 (20 zahřívacích + 60 měřených snímků); příplatek 2,61 ms. Předchozí běhy měly příplatek kolem 2 ms; nejde o benchmark hlavní mapy ani cílové GTX 1070.
- Omezení: jde o herní meteorologický model, ne historická měření počasí; sníh, bouřkové blesky, audio počasí a zatmění zatím nejsou implementované. Měsíční povrch a hvězdy jsou procedurální vzhled, ne přesná mapa. Refrakce není simulovaná. Není zaručeno 60 FPS hlavní mapy.
- Další krok: porovnat výkon a čitelnost hlavní mapy za jasného dne, deště, úplňku a novu; případně doladit weather.tres na cílové GPU.


## 2026-11-07 – bezpečný návrat z noclipu a řidší lesy

- FreeCamera obnovuje původní process_mode, nuluje rychlost a starý automatický přístup, vrací pohybový automat do Air a resetuje interpolaci teleportovaného hráče. Před návratem kontroluje celou kapsli proti kolizím: volný cíl zachová přesně, z podlahy/zdi hledá nejbližší místo nad cílem nebo v okolí, při neúspěchu se vrátí na vstupní pozici.
- Regrese ověřuje návrat s očima těsně nad podlahou a skutečný následný move_and_slide; dosavadní přesný přenos očí zůstává ověřený.
- Lesní stromy z dat i doplnění lesa mají výchozí zachovaný podíl 0,6 (o 40 % méně). Stabilní hash souřadnic rozhoduje před vytvořením modelu i kolize. Samostatné stromy mimo les se neředí; vstupní geodata se nepřepisují. Ladění: TreeLodConfig.forest_density_fraction.
- Ověřeno: 249 world_features včetně návratu a pohybu kapsle, 55 LOD/lesních kontrol, 18 streaming, 9 approach a exterior regrese bez selhání. Načteno 214 skriptů, smoke 120 snímků a LSP 139 skriptů bez chyb/warningů; 80m LOD ověřen také graficky ve Forward+/D3D12. FPS hlavní mapy zatím neměřeno.
- Další krok: ověřit návrat na hlavní mapě v interiéru a na svahu, porovnat GPU/draw calls při stejné trase s 80m LOD/stíny a řidšími lesy.


## 2026-11-07 – kratší stromové LOD a stíny

- Na žádost uživatele snížen přechod stromů na 2D ze 150 na 80 m. Dosah slunečních stínů hlavní mapy snížen z 250 na 80 m. Vzdálené 2D stromy mají nadále vrhání stínů vypnuté.
- Parametry i regrese upraveny na novou hranici; grafický náhled rozlišuje strom v 75 a 85 m. Jde o dosah stínů rendereru od kamery, ne nové procházení všech objektů na CPU.
- Další krok: porovnat stejnou trasu hlavní mapou s diagnostikou GPU a draw calls.


## 2026-11-07 – 150m LOD stromů a vypnuté uliční drobnosti

- Všech 16 katalogových stromů má od vzdálenosti 150 m od cíle streamování 2D pohled vyrenderovaný z aktuálního modelu. Blízko zůstává 3D model; vzdálený strom má dva trojúhelníky, otáčí se ke kameře a nevrhá stín.
- Worker rozděluje instance na blízké/vzdálené s rezervou; přesnou hranici podle vzdálenosti jednotlivého kmene v XZ hlídají shadery. Vzdálené plné modely se po rozdělení neposílají GPU. Nastavení: data/definitions/vegetation/tree_lod.tres.
- Kartony, odpadky, pytle, pneumatiky a skvrny se standardně negenerují do rendereru ani kolizí/interakcí. Auta, lampy, lavičky, kontejnery a ploty zůstávají. Přepínač a seznam: data/definitions/props/exterior.tres / ExteriorConfig. Netýká se předmětů vyhozených hráčem.
- Ověřeno: 53 nových LOD kontrol, 246 world_features, 9 approach, 18 streaming a exterior regrese bez selhání; 214 skriptů načteno, smoke 120 snímků, LSP 138 skriptů bez chyb a warningů. Grafická scéna tree_lod_preview ověřila 3D i 2D shader ve Forward+/D3D12 bez chyb. FPS hlavní mapy zatím neměřeno.
- Další krok: porovnat stejnou trasu hlavní mapou s diagnostikou GPU/draw calls a frontami budov; podle výsledků pokračovat odloženými interiéry a HLOD budov.

## 2026-11-06 – průběžné budovy a priority při rychlém pohybu

- Worker předává jednotlivé hotové domy průběžně místo čekání na celý chunk. Hlavní fronta upřednostňuje blízké půdorysy a změny směru; generování vzdálených opuštěných chunků se kooperativně ruší.
- Společná StreamPriority řídí terén, budovy, silnice, stromy a props podle skutečné rychlosti cíle, včetně noclipu. Aktuální chunk má přednost, rozsah světa se nezvětšuje. Zastaralé hotové výsledky se neinstanciují.
- Props nečekají na načítání nesouvisejícího sousedního regionu. Obálky půdorysů zrychlují lokální kontroly budov a opravují okluzi/fyziku u rozlehlých domů.
- Centrální reálný chunk (105 budov): první geometrie 97 ms, celý chunk 17 857 ms. Původní kód by čekal na celek. Celkový čas generace a FPS na hlavní mapě se tímto měřením neprohlašují za zrychlené.
- Nová diagnostika fronty budov v logu `[STREAM]`. Celkový audit, zbývající úzká místa a postup průjezdu: PERF_AUDIT_2026-11-06.md.
- Ověřeno: 18 streaming regresí, 246 world_features, 9 approach a exterior testy bez selhání; 208 skriptů načteno, smoke 120 snímků a LSP 134 skriptů bez chyb/warningů.
- Další krok: ověřit stejnou rychlou trasu na hlavní mapě s logem CPU/GPU a frontami; pak rozdělit vzdálené obaly/interiéry a řešit HLOD/merge podle naměřených draw calls.

## 2026-11-06 – původní trsy vykreslené shaderovými kartami

- GrassStreamer znovu neinstancuje plný importovaný model. Trsy zůstávají vizuálně podle psx-plants_v1.0/grass_01_small: dva skutečně vyrenderované pohledy v průhledném atlasu na dvou zkřížených kartách.
- Každý trs má čtyři trojúhelníky místo 30 (−86,7 %). Alpha scissor bez průhledného blendování, bez stínů, levný vítr a geometrické zmenšení mezi 75–100 % dohledové vzdálenosti. Masky rozmístění, hustota a výšky terénu zůstávají původní.
- Stejnou reprezentaci používají také grass*/plant_flat* detaily NatureLibrary. Zdrojový model zůstává pro reprodukování atlasu a srovnávací měření.
- Naměřeno ve stejné syntetické scéně s 3 600 trsy, 1080p, RTX 3060, Forward+/D3D12: GPU původní model 3,22 ms, shaderové karty 0,86 ms (20 zahřívacích + 60 měřených snímků, vypnutý VSync). Jde o čas této testovací scény, nikoli FPS hlavní mapy.
- Ladění: data/definitions/vegetation/grass_visual.tres. Reprodukce atlasu: tools/asset_swap/bake_grass_atlas.gd v grafickém Godotu. Regrese kontroluje čtyři trojúhelníky v runtime i detailovém katalogu.
- Ověřeno: 246 world_features, 9 approach, exterior regrese včetně runtime trávy, načtení 207 skriptů, smoke 120 snímků a LSP 124 skriptů bez chyb/warningů.
- Další krok: porovnat FPS při stejném pohledu na hlavní mapě; podle výsledku případně upravit dosah a hustotu, bez změny vzhledu původních trsů.

## 2026-11-06 – venkovní assety a barevná auta

- Osm civilních OBJ modelů GGBot nahrazuje parkovaná auta v ulicích i landmarkových parkovištích. Každá instance má stabilně vybraný model a jeden z 12 laků. Řiditelné SUV z dodané sbírky dostalo stejnou paletu; barví se karoserie, kola/skla zůstávají původní. Kolize parkovaných aut respektuje rozměry konkrétního modelu.
- Všech 16 katalogových stromů a šest keřů, tráva a 20 druhů přírodních detailů odkazují do nové sbírky. Aktivní stromový renderer nyní skutečně používá NatureLibrary i v lese; vzdálený proxy LOD zůstává kvůli výkonu.
- 33 položek venkovních modelů pokrývá lampy, lavičky, zastávky, odpad, hydranty, zábrany, ploty, hřiště a vybrané průmyslové prvky. Ploty následují původní polylinie. Interakce, pozice a pravidla geodat se nemění.
- Importér zkopíruje závislé textury a upraví relativní URI GLB. Playground a Industrial_exterior se používají po konkrétních uzlech, bez přidání celé ukázkové scény. Mapování a nepokryté typy: EXTERIOR_ASSET_COVERAGE.md.
- Ověřeno: 246 world_features, 9 approach, nové exterior testy včetně osmi atlasů a správných kolizí, načtení 205 skriptů, smoke a LSP 122 skriptů bez chyb/warningů. GPU galerie ověřila laky, stromy, keře a dekorace. FPS v hlavní mapě zatím neměřeno.
- Omezení: pro některé dekorace, pařezy/klády/houby a zvláštní poškozené stavy vozidel není přesný dodaný model. Zůstávají výslovně uvedené v přehledu; nejde o dokončenou výměnu všech venkovních typů. Parametrické značky zachovávají správný český význam.
- Další krok: změřit FPS a draw calls v centru a v lese na hlavní mapě, ověřit nové měřítko prvků a pro nepokryté typy doplnit vhodné modely podle seznamu.

## 2026-11-05 – načítání světa, mapa a prázdné ruce

- Nová hra streamuje terén přímo ve vybraném městě. Terén u startu a blízké budovy mají přednost. Hráč čeká na kolizi pod startovní pozicí.
- Vodní plochy se čtou a triangulují na pracovním vlákně. Mapa používá připravenou 2D geometrii, čte půdorysy po viditelných chuncích a překresluje značky odděleně od podkladu.
- Prázdné FPS ruce míří od spodních okrajů obrazu dovnitř a mají částečně sevřené prsty. Ruční akce plynule přejdou do své pózy.
- Další krok: rozdělit zbývající špičky při spouštění světa podle fází a zopakovat měření při posouvání mapy přes okraj regionu.

## Aktuální stav
- **2026-11-07 ADR-087 ✅:** zahrady u rodinných domů (YardStreamer), plot s brankou a chodníček, garáže,
  dětské pokojíky a hřiště, vchody se stříškou a lampou, balkony domů, zimní zahrady, roubenky, vrata garáží.
  **Další krok:** ověřit ve hře (výkon zahrad v okruhu 1 chunku, umístění plotů u ulice, podíl roubenek);
  pak stromy a keře na zahradách v souladu s kusy, interakce (otevírání vrat, sudy s vodou jako zdroj).
- **2026-11-07 ADR-086 ✅:** ořez místností členitým půdorysem, uzavřená patra bez schodiště, otevřené průchody,
  podlahy bez děr, dveře nevedou do prázdna; nedosažitelných místností 76 → 13. **Další krok:** ověřit domy ve hře; pak vchody do úzkých
  výstupků (umístění dveří), úzká křídla, HLOD/merge budov podle měření.
- **2026-11-06 ADR-085 ✅:** služebny policie (podatelna, cely, výslechovna, zbrojnice, šatna) a hasičů (garáž,
  šatna, výstroj, ložnice, kuchyňka); dveře neústí na schodiště. **Další krok:** ověřit ve hře; známé zbytky
  auditu – místnosti horního podlaží nad nižší částí domu (střešní části) a místnosti přesahující členitý půdorys
  (`rd_novostavba`), malé domky s 2 podlažími bez místa na schodiště.
- **2026-11-06 ADR-084 ✅:** benzinky se stojany, ostrůvky a rekvizitami z PSX Gas Station Starter Packu,
  hospody a restaurace s výčepem, stoličkami a stoly v řadách.
- **2026-11-06 ADR-083 ✅:** supermarkety se zázemím, pokladny a uličky regálů v prodejnách, rekvizity z benzinky.
- **2026-11-06 ADR-080–082 ✅:** šablony bytů (fasáda → předsíň → mokrý pás, průchozí byty), byt ≤ 95 m²,
  základní místnosti každé domácnosti, kotelny, rozmístění koupelen/ložnic/obýváků, radiátory a obrazy z modelů,
  home-interior-pack (převod .blend bez Blenderu). Audit 120 budov: nedosažitelných místností 27, kuchyní 268,
  prázdných velkých místností 165 → 127. **Další krok:** obchody a samoobsluhy šablonou; hospody, kasina, sklady,
  policie a hasiči; benzinky z PSXGasStationStarterPack.
- **2026-11-05 ADR-078 ✅:** okna z modelů podle stáří domu (WindowWood, WindowWood2, windowWood3, bez skla),
  podlahy v drobných zbytcích řezu sekcí. **Další krok:** šablony bytů (i v sekcích paneláků – teď jeden byt
  z pruhů přes sekci); obchody a samoobsluhy šablonou; zárubně dveří z modelů.
- **2026-11-05 ADR-077 ✅:** schodiště u dvora (typologie `stair: rear`), schodiště uvnitř členitých budov,
  kontrola průchodnosti na mřížce. Audit 120 budov: nedosažitelných místností 288 → 35.
  **Další krok:** okna z modelů podle stáří domu; šablony bytů (i v sekcích); obchody a samoobsluhy šablonou;
  díry 0,5 m² u paneláku RUIAN-197785.
- **2026-11-05 ADR-074 ✅:** chodbová dispozice velkých budov (chodby, spojovací chodby, haly u schodiště
  a vchodů), oříznutí místností obrysem, propojení všech místností. Audit 40 budov: nedosažitelných místností
  78 → 5, nepřístupných kontejnerů 33 → 10. **Další krok:** činžáky se schodištěm u dvora; okna z modelů
  podle stáří domu; šablony bytů (i v sekcích); obchody a samoobsluhy šablonou.
- **2026-11-05 ADR-072/073 ✅:** sekce dlouhých bytových domů se schodištěm u každého vchodu, výtahové šachty,
  opotřebení vnitřních stěn, podlah a stropů, nové textury chodeb.
  **Další krok:** činžáky se schodištěm u dvora; okna z modelů podle stáří domu; šablony bytů (i v sekcích);
  obchody a samoobsluhy šablonou.
- **2026-11-05 ADR-071 ✅:** PS1 480 řádků, bez roztékání textur zblízka, dveře z modelů.
  **Další krok:** víc vchodů u dlouhých bytových domů a sekce se schodištěm u každého vchodu, výtahové šachty,
  činžáky se schodištěm u dvora; okna z modelů podle stáří domu; obchody a samoobsluhy šablonou.
- **2026-11-05 ADR-070 ✅:** kuchyňské linky (17/19 kuchyní vybavených), jemnější břečťan a díry ve fasádě.
  **Další krok:** víc vchodů u dlouhých bytových domů a sekce se schodištěm u každého vchodu, výtahové šachty,
  činžáky se schodištěm u dvora; okna/dveře z modelů podle stáří domu; obchody a samoobsluhy šablonou.
- **2026-11-05 ADR-069 ✅:** textury stěn a podlah bytů a fasád z balíků, průhledná okna, opravy rohů, zábradlí
  a předmětů na zdech. **Další krok:** víc vchodů u dlouhých bytových domů a sekce se schodištěm u každého vchodu,
  výtahové šachty, činžáky se schodištěm u dvora; okna/dveře z modelů podle stáří domu; obchody a samoobsluhy.
- **2026-11-05 ADR-068 část 1 ✅:** schodiště v RD u vstupní chodby, menší koupelny/WC, oprava klíče `room`.
  **Další krok:** víc vchodů u dlouhých bytových domů a sekce se schodištěm u každého vchodu (InteriorPlan
  s více schodišti), výtahové šachty od 5 podlaží, činžáky se schodištěm u dvora; pak okna/dveře z modelů
  podle stáří domu, obchody a samoobsluhy šablonou.
- **2026-11-05 Etapa 2a ✅ (ADR-066):** průchodnost (WalkCheck, audit), úklid příček, ploché kusy nad podlahou,
  schodiště a zábradlí z modelů. Audit: nedosažitelné místnosti 300 → 84/728.
  **Další krok:** přestavba dispozic šablonami (byty 1+1–4+1 podle RÚIAN, chodby ≥ 1,1 m), nejdřív obchody
  a samoobsluhy (prodejní plocha, regály, pokladny, chladicí vitríny, sklad, WC, kancelář), pak hospody,
  herny, sklady, velkoobchody, policie a hasiči; dveře z modelů `doorWood*`; vnější vzhled (okna zabedněná
  /rozbitá, záclony, porost). Audit spouštět `godot --headless --path . res://tests/tools/plan_audit.tscn -- --near 400 --limit 40`.
- **2026-11-05 textury náhrad ✅ (ADR-064), Etapa 1 přestavby světa.** Plán uživatele (etapy s kontrolou):
  1) textury a asset_swap ✅, 2) rešerše budov Ústeckého kraje, plánovač místností, byty, vchody,
  3) světla přes zdi, nábytek, detaily, rostliny, 4) vzhled budov a fasád (CC0 textury z internetu povoleny).
  ADR-065 ✅: textury procedurálního nábytku, venkovský nábytek (Objects_Interior(Village) rozdělený).
  Čekají assety: Pizzeria, 6twelve (obchody), Trailer_Park (vedení), Industrial_exterior_v2, PSX_Tools.
  **Další krok:** uživatel spustí `run_asset_swap.bat suggest` → `apply` → Reload → screenshoty interiérů;
  pak Etapa 2 (rešerše, dispozice, byty podle RÚIAN, vchody, část dveří zamčená – vždy jedna cesta dovnitř).
- **2026-11-05 výměna modelů ✅ (ADR-062, 063).** Licence assetů bez omezení (soukromý projekt), nástroj
  `tools/asset_swap` (návod v jeho README). **Další krok:** uživatel spustí `suggest`, zkontroluje
  `asset_map.json`, `apply`, Reload projektu a pošle screenshoty; pak napojit auta (`Car 01–08`, `suv`),
  pouliční prvky (`Psx_Street_*`, `URBAN`, `Bus_stop`), fasády (`Psx_Town_*`) a postavy (`Characters_psx`,
  `Arms`) v kódu (PropStreamer, DrivableCar, generátor budov, CharacterPresentation).
- **2026-11-04 postapo domy ✅ (ADR-061).** **Další krok:** menší schodišťové haly (core) u domů se středovým
  schodištěm, příčky u oken v plánovaných interiérech, díry ve střechách, vývoj rozpadu s GameClock.
- **2026-11-04 interiéry – tma, vypínače, podkroví ✅ (ADR-060).** **Další krok:** postapo vzhled domů
  (špína a praskliny fasád, rozbitá / zabedněná / zakrytá okna, závěsy, břečťan), pak menší schodišťové haly.
- **2026-11-04 L2 značky + APO ulic ✅ (ADR-059).** **Další krok:** interiéry (tma v noci, vypínače v každé
  místnosti, schodiště, příčky vs. okna, podkroví), pak postapo vzhled domů (špína, praskliny, okna, břečťan).
- **2026-11-04 piktogramy značek, tabule obcí, dráty ✅ (ADR-058).** **Další krok:** uživatel spustí
  `run_streets.bat fetch_osm --no-download` (vedení) → `build_streets.py`; pak pravidla L2 (dej přednost na
  vedlejších silnicích, tabule obcí na hranicích, přechody), potom APO vrstva.
- **2026-11-04 čísla domů a cedule ✅ (ADR-057):** celý okres (č. p., č. o., cedule 496 ulic).
  **Další krok:** atlas dopravních značek (piktogramy místo barevných desek) a dráty mezi sloupy vedení.
- **2026-11-04 Street Studio Etapa C (L0 z OSM) ✅ (ADR-056):** `build_streets.py` → `props/streets.json`
  a `zz_streets_01.zip`, PropStreamer je přimíchá. **Další krok:** uliční cedule a čísla domů z RÚIAN adresních
  míst, pak atlas značek a dráty vedení; Etapa B (StreetSpec) až s pravidly L2.
- **2026-11-04 Street Studio Etapa A ✅ (ADR-055):** audit a návrh v `docs/STREET_STUDIO.md`. Čeká na odpovědi
  uživatele (Mapillary klíč, zdroj OSM – Geofabrik, APO zóny, Blender). **Další krok:** Etapa B (StreetSpec,
  migrace props/overrides, streamer beze změny vzhledu).
- **2026-11-03 infrastruktura (ADR-037) ✅:** mosty a estakády ve výšce mostovky z DMP 1G (Děčín I/13 na pilířích),
  mostovky silnic jako souvislé plochy (nájezdy se slévají, zábradlí jen po obvodu), pilíře a opěry, plochy pod mosty,
  11 tunelů ZABAGED (koleje skrz kopec, tubus, portály, díry v terénu), staniční koleje a nástupiště z OSM,
  pravidlová nástupiště u zastávek. Hotová data opravena balíky `data/packs/zz_infra_0N.zip` (`patch_infra.py`),
  pipeline má kroky `fetch_infra` a `infra`. Street Studio Etapa A přerušena kvůli požadavkům uživatele.
  **Fronta uživatele (pořadí potvrzeno 2026-11-03):** 1) kolize umístění – lampy, stromy, lavičky na cestách,
  terén prorážející silnice a cesty, schody domů do chodníku a silnice; 2) vegetace – nové keře, stromy, trávy,
  kameny (CC0 modely Quaternius/Kenney + procedurálně, PS1); 3) budovy – průmysl (cihlové továrny, sheds,
  plechové a panelové haly, JZD), hasiči, policie, nemocnice, obchodní centra a velkoobchody podle dat
  (RÚIAN/ZABAGED/OSM) s areály; pak Street Studio Etapa A.
  Bod 1 ✅ (ADR-038): krok `clearance` – stromy, keře, lampy, lavičky, auta, koše a květináče pryč z vozovek,
  cest, kolejí a budov, ploty přerušené na silnicích, povrch silnic a cest nad terénem; schody domů podél fasády,
  když je chodník blíž než konec schodů. Zbývá: polní cesty a značení přes půdorysy budov.
  Bod 2 ✅ (ADR-039): stromy zblízka jako modely (8 listnáčů, 8 jehličnanů, Kenney Nature Kit CC0, přebarveno
  do tlumené palety), keře 6 druhů, krok `ground_details` – kameny, pařezy, klády, houby, kapradí, trsy, květiny
  podle využití půdy. Opraveno: propadlé silnice u nadjezdů (mostovka nikdy pod původní osou), malé domy max.
  2–3 podlaží (strop v archetypu, nereálná výška z DMP se zahodí).
  Opravy 2026-11-03 večer ✅: hladina vody, šířka toků, mosty bez schodů, cesty přes silnice (ADR-040).
  Chybějící silnice v centru Benešova (screenshot uživatele) se v cloudu nepotvrdily – čeká se na chyby z Output.
  Bod 3 ✅ (ADR-041): druhy budov – cihlové továrny, sheds, haly, JZD, hasiči, policie, nemocnice,
  supermarkety a obchodní centra (vzhled z archetypu, výběr podle RÚIAN/ZABAGED/OSM).
  Sportoviště a areály ✅ (ADR-042): krok `sites` – hřiště z OSM (povrch, značení, branky, koše, sítě, klece,
  osvětlení, tribuny), atletické ovály, dětská hřiště, koupaliště; areály průmyslu/JZD/obchodů s drátěným plotem
  (mezery u vjezdů) a vybavením (kontejnery, palety, popelnice, návěsy, rampy, sila, balíky, hnojiště, traktory).
  Zbývá: otevíratelná vrata, vnitřek hal, OSM landuse relace (Overpass 502 – doplnit při příštím stažení).
  2026-11-04 ✅ (ADR-043): mosty přes hranice regionů, zdi u řek, koryta a široké toky, chodníky na mostech,
  střechy (sklony, paneláky ploché), výstup na plochou střechu, parky.
  2026-11-04 ✅ (ADR-044): lesy, louky, pole, lesní cesty, parkové cesty, nábytek mimo dům, výška stropů.
  2026-11-04 ✅ (ADR-045, 046): interiéry I (povrchy, provozovny, nábytek, dveře, madla, stopy útěku), stromy PS1.
  Chybí data `poi_points.json` (Overpass z prohlížeče neodpovídal) – spustit `poi_points.py` nad staženými daty.
  **Další krok (přesně):** stáhnout POI z OSM; interiéry II (rozmanitost nábytku, varianty barev, schodiště
  varianty, stanice/kanceláře podle předloh); lampy Ústeckého kraje, varianty oken, landmarky Benešova a Děčína.
  Dřívější zadání interiérů: (podlahy – druhy a varianty; hospody,
  bary, kasina, restaurace s interiéry; tapety, logika místností – koupelna ne do
  ulice, dveře, rozmanitý nábytek bez kolizí se zdí, obchody podle druhu, schodiště se zábradlím, půdy, stanice
  s celami, kanceláře; obydlené + stopy útěku), pak lampy typické pro Ústecký kraj, varianty oken,
  landmarky Benešova a Děčína podle fotek (Wikimedia Commons).
- **2026-11-03 dveře:** opraveno, `door_test` 26/26 průchozích.
- **2026-11-03 Etapa E (interiéry) běží:** E1 ✅ plánovač (jádro, byty z RÚIAN, chodby, předsíně, místnosti mimo okna, dveře).
  Uživatel zvolil: assety jen CC0, nejdřív stavba domu, vybavení mix podle doby budovy, pracovat samostatně.
  E2 ✅ půda + oprava schodišť (dřív neprůchozí strop), `stair_test` 29/30, `door_test` 26/26.
  F1 ✅ nábytek (Kenney CC0) – rozmístění podle typu místnosti, kontejnery, kolize.
  Opravy po screenshotech ✅ (strop, zábradlí, draw cally ~2 400).
  **Referenční obrázky grafiky od uživatele (2026-11-03):** PS1 horor – omítka a cihly s texturou a špínou, tmavší
  soumrak/noc s mlhou, svítící lampy a okna, dlažba, plot, vegetace v nízkém rozlišení. Použít v Etapě G/Street Studiu
  (textury fasád, osvětlení, atmosféra) – obrázky jen jako reference, do hry ne (neznámá licence).
  E3 ✅ typologie (14 typů, ADR-035).
  E4 ✅ sklepy (ADR-036).
  **Další krok (přesně):** Street Studio Etapa A (audit a návrh, STREETS_PROMPT §9), pak Etapa G budov (HLOD,
  textury fasád podle referencí uživatele). Dřívější plán: E3 typologie
  (`data/definitions/buildings/typologies/*.json`), E4 sklep (díry v terénu pod budovou), pak Etapa F (nábytek CC0).
- **Street Studio (STREETS_PROMPT.md) – odpovědi uživatele 2026-11-03:** doba hry = současnost; krev a těla
  střídmě (jen u barikád, nemocnice, nehod); rozpad postupuje v čase hry; scénáře: evakuace a zácpa, vojenská zóna,
  nemocnice/poliklinika, rabované obchody. Začne se po dokončení interiérů (Etapa A Street Studia).
- **Fáze:** 1 hotová; 2 hotová v rozsahu dat (RÚIAN, ZABAGED, DMR 5G, DMP 1G z ČÚZK; čeká na vizuální kontrolu); 3 – reálný terén Benešova + mapa využití na terénu (neověřeno v editoru); 5 – budovy z RÚIAN s výškami z nDSM, streaming ověřen uživatelem (na rovině)
- **Poslední commit:** viz `git log -1` (záloha historie: `.git-history/*.bundle`)

## Building Studio (BUILDINGS_PROMPT.md) – stav 2026-11-03
- **Etapa A hotová** (audit a návrh): `docs/BUILDING_STUDIO.md`, ADR-024 až ADR-031 (PS1 styl).
- **Etapa B hotová v cloudu, čeká na ověření uživatelem:** BuildingSpec v2 (schéma, vrstvy, migrace, sdílené stěny),
  hra čte specifikace beze změny vzhledu (ověřeno headless na všech 22 226 budovách), 0 warningů (ADR-032).
- **Uživatel na PC:** 1) Project → Reload Current Project, F6 na `benesov_preview` – budovy musí vypadat jako dřív;
  2) `python tools/building_studio/build_specs.py` (vytvoří `data/packs/specs_001.zip`);
  3) ✅ sonda RÚIAN, `--fetch` a `build_specs` hotové (atributy u všech 22 226 budov, specs_001.zip 8 MB);
  zbývá `run_studio.bat ruian_extra --probe` + `--fetch --force` + `build_specs` kvůli adresním místům.
- Rozhodnuto: PS1 styl pro celou mapu (ADR-031).
- **Etapa C (běží):** krok 1 ✅ fasádní mřížka (okna v osách, sdílené stěny bez oken, mřížka ze specifikace).
- Krok 2a ✅ PS1: shader `ps1_surface`, celoobrazovkový efekt, budovy a terén.
- Krok 2b ✅ PS1 materiály celé mapy (silnice, vegetace, voda, props, auta…).
- Krok 3 ✅ (první verze) – L2 specifikace 5 domů na náměstí Míru; přiřazení k ID podle polohy (radnice a zámek
  jisté, Hotel Jelen, okrový dům a budova s obloukovými okny pravděpodobné) – čeká na kontrolu uživatelem (F7).
- **Uživatel:** Reload projektu, F6 `benesov_preview` – okna, sdílené stěny, PS1 vzhled, FPS, 5 domů na náměstí.
- **Další krok (přesně):** opravy podle uživatele; pak Etapa C dokončení – štíty a věžičky zámku, markýzy a nápisy
  (Hotel Jelen), arkýř radnice jako prvky specifikace; menu PS1 nastavení. Potom Etapa D (Mapillary – potřebuje klíč).

## Hotovo (Fáze 0)
- Audit: čistý projekt Godot 4.7 (Forward+, Jolt, D3D12). Editor uživatele: **4.7.2.stable**.
- Struktura dle §2.1 (+ `core/resources/`, ADR-002), `.gitignore`, `.gdignore` pro data/tools.
- Dokumentace v `docs/` (ADR-001 až ADR-007).
- `project.godot`: 1920×1080, Input Map (ADR-003), typové warningy (ADR-004).
- Autoloady: EventBus, Settings, WorldConfig (+ `WorldConfigData`, `world_config.tres`), GameState, SaveManager.
- Ověřeno v editoru 4.7.2: 0 chyb, 0 warningů.

## Pracovní postup synchronizace
- Repo žije v cloudu (ADR-001). Soubory se kopírují na PC; před synchronizací zavřít Godot nebo po ní dát **Project → Reload Current Project** a **neukládat** předtím.
- Po otevření v editoru převzít z PC nové `*.uid` a případné změny `project.godot`.

## Fáze 3 – stav
- Hotovo (kód): provider, mesh builder s LOD + sukně, chunk, ChunkManager (vlákna, priorita, rozpočet), shader, debug overlay F3, `terrain_test.tscn` nad syntetickými daty.
- Hotovo navíc: textury terénu (procedurální Texture2DArray) podle mapy využití s prolínáním hranic, LOD s min-poolingem.
- Chybí: hladký okraj mapy, spawn na náměstí (reálný počátek), měření výkonu, floating origin (jen rozhraní).

## Fáze 5 – stav
- Hotovo (kód, neověřeno v editoru): data budovy, archetypy, generátor exteriéru (zdi, okna, dveře, sokl, podlaha, strop, střechy), Building node, test scéna.
- Hotovo navíc: interiéry (stropy pater, dvouramenné schodiště, příčky s průchody), domy u silnice srovnané s chodníkem.
- Další: nábytek a loot, vzhled fasád podle reálných domů (Street View – domluveno na další den), lazy generování interiéru, HLOD + merge na chunk, landmarky (override), okna jako Interactable + BarricadeSlot, streaming budov přes ChunkManager.

## Fáze 2 – stav
- Hotovo: fetch_cuzk, origin, buildings (bez výšek), vectors, preview, validate; terrain/surface/fetch_elevation napsané, čekají na LAZ.
- Výškopis vyřešen přes ImageServer ČÚZK (bez openzu). Další: uživatel ověří benesov_preview na terénu; pak fáze 4 (silnice jako meshe, řeka s hladinou).

## Fáze 4 – stav
- Hotovo (kód, neověřeno v editoru): silnice/chodníky/cesty, železnice s pražci, potoky, vodní plochy, brodění, mosty (výška z DMP).
- Hotovo navíc: zarovnání terénu, křižovatky (plochy z pipeline), mostovky se zábradlím, koryto pod hladinou.
- Hotovo navíc: souvislé plochy vozovek a chodníků (krok road_surface), textury silnic, značení.
- Chybí: proud vody podél osy, plavání, dopravní značky.

## Fáze 6 – stav
- Hotovo (kód, neověřeno v editoru): stromy z nDSM, lampy, auta, lavičky, ploty.
- Hotovo navíc: tráva kolem hráče (maska hustoty), keře.
- Chybí: lepší modely (CC0), popelnice, druhové složení lesa.

## 2026-11-18 večer – ADR-180
- ▶ Hrát už neotevírá znovu rozcestník (žádost o otevření v user://, restart s --path).
- Dok Soubory v enginu ukazuje jen soubory hry (aktivní projekt); přepínač „Soubory enginu“ na obrazovce APGE.
- Testy: check_scripts 426 skriptů, chyby jen v importovaných cizích skriptech projektu nova_hra; editor bez chyb.

## 2026-11-18 noc – ADR-181
- ▶ Play / F5 v enginu spouští hlavní scénu projektu (.tscn nebo .sscn); bez ní okno pro výběr. Obrazovka APGE ukazuje a mění hlavní scénu.
- Nové uzly APGE v „Přidat uzel“: World, ZombieSpawner, Marker, Interactable, Trigger, Fog, SnowVolume, ScanStreamer, TrailMap.
- Testy: editor bez chyb; hlavní scéna .tscn se spustí (nova_hra test); uzly jednotlivě bez chyb.

## 2026-11-18 noc – ADR-182
- Budovy v náhledu mapy (APGEMapPreview) ve 3D pohledu Godotu: posun a natočení gizmy, uložení do buildings.json vrstvy. Test 8/8.

## 2026-11-18 noc – ADR-183
- Náhled mapy v Godotu: mazání budov, silnice a vodní plochy z dat i vlastní (nástroje Silnice a Voda, mazání). Test 17/17.

## 2026-11-19 – ADR-184
- Oprava: chybějící globální parametr shaderu `sun_visibility` (1760 chyb v logu hry).
- Malování povrchu v náhledu mapy (nástroj Malovat, gumování, paint PNG) a úprava bodů silnic úchyty (ADR-185). Test 23/23.

## 2026-11-19 – ADR-186
- Scény APGE (.sscn) jdou otevřít v editoru Godotu (převod na .tscn) a Ctrl+S je zapíše zpět do .sscn. Test 7/7.

## 2026-11-19 – ADR-187
- Skripty Studio C přímo v editoru Godotu: otevírání .c, zvýraznění syntaxe, dok „APGE Skripty“ s průběžným překladem a chybami.

## 2026-11-19 – ADR-188
- Reliéf (POM) na terénu zblízka – tráva, hlína, písek mají hloubku. Proud v řekách unáší hráče podle hloubky.

## 2026-11-19 – ADR-189
- Náhled mapy: štětec objektů (rozsypání modelů, mazání Ctrl) a ploty podél čáry. Test 30/30.

## 2026-11-19 – ADR-190
- Náhled mapy: loot budovy v Inspektoru Godotu, nástroj Odebrat (stromy, lampy, auta… v kruhu, obnovení smazáním kruhu). Test 35/35.

## 2026-11-19 – ADR-191
- Vizuální skripty přímo v editoru Godotu (karta „Vizuální skripty“ na obrazovce APGE). check_scripts 437, Studio C 34/34.

## 2026-11-19 – ADR-192
- Editor Godotu zná projekt z rozcestníku (ProjectManager @tool). Prefaby jako karta obrazovky APGE, Nastavení projektu v editoru.

## 2026-11-19 – ADR-193
- Obrazovka APGE: „Mapa ve 3D (Godot)“ – jedním klikem scéna s mapou projektu ve 3D pohledu a nástroji.

## 2026-11-19 – ADR-194
- Lišta Mapa APGE: nabídka nástroje, jen jeho volby (vejde se do 3D pohledu). Nástroj Přesunout náhled.

## 2026-11-19 – ADR-195
- Návod docs/APGE_V_GODOTU.md (tlačítko Návod). Projekt mimo složku enginu jde jedním klikem zkopírovat do projects/.

## 2026-11-19 – ADR-196
- Přepnutí aktivního projektu přímo v enginu (obrazovka APGE → „Přepnout sem“), bez restartu.

## 2026-11-19 – ADR-197
- Editor ověřen s oknem (xvfb na virtuálu): obrazovka APGE, filtr Souborů, mapa ve 3D s lištou. Opraveno 6 chyb rozhraní.

## 2026-11-19 – ADR-198
- Nový projekt přímo v enginu (obrazovka APGE → Nový projekt…). GUI test .sscn: otevření, uložení a zápis zpět funguje.

## 2026-11-19 – ADR-199
- Náhled mapy ukazuje stromy z dat (odebrané nástrojem Odebrat zmizí). Ošetřen smazaný aktivní projekt.

## 2026-11-19 – ADR-200
- Náhled mapy: přepínač „Vzhled hry“ (terén s texturami a mapou využití jako ve hře). Neověřeno vizuálně.

## 2026-11-19 – ADR-201
- Náhled mapy: pokládání prefabů projektu. GUI test potvrdil ▶ Play → hra Benešova Z (bez výběru projektů).

## 2026-11-19 – závěr dne (17:45)
- Testy: check_scripts 438 (5 chyb jen cizí skripty projects/nova_hra/assets/imported), scene2d 194/0, weather 265/0,
  survival 453/0, map preview 39/0, apge_plugin 0 chyb, sscn 7/0, Studio C 34/0, project 34/0, proud řek 4/0, editor bez chyb.
- K ověření uživatelem: obrazovka APGE (Nový projekt, Přepnout sem, Nastavení, Návod, karty Vizuální skripty / Prefaby),
  Mapa ve 3D + lišta Mapa APGE (vč. Vzhled hry), ▶ Play bez / s hlavní scénou, scény .sscn, dok APGE Skripty.

## 2026-11-19 večer – ADR-203
- APGE se v editoru tváří jako součást enginu: skryté v seznamu pluginů, uzly bez ikony skriptu, Inspektor s názvem typu, texty bez „Godot“. Nový exe.

## 2026-11-19 večer – ADR-204 (sloučení enginů, fáze A)
- Skutečný svět hry přímo ve 3D pohledu editoru (Mapa ve 3D): terén, budovy, silnice, voda, vegetace jako ve hře. Další fáze: nástroje, menu, nastavení.

## Otevřené otázky
- žádné

## Známé problémy
- `godot --headless` nelze spouštět automaticky – ověřuje uživatel v editoru (screenshot Output).


### 2026-11-19 – Fáze B: nástroje editoru mapy v enginu (ADR-205)
- Lišta nástrojů mapy nad 3D pohledem + dok „Nástroj mapy“; 11 nástrojů nad skutečným světem; zpět/znovu, uložení.
- Test (headless editor): hostitel 11 nástrojů, kliky zpracovány, paprsky zasahují terén, 0 chyb. Testy: budovy 39 ok, sscn 7 ok.
- Další: fáze C (menu Mapa/Úpravy/Zobrazení/Svět do hlavního menu, nastavení APGE do Nastavení projektu).


### 2026-11-19 20:50 – ADR-206: konec samostatných oken
- Akce projektu nativně v editoru, hra vložená v kartě Game. Headless editor 0 chyb.
- Další: anglické UI, rebrand v C++ (název, ikona, splash, motiv, rozcestník), nativní interiéry, odstranění starého editoru.


### 2026-11-19 21:40 – ADR-207: anglické UI (krok 1)
- Editor APGE, lišty a nástroje mapy, doky, skripty, prefaby, nastavení projektu anglicky. Headless editor 0 chyb;
  testy: check_scripts 441 (5 cizích), budovy 39, sscn 7, Studio C 34, projekt 34.
- ADR-207 doplněk: API studio.h (159 popisů, kategorie Basics/Math/…/Events) anglicky; Studio C 34, scene2d 194 ok.


### 2026-11-19 22:10 – ADR-208: rebrand v C++ + výběr projektu při startu
- Nový build (ikona, logo, motiv APGE, texty APGE, start rovnou do editoru), dialog Open Project. Headless editor 0 chyb.


### 2026-11-19 22:40 – ADR-209: studio interiérů jako karta enginu
- Interiors = nativní karta (půdorys, 3D řez, pravidla, galerie), anglicky. check_scripts 441 (5 cizích), headless 0 chyb.


### 2026-11-19 23:00 – ADR-210: nabídky Map / World v hlavním menu
- Funkce menu samostatného editoru mapy převedeny do hlavního menu enginu. Zbývá: odstranit samostatný editor.


### 2026-11-19 23:30 – ADR-211: starý editor projektu pryč
- Vše běží v editoru enginu (APGE obrazovka, 3D pohled s nástroji mapy, Map/World menu, karta Interiors). Testy zelené.


### 2026-11-20 01:50 – ADR-212/213: Project Settings → APGE, anglické výpisy
- Manifest projektu v nativním Project Settings (sekce APGE → Project); výpisy výstupu a skupiny Inspektoru anglicky.
- Testy: scene2d 194, projekt 34, sscn 7, survival 453; headless editor 0 chyb.


### 2026-11-20 01:35 – ADR-214/215: anglické výčty v Inspektoru, kamera na souřadnice
- Výčty uzlů APGE anglicky (data beze změny); Go to Coordinates přesune kameru 3D pohledu (nový exe).

- 02:10 ověřeno v editoru: okno „APGE – Open Project“ se při startu ukáže, „Project Settings…“ otevře nativní ProjectSettingsEditor;
  odstraněno zdvojené tlačítko Map (3D).


### 2026-11-20 03:20 – ADR-216/217: APGE do C++ – Environment sekce + nativní atmosféra
- Environment: APGE Atmosphere / APGE GI / APGE RT, CameraAttributes: APGE Camera (C++). Nativní mlha a atmosféra (obloha,
  slunce, mraky, předvolby, den/noc) – v jakémkoli projektu bez skriptů. Nový `APGE_vlastni.exe` (záloha `APGE_vlastni_zaloha.exe`).


### 2026-11-20 08:20 – ADR-218: atmosféra kompletní v C++ (počasí, déšť, blesky, stíny mraků). Nový exe.


### 2026-11-20 09:00 – ADR-219: sníh (objem, sněžení) a mapa stop nativně v C++. Nový exe.


### 2026-11-20 08:45 – ADR-220/221: RT a GI + AMV nativně v C++ (efekty kompozitoru pro všechny materiály). Nový exe.
- ADR-222/223 (APGE Camera nativně, APGE LOD nativně) napsané, sestavení běží.
- Fronta po etapách 8–10: látky a vlasy jako RAGE (rozbor patentů), pak voda podle GTA 6 (rozbor patentů Take-Two/Rockstar).


### 2026-11-20 10:20 – ADR-222–226: kamera a LOD nativně, start přes výběr projektu, Vulkan bez overlayů, oprava pádů
### map editoru (GI ze skriptů jen na hlavním vlákně), APGE Water W1 (jezera, řeky, oceán, příliv, vztlak) + FFT oceán.
- Nový exe 09:51 (kamera, LOD, výběr projektu, Vulkan, oprava pádů); voda v dalším buildu.
- Rozbor vody (GTA 6, patenty, Sea of Thieves, Acerola): dokument „APGE Voda“ v claude.ai.
- 10:25 nový exe (APGE_vlastni_novy.exe): voda W1 + FFT oceán + W2 (kaustiky, mokrý pás, pod vodou).
- 10:40 exe (APGE_vlastni_novy.exe): voda W3 kaluže + W4 vlnky/brázdy/vodopády (ADR-228).
- 11:45 exe: APGECloth (látky) + APGEHair (vlasy) – ADR-229/230.
- 12:55 exe: štětec v editoru pro APGECloth/APGEHair (ADR-231).
- 13:10 exe (APGE_vlastni_novy.exe, 11:57 UTC): látky kolidují se statickou scénou (ADR-232).
- 13:20 APGE Benchmark: projects/apge_benchmark (ADR-233).
- 13:35 exe (APGE_vlastni_novy.exe): projekty APGE ve výběru projektu (ADR-235); APGETerrain viditelný v editoru + štětce (ADR-234).
- Malování povrchů terénu APGETerrain (ADR-236): tráva, hlína, skála, písek, guma; CUSTOM0 RGBA8, Undo/Redo, uloženo ve scéně. Test headless: mesh s malbou ok, bez malby beze změny. V GUI neověřeno.
- Rybníky a jezera z dat mapy jako nativní APGEWaterBody (ADR-237): podvodní pohled, kaustiky, vztlak. Test headless: rovná plocha → jezero, svažitá → beze změny. Ve hře neověřeno.
- Řeky z mapy jako svažitá APGEWaterBody (ADR-238), test headless: hladina se svažuje −0,05 → −1,95 m.
- Benchmark: detailní stromy, skály, domy, tráva; menu opraveno; běží na nativním APGETerrain s trávou (242 tis. stébel) a volbou kvality trávy (ADR-239).
- Nativní APGETerrain + štětce v editoru + tráva APGEGrassLayer (ADR-240, ADR-241) – dostupné v každém projektu. Exe 15:06 nasazen jako APGE_vlastni.exe. V GUI neověřeno.
- Lesy APGEFoliageLayer (ADR-242) s prolínáním úrovní (ADR-244), oprava chyb globálních parametrů a vlajek (ADR-243).
- Benchmark: scéna „Forest – Millions of Trees“ (8 × 8 km). Exe 16:15 nasazen jako APGE_vlastni.exe.
- 21. 11.: kontaktní stíny (ADR-245), tráva pod postavami a ušlapané cesty (ADR-246), trhání látek s dělením vrcholů (ADR-247),
  textura vlasových karet a barva kůry ve voxelech (ADR-248). Exe nasazen jako APGE_vlastni.exe. V GUI neověřeno.
- Streamovaný APGETerrain z dlaždic geodat (ADR-249): `stream_source` = tiles.json nebo složka regionů; čtyřstrom 64 m–16 km,
  ověřeno na datech Benešov Z. Exe nasazen 21. 11. ~15:00.
- Voxelový LOD všech objektů (ADR-250), DOF bez rozmazání oblohy (ADR-251), streamovaný terén s vlákny, koryty a landuse (ADR-252).
  Exe nasazen 21. 11. ~16:40.
- Štětce nad streamovaným terénem s vrstvou úprav `_apge_edits` a Undo (ADR-253). Exe nasazen 21. 11. ~17:00.
- Voda z dat regionů ve streamovaném terénu (ADR-254). Exe nasazen 21. 11. ~17:15.
- Hybridní GI SDFGI + SSIL jedním přepínačem v Environment (ADR-255), benchmark Ultra. Exe nasazen 21. 11. ~17:20.
- Budovy a silnice z dat regionu nativně v APGETerrain (ADR-256). Exe nasazen 21. 11. ~17:35.
- Skutečné stromy z trees.bin ve foliage vrstvách (ADR-257). Exe nasazen 21. 11. ~17:55.
- Props, landmarks a keře z dat regionu (ADR-258). Exe nasazen 21. 11. ~18:15.
