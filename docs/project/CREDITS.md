# Credits

## Obloha a astronomické textury (2026-11-07)
- Měsíc: NASA's Scientific Visualization Studio, Ernie Wright (USRA), LROC WAC / LOLA; [CGI Moon Kit](https://svs.gsfc.nasa.gov/4720/), `assets/textures/sky/lroc_color_2k.jpg` (2025 mapa, 2048×1024).
- Hvězdy: NASA/Goddard Space Flight Center Scientific Visualization Studio, Ernie Wright a Tom Bridgman; [Deep Star Maps (2012)](https://svs.gsfc.nasa.gov/3895/), katalogy Bright Star, Tycho-2, UCAC3; `assets/textures/sky/starmap_4k.jpg` (4096×2048, bez čar souhvězdí).

## Engine
- `editor/ui/node_icons/` – původní ikony tříd Node, Godot Engine 4.7.2, © Godot Engine contributors, MIT. Licence je ve stejné složce.
- `data/apge_gd_globals.json` – podpisy globálních funkcí z dokumentace `@GlobalScope` a `@GDScript` ve zdrojích Godotu 4.7.2, © Godot Engine contributors, MIT.
- `editor/hub/apge_brand.jpg` – art APGE dodaný uživatelem, vytvořený v Gemini.
- `editor/hub/apge_brand.png` a `editor/hub/apge_icon.png` – průhledné varianty uživatelské grafiky vytvořené pomocí ImageGen.
- Godot Engine 4.7 – MIT License, © Godot Engine contributors.
- `editor/ui/icons/{MainPlay,Node2D,Node3D,Control}.svg` – převzato z [Godot Engine 4.7.2, editor/icons](https://github.com/godotengine/godot/tree/4.7.2-stable/editor/icons), © Godot Engine contributors, MIT. Viz [text licence](https://github.com/godotengine/godot/blob/4.7.2-stable/LICENSE.txt).
- Jolt Physics (vestavěno v Godotu) – MIT License.

## Geodata
- **© ČÚZK** – RÚIAN, ZABAGED®, DMR 5G, DMP 1G (otevřená data Českého úřadu zeměměřického a katastrálního). Atribuci uvádět ve hře (titulky / About).
- Číselník způsobů využití převzat přes OpenStreetMap Wiki (CC BY-SA 2.0) – jde o veřejný číselník ČÚZK.

## Assety
- Předměty survivalu (`data/definitions/catalog/items.json`, `entities/items/world_item_visual.gd`) – vlastní procedurální geometrie z primitiv; žádné převzaté modely, textury ani obsah PZ.
- `assets/textures/terrain/terrain_albedo_array.png` – procedurálně generováno skriptem `tools/texgen/generate_terrain_textures.py` (vlastní tvorba projektu).
- `assets/models/furniture/kenney/` – **Kenney Furniture Kit 2.0**, © Kenney (www.kenney.nl), licence **CC0 1.0**
  (`LICENSE_Kenney_FurnitureKit.txt`). Staženo 2026-11-03 z https://kenney.nl/assets/furniture-kit. Uvedení autora
  není povinné, ale děkujeme.
Projekt je soukromý a nešíří se (ADR-062) – povoleny jsou jakékoli assety dodané uživatelem; každý asset sem s původem a autorem.
- `assets/models/zomboid/` – výběr ze sbírky ZomboidLikeAssety (tools/asset_swap, ADR-063). Seznam použitých
  balíků generuje nástroj do `assets/models/zomboid/CREDITS.md`, licence a README balíků leží vedle modelů.

## Quaternius – postavy a animace (CC0, 2026-11-14)
- **Universal Base Characters** (Superhero Male/Female, účesy) – © Quaternius, licence **CC0 1.0**, https://quaternius.com
  (itch.io quaternius). Převedeno na PS1 díly `assets/models/characters/psx/*.glb` (zdroj v `*.source.json`).
- **Universal Animation Library** a **Universal Animation Library 2** – © Quaternius, **CC0 1.0**;
  `assets/animations/quaternius_ual/UAL{1,2}_Standard.glb`, upečeno do `*_animations.res`. Uvedení autora není
  povinné, ale děkujeme.

## OpenStreetMap
- Staniční koleje a nástupiště (krok `infra`): © přispěvatelé OpenStreetMap, licence ODbL
  (https://www.openstreetmap.org/copyright).
- Uliční prvky (Street Studio, `props/streets.json`): © přispěvatelé OpenStreetMap, ODbL, výřez Geofabrik.

## Kenney Nature Kit
- `assets/models/nature/kenney/` – Kenney Nature Kit 2.1 (www.kenney.nl), CC0. Výběr 50 modelů (stromy, keře,
  kameny, pařezy, klády, houby, květiny, tráva).

## Quaternius – Animated Human (2026-11-04)
- Quaternius, Animated Man Pack / Animated Human, **CC0 1.0 Universal**. Přiložená původní licence:
  assets/models/characters/quaternius/LICENSE.txt. Autorská stránka https://quaternius.com/packs/animatedman.html,
  autorský upload/mirror https://opengameart.org/content/animated-human-low-poly.
- Převedeno do GLB, sjednocena výška 1,8 m, atlas nejbližšími sousedy 32 → 64 px, vlastní PS1 materiál.
  Originální klipy a rig zachované; FPS výřez a kamerový retarget vlastní. Zdrojové URL a SHA-256: SOURCE.json.

## Quaternius – Zombie Apocalypse Kit (březen 2024)
- Zombie Basic a Matt, CC0 podle původního vydání. Zdroj: https://quaternius.com/packs/zombieapocalypsekit.html.
- glTF z archivu https://github.com/agentkaerf/FreeModels. Přebaleno do GLB, vybrány potřebné klipy a Mattovi odebrány viditelné přibalené zbraně. Modely používají vlastní atlas.

## Screaming Brain Studios – SBS Horror Texture Pack 128x128 (2026-11-05)
- **CC0 1.0** (License.txt v balíku, dodal uživatel). Použito: detailové textury materiálů nábytku
  `assets/textures/furniture_mats/` (kov, nátěr, plast, papír, kámen, dlažba), převedeno na šedou strukturu.

## ZomboidLikeAssety – další použití (2026-11-05, ADR-064, ADR-065)
- Detailové textury dřeva, látek, koberce a kartonu v `assets/textures/furniture_mats/` jsou výřezy textur
  z balíku `props/` (ZomboidLikeAssety, soukromý projekt, ADR-062).
- `Objects_Interior(Village)_Demo` rozdělen nástrojem `tests/tools/split_model.gd` na samostatné GLB
  v `ZomboidLikeAssety/_split/Objects_Interior_Village/` (zdroj pro tools/asset_swap).

## ZomboidLikeAssety/geometry – schodiště (2026-11-05, ADR-066)
- `stairsWood3`, `stairsWood4`, `stairsStone`, `stairsGuardWood`, `stairsGuardMetal`, `stairsRailWood`,
  `stairsRailMetal`, `stairsRailCornerWood`, `stairsRailCornerMetal`, `doorWood`–`doorWood3` zkopírovány
  beze změny do `assets/models/building_kit/` (soukromý projekt, ADR-062).

## ZomboidLikeAssety/geometry – okna (2026-11-05, ADR-078)
- `WindowWood`, `WindowWood2`, `windowWood3`: rámy bez skla předzpracované nástrojem `tools/assets/window_extract.py`
  do `data/definitions/buildings/window_models.json`, textury spojené do `assets/textures/facade/window_atlas.png`
  (soukromý projekt, ADR-062).

- Dodaná soukromá sbírka ZomboidLikeAssety: `Characters_psx/Models/Male/Character_01.fbx`, odpovídající atlas, `suv.glb` a `suvinterior.glb`. Uživatel schválil použití v projektu. Licence těchto souborů nebyla doložena. Pohyby civilní postavy vycházejí z výše uvedených CC0 animací Quaternius.

- Dodaná soukromá sbírka ZomboidLikeAssety: PSXRevolverPack[FIXED], Models/{Knife,Shovel,Scythe,Bucket} a props/{broom,bucket,bucket2}. Použití potvrdil uživatel, licence nebyly doloženy.

- Dodaná soukromá sbírka ZomboidLikeAssety: Arms/Player_Arms.glb a vložený atlas. Licence nebyla doložena.

## Textury povrchů interiéru (2026-11-05, ADR-069)
- `assets/textures/interior_surfaces/`: šedé verze textur vložených v `ZomboidLikeAssety/geometry`
  (wallPlaster, wallPlaster3, wallWallpaper, wallWallpaper2, wallTiles, floorWood, floorWood2, floorTiles,
  floorCarpet, floorCarpet2, floorStone, floorMarble, wallWood; soukromý projekt, ADR-062) a
  `Horror_Floor_04` ze SBS Horror Texture Pack (CC0).
- `assets/textures/facade/`: šedé verze `wallPlaster2`, `wallPlaster` (ZomboidLikeAssety/geometry) a
  `Horror_Stone_07` (SBS Horror Texture Pack, CC0).


## Originální rozhraní Project Zomboid B42

- Grafika menu, logo, moodles, ikony předmětů, profesí, rysů a zdravotní panel jsou z uživatelovy lokální instalace Project Zomboid. Autor The Indie Stone a spolupracující tvůrci uvedení v titulcích hry. Zdroj media/ui a media/texturepacks/{UI,UI2}.pack.
- Bitmapové fonty Noto Sans SemiBold ve velikostech Small, Medium a Large pocházejí z media/fonts/EN/1x.
- Výřezy atlasů mají původní průhlednost a rozměry. Importuje tools/ui_assets/import_b42_ui.py, výběr předmětů je v b42_item_icons.json.
- Použití původních souborů pro tento soukromý projekt výslovně požadoval uživatel.

- Zbraňové modely jsou z PSXRevolverPack[FIXED] a Models/{Knife,Shovel,Scythe} ve sbírce ZomboidLikeAssety. Jméno autora těchto balíků nebylo v dodaných souborech doloženo.

- Paletový editor používá již evidované Character_01 a Player_Arms ze sbírky ZomboidLikeAssety. Shader přebarvení je vlastní kód projektu; další model ani texturu nepřidává.

## Venkovní modely z uživatelovy sbírky (2026-11-06)
- Car 01–08: GGBot / ggbot.net, autor uvedený přímo v OBJ/MTL (2021, aktualizace 2022). Zdroj ZomboidLikeAssety/Car 01 až Car 08.
- psx-plants_v1.0: DanglingBat (jméno v přiložené licenční smlouvě). Použité rostliny, tráva a květiny.
- psx-factory-kit-free: heyheythere, CC BY 4.0 dle již evidované licence; palety.
- URBAN, 3D_Retro_World 0.01, Playground.glb, Industrial_exterior_v2.glb, Psx_Street_Lamp, Psx_Street_Fire_Hydrant, Psx_Street_Road_Closed_Barricade, props a PSX_AssetsPack2: dodané uživatelem, jméno autora těchto konkrétních modelů nebylo v importovaných souborech doloženo. Původní cesty a použité uzly zaznamenává exterior_models.json. Použití pro soukromý projekt podle ADR-062.
- Barevné varianty používají původní atlas a vlastní shader laku projektu. Výřezy ze scén zachovávají zdrojovou geometrii a textury.

## home-interior-pack (ZomboidLikeAssety, 2026-11-06, ADR-082)
- Modely z `home-interior-pack.blend` (bojler, sušička, pračka, křeslo, pohovka, CRT televize, knihovna, lampy,
  stolek, WC, umyvadla, kuchyňské kusy) převedené nástrojem `tools/assets/blend_extract.py` do
  `assets/models/zomboid/home_interior/` s texturami balíku. Dodal uživatel (soukromý projekt, ADR-062); autor
  ani licence v balíku nejsou uvedeny.
- `props/painting2–5.glb` a `props/radiator.glb` ze ZomboidLikeAssety/props (obrazy a článkový radiátor).


- assets/textures/grass/clump_atlas.png: dva renderované pohledy na grass_01_small.glb (DanglingBat, psx-plants_v1.0, dodané uživatelem). Vyrenderováno v Godotu nástrojem bake_grass_atlas.gd, zdrojová geometrie zachována; shader karet je vlastní kód projektu.

## PSX Gas Station Starter Pack by Nickben12 (2026-11-06, ADR-083)
- GLB z `ZomboidLikeAssety/PSXGasStationStarterPack` (Vending_Machine_01, Ice_Freezer_01, Oil_Drum_01,
  Tire_Stack_01, Jerry_Can_01, Trash_Can_01, Payphone_01, od ADR-084 i Gas_Pump_01 a Pump_Island_01)
  v `assets/models/zomboid/gas_station/`.
  Licence: použití v osobních i komerčních projektech povoleno, redistribuce samotných assetů zakázána.


- Obnoven chybějící breakerBox.glb z dodaných ZomboidLikeAssety/props pro existující katalog nábytku; původ shodný s ostatními props z této sbírky, autor v souboru nedoložen. Relativní textury byly zachovány jako lokální závislosti.

## Textura trámů roubenek (2026-11-07, ADR-087)
- `assets/textures/facade/log.png` – vlastní procedurální textura (64 px, trámy s bílými spárami), bez cizích zdrojů.

### Odvozené vzdálené pohledy stromů (2026-11-07)

assets/textures/tree_impostors/*.png: automatické 128 × 256 px rendery 16 stromů současného NatureLibrary z uživatelem dodané sbírky ZomboidLikeAssety. Zdroj: již uvedená sbírka 3D_Retro_World 0.01; autor v dodaných souborech nedoložen. Jde o odvozené pohledy, nikoli nový externí model. Generátor: tools/asset_swap/bake_tree_impostors.gd, mapování: data/definitions/vegetation/tree_impostors.json.

### Procedurální atmosféra (2026-11-07)

Vlastní shader oblohy, volumetrické vrstvy mraků, procedurálních hvězd a měsíčního povrchu; šum vytváří Godot FastNoiseLite. Bez nových stažených textur. Orbitální výpočet je vlastní implementace publikovaných rovnic Paula Schlytera: https://stjarnhimlen.se/comp/ppcomp.html . Referenční časy fází: U.S. Naval Observatory, https://aa.usno.navy.mil/api/moon/phases/year?year=2021 . Sky subpasses podle dokumentace Godot: https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/sky_shader.html .

### Modulární postavy, první sada (2026-11-07)

assets/models/zomboid/modular/male.glb a female.glb: hlava, ruce a kostra odvozené z uživatelem dodaných
Characters_psx/Models/Male/Character_01.fbx a Female/Character_Female_01.fbx. Ženská textura byla zabalena
ve zdrojovém Characters_PSX.blend; mužská je v Textures/Character_01.png. Autor v dodaném soupisu nebyl
doložen; soukromé použití dle ADR-062. *.source.json obsahují přesný původ.

Základní tělo, tričko, bunda (otevřená i zavřená), kalhoty, boty a spodní prádlo: nová vlastní procedurální
low-poly geometrie tools/asset_swap/build_modular_character.py podle kloubů původní kostry. Textury jsou
nearest zmenšené na 128 px. Animace jsou retarget dosavadní Quaternius knihovny; původní autor/licence
viz stávající záznam postav. Žádné původní zdrojové assety nebyly přepsány.

## Zvuky z projektu uživatele theplugsimulator (2026-11-08, ADR-096)
Zdroj: `C:\Users\edabr\Documents\ProjectsGodot\theplugsimulator\Audio` (dodal uživatel, soukromý projekt, ADR-062).
- `assets/audio/ambient/birds_day.ogg`, `night_insects.ogg`, `wind.ogg`, `leaves.ogg`, `stream.ogg` – CC0 z projektu
  Noisekun (github.com/mateusfg7/Noisekun): Birds a Night a Stream Water (SFX Producer, YouTube), Leaves (Stek59,
  freesound.org/s/457318), Wind (Felix Blume, freesound.org/s/217506).
- `assets/audio/ambient/rain.mp3` (Weather/Rain.mp3), `ambient/events/*` (štěkot psa, alarm auta, rozbité sklo,
  padající plechovky, vzdálený výstřel, sirény z AmbientSounds/RandomAmbient), `ambient/music/sting_1–6.mp3`
  (AtmosphericMusic/AtMusic1–6), `assets/audio/vehicle/*` (Car: volnoběh, jízda, zátěž, start, dveře, klakson, ruční
  brzda, smyk, brzdění, alarm), `assets/audio/interaction/door_open.mp3` (InteractionSounds/OpenDoors1),
  `assets/audio/footsteps/*_rec*.mp3` (PlayerSounds/StepSounds: PlayerStep1–3, GrassStep1, WoodStep1–3, WaterStep1).
  Autor a licence těchto souborů ve složce nejsou uvedeny.


### Parametry combat B42 (2026-11-08)
The Indie Stone, soukromá lokální instalace Project Zomboid: media/scripts/generated/items/weapon.txt.
Read-only výtah osmi profilů přes tools/survival/import_combat_facts.py; hash a mapování v COMBAT_SOURCE_FACTS.json.
Project Viewpoint (ellu, norkus): reference FPS ovládání, https://steamcommunity.com/sharedfiles/filedetails/?id=3809306528.
Žádný kód ani model z tohoto modu nebyl převzat.


### PSX civilní vrstvy a varianty (2026-11-08)
Základní hlava, ruce a rig: uživatelem dodaná složka ZomboidLikeAssety/Characters_psx, Character_01.fbx a
Character_Female_01.fbx; původní autor dle dodaného balíčku, zde další autorství nepřisuzujeme. Přesné cesty
jsou v assets/models/characters/psx/*.source.json. Nová tělesná geometrie, varianty, čepice, UV masky brýlí
 a 128px látkové/kožené textury vznikly procedurálně v tools/asset_swap/build_modular_character.py,
psx_character_parts.py a psx_texture_layers.py. Referenční screenshot dodal uživatel.
SkillsPanel používá původní UI B42 SkillPanel/SkillUnit_fill.png a SkillUnit_border.png, The Indie Stone.

### Zombie animace dodané 2026-11-09
Uživatel dodal 14 FBX v animations/ZombieAnimations. Obsah používá Mixamo názvy kostí a mixamo_com názvy klipů; konkrétní autor a licence balíčku nebyly doloženy, autorství Adobe ani jinému autorovi tím nepřisuzujeme. Původní soubory zůstaly zachovány. Přesné názvy/SHA-256 jsou v ZOMBIE_ANIMATION_SOURCES.json. 13 animací převedeno vlastní offline procedurou na PSX rig, X Bot použit jen jako reference.


### Modely scenérie (2026-11-16, ADR-115)
- `assets/models/exterior/scenery/park_bench.glb`, `picnic_table.glb`, `park_lamp.glb`, `park_bin.glb`, `park_furniture.png`:
  Park Furniture, loafbrr, CC0, https://opengameart.org/content/park-furniture (rozděleno po uzlech, textura 256 px).
- `stump.obj`, `stump.png`: Stump, Mish7913, CC0, https://opengameart.org/content/stump.
- `log.obj`, `log.png`: LowPoly Wooden Log, Aredon, CC0, https://opengameart.org/content/lowpoly-wooden-log.
- `trash_bag_*.glb`, `trash_bags_flat.glb`, `trash_flat.glb`, `bin_overflowing.glb`, `metal_bin.glb`, `dumpster_trash.glb`,
  `cone.glb` (URBAN), `tire_stack.glb` (PSXGasStationStarterPack), `barrel.glb` (PSX_AssetsPack2), `seesaw.glb`
  (Playground.glb): uživatelem dodaná sbírka ZomboidLikeAssety; autor a licence v balíčcích nedoloženy, soukromé
  použití dle ADR-062.

## PBR materiály (ADR-159) – `assets/textures/pbr/`
- 45 sad (Asphalt_01–09, GroundDirt_01–06, GroundGrass_01, GroundMud_01, StoneFloor_01–08, StoneSurface_01, StoneWall_01, Wood_*, WoodenFloor_01–06, Bark, Grass 01, Grass Leaves, Ground Leaves, Ground Stone Puddle, Rock Wall, Stone Dirt Wall, Wall Old Art, Wood Paint Old) dodal uživatel 2026-11-17 (`Downloads/Materials`), původ a licence nejsou u sad uvedeny – projekt je soukromý (ADR-062).
- mossy-rock (Timur Tadjikov), walnut-wood (sura alsalamy), old-brick-wall (Anonymous) – CraftPBR Community Starter Pack, CC0, AI generované; zdroje v `data/definitions/materials/pbr_library.json` (provenance).
- Zmenšeno na 1024 px a přebaleno nástrojem `tools/pbr/import_pbr.py`.
- ambientCG (https://ambientcg.com, Lennart Demes), CC0 1.0, staženo 2026-11-17 (2K JPG): RoofingTiles013A, RoofingTiles015A,
  Plaster003, PaintedPlaster006, Concrete046, PavingStones142, WoodSiding009 – zdroje rozbalené v `Downloads/Materials/<id>/`.
