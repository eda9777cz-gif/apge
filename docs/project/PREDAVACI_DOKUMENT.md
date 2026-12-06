# Předávací dokument – APGE (stav 6. 12. 2026, po ADR-372)

Pro další model / sezení. Kompletní kontext je v `docs/HANDBOOK.md` (co je APGE, kde je kód, build, nasazení,
pravidla), `docs/RELEASING.md` (vydání), `docs/APGE.md` (živý stav) a `docs/DECISIONS.md` (všechna ADR).
Tento dokument shrnuje poslední sezení (ADR-347 až ADR-364) a rozdělanou práci.

## 1. Projekt v kostce

- **APGE** = fork Godot 4.7.2 (vlastní engine uživatele, horor / PS1 styl, otevřený svět). Zdroj na PC:
  `C:\Users\edabr\Documents\zombie-survival` (v device_bash `~/mnt/zombie-survival`). Nástroje enginu jsou
  vestavěné GDScript karty (Klay, Brikk, Materials, Pixel Studio, Sky, Cutscenes, UI Theme, World, Story…)
  v `tools/engine_build/apge_native/<nástroj>/`, do enginu se balí generátory `gen_<nástroj>.py` do
  `module/apge_<nástroj>_files.gen.h`. C++ modul: `tools/engine_build/apge_native/module/`.
  Změny jádra Godotu jsou patche v `tools/engine_build/apge_native/apply_apge_native.py` (funkce `patch(rel, old, new)`).
- **Uživatel** píše česky, chce stručné odpovědi; co není ověřené v GUI, označit „neověřeno v GUI“; u nejasností se ptát
  (AskUserQuestion); funkce dobře promyšlené, optimalizované a jednoduché na použití. Po každé funkci vydání na GitHubu.
- **Veřejné repo** `eda9777cz-gif/apge`: jen vydání, dokumentace a skripty vydávání – nikdy zdroj enginu, projekty,
  assety ani tajné údaje; nedávat `docs/project/_archiv`.
- **Bezpečnost:** nikdy nepsat hesla / tokeny; mazat lze jen v zombie-survival (jinak přesun do `temp/_to_delete/`);
  přístup do `C:\Users\edabr\Documents\testovaci-projekt` byl odepřen – neobcházet. PC nevypínat.

## 2. Pracovní postup (ověřený, každé vydání)

1. Úprava zdrojů v cloudu (pracovní kopie), test headless / xvfb (`godot.linuxbsd.editor.x86_64 --headless --path <proj> --script <test>`,
   snímky přes `xvfb-run … --rendering-driver opengl3` nebo `vulkan` pro Decaly).
2. Před přepsáním souboru na PC: `device_stage_files` (kvůli `mtimeMs`), porovnat PC verzi (bez CR) s cloudovým originálem,
   pak `device_commit_files` s `expectedMtimeMs`.
3. Na PC: `python3 gen_<nástroj>.py` (device_bash v `tools/engine_build/apge_native`), `.gen.h` zkopírovat do `temp`,
   stáhnout, `tr -d '\r'` do cloudového modulu `/home/claude/eng/godot-4.7.2-stable/modules/apge/`.
4. Windows build v cloudu (`scons … platform=windows use_mingw=yes …`, viz HANDBOOK), starý exe nejdřív odsunout.
5. Nasazení: `xz` + `split -b 20m` → `temp/exepartsN/` → na PC `cat | xz -d > APGE_novy.exe`, `mv -f` přes `APGE.exe`
   (když „Permission denied“, starý přesunout do `temp/_to_delete/APGE_oldN.exe`), `apge_version.txt`, docs tgz.
6. Vydání: `release/make_release.sh`, CHANGELOG, větev `upload/<verze>`, ověřit `gh api …/releases/latest`.
7. Docs na PC za každou funkci: ADR do `docs/DECISIONS.md`, řádek do `docs/APGE.md` (za „Poslední úprava …“),
   `docs/HANDBOOK.md` (Stav k …, poslední použité ADR, řádek vydání).

## 3. Co se udělalo v tomto sezení (ADR-347 – ADR-365, vydání 2026.12.36 – 2026.12.52)

