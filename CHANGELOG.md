# Změny




## 2026.12.125 (2026-12-19)
- Ladění a QOL (ADR-543–571): kontrola projektu a exportu, výkonový overlay F2, autosave scén, adaptivní efekty, předvolby Potato / Low, save formát 2, kontrolní bod, nepřítel, dotykové ovládání, audio eventy, APGEStylize, APGESceneLoader, dash, wall jump, pohyblivá plošina, nebezpečí a dveře do jiné scény.
- Kvalita 3D pohledů editoru oddělená od hry (ADR-573); obrys v pixelech a fade (ADR-574).
- 2D: paměť sebraných předmětů a save (ADR-575), počítadla v HUD (ADR-576), zamčené dveře (ADR-577), vestavěné sprity předmětů (ADR-578), Command Palette Coin / Key / Locked Door (ADR-579), spánek vzdálených nepřátel (ADR-580), levnější kreslení předmětů (ADR-581), mince v šabloně Platformer (ADR-582).
- Ovládání: prohození kláves při konfliktu, Esc zruší (ADR-583). Ikony z Gemini (ADR-572).

## 2026.12.124 (2026-12-19)
- 2D (ADR-518–537): APGECharacter2D (plošinovka, top-down, Grid, létání, plavání, klik), 9 šablon, uzly parallax / voda / rozhovory / střelba / předměty / životy, Pixel Studio (Make 2D Player, autotile 16 / 47, TileSet s kolizemi a stíny, UI theme, normálové mapy), 8 2D efektů v Embru, hranice kamery, Command Palette.
- Klay Material Layers (ADR-538): vrstvy, chytré materiály, generátory masek, PBR štětec, bake do textur.
- 2D akční animace a eventy (ADR-539), měkké stíny a rozpočet stínů APGELightQuality2D (ADR-540), ladění fyziky F3 APGEDebug2D (ADR-541).
- Grafika z Gemini (ADR-542): ikony 2D uzlů, karty šablon, ikony a náhledy Material Layers, ikony Pixel Studia, náhledy 2D efektů.

## 2026.12.123 (2026-12-18)
- Optimalizace (ADR-517): rychlejší start editoru (ikony z cache, bez opakovaného rozbalování nástrojů), nečinný editor nezatěžuje CPU (textová pole), méně práce za snímek v terénu (přesnější LOD), trávě, porostu, vodě, stínech, zvířatech, dopravě, HUD a inventáři.
- Opravené rozbité znaky v textech (·, ×, –, °, m², ✓), např. „Common · Weapon“ v inventáři.

## 2026.12.122 (2026-12-17)
- Klay: animování kostmi opraveno – přesné plynulé otáčení (bez sčítání a skoků po 22,5°), gizmo podle kosti, bílý kruh pohledu, volné otáčení, bez obrysů ploch v Animate, panel kosti (ADR-516).

## 2026.12.121 (2026-12-17)
- Animace jen vybraných končetin ve vrstvě přes chůzi: Mimikr (části těla), Klay („Body: …“), Lootr (Use animation), APGECharacter.play_layer.
- Story: nový vzhled (břidlice + tyrkys), nové ikony a obrázky questů, zastavení náhledu zvuku.
- Landr: obrys vybrané volby, nová horní lišta, 16 dalších ikon.

## 2026.12.120 (2026-12-17)
- Landr: navazování a odbočky elektrického vedení, Drát k objektu, Replace (i hromadná výměna sloupů), Make building (blok → budova z Brikku), štětec Details, posun posledního objektu šipkami.
- Náhledy materiálů jako 2D čtverec s malou kuličkou.
- Nový vzhled panelu Landru (tmavá břidlice + tyrkys), nové ikony, větší ikony, opravené popisky.

## 2026.12.119
- ADR-510 Landr: nástroj Power line – elektrické sloupy a dráty; vlastní model sloupu s body Wire1, Wire2…; dráty se při posunu sloupů / bodů samy přepočítají (uzel APGEPowerLine).

## 2026.12.118
- ADR-509 Landr: přesnější napojování silnic – jen volné konce, T napojení mimo křižovatky, delší kolmý nájezd, Shift = 15°, Ctrl = bez přichycení, délka a úhel u kurzoru.

## 2026.12.117
- ADR-508 Persona: postavy bez prohnutých zad (menší hýždě, vyplněná bedra).

## 2026.12.116
- ADR-507 Persona: mužské postavy méně „ženské“ (širší ramena a krk, užší pánev a stehna).

