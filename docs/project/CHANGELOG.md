# Changelog

## 2026-11-17 – mraky před terénem, opar, kaluže a lokální počasí

- Nad mraky už není vidět terén skrz ně; vzdálené kopce a budovy mizí ve fyzikálním oparu.
- Kaluže mají mokrý lem, zrcadlící hladinu a kroužky od kapek. Počasí se liší místo od místa a přechází s větrem.

## 2026-11-17 – fyzikální atmosféra Země

- Obloha, slunce, soumrak a opar se počítají z rozptylu světla v atmosféře a reagují na polohu slunce i zákal vzduchu.

## 2026-11-17 – RT GI a odrazy, mraky z 3D šumu, počasí odděleně od denní doby

- RT přidává odražené barevné světlo a odrazy na lesklých a mokrých površích nablízko.
- Mraky jsou kupovité s ostrými okraji, tmavými spodky a prosvětlenými okraji; přibyly mlžné banky a déšť.
- Denní doba a počasí se volí zvlášť. Opraveny chybějící stíny slunce mimo Benešov Z.

## 2026-11-17 – Make Local a časová akumulace RT

- Instanci scény lze ve stromu otevřít v editoru nebo udělat lokální jako v Godotu.
- APGE RT sčítá vzorky přes snímky s reprojekcí a výrazně méně zrní, zejména s jedním paprskem.

## 2026-11-17 – import složek a nativní projekty

- Hub přijme přímo kořen projektu Godotu. Editor APGE importuje i celé složky včetně relativních cest a nastavení importu.

## 2026-11-17 – čistší RT stíny, tráva a vizuální předvolby

- RT filtruje zakrytí a kontaktní stín samostatně a vynechává mesh vykrojených trávových karet.
- APGE atmosféra umí promítat stín spodní vrstvy mraků na neprůhlednou scénu.
- Přibyly čtyři předvolby s ovládáním AgX, HDR záře a odrazů SSR a základní materiály pro mokrý asfalt, lak, chrom a neon.

## 2026-11-17 – měkké kontaktní stíny a paprsky nízkého slunce

- APGE RT vzorkuje velikost disku směrového světla a používá prostorově stabilní stratifikované AO.
- APGE atmosféra nabízí ambient oblohy, SSAO, SSIL a nezávislé ladění slunečních paprsků v objemové mlze a rozptylu v dálkovém oparu.

## 2026-11-17 – RT a dynamické počasí v atmosféře

- APGE RT používá rozlišené buffery při MSAA a kontaktní stíny sledují aktivní směrové světlo.
- APGE atmosféra přidává dynamické počasí a nastavení průhlednosti mraků, velikosti slunce a rozptylu ve volumetrické mlze.

## 2026-11-17 – náhradní kamera a prostorové vrstvy mraků

- Při spuštění 3D scény bez kamery se zobrazí startovní místo. RT přeskočí instance odstraněné během streamování.
- APGE atmosféra má lokálně proměnlivou základnu a vrchol spodního mraku, samostatnou vysokou vrstvu a volbu kupovitých, vrstevnatých nebo bouřkových mraků.
- Vyšší rozlišení a omezení detailu vzdáleného stínování tlumí pruhy a rozmazání. Nastavit lze velikost, nadýchanost, sílu samostínu a počet vzorků pohledu a světla.

## 2026-11-17 – Úvodní obrazovka bez bílých okrajů
- `project.godot`: `boot_splash/bg_color` tmavá (0.07) podle okraje `SplashScreen.png`.

## 2026-11-17 – měření cyklu atmosféry na mapě

- Výkonnostní sonda měří GPU čas na trase s dynamickou atmosférou a umí samostatně nasnímat tři fáze dne ze stejné kamery.

## 2026-11-17 – volitelný cyklus dne a noci

- Modul APGE atmosféra má počáteční hodinu a nastavitelnou rychlost času. Obloha, slunce, mraky a mlha přecházejí mezi dnem, soumrakem a nocí.

## 2026-11-17 – předvolby prostředí

- WorldEnvironment nabízí modul APGE atmosféra s pěti předvolbami, volitelným sluncem a jednotlivými přepisy parametrů oblohy, mraků a obou vrstev mlhy.

## 2026-11-17 – živý náhled WorldEnvironment

- Změny nativních zdrojů prostředí a oblohy jsou v náhledu vidět před uložením.
- Obloha GameDaylight reaguje na mlhu a objemové mraky přebírají odstín slunce.
- Mraky se vykreslují i při pohledu z výšky uvnitř vrstvy a nad ní.
- Pohled 3D lze přepnout na drátěný model.

## 2026-11-17 – čistý svět a jednoduchý hráč

- Uzel Svět už nepřidává prostředí, slunce ani hráče původní hry – ve hře je jen to, co je ve scéně.
- Nový uzel Hráč (jednoduchý) s nastavitelným pohybem a kamerou.
- Editor ukazuje náhledové světlo a oblohu, jen dokud scéna nemá vlastní.

## 2026-11-17 – Ambient Mask Volumes

- WorldEnvironment umí zakrytí oblohy (Ambient Mask Volumes): uličky, kouty a paty zdí jsou přirozeně tmavší,
  blízko kamery podrobně (2 m), v dálce podle terénu.

## 2026-11-17 – editor mapy v rozhraní enginu

- Editor mapy je součástí editoru projektu: jeho menu jsou v hlavní liště, nastavení nástroje a modely v docích.
- Projekty kromě Benešova Z se spouštějí rovnou do své hlavní scény, bez původního hlavního menu a survivalu.

## 2026-11-17 – APGE GI

- WorldEnvironment má novou volbu osvětlení **APGE GI**: zdi a předměty dostávají světlo odražené od země
  (metoda z patentu Take-Two), s kvalitou podle vzdálenosti od kamery.
- Okno „Přegenerovat terén ze seedu“ už není přes celou obrazovku.

## 2026-11-17 – terén ze seedu a rychlejší úpravy terénu

- Nový uzel scény Terén (procedurální): terén z Perlinova a dalších šumů podle seedu, hory, terasy, ostrovy, voda.
- Nový projekt umí terén ze seedu s předvolbami; v editoru mapy jde terén přegenerovat (Svět → Přegenerovat terén ze seedu).
- Úprava terénu štětcem je plynulá – bez záseků během tahu.
- Editor mapy má vzhled editoru Godotu a nové ikony nástrojů.
- Opraveno: po restartu se u scény nezobrazoval strom uzlů.

## 2026-11-17 – ikona APGE a dokumentace enginu

- Hlavní panel a plocha Windows ukazují ikonu APGE a název „APGE“ (vývojová i přenositelná verze).
- Dokumentace popisuje jen engine APGE, dokumenty původní zombie hry byly odstraněny.

## 2026-11-17 – nativní zdroje a cesty uzlů

- Přidán výběr `NodePath` a nativních `Resource` v inspektoru. Dok Soubory umí vytvářet `.tres` a otevírat a ukládat `.tres/.res`.
- Přidány složené hodnoty a typovaná pole, editace vložených podzdrojů, vytvoření zdroje z vlastnosti a Uložit zdroj jako.
- Přidány globální skupiny s popisy v manifestu projektu.

- Nativní výčty a bitové příznaky mají v inspektoru pojmenované volby.

## 2026-11-17 – inspektor APGE

- Sbalitelné sekce, hledání vlastností, hlavička objektu a nativní skupiny vlastností podle tříd Godotu.

## 2026-11-17 – nativní projekty Godotu

- Správce projektů umí otevřít `project.godot` přímo v editoru Godotu.
- Dialog přidávání uzlů ukazuje dědičnost tříd, vyhledávání, oblíbené a naposledy použité typy.

## 2026-11-17 – Godot uzly, import a skupiny

- Nativní uzly a ikony v katalogu. Nativní signály, samostatné doky Signály a Skupiny, přetažení souborů z Průzkumníka a zaměření 2D scény po otevření.

## 2026-11-17 – osové měřítko ve 2D a 3D

- Nástroj R přidává vedle středu samostatné úchyty X/Y ve 2D a X/Y/Z ve 3D.

## 2026-11-17 – práce ve 2D a 3D pohledu

- Přidán výběr více uzlů přímo v pohledu, výběr obdélníkem, skupinové nástroje W/E/R a kolmé 3D pohledy s numerickými zkratkami.

## 2026-11-17 – společné transformace uzlů

- Inspektor umí měnit jednu osu polohy, natočení nebo měřítka současně u více vybraných uzlů.

## 2026-11-17 – doky Soubory a Scéna

- Oblíbené složky, přetažení souboru scény do stromu, přejmenování a přesun scén s opravou datových odkazů.
- Vícenásobný výběr pro přesun, duplikování, mazání a schránku. Vyčištění pohledu při zavření poslední scény.

## 2026-11-17 – samostatné okno hry

- F5 spouští hru vedle editoru, F6 spouští aktuální scénu a F8 ji zastaví. Úvodní obrazovka aplikace používá logo APGE.

## 2026-11-17 – grafika APGE

- Průhledný art ve správci projektů a ikona maskota pro APGE i nové projekty.

## 2026-11-17 – APGE a prázdné projekty

- Engine se jmenuje APGE (Arnie Production Game Engine). Nový prázdný projekt začíná bez scén a otevírá se přímo v editoru.
- Správce projektů zobrazuje dodaný art APGE.
- První spuštění nabídne výběr hlavní scény. Načítání a import projektu používají malé samostatné okno. F1 otevírá příručku v editoru.
- Přidán exportní profil Windows Desktop pro samostatné spuštění APGE.

## 2026-11-17 – srovnávací měření atmosféry

- Výkonnostní sonda umí porovnat stejnou trasu se zapnutou i vypnutou volumetrickou mlhou. Opraveno pořadí nastavení vah při slučování meshů mapových dekorací.

## 2026-11-17 – dynamicky nasvícená mlha

- Počasí řídí blízkou volumetrickou mlhu ve Forward+. Reaguje na světla a stíny a používá omezený dosah a časovou reprojekci.

## 2026-11-17 – měřená trasa otevřeným světem

- Výkonnostní sonda umí přejezd přes hranice chunků s měřením snímků a front streamingu.

## 2026-11-17 – plán otevřeného světa

- Přidán plán funkcí APGE inspirovaný veřejnými materiály Rockstaru. Benchmark streamingu budov měří první dostupnou dávku i při dokončení workeru mezi dvěma snímky.

## 2026-11-17 – Soubory jako v Godotu

