# Interiérové studio (ADR-117)

Nástroj na návrh **pravidel procedurálních interiérů** přímo ve hře: nábytek, pravidla vybavení místností, témata
a příběhy bytů a typologie domů (dispozice). Vedle pravidel ukazuje živé náhledy několika skutečných budov z dat
regionu – 2D půdorys i 3D řez – a u každé ověřuje, **jestli se hráč dostane do všech místností** a ke všem
kontejnerům (loot). Každá změna pravidla se hned použije a všechny náhledy se přegenerují.

## Spuštění

| Odkud | Jak |
|---|---|
| Hlavní menu | tlačítko **Interiérové studio** |
| Příkazová řádka | `godot --path . -- --interior-studio` (i v exportu: `hra.exe -- --interior-studio`) |
| Editor mapy | **F7** nebo menu *Svět → Interiérové studio* – budova pod kurzorem bude v náhledech první (📌), vzorky se berou z okolí kamery |

Po zavření studia otevřeného z editoru mapy se budovy v okolí přegenerují podle nových pravidel.

## Rozvržení okna

- **Horní lišta:** Uložit (Ctrl+S), Zpět / Znovu (Ctrl+Z / Ctrl+Y), *Další budovy* (jiné typy domů z okolí),
  *Varianta* (semínko – jiné zařízení stejných domů, 🎲 náhodně), podlaží (PgUp/PgDn), režim 2D + 3D / jen 2D / jen 3D,
  vrstvy (Průchodnost, Cesty, Nábytek, Popisky, Řez, Fasáda), **🚶 Projít** (pohled hráče), stav vrstvy, Zavřít (Esc).
- **Vlevo – galerie vzorových budov:** malý půdorys přízemí se stavem průchodnosti a souhrn (✓ vše dosažitelné /
  ⚠ počet nedostupných místností, kontejnery mimo dosah, počet kusů, čas generování). ✕ odebere budovu z náhledů.
  Pod galerií **Problémy vybrané budovy** – klik skočí na podlaží a místnost.
- **Uprostřed nahoře – 2D půdorys:** místnosti podle typu, příčky s dveřmi, schodiště, nábytek (oranžově kontejnery,
  šedě kusy s kolizí, průsvitně bez kolize, čárka = přední strana), modré kolečko = venkovní dveře.
  Průchodnost: **zelená** = hráč dojde, **červená** = volné místo, kam se nedostane, **žlutá** = těsno u zdi/nábytku.
  Kolečko = přiblížení, pravé/prostřední tlačítko = posun, klik = místnost (cesta od vchodu žlutě) nebo kus nábytku
  (otevře ho v záložce Nábytek). Najetí myší ukáže typ, plochu, stav a podíl dosažené podlahy.
- **Uprostřed dole – 3D náhled:** řez vybraným podlažím („domeček pro panenky“), vrstva průchodnosti na podlaze, cesta
  do vybrané místnosti, popisky. Pravé tlačítko = otáčení, Shift + pravé = posun, kolečko = přiblížení, klik = místnost.
  *Projít:* WASD, pravé tlačítko = rozhlížení, Q/E dolů/nahoru, Shift rychleji (bez kolizí).
- **Vpravo – pravidla** (záložky):
  - **Místnosti** – pravidla vybavení typu místnosti: kus, počet, šance, skupina (výlučné varianty), umístění,
    podmínky (needs / téma / příběh); pořadí = priorita. Vpravo u kusu **kolikrát v náhledech opravdu stojí**
    (červeně ×0 = pravidlo se neuplatní). ⚙ = kus pokládá pevné rozvržení planneru (postel, linka, vana…);
    pravidlo je u něj jen záloha. *+ Typ* = nový typ místnosti (kopie pravidel), ↺ = zpět na katalog.
  - **Nábytek** – parametry kusů (umístění, kontejner pro loot, odstíny, vysoký, kolize, slohy), *+ Varianta*
    (kopie kusu s novým ID), *+ Z modelu* (vlastní modely z editoru mapy ★ nebo GLB nábytku v projektu, volitelně
    přizpůsobené rozměru jiného kusu).
  - **Témata / Příběhy** – váha výběru, slohy, opotřebení (příběh: převrácené kusy, rozsvíceno), násobitele šancí kusů
    a přidané kusy po typech místností. *Vynutit v náhledech* ukáže téma / příběh na všech bytech vzorků (jen náhled,
    neukládá se).
  - **Typologie** – shoda (archetypy, konstrukce, slohy, podlaží, rok), chodba, přízemí, schodiště, plocha bytu,
    bytů na podlaží, sloh nábytku, půda, šance na sklep a programy bytů (do plochy → místnosti). *+ Kopie* = nová varianta.
  - **JSON** – přímá úprava libovolné položky kteréhokoli oddílu (i presety budov a odstíny); `null` = odebrat.