## 2026.12.115
- ADR-506 Mimikr: video z boku bez zkřížených / rozkročených nohou (Side video fix), jen vybrané části těla (Body parts), sloučení do existující animace.

## 2026.12.114
- ADR-505 Mimikr: Play animace přímo na modelu v náhledu (výsledek i animace postavy), náhled postavy z Persony se hýbe, postavy bez „pulzování“ (vyhlazená výška pánve, chybné snímky zahozeny); APGECharacter Anim Preview v editoru.

## 2026.12.113
- ADR-504 Mimikr: analýza na pozadí (Stop), víc animací z jednoho videa bez nové analýzy, Find loop pro plynulé cykly chůze / běhu.

## 2026.12.112
- ADR-503 Mimikr: animace se uloží i do hotové scény / .glb postavy, takže ji má i hráč; oprava pádu editoru při zadání jména animace hráči.

## 2026.12.111
- ADR-502 Mimikr: editor po otevření videa nezamrzá (video se načte jednou na pozadí), výběr videa přes okno Windows s náhledy, nedávná videa s náhledy.

## 2026.12.110
- ADR-500 Mimikr – jádro mocapu z videa: MediaPipe BlazePose přes ONNX Runtime přímo v enginu (offline), čtení videa (Windows Media Foundation, nebo složka obrázků), převod pohybu na kostru Persony s vyhlazením, foot lockem a limity kloubů.
- ADR-501 Mimikr – nový nástroj v Tools (Experimental): video s kostrou, výběr úseku, 3D náhled postavy, nastavení, uložení animace do .klay a otevření v Klay.

## 2026.12.109
- ADR-498 Landr: křižovatky se slučují (nová silnice nebo bloky přes existující křižovatku už nedělají rohy přes vozovku); Klay: výřez zóny (dveře, okno) u hrany plochy nebo přes víc ploch se už nezruší.
- ADR-499 Předmět je opravdu v ruce postavy – v první i třetí osobě se zvedne pravá ruka a předmět drží v dlani.

## 2026.12.108
- ADR-483 Hra se spouští v samostatném okně (ne uvnitř editoru).
- ADR-484 Postava z Persony / Klay použitá jako hráč už není otočená obráceně.
- ADR-485, 494, 497 Klay: opravená lišta nástrojů, nové minimalistické ikony.
- ADR-486 Tools: experimentální (beta) nástroje jen v kategorii Experimental.
- ADR-487 Landr: létání kamerou (RMB + WASD) opět funguje.
- ADR-488 První osoba: vidíš své ruce, trup a nohy, kamera neleze do těla.
- ADR-489 Nový uzel APGEAmbientZone – zóny ambientních zvuků s plynulým přechodem.
- ADR-490 Tinkt: guma a štětec na velkém obrázku se už nesekají.
- ADR-491 Landr Blockout – rychlé vyblokování levelu (kostka, zeď, podlaha, rampa, schody, věž, dům).
- ADR-492 Landr: rychlejší sochání terénu na slabších PC.
- ADR-493 Klay: pole Scale; číselná pole už při klikání neskáčou.
- ADR-495 Klay: posun sochy opraven a rychlý.
- ADR-496 Klay: mnohem menší spotřeba paměti historie Zpět u velkých soch.
- ADR-497 Landr: přehlednější ovládání (nápověda k vybranému nástroji, HUD Blockout).

## 2026.12.107
- ADR-475 Nová ikona a logo APGE ve Windows (spodní lišta, exe) i v enginu, nová úvodní obrazovka.
- ADR-476 Persona plynulejší (stavba na pozadí, mezipaměť po dílech textury, náhledy předloh na disku), 10 hlav ze 4 stran, funkční barva pleti, nové okno přidání oblečení.
- ADR-477 Persona: nové vousy (zepředu i z boku), obočí a brýle podle 3D hlavy; sukně se hýbe s nohama, bez prolínání textur.
- ADR-478 Klay: přehlednější UI – nástroje svisle v 3D pohledu, sklopný panel, jeden náhled textury v Paint, štětec na jednom řádku.
- ADR-479–481 Persona: holá hlava bez švů a špičky, čistý krk, celistvá textura hlavy včetně čela.
- ADR-480 Persona: čistá pusa.
- ADR-482 Persona: výraznější oči, barva duhovky.