| ADR | Vydání | Obsah |
|---|---|---|
| 347 | .36 | Generátor světa fáze B – mraky, déšť, barva vody podle biomu |
| 348 | .37 | Generátor světa fáze C – létající ostrovy a jeskyně (3D Perlin, surface nets, `.vxm`, rampy) |
| 349 | .38 | Klay – export uloží i `.klay`, Merge ploch, rovné UV, textura v metrech |
| 350 | .38 | Materials z fotek – vyrovnání světla, navázání řezem, hloubka z fotky |
| 351 | .39 | Silnice s pruhy, čarami, chodníky, značením (Terrain editor › Road, `APGERoadProfile`) |
| 352 | .40 | Nové UI karty World |
| 353 | .41 | Materials – knihovna (pravé tlačítko, kategorie = složky, mazání fotek) |
| 354 | .42 | Klay – výřez zóny, Deepen / Raise, Tile m s více volbami, panel textur pod pohledem |
| 355 | .43 | Klay export – textura uvnitř GLB (opakovaný export bez zamčené PNG) |
| 356 | .44 | Materials – mazání rovnou (bez okna Windows), odložené mazání zamčených souborů |
| 357 | .45 | Pixel Studio – pravé tlačítko na spritu; Tools – police Experimental (UI Theme, Food Chain, Vehicles) |
| 358 | .46 | Silnice – užší pruh v liště 3D (Inspector šel roztáhnout) |
| 359 | .46 | Terrain editor › Place drží ručně nastavenou velikost / rotaci, T = zase náhodně |
| 360 | .47 | Brikk – paleta textur, tilování v klíči (`#t=…`), celé materiály `.tres`, panel Floors, „From model…“ (budova z Klay / .glb), promítané dekály (Decal, vrstva 20) |
| 361 | .48 | Náhled prostředí jde vypnout i se WorldEnvironment (patch Node3DEditor), vlastní siluety v Sky, World přes celé okno, Cutscenes „End with“, Pixel Studio podbarvený výběr |
| 362 | .49 | Klay – mazání / přejmenování / duplikace modelů na úvodní obrazovce, přetažení textury na plochu (pick podle myši) |
| 363 | .50 | Klay – T-spoje (díry po posunu rozdělené plochy), Split Rows / Columns, karta nástrojů sítě |
| 364 | .51 | UI Theme kompletní – komponenty (bary, inventář, HUD, dialogy, titulky…), pojmenované styly, gamepad, přístupnost, knihovna motivů, Install components |
| 365 | .52 | UI Theme – čistý minimalistický vzhled komponent (tenké pruhy, bez rámečků, stíny textu) |

| 366 | .53 | Materials fáze 2 – až 28 vlastních vrstev terénu (mapa indexů, Texture2DArray), Landscape › Paint › Custom layers, Materials › Terrain layers › Custom layers (sezení 5. 12. večer) |

| 367 | (.54) | Brikk – Sculpt bloky (push / pull ploch myší, Ctrl+tah = nový blok); nasazeno, **na GitHub nevydáno – uživatel řekne kdy** |

| 368 | (.55) | Landscape moderně (vzhled, sekce, Recent, zkratky 1–9, tvary štětce, 3D kurzor) + Brikk Sculpt bez sekání; nasazeno, **nevydáno** |

Aktuální `APGE.exe` na PC = **2026.12.55** (build N=71, md5 7449f4fb…; na GitHubu poslední vydání 2026.12.53). Další volné ADR: **369**, další build N=72. Až uživatel dovolí: vydat poslední exe (obsahuje ADR-367 a 368) + docs do repa.
**Hotovo (zadání 5. 12. 22:13) – ADR-369:** sekce **Wind** ve StandardMaterial3D (ohyb kmene, větve, chvění listů, poryvy z počasí přes `weather_wind`, nebo pevný směr) a tráva z karet s texturou (`APGEGrassLayer.card_mode`, atlas až 4 × 4 druhů s `species_weights`, uzel `APGEGrassPatch` mimo terén, Landscape › Scatter přijme vrstvu trávy). Nasazeno jako 2026.12.56 (N=72), **na GitHub nevydáno (ADR-367–369 čekají na pokyn)**; neověřeno v GUI.

**Hotovo (hlášení 5. 12. 23:43–23:46) – ADR-370:** Materials se při otevření sekal (synchronní načítání 4K textur pro náhledy) → cache náhledů a dopočet po snímcích; okno From photo: malé rohy, zoom, lupa, šipky, mřížka vzoru, bezešvé řezem, vyrovnání světla, náhled dlaždic. Nasazeno jako 2026.12.57 (N=73), na GitHub nevydáno (ADR-367–370 čekají na pokyn); neověřeno v GUI. Uživatel pak chtěl vypnout PC.

