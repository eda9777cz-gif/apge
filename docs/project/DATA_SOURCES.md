# Zdroje dat

**Oblast:** katastrální území Benešov nad Ploučnicí (RÚIAN KÚ **602451**, obec **562351**) + okraj 300 m.
Obálka (EPSG:5514): E −743 133 … −738 938, N −972 180 … −967 058 (≈ 4,2 × 5,1 km). Zapsáno v `data/processed/world_meta.json`.
**Počátek:** definiční bod náměstí ze ZABAGED – **náměstí Míru** (fid 57456536), E −740 595,60, N −969 896,75; konvergence sítě 7,917°.

| Účel | Zdroj | Přístup | Licence / atribuce | Stav |
|---|---|---|---|---|
| Hranice KÚ, půdorysy budov (+ podlaží, způsob využití) | RÚIAN – vrstvy KatastralniUzemi (7), StavebniObjekt (3) | ArcGIS REST `ags.cuzk.gov.cz/arcgis/rest/services/RUIAN/MapServer` | Otevřená data ČÚZK, „© ČÚZK“ | ✅ staženo (1 761 objektů) |
| Silnice, ulice, cesty, železnice, mosty, vodní toky/plochy, využití půdy, náměstí, zámky | ZABAGED polohopis | ArcGIS REST `ags.cuzk.gov.cz/arcgis/rest/services/ZABAGED_POLOHOPIS/MapServer` | Otevřená data ČÚZK, „© ČÚZK“ | ✅ staženo |
| Terén (holý povrch) | DMR 5G – rastr F32, nativně 2 m (převzorkováno na 1 m) | ImageServer `ags.cuzk.gov.cz/arcgis2/rest/services/dmr5g` | © ČÚZK | ✅ staženo (163,5–540,5 m n. m.) |
| Povrch vč. budov a vegetace | DMP 1G – rastr F32, 2 m | ImageServer `ags.cuzk.gov.cz/arcgis2/rest/services/dmp1g` | © ČÚZK | ✅ staženo |
| (alternativa) DMR 5G / DMP 1G LAZ | ATOM, 12 listů SM5 (Děčín 5-3 … 7-6) | `atom.cuzk.gov.cz` → `openzu.cuzk.gov.cz` | „žádné podmínky neplatí“ | ⏸ server openzu nedostupný; krok `fetch_elevation` připraven |
| OSM (tvary střech, doplňky) | OpenStreetMap | Overpass | ODbL, „© OpenStreetMap contributors“ | ⏸ zatím nepotřeba (ZABAGED pokrývá silnice/vodu/landuse) |
| OSM – koleje a nástupiště stanic | OpenStreetMap | API 0.6 `map` (krok `fetch_infra`) | ODbL | ✅ |
| OSM – hřiště, ovály, dětská hřiště, bazény, areály (landuse) | OpenStreetMap | Overpass (krok `fetch_infra` → `zs_sites_osm.json`) | ODbL | ✅ |
| ZABAGED tunely (74), stanice (58, 121), mosty (73) + DMP 1G/DMR 5G profil | ČÚZK | ArcGIS REST, exportImage | © ČÚZK | ✅ krok `fetch_infra` |