## 2026.12.106
- ADR-470 Persona: plynulé skinování (klouby se při animaci neroztrhají), vlasy bez zubů; Klay: posun sítí gizmem opraven.
- ADR-471 Persona: doplňky na kostech (batoh, brašna… z Klay / .glb), průvodce vlastním oblečením z fotek, účesy z Klay (předloha Hairstyle), živější obličeje, nové ikony a textury vlasů.
- ADR-472 Postavy z Persony animovatelné v Klay (plynulá deformace v náhledu, Export all, úpravy animací se zachovají).
- ADR-473 Klay: okna a dveře – výřez i na kostce, Inset (I), prohloubení / vystoupení, obrázek jen na vybrané plochy (Fit).
- ADR-474 Rychlejší start editoru (Persona se staví až při otevření, náhledy předloh na disku, mezipaměť textur).

## 2026.12.105
- ADR-465 Landr: bloky čtvrtí se napojí na existující silnice (žádné zdvojené ulice, křižovatky s nimi).
- ADR-466 Persona – nový nástroj: tvůrce low-poly PS1 postav ve stylu MetaHuman (síť a tvary z MakeHuman CC0, předlohy, Blend, značky na obličeji, hlava ze 4 fotek s vousy / obočím / duhovkami / vráskami, vlasy, vlastní textury, animace, Open in Klay, Add to scene).
- ADR-467 Klay: obrázek přetažený na model se posouvá, zvětšuje, roztahuje a otáčí úchyty, pak se vpálí do textury.
- ADR-468 Persona: oblečení ze střihů – barva, vzor (látka) a barva lemů zvlášť; předek, záda, rukávy a boty z vlastních obrázků; vlastní střihy.
- ADR-469 Persona: malování a vkládání obrázků přímo na model (štětec, guma, obrázek); malba je vrstva, která zůstane i po změnách postavy.

## 2026.12.104
- ADR-462 Landr: úprava položených silnic (tah bodů, přidání / smazání bodu, prodloužení, rozdělení, smazání úseku), přichycení a napojování silnic, hotové křižovatky +/T/L/Y, kruhový objezd, živý 3D náhled; opravy rohů a výšky křižovatek.
- ADR-463 Landr: bloky čtvrtí (nástroj Blocks), uzavřené smyčky kolem domů, ostré rohy ulic.
- ADR-464 Landr: přehlednější panel silnic – skupiny nástrojů, karty typů silnic s náhledem, pohled shora na profil, karta Edit roads (Apply type, Reverse, Delete road), nové ikony z Gemini.

## 2026.12.103
- ADR-461 Nimbr: siluety horizontu, země, opar, hvězdy a retro vzhled se ukazují živě v náhledu (dřív až po zapečení).

## 2026.12.102
- ADR-459 Oprava úniku 115 textur při zavření editoru (obrázky karet Landr a Atlass).
- ADR-460 Sky přejmenován na Nimbr a Cutscenes na Scenr – nový vzhled podle návrhů z Gemini: lišta sekcí, galerie předvoleb oblohy s náhledy, Redo, nové ikony, logo a obálky; Scenr s červeným akcentem, transport s popisky.

## 2026.12.101
- ADR-458 Lootr: inventáře se vytvářejí (New inventory s výběrem základního vzhledu), úpravy v Look, víc inventářů v projektu; oprava obrázků stylu Blocky.

## 2026.12.100
- ADR-441 Landr: klik bez nástroje vrací do editoru uzlů.
- ADR-442–444 Landr: modulární silnice, víceproudové silnice, svodidla, mosty, vlastní modely, vypnutí vestavěných.
- ADR-445 Mattr: oprava ukládání upraveného materiálu.
- ADR-446 Klay: rozložení režimu kreslení.
- ADR-447 Brikk: živý 3D náhled při kreslení.
- ADR-448–452 Brikk: kopírování pater, světla, schody L/U, přesné pokládání, textura přes více stěn.
- ADR-453–454 Inventář v enginu (APGEItem, APGEInventory, APGEInventoryUI, APGEHeldItem, APGEItemPickup), 5 stylů.
- ADR-455–457 Nový nástroj Lootr (předměty a inventář) a jeho grafika.

## 2026.12.99
- ADR-429 Story: přesouvání questů tažením.
- ADR-430 Brikk: low-poly modely stylů oken a dveří (obloukové, kruhové okno, arkýř).
- ADR-431 Embr: předlohy blíž náhledům (Shape › Offset).
- ADR-432 Klay: šablony podle náhledů, nová šablona Sculpt.
- ADR-433–437 Terrain editor přejmenován na Landr: nové UI se 7 režimy, pohled shora (M), města, příroda, razítka terénu, pokládání objektů.
- ADR-438 Landr: křižovatky (kříž, T, rohové chodníky, přechody), chodník jen v úsecích.
- ADR-439 Silnice kopírují terén a srovnají ho jen pod vozovkou (bez zanořování).
- ADR-440 Vydání po částech (soubory nad 100 MiB).

