# Výkon a streaming – audit 2026-11-06

## Naměřený problém

Read-only benchmark `tests/tools/building_stream_benchmark.tscn` použil skutečný centrální chunk `(0,0)` se 105 budovami, seed a podklady projektu. Na tomto PC v Godotu 4.7.2 headless byl první výsledek geometrie dostupný za 97 ms a všechny za 17 857 ms. Původní streamer předal všechny výsledky až po dokončení chunku. Nová fronta umožňuje první domy instanciovat průběžně. Časy nezahrnují zahřívání knihoven před startem měření, instanciaci na GPU ani FPS během jízdy. Celková práce generátoru se tímto krokem neodstranila.

## Provedené změny

| Oblast | Nález | Oprava |
|---|---|---|
| Budovy – worker | Výsledek čekal na všechny domy chunku | Předávání hotových domů přes krátce zamčenou frontu |
| Budovy – pořadí | FIFO starých výsledků blokovalo blízké domy | Priorita podle aktuální polohy, půdorysu a směru; přerovnání po změně dat / 0,1 s |
| Rychlý pohyb | Předstih existoval pouze pro konkrétní třídu auta | Společný odhad rychlosti z polohy pro terén, budovy, silnice, stromy a props; hladký filtr pro rozdílné render/physics FPS |
| Vzdálené úlohy | Dál se generovaly budovy po odjezdu | Kooperativní zrušení mezi domy; po návratu lze spustit úplnou novou úlohu |
| Hotové chunky | Dokončené staré silnice/vegetace/props se instanciovaly mimo současný okruh | Seřazení podle priority a odhození zastaralých výsledků |
| Regionální props | Načítání sousedního regionu blokovalo hotové vlastní podklady | Čekání jen na oba zdroje konkrétního chunku |
| Velké budovy | Kontrola rohu mohla vynechat fyziku a okluder i při hráči uvnitř | Uložená obálka půdorysu, přesný polygon pouze pro blízké domy |
| Diagnostika | Chyběla informace, zda chybí hotová geometrie nebo se čeká na hlavní vlákno | `streaming_stats()` a doplnění `[STREAM]` do logu záseků |

Geodata, seed, půdorysy a obsah interiérů se nemění. Rozsah načteného světa se nenavyšuje; předstih mění pořadí uvnitř existujícího okruhu. Aktuální chunk a bezprostřední okolí zůstávají nadřazené vzdálenému předstihu. Kompletní počty půdorysů pro populaci se zveřejní až po dokončení platné úlohy, nikoli jako průběžný částečný počet.

## Co zůstává drahé

- Úplná generace interiérů a geometrie centrálního chunku stále trvá řádově sekundy. Další největší krok je rozdělení rychlého obalu budovy a odloženého detailu/interiéru; vyžaduje návaznost na dveře, kolize, loot a spawn.
- Rozpočet instanciace platí pro jednotlivé streamery. Součet práce více systémů může překročit cílový snímek. Jeden velký Jolt collider nebo jeden mesh upload nelze přerušit uprostřed volání, i když smyčka má časový rozpočet.
- HLOD a slučování vzdálených budov po chuncích nadále chybí. Zde nebyla prokázána změna draw calls ani FPS celého města.
- Regionální parsery už běží ve vláknech. Sloučení rozsáhlého slovníku na hlavním vlákně se ještě nedělí na více snímků.
- Tráva již používá 4trojúhelníkové karty (samostatně naměřeno 3,22 → 0,86 ms GPU ve scéně s 3 600 trsy). Nové assety zůstávají v MultiMesh, nevzniká uzel na každé stéblo.

## Jak ověřit hlavní mapu

1. Restartovat běžící hru, zvolit stejnou trasu a rychlost auta/noclipu; srovnávat zvlášť první a opakovaný průjezd.
2. V logu záseku sledovat `[STREAM]`: `jobs` je probíhající generace, `ready_buildings` čekající domy, `last_chunk_generation_ms` poslední délka úlohy. Prázdný kořen chunku sám neznamená hotové budovy.
3. Zaznamenat FPS, draw calls, CPU/GPU časy a maxima v centru i lese. Zvýšení počtu workerů bez těchto údajů může jen přesunout zátěž na CPU a paměť.

Laditelné hodnoty jsou v `WorldConfigData` / `data/definitions/world_config.tres`: předstih, maximální předstih, vyhlazení rychlosti, poměr současné/předpokládané vzdálenosti a interval přerovnání hotových budov.