- Kódy způsobu využití: číselník ČÚZK `CE_ZPUSOB_VYUZITI_OBJEKTU` (převzato přes [OSM wiki building:ruian:type](https://wiki.openstreetmap.org/wiki/Key:building:ruian:type); mapování na archetypy v `tools/geo_pipeline/steps/buildings.py`).
- Šířky silnic nejsou v ZABAGED – odhad podle typu (TODO fáze 4: zpřesnit).
- Vše se stahuje automaticky: `python tools/geo_pipeline/build_world.py --config tools/geo_pipeline/config.yaml` (kroky `fetch_cuzk`, `fetch_elevation`).


## Doplněno 2026-11-01
- **Ortofoto ČÚZK** – `ags.cuzk.gov.cz/arcgis1/rest/services/ORTOFOTO/MapServer/export`, EPSG:5514, 0,5 m/px, jen dlaždice 1 km se zástavbou (krok `fetch_orthophoto`). Použití: barva střech, dlažba vs. tráva. © ČÚZK.
- **ZABAGED – dominanty a vybavení** (krok `fetch_landmarks`): vrstvy 24 kříž/sloup, 25 pomník, 26 věž, 27 vodojem, 31 tovární komín, 35 čerpací stanice, 38 hradba, 39 zeď, 43 policie, 44 hasiči, 45 úřad, 46 pošta, 47 škola, 100 věžovitá stavba, 103 zřícenina; z vrstvy 99 atribut `druhbud` (kostel, kaple, škola…) a `jmeno`.
- **RÚIAN – stavební objekt**: `dokonceni` (rok), `druhkonstrukcekod` (význam kódů odvozen z dat území: 10 zděná, 4 panelová, 1/6/62 lehké), `pocetpodlazi`.

## Doplněno 2026-11-03 (Building Studio)
- **RÚIAN – další atributy stavebního objektu a adresní místa** (`tools/building_studio/ruian_extra.py`): stejná
  služba `ags.cuzk.gov.cz/arcgis/rest/services/RUIAN/MapServer` (vrstvy se hledají podle názvu), bez geometrie budov.
  Které atributy jsou ve veřejné službě vyplněné (počet bytů, podlahová plocha, výtah, přípojky, vytápění),
  ukáže `--probe` → `data/processed/ruian_probe.md`. © ČÚZK.
- **Výsledek sondy 2026-11-03** (vzorky 600 m kolem náměstí, Benešov 795 / Děčín 1 287 stavebních objektů; podíl
  vyplněných hodnot Benešov / Děčín): č. domovní 70 / 80 %, `pocetpodlazi` 68 / 54 %, `dokonceni` 73 / 54 %,
  **`pocetbytu` 55 / 44 %**, `vybavenivytahemkod` 70 / 55 %, přípojky plyn/voda/kanalizace a `zpusobvytapenikod`
  ~70 / ~54 %, `zastavenaplocha` 80 / 82 %, `podlahovaplocha` jen 14 / 14 %, `obestavenyprostor` 12 / 14 %,
  `typstavebnihoobjektukod` 100 %. Technické atributy mají prakticky všechny budovy s číslem domovním
  (kůlny a garáže bez č. p. je nemají). Podlahová plocha se proto odhaduje z půdorysu × podlaží (`inferred`).
  Vrstvy služby: 1 `AdresniMisto` (body adres, vazba na budovu polem `stavebniobjekt`, dále ulice, č. orientační,
  PSČ), 2 `StavebnihoObjektuDefinicniBod` (body), 3 `StavebniObjekt` (polygony). `ruian_extra.py --fetch` stáhl
  atributy všech 22 226 budov okresu (`data/processed/ruian_extra/`) i adresní místa (`--fetch --force`).
  Adresní bod leží většinou **uvnitř** budovy (medián 2,6–2,9 m od obrysu, ≤ 1 m jen u 7 % / 32 %) – není to poloha
  vchodu. Použití: počet adres = počet sekcí/vchodů domu (46 budov v centru Děčína má víc adres), název ulice →
  strana vchodu (hrana nejblíž dané ulici).
- **Snímky ulic** (Etapa D, ADR-026): automaticky jen Mapillary (CC-BY-SA 4.0, uvedení autorů v CREDITS) a fotky
  uživatele. Google Street View a Mapy.com se nestahují (podmínky služeb zakazují ukládání a odvozená data).

## Odvozená poloha pro herní světlo (2026-11-04)
`data/definitions/time/benesov_daylight.tres` používá WGS84 převedené ze stávajícího pevného
počátku v world_meta.json: ČÚZK/ZABAGED, náměstí Míru, fid 57456536. Rovnice převodu projektu
(ADR-012); původ i výsledky viz data/definitions/time/README.md. Žádná nová nebo syntetická geodata.
Výpočet geometrického slunečního směru: NOAA Global Monitoring Division,
https://gml.noaa.gov/grad/solcalc/solareqns.PDF. Jde o matematický algoritmus, ne převzatý asset.