## 2026.12.98
- ADR-424 Story: zjednodušené UI – storyboard kapitol, chat dialogů, postavy s portréty, lišta režimů.
- ADR-425 Particles přejmenován na Embr – nový vzhled z Gemini.
- ADR-426 Embr: fotografické textury, vrstvy emitorů se zpožděním, sub-emitory, časová osa, měřič výkonu.
- ADR-427 Embr: 6 nových předloh (Molotov, Flamethrower, Toxic gas, Falling ash, Breaking glass, Smoke grenade).
- ADR-428 Klay Sculpt jako v ZBrush: sochat jde cokoli (i importované modely), nativní jádro, štětce ZBrush, maska, polyskupiny, Sculptris Pro, DynaMesh, symetrie.

## 2026.12.97
- ADR-414 Paint přejmenován na Tinkt (logo, ikona, obálky z Gemini).
- ADR-415 Brikk: nový vzhled (oranžová, ikony s popisky, lišta Snap / Angle / Grid), 16 fotografických materiálů.
- ADR-416 Brikk: ploty, zábradlí, sloupy, trámy, terasa / veranda / balkon.
- ADR-417 Brikk: výška lišty, lišty a pásy na celou místnost, obklad / chair rail / crown.
- ADR-418 Brikk: zchátrání a ruiny (špína, mech, praskliny, rozbitá a zabedněná okna, sutiny).
- ADR-419 Brikk: katalog 21 oken a dveří ve stylech + vlastní modely a Klay.
- ADR-420 Brikk: půdorys 2D s kótami a názvy místností.
- ADR-421 Ikona nových projektů = ikona enginu.
- ADR-422 Materials přejmenován na Mattr. ADR-423 World přejmenován na Atlass – nový vzhled a rozložení.

## 2026.12.59
- ADR-367 Brikk: Sculpt bloky (kvádr, válec, klín, oblouk), tah ploch myší jako Push / Pull, Ctrl+tah = nový blok.
- ADR-368 Landscape moderně (sbalitelné sekce, Recent, zkratky 1–9, tvary štětce, 3D kurzor, předvolby s náhledy);
  Brikk Sculpt bez sekání.
- ADR-369 Vítr ve StandardMaterial3D (sekce Wind: kmen, větve, listy, poryvy z počasí); tráva z karet s texturou,
  atlas druhů, uzel APGEGrassPatch, Scatter s vrstvou trávy.
- ADR-370 Materials: náhledy po snímcích s cache; okno From photo (malé rohy, zoom, lupa, mřížka vzoru, bezešvé
  řezem, vyrovnání světla, náhled dlaždic).
- ADR-371 Materials: náhledy z generátoru editoru, seznam mazání mimo projekt (konec chyb _pending_delete.txt),
  okno From photo se vejde na obrazovku.
- ADR-372 Oprava pádu po exportu z Klay (Landscape náhled po reimportu scény); nový generátor hloubky z fotky.

## 2026.12.53
- ADR-366 Terén: až 28 vlastních vrstev povrchu navíc ke 4 základním (Materials › Terrain layers › Custom layers,
  kreslení v Landscape › Paint › Custom layers, prolnutí podle výšky textur, zapečené Texture2DArray).

## 2026.12.52
- ADR-365 UI Theme: čistší, profesionální vzhled herních komponent (minimalistický AAA) – tenké pruhy života a
  výdrže, sloty inventáře bez rámečků, dialog s linkou akcentu, titulky / nápovědy / kompas bez podkladu se stínem
  textu, větší okraje HUD, cíl questu vlevo nahoře.

## 2026.12.51
- ADR-364 UI Theme kompletní: herní komponenty (progress bary – pruh / dílky / kruh / prstenec, inventář – mřížka /
  seznam / kufr, HUD, dialogy s volbami, titulky, oznámení, nápovědy s ikonami tlačítek Xbox / PS / klávesnice,
  zaměřovač, kompas, ukazatel zásahu, minimapa) s pojmenovanými styly; editor se záložkami Theme / Components /
  Input & access / Library, testovací hodnoty v náhledu, tažení prvků HUD myší; ovládání gamepadem, přístupnost
  (velikost UI a písma, filtr pro barvoslepé, vysoký kontrast), knihovna motivů; Install components = komponenty
  v Add Node.

## 2026.12.50
- ADR-363 Klay: posun rozdělené plochy už neotevře díru u sousedních ploch (vrcholy na hranách se vloží i do sousedů,
  i u starších modelů); Split – Rows (vodorovně) a Columns (svisle) na 2–16 dílů; nástroje sítě v přehledné kartě
  (Edit / Split / Zone).

