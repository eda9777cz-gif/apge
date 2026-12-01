# Výkonnostní poznámky

## 2026-11-08 – atmosféra, voda a optika

Izolovaná syntetická scéna sky_preview s vodou, maximálními kalužemi, DOF, adaptací a optikou: RTX 3060 / D3D12 / 1920×1080, průměr 60 snímků po 20 zahřívacích: přibližně 3,60 ms GPU bez mraků, 4,07 ms při pokrytí 0,65. Paprsky se nepočítají při Slunci mimo obraz; rotační blur nevzorkuje navíc při klidné kameře. Nejde o cenu samotné oblohy ani o FPS hlavní mapy/cílové GTX 1070. Delší dohled terénu a vzdálené MultiMesh domy ještě vyžadují měření na celé mapě.

## Rozpočty (MASTER_PROMPT §5)
- 60 FPS na GTX 1070 / RX 580, 1080p, střední nastavení
- Draw calls v centru < 3 000
- Generování chunku neblokuje hlavní vlákno > 4 ms
- RAM < 4 GB

## Měření
_Zatím žádná (fáze 0 – žádný herní kód)._

## Kandidáti na C# / GDExtension
_Jen poznámky, neimplementovat bez svolení._
- Dekódování .r16 v `R16TerrainProvider._read_tile` (smyčka 66 049 × decode_u16 v GDScriptu) – kandidát na GDExtension, pokud bude worker vlákno úzkým hrdlem.
- `TerrainMeshBuilder.build_arrays` pro LOD0 (66k vrcholů) – změřit; případně předpočítat meshe v pipeline.


## 2026-11-01
- Terén: LOD0 v okruhu 1 chunku (3×3), hrubé LOD s min-poolingem. Na PC uživatele 60 FPS (vsync), ~3 100 draw calls.
- Tráva: buňky 8 m v okruhu 44 m, ~0,5 m rozestup, bez stínů, fade na konci dohledu; výpočet ve WorkerThreadPool (3 úlohy).
- Interiéry budov: samostatný MeshInstance s `visibility_range_end` 70 m.
- Kandidát na optimalizaci: sloučení meshů budov na chunk (draw calls), HLOD vzdálených budov.

## 2026-11-03 – BuildingSpec v2
- L0 všech 22 226 budov okresu: 36,7 MB JSON (1,7 KB/budovu), v ZIP balíku 7,0 MB. `build_specs.py` ~12 s.
- Za běhu: převod/sloučení vrstev je ve vlákně `ChunkJob` (stejně jako dřív parsování JSON); kontrola shody všech
  budov (`spec_tests -- --bulk`, data + geometrie každé 10. budovy) trvá ~60 s headless. Dopad na snímek nezměřen
  (instanciace se nemění) – změřit v Etapě G spolu s HLOD.

## 2026-11-06 – dostupnost domů při jízdě

Reálný chunk 0,0 / 105 domů: první geometrie 97 ms, dokončení 17 857 ms. Worker nyní publikuje domy postupně; nejde o zrychlení celé generace. Priorita a rušení omezují zbytečný backlog po odjezdu. Audit rendereru a zbývající kroky jsou v PERF_AUDIT_2026-11-06.md.

## 2026-11-15 – měření perf_probe (cloud, softwarový renderer; čísla trojúhelníků a draw calls jsou na GPU stejná)
| místo | před | po |
|---|---|---|
| náměstí (0, 0), pohled z ulice | 7,13 M tris, 1 791 draw calls | 2,60 M tris, 1 577 draw calls |
| les (−600, −900), 60 m nad zemí | 6,05 M tris | 4,54 M tris |
Rozpad před úpravou na náměstí: terén 2,34 M (460 sítí), budovy 1,87 M (z toho nábytek ~1 M), předměty 1,54 M
(sloupky plotů 156 tris × tisíce), silnice 0,48 M, keře 0,33 M, stromy 0,32 M; k tomu kaskády stínů.
Uživatel hlásil ve městě 18 FPS při 4,87 M trojúhelnících a 5 833 draw calls.