## Kam se ukládá

Pravidla se **neukládají do základních katalogů** (`data/definitions/furniture/furniture_catalog.json`,
`data/definitions/buildings/typologies/*.json`), ale jako přepisy do aktivní vrstvy úprav mapy
(`data/edits/<vrstva>/interior.json`, v exportu `map_workspace/edits/…`). Bez zapisovatelné vrstvy studio založí
vrstvu **interiery**. Vrstva se exportuje jako mod (editor mapy → *Soubor → Exportovat vrstvu jako mod*) a hra ji
načte z `data/packs`. Vypnutí úprav (`WorldConfig` MAP_EDITS) vrátí i původní pravidla.

```json
{
  "rooms":      { "bedroom": [["bed_double", 1, 0.75, {"group": "bed"}], ["wardrobe", 1, 0.9]] },
  "items":      { "sofa": {"place": "wall", "tint": "fabric"},
                  "sofa_cervena": {"copy": "sofa", "tint": "fabric_red"},
                  "kreslo_vlastni": {"model": "model:moje/kreslo", "fit_to": "armchair", "place": "corner"} },
  "themes":     { "duchodci": {"weight": 3, "mul": {"wall_clock": 2.0}, "add": {"living": [["armchair", 1, 0.7]]}} },
  "stories":    { "utek": {"weight": 2, "topple": 0.1, "wear": 0.3, "lights_on": 0.2} },
  "presets":    { "RUIAN-193071": {"theme": "duchodci", "story": "klid"} },
  "tints":      { "fabric_red": [[0.7, 0.2, 0.2], [0.6, 0.15, 0.15]] },
  "typologies": { "panelak": { "...": "celý slovník typologie" }, "stara_typologie": null }
}
```

Klíč s hodnotou `null` odebere položku i ze základního katalogu. Pozdější vrstva přepisuje dřívější po klíčích.
Položka v `items`: existující ID = přepis parametrů (`place`, `container`, `tall`, `tint`, `era`, `solid`, `light`);
nové ID = `copy` (varianta kusu), `model` (res:// cesta, `model:<vrstva>/<id>` z editoru mapy nebo soubor GLB)
nebo `parts` (procedurální kus jako v katalogu).

## Jak funguje kontrola průchodnosti

`InteriorReachability` (`world/buildings/interior/interior_reachability.gd`, čistá data, běží ve vlákně): mřížka
10 cm po podlažích (velké domy hrubší); překážky = obvod, příčky bez otvorů dveří a kusy nábytku s kolizí (stejné
pravidlo jako pečení kolize). Volná buňka blíž než poloměr hráče (0,27 m) je „těsno“. Záplava začíná za venkovními
dveřmi, mezi podlažími vede schodišťovým prostorem. Výsledek: stav každé místnosti (ok / nedostupná / zastavěná),
cesty od vchodu, kontejnery, před jejichž přední stranu se hráč nedostane. Dveře se počítají jako průchozí
(otevřou se).

## Omezení

- Pevná rozvržení planneru (ložnice, obývák, koupelna, kuchyňská linka) pokládají své kusy kódem – u nich pravidla
  místností mění jen zálohu (označeno ⚙). Ze stejného důvodu ukazuje noční stolek v ložnici ×0: rozvržení ho
  při kontrole průchodu (WalkCheck) zatím nikam nepoloží – kandidát na opravu planneru.
- Kontrola průchodnosti nevidí výtahy, žebříky ani výstup na střechu; schodiště bere jako průchozí celé.
- Režim Projít je bez kolizí (průchodnost ukazuje analýza, ne fyzika).
- Generování 8 budov trvá v cloudu (2 jádra) ~20 s, na PC zlomek; během úprav se přegeneruje vše.