## 2026.12.49
- ADR-362 Klay: pravé tlačítko na modelu na úvodní obrazovce (otevřít, duplikovat, přejmenovat, ukázat v souborech,
  smazat – volitelně i s exportem .glb); přetažená textura jde na plochu pod kurzorem (dřív se při netrefení
  nanesla jen na vybranou / horní plochu).

## 2026.12.48
- ADR-361: náhled prostředí v liště 3D jde vypnout i se WorldEnvironment ve scéně (schová prostředí scény v editoru);
  Sky – vlastní siluety z obrázku (PNG), opakování dokola; karta World přes celé okno; Cutscenes – „End with: Fade
  to black“ u záběru; Pixel Studio – vybrané pixely podbarvené, průhledné pixely si rovny, tolerance 255 = vše.

## 2026.12.47
- ADR-360 Brikk: přehledný výběr textur (skupiny, hledání, velké náhledy se jmény, materiály z Materials přímo
  a celé – normal, roughness, hloubka); tilování jako v Klay (šířka/výška, posun, otočení, náhodný posun na plochu);
  panel Floors (výška každého patra, všech pater, kopie patra nahoru, odebrání patra); „From model…“ – upravitelná
  budova z modelu z Klay nebo .glb (patra, zdi, podlahy, střecha, vzhled zapečený z modelu); obrázky a nápisy se
  promítají i přes vystouplé římsy, pásy a rohy (Wrap depth).

## 2026.12.46
- ADR-358 Silnice: užší pruh nástrojů v liště 3D pohledu (Apply / Snap / Place / Clear) – Inspector jde zase roztáhnout.
- ADR-359 Terrain editor › Place: ručně nastavená velikost a rotace platí i pro další pokládaný objekt; T = zase náhodně.

## 2026.12.45
- ADR-357 Pixel Studio: pravé tlačítko na spritu (otevřít, duplikovat, přejmenovat, ukázat v souborech, smazat).
  Tools: nová police Experimental pod All Tools – UI Theme, Food Chain, Vehicles.

## 2026.12.44
- ADR-356 Materials: smazání materiálu jde rovnou, bez okna Windows „Folder Access Denied“ (maže se přímo, ne
  přes Koš; zamčené soubory se dosmažou při dalším otevření Materials).

## 2026.12.43
- ADR-355 Klay: opakovaný export upraveného modelu už nehlásí „Unable to write … _albedo.png, file in use“ – textura
  zůstane uvnitř GLB (import „Embed as Uncompressed“), vedle modelu se netvoří PNG.

## 2026.12.42
- ADR-354 Klay: výřez zóny na ploše (Cut zone – obdélník, Cut shape – obkreslený tvar) a Deepen / Raise (okna,
  dveře, římsy s bočními stěnami, kresba zůstane); Tile m s výškou, posunem, libovolným úhlem a náhodným posunem
  na plochu; nový panel textur pod 3D pohledem (kategorie a složky, velké náhledy, celá jména, materiály
  z Materials), v Rig / Animate se sám sklopí.

## 2026.12.41
- ADR-353 Materials – knihovna: pravé tlačítko na materiál (otevřít, duplikovat, přejmenovat, přesunout do kategorie,
  ukázat v souborech, smazat) i na kategorii (přejmenovat, smazat); kategorie = složky; změna kategorie materiál
  přesune; fotky z „From photo…“ se po uložení mažou (materiál si zdroje nese ve své složce).

## 2026.12.40
- ADR-352 Nové UI karty World: styl enginu (jako Klay) – karty, akcentní nadpisy, navigace s ikonami, hlavní
  akce zvýrazněné, Generate world přehledně po kartách.

## 2026.12.39
- ADR-351 Silnice (Terrain editor › Road): skutečný povrch silnice s pruhy, čarami mezi pruhy a směry (styl nebo
  vlastní textura), chodníky s obrubníky, materiály i z Brikku / Materials, modely podél okraje a značení
  (přechod, stopčára, šipky, vlastní textura – „Place Marking“ v 3D pohledu). Předvolby Street, Road, Highway,
  Boulevard, Alley.

## 2026.12.38
- ADR-349 Klay: Export uloží i model .klay; Merge v režimu Face spojí sousední plochy v jedné rovině do jedné;
  textury na štítech a šikmých plochách už nejsou zkroucené; nový režim Tile m – textura se opakuje v metrech
  a plynule navazuje přes hrany sousedních ploch.
