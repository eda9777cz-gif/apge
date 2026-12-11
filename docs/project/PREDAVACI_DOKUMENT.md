# Předávací dokument – APGE (stav 11. 12. 2026, po ADR-428)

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

**Hotovo (7. 12. 0:13–0:28) – ADR-373:** ikony editoru ze sady Gemini (761 nahrazeno, 106 ikon nástrojů zatím nezapojeno; chybí listy 14, 15, 28–38). 2026.12.60, nevydáno. **Další (zadání 0:28):** UI editoru modernější a čistší k novým ikonám; pak prohlížeč obsahu ve stylu UE.

**Hotovo (7. 12. 0:28–1:05) – ADR-374, 375:** vzhled UE5 + spodní lišta (Content Drawer, Cmd); prohlížeč obsahu ve stylu UE místo FileSystemu. 2026.12.61 (N=77), nevydáno na GitHub (ADR-373–375). Uživatel pak chtěl vypnout PC (vypnuto přes Start › Napájení). **Otevřené:** zbytek ikon (listy 14, 15, 28–38 z Gemini; 106 ikon nástrojů zapojit), ověření v GUI na Windows.

**Hotovo (7. 12. 20:09–20:40) – ADR-376:** FileSystem natvrdo pryč (vypnutý dok), Content první záložka, celá nabídka FileSystemu na pravém tlačítku prohlížeče. 2026.12.62 (N=78), nevydáno na GitHub (ADR-373–376).

**Hotovo (7. 12. 21:20–21:30) – ADR-377:** Pixel Studio jako Aseprite – výběr bez výplně (mravenci, úchyty), inkoust Shading, pozadí. 2026.12.63 (N=79), nevydáno na GitHub (ADR-373–377).

**Hotovo (7. 12. 22:10) – ADR-378:** šachovnice podle zoomu; 2026.12.64 (N=80). **Další (zadání 22:15):** „přidej veškeré funkce Aseprite, aby programy byly prakticky identické co se funkčnosti týče“ – rozsah a pořadí upřesnit s uživatelem.

**Rozpracováno – Pixel Studio jako Aseprite (zadání 22:15, odpovědi):** pořadí fází: 1 transformace a úpravy (ADR-379, hotovo, 2026.12.65), 2 nástroje a inkousty (ADR-380, hotovo, 2026.12.66), 3 tilemapy a slices (+ Tiled mode, import sprite sheetu, okno Preview; ADR-381, hotovo, 2026.12.67), 4 klávesové zkratky přesně jako Aseprite + okno pro vlastní. Vrstvy a timeline (skupiny, opacity / blend, linked cels, reference) uživatel zatím nevybral.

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


**Rozpracováno – APGE Paint (8. 12.):** návrh `docs/NAVRH_Paint.md` (fáze P1–P12, úplný seznam funkcí Krity v sekci 4b). Hotovo P1 + vlastní štětce (ADR-391, 2026.12.75) a P2 štětce (ADR-392, 2026.12.76: `core/pt_brush.gd` engine + tvary, `core/pt_stabilizer.gd`, `ui/pt_brush_editor.gd` F5, 25 předvoleb `PRESETS` v `ui/pt_screen.gd`, test `tests/paint/paint_p2_test.gd` 19 kontrol). P3 vrstvy (ADR-393, 2026.12.77: `core/pt_compositor.gd` skládání s režimy, skupiny / masky / ořez / zámek alfy / výplň v `core/pt_document.gd`, panel vrstev v `ui/pt_screen.gd`, test `paint_p3_test.gd` 29 kontrol; patch enginu pro alfu záložního bufferu). Další: P4 výběry a transformace (ikony `PtSel*`, `PtLasso`, `PtWand`, `PtTransform`, `PtMove`, `PtCrop` jsou v `paint/icons`). Test se pouští jako P1: zkopírovat `paint/` do `addons/apge_paint` testovacího projektu a `godot --path . -s tests/paint/paint_p2_test.gd` (xvfb + lavapipe). Grafika z Gemini je v `paint/icons`, `paint/brushes`, `paint/art`. Vydávat jen na GitHub (uživatel 8. 12.), před buildem zvýšit `module/apge_release_version.gen.h`.