- Dok Soubory ukazuje celou složku projektu jako FileSystem v Godotu (res://, složky, ikony, filtr, cesta).

## 2026-11-17 – vzhled jako Godot

- Editor projektu, hub, mapa a načítací okna mají barvy editoru Godotu 4 (modrošedé plochy, modré zvýraznění).

## 2026-11-17 – opravy stromu scény

- Přejmenování nebo přesun uzlu už nerozbije připojené signály ani odkazy na uzly v exportech skriptů.

## 2026-11-17 – strom scény jako v Godotu

- **Pravé tlačítko na uzel** – přidat, instance, přejmenovat (F2), změnit typ, připojit skript, kopírovat/vložit,
  uložit větev jako scénu, udělat kořenem, skrýt, smazat.
- **Vytvořit nový uzel** (Ctrl+A) s hledáním, **oko** viditelnosti a **filtr** uzlů nad stromem.

## 2026-11-17 – 2D editor, UI a načítací okna

- **Obrazovka 2D** jako v Godotu: rozhraní (tlačítka, texty, panely, ukazatele, posuvníky, pole, mřížky,
  minimapa) s kotvami a 2D herní uzly (sprite, tvary, kolize, oblasti, postava s ovládáním, kamera, světlo, zvuk).
- **Dlaždicová mapa** s paletou – kreslení myší.
- **Plán světa**: scéna se Světem v pohledu 2D ukazuje mapu projektu shora; **minimapa** do HUD.
- Skripty ovládají UI přes signály (pressed…) a `ui_show` – v C, GDScriptu i vizuálně.
- **Načítací okna** při otevírání projektu, scén, mapy a spouštění hry.

## 2026-11-17 – editor jako v Godotu, signály a vstupy

- **Nové rozložení editoru jako v Godotu:** nahoře menu a přepínač 3D / Skript / Vizuální skript, vlevo strom scény
  a soubory, vpravo Inspektor a Uzel, dole Výstup, záložky otevřených scén.
- **Uzel Svět:** přidáním do scény se 3D pohled změní na editor mapy celého světa – nástroje mapy jsou jen tam.
- **Signály a skupiny** uzlů (dok Uzel), **Mapa vstupů** a **Autoloady** v Projekt → Nastavení projektu;
  funguje v C, GDScriptu i vizuálních skriptech.

## 2026-11-16 – GDScript v enginu

- **Skripty v GDScriptu** vedle C a vizuálních: globální skripty, skripty uzlů scén (jako v Godotu, s `@export`
  v inspektoru) a vlastní typy resources. API enginu je ve třídě `Studio` – stejné funkce jako v C.
- Editor skriptů umí GDScript: zvýraznění, doplňování, chyby s čísly řádků při psaní.
- **Kód enginu** jde ve vývojové verzi upravovat přímo v editoru (Skripty → Kód enginu) a restartovat.

## 2026-11-16 – scény a resources

- **Scény jako v Godotu** (záložka Scény): strom uzlů – modely, tvary, světla, zvuky, texty, kolize, interakce,
  spouště, značky a vložené scény; 3D náhled s výběrem a posunem myší, inspektor.
- **Skript na uzlu** (C i vizuální): dostane `self`, reaguje na připravení, každý snímek, použití, vstup do spouště
  a zprávy od jiných uzlů; hodnoty `export` proměnných se nastavují v inspektoru.
- **Resources**: vlastní datové typy z `resource struct` v C, soubory upravitelné v inspektoru, ve skriptu
  `load_resource`; vestavěný Materiál s náhledem.
- Scény se pokládají v editoru mapy (kategorie Scény) a ve hře ožijí se skripty.

## 2026-11-16 – editor projektu, skripty v C a příručka enginu

- **Editor projektu**: mapa, interiéry, prefaby, skripty a nastavení projektu v jednom okně se záložkami; z něj
  rovnou ▶ Spustit hru a zpět.
- **Skripty v C** (Studio C): pravidla hry, události, chování objektů, HUD a generování obsahu po chuncích; editor
  s nápovědou API a kontrolou chyb při psaní. Chyba ve skriptu hru neshodí.
- **Vizuální skriptování**: graf uzlů nad stejným API, překládá se do C.
- **Prefaby**: vlastní objekty (model, světlo, interakce, skript) pokládané v editoru mapy.
- **Dokumentace enginu**: `docs/ENGINE.md` – příručka celého enginu; reference všech skriptů a API.

## 2026-11-16 – hub projektů

- **Hub projektů** (první obrazovka): zakládání nových her (prázdný svět nebo reálné území z dat ČÚZK), otevírání
  existujících projektů, spuštění hry, editoru mapy a Interiérového studia v projektu, generování území.
- Ukázková data jsou teď samostatný datový projekt (`projects/benesov_z/`); engine je společný pro všechny projekty.

## 2026-11-16 – Interiérové studio

- **Interiérové studio** (hlavní menu, v editoru mapy F7): úprava pravidel interiérů přímo ve hře s náhledy osmi
  skutečných budov ve 2D i 3D; ukáže, do kterých místností se hráč nedostane a které skříně jsou mimo dosah.
  Nové varianty nábytku, témat, příběhů i typologií domů; ukládá se jako mod do vrstvy úprav mapy.

## 2026-11-16 – editor mapy: silnice a mosty

- **Silnice a mosty** (nástroj −): kreslení nových silnic a cest, mosty s rovnou mostovkou a zábradlím, posun
  existujících silnic a mostů, úprava průběhu (body), odebrání. Upravený chunk silnic se postaví hned.

## 2026-11-16 – editor mapy: úprava terénu, řeky

- **Úprava terénu** (nástroj 9): zvednout / snížit, vyrovnat na výšku (Shift+klik převezme výšku), vyhladit, vrátit
  původní; terén i kolize se mění během tahu, tráva a stromy se usadí po něm.
- **Řeky a vodní plochy** (nástroj 0): kreslení řeky osou se šířkou, nové jezírko/rybník obrysem, úprava obrysu
  existující vody (tažení, přidání, smazání vrcholů), odebrání vody, volitelné vykopání koryta.
- Oprava: vodní vrstva se po znovunačtení nevykreslila (vypnutý _process).

## 2026-11-16 – editor mapy: malování povrchu, posun budov

- **Malování povrchu** (nástroj 7): 15 povrchů (tráva, louka, les, pole, asfalt, štěrk, dlažba, bahno…), rozvlněný
  okraj, kapátko, „nahrazovat jen“, krok zpět; podle povrchu se mění i tráva a stromy parků.
- **Posun a otočení budov** (nástroj 8), budova se vygeneruje znovu na novém místě i s interiérem.
- **Převzetí** procedurálních lamp, laviček, košů a dalších předmětů do editoru kliknutím (pak jdou posouvat).
- Oprava: objekty s počátkem modelu mimo geometrii ležely daleko od kurzoru; gizmo je ve středu modelu.

## 2026-11-16 – editor mapy (Etapa 1, ADR-116)

- **Editor mapy** (`editor/map_editor.tscn`, hlavní menu → Editor mapy, v exportu `-- --map-editor`): stejný
  procedurální svět jako hra, kamera editoru (let s pravým tlačítkem, přiblížení k bodu, posun, kroužení),
  tmavé profesionální rozhraní (menu, lišta nástrojů, prohlížeč modelů s náhledy, vlastnosti, historie,
  stavová lišta se souřadnicemi i S-JTSK a ID budovy pod kurzorem).
- **Nástroje** (modulární, `data/definitions/map_editor/tools.json`): Výběr s gizmem (posun/otáčení/měřítko,
  tažení po povrchu, obdélník, kopírování, duplikace), Pokládání, Štětec objektů (více modelů, hustota,
  rozestup, náhodné otočení a měřítko, mazání), **Ploty a ohraničení** (lomená čára / uzavřený obrys, díly
  natažené na délku úseku, sloupky v lomech, kopírování terénu), Odebrání procedurálních stromů, lamp, aut,
  laviček, plotů… a celých budov (vratné), Loot budov (vyrabováno, jiná tabulka, násobek, vlastní předměty).
- **Přichytávání**: na objekty pod sebou (střechy, nábytek, další objekty) nebo jen na terén, podle sklonu,
  mřížka, krok otáčení. Krok zpět / znovu pro všechny změny.
- **Modely**: import vlastních GLB/GLTF (tlačítko + Import, menu, přetažení souboru do okna), úprava měřítka,
  natočení, počátku, povrchu kroků a kolize (kvádr, konvexní obal, přesná síť, vlastní kvádry, bez kolize).
- **Vrstvy a mody**: úpravy v `data/edits/<vrstva>/`, export vrstvy jako ZIP modu (do `data/packs/`), import modu.
- **Rozšíření mapy**: dialog spustí geo pipeline (`run_region.bat`) pro další okres / kraj / regiony.
- Hra: `EditStreamer` v `benesov_preview.tscn`, odebrání v PropStreamer/VegetationStreamer/BuildingStreamer,
  loot `LootGenerator.generate_edited`, vypínač `WorldConfig.System.MAP_EDITS`, stav `GameState.EDITOR`.
- Testy `tests/tools/map_editor_tests.tscn` (41/0), snímky `tests/tools/map_editor_preview.tscn`.

## 2026-11-16 – nové modely pro ulice, parky a hřiště

- **Lavičky**: nový model parkové lavičky s opěradlem (dřív model ze zastávky, který vypadal jako stůl) – platí
  pro všechny lavičky na mapě.
- **Parky**: model parkové lampy (nižší, 3,3 m) místo silniční, piknikové stoly kus od cest.
- **Hřiště**: vahadlové houpadlo jako model (z dodané sady Playground).
- **Odpadky**: pytle (černé, modré, bílé, hromádky), rozsypaný odpad, přetékající popelnice a hromady odpadu
  u kontejnerů, plechové popelnice na chodnících.
- **Cesty a břehy**: ležící kmeny a pařezy jsou teď modely (dřív se vůbec nevykreslily – v katalogu přírody
  neměly model), u vody stohy pneumatik a sudy.
- Zdroje: sbírka uživatele ZomboidLikeAssety (URBAN, PSXGasStationStarterPack, PSX_AssetsPack2, Playground)
  a CC0 z opengameart.org (park-furniture, stump, lowpoly-wooden-log). Textury zmenšené na 256 px.
  Kolotoč a pružinová houpadla zůstávají procedurální (vhodný volný model se nenašel).

## 2026-11-16 – parky a dětská hřiště

- **Víc stromů v parcích**: parky se za hry dosazují vzrostlými stromy (9–19 m, převážně listnáče) – skupiny
  stromů a volné trávníky, stromořadí těsně podél parkových cest. Park se pozná podle mapy využití i podle
  mlatových cest (parky z OSM v mapě využití nejsou, proto dřív zůstávaly holé). Stromy nerostou na cestách,
  silnicích, hřištích, u laviček a lamp ani v budovách. Stromy z dat se v parku už nezmenšují jako v zástavbě.
- **Vzhled parků**: skupiny keřů kus od cest, trsy květin a vysoké trávy u okrajů cest, spadané listí a drobné
  smetí na cestách.
- **Dětská hřiště**: pod prvky pryžové dopadové plochy, navíc houpadlo (vahadlo), pružinová houpadla, kolotoč,
  dvě lavičky čelem ke hřišti a koš; tráva už hřiště a záhony nezarůstá.
- Vegetace, tráva a obsah ulic čekají po startu (nejdéle 25 s) na data předmětů a silnic regionu, aby stromy
  a tráva nevznikly dřív, než je známo, kde jsou cesty a hřiště.

## 2026-11-16 – střechy budov a chyby z debuggeru

- **Obří štíty a jehlany pryč**: části střech z dat měly často hřeben napříč dlouhou budovou (rozpětí až 41 m →
  štít vysoký 15 m). Hřeben se teď otáčí podél delší strany a výška střechy má strop podle výšky zdí
  (3,4–7 m, historické domy o čtvrtinu víc, kostely bez stropu). V Benešově se to týkalo asi 200 částí střech.
- **Nové typy střech**: polovalbová, mansardová (široké a historické domy místo placaté nebo přerostlé střechy)
  a pultová (garáže, kůlny, drobné stavby); výběr je deterministický podle ID domu, doby a typu.
- **Části střechy sedí na domě**: obdélník části se dotáhne k obrysu půdorysu (dřív zbývaly pruhy zdi s plochým
  vrškem vedle šikmé střechy); přesah střechy se nedělá do sousední části ani přes sdílenou zeď řadového domu
  a valba u sdílené zdi končí štítem.
- Stejný strop výšky platí i pro domy bez částí střechy. Ruční úpravy střech (studio) se nemění.
- **Chyby z debuggeru**: `water_layer.gd` – vodní plocha, kterou nejde triangulovat, už nevytváří neplatnou síť
  pro mapu; dveře a okna – obnova stavu po odstranění ze scény (`!is_inside_tree()`), cíl pro zavření (Area3D)
  vzniká až u otevřených dveří/oken a limit těles Joltu je 32768 (dřív 10240 přetékal).
- Testy `tests/tools/roof_tests.tscn` (325 kontrol).

## 2026-11-15 – řeky: vyšší hladina, živá voda, koryto a břehy

- **Hladina výš**: dřív ležela až 3 m pod břehy (koryto vypadalo suché, voda jen úzký pruh). Nově se za hry
  dopočítá z výšky břehů – asi 35 cm pod nižším břehem v okolí, napříč řekou stejně, nejvýš o 2,5 m nad původní.
  Řeka tak vyplní celé koryto a vede souvisle pod mosty (mostovky jsou 3–6 m nad hladinou).
- **Nový shader vody**: proud unáší dvě prolínané vrstvy vlnek (rychleji uprostřed, pomaleji u břehu), vítr čeří
  hladinu, za deště kroužky od kapek, lom dna u břehu, barva podle hloubky, pěna u břehů a proužky pěny v proudu,
  jemné vlnění samotné sítě. Oprava: v rendereru Compatibility (OpenGL) vycházela hloubka vody nulová a hladina
  byla skoro neviditelná.
- **Koryto a břehy**: dno řeky má vlastní texturu (bahno, štěrk, oblázky, řasy) místo jednolité hlíny; po obvodu
  vody je pás mokrého bahna přecházející do suchého štěrku. Na styku dvou vodních ploch (řeka je z více dílů)
  se břeh nekreslí a hladiny na sebe navazují.
- Voda se připravuje postupně od středu mapy (první plochy do ~3 s, dřív by nová příprava trvala desítky sekund
  najednou); hladina je rozdělená do bloků 256 m. Hráč je „ve vodě“ i na dně pod hladinou.
- Testy `tests/tools/water_tests.tscn` (15 kontrol; `-- --map` vypíše čas přípravy a počty trojúhelníků).

## 2026-11-15 – obsah ulic, cest a břehů jako na Ústecku

- **Zaparkovaná auta** podél ulic s chodníkem: napůl na obrubníku, většinou na jedné straně, jízdní pruh zůstává
  volný (dřív auta z dat stála ve vozovce, a proto byla vypnutá). Mají kolize, lak i interakce jako ostatní auta;
  vidět jsou do 260 m. Pod některými olejová skvrna.
- **Ulice**: poklopy kanálů, dešťové vpusti u obrubníku, záplaty a praskliny asfaltu, nános prachu a listí u
  obrubníku, pruhy po výkopech a vyměněné dlaždice na chodníku, plevel u obrubníků i u plotů, drobné odpadky,
  pytle a krabice, hnízda kontejnerů na tříděný odpad (žlutý, modrý, zelený, černý).
- **Silnice mimo obec**: bílé směrové sloupky s černým pruhem po 50 m, tráva v krajnici.
- **Polní a lesní cesty**: travnatý pruh mezi kolejemi, louže a bláto v kolejích, kameny, větve, pařezy, skládky
  klád u cesty. Pěšiny: tráva, kameny a dřevo podél okraje.
- **Potoky a řeky**: kameny na břehu i v korytě, rákosí a vysoká tráva, keře kus od vody, rozbahněný a štěrkový
  lem, naplavené dřevo, padlé kmeny přes potok a do vody, pneumatiky a pytle s odpadky.
- Vše se počítá ve vlákně z linií silnic a vodních ploch chunku (`SceneryScatter`), kreslí se MultiMeshem na model
  a jednou sítí obtisků na chunk, bez stínů, drobnosti do 90 m a větší kusy do 220 m.
- Náhled bez mapy: `tests/tools/scenery_preview.tscn -- --out DIR`; `perf_probe` umí volnou kameru (`--cam`).

## 2026-11-15 – PSX styl: stromy z karet, ostré stíny, kratší dohled detailů

- **Stromy zblízka jsou PSX karty**: tři zkřížené plochy s 2D pohledem stromu (6 trojúhelníků) místo modelů
  se 2–6 tisíci trojúhelníky (`tree_lod.tres` → `psx_card_trees`, vypnutím se vrátí modely). Pohledy stromů jsou
  znovu upečené a oříznuté na strom (dřív zabíral strom jen zlomek textury 128×256; teď výška 256 px).
  V lese 4,54 M → 1,13 M trojúhelníků za snímek (původně 6,05 M).
- **Stíny s ostrou hranou** (bez filtrování) při zapnuté PS1 grafice.
- Detaily fasád (rámy oken, římsy) do 70 m (dřív 150 m), interiér za okny do 35 m (dřív 50 m).
- Ladicí panel Výkon ukazuje čas skriptů, fyziky, přípravy snímku na CPU a vykreslení na GPU – podle toho se pozná,
  jestli hru brzdí procesor, nebo grafická karta.

## 2026-11-15 – dohled až 10 km podle počasí, méně trojúhelníků ve městě

- **Dohled** (nastavení „Dohled“ 1–10 km, výchozí 6 km): za blízkým okruhem 3 chunků kreslí terén
  `TerrainFarField` – bloky 2 048 m s krokem 16/32/64 m místo tisíců chunků (výšky se čtou po řádcích přímo
  z balíků). Les v dálce má zvednuté tmavé koruny (dřív holá zem za 900 m). Hmoty budov se načítají do dohledu.
- **Počasí řídí dohlednost**: opar z vlhkosti (40 → 12 km), déšť (~2,5 km), sněžení (~900 m), mlha (stovky m).
  Z hustoty mlhy plyne dohled (`ViewDistance`): co je za mlhou, se nenačítá ani nekreslí; vzdálená rovina
  kamery se posouvá s ním.
- **Město** (měřeno na náměstí, stejný pohled): 7,13 M → 2,60 M trojúhelníků za snímek, 1 791 → 1 577 draw calls.
  - terén: plné rozlišení jen u chunků do 60 m od hráče (dřív 3×3), terén nevrhá stín; 460 → 61 sítí;
  - stíny: kvalita stínů konečně platí (0 = 1 kaskáda, 1 = 2, 2 = 4; výchozí 2 místo 4) a nastavení dosahu
    stínů se aplikuje na světla scény (dřív se při startu minulo);
  - drobné předměty ulic (sloupky plotů…) do 170 m a bez stínu, silnice a pražce bez stínu;
  - nábytek je vidět do 9 m od obrysu domu (dřív 35 m od středu – ve velké hale navíc mizel).
- Les (jiné místo): 6,05 M → 4,54 M. Nástroj `tests/tools/perf_probe.tscn` vypíše rozpad podle větví scény.

## 2026-11-14 – interiéry: tvary místností, rozmístění nábytku, 3× rychlejší generování; opravy chyb z editoru

- **Předimenzované místnosti** se po rozvržení dělí (`InteriorPlanner._refine_rooms`): koupelna nad 9 m², WC nad
  3 m², ložnice/pokoj nad 22 m², kuchyň nad 19 m², obývák nad 36 m². Řez míjí okna, kus u předsíně si drží dveře;
  zbytek je pokoj (s oknem) nebo komora. Koupelna, kterou nejde rozdělit, si vymění typ s malou místností.
- **Výběžky půdorysu** mimo hlavní obdélník (křídla, přístavky) už nejsou prázdná plocha bez příček: od 5 m²
  vlastní místnost, menší výklenek rozšíří sousední pokoj; vchod do výběžku = zádveří.
- **Rodinné domy**: přízemí má vždy obývák, kuchyň a koupelnu, patra ložnice, jeden pokoj bývá pracovna.
- **Dveře**: nejdřív z předsíní a chodeb, pak přes pokoje (raději obývák), přes koupelnu/komoru jen nouzově;
  dveře nevedou do úzkých zbytků po ořezu. Průchozí ložnice je pokoj. Úzká „kuchyň“ (< 1,75 m) se přehodí.
- **Jednoduchý plán** (členité domy, úřady): místnosti navíc už nejsou samé sklady (kancelářská budova měla 280
  skladů); obytné domy dostávají typy podle velikosti a oken (koupelna nejmenší, obývák největší).
- **Nábytek**: počty kusů ve skladech, halách, půdách, kůlnách a kancelářích rostou s plochou; sklady od 80 m²
  mají řady regálů s uličkami; kusy haly v členitém půdorysu už nejsou bez typu a prázdné.
- **Výkon**: kontrola průchodnosti (`WalkCheck`) je přírůstková – generování 200 budov 111 s → 39 s
  (rozmístění nábytku bylo 83 % času).
- **Chyby z editoru**: `video/max_fps` přijme float z posuvníku; odstraněny neexistující globální parametry
  shaderů v PS1 post-processu; kolize kmenů = jedno těleso na chunk (docházel limit 10 240 těles Jolt);
  `_refresh_focus_actions` už nepřiřazuje netypované pole.
- Audit 200 budov: koupelny > 10 m² 76 → 36, ložnice > 26 m² 15 → 3, úzké obytné místnosti 23 → 10,
  velké prázdné místnosti 89 → 71; plánovač uspěl u stejného počtu domů.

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

## 2026-11-08 – oprava vzdálených zástupných domů
- Krabice mizí ihned po načtení konkrétního domu, ne až po dokončení celého chunku. Jeden MultiMesh na chunk zachovává nízký počet draw callů; při unloadu detailu se krabice vrací.

## 2026-11-08 – HLOD domů, noční okna a lampy, lavičky na terénu, bez květináčů (ADR-094)

- Vzdálené domy (nad 200 m) zastoupí sloučený HLOD po buňkách 64 m (jeden objekt a ≤ 7 povrchů na buňku); test: 873 → 716 draw callů. Interiér se kreslí do 50 m, nábytek do 35 m.
- V noci svítí náhodná okna (večer víc, v noci méně, ráno zase víc; 30 % domů tmavých) – i na HLOD, takže město je vidět zdálky. Jen s elektřinou (InteriorLight.power_on).
- Lampy v noci svítí: záře hlav zdálky, skutečné světlo u 14 nejbližších. Ve dne a při výpadku proudu zhasnuté.
- Lavičky se po načtení terénu usadí na zem (žádné visení), natočí sedákem k silnici a posunou z obrubníku.
- Odstraněny květináče (kvádr s fialovou kopulí) z ulic.
- Ověřeno: LSP 0 chyb/warningů, check_scripts, kompilace shaderů, render dne a noci (okna, záře lamp), 115 laviček usazených.
- Další krok: ve hře zkontrolovat noc v Benešově (počet rozsvícených oken, jas lamp) a přechod dům ↔ HLOD na 150–200 m; zjednodušit geometrii HLOD (méně trojúhelníků).

## 2026-11-08 – obloha, optika, voda a dohled
- Adaptace jasu, screen-space paprsky/odlesky, rotační motion blur, stíny mraků a dálkový opar; také pro free kameru.
- NASA textury Měsíce/hvězd, větší kotouče Měsíce a Slunce, sluneční halo.
- Proud podle skutečných os toků, stojaté plochy s vlněním, pěna/hloubkové zbarvení vody; kaluže a vysychání po dešti v materiálech.
- Samostatný dohled terénu ~4 km s hrubým LOD, vzdálené sloučené kvádry domů a noční okna navázaná na elektřinu.

## 2026-11-07 – oblačnost a DOF
- Prostorový šum mraků, větší nepravidelné celky, proměnlivé lokální pokrytí a spojitý posun větrem bez modulo skoků.
- Slabší základní DOF i rozmazání špatného zraku; konfigurace zůstává autorská.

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


Formát: `YYYY-MM-DD – fáze – co a proč`. Nejnovější nahoře.

## 2026-11-07 – zahrady, vchody, balkony, garáže, zimní zahrady a roubenky (ADR-087)
- Zahrady u rodinných domů a vil (nový `YardStreamer`, nic se nepřepočítává v pipeline): kůlny dřevěné
  i plechové, záhony (vyvýšené i v zemi), skleníky, kompost, dříví pod stříškou, sušák na prádlo (občas
  s prádlem), sudy na dešťovou vodu u rohu domu a IBC nádrže, ohniště s lavicemi, gril, zahradní stůl
  se židlemi, psí bouda. Domácnost s dětmi má pískoviště, houpačku a skluzavku a v domě dětský pokojík.
- Před domem chodníček z dlaždic ke dveřím, u ulice plot (laťkový, pletivo nebo podezdívka s výplní)
  s pootevřenou brankou a schránkou; část domů má garáž vedle domu s vjezdem a vraty v plotě.
- Vchody: u domů stříška na konzolách, lampa, číslo popisné a zvonek; u bytových domů betonová markýza
  a panel zvonků. Dveře už nevedou do úzkého výstupku (zádveří 0,5 m).
- Garáže z RÚIAN mají výklopná vrata s brankou, řadové garáže vrata u každého boxu.
- Část dvoupodlažních rodinných domů má balkon na zahradní straně (prosvětlené zábradlí), část zimní zahradu.
- Venkovské domy postavené do roku 1920 jsou zčásti roubenky (trámy s bílými spárami, tmavá nároží, okenice).

## 2026-11-07 – plánování podlaží u členitých půdorysů (ADR-086)
- Místnosti už nepřesahují do zářezů půdorysu (L, výstupky, zúžené části): obdélník se ořízne na části uvnitř,
  malý zbytek se připojí k sousední místnosti bytu; úzké pruhy pod 1,1 m nejsou místnosti.
- Patro malého domku, kam se nevejde schodiště, je uzavřené (bez místností a nábytku, kam se nedá dojít).
- Otevřený spoj dvou místností bez příčky má volný průchod 1,1 m (nábytek ho nezatarasí).
- Podlaha bez děr u šikmých hran půdorysu (záložní triangulace).
- Dveře nevedou do prázdna (do odříznutého pruhu bez místnosti); prodejna, chodby a haly se nedělí na kusy.
- Audit 354 budov: nedosažitelné místnosti 76 → 13, kontejnery 245 → 37, dveře 89 → 12, díry 1,97 → 1,8 m².

## 2026-11-06 – služebny policie a hasičů, dveře mimo schodiště (ADR-085)
- Policejní služebna: podatelna u vchodu (přepážka, lavice, nástěnky), nejvýš 4 cely v přízemí (jinak aspoň
  jedna z nejmenší kanceláře bez oken), výslechovna, zbrojnice (vnitřní místnost: skříňky, regál, bedny), šatna.
- Hasičská zbrojnice: garáž pro vozy, šatna, sklad výstroje (hasicí přístroje, kanystry, kbelíky), v patře
  ložnice směny s palandami a kuchyňka.
- Dveře z místnosti do schodišťové haly už neústí na rameno schodiště (místnost se připojí přes podestu nebo
  souseda); kotelna v přízemí jen jako neprůchozí místnost.
- Nástroje: `plan_audit` umí `--at X,Z`, `--archetype` a `--as` (vynucený archetyp), `interior_view` umí `--as`.

## 2026-11-06 – průběžné budovy a priority při rychlém pohybu

- Worker předává jednotlivé hotové domy průběžně místo čekání na celý chunk. Hlavní fronta upřednostňuje blízké půdorysy a změny směru; generování vzdálených opuštěných chunků se kooperativně ruší.
- Společná StreamPriority řídí terén, budovy, silnice, stromy a props podle skutečné rychlosti cíle, včetně noclipu. Aktuální chunk má přednost, rozsah světa se nezvětšuje. Zastaralé hotové výsledky se neinstanciují.
- Props nečekají na načítání nesouvisejícího sousedního regionu. Obálky půdorysů zrychlují lokální kontroly budov a opravují okluzi/fyziku u rozlehlých domů.
- Centrální reálný chunk (105 budov): první geometrie 97 ms, celý chunk 17 857 ms. Původní kód by čekal na celek. Celkový čas generace a FPS na hlavní mapě se tímto měřením neprohlašují za zrychlené.
- Nová diagnostika fronty budov v logu `[STREAM]`. Celkový audit, zbývající úzká místa a postup průjezdu: PERF_AUDIT_2026-11-06.md.
- Další krok: ověřit stejnou rychlou trasu na hlavní mapě s logem CPU/GPU a frontami; pak rozdělit vzdálené obaly/interiéry a řešit HLOD/merge podle naměřených draw calls.

## 2026-11-06 – benzinky z modelů, hospody a restaurace (ADR-084)
- Čerpací stanice (landmark `fuel_station` z OSM) mají místo krabic ostrůvky se žlutými sloupky a stojany
  z PSX Gas Station Starter Packu (2 řady × 2), u stříšky automat na nápoje, telefonní automat, koše,
  pneumatiky a sud; stříška a totem zůstávají procedurální. Modely mají PS1 materiál a kolizní kvádr.
- Hospoda: výčep zády ke zdi naproti vchodu (u okna nízký pult), před ním barové stoličky; restaurace: pult.
  Stoly v pravidelné mřížce se židlemi čelem ke stolu na delších stranách (občas chybí / odsunutá),
  u vchodu a před výčepem volný pruh.

## 2026-11-06 – supermarkety a prodejny, rekvizity z benzinky (ADR-083)
- Supermarket má prodejnu a vzadu zázemí (sklad, kancelář, WC). V prodejně řada pokladen u vchodu a uličky
  oboustranných regálů kolmo na vchodovou zeď (i v potravinách, drogerii, železářství a trafice nad 40 m²).
- Nové rekvizity z PSX Gas Station Starter Pack: automat na nápoje, mraznička na led, sud, pneumatiky, kanystry,
  velký koš, telefonní automat (obchody, hospody, garáže, dílny, sklady, kotelny).

## 2026-11-06 – původní trsy vykreslené shaderovými kartami

- GrassStreamer znovu neinstancuje plný importovaný model. Trsy zůstávají vizuálně podle psx-plants_v1.0/grass_01_small: dva skutečně vyrenderované pohledy v průhledném atlasu na dvou zkřížených kartách.
- Každý trs má čtyři trojúhelníky místo 30 (−86,7 %). Alpha scissor bez průhledného blendování, bez stínů, levný vítr a geometrické zmenšení mezi 75–100 % dohledové vzdálenosti. Masky rozmístění, hustota a výšky terénu zůstávají původní.
- Stejnou reprezentaci používají také grass*/plant_flat* detaily NatureLibrary. Zdrojový model zůstává pro reprodukování atlasu a srovnávací měření.
- Naměřeno ve stejné syntetické scéně s 3 600 trsy, 1080p, RTX 3060, Forward+/D3D12: GPU původní model 3,22 ms, shaderové karty 0,86 ms (20 zahřívacích + 60 měřených snímků, vypnutý VSync). Jde o čas této testovací scény, nikoli FPS hlavní mapy.
- Ladění: data/definitions/vegetation/grass_visual.tres. Reprodukce atlasu: tools/asset_swap/bake_grass_atlas.gd v grafickém Godotu. Regrese kontroluje čtyři trojúhelníky v runtime i detailovém katalogu.
- Další krok: porovnat FPS při stejném pohledu na hlavní mapě; podle výsledku případně upravit dosah a hustotu, bez změny vzhledu původních trsů.

## 2026-11-06 – šablony bytů, koupelny, kotelny, obrazy a radiátory (ADR-080 až ADR-082)
- Byty mají realistické dispozice: pokoje u fasády s okny, předsíň, koupelna/WC/spíž vzadu; průchozí byty
  v činžácích s pokoji do ulice i do dvora; byt nejvýš ~95 m² (žádné 46m² obýváky, tři kuchyně v jednom bytě).
- Každá domácnost má kuchyň a koupelnu; rodinné domy a domy se sklepem mají kotelnu (kotel, bojler, jističe,
  pytle, regály, kbelík).
- Koupelny: vana v rohu u zdi nejdál od dveří, umyvadlo a WC u zdí, pračka; nic nestojí ve dveřích.
- Ložnice: postel u zdi bez okna s nočními stolky po stranách, skříň na jiné zdi. Obývák: pohovka u nejdelší zdi,
  konferenční stolek před ní, televize naproti.
- Prostorové článkové radiátory z modelu, všechny obrazy z assetů (painting 1–5, krajinka, obraz z vesnice),
  nový nábytek z „home-interior-pack“ (bojler, sušička, křeslo, pohovka, CRT televize, knihovna, stojací lampa,
  konferenční stolek, WC, stojanové umyvadlo).

## 2026-11-06 – venkovní assety a barevná auta

- Osm civilních OBJ modelů GGBot nahrazuje parkovaná auta v ulicích i landmarkových parkovištích. Každá instance má stabilně vybraný model a jeden z 12 laků. Řiditelné SUV z dodané sbírky dostalo stejnou paletu; barví se karoserie, kola/skla zůstávají původní. Kolize parkovaných aut respektuje rozměry konkrétního modelu.
- Všech 16 katalogových stromů a šest keřů, tráva a 20 druhů přírodních detailů odkazují do nové sbírky. Aktivní stromový renderer nyní skutečně používá NatureLibrary i v lese; vzdálený proxy LOD zůstává kvůli výkonu.
- 33 položek venkovních modelů pokrývá lampy, lavičky, zastávky, odpad, hydranty, zábrany, ploty, hřiště a vybrané průmyslové prvky. Ploty následují původní polylinie. Interakce, pozice a pravidla geodat se nemění.
- Importér zkopíruje závislé textury a upraví relativní URI GLB. Playground a Industrial_exterior se používají po konkrétních uzlech, bez přidání celé ukázkové scény. Mapování a nepokryté typy: EXTERIOR_ASSET_COVERAGE.md.
- Omezení: pro některé dekorace, pařezy/klády/houby a zvláštní poškozené stavy vozidel není přesný dodaný model. Zůstávají výslovně uvedené v přehledu; nejde o dokončenou výměnu všech venkovních typů. Parametrické značky zachovávají správný český význam.
- Další krok: změřit FPS a draw calls v centru a v lese na hlavní mapě, ověřit nové měřítko prvků a pro nepokryté typy doplnit vhodné modely podle seznamu.

## 2026-11-05 – okna z modelů podle stáří domu (ADR-078)
- Rámy oken jsou z dodaných modelů: historické domy obloukové okno v kamenném ostění, meziválečné a venkovské
  hnědé dřevěné dvoukřídlé, socialistické, panelové a novější bílé čtyřdílné. Sklo zůstává průhledné, rozbité,
  zatlučené prkny nebo se závěsem jako dřív; venkovské domy si nechávají okenice.
- Dlouhé paneláky se sekcemi už nemají díry v podlaze na hranici sekcí.

## 2026-11-05 – schodiště u dvora v činžácích, průchodnost velkých budov (ADR-077)
- Činžáky, měšťanské a pavlačové domy mají schodiště u dvorní fasády s rameny podél ní; od vchodu k němu vede
  průchod a chodba bytů navazuje na podestu. Když se tam schodiště nevejde, zůstane původní poloha.
- Velké členité budovy (tvar L, V) mají schodiště i tam, kde se nevejde k obvodové zdi – dřív zůstala patra
  bez schodiště a celá nedosažitelná.
- Kontrola průchodnosti na mřížce doplní dveře všude, kam se nedalo dojít. Audit 120 budov: nedosažitelných
  místností 288 → 35, nepřístupných kontejnerů 606 → 134.

## 2026-11-05 – chodby ve velkých budovách (ADR-074)
- Velké a členité budovy (úřady, kanceláře, velké domy) mají chodby s místnostmi po obou stranách, spojovací
  chodby napříč a haly u schodiště a vchodů – místo bludiště místností s průchody jedna do druhé.
- Místnosti mají dveře do chodby; uvnitř hlubokých budov (bez oken) jsou WC a sklady.
- Kusy půdorysu mimo budovu se už nepočítají jako místnosti (kuchyňská linka venku, nedosažitelné křídlo).
- Nábytek ke zdi (stoly, skříně) se staví i v těchto budovách.

## 2026-11-05 – sekce paneláků, výtahy, opotřebení interiérů (ADR-072, ADR-073)
- Dlouhé bytové domy a paneláky mají víc vchodů; každý vchod má vlastní schodiště a byty kolem něj, mezi sekcemi
  je plná zeď. Od 5 podlaží je u schodiště výtahová šachta s nefunkčním výtahem.
- Stěny chodeb a schodišť mají nové textury omítky a olejové malby.
- Vnitřní stěny, podlahy a stropy jsou viditelně opotřebené: špína a skvrny na podlaze, oprýskaná malba
  a šmouhy na stěnách, mapy od vody na stropě.

## 2026-11-05 – ostřejší PS1 obraz, dveře z modelů (ADR-071)
- PS1 obraz má dvojnásobné rozlišení (480 řádků místo 270).
- Textury a zdi se zblízka už „neroztékají“ (přichycení vrcholů a afinní textury jen v dálce).
- Dveře mají křídla z dodaných modelů (kazetové, s proskleným obloukem, bílé).

## 2026-11-05 – kuchyňské linky, porost a díry ve fasádě (ADR-070)
- Skoro každá kuchyň má linku: lednici, dřez, sporák nebo troubu, skříňky, horní skříňky, mikrovlnku, často
  rychlovarnou konvici, někdy topinkovač.
- Břečťan na fasádách je z jednotlivých listů v rozlišení textur, díry v omítce (cihly) mají hrubý roztřepený okraj.

## 2026-11-05 – textury bytů a fasád, průhledná okna, drobnosti interiéru (ADR-069)
- Stěny a podlahy bytů mají textury z dodaných balíků (tapety, parkety, prkna, linoleum, dlažba, obklady, koberec).
- Fasády mají texturu brizolitové omítky, sokl kamennou, římsy hladkou omítku (barvy zůstávají podle domu).
- Okna se sklem jsou průhledná – je přes ně vidět do domu i ven.
- Opraveny pruhy cizí tapety v rozích (prolínání čel příček, jedna tapeta přes více místností).
- Zábradlí ramen jen na straně bez zdi; zábradlí kolem otvoru se nestaví podél zdí.
- Předměty na zdi (obrazy, schránky, police, skříně) musí mít za sebou zeď po celé šířce – nevisí do prostoru.

## 2026-11-05 – schodiště v rodinných domech, velikosti místností (ADR-068)
- Rodinné domy: u schodiště jen chodba 1,5 m, zbytek bývalé „haly“ jsou pokoje; vchod má průchod k chodbě.
- Koupelny, WC a spíže už nemají 20–30 m²; zbytek velkého úseku je pokoj nebo sklad.
- Malé domy se nedělí na byty menší než 38 m².
- Oprava: chyba „Invalid access to key 'room'“ v survival (díly schodiště teď mají klíč `room`).

## 2026-11-05 – průchodnost interiérů, úklid zdí, schodiště z modelů (ADR-066)
- Nábytek už neblokuje dveře, chodby, podesty ani kontejnery (kontrola průchodnosti při rozmisťování).
- Odstraněny zdvojené zdi, pahýly a kříže příček; příčky nevyčnívají z tenkých obvodových zdí.
- Rohožky a koberce se neprolínají s podlahou.
- Schodiště: dřevěná a kamenná ramena ze ZomboidLikeAssety, zábradlí ramen a kolem otvorů (sloupky).
- Nástroje: `tests/tools/plan_audit.tscn` (měření průchodnosti) a `interior_view.tscn` (snímky interiéru).

## 2026-11-05 – textury procedurálního nábytku, venkovský nábytek (ADR-065)
- Procedurální kusy nábytku (bary, regály, pokladny, záclony, radiátory…) mají detailové textury dřeva, látky,
  kovu, nátěru a papíru, takže ladí s texturovanými modely.
- Nový nástroj `tests/tools/split_model.gd` rozdělí sběrný model na samostatné předměty; použito na
  Objects_Interior(Village) – kredence, komody, sedačky, křesla, postele, židle, lampy, rádia.
- `fit: footprint` – náhrada se vejde do půdorysu původního kusu.

## 2026-11-05 – textury nahrazených modelů (ADR-064)
- Oprava: modely z balíků psx-*-free byly bez textur (nekopíroval se atlas). `apply` teď vkládá textury přímo do GLB.
- Nábytek a vegetace si nechávají původní textury (PS1, nearest); nábytek domu je dál jeden mesh.
- Ručně vybrané a vizuálně ověřené náhrady ~80 kusů nábytku (natočení, velikost); nové režimy `fit`.
- Nástroje `tests/tools/asset_sheet.tscn` (přehled modelů) a `furniture_compare.tscn` (původní × náhrada).

## 2026-11-05 – nástroj na výměnu modelů (ADR-063)
- `tools/asset_swap/run_asset_swap.bat suggest | apply | revert`: náhrada nábytku, vegetace a předmětů
  modely ze ZomboidLikeAssety se zálohou a návratem.
- Nábytek a vegetace načtou náhradní model z katalogu, velikost převezmou z původního kusu, textury
  převedou na PS1 barvy. Předměty na zemi umí zobrazit vlastní model.

## 2026-11-05 – dokumentace – assety bez omezení licence (ADR-062)
- Zrušeno pravidlo „jen procedurální a CC0 assety“; projekt je soukromý. Lze použít sbírku `ZomboidLikeAssety`.

## 2026-11-04 – interiéry: tma v noci, vypínače, podkroví (ADR-060)
- V noci je uvnitř se zhasnutým světlem skoro tma, svítí jen lampy a lustry; slunce neprosvítá zdmi.
- Každá místnost má stropní světlo a vypínač.
- Šikmá střecha už neprochází horními pokoji; schodiště v jednoduchých interiérech má vlastní niku, příčky
  nenarážejí do oken a nejsou u nich škvíry.

## 2026-11-04 – dopravní značky s obrázky, tabule obcí, dráty vedení (ADR-058)
- Značky mají piktogramy (STOP, dej přednost, přechod, zákaz, příkaz, výstraha, hlavní, parkoviště) a šedý rub.
- 65 tabulí s názvem obce na začátku obcí, značky rychlosti s číslem.
- Připraveny dráty mezi sloupy elektrického vedení (po novém `fetch_osm`).

## 2026-11-04 – čísla domů a uliční cedule (ADR-057)
- Na domech jsou štítky s číslem popisným (12,4 tis.) a orientačním (4,2 tis.), na nárožích 1,2 tis. modrých
  cedulí s názvem ulice (celý okres). Texty se vykreslují jen v blízkosti hráče.

## 2026-11-04 – Street Studio Etapa C: skutečné prvky ulic z OSM (ADR-056)
- Do ulic přibylo 5,2 tis. skutečných objektů z OpenStreetMap: zastávky s označníkem a přístřeškem, přechody,
  dopravní značky, lavičky, koše, kontejnery na tříděný odpad, poštovní schránky, výdejní boxy, automaty,
  sloupy elektrického vedení a stožáry VVN, rozcestníky, informační tabule, závory, hodiny.
- Pravidlové lampy, lavičky a koše se u skutečných nezdvojují. Rekvizity se načítají od hráče ven.

## 2026-11-04 – Street Studio Etapa A (ADR-055)
- Audit ulic a návrh StreetSpec, pravidel, postapokalyptické vrstvy, editoru a rozpočtu: `docs/STREET_STUDIO.md`.

## 2026-11-04 – schodiště a domy na svahu (ADR-054)
- Dvouramenná schodiště s mezipodestou v domech bez půdy (paneláky, činžáky): kratší, s podhledem a zábradlím.
- Terén už netrčí podlahou garáží a domů zapuštěných do svahu.

## 2026-11-04 – první ruční recept

- Dlaha se vyrábí z prkna a hadru časovanou akcí z kontextové nabídky inventáře.
- Okno Výroba nabízí seznam, hledání, filtr dostupnosti a podrobnosti surovin.
- Dlaha přijímá alternativní dřevo a čisté i špinavé pruhy látek nebo kůže podle MakeSplint v B42.
- Řezání polena používá pilu, vytvoří tři prkna a přidá tesařské zkušenosti.
- Výroba používá suroviny ze země a otevřených kontejnerů v dosahu.
- Dokončené řezání opotřebuje pilu. Recepty lze označit jako oblíbené a filtrovat.
- Díru v oděvu lze zašít jehlou, nití a látkou. Záplata vrátí část ochrany a přidá zkušenost krejčovství.
- Materiál záplaty lze vybrat. Pracovní košile přidává vnitřní vrstvu ochrany pod bundu.
- Košili lze roztrhat na hadry a na první úrovni krejčovství z látky vypárat nit.
- Krátká pálka má recept s podmínkou znalosti z časopisu, profese nebo dovednosti.
- Párání nitě a řezba krátké pálky vyžadují dostupný pracovní povrch.
- Dveře lze z obou stran zabarikádovat prkny. Barikáda brání otevření a ukládá se.
- Zavřené dveřní křídlo lze po barikádě prorazit útoky. Rozbití se ukládá.

## 2026-11-04 – interiéry VI (ADR-053)
- Koupelna a WC už nejsou otevřené do sousední místnosti: místo chybějící příčky užší dveře.
- Všechny budovy mají interiér s místnostmi a nábytkem: i členité domy, garáže, kůlny, dílny, sklady, stodoly.

## 2026-11-04 – oprava problikávání (ADR-052)
- Podlahy místností, sokly, silnice, cesty a plochy hřišť už neproblikávají (žádné dvě vrstvy nad sebou,
  terén a silnice bez přichycení vrcholů).
- Záseky: sken nábytku survival vrstvy procházel celé město (filtr vzdálenosti budov), opraveno.

## 2026-11-04 – výkon a světla (ADR-051)
- Occlusion culling: budovy schovají, co je za nimi (domy, stromy, interiéry); u domu, kde je hráč, se vypne.
- Méně záseků: stromy, tráva a pražce se plní jedním bufferem z vlákna, mesh silnic ve vlákně, kolize kmenů
  stromů bez záseků, kolize budov postupně; vzdálené stromy a detaily fasád bez stínů.
- Světla v interiéru: stropní světla, lustry, plafony, zářivky, stolní, stojací a nástěnné lampy; vypínače
  u dveří (F), lampy se přepínají samy; bez proudu nesvítí nic.

## 2026-11-04 – interiéry V, balkony (ADR-050)
- Panelové a socialistické bytové domy mají balkony na fasádě naproti vchodu.
- Chodby a schodiště: olejový sokl, dlažba / teraco, schránky, elektroměry, hydranty, rohožky, květiny na podestách.
- Předsíně bytů s vestavěnými skříněmi a PVC podlahou, palubky.

## 2026-11-04 – interiéry IV (ADR-049)
- Opotřebení nábytku podle příběhu a tématu bytu (ztmavení, vybledlé barvy, špína).
- 65 nových kusů: varianty nábytku a drobnosti na stolech a linkách, dekorace na zdech.
- Obrazy se už nedávají na okna a dveře.

## 2026-11-04 – interiéry III, stromy (ADR-048)
- Nábytek podle grafu pravidel: výlučné varianty (postel, pohovka, skříň), závislosti, noční stolky vedle postele.
- Každý byt má téma (důchodci, rodina, samotář, student) a příběh (klid, útěk, vyrabováno, boj, úkryt),
  ruční volba v `presets` katalogu podle ID budovy.
- Stromy: hustší listí, silnější kmeny, víc stromů v lese, menší stromy ve městě, jednoduché PS1 stromy v dálce.

## 2026-11-04 – interiéry II, dveře, lampy, okna (ADR-045, ADR-047)
- Dveře v interiéru jdou otevřít a zavřít (F) a mají kolizi; vstupy do bytů zavřené, ostatní často pootevřené
  do pokoje (ne do chodby).
- Nábytek u zdi jen tam, kde zeď opravdu je (žádná postel uprostřed L-místnosti). Radiátory pod okny, závěsy,
  obrazy, hodiny, poličky s knihami, lustry; barevné varianty potahů a dřeva po bytech; trámy a pytle na půdách.
- Schodiště: kámen, teraco nebo dřevo podle doby.
- Lampy podle místa: historické dvoulampy v jádru měst, výložníkové „kobry“, betonové sloupy, moderní LED,
  parkové lampy.
- Okna: kastlová (6 tabulek), socialistická trojdílná, plastová, venkovská s okenicemi.

## 2026-11-04 – interiéry, provozovny, stromy PS1 (ADR-045, ADR-046)
- Podlahy a stěny podle místností: prkna, parkety, linoleum, dlažba, obklady, koberce, beton; tapety a malby.
- Provozovny: hospody, bary, herny, restaurace, kavárny, obchody (potraviny, drogerie/lékárna, pekárna, řeznictví,
  oblečení, železářství, trafika, kadeřnictví), banky, pošty; policie s celami, nemocniční pokoje, úřady.
  Druh podle OSM (`tools/geo_pipeline/poi_points.py`), bez dat podle hashe. Výlohy u provozoven.
- Procedurální nábytek (výčep, automaty, ruleta, regály se zbožím, vitríny, pokladny, stojany s oblečením…),
  stopy útěku (kufry, oblečení, papíry, lahve, krev), křídla dveří, madla schodišť, plnější půdy.
- Koupelna a WC v přízemí se nedávají k uliční fasádě.
- Stromy ve stylu PS1: koruny z průhledných ploch s texturou listí a jehličí, kůra, podzimní barvy.

## 2026-11-04 – lesy, louky, pole, lesní cesty, stropy, nábytek (ADR-044)
- Husté lesy (doplnění za běhu), stromy s vysokým kmenem a korunou nahoře, podzim podle polohy, paseky.
- Lesní půda s mechem, pole s plodinami a řádky, louky s kvítím, cesty jako vyjeté koleje.
- Parkové cesty už nevisí ve vzduchu. Nábytek jen uvnitř půdorysu a na půdě pod střechou.
- Světlá výška podlaží podle doby (panelák 2,8 m, historické domy do 3,6–3,8 m).

## 2026-11-04 – mosty, řeky, střechy, výstup na střechu, parky (ADR-043, ADR-042)
- Mosty přes hranice regionů bez schodu (výpočet z celé linie i se sousedy); železniční mostovka podle předmostí.
- Zdi nábřeží a opěrné zdi se přeruší na silnicích, chodnících, tratích a pod mosty.
- Řeky: terén pod vodou snížen (koryto až 3 m, `terrain_carve.bin`), široké toky jako vodní plocha přes celé
  koryto, pilíře mostů až na dno.
- Chodníky a obrubníky na mostech, pokud je má navazující silnice.
- Střechy: nižší sklony (sedlová ≤ 45°, valbová ≤ 40°, jehlan ≤ 33°), paneláky a vysoké socialistické domy ploché.
- Plochá střecha s výstupem: schodiště do nástavby, atika 1 m, lepenka, strojovny, antény, satelity, odvětrání.
- Parky: cesty, lavičky, lampy, koše, záhony.

## 2026-11-03 – sportoviště, dětská hřiště a areály (ADR-042)
- Krok `sites` (+ `fetch_infra` stahuje `zs_sites_osm.json` z Overpass, ODbL): hřiště z OSM s povrchem podle
  `surface`/sportu (tráva, umělá tráva, antuka, asfalt, tartan, písek), bílé značení (fotbal, tenis, košíková,
  volejbal, multifunkční), branky, malé branky, koše, sítě, drátěné klece kurtů, stožáry osvětlení a tribuny
  u stadionů; atletické ovály s drahami; dětská hřiště (houpačka, skluzavka, pískoviště, prolézačka, nízký plot);
  venkovní bazény. Hřiště z víc než poloviny v budově (haly) se nekreslí.
- Areály (OSM landuse industrial/farmyard/retail + ZABAGED „compound“ podle převažujícího využití budov):
  drátěný plot po obvodu s mezerami u silnic a cest, bez zdvojení se stávajícími ploty; kontejnery, palety,
  popelnice, návěsy a nakládací rampy u hal; u JZD sila, řady balíků slámy, hnojiště, traktory.
- `PropStreamer`: vzhled objektů z `data/definitions/props/site_props.json` (díly box/válec, barevné varianty,
  kolize), plochy a značení (`surfaces`, `lines`), drátěné ploty s kolizí (`wire_fences`).
- Stromy, keře a drobnosti na hřištích a pod objekty se odstraní.

## 2026-11-03 – průmysl, zemědělství, hasiči, policie, nemocnice, obchody (ADR-041)
- `BuildingKinds` zpřesní archetyp podle RÚIAN (způsob využití), ZABAGED (hasiči, policie), plochy, doby stavby
  a bodů z OSM (`data/definitions/buildings/civic_points.json`, ODbL; nemocnice, supermarkety, obchodní centra).
- Nové archetypy: cihlová továrna (režné cihly, řady vysokých oken, římsa), tkalcovna se sheds (pilová střecha
  s prosklenými stěnami zubů), plechová/panelová hala (pás oken nahoře, velká vrata), zemědělská stavba JZD
  (dlouhá nízká, malá okna, vrata ve štítu), hasičská zbrojnice (červená vrata, nápis), policie, nemocnice,
  supermarket a obchodní centrum (prosklené vstupy, fiktivní nápisy – žádné skutečné značky).
- `BuildingArchetype`: paleta fasády a střechy, římsa, pás pod okapem, příčle, rámy, vrata, nápisy, pilová střecha.

## 2026-11-03 – voda, mosty bez schodů, cesty přes silnice (ADR-040)
- Krok `water_fix`: hladina vodních ploch = nízký percentil výšek břehu v okolí 250 m − 0,25 m (dřív terén na
  břehu → voda v úrovni silnic). Toky: šířka z příčného profilu terénu (1,5–40 m, dřív 2 m), hladina u dna koryta,
  zatrubněné (podzemní) toky a toky uvnitř vodních ploch se nekreslí.
- Mosty: části mostu oddělené pár body se slijí do jednoho, sklon mostovky max. 7 % (koleje 3 %) – bez schodů.
- `clearance`: polní cesty a pěšiny se na vozovce a chodníku přeruší (dřív vedly přes silnici).
- Nový test `tests/tools/road_build_test.tscn` (stavba silnic po položkách, odhalí zacyklení a pomalé položky).

## 2026-11-03 – vegetace, nadjezdy, výška malých domů (ADR-039)
- `NatureLibrary` + `assets/models/nature/kenney/` (Kenney Nature Kit, CC0): stromy do 280 m jako modely (16 druhů,
  dál dosavadní koruny), keře jako 6 druhů modelů, barvy listí a dřeva přebarvené do tlumené PS1 palety.
- Krok `ground_details` → `vegetation/details.json`: kameny, pařezy, klády, houby, kapradí, trsy trávy a shluky
  květin podle využití půdy (les, křoviny, louky, parky, zahrady, hřbitovy), mimo silnice, budovy a kmeny;
  `ShrubStreamer` je kreslí do 140 m.
- Propadlé silnice a koleje u nadjezdů: výška mostovky z DMP nikdy pod původní osou (DMP místy starší než DMR).
- Chalupy a malé domy už nemají 5+ pater: `BuildingArchetype.max_levels` / `small_area_m2` / `small_max_levels`
  (rodinný dům max. 3, do 90 m² max. 2; kůlna a garáž 1), výška z DMP/nDSM nad strop se zahodí (stromy nad domem).

## 2026-11-03 – clearance: nic na silnici, terén pod silnicí (ADR-038)
- Krok `clearance` (pipeline i `patch_infra.py`): stromy (kmen ≥ 0,6 m od vozovky), keře, lampy, lavičky, auta,
  koše a květináče se odstraní z vozovek, polních cest, kolejí a budov; ploty se na silnicích a kolejích přeruší.
- Povrch vozovek, chodníků, obrubníků a cest a osy kolejí se zvednou nad terén hry, kde ho terén prorážel
  (medián 5 cm, max. 0,8 m; větší rozdíl = zářez, nechá se).
- Schody před vchodem: když je chodník nebo silnice blíž, než by schody sahaly, postaví se podesta a rameno
  podél fasády (tělesa silnic ve skupině `RoadStreamer.SURFACE_GROUP`).

## 2026-11-03 – infrastruktura: mosty, mimoúrovňové křižovatky, tunely, nádraží (ADR-037)
- Nové kroky pipeline `fetch_infra` (ZABAGED tunely/stanice/mosty + profil DMP/DMR podél mostů, OSM koleje
  a nástupiště) a `infra`; `patch_infra.py` opraví hotové regiony bez přepočtu (balíky `zz_infra_0N.zip`).
- Mosty: výška mostovky z DMP (dřív lineárně mezi předmostími → estakáda I/13 v Děčíně ležela na zemi).
  Železniční mosty jen pro koleje, silniční jen pro silnice; lávky a polní cesty max. 1,5 m.
- Mostovky silnic ze sjednocené plochy (napojení dvoupruhových a víceproudých silnic bez zábradlí uprostřed),
  podhled a čela, zábradlí po vnějším obvodu, pilíře po ~32 m a opěry podle terénu, doplněná vozovka pod mosty.
- Tunely: koleje a silnice vedou tubusem (klenba, kolize), portály, díry v terénu u ústí (`TerrainHoles`),
  `flatten` už nezařezává terén nad tunelem.
- Nádraží: staniční koleje z OSM (Děčín hl. n., Děčín východ, Benešov n. Pl., …), nástupiště 0,3/0,55 m z OSM,
  u zastávek bez OSM pravidlové nástupiště 60 m, přístřešky na větších nástupištích. Lampy na mostech zvednuté.

## 2026-11-03 – Etapa C krok 3: ručně popsané domy na náměstí Míru (L2)
- **studioE(basement):** sklepy – podlaží −1 se sklepními kójemi a schodištěm, díry v terénu pod domem (`TerrainHoles`: NaN v kolizi, discard ve shaderu), typologie s pravděpodobností sklepa, `stair_test --down` (ADR-036).
- **studioE(typology):** typologie domů jako data (`data/definitions/buildings/typologies/`, `Typology`, ADR-035): chodby (dvojtrakt, pavlač), přízemí, programy bytů, doba vybavení, obytné podkroví. Dům bez místa pro schodiště na půdu se plánuje bez půdy.
- **studioF(fixes):** interiéry osvětlené vlastním PS1 shaderem `ps1_surface_indoor` (bez slunce a oblohy – pryč hnědé stropy a prosvítající skvrny světla), zábradlí kolem otvorů schodiště, méně draw callů: povrchy budovy sloučené přes barvy vrcholů (fasáda+sokl, římsy+rámy, celý interiér v jednom povrchu), detaily fasády jen do 150 m, interiér bez stínů. Náměstí: 4 866 → ~2 400 draw callů (cloudové měření, stejný pohled).
- **studioF(furniture):** nábytek v interiérech – Kenney Furniture Kit (CC0) v `assets/models/furniture/kenney/`, katalog a pravidla místností `data/definitions/furniture/furniture_catalog.json`, `FurnitureLibrary` (GLB → barvy vrcholů, PS1), `FurniturePlanner` (ke zdem, do rohů, kolem stolu, mimo dveře a okna, kontejnery se stabilním ID), pečení meshe a kolize zblízka. Náhled `tests/tools/furniture_preview.tscn` (ADR-034).
- **studioE(attic+stairs):** půda pod šikmou střechou (podlaha, rameno z posledního podlaží, vnitřní strana střechy a štítů; jen kde je u výstupu hlavová výška, jinak bez půdy). Oprava: strop nad schodištěm neměl otvor (chyba i ve starém interiéru) → do pater se nedalo vyjít. Kolize ramen = hladká rampa (stupně jen vizuálně). Schodiště s podestami musí ležet v půdorysu. Nový test `tests/tools/stair_test.tscn`: 29/30 schodišť vyjitelných.
- **studioE(plan):** plánovač interiérů (`world/buildings/interior/`, ADR-033): schodišťové jádro u hlavního vchodu, byty podle RÚIAN (`pocetbytu`), chodby (dvojtrakt), předsíně, místnosti mimo okna, dveře, validace dostupnosti. Test `tests/tools/interior_tests.tscn`. `BuildingData.apartments`, `BuildingGeometry.openings/interior_plan`.
- **studioC(doors2):** všech 26 testovaných vchodů průchozích. Přízemní rameno schodiště se přesune do pruhu dál od vchodu. Step-up posune hráče aspoň na hranu schodu (dřív se při rozjezdu u obrubníku zasekl). `door_test` startuje 3 m před dveřmi a má volbu `--only`.
- **studioC(doors):** dveře jdou projít. Panel dveří (AnimatableBody3D) se otáčí sám (dřív se otáčel rodič a kolize zůstala v zavřené poloze). Za vchodem je volná zóna bez příček a ramen schodiště. Před každým vchodem je podesta (i bez schodů), rampa pokračuje pod terén. Nový test `tests/tools/door_test.tscn`: 24/26 vchodů průchozích (zbývá RUIAN-193178 a RUIAN-193208).
- `data/overrides/buildings/`: radnice (RUIAN-192821, 14 os, věž, dvoje dveře, krémová + okrové šambrány),
  okrový nárožní dům (192945), budova s obloukovými okny (193071), zámek (26363739), Hotel Jelen (26363704,
  restaurace v přízemí) – podle panoramat Mapy.com od uživatele (ruční přepis, snímky se neukládají).
  Fasády zamčené (`locks`) proti budoucí automatice.
- `screenshot.tscn`: `--fov`, `--no-ps1` (srovnání s fotkami).

## 2026-11-03 – Etapa C krok 2b: PS1 materiály celé mapy
- Silnice a železnice, stromy, keře, tráva, voda, props (auta, lampy, lavičky, ploty), landmarky, overrides,
  ciferníky, cedule a řiditelné auto: `PS1Materials` / `ps1_snap` místo StandardMaterial3D (bez kovového lesku
  a drsnosti; světla auta jako emise). Ve světě nezůstal žádný StandardMaterial3D.

## 2026-11-03 – Etapa C krok 2a: PS1 vzhled (budovy, terén, celá obrazovka)
- `world/shaders`: `ps1.gdshaderinc` (globální `ps1_vertex_snap`, `ps1_affine`; přichycení vrcholů k mřížce
  virtuální obrazovky), `ps1_surface` (+ oboustranná a skleněná varianta: barva × barva z vrcholů × textura
  nearest, afinní mapování, bez PBR), továrna `PS1Materials`.
- Budovy: všechny materiály přes `PS1Materials`. Terén: přichycení vrcholů, textury nearest.
- `TerrainTextureLoader`: vrstvy texgen se při načtení zmenší na 128 px a omezí na 32 úrovní na kanál (15bit).
- `ui/ps1/PS1PostProcess` (v `benesov_preview`): virtuální rozlišení (výchozí výška 270 px = 4× pro 1080p),
  dithering 4×4, 15bit barvy; vnitřní 3D rozlišení 2× virtuální (méně pixelů = výkon). Nastavení
  `video/ps1_enabled|ps1_height|ps1_dither|ps1_vertex_snap|ps1_affine` (Settings), globály v project.godot.

## 2026-11-03 – Building Studio, Etapa C krok 1 (fasádní mřížka)
- `FacadeLayout` (world/buildings/generators/facade_layout.gd): okna v osách – sloupec oken se losuje jednou pro
  celou hranu, ne v každém podlaží; sdílené stěny se sousedem (z L0) bez oken a dveří, i jen v části hrany
  (`shared_spans` + 0,3 m); vchod se na sdílenou stěnu nedává.
- Mřížka ze specifikace (`facades[hrana].floors[].bays[]`: window, door, shop_front, balcony, loggia, wall/blind),
  barvy fasády a soklu po hranách; dveře ze specifikace nahradí automatické. Balkon = deska s kolizí + plné zábradlí.
- `tests/tools/screenshot.tscn`: snímky z daných pohledů (Xvfb v cloudu) – vizuální kontrola.
- Sonda RÚIAN: adresní body leží uvnitř budov (medián 2,6–2,9 m od obrysu) → určují sekce domu a ulici, ne polohu vchodu.

## 2026-11-03 – Building Studio, Etapa B (BuildingSpec v2 a migrace)
- Git: baseline commit stavu PC nad historií z `.git-history` (záloha končila 31. 10.).
- `tools/building_studio`: JSON Schema BuildingSpec v2, skládání vrstev L0/L1/L2 se zámky, validace, bezztrátová
  migrace starých záznamů (L0) a overrides (L2), kotvy fasád, sdílené stěny (10 783 v okrese), `build_specs.py`
  (všech 22 226 budov za ~12 s, 1,7 KB/budovu, balík `specs_001.zip` 7 MB), `ruian_extra.py --probe/--fetch`
  (další atributy RÚIAN a adresní místa – čeká na spuštění na PC), pytest.
- Pipeline: krok `building_spec` (po `landmarks`), `region_clip` maže i `spec_*.json`.
- Godot: `BuildingSpec` + `SpecLoader` (`world/buildings/spec/`), `BuildingStreamer` čte specifikace
  (`use_building_spec`, fallback na staré záznamy), ruční vrstva `data/overrides/buildings/<id>.json`.
- Ověřeno headless (Godot 4.7.2 v cloudu): všech 22 226 budov okresu dává ze specifikace stejná data
  a (u každé 10.) stejnou geometrii jako dřív – se `specs_001.zip` i bez něj; 0 warningů.
- Opraveno 50 warningů statického typování (bez změny chování), `tests/tools/check_scripts.tscn`.
- `tools/size_report.py` + `tools/size_budget.json`. Rozhodnutí: vizuální styl PS1 (ADR-031), ADR-032.
- Nástroje Building Studia bez závislostí (jen standardní knihovna: float32 přes struct, převod souřadnic `studio/frame.py`, rozpočet v JSON), `tools/building_studio/run_studio.bat`; PS1 styl rozšířen na celou mapu (ADR-031).

## 2026-11-03 – Building Studio, Etapa A (audit a návrh)
- `docs/BUILDING_STUDIO.md`: audit dat (Děčín r-2_-2 a okolní regiony, Verneřice r-1_2, 22 226 budov v okrese, rozpad podle archetypů, chybějící atributy RÚIAN, sdílené stěny), audit kódu budov, návrh BuildingSpec v2, interiérů, HLOD, editoru, nástrojů a rozpočtu 50 GB, otázky na uživatele.
- ADR-024 až ADR-030. Bez změny kódu.

## 2026-11-02 – Optimalizace načítání, auto
- Budovy: meshe se připravují ve vlákně spolu s geometrií; kolize, dveře a schody jen pro budovy do 70 m od hráče (3 za snímek) – dřív se vše stavělo na hlavním vlákně (až 120 ms na snímek).
- Kolize terénu: zapnutí nanejvýš jednoho chunku za snímek (výškové pole 257×257 v Jolt ~50 ms).
- `TerrainProvider.sample_height`: cache 12 dlaždic – dřív se při každém volání četla dlaždice z disku (kontrola pádu pod terén každý fyzikální krok, tráva ve vláknech); kontrola pádu jen 2× za s.
- `FrameSpikeLogger`: snímky nad 80 ms vypíše do Output s rozpisem po systémech a vykreslení.
- Auto `DrivableCar` (F nastoupit/vystoupit, W/S/A/D, mezerník ruční brzda, Shift výkon, C kamera, R na kola), streamování sleduje auto.
- Regiony lze přenášet jako ZIP balíky v `data/packs/` (`tools/geo_pipeline/pack_regions.py`).

## 2026-11-02 – Vstup do budov
- Schody před vchody: budova po načtení změří terén 1 a 2 m před dveřmi a postaví podestu se schody dolů k terénu (kolize = hladká rampa ~30°, kapsle hráče na hraně schodu „visela“).
- Vyšší otvor dveří (až 2,5 m) s nadsvětlíkem bez kolize – projde se i tam, kde je terén venku o kus výš.
- Zasypané dveře (svah, terén výš o > 0,45 m) nebo dveře do zdi souseda (řadové domy): budova změří terén u všech stěn a přegeneruje se s vchodem na stěně a v podlaží, kde sedí na terén (na svahu i o patro výš). Sousedi se poznají z dat ještě před postavením (`BuildingStreamer.is_inside_other`).
- Test: 36 ze 40 dveří kolem náměstí průchozích (dřív 4 z 12).

## 2026-11-01 – Ruční úpravy míst podle fotek, pohyb, kroky
- `world`: `SiteOverrides` + `OverrideStreamer` – soubory `data/overrides/*.json`: barvy a detaily budov podle ID (fasáda, sokl, lemy, rámy, střecha, pás pod okapem, truhlíky s květinami, střešní okna, podlaží, tvar/sklon částí střechy, strana vchodu) a přidané objekty (panelové/laťkové/dřevěné ploty, opěrné zdi z lomového kamene, živé ploty, dopravní značky, sloupy elektriky s dráty a přípojkami, lampy, Praga V3S, auta, popelnice, cypřiše, lešení); potlačení automatických lamp/aut/plotů. Docs: `docs/OVERRIDES.md`.
- První místo: křižovatka u Ploučnice naproti továrně (č.p. 180, 181, 436, 437) podle panoramat.
- Nástroje: F7 ve hře (souřadnice zásahu, ID budovy, směr pohledu → schránka), směr pohledu v F3, `tools/overrides/site_map.py` (mapa s ID budov).
- Oprava: podbití střech přebíjelo barvu krytiny (z-fighting s oboustranným materiálem) → střechy vypadaly světle.
- Hráč: chůze 1,9 m/s (z 1,4), sprint 5,8 m/s (z 5,0), výdrž 200 (z 100), pomalejší úbytek a rychlejší obnova.
- Kroky: nové vzorky (`tools/audio/generate_footsteps.py`, 8 variant × 8 povrchů, pata + špička + textura povrchu), přednost mají nahrávky v `assets/audio/footsteps/` (např. Kenney CC0), o 10 dB tišší, menší rozdíl hlasitosti sprintu.

## 2026-11-01 – Režim regionů (okres Děčín → Ústecký kraj)
- `pipeline`: `build_region.py` – území z RÚIAN rozdělené na regiony 4096 m se společným počátkem, navazování po přerušení, mazání surových dat; krok `region_clip`; `origin.fixed_*`, `area.envelope_epsg5514`/`bounds_local`; „jádro města“ podle nejbližšího náměstí (`squares.py`) místo vzdálenosti od počátku.
- `world`: `RegionIndex`, `RegionTerrainProvider`, `RegionChunkLoader`; všechny streamery čtou data po regionech (fallback na starý `data/processed`).

## 2026-11-01 – Vzhled domů z dat, dominanty, vybavení města
- `phase5(pipeline)`: `fetch_orthophoto` (ortofoto ČÚZK jen pro dlaždice se zástavbou), `building_appearance` – rok a konstrukce z RÚIAN, barva střechy z ortofota, rozklad půdorysu na obdélníky se střechou (sedlová/valbová/plochá, sklon a hřeben z DMP), výška okapu.
- `phase5(buildings)`: `FacadeStyle` – barvy podle slohu/jádra/konstrukce, rámy oken s příčlí, parapety, šambrány, nadokenní a korunní římsy, kordony, výlohy s cedulemi obchodů, přesahy střech s podbitím, komíny, textury omítky/bobrovek/panelů; skutečná výška zdí z okapu.
- `phase5(pipeline)`: `fetch_landmarks` + `landmarks` – kostely, kaple, zámek, radnice, školy, pošta, policie, hasiči, obchod, čerpací stanice (ZABAGED budovy/body), věže (kostelní věž 43 m, vížka radnice) s hodinami, mariánský sloup, kalvárie, kříže, pomníky, tovární komíny, stožáry, vyhlídka, vodojem, zříceniny, 182 zdí, 153 parkovacích stání, koše a květináče.
- `phase5(buildings)`: věže s cibulovou bání a křížem, ciferníky ukazující skutečný čas (`ClockFace`), cedule nad vchody (`Label3D`), vysoká okna kostelních lodí.
- `phase6(props)`: `LandmarkStreamer` + `ProcGeo` (procedurální tvary).
- Terén: dlažba podle ortofota (nová třída `paving` – náměstí, dvory), terén uvnitř budov snížen (už neprorůstá chodníky u zdí), menší opar.

## 2026-11-01 – Souvislé silnice, domy u chodníku, tráva, keře, interiéry
- `phase4(pipeline)`: krok `road_surface` – vozovka a chodníky jako 2D sjednocení celé sítě (po dlaždicích s okrajem 20 m), zaoblené rohy křižovatek, mezery mezi silnicí a domy do 5 m vydlážděné, výšky IDW z os, triangulace po buňkách 4 m, obrubníky a sukně; terén pod plochami zarovnán (flatten); 759 domů dostalo podlahu ve výšce chodníku před fasádou. Plochy křižovatek z dřívějška nahrazeny.
- `phase4(roads)`: kreslení ploch z `surfaces`, linie se `surface_poly` jen pro mosty a značení; auta neparkují v křižovatkách ani na mostech.
- `phase6(pipeline)`: krok `ground_cover` – maska hustoty trávy (`vegetation/grass_mask.png`) a 37 011 keřů (křoviny, okraje zahrad, parky, hřbitovy).
- `phase6(vegetation)`: `GrassStreamer` (trsy stébel v okruhu 44 m, vítr, buňky ve vláknech), `ShrubStreamer` (MultiMesh keřů).
- `phase5(buildings)`: `InteriorGenerator` – stropy pater s otvorem pro schodiště, dvouramenné schodiště (pruhy se střídají po patrech → hlavová výška), příčky BSP s průchody a nadpražím; interiér se kreslí do 70 m.
- Opravy: hráč propadl terénem po návratu z volné kamery (synchronní načtení kolize + záchrana pod terénem), volná kamera bere úhly ze směru pohledu, varování o netypových argumentech, jasnější textury terénu.

## 2026-11-01 – Textury silnic a vodorovné značení
- `phase4(roads)`: asfalt, štěrk, chodníky (betonové dlaždice 50 cm – nová vrstva `concrete` v texgen), obrubníky, kolejové lože a mostovky s procedurálními texturami; přerušovaná osa a vodicí čáry na hlavní silnici (bez kolize, končí 6 m před křižovatkou).
- `TerrainTextureLoader`: pás textur se načte jednou (cache) a sdílí se mezi terénem a silnicemi.

## 2026-11-01 – Textury terénu, křižovatky, mostovky, vizuální opravy
- `phase3(terrain)`: procedurální bezešvé textury terénu (`tools/texgen`, 9 vrstev, Texture2DArray) místo barev; prolínání hranic tříd mapy využití (4 texely + šum) – žádné zubaté pixely; zástavba = tráva/hlína/dlažba podle šumu; kámen triplanárně.
- `phase3(terrain)`: LOD0 v okruhu 1 chunku, LOD1/2 do 2/3 chunků; hrubé LOD berou minimum okolních vzorků → vzdálený terén už nevystupuje nad silnice a podklady budov (tmavé zubaté fleky na snímcích).
- `phase4(pipeline)`: plochy křižovatek (208, sjednocení pásů + vyplnění koutů, výška IDW z os silnic); mosty jen pro linie souběžné s osou mostu (silnice pod železničním mostem už není most); terén pod vodními plochami snížen o 1,2 m (ostrůvky v řece).
- `phase4(roads)`: mostovky (deska 0,8 m, římsa) a zábradlí (sloupky, madlo, střední tyč, kolize) pro silnice, cesty i železnici; triangulace křižovatek.
- Stíny: `shadow_normal_bias` 2,5 – pruhy na korunách stromů.

## 2026-10-31 – Opravy: budovy na svahu, křižovatky, mosty
- `phase2(pipeline)`: krok `flatten` – terén pod budovami srovnán na výšku podlahy (+3 m přechod) a podél silnic/železnice na výšku vozovky (mosty vynechány); původní terén v `dmr_grid_raw.npz`. Budovy mají `floor_y` (medián terénu + 15 cm) a `terrain_min`.
- `phase4(pipeline)`: mosty vedou lineárně mezi předmostími (místo výšky z DMP – ta obsahovala stromy a skoky), výšky silnic vyhlazené (9 m), příznaky `bridge`, `is_start`, `is_end`; silnice se už nemalují do mapy terénu (zubaté hrany).
- `phase5(buildings)`: vodorovný podklad (plinta) kolem budovy zapuštěný do terénu, podlaha podle `floor_y`, zdi sahají pod nejnižší terén.
- `phase4(roads)`: prodloužení konců silnic do křižovatek, zvednutí podle třídy (hlavní silnice překryje vedlejší), chodníky končí 7 m před křižovatkou, hlubší sukně.
- `phase6(vegetation)`: stromy vynechávají koridory silnic.

## 2026-10-31 – Fáze 6: vegetace a předměty
- `phase6(pipeline)`: krok `trees` – lokální maxima nDSM (okno 5 m, ≥ 3 m) mimo budovy/silnice/vodu → 92 760 stromů (výška, poloměr koruny, jehličnan/listnáč z tvaru koruny), binárně `vegetation/trees.bin` + index; krok `props` – lampy podél ulic s chodníky, auta podél ulic, lavičky (náměstí, parky), ploty po obvodu zahrad ZABAGED (bez úseků u budov a silnic).
- `phase6(vegetation)`: `VegetationStreamer` – MultiMesh kmenů a korun s barevnou variací, fade podle vzdálenosti, kolize kmenů blízko hráče.
- `phase6(props)`: `PropStreamer` – lampy, auta (barvy, kolize), lavičky, ploty (sloupky MultiMesh + latě, kolize).

## 2026-10-31 – Fáze 4: silnice, železnice, voda
- `phase4(pipeline)`: krok `roads` – linie ZABAGED zhuštěné na 1 m a položené na DMR, mosty z DMP (769 bodů), chodníky u ulic v zástavbě (319 úseků), rozdělení po chuncích do jednoho `roads/roads.json`; vodní plochy s hladinou z DMR (`water/water_areas.json`).
- `phase4(roads)`: `RoadMeshBuilder` (vozovka, obrubník 15 cm, chodník, štěrkové cesty, železniční lože + kolejnice + pražce MultiMesh, potoky), `RoadGeometry`, `RoadStreamer` (vlákna, rozpočet, kolize po površích → zvuk kroků).
- `phase4(water)`: `WaterLayer` (hladina Ploučnice a nádrží, animovaný shader), brodění = zpomalení hráče (`wading_speed_multiplier`) a kroky po vodě.

## 2026-10-31 – Volná kamera
- `debug(camera)`: `FreeCamera` (F4) – letová kamera s nastavitelnou rychlostí, streaming sleduje kameru, T = teleport hráče; akce `free_camera`, `free_camera_teleport`; v benesov_preview a terrain_test; údaje v debug overlay.

## 2026-10-31 – Výškopis a mapa na terénu
- `phase2(pipeline)`: `fetch_elevation_raster` (DMR 5G + DMP 1G z ImageServer ČÚZK, 1 m, s rezervou na rotaci), `geo/raster.py` (převzorkování do lokální mřížky), terén a povrch z rastru, výšky budov = P90 nDSM uvnitř půdorysu zmenšeného o 1 m, pata = P5 terénu, plochá střecha z rozpětí P90−P10; dlaždice terénu v balících ≤ 25 MB (`.r16pack` + offset); krok `landuse_map` (mapa využití 2 m/px, 14 tříd); 12 testů.
- `phase3(terrain)`: provider čte balíky; shader barví terén podle mapy využití (les, louka, pole, zahrada, voda, silnice, cesty, železnice, zástavba…); `LanduseMapLoader`.
- `phase5(buildings)`: max. sklon střechy 55° (ochrana před stromy v nDSM).
- `phase3(test)`: `benesov_preview.tscn` – skutečný terén Benešova (ChunkManager), mapa na terénu, budovy s reálnými výškami, spawn na náměstí Míru.

## 2026-10-31 – Fáze 2 (reálná data ČÚZK)
- `phase2(pipeline)`: kroky `fetch_cuzk` (RÚIAN KÚ + stavební objekty, 24 vrstev ZABAGED přes ArcGIS REST), `fetch_elevation` (ATOM DMR 5G/DMP 1G, 12 listů SM5 – čeká na doménu openzu), `origin` (náměstí Míru ze ZABAGED), `surface` (DMP mřížka), `buildings` (RÚIAN → záznamy po chuncích, archetyp z kódu využití, podlaží, vchod k nejbližší ulici, výšky z nDSM až s výškopisem), `vectors` (silnice/železnice/mosty/voda/landuse/zámky v lokálních souřadnicích), `preview` (PNG mapy), rozšířený `validate`; `geo/building_heights.py` + testy (10 testů celkem).
- `phase2(data)`: `data/processed/` – world_meta.json, 1 761 budov ve 109 chuncích, 1 081 linií, 611 ploch, preview_map.png, report.md.
- `phase5(streaming)`: `BuildingStreamer` (budovy po chuncích, vlákna, rozpočet), archetypy `industrial`, `office`; `tests/scenes/benesov_preview.tscn` – skutečný Benešov (zatím na rovině).

## 2026-10-31 – Fáze 5 (rozpracováno, syntetické půdorysy)
- `phase5(buildings)`: `BuildingData` (formát záznamu pipeline), `BuildingArchetype` + 8 archetypů (default, rodinný dům, vila, činžák, panelák, garáž, kůlna, obchod), `FootprintUtils`, `MeshArraysBuilder` (automatická orientace trojúhelníků), `BuildingGenerator` (zdi po podlažích a modulech, okna se sklem a ostěním, dveře na straně ke vchodu, sokl, podlaha, strop, střechy plochá/sedlová/valbová + fallback), `Building` (mesh po materiálech, oboustranná trimesh kolize, instance dveří).
- `phase5(test)`: `tests/scenes/buildings_test.tscn` nad syntetickými půdorysy (`tests/fixtures/buildings_synthetic`).

## 2026-10-31 – Fáze 3 (rozpracováno, bez reálných dat)
- `phase3(terrain)`: `TerrainProvider` (abstraktní rozhraní), `R16TerrainProvider` (tiles.json + .r16, cache s mutexem), `TerrainTileData`, `TerrainMeshBuilder` (LOD 1/2/4/8 m, sukně proti dírám), `TerrainChunk` (mesh + HeightMapShape3D jen blízko), `TerrainConfig` + `terrain_config.tres`, shader (šum + kámen na svazích, triplanar).
- `phase3(streaming)`: `ChunkManager` – okruh kolem hráče, WorkerThreadPool, priorita podle vzdálenosti a směru pohledu, rozpočet instanciace ms/snímek, uvolňování vzdálených chunků, synchronní `preload_around` pro spawn.
- `phase3(debug)`: `DebugOverlay` (F3) – FPS, draw calls, pozice lokálně + S-JTSK (`GeoFrame` z world_meta.json), chunk, počty chunků.
- `phase3(test)`: `tests/scenes/terrain_test.tscn` nad SYNTETICKÝMI dlaždicemi (`tests/fixtures/terrain_synthetic`, generátor v Pythonu, označeno `synthetic: true`).

## 2026-10-31 – Fáze 2 (rozpracováno)
- `phase2(pipeline)`: kostra `tools/geo_pipeline` – CLI `build_world.py`, `config.yaml`, kroky `fetch` (kontrola dat + návod), `terrain` (LAZ → 1 m mřížka → dlaždice .r16 256 m + 1 px, world_meta.json), `validate`; moduly `geo/krovak.py` (EPSG:5514 ↔ WGS84 v numpy), `geo/local_frame.py`, `geo/heightgrid.py`; 8 unit testů.

## 2026-10-31 – Fáze 0
- `phase0(project)`: převzaty `*.uid` soubory a normalizovaný `project.godot` z editoru 4.7.2 (výchozí hodnoty odstraněny editorem). Projekt ověřen v editoru: 0 chyb, 0 warningů. Tag `phase0-done`.
- `phase0(core)`: kostry autoloadů `EventBus`, `Settings`, `WorldConfig`, `GameState`, `SaveManager`; Resource `WorldConfigData` + `data/definitions/world_config.tres`; registrace v `project.godot`.
- `phase0(project)`: `project.godot` – okno 1920×1080, V-Sync zapnutý (přepínatelný v Settings), fyzika 60 Hz, explicitně Forward+, Input Map dle ADR-003, GDScript warningy na netypované/unsafe deklarace (vynucení statického typování).
- `phase0(structure)`: adresářová struktura dle MASTER_PROMPT 2.1, README v každé složce systému, `.gdignore` pro `tools/`, `data/raw/`, `data/cache/`; rozšířený `.gitignore` (data/raw, data/cache, Python). Dokumentační kostry v `docs/`.
- `phase0(init)`: import původního prázdného projektu (Godot 4.7, Forward+, Jolt) do gitu, tag `phase0-start`.