- ADR-350 Materials z fotek (Street View, web): vyrovnání světla, Seamless „Smart cut“ (řez spárami místo prolnutí),
  Generate depth – hloubka z fotky (zapne reliéf).

## 2026.12.37
- ADR-348 Generátor světa: létající ostrovy a jeskyně z 3D Perlinova šumu (World › Generate › Floating islands & caves).
  Ostrovy visí nad nejvyšším terénem, jeskynní chodby sledují terén, vstupy jsou šikmé chodby (30°) s dírou v terénu
  (průchozí s Jolt Physics). Ostrovy viditelné do 9 km, jeskyně do 600 m.

## 2026.12.36
- ADR-346 Generátor světa (karta World › Generate): biomy podle pravidel (teplota, vlhkost, výška, sklon) + ruční malba
  biomů do mapy, 11 předvoleb, náhled mapy a 3D náhled, až 48 biomů s vlastními vrstvami a barvou terénu.
- ADR-347 Mraky, déšť a barva vody podle biomu (nad pouští jasno, nad pralesem zataženo a přeháňky); opravy tříd
  povrchu nad 14 a posunu světa u lichého počtu regionů.

## 2026.12.35
- ADR-345 DDGI: sondy ozáření kolem kamery (3 kaskády do ~200 m) aktualizované ray tracingem – odražené světlo
  s více odrazy, bez šumu, i do dálky (irradiance cache). Environment › APGE RT › DDGI (jen GPU s ray tracingem).

## 2026.12.34
- ADR-344 Decaly: Klay – nástroj Decal (razítko obrázku z pohledu, přes hrany ploch); Brikk – Bake into walls / Unbake
  (obrázky a nápisy vpálené do textury zdí); dok Decals – knihovna decalů z obrázků a materiálů, přetažením na povrch.

## 2026.12.33
- ADR-343 Bake Lighting přidá i environment probe (ReflectionProbe přes celou scénu) – odrazy okolí na lesklých površích.

## 2026.12.32
- ADR-342 Materials: interior mapping – falešné 3D místnosti za okny fasád, v noci část oken svítí.

## 2026.12.31
- ADR-341 Materials: sekce „Light & glass“ – podpovrchový rozptyl (kůže, listí, vosk), průsvitnost a refrakce (sklo, led).

## 2026.12.30
- ADR-340 Bake Lighting: tlačítko v liště 3D editoru – sám vytvoří LightmapGI, připraví statické objekty (UV2, GI Static)
  a zapeče odražené světlo; světla zůstávají dynamická (baterka, světla aut fungují).

## 2026.12.29
- ADR-339 Rychlejší načítání: start hry a `change_scene_to_file` načítají textury, sítě, materiály a zvuky scény
  paralelně ve vláknech (~1,5× na 2 jádrech, víc na vícejádrových CPU); vypínač `application/run/apge_parallel_loading`.

## 2026.12.28
- ADR-338 APGE Parallax: Curved Silhouette POM ve StandardMaterial3D (sekce Height: ořez obrysu, zakřivení, stíny
  reliéfu od slunce, hloubka), v nástroji Materials (sekce Relief), Megascans (stíny reliéfu) a terénu (`relief_depth`).

## 2026.12.27
- ADR-337 Megascans: textury ve vnořeném ZIPu (Fab), formáty .dds / .ktx / .hdr, výpis obsahu balíčku v logu.

## 2026.12.26
- ADR-336 Materials (fáze 1): knihovna s vlastními kategoriemi, import textur, narovnání textury z fotky, bezešvé
  textury, normála / drsnost / AO z albeda, barevné úpravy, anti-repeat, makro variace, detail, vrstvy terénu,
  Brikk „From Materials…“, Klay vidí PNG materiálů.

## 2026.12.25
- ADR-335 Megascans: rostliny s víc materiály (kůra / listí) z OBJ, glTF i FBX – vlastní materiál a textury pro každou část.

## 2026.12.24
- ADR-333 Occlusion culling zapnutý výchozím stavem + automatické occludery (i bez LOD), face culling uzavřených sítí
  s oboustranným materiálem; FileSystem ukazuje ZIP / 7z / rar.
- ADR-334 Megascans: import OBJ (textury z .mtl), odhad albeda, ZIP povrchu s pomocnou plochou jako materiál,
  vlastní jméno assetu, ZIP po importu do Koše (volba).

## 2026.12.23
- (interní nasazení ADR-333, vydáno s 2026.12.24)

## 2026.12.22
- ADR-332 Megascans: nová karta přes celé okno – Source (knihovna Bridge / Fab s náhledy, předvolby kvality, import)
  a Project (3D náhled importovaných assetů, Place in scene, Apply to selected, Add to terrain foliage).

