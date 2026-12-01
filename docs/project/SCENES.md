# Scény a resources (ADR-120)

Scény a resources fungují podobně jako v Godotu, ale jsou součástí enginu APGE: patří projektu, upravují
se v editoru projektu (záložka **🎬 Scény**) a běží i v exportované hře. Spolupracují se skripty Studio C
i s vizuálními skripty (`docs/SCRIPTING.md`).

Obsah: [Scéna](#scéna) · [Typy uzlů](#typy-uzlů) · [Editor scén](#editor-scén) · [Skript na uzlu](#skript-na-uzlu) ·
[Resources](#resources) · [Scény ve světě a ze skriptu](#scény-ve-světě-a-ze-skriptu) · [Formát souborů](#formát-souborů) ·
[Jak to funguje uvnitř](#jak-to-funguje-uvnitř) · [Omezení](#omezení)

---

## Scéna

Scéna = **strom uzlů** uložený v `scenes/<cesta>.sscn`. Každý uzel má jméno, typ, transformaci (poloha, natočení ve
stupních, měřítko), viditelnost, vlastnosti svého typu, volitelný **skript** a hodnoty jeho **exportovaných
proměnných**. Scénu lze vložit do jiné scény (**instance**), položit v editoru mapy nebo vytvořit ze skriptu.

| Godot | APGE |
|---|---|
| `.tscn`, Node3D, MeshInstance3D, OmniLight3D… | `.sscn`, uzly Node3D, Model, Shape, Light… (níže) |
| instance scény | uzel **Instance** = kořen vložené scény s vlastním jménem, polohou a přepsanými exporty |
| `@export var` | `export float rychlost = 2;` v C (ve vizuálním skriptu zaškrtnout *export*) |
| `$Svetlo`, `get_node("../X")` | `node_get(self, "Svetlo")`, `node_get(self, "../X")` |
| `_ready`, `_process`, signály | `on_ready(self)`, `on_process(self, dt)`, `on_used`, `on_trigger_enter`, `on_message` |
| `Resource` s `class_name` | `resource struct Zbran { … };` v C + soubor `resources/*.sres` |
| `load("res://x.tres")` | `Zbran z = load_resource("zbrane/pistole.sres");` |

## Typy uzlů

**World (🌍 Svět)** – celý streamovaný svět projektu; ve scéně zapne editor mapy (ADR-123).


| Typ | Co dělá | Vlastnosti |
|---|---|---|
| ○ **Node3D** | prázdný uzel – skupina, pivot, nosič skriptu | – |
| ▣ **Model** | model z katalogu editoru mapy (modely projektu, nábytek, vlastní GLB) | model, materiál (Material), kolize none/box |
| ◆ **Shape** | jednoduchý tvar: kvádr, koule, válec, kapsle, rovina | tvar, rozměr, barva, materiál, kolize |
| ✺ **Light** | bodové / kuželové světlo | druh, barva, síla, dosah, úhel, stíny, svítí |
| ♪ **Sound** | zvuk v prostoru (.ogg/.wav/.mp3 v projektu nebo res://) | zvuk, hlasitost, slyšet do, hrát hned, opakovat |
| T **Label3D** | text ve světě | text, výška písma, barva, natáčet ke kameře |
| ▢ **Collision** | neviditelná pevná překážka | kvádr/koule, rozměr, zapnuto |
| ☝ **Interactable** | hráč na oblast zamíří a použije ji → `on_used` | výzva, oblast, gesto rukou, zapnuto |
| ⬚ **Trigger** | oblast: vstup/odchod hráče či jiného těla → `on_trigger_enter/exit` | oblast, reaguje na, zapnuto |
| ✛ **Marker** | bod pro skripty (spawn, cíl) – ve hře neviditelný | štítek |
| ⧉ **Instance** | vložená jiná scéna | scéna |
| ⛰ **Terrain** | terén ze seedu (šum Perlin/Simplex/Value/Cellular, fraktál), streaming kolem kamery s LOD a kolizí | seed, šum, fraktál, velikost útvarů, převýšení, ostrost, zkroucení, terasy, velikost světa, ostrov, voda, barvy |

### 2D a UI uzly (ADR-124)

Scéna s kořenem **Uzel 2D** nebo **Uzel UI** se upravuje na obrazovce **2D** (Scéna → Nová scéna → 3D / 2D /
Rozhraní UI). Uzel je přímo třída Godotu, takže má i její signály.

| Typ | Třída | Signály | Vlastnosti |
|---|---|---|---|
| ▭ **Control** (Uzel UI) | Control | mouse_entered/exited, resized | + společné: **ukotvení**, **velikost**, bublina |
| ▦ **Panel** | Panel | | barva, průhlednost, rámeček, zaoblení |
| ■ **ColorRect** | ColorRect | | barva, průhlednost |
| A **Label** | Label | | text, písmo, barva, zarovnání, zalamování, obrys |
| ⏺ **Button** | Button | **pressed**, toggled | text, písmo, přepínač, stisknuté, neaktivní |
| ☑ **CheckBox** | CheckBox | toggled | text, zaškrtnuto |
| 🖼 **TextureRect** (Obrázek) | TextureRect | | obrázek, roztažení, tónování |
| ▰ **ProgressBar** | ProgressBar | | hodnota, min, max, barva |
| ⊸ **Slider** | HSlider | value_changed | hodnota, min, max, krok |
| ⌨ **LineEdit** | LineEdit | text_changed, text_submitted | text, nápověda, písmo |
| ⇕ ⇔ ▦ ⬚ **VBox, HBox, Grid, Margin** | kontejnery | | mezera, zarovnání / sloupce / okraj |
| 🗺 **Minimapa** | Control + mapa světa | | měřítko, sledovat hráče |
| ○ **Node2D** | Node2D | | vrstva Z |
| 🖼 **Sprite2D** | Sprite2D | | obrázek, tónování, snímky animace |
| ◆ **Tvar 2D** | Node2D | | obdélník/kruh, rozměr, barva, kolize |
| ▦ **Dlaždicová mapa** | TileMapLayer | | sada (obrázek), velikost dlaždice, pevné dlaždice |
| ▢ **Kolize 2D** | StaticBody2D | | tvar, rozměr |
| ⬚ **Oblast 2D** | Area2D | body_entered/exited | tvar, rozměr |
| ☺ **Postava 2D** | CharacterBody2D | | ovládání (žádné / shora / plošinovka), rychlost, skok, gravitace |
| ◫ **Kamera 2D** | Camera2D | | přiblížení, aktivní, plynulost |
| ✺ **Světlo 2D**, ♪ **Zvuk 2D** | PointLight2D, AudioStreamPlayer2D | finished (zvuk) | barva, síla, dosah / zvuk |

**Kotvy UI:** poloha (Odsazení) se měří od kotvy – u kotvy vpravo/dole od pravého/dolního okraje, u středu od
středu, u roztažení (`*_wide`, `full_rect`) je to okraj z obou stran. V kontejneru (sloupec, řádek, mřížka) je
velikost nejmenší velikostí a o poloze rozhoduje kontejner.

**Obrazovka 2D:** prostřední/pravé tlačítko posouvá, kolečko přibližuje, levé vybírá a táhne (Shift = jedna osa),
R otáčí, F zaměří; fialový rámeček je obrazovka 1920×1080, ke které se vztahují kotvy. **Dlaždicová mapa:** vyber
uzel → dole paleta; levé kreslí, pravé maže (🧽 Guma). **Scéna s uzlem Svět** ukazuje ve 2D plán světa (regiony,
silnice, voda, půdorysy budov).

**Ve hře:** `Node hud = ui_show("hud");` vytvoří scénu UI/2D ve vrstvě nad hrou (zavře `node_destroy(hud)`),
`ui_mouse(true)` ukáže kurzor na klikání, texty a hodnoty mění `node_set_string(n, "text", …)` /
`node_set_float(n, "value", …)`. Scéna UI jako autoload je HUD po celou hru.

Typy a jejich vlastnosti jsou na jednom místě: `systems/scenes/scene_node_types.gd` (nový typ = záznam tam +
stavba v `SceneBuilder.build_parts`).

## Editor scén

**Strom jako v Godotu (ADR-126):** pravé tlačítko na uzel = kontextové menu (přidat podřízený uzel, instance scény,
přejmenovat F2, změnit typ, připojit skript C/GD, duplikovat, kopírovat/vyjmout/vložit Ctrl+C/X/V, uložit větev
jako scénu, udělat kořenem, skrýt/zobrazit, smazat); **Ctrl+A** = dialog Vytvořit nový uzel s hledáním; oko
u položky = viditelnost; nad stromem filtr uzlů.

Obrazovka **3D** editoru projektu (rozložení jako v Godotu, ADR-123): dok **Scéna** (strom), **Soubory**,
**Inspektor**, **Uzel** (signály, skupiny – ADR-122). Uzel **🌍 Svět** ve scéně přepne 3D na editor mapy světa.
- **Soubory** – scény a resources projektu; **＋ Scéna**, **＋ Resource**, ✕ smazat.
- **Scéna** – strom uzlů: **＋ Uzel** (pod vybraný), **⧉** instance jiné scény (smyčky se nenabízejí),
  **⎘** duplikovat, **▲▼** pořadí, **✕** smazat; **tažením** uzel přesuneš pod jiný uzel nebo mezi sourozence.
- **3D náhled** – pravé tlačítko otáčí, prostřední posouvá, kolečko přibližuje, levé vybírá; tažením vybraného
  uzlu ho posuneš po vodorovné rovině (se **Shift** nahoru/dolů), **Mřížka 0,25 m** přichytává. Pomocné tvary:
  světla, zvuky a značky jako kříže/kroužky, kolize oranžově, spouště zeleně, interakce tyrkysově.
- **Inspektor** – jméno, transformace, vlastnosti typu, skript (výběr, **＋ Nový skript**, **✎ Otevřít**)
  a **exportované proměnné** skriptu; změněná hodnota je oranžová, **↺** vrátí výchozí hodnotu ze skriptu.
- Klávesy: **Ctrl+S** uložit, **Ctrl+Z / Ctrl+Y** zpět/znovu, **Ctrl+D** duplikovat, **Delete** smazat,
  **R / Shift+R** otočit o 15°, **F** zaměřit.

## Skript na uzlu

Skript připojený k uzlu (C, vizuální nebo GDScript) dostane **vlastní instanci** – každý uzel má své globální
proměnné. **GDScript** (`extends Node3D`) se připojí přímo k uzlu Godotu: self je uzel, `_ready`/`_process` jsou
nativní a události níže jsou metody bez parametru self (`func on_used(source: Node3D)`) – viz `docs/SCRIPTING.md#gdscript`.
Události skriptu uzlu (`self` = uzel, ke kterému je skript připojený):

| Událost | Kdy |
|---|---|
| `void on_ready(Node self)` | scéna je ve světě; děti dřív než rodič; exporty už jsou nastavené |
| `void on_process(Node self, float dt)` | každý snímek (jen když ji skript definuje) |
| `void on_used(Node self, Node source)` | hráč použil uzel Interactable `source` (skript na něm nebo na nejbližším předkovi) |
| `void on_trigger_enter(Node self, Node body, Node trigger)` | do spouště vstoupil hráč nebo jiné tělo (`body == player_node()`) |
| `void on_trigger_exit(Node self, Node body, Node trigger)` | ze spouště odešel |
| `void on_message(Node self, const char* message, int value)` | jiný skript poslal `node_send(uzel, "zprava", 1)` |
| `void on_exit(Node self)` | uzel se odstraňuje (`node_destroy`, uvolnění chunku) |

Skript uzlu dostává i **globální události** (`on_hour`, `on_noise`, `on_timer`, `on_event`…). Skripty připojené
k uzlům se nespouštějí jako globální skripty projektu.

```c
#include <studio.h>
export float sila = 3.0;     // inspektor: číslo
export Node svetlo;          // inspektor: výběr uzlu (cesta relativní k tomuto uzlu)
export Zbran zbran;          // inspektor: výběr resource typu Zbran

void on_ready(Node self) {
    node_set_float(svetlo, "energy", sila);
    printf("%s nese %s (%.0f)\n", node_name(self), zbran.nazev, zbran.poskozeni);
}

void on_used(Node self, Node source) {
    node_set_bool(svetlo, "enabled", !node_get_bool(svetlo, "enabled"));
    sound_play(node_get(self, "Cvak"));
}
```

**Exportovat** jde `int`, `float`, `bool`, řetězec, `Vec3` (jméno s *color/barva* = výběr barvy), `Node` / `Entity`
(výběr uzlu scény) a `resource struct` (výběr souboru .sres). Ve vizuálním skriptu: proměnná → zaškrtnout *export*,
typ `node` pro uzel.

**Funkce uzlů** (`docs/STUDIO_C_API.md`, kategorie Scény a uzly): `scene_instantiate`, `node_get`, `node_find`,
`node_parent`, `node_child_count`, `node_child`, `node_name`, `node_type`, polohy, natočení, měřítko,
`node_set_visible`, `node_destroy`, `node_set_*/node_get_*` (float, int, bool, string, vec3 – jména vlastností
z tabulky typů, např. `"energy"`, `"enabled"`, `"text"`, `"color"`, `"size"`), `node_send`, `sound_play`,
`sound_stop`, `player_node`. `Node` je číslo entity, takže fungují i `entity_*`.

## Resources

Resource = datový soubor `resources/<cesta>.sres` s typovanými hodnotami. **Typ** je `resource struct` v C
kdekoli ve skriptech projektu – nejlépe v hlavičce (Skripty → **Nový → Typy resources (.h)**) – nebo GDScript třída
`extends StudioResource` s `@export` proměnnými (Skripty → Nový → GDScript – typ resource). Oba druhy typů jsou
rovnocenné: stejný inspektor, stejné soubory, načtení v C i GDScriptu:

```c
resource struct Zbran {
    const char* nazev;
    float poskozeni;
    int naboje;
    Vec3 barva;              // výběr barvy v inspektoru
    Statistiky stat;         // vnořená struktura = skupina v inspektoru
    int davky[3];            // pole = seznam hodnot
};
```

- Typ je dostupný **ve všech skriptech bez #include** (`Zbran z = load_resource("zbrane/pistole.sres");`).
  Přiřazení do jiného typu je chyba za běhu (zpráva v konzoli), chybějící pole mají výchozí hodnoty.
- **Vestavěný typ `Material`** (barva, textura, vyzařování, neosvětlený, průhlednost) používají uzly Model a Shape;
  inspektor ukazuje náhled na kouli a krychli.
- Vizuální skripty čtou resources funkcemi `res_int`, `res_float`, `res_bool`, `res_string`, `res_vec3`
  (`res_float("zbrane/pistole.sres", "poskozeni")`, vnořené pole `"stat.sila"`), C může totéž.
- Editor: ＋ Resource → typ + jméno; hodnoty v inspektoru; Ctrl+S uloží.

## Scény ve světě a ze skriptu

- **Editor mapy** → prohlížeč modelů → kategorie **Scény** (asset `scene:<cesta>`): scénu položíš jako model.
  V editoru je vidět vzhled scény; ve hře ji `StudioCHost` postaví živou (skripty, světla, interakce, spouště) při
  načtení chunku a odstraní při jeho uvolnění (`on_exit`).
- **Ze skriptu:** `Node n = scene_instantiate("domy/chata", vec3(x, 0, z), 90);` (y = 0 → na terén).
- Změna scény v záložce Scény se v editoru mapy projeví po návratu na záložku Mapa (katalog i vzhled se obnoví).

## Formát souborů

```json
{"format": 1, "root": {
  "name": "Lampa", "type": "Node3D", "position": [0, 0, 0], "rotation": [0, 0, 0], "scale": [1, 1, 1],
  "visible": true, "props": {}, "script": "scripts/lampa.c",
  "vars": {"sila": 5.0, "svetlo": "Svetlo", "zbran": "zbrane/pistole.sres"},
  "children": [
    {"name": "Svetlo", "type": "Light", "position": [0, 2.5, 0], "props": {"energy": 2.0, "color": [1, 0.8, 0.5]}, "children": []},
    {"name": "Lampa2", "type": "Instance", "props": {"scene": "lampa.sscn"}, "vars": {"sila": 1.0}, "children": []}
  ]}}
```
```json
{"format": 1, "type": "Zbran", "values": {"nazev": "Pistole", "poskozeni": 12.5, "naboje": 8}}
```
Cesty scén jsou relativní ke `scenes/`, resources k `resources/`, skripty ke kořeni projektu (`scripts/…`).
Hodnoty `vars` typu Node jsou cesty relativní k uzlu se skriptem.

## Jak to funguje uvnitř

```
scenes/*.sscn ─ SceneLibrary (načtení, mezipaměť, uložení) ─► SceneBuilder (režim GAME | EDITOR | VISUAL)
   uzel = Node3D „holder“ + typové části (_mesh, _light, _body, _area, _sound, _label) + děti scény
   Instance = kořen vložené scény (sloučená definice), ochrana proti smyčce a hloubce > 8
hra:    StudioCHost → StudioSceneRuntime: uzly = entity (Node), instance skriptů na uzlech (StudioCScript.clone_instance),
        exporty (_apply_export), on_ready po stavbě, on_process / on_used / spouště / zprávy / on_exit
editor: SceneWorkspace (soubory, strom, historie) · SceneViewport (náhled, výběr, tažení) · SceneInspector
resources: StudioResourceTypes (resource struct ze scripts/**/*.c|h + vestavěný Material → prelude překladače)
           StudioResources (resources/*.sres) · load_resource → S_<Typ>.from_dict(_res(…))
mapa:   MapAssetCatalog „Scény“ · MapAssetLibrary.instantiate_source("scene:…") = VISUAL · EditStreamer je ve hře přeskočí
```
Testy: `tests/tools/scene_tests.tscn` (stavba, instance, smyčka, skripty uzlů, exporty, vlastnosti, on_exit),
`tests/tools/studio_c_tests.tscn` (jazyk: Node, export, resource struct), snímky
`tests/tools/project_editor_preview.tscn` (06–09).

## Omezení

- Přejmenování uzlu neopraví cesty v exportech jiných uzlů (vyber uzel v inspektoru znovu).
- Vnitřek instance se upravuje jen v její scéně; v instanci jde měnit jméno, transformace, skript a exporty.
- Stav živých scén (změněné vlastnosti, zničené uzly) se zatím neukládá s uloženou hrou – scéna se při dalším
  načtení chunku postaví z dokumentu znovu.
- Uzly nemají vlastní fyzikální pohyb (RigidBody) ani animace; pohyb dělá skript (`on_process`).
- Náhled 3D v editoru scén nepoužívá PS1 post-process ani denní světlo hry.