**Hotovo (8. 12. ráno) – ADR-394 Paint P4 výběry a transformace** (2026.12.78, jen GitHub): `core/pt_select.gd` (výběr = maska v GPU vrstvě `doc.selection`, průchody shaderem, hůlka s vyplňováním na CPU), `core/pt_transform.gd` (plovoucí část + mřížka 16 × 16; volná / perspektiva / warp), `PtDocument` ořez / velikost / otočení celého obrazu + `capture_state` pro Zpět, `PtLayer.op` (vlastní shader, mnohoúhelník, mřížka) a ořez tahů výběrem v `COMMON`; nástroje a menu Select / Image v `ui/pt_screen.gd`, vstup a mravenci v `ui/pt_canvas.gd`; test `tests/paint/paint_p4_test.gd` (43 kontrol). **Další:** Paint P5 barvy a filtry (ikony `PtFilter*`, `PtPalette` v `paint/icons`). Pozn.: Linux build v cloudu potřebuje patch ADR-393, jinak P3 test hlásí 1 chybu (průhlednost skupiny).

**Hotovo (8. 12. dopoledne) – ADR-395 Paint P5 barvy a filtry** (2026.12.79, jen GitHub): `core/pt_filters.gd` (seznam `LIST`, shadery skládané z hlavičky + těla, průchody přes pomocné vrstvy výběru, míchání podle výběru), `ui/pt_curve_edit.gd`, `core/pt_palettes.gd` (kopie `px_palettes.gd` + vlastní palety v config editoru), v `ui/pt_screen.gd` menu Filter, okno filtru, `_color_extras` (popředí / pozadí, historie, palety); test `tests/paint/paint_p5_test.gd` (37 kontrol). **Další:** Paint P6 textury a hra (dlaždicování, export do res://textures, Send to Materials, export 2D / UI 9-slice).

**Hotovo (8. 12. dopoledne) – ADR-396 Paint P6 textury a hra** (2026.12.80, jen GitHub): `PtCanvas._tile_offsets` (otisky přes okraj), náhled 3 × 3 v `_draw`, `PtDocument.offset_image` / `seam_error`, `params._repeat` v `PtLayer` pro filtry, `core/pt_game.gd` (export textury, materiálu, spritu, UI 9-slice), okno `open_game_export` v `ui/pt_screen.gd`; hůlka je teď Q, W = Wrap Around; test `tests/paint/paint_p6_test.gd` (28 kontrol). **Další:** Paint P7 formáty (.kra import / export, .psd import / export, WebP / JPG s kvalitou).

**Hotovo (8. 12. odpoledne) – ADR-397 tlak pera + stabilizace** (2026.12.81, jen GitHub): `paint/core/pt_tablet.gd` (globální křivka `apge/tablet/pressure_curve`, ovladač, `is_pen`), odložený začátek tahu v `PtCanvas` (`_pending`, `_pressure_of`), náklon v `PtBrush` (`tilt_angle`, `tilt_size`), okno `open_tablet_settings` (menu Settings); Klay `core/klay_tablet.gd`, `KlayViewport` (`pressure`, `pen_mode`, `stabilizer`, `_paint_segment`), `KlayScreen` (`paint_pressure`, `_eff_size`, `_put`, `sculpt_pressure`); Landscape `apge_terrain_editor` (`_load_pressure_curve`, `_eff_radius`, `_eff_strength`, Stabilizer, `smooth_point`). Testy `tests/paint/paint_tablet_test.gd`, `tests/klay/klay_tablet_test.gd`. Další v Paintu: P7 formáty (.kra, .psd).

**Hotovo (8. 12. odpoledne) – ADR-398 domovská obrazovka Paintu** (2026.12.82): `_home_screen`, `_home_banner`, `_new_card`, `_recent_card`, `_thumb_of`, `new_from_clipboard` v `ui/pt_screen.gd`; test `tests/paint/paint_home_test.gd`. **Grafika z Gemini zapojena (2026.12.83):** `paint/art/home_hero.jpg` (pás, obsah vpravo, vlevo tma), `home_concept.jpg`, `home_texture.jpg`, `home_sprite.jpg`, `home_ui.jpg`, `home_custom.jpg`, `home_clipboard.jpg` (karty 16 : 10, z listu 3 × 2 rozřezat), `home_empty.png` (prázdný stav na pozadí #161618). Kód je načte sám (jen soubory do `paint/art`, `gen_paint.py`, build).

**Hotovo (8. 12. večer) – ADR-399 vektorové kreslení v Paintu** (2026.12.84, jen GitHub): nový `paint/core/pt_vector.gd` (tvary, obrys, výplň, čára, hit test, volná ruka, JSON, SVG); `PtLayer` druh `"vector"` + `shapes` + `render_vector()`; `PtDocument.add_vector_layer / vector_changed / rasterize_layer / set_view` (skládání v rozlišení obrazovky, `_vviews`, `_view_comps`), .ora `apge-vector`; `PtCompositor` režim pohledu (`view_mode`, `screen_item`); `PtCanvas` nástroje `vec_*` (`VEC_TOOLS`, `add_shape`, `finish_pen`, `vsel`, `vnode`, Zpět záznamy `shapes`); `PtScreen` lišta `_vec_options`, menu Layer 30–32, `export_svg`. Test `tests/paint/paint_vector_test.gd`. Předpoklady (uživatel neodpověděl): vektorové vrstvy v Paintu, .ora PNG + JSON, ostrost přes pohled v rozlišení obrazovky. **Oprava 2026.12.85:** lišta voleb se zalamuje (`_flowify`), lišta nástrojů v ScrollContainer. **Možná další:** text jako vektor, booleovské operace tvarů, import SVG, převod výběru na vektor, Paint P7 formáty (.kra, .psd).

**Hotovo (8. 12. večer) – ADR-400 Content: ostré náhledy pixel artu** (2026.12.86): `_pixel_preview` v `content_browser/ui/cb_browser.gd` – textury < 256 px zvětšené nejbližším sousedem.

**Hotovo (8. 12. večer) – ADR-401 rozbitý text u portů z Godotu** (2026.12.87): patch `text_server_fb.cpp` v `apply_apge_native.py` – kerning z FreeType / 64.

**Hotovo (8. 12. večer) – ADR-402 průběh stahování aktualizace** (2026.12.88): `th_updater.gd` `progress_changed`, `progress_text`, `_report_progress`; `th_screen.gd` `_upd_bar`, `_on_update_progress`; test `tests/tools_hub/updater_test.gd`.

**Rozpracováno (8. 12. 22:00, Claude) – Paint: „dokonči funkce a klávesové zkratky z Krity“.** Hotovo ADR-403 (2026.12.89): zkratky Krity `ui/pt_shortcuts.gd` (tabulka ACTIONS, okno úprav, `run_action` v `ui/pt_screen.gd`), rastrové nástroje `ui/pt_raster_tools.gd` + `core/pt_fill.gd` (výplň, přechod), multištětec / zrcadlení, pop-up paleta, test `tests/paint/paint_krita_test.gd` (33). Hotovo i ADR-404 (2026.12.90): vrstvy – Zpět pro strukturu (`capture_struct` / `restore_struct`, odpojené vrstvy `orphans` + `gc_orphans`), průchozí skupiny, zámek, 28 režimů, klon, styly vrstvy (`style_uniforms` v pt_compositor.gd), F3; test `paint_layers_test.gd` (32). Hotovo i ADR-405 (2026.12.91): `core/pt_formats.gd` (.kra / .psd), C++ `module/apge_paint_codec.*`, filtrové vrstvy (`PtCompositor.filter_shader`), autosave v `ui/pt_screen.gd`, test `paint_formats_test.gd` (21). Hotovo i ADR-406 (2026.12.92): `ui/pt_view_aids.gd` (`canvas.aids`) – mřížka, pravítka, vodítka, přichytávání, perspektivní pomocníci s přichytáváním tahů, reference, přehled; uloženo v .ora; test `paint_view_test.gd` (20). Hotovo i ADR-407 (2026.12.93): ikony a náhledy štětců z Gemini (Downloads\APGE\PaintStudio) rozřezané `cut_paint_gemini.py`, ikony v menu / typech pomocníků / zrcadlení; 15 náhledů pro enginy štětců P9 v brushes/ (zatím nezapojené). Hotovo i ADR-408 (2026.12.93): Klay v moderním vzhledu podle návrhu z Gemini (Downloads\APGE\Klay, `cut_klay_gemini.py`, `klay/icons/*.png`, `klay/art/`); chybí list ikon C (4 × 4) – až ho uživatel dodá, rozřezat. Testy Klay jsou na PC v `tests/klay/` (cloud: projekt s `klay/` jako `res://addons/apge_klay`); klay_mesh_test a klay_merge_tile_test selhávají i před ADR-408. Hotovo i ADR-409 (2026.12.94): Materials v moderním vzhledu (Downloads\APGE\MaterialsTool, `cut_materials_gemini.py`, `materials/icons/*.png`, `materials/art/`, jantarový akcent, pruh kanálů); odložené části návrhu viz ADR-409. ADR-410 (2026.12.95): oprava Save v Materials (`keep_compressed_buffer`), Export PNG, přetažení do pruhu kanálů; Content `_folder_icon` plné / prázdné složky – ikony z Gemini zapojené (`cut_content_gemini.py`); Tools Library ikony Klay / Materials. ADR-411 (2026.12.95): chování štětců v Paint (`pt_brush.gd` count, scatter_along, spacing_px / jitter, ratio_jitter, flip, barevná náhoda, fade_in / out, speed, pressure_min), editor štětců se 7 záložkami, 9 předvoleb, test `paint_brush_dyn_test.gd`. ADR-412: nový editor štětců (`pt_brush_editor.gd`: seznam předvoleb, kreslení do náhledu, hroty, křivka tlaku, `make_theme`), ikony Be*.png z Gemini. ADR-410 až 412 vydány jako 2026.12.95. ADR-413 (2026.12.96): Smart select / Remove / Cut Out (C++ `module/apge_paint_smart.*`, `pt_select.gd select_object`, `pt_canvas.gd remove_*`, `pt_screen.gd cut_out_object`), test `paint_smart_test.gd`. Linux build v cloudu se po změně příznaků staví celý (~25 min). Uživatel nechal v Downloads podrobnou dokumentaci „co dál přidat a vylepšit“ (vedle souboru „co přidat do enginu“) – použít, až dojde práce. ADR-414 (nevydáno): Paint se jmenuje **Tinkt** (viditelné jméno; interně dál paint/, Pt*, id „paint“). ADR-415 (nevydáno): Brikk nový vzhled (`cut_brikk_gemini.py`, Downloads\APGE\Brikk; `brikk/icons/*.png`, `brikk/art/` vč. předloh budov, katalogu oken a dveří a fotografických textur), `BkBuilding.GRID` je static var; testy Brikku v cloudu: projekt `vgtest` s `brikk/` jako `res://addons/apge_brikk` a `klay/` jako `res://addons/apge_klay` (193 kontrol). Windows exe s ADR-414 + 415 jako 2026.12.97 – vydat až na pokyn. Fáze Brikku podle volby uživatele 11. 12. hotové: ADR-416 (f) `structs` + nástroje Fence / Column / Balcony, ADR-417 (h) lišty a pásy, ADR-418 (a) zchátrání `decay` + shader `dk|`, ADR-419 (g) `OPENING_STYLES` + katalog a vlastní modely, ADR-420 (c) půdorys `set_plan_view` (Tab); testy `brikk_struct_test`, `brikk_decay_test`, `brikk_plan_catalog_test` (všech 12 testů Brikku = 241 kontrol). ADR-414–423 vydány jako 2026.12.97 (11. 12. 16:15); 421 = ikona nových projektů `brand/DefaultProjectIcon.svg`. ADR-424 (nevydáno): Story – nový zjednodušený vzhled (`story/ui/st_screen.gd`: režimy `_show_mode` / `_set_mode`, storyboard `_rebuild_board`, chat `_rebuild_chat` + `_insert_script_lines` / `_set_script_line`, postavy s portréty `_install_portrait`), test `tests/story/story_ui_test.gd` (cloud: projekt `/home/claude/sttest`, story jako `res://addons/apge_story`). ADR-425–427 (nevydáno): Particles se jmenuje **Embr** (viditelné jméno; interně particles/, Pt*), nový vzhled z Gemini (Downloads\APGE\Embr, `cut_embr_gemini.py`), fotografické textury `particles/art/textures` (při uložení `res://particles/textures/*.res`), vrstvy `effect["layers"]` se zpožděním (AnimationPlayer LayerDelays) a sub-emitorem, časová osa emitorů, `PtEffect.cost`, 6 nových předloh; test `tests/particles/embr_test.gd` (cloud: projekt `/home/claude/embtest`, particles jako `res://addons/apge_particles`). ADR-428 (nevydáno): Klay Sculpt jako v ZBrush – nativní jádro `module/apge_sculpt.*` (APGESculptMesh), `klay_sculpt.gd` je obal, `KlayDocument.to_sculpt` převádí přesně kostku / síť / skupinu (`KlayBuilder.element_soup`), `import_sculpt` modely z projektu, UI a klávesy ZBrush v `klay_screen.gd` (`_on_sculpt_input`, `_sculpt_dab`, `_sculpt_symmetry`, `_sculpt_key`); test `tests/klay/klay_zbrush_test.gd`. Možné další: úrovně dělení s přenosem detailu, ZRemesher, Move se symetrií, vlastní alfy, ikony štětců z Gemini. ADR-424–428 vydány jako 2026.12.98 (11. 12. 20:40); další vydání 2026.12.99 (před buildem zapsat do `apge_release_version.gen.h`). APGE.exe na PC se nepřepisuje – uživatel (11. 12. 16:17): „u mě na PC nepřepisuj, update to udělá“ (aktualizuje se přes Tools → Check for updates). Hotovo i ADR-422 (Materials → **Mattr**) a ADR-423 (World → **Atlass**: horní lišta, lišta sekcí s ikonami, mapa uprostřed, karty vpravo; Generate restylováno; grafika `cut_mattr_atlass_gemini.py` z Downloads\APGE\MaterialsTool a WorldTool). Snímky editoru jdou v cloudu: projekt `/home/claude/edshot` s pluginem `addons/shot` (proměnná SHOT_SCREENS, např. `tool=world.4.gen`), `godot -e` přes xvfb. Možné další v Atlass: vrstvy mapy (biomy / regiony / silnice / voda) a 3D náhled přímo v Overview, malba biomů přímo v Overview. Možné další: kulaté / obloukové / arkýřové okno (teď přes Klay), díry ve zdech u ruin, předlohy budov (náhledy jsou v `brikk/art/templates`), více fotografických tapet a obkladů z Gemini. Pořadí dalších částí: (P7 hotovo) → P8 formáty (.kra, .psd, autosave) → (P8 pomocníci hotovo) → P9 enginy štětců (wash, senzory, spray / hatching…, .kpp / .abr) → P11 zbytek filtrů → P12 animace. Testy: Linux build v cloudu, `godot --path <proj> -s tests/paint/paint_*_test.gd` přes xvfb + lavapipe (všech 13 testů, 326 kontrol prochází).