**Hotovo (hlášení 6. 12. 20:29–20:33) – ADR-371:** Materials se načítal minutu a hlásil „Unable to write … _pending_delete.txt“; From photo bylo mimo obrazovku. Opraveno (viz DECISIONS). Nové exe je `APGE_novy.exe` – výměnu dělá `APGE_aktualizovat.bat` (při nasazení engine běžel). Pokud uživatel bat nespustil, APGE.exe je pořád 2026.12.57. Na GitHub nevydáno (ADR-367–371).

**Hotovo (6. 12. 23:29–23:30) – ADR-372:** pád po exportu z Klay (Landscape ghost), nový generátor hloubky z fotky; 2026.12.59, vydáno na GitHub (ADR-367–372). **Další (zadání 23:39–23:41, odpovědi):** prohlížeč obsahu ve stylu UE – nahradí FileSystem; strom složek + mřížka dlaždic, filtry a hledání, kolekce a oblíbené, velikost dlaždic + seznam; statické náhledy modelů a textur v dlaždicích; prompt pro Gemini na ikony + jejich zapojení, až je uživatel pošle.

Pozn. (5. 12.): cloudový strom byl ve stavu ADR-332 – na začátku sezení se celé `tools/engine_build/apge_native` a `tests/` stáhly z PC a znovu se spustil `apply_apge_native.py` (opraven druhý patch ADR-361, viz ADR-366); Windows build pak běžel celý.

## 4. UI Theme (ADR-364, 365) – hotovo, co vědět

Detaily v ADR-364. Komponenty jsou v `ui_theme/runtime/components/` (`ui_comp.gd` = druhy `KINDS`, výchozí styly
`DEFAULTS`, `resolve`, role barev, ikony tlačítek `glyph_for` / `draw_glyph`, `set_preview_style` pro náhled).
Editor `ui/ut_screen.gd`: záložky Theme / Components / Input & access / Library, předloha Components, lišta Test
(`_apply_test_values`, `_apply_colorblind`), tažení HUD (`_setup_hud_drag` → `style.hud`), Install components.
Testy: `tests/ui_theme/ui_theme_test.gd` a `ui_theme_v2_test.gd` (projekt s `ui_theme` jako `res://addons/apge_ui_theme`,
spouštět přes `xvfb-run … --rendering-driver opengl3`). Neověřeno v GUI na Windows – čekat na hlášení uživatele.
Vzhled komponent je od ADR-365 minimalistický (výchozí hodnoty v `ui_comp.gd`). Možná vylepšení: náhled vlastních textur 9-slice s ořezem myší, víc předloh inventáře, nápovědy pro Steam Deck.

## 5. Další plán (z HANDBOOK)

Materials fáze 2 (víc vrstev terénu), voda Fluid Flux, DDGI čeká na test uživatele (RTX).
Otevřené / neověřené v GUI: prakticky všechny funkce ADR-347–365 (uživatel testuje průběžně a hlásí chyby).

## 6. Nedokončené práce na enginu (pokračovat)

Uživatel chce, aby další model pokračoval v nedokončených pracích. Podle `docs/APGE.md` (sekce 7 a otevřené body) a HANDBOOK:
- ~~Materials fáze 2~~ – **hotovo (ADR-366)**. Možná pokračování: automatická pravidla pro vlastní vrstvy (sklon / výška / šum jako u základních), vlastní vrstvy na streamovaném terénu (geodata), biomy generátoru světa s vlastními vrstvami.
- **Voda Fluid Flux** – **odložena uživatelem (5. 12.)**, nezačato. Zvolený rozsah: simulace mělké vody na GPU kolem kamery (~200 × 200 m: proudění po terénu, vlny, překážky, vlny od hráče a aut), počasí (déšť plní, sucho a teplota vypařují), pěna, kaustiky, mokré okraje. Zapečené proudění řek (flow mapa) uživatel nezvolil. Před začátkem se znovu zeptat.
- **APGE Voxel (návrh, 5. 12.)** – volba renderu při zakládání projektu, mikrovoxely 10 cm (styl Lay of the Land). Uživatel chtěl zatím **jen dokumentaci**: `docs/NAVRH_Voxel.md` (rozhodnutí, architektura, fáze, výkon, rizika, fyzika do budoucna). Prototyp jádra (nespuštěný) v `tools/engine_build/apge_native/_drafts/voxel_adr367/`. Před implementací potvrdit dohled / LOD a rozsah fáze 1.
- **DDGI (ADR-345)** – čeká na test uživatele na RTX; po hlášení ladit.
- Chyby, které uživatel nahlásí z GUI testů posledních vydání (ADR-347–365).
Před začátkem velké funkce se zeptat (AskUserQuestion) a navrhnout možnosti.