## 2026.12.21
- ADR-331 Knihovna Tools: mřížka nástrojů vyplní šířku okna (víc karet na řádek).

## 2026.12.20
- ADR-330 Vozidla: APGEVehicle a APGEVehicleProfile (12 předloh), jízda jako v GTA, nastupování dveřmi, světla, zvuky,
  poškození, AI provoz po silnicích (APGETrafficSpawner), šablona „APGE Vehicle – full code“, Klay › Car, nástroj Vehicles.
- ADR-329 Zvířata (APGEAnimal, 14 předloh, spawn zóny) a nástroj Food Chain.
- ADR-328 UI Theme: vzhled UI hry a 9 hotových obrazovek.

## 2026.12.18
- Particles (nový nástroj, VFX Studio): knihovna 32 hotových efektů, jednoduché moduly a rychlá nastavení, živý náhled
  3D i 2D, PS1/pixel vzhled, vlastní sprite z Pixel Studia; uložení do `res://particles/<název>.tscn`,
  ve hře `APGEParticles.spawn("název", pozice)`.
- Klay: posun gizmem je lineární a přesný (ADR-326, nasazeno už jako 2026.12.17).

## 2026.12.16
- Pixel Studio: levé tlačítko vybírá, Ctrl/Shift + tah přidá další oblast, pravé tlačítko/Alt + tah ubírá
  (obdélník, laso, kouzelná hůlka).
- Pixel Studio: nový sprite Custom nabídne velikost vybrané oblasti (jde přepsat).

## 2026.12.15
- Cutscenes: dráha kamery přímo v nástroji – klíče z volné kamery (K), nahrání letu (R), kreslení průletu
  shora (Draw route); klíče jde tahat v náhledu, na mapě i v sekvenceru.
- Cutscenes: nové UI ve stylu Unreal Sequenceru (Details se sekcemi, transport s časovým kódem, stopy s ikonami, Znovu).

## 2026.12.14
- Cutscenes: volná kamera náhledu létá jako v editoru – drž pravé tlačítko myši, WASD pohyb, Q / E dolů / nahoru,
  Shift 3× rychleji, kolečko při drženém pravém tlačítku mění rychlost. Pravé tlačítko zapne volnou kameru samo.

## 2026.12.13
- APGE Tools: nové obálky nástrojů z ilustrací s logem, názvem a krátkým popisem.

## 2026.12.12
- Brikk: nová budova se uloží do knihovny (`res://buildings`) a objeví se v Landscape › Objects; úpravy se ukládají
  samy a projeví se u všech položených kusů.
- Pokládání objektů: volba **Flatten terrain under object** (+ měkký okraj) srovná terén pod objektem.
- Oprava: Shift / Alt + kolečko už neoddaluje kameru editoru.
- Kamera editoru: Shift při létání je 8× rychlejší.
- APGE Tools: nové obálky všech nástrojů.

## 2026.12.11
- **Vlastní kód hráče a NPC:** bez skriptu fungují stejně jako dosud. Po připojení skriptu (Attach Script) je
  předvybraná šablona **APGE Player – full code** / **APGE NPC – full code** s celou logikou v GDScriptu
  (pohyb, kamera, skok, přelez, plavání, animace, interakce; u NPC cesta, hlídka, bloumání, sledování, rozhovor).
- Nová vlastnost `native_logic` u APGECharacter a APGENPC.

## 2026.12.10
- Klay: **generátor low-poly postav** (Rig › New character…) – člověk, zombie, zvíře na 4 nohách, pták; styl,
  proporce, vlasy, lokty a kolena, obličej, barvy. Postava má rovnou kostru.
- Klay: **kostra** – kost = skupina, kloub = pivot; Auto-rig humanoid z volných dílů, kost z výběru, kosti vidět v pohledu.
- Klay: **režim Animate** – animace s názvy pro NPC (idle, walk, run…), časová osa s klíči, otáčení kostí gizmem
  nebo čísly s automatickým klíčem, přehrávání, zrcadlení pózy (levá ↔ pravá), onion skin.
- Export z Klay s kostrou a animacemi (Skeleton3D + AnimationPlayer v .glb i ve scéně).

## 2026.12.9
- Nová karta **Cutscenes**: cutscény ze záběrů kamery (storyboard) a časové osy – pohyby kamery z pohledu editoru,
  hotové pohyby (přiblížení, objetí, jeřáb, ruční kamera…), dráha (Path3D), zoom a ostření; dialogy, postavy
  (chůze, animace, otočení), zvuk a hudba, stmívání, titulky kapitol, třes, zpomalení, události. Náhled v editoru,
  Play in game (F6), přeskočení podržením Esc a export do videa.
