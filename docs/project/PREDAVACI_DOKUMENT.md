# Předávací dokument – APGE (stav 4. 12. 2026, 23:50)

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

## 3. Co se udělalo v tomto sezení (ADR-347 – ADR-363, vydání 2026.12.36 – 2026.12.50)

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

Aktuální `APGE.exe` na PC = **2026.12.50** (build N=66). Další volné ADR: **364**.

## 4. Rozdělaná práce: ADR-364 – UI Theme „kompletní nástroj“

**Požadavek uživatele (vše zaškrtnuto):** návrh progress barů, inventáře, HUD, dialogů a titulků; pojmenované styly
(HealthBar, StaminaBar, BossBar…); textury a 9-slice; animace a stavy; živý náhled ve hře (testovací hodnoty);
ovládání gamepadem (focus, navigace, ikony tlačítek Xbox/PS/klávesnice); škálování a přístupnost; knihovna motivů;
komponenty do scény (Add Node).

**Hotovo (jen v cloudu + záloha `temp/wip/ui_theme_wip.tgz` na PC, NENÍ v živém zdroji ani v enginu):**
- `ui_theme/runtime/components/ui_comp.gd` – druhy komponent (`KINDS`: bar, inventory, crosshair, dialogue, subtitles,
  toast, prompt, compass, damage, minimap) s vlastnostmi pro automatický editor, výchozí pojmenované styly (`DEFAULTS`),
  `resolve(name, kind)`, barvy rolí (`@accent`, `@warning`, `@good`, `@track`…), ikony tlačítek (`glyph_for`, `draw_glyph`,
  `track` – poslední ovladač), 9-slice (`nine`), `anim()`, `set_preview_style()` pro náhled v nástroji.
- Komponenty (vše `@tool`, kreslí samy, skupina `apge_ui_comp`, `_restyle()`): `ui_bar.gd` (pruh / dílky / kruh / prstenec,
  gradient, textury, ikona, číslo, ghost, pulz), `ui_inventory.gd` (grid / list / case, rarity, počty, karta, váha, gamepad),
  `ui_crosshair.gd`, `ui_dialogue.gd` (jmenovka, portrét, psaní, volby), `ui_subtitles.gd`, `ui_toasts.gd`, `ui_prompt.gd`,
  `ui_compass.gd`, `ui_damage.gd`, `ui_minimap.gd`. Všechny se parsují; snímek galerie vypadal dobře (titulky opraveny po snímku).
- `core/ut_style.gd` – nové klíče stylu (`components`, `anim`, `focus`, `access`, `glyphs`, `hud`, `good`, `name`),
  `normalize` slučuje vnořené, `accessible(style, text_scale, high_contrast)`, focus styl pro gamepad v `build_theme`.
- `core/ut_templates.gd` – `COMPONENTS` (soubor → class_name), `HUD_ELEMENTS` (kotvy, posuny), `_comp()`, `place()`,
  `hud_offset()`, HUD z komponent, inventář z `UIInventory`, nová předloha `dialogue`, záložka Accessibility v Settings,
  `install_components()` (kopie do `res://ui/components` s doplněným `class_name` + `res://ui/scripts/ut_style.gd`).
- `runtime/ui_kit.gd` – `active_style`, animace tlačítek (hover / stisk), `focus_first` (gamepad), `animate_open`,
  `themes()`, `set_theme()`, `apply_access()` (velikost UI, písma, vysoký kontrast, ikony), `set_colorblind()` (shader).
- `runtime/hud.gd`, `inventory.gd`, nový `dialogue.gd`, `settings_menu.gd` (záložka Accessibility).

**Zbývá:**
1. Editor `ui/ut_screen.gd`: levý panel jako záložky **Theme / Components / Input & access / Library**;
   Components = seznam pojmenovaných stylů (přidat podle druhu, duplikovat, přejmenovat, smazat) + automatický editor
   vlastností z `UiComp.KINDS` (color s „Auto“, float, int, bool, enum, path, string, vec2); animace + focus v Theme;
   Library = motivy v `res://ui/themes` (nový, duplikovat, přejmenovat, smazat, nastavit aktivní, export / import JSON).
   V náhledu: předloha „Components“ (galerie), lišta testovacích hodnot (život, zásah, plný inventář, ovladač pro ikony,
   filtr pro barvoslepé), HUD – tažení prvků myší ukládá `style["hud"][název] = {"offset": Vector2, "visible": bool}`,
   pozadí „3D view (live)“ = `EditorInterface.get_editor_viewport_3d(0).get_texture()`, tlačítko „Install components“.
   Náhled musí volat `UiComp.set_preview_style(style)` a komponentám `set_animate_in_editor(true)` (UIBar).
2. Test: parse všech skriptů, snímky (galerie, HUD, inventář, dialog), `tests/ui_theme/ui_theme_test.gd` (na PC) spustit a upravit
   (HUD už nemá ProgressBar / CompassText), install_components + uložená předloha HUD v testovacím projektu (`--headless`).
3. Sync na PC (porovnat s `ut_orig` = stav PC před změnami), `gen_ui_theme.py`, build, nasazení, vydání **2026.12.51**,
   ADR-364 do docs.

Pracovní kopie v cloudu (pokud sezení přetrvá): `/home/claude/ut/ui_theme`, originál `/home/claude/ut_orig`,
testovací projekt `/home/claude/uttest`. Pokud cloud zmizí: rozbal `temp/wip/ui_theme_wip.tgz` z PC.

## 5. Další plán (z HANDBOOK)

Materials fáze 2 (víc vrstev terénu), voda Fluid Flux, DDGI čeká na test uživatele (RTX).
Otevřené / neověřené v GUI: prakticky všechny funkce ADR-347–363 (uživatel testuje průběžně a hlásí chyby).
