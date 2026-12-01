# Skriptování projektu: Studio C, GDScript, vizuální skripty, prefaby (ADR-119, ADR-121)

Engine APGE umí měnit chování konkrétní hry bez úprav enginu. Logika hry patří **projektu**
(`projects/<id>/scripts/`, `projects/<id>/prefabs/`), ne enginu. Všechno se píše v **editoru projektu** a běží
i v exportované hře (bez editoru Godotu).

Projekt může psát logiku ve třech jazycích se **stejnými událostmi a stejným API**: **Studio C** (sandbox, přenositelné),
**GDScript** (plný Godot, ADR-121) a **vizuální skripty** (graf → C). Jazyky jde v jednom projektu libovolně míchat.

Obsah: [Editor projektu](#editor-projektu) · [Jazyk Studio C](#jazyk-studio-c) · [GDScript](#gdscript) · [Události](#události-háčky) ·
[API](#api) · [Bezpečnost a chyby](#bezpečnost-a-chyby) · [Vizuální skripty](#vizuální-skripty) ·
[Prefaby](#prefaby) · [Jak to funguje uvnitř](#jak-to-funguje-uvnitř) · [Rozšíření API](#rozšíření-api) ·
[Omezení](#omezení)

---

## Editor projektu (ADR-123)

Hub → projekt → **✎ Otevřít editor**. Rozložení je jako v Godotu:

- **Nahoře:** menu **Scéna** (nová scéna, nová scéna se Světem, otevřít svět, uložit, uložit vše, nový resource),
  **Projekt** (Nastavení projektu, Interiérové studio, prefaby, složka, hub), **Ladění** (▶ spustit, výstup),
  **Nápověda** (dokumentace); uprostřed hlavní obrazovky **2D / 3D / Skript / Vizuální skript** (Alt+1…4); vpravo
  **▶ Spustit** (F5) a **⌂**.
- **Vlevo:** dok **Scéna** (strom uzlů) a **Soubory** (scény, resources, skripty, prefaby – dvojklik otevře).
- **Vpravo:** **Inspektor** a **Uzel** (signály a jejich propojení, skupiny).
- **Dole:** **Výstup** (F8) – výstup skriptů a chyby. Nad obrazovkou záložky otevřených scén.
- **3D obrazovka:** náhled scény; obsahuje-li scéna uzel **🌍 Svět**, je z ní **editor mapy** celého světa
  projektu (`docs/MAP_EDITOR.md`) – nástroje mapy jsou jen tehdy.
- **Interiérové studio** a **prefaby** se otevírají jako dočasná obrazovka (zavře ji ✕ na liště).
- **Projekt → Nastavení projektu:** Obecné (manifest, studio.h), **Mapa vstupů**, **Autoloady**.

### Skripty
- Vlevo soubory `scripts/**/*.c|.h|.gd`. **Nový** vytvoří skript ze vzoru: Studio C (globální, uzel scény, typy
  resources .h) nebo GDScript (globální `extends Node`, uzel scény `extends Node3D`, typ resource `extends StudioResource`).
- Pod nimi **Kód enginu (res://)** – skripty samotného enginu (core, world, systems, editor…). Ve vývojové verzi
  (spuštění ze zdrojáků / z Godotu) je jde upravit a uložit; změna se projeví po **↻ Restartovat**. V exportované
  hře jsou jen ke čtení. Reference tříd enginu: `docs/ENGINE_REFERENCE.md`.
- Kód se kontroluje průběžně (~0,4 s po psaní): chybné řádky jsou červeně, seznam **Problémy** dole (klik = skok).
  Chyba říká, co je špatně, a u překlepů navrhne správné jméno („nemyslíš 'player_position'?“).
- Doplňování (Ctrl+Mezerník nebo samo po psaní): funkce API, události, klíčová slova, jména ze skriptu.
- Vpravo **Nápověda API** – strom kategorií; dvojklik vloží volání s parametry.
- **Zkusit on_start** přeloží skript a zavolá `on_start` mimo hru (funkce hry jen vypíšou upozornění).
- Ctrl+S uloží. Hra skripty překládá při startu; změnu ve hře uvidíš po novém spuštění.

### `#include <studio.h>`
Include je nepovinný (API je vždy dostupné), ale s ním jde skript otevřít i v běžném C editoru / IDE.
Záložka Projekt → **Uložit studio.h** zapíše hlavičku do `scripts/include/studio.h` (pro VS Code apod.).

---

## Jazyk Studio C

Podmnožina C99. Co platí v C, platí i tady; co tu není, překladač odmítne srozumitelnou chybou.

### Typy
| Typ | Význam |
|---|---|
| `int`, `long`, `short`, `unsigned`… | celé číslo (64 bit) |
| `float`, `double` | desetinné číslo (64 bit) |
| `bool` (`true`/`false`) | logická hodnota; `int` ↔ `bool` převádí automaticky jako C |
| `char` | znak = celé číslo (`'a'`, `'\n'`) |
| `const char*` / `char*` | řetězec (neměnný); `==` porovnává obsah; `s[i]` = kód znaku |
| `char buf[N]` | řetězec (jako v C), přiřazení řetězce do pole je povolené |
| `Vec3` | vektor `{x, y, z}` (metry; +X východ, −Z sever, +Y nahoru) – `v.x`, `vec3(…)` |
| `Entity` | číslo entity (prefab ze skriptu); 0 = žádná |
| `Node` | uzel scény (také číslo entity, ADR-120) – `node_get(self, "Svetlo")` |
| `struct`, `enum`, `typedef` | jako v C; struktury se kopírují hodnotou (i při předání funkci); jméno struktury jde použít i bez `struct` |
| `resource struct X { … };` | typ dat pro soubory `.sres` – dostupný ve všech skriptech, `X r = load_resource("…");` (`docs/SCENES.md`) |
| pole `T a[N]`, `T a[N][M]` | pevná velikost, kontrola mezí; inicializace `{1, 2, 3}` i `{0}` |

### Příkazy a výrazy
`if/else`, `while`, `do … while`, `for`, `switch/case/default` (s propadáním), `break`, `continue`, `return`,
ternární `?:`, přetypování `(int)x`, `sizeof` není. Operátory: aritmetické (celočíselné dělení u `int`, `%`),
porovnání, logické (zkrácené vyhodnocení), bitové (`& | ^ ~ << >>`), složená přiřazení (`+= -= *= /= %= &= |= ^=
<<= >>=`), `++`/`--` jako samostatný příkaz nebo v `for`.

### Preprocesor
`#define JMENO hodnota` (makra bez parametrů), `#include` (ignoruje se), `#pragma` (ignoruje se).
Sousední řetězce se spojí (`"a" "b"`).

### Exportované proměnné (skript na uzlu scény)
`export float rychlost = 2;` – hodnotu nastavíš pro každý uzel v inspektoru záložky Scény (Node = výběr uzlu,
resource struct = výběr souboru). Podrobně `docs/SCENES.md#skript-na-uzlu`.

### Funkce a proměnné
- Funkce lze volat před definicí (prototypy jsou povolené, nejsou nutné). Rekurze funguje (hloubka max. 200).
- Globální proměnné skriptu žijí, dokud běží hra (nové spuštění = počáteční hodnoty). Trvalé hodnoty přes
  `var_set` / `var_get` – ukládají se s uloženou hrou a sdílí je všechny skripty.
- `printf` / `format` podporují `%d %i %u %f %.Nf %e %g %s %c %x %X %%`, šířku a zarovnání (`%5d`, `%-8s`, `%02d`).

### Příklad
```c
#include <studio.h>
#define NOC_OD 22

typedef struct { const char* jmeno; int pocet; } Zasoba;
Zasoba zasoby[2] = {{"konzerva", 2}, {"voda", 1}};
int vlna = 0;

void on_start(void) {
    for (int i = 0; i < 2; i++) {
        player_give_item(zasoby[i].jmeno, zasoby[i].pocet);
    }
    objective_set("Najdi úkryt do 22:00");
}

void on_hour(int day, int hour) {
    if (hour == NOC_OD) {
        vlna++;
        Vec3 p = player_position();
        for (int i = 0; i < vlna * 2; i++) {
            spawn_prefab("lampa", vec3_add(p, vec3(rand_int(-40, 40), 0, rand_int(-40, 40))), 0);
        }
        hud_message(format("Noc %d: rozsvíceno %d lamp", day, vlna * 2));
    }
}
```

---

## GDScript

Skripty `.gd` v `scripts/` jsou běžný GDScript Godotu 4.7 s **plným přístupem** (uzly, signály, třídy, soubory) –
skripty vlastní hry jsou důvěryhodné stejně jako v Godotu (pozor na skripty z cizích modů). API enginu je ve třídě
**`Studio`** – stejné funkce jako `studio.h`: `Studio.hud_message("Ahoj")`, `Studio.spawn_prefab("lampa", pos, 0.0)`,
`Studio.printf("%d lamp", [n])`. Parametry Entity/Node přijmou číslo i uzel, `Studio.node_of(číslo)` vrátí uzel,
`Studio.handle(uzel)` číslo. Třída se generuje ze studio.h: `python tools/scripting/gen_studio_gd.py`.

| Druh skriptu | Jak | Události |
|---|---|---|
| **Globální** (jako autoload) | `extends Node` – uzel pod hostitelem skriptů po celou hru (nebo `RefCounted`) | metody se jmény z C: `on_start()`, `on_hour(day, hour)`, `on_noise(at, radius)`… + `_process` |
| **Skript uzlu scény** | `extends Node3D` – připojí se **přímo k uzlu** (self je uzel Godotu, `$Svetlo`, `get_node`) | `_ready`, `_process`, `on_used(source)`, `on_trigger_enter(body, trigger)`, `on_trigger_exit`, `on_message(message, value)`, `on_exit()` + globální události |
| **Typ resource** | `extends StudioResource` + `@export var` | jméno typu = jméno souboru v PascalCase (nebo `class_name`) |

```gdscript
extends Node3D
const Zbran = preload("zbran.gd")          # typ resource z jiného souboru (relativně)

@export var sila: float = 3.0              # inspektor záložky Scény: číslo (i @export_range)
@export var svetlo: Node3D                 # výběr uzlu scény
@export var zbran: Zbran                   # výběr souboru .sres typu Zbran
@export var barva: Color = Color.WHITE     # výběr barvy
@export_enum("den", "noc") var rezim: String = "den"

func _ready() -> void:
    Studio.node_set_float(svetlo, "energy", sila)

func on_used(source: Node3D) -> void:
    Studio.hud_message("%s: %.0f" % [zbran.nazev, zbran.poskozeni])
```

- **Exporty** z inspektoru se nastaví před `_ready` (uzel je už ve stromu scény). Exportovat jde `int`, `float`,
  `bool`, `String`, `Vector3`, `Color`, enum, uzel (`Node3D`/`Node`) a typ resource.
- **Resources:** `Studio.load_resource("zbrane/pistole.sres")` vrátí instanci GDScript třídy (typ z GDScriptu) nebo
  slovník hodnot (typ z C). Typ z GDScriptu jde použít i v C (`Zbran z = load_resource(…);`) a naopak.
- **Chyby:** editor kontroluje GDScript při psaní (chyba s číslem řádku z překladače Godotu); chyby za běhu skriptů
  projektu jdou do konzole (F8) s řádkem.
- Odkazy mezi skripty projektu: `preload("jiny.gd")` relativně. `class_name` projektových skriptů nejsou globální
  (skripty se načítají za běhu), proto preload.

## Signály, skupiny, vstupy, autoloady (ADR-122)

```c
signal otevreno(int kolik);           // deklarace v C (int/float/bool/string/vec3/Node)
void on_used(Node self, Node source) { node_emit(self, "otevreno", 3); }
void zapni(Node self, int kolik) { … }   // cíl propojení: method(Node self, …argumenty)
```
- Propojení se dělá v doku **Uzel → Signály** (dvojklik / ＋), ukládá se ve scéně; za běhu `node_connect`,
  `node_disconnect`. Bez jména funkce dostane cíl háček `on_signal(self, source, signal, value)`.
  Vestavěné signály: Interactable `used`, Trigger `body_entered`/`body_exited`, Sound `finished`.
- GDScript: běžný `signal` a `emit_signal`; cílová metoda bez `self`, nebo `on_signal(source, signal, value)`.
- **Skupiny** (dok Uzel → Skupiny): `group_count`, `group_node`, `group_send` (on_message všem), `node_in_group`,
  `node_add_to_group`, `node_remove_from_group`.
- **Mapa vstupů** (Nastavení projektu): akce s klávesami/myší/gamepadem; `input_pressed`, `input_just_pressed`,
  `input_released`, háček `on_input(action, pressed)`. Akce enginu se nepřepisují.
- **Autoloady:** výchozí = globální jsou všechny skripty nepřipojené k uzlům; přepnutím na seznam určíš, které
  skripty/scény a v jakém pořadí běží. Přístup `autoload_node("Jmeno")` (C), `Studio.autoload("Jmeno")` (GD).

### Rozhraní a 2D (ADR-124)

```c
Node hud;
void on_start(void) { hud = ui_show("hud"); }               // scéna UI ve vrstvě nad hrou
void zmacknuto(Node self) { ui_mouse(false); node_destroy(hud); }   // cíl signálu pressed tlačítka
```
Tlačítka, posuvníky a pole posílají signály Godotu (pressed, toggled, value_changed, text_submitted) – propojí se
v doku Uzel jako ostatní signály. `node_local_position` / `node_set_rotation` / `node_set_scale` u 2D/UI uzlů
používají (x, y, 0) a natočení z. Podrobně `docs/SCENES.md#2d-a-ui-uzly-adr-124`.

## Události (háčky)

Napiš funkci s přesnou signaturou – engine ji zavolá. Všechny skripty projektu dostanou každou událost.

| Událost | Kdy |
|---|---|
| `void on_start(void)` | po startu hry (nová i načtená) |
| `void on_update(float dt)` | každý snímek – jen pro levný kód |
| `void on_minute(int day, int hour, int minute)` | každou herní minutu |
| `void on_hour(int day, int hour)` / `void on_day(int day)` | herní hodina / den |
| `void on_player_spawned(void)`, `void on_player_died(const char* cause)` | hráč se objevil / zemřel |
| `void on_player_damaged(float amount)` | zranění hráče |
| `void on_noise(Vec3 at, float radius)` | hluk ve světě (kroky, střelba, rozbité okno…) |
| `void on_timer(const char* name)` | doběhl časovač z `timer_start` |
| `void on_event(const char* name, int value)` | vlastní událost z `event_emit` (komunikace mezi skripty) |
| `void on_chunk_loaded(int chunk_x, int chunk_z)` | načetl se chunk 256 × 256 m – generování obsahu |
| `void on_interact(Entity e, const char* prefab)` | hráč použil prefab (klávesa interakce) |
| `void on_game_saving(void)` | hra se ukládá |
| `on_ready`, `on_process`, `on_used`, `on_trigger_enter/exit`, `on_message`, `on_exit` | jen skript na uzlu scény (`self`), viz `docs/SCENES.md` |

Generování světa: v `on_chunk_loaded` použij `rand_seeded(seed, chunk_x, chunk_z)` – stejný chunk dá vždy stejný
výsledek (deterministicky, jako zbytek světa). Střed chunku = `(chunk_x * 256 + 128, chunk_z * 256 + 128)`.

---

## API

Úplný seznam (~75 funkcí) s popisy: **`docs/STUDIO_C_API.md`** (generuje se ze `studio.h`). Kategorie:

- **Základ** – `printf`, `print`, `format`, řetězce (`str_concat`, `str_len`, `str_eq`, `str_contains`, převody).
- **Matematika** – `rand_int`, `rand_float`, `rand_seeded`, `abs`, `fabs`, `fmin/fmax`, `clamp`, `floor/ceil/round`,
  `sqrt`, `pow`, `sin/cos/atan2`, `lerp`, `fmod`, `time_real`.
- **Vektory** – `vec3`, `vec3_add/sub/scale`, `vec3_length`, `vec3_distance`.
- **Čas** – `game_day/hour/minute`, `game_time`, `set_time_speed`, `time_speed`.
- **Hráč** – `player_position`, `player_teleport`, `player_health`, `player_damage`, `player_need`,
  `player_set_need`, `player_give_item`, `player_item_count`, `player_in_building`.
- **Svět** – `terrain_height`, `building_at`, `emit_noise`, `world_message`.
- **Entity a prefaby** – `spawn_prefab`, `entity_destroy/exists/position/set_position/set_yaw/set_light`,
  `entity_set_prop`, `entity_prop`, `entity_kind`.
- **UI** – `hud_message`, `hud_text`, `hud_clear`, `objective_set/clear`, `show_dialog`.
- **Události a proměnné** – `timer_start/stop`, `event_emit`, `var_set/get`.
- **Scény a uzly** – `scene_instantiate`, `node_get`, `node_find`, strom, transformace, `node_set_*/node_get_*`,
  `node_send`, `sound_play/stop`, `player_node` (ADR-120).
- **Resources** – `load_resource` (jen C, do proměnné typu resource struct), `res_exists`, `res_type`, `res_int`,
  `res_float`, `res_bool`, `res_string`, `res_vec3` (i ve vizuálních skriptech).

Funkce označené *(čistá)* nemají vedlejší účinky (ve vizuálním skriptu nemají tok provádění).
Mimo hru (editor, „Zkusit on_start“) fungují základ, matematika, vektory, časovače a proměnné; funkce hry vrátí
nulu a jednou vypíšou upozornění.

---

## Bezpečnost a chyby

Skript nemůže shodit hru ani sáhnout mimo API:

| Ochrana | Chování |
|---|---|
| Sandbox | přeložený kód vidí jen jména z `studio.h` a vlastní deklarace; žádné soubory, síť ani uzly Godotu |
| Rozpočet kroků | 2 000 000 kroků na jednu událost (nekonečná smyčka se zastaví s chybou a číslem řádku) |
| Hloubka rekurze | max. 200 |
| Dělení nulou, meze polí, znaky řetězce | chyba s řádkem, výsledek 0, skript běží dál |
| Mnoho chyb | po 50 chybách za běhu se skript vypne (ostatní běží dál) |

Chyby za běhu jdou do **konzole** editoru (F8) i do výstupu Godotu jako `[Studio C] soubor:řádek: zpráva`.
Když se skript nepřeloží, hra se spustí bez něj a chybu vypíše.

---

## Vizuální skripty

Soubor `scripts/*.vsc` (JSON). Záložka **Vizuální skripty**:
- **Pravé tlačítko / mezerník** do plochy = paleta uzlů s hledáním; tažení z výstupu do prázdna nabídne uzly
  rovnou s napojením.
- Bílé porty = **tok provádění** (pořadí příkazů), barevné = **data** (barva podle typu: int, float, bool, řetězec,
  Vec3, Entity). Do datového vstupu vede nejvýš jedno spojení; nezapojený vstup má pole pro hodnotu přímo v uzlu.
- Uzly: **Událost** (začátek toku, výstupy = parametry), **volání API** (modré = s tokem, zelené = čisté),
  **Pokud / Dokud / Pro / Sekvence / Návrat**, **Nastav / Čti proměnnou** (panel Proměnné: jméno, typ, počáteční
  hodnota), **Hodnota**, **Operátor** (`+ − * / % == != < > <= >= && || !`), **Kód C – výraz** (`{a} {b} {c}` =
  vstupy) a **Kód C – příkazy**, **Poznámka**.
- Dole vpravo **náhled vygenerovaného C** – graf se překládá do Studio C a běží stejně jako ručně psaný kód.
  Chyby se ukazují na uzlech (červený rámeček) a v seznamu Problémy.

---

## Prefaby

Pro složitější objekty používej **scény** (`docs/SCENES.md`) – prefaby zůstávají jako jednoduchá varianta
(jeden objekt s modelem, světlem a interakcí). Prefab = skládaná entita projektu, soubor `prefabs/<id>.json`:

```json
{"id": "lampa", "name": "Pouliční lampa", "category": "Vlastní", "model": "res://…/lamp.glb", "scale": 1.0,
 "collision": "box", "light": {"enabled": true, "color": [1, 0.85, 0.6], "energy": 2.0, "range": 8.0,
 "offset": [0, 2.6, 0]}, "interact": {"enabled": true, "prompt": "Vypnout"}, "script": "", "props": {"stav": "zapnuto"}}
```

- **Model** z katalogu editoru mapy (všechny modely projektu, nábytek, vlastní GLB); prázdný = krychle.
- **Kolize**: `box` (kvádr podle modelu) nebo `none`.
- **Světlo**: OmniLight3D bez stínů; skript ho přepíná `entity_set_light`.
- **Interakce**: hráč vidí výzvu, klávesa použití zavolá `on_interact(e, "lampa")` ve všech skriptech projektu
  i ve **vlastním skriptu** prefabu (pole `script`, cesta relativní ke `scripts/`).
- **Vlastnosti** (`props`): texty, které čte `entity_prop(e, "klíč")` a mění `entity_set_prop`.
- Pokládání: editor mapy → prohlížeč modelů → kategorie **Prefaby** (asset `prefab:<id>`). Ve hře je postaví
  `StudioCHost` při načtení chunku (s číslem entity), v editoru je vidět jen model. Ze skriptu: `spawn_prefab`.

---

## Jak to funguje uvnitř

```
scripts/*.c ──┐                                   ┌─ StudioCApiBase (mimo hru) / StudioCGameApi (ve hře)
scripts/*.vsc ─► VisualScriptCompiler ─► C ──┐    │
                                             ▼    ▼
   StudioCLexer → StudioCParser (AST) → StudioCCompiler (typy) → zdroj GDScript (extends StudioCRuntime)
                                                                → GDScript.new() + reload() → instance
StudioCHost (ve hře): EventBus / GameClock / prefaby → call_hook("on_…", args, rozpočet) → skripty
```

- Typy resources projektu (`resource struct` ze `scripts/**/*.c|h`, vestavěný `Material`) dostane překladač předem
  (`StudioResourceTypes` → `StudioCCompiler.prelude`); exporty generují `_apply_export`, struktury `from_dict`.
- Skript na uzlu scény: jedna přeložená třída, instance pro každý uzel (`StudioCScript.clone_instance`).
- **Proč překlad do GDScriptu:** běží rychlostí VM enginu (≈ 200 000 iterací smyčky za ~0,1 s), funguje
  v exportu bez dalších nástrojů, umožňuje horké znovunačtení a sandbox (nepovolené jméno se vůbec nepřeloží).
- Jména se překládají: lokální `l_<jméno>_<n>`, globální `g_`, funkce `f_`, struktury vnitřní třídy `S_<jméno>`
  s `copy()`; volání API → `_api.c_<jméno>(…)`; každý cyklus a volání volá `_tick(řádek)` (rozpočet).
- Při chybě vygenerovaného kódu (chyba překladače) se zdroj uloží do `user://studio_c_debug/` pro hlášení.
- Testy: `tests/tools/studio_c_tests.tscn` (jazyk, API, bezpečnost, vizuální → C), snímky editoru
  `tests/tools/project_editor_preview.tscn`.

## Rozšíření API

1. Do `core/scripting/studio_api_header.gd` přidej deklaraci s `///` popisem do správné `// @category`
   (`@pure` pro funkce bez vedlejších účinků).
2. Implementuj `func c_<jméno>(…)` v `StudioCApiBase` (výchozí / mimo hru – u herních funkcí `_not_in_game`)
   a případně přepiš ve `StudioCGameApi`. Typy: `int`→int, `float`→float, `bool`→bool, `const char*`→String,
   `Vec3`→Vector3, `Entity`→int; variadické funkce dostanou poslední parametr jako `Array`.
3. Nová událost: deklarace za `// @hooks` a volání `host.dispatch("on_…", [args])` ze systému, který ji vyvolá.
4. `python tools/docs/gen_engine_docs.py` přegeneruje `docs/STUDIO_C_API.md`. Editor, doplňování i paleta
   vizuálních uzlů převezmou funkci samy.

## Omezení

- GDScript nemá sandbox – skripty z cizích modů mohou totéž co engine (soubory, síť). Studio C sandbox má.
- Úpravy kódu enginu jen ve vývojové verzi; po uložení restart (↻).
- Bez ukazatelů (`*p`, `&x`, `->`), `malloc`, `sizeof`, maker s parametry, `goto`, unionů a ukazatelů na funkce.
- Přiřazení a `++`/`--` uvnitř výrazů (`a = b = 0`, `x[i++]`) nejsou – piš je jako samostatné příkazy.
- Řetězce jsou neměnné hodnoty (žádná úprava znaku na místě, kromě přiřazení celého řetězce).
- Globální proměnné skriptů se neukládají (použij `var_set`).
- Skripty běží na hlavním vlákně – `on_update` a `on_chunk_loaded` mají být krátké.