- Story: krok „Watch cutscene“, akce `[cutscene id]`, Trigger zone spustí cutscénu.

## 2026.12.8
- Brikk: **vlastní dveře, okna a schody z Klay** – výběr modelu u nástroje, „New in Klay“ ze šablony, model se
  roztáhne na otvor / schody, otočení, kolize zůstává.
- Klay: šablony **Door, Window, Stairs (Brikk)**.
- Klay: **malování na model** – štětec už nepřetéká na jiné díly, tah bez mezer, guma nedělá díry, nastavení
  detailu textury; nové štětce **Spray, Dither, Shade**, kulatý štětec do 16 px, rovná čára Shift+klik.

## 2026.12.7
- Story: **hudba na pozadí** pro quest, krok (♪), dialog i Trigger zone a akce `[music …]` / `[music stop]`
  ve scénáři. Skladby hrají dokola, plynule se prolínají, po dialogu se vrátí předchozí a ukládají se s hrou.

## 2026.12.6
- Nový uzel **Retro FX** (Add Child Node › APGE › Rendering) pro PS1 / VHS / CRT vzhled: rozpixelování, méně barev
  s ditheringem, CRT obrazovka (zakřivení, řádky, maska), chromatická aberace, film grain, VHS páska s REC overlayem,
  vinětace, zkreslení, rozmazání, bloom a PS1 chvění vrcholů a pokřivené textury. Předvolby PS1, VHS, CRT TV,
  Lo-fi Horror, Found Footage. Náhled i v editoru.
- Nová karta **Sky**: návrh oblohy s objemovými mraky, sluncem, měsícem a hvězdami, mlhou, siluetami hor, lesa
  a města a retro vzhledem – zapečení do jedné textury (levná obloha) a použití ve scéně jedním tlačítkem.

## 2026.12.5
- Nová karta **Story**: lineární příběhy z questů a dialogů. Dialogy jako scénář (text) i graf, volby s podmínkami,
  proměnné, dabing a zvuky, šablony, kontrola chyb, Play from here (F7).
- Nové uzly Story: NPC (model, animace, hlídkování / procházka / následování, navigace), Trigger Zone (zvuky,
  náhodné zvuky, jumpscare, dialog, událost, signál) a Quest Target. Při rozhovoru se NPC zastaví a dívá se na hráče,
  kamera se zamkne na NPC.
- Vzhled dialogů: titulky („Jméno: "text"“), tmavý pruh se strojopisem, panel s portrétem, visual novel, bublina;
  aktuální cíl na obrazovce. Ukládání a načítání postupu.
- Brikk: export budovy (.tscn / .glb), střechy se kreslí na výšce zdí a kliknutím vyplní tvar místnosti (i L a jiné).
- Opraveno: okno s uzly (Scene, Inspector…) zůstávalo schované po přepnutí z nástrojů.

## 2026.12.4
- Multiplayer bez kódu: nové uzly Network Sync, Spawn Point, Spawner, Menu a Events (Add Child Node › APGE › Multiplayer) a přehlednější Project Settings › Multiplayer s rychlým startem a testem ve dvou oknech.
- Editor terénu (Landscape) vždy přes celé okno; tlačítko Nodes / klávesa Tab přepne na strom uzlů a zpět.
- Brikk: opraveny pády při výběru textur, cedulí a dalších voleb.
- Editor zapisuje log (včetně případného pádu) do user://logs/editor.log.

## 2026.12.3
- Nová verze se nabídne hned ve výběru projektů po spuštění enginu: Update Now ji stáhne, nainstaluje a spustí (Later / Skip This Version).

## 2026.12.2
- Pixel Studio: Outline (Shift+O) jako v Aseprite.
- Brikk: různé textury na částech zdi (oblast, pás/sokl/římsa, štětec s prolnutím); grafity, nápisy a cedule;
  střechy libovolného tvaru (sedlová, valbová, polovalbová, pultová, plochá, mansardová, polomansardová, jehlan,
  kužel, kopule, vikýř; nastavení každé hrany; L/T/U půdorysy); místnosti z mnohoúhelníku a kruhu; pohled v plné kvalitě.

## 2026.12.1
- První vydání: instalátor, aktualizace z GitHubu, terén jako Unreal Landscape, pokládání objektů s přichycením
  a sklonem, Megascans jako samostatný nástroj, hra v samostatném okně.
