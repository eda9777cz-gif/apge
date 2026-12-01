# APGE v enginu – aktuální stav (19. 11. 2026, ADR-204–211)

- **Start**: `APGE.exe` bez argumentů → rovnou editor; okno *APGE – Open Project* (Open / New Project… / Close).
- **Obrazovka APGE** (horní lišta): karty *Project* (akce Map (3D), Scripts, Visual Scripts, Prefabs, Interiors, ▶ Play;
  hlavní scéna; scény .sscn; všechny projekty), *Visual Scripts*, *Prefabs*, *Interiors* (studio interiérů).
- **Mapa**: *Map → Open Project Map (3D)* – skutečný svět hry ve 3D pohledu; lišta nástrojů nad pohledem (přepínač Map,
  11 nástrojů, přichytávání, vrstva, Save), dok *Map Tool* (volby nástroje). Ctrl+Z / Ctrl+Shift+Z, Ctrl+S.
- **Hlavní menu**: Scene, Project, Debug, Editor, **Map** (vrstvy, mody, import modelu, zobrazení úprav, nápověda),
  **World** (souřadnice, terén ze seedu, rozšíření mapy, Interior Studio), Help.
- **Hra** (▶ Play) běží vložená v kartě *Game*. Samostatný editor projektu už neexistuje.
- UI enginu je anglicky; motiv „APGE“ (Editor Settings → Interface → Theme → Color Preset).

---

# APGE v editoru Godotu – návod

Engine APGE je editor Godotu 4.7.2 s pluginem APGE. Tento návod popisuje, kde co je.

## Spuštění
1. `APGE.exe` → **rozcestník projektů** (nový projekt, import, seznam).
2. Vyber projekt → **Otevřít editor** → otevře se engine na obrazovce **APGE** s tímto projektem.
3. **▶ Play / F5** spustí hlavní scénu projektu. Když ji projekt nemá, objeví se okno „Hlavní scéna“ (Výstup přitom hlásí „build callback failed“ – to je jen zrušené spuštění)
   (scéna Godotu `.tscn` nebo scéna APGE `.sscn`). Změna: obrazovka APGE → „Hlavní scéna (▶ Play) … Změnit…“.

## Obrazovka APGE (nahoře vedle 2D / 3D / Script / Game)
- **Nový projekt…** (šablony jako v rozcestníku, engine se na projekt přepne).
- **Projekt**: velká tlačítka (Editor projektu, Mapa, Interiéry, Skripty, ▶ Hrát – nástroje APGE vložené do okna),
  **Mapa ve 3D**, hlavní scéna, **Scény APGE (.sscn)** (otevřít v editoru Godotu, Ctrl+S zapíše zpět),
  přepínač **Soubory enginu**, **Nastavení projektu…** (manifest, mapa vstupů, autoloady), nástroje (skeny, benchmark…).
- **Vizuální skripty**: graf uzlů (scripts/*.vsc), náhled přeloženého C, chyby u uzlů.
- **Prefaby**: skládání entit (model, kolize, světlo, interakce, skript, vlastnosti).

## Soubory (dok FileSystem)
Ukazuje jen složku aktivního projektu. Soubory enginu zobrazí přepínač „Soubory enginu“.

## Mapa ve 3D pohledu
„Mapa ve 3D“ otevře scénu `mapa_3d.tscn` s uzlem **APGEMapPreview** (terén z geodat, budovy, silnice, voda,
objekty vrstvy úprav). S vybraným uzlem je nad 3D pohledem lišta **Mapa** – nabídka nástroje a jeho volby:

| Nástroj | Ovládání |
|---|---|
| Výběr | gizma Godotu: posun / natočení objektů, budov a bodů silnic (vybraná silnice ukáže úchyty), Delete = odebrat |
| Umístit model | vyber model (glb, tscn) nebo prefab (prefabs/*.json) v Souborech, klik na terén |
| Zvednout / Snížit / Vyrovnat terén | tažení štětcem (poloměr, síla) |
| Malovat povrch | tažení (tráva, les, pole, asfalt…), „Gumovat“ = původní povrch |
| Silnice | kliky = body, pravé tlačítko / Enter = hotovo, Esc = zrušit (typ, šířka) |
| Voda | obkreslení plochy, pravé tlačítko / Enter = hotovo |
| Rozsypat modely | tažení (modely vybrané v Souborech, hustota, rozestup), Ctrl+tažení = mazat |
| Plot | body čáry; 1. vybraný model = díl, 2. = sloupek |
| Odebrat objekty | klik = odebrat stromy / lampy / auta… v kruhu; smazání červeného kruhu je vrátí |
| Přesunout náhled | klik = střed náhledu na tuto dlaždici |

Zaškrtávátko **Vzhled hry** v liště přepne terén na textury a mapu využití jako ve hře (první načtení chvíli trvá).

**Loot budovy**: vyber budovu → Inspektor → Loot (režim, tabulka, násobek, vlastní předměty).
**Uložit úpravy** zapíše vše do vrstvy úprav projektu (`data/edits/<vrstva>/`) – hra i editor mapy APGE ji načtou.

## Uzly APGE (Přidat uzel)
APGEWorld (celý svět), APGETerrain, APGEPlayer, APGELod, APGEEnvironment, APGEMapPreview, APGEZombieSpawner,
APGEMarker, APGEInteractable, APGETrigger, APGEFog, APGESnowVolume, APGEScanStreamer, APGETrailMap a streamery světa
(ChunkManager, BuildingStreamer, RoadStreamer, WaterLayer, VegetationStreamer…).

## Skripty Studio C
Soubory `.c` ve `scripts/` se otevírají ve skriptovém editoru Godotu (zvýraznění „Studio C“ v nabídce zvýraznění).
Panel **Skripty C** (vlevo dole): seznam skriptů, po uložení překlad, chyby a varování (dvojklik = soubor na řádku),
„Nový skript“.

## Co zatím zůstává jako nástroj APGE ve vloženém okně
Studio interiérů a původní editor mapy (běží přes tlačítka Interiéry / Mapa na obrazovce APGE).

## Přepnutí projektu
Obrazovka APGE → seznam projektů → „Přepnout sem“ (bez restartu enginu).
