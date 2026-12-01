# Bahno a sníh jako v RDR2 (ADR-164)

## Průzkum
- **Patent Take-Two US 11,534,688** (systém z Red Dead Redemption 2): mapa terénních typů světa (bahno, sníh, písek,
  scree, tekutý písek, tvrdá zem, tráva) rozhoduje, kde se počítají stopy. **Trail mapa** shora kolem kamery – vysoká
  úroveň 48 m / 4096² (1 cm na texel), střední 96 m / 2048² (5 cm). Do ní se razí otisky nohou a kopyt jako decaly,
  stopy vozů, těla, tažená těla, výbuchy. Stáří stop = **rozmazání mapy každý snímek** (síla = viskozita, „ooze“
  efekt bahna). Mělké bahno = **parallax** v pixel shaderu (do ~12 cm, polygon se nehýbe), hluboký sníh a hluboké
  bahno = teselace. Stopy mimo mapu se ukládají jako křivky a dokreslí se, když se kamera přiblíží. Přechod
  na obyčejný terén přes váhu posunutí po vrcholech.
- **Špína postav v RDR2:** bahno, krev a prach se drží na oblečení, dokud se postava neumyje / nepřevlékne;
  přesnou techniku Rockstar nezveřejnil.
- Další zdroje: Sumner, O'Brien, Hodgins – *Animating Sand, Mud, and Snow* (výškové pole, 1998/99);
  MudRunner (mud offset, mud tracks); hit-mask / damage render target na postavách (UE).

## Implementace v APGE
- `systems/rendering/mud/apge_trail_map.gd` + `world/shaders/apge_trail_sim.gdshader`: trail mapa 40 m / 2048²
  (2 cm/texel) kolem kamery, dvě střídané SubViewporty (RGBA16F): R hloubka stopy (×0,14 m), G val vytlačeného
  bahna (×0,04 m), B čerstvost/mokro. Každý vykreslený snímek: posun s kamerou, tečení (rychlost podle mokra,
  sníh drží), pomalé zarovnání (déšť a sněžení rychleji), oschnutí, razítka (kapsle s miskou a valem).
- Otisky: postavy ve skupině `apge_mud_interactor` (APGE hráč, hráč a zombie Benešova) – krok po ~0,72 m
  (meta `mud_stride`, `mud_weight`), střídavě levá/pravá noha; kola `VehicleWheel3D` – souvislá kolej, hlubší
  při prokluzu; vlastní otisky přes metodu `mud_stamps()` uzlu. Záznamy (4096) se dokreslí po posunu mapy.
- Terén (`terrain.gdshader`, `noise_terrain.gdshader` + `apge_trail.gdshaderinc`): měkkost podle třídy povrchu
  (pole, cesty, koryta 1, tráva 0,35, asfalt/dlažba 0) × mokro, sníh všude kromě zpevněných ploch; parallax
  (10 kroků + zpřesnění), normála ze sklonu stop, rozryté bahno tmavší a lesklé, val světlejší, voda ve stopách
  za deště.
- Postavy: `apge_mud_soil.gdshaderinc` (wearable, character_clothing) – bahno od chodidel do čáry `mud_line`
  s nepravidelným okrajem a cákanci výš, mokré tmavé a lesklé, zaschlé světlé a matné; `instance uniform`
  (materiály se nekopírují). `systems/rendering/mud/mud_soiling.gd` (dítě postavy): chůze po mokré měkké zemi
  bahno přidává, běh cáká výš, zasychání ~3 min, voda smyje pod hladinou, déšť pomalu; `splash()` (pád),
  `wash()` (koupel / převlečení).
- `systems/rendering/apge_globals.gd`: mokro, déšť a sníh čitelné z CPU (global_shader_parameter_get mimo editor
  zastaví renderovací vlákno).

## Další kroky
- Bahno na autech (car_paint – stejný modul s čarou od podvozku), cákance částic při došlapu do bahna.
- Teselace / posun vrcholů pro hluboký sníh (Godot 4 nemá teselaci – jemná síť blízko kamery).
- Ukládání stavu špíny postav a trail záznamů do savu.
