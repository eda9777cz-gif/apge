# API Studio C – studio.h (ADR-119)

> Vygenerováno `python tools/docs/gen_engine_docs.py` z `core/scripting/studio_api_header.gd` (zdroj pravdy;
> editor skriptů ukazuje totéž v panelu Nápověda API). Výklad jazyka: `docs/SCRIPTING.md`.


## Základ

| Funkce | Popis |
|---|---|
| `void printf(const char* format, ...)` | Vypíše formátovaný text do konzole (%d %i %u %f %.2f %e %g %s %c %x %X %%). |
| `void print(const char* text)` | Vypíše řádek textu do konzole. |
| `const char* format(const char* format, ...)` | Vrátí formátovaný řetězec (jako sprintf). *(čistá)* |
| `const char* str_concat(const char* a, const char* b)` | Spojí dva řetězce. *(čistá)* |
| `int str_len(const char* text)` | Délka řetězce. *(čistá)* |
| `bool str_eq(const char* a, const char* b)` | Jsou řetězce stejné? (== na řetězcích porovnává také obsah) *(čistá)* |
| `bool str_contains(const char* text, const char* part)` | Obsahuje řetězec podřetězec? *(čistá)* |
| `const char* int_to_str(int value)` | Celé číslo jako text. *(čistá)* |
| `const char* float_to_str(float value, int decimals)` | Desetinné číslo jako text (počet desetinných míst). *(čistá)* |
| `int str_to_int(const char* text)` | Text na celé číslo (0, když nejde). *(čistá)* |

## Matematika

| Funkce | Popis |
|---|---|
| `int rand_int(int min, int max)` | Náhodné celé číslo v rozsahu <min, max>. |
| `float rand_float(void)` | Náhodné číslo 0–1. |
| `float rand_seeded(int seed, int a, int b)` | Deterministické „náhodné“ číslo 0–1 ze semínka a souřadnic (stejné vstupy = stejný výsledek, i po načtení hry). *(čistá)* |
| `int abs(int value)` | Absolutní hodnota celého čísla. *(čistá)* |
| `float fabs(float value)` | Absolutní hodnota. *(čistá)* |
| `float fmin(float a, float b)` | Menší ze dvou čísel. *(čistá)* |
| `float fmax(float a, float b)` | Větší ze dvou čísel. *(čistá)* |
| `float clamp(float value, float min, float max)` | Omezí číslo do rozsahu. *(čistá)* |
| `float floor(float value)` | Zaokrouhlí dolů. *(čistá)* |
| `float ceil(float value)` | Zaokrouhlí nahoru. *(čistá)* |
| `float round(float value)` | Zaokrouhlí. *(čistá)* |
| `float sqrt(float value)` | Druhá odmocnina. *(čistá)* |
| `float pow(float base, float exponent)` | Mocnina. *(čistá)* |
| `float sin(float radians)` | Sinus (radiány). *(čistá)* |
| `float cos(float radians)` | Kosinus (radiány). *(čistá)* |
| `float atan2(float y, float x)` | Úhel vektoru (y, x) v radiánech. *(čistá)* |
| `float lerp(float a, float b, float t)` | Lineární interpolace a → b podle t (0–1). *(čistá)* |
| `float fmod(float a, float b)` | Zbytek po dělení desetinných čísel. *(čistá)* |
| `float time_real(void)` | Skutečný čas od spuštění (s). |

## Vektory

| Funkce | Popis |
|---|---|
| `Vec3 vec3(float x, float y, float z)` | Vektor ze složek. *(čistá)* |
| `Vec3 vec3_add(Vec3 a, Vec3 b)` | Součet vektorů. *(čistá)* |
| `Vec3 vec3_sub(Vec3 a, Vec3 b)` | Rozdíl vektorů. *(čistá)* |
| `Vec3 vec3_scale(Vec3 v, float factor)` | Násobek vektoru. *(čistá)* |
| `float vec3_length(Vec3 v)` | Délka vektoru. *(čistá)* |
| `float vec3_distance(Vec3 a, Vec3 b)` | Vzdálenost dvou bodů. *(čistá)* |

## Čas

| Funkce | Popis |
|---|---|
| `int game_day(void)` | Den hry (od 1). |
| `int game_hour(void)` | Hodina hry (0–23). |
| `int game_minute(void)` | Minuta hry (0–59). |
| `float game_time(void)` | Čas dne v hodinách (např. 13.5). |
| `void set_time_speed(float multiplier)` | Nastaví rychlost času (1 = normální). |
| `float time_speed(void)` | Rychlost času. |

## Hráč

| Funkce | Popis |
|---|---|
| `Vec3 player_position(void)` | Poloha hráče. |
| `void player_teleport(Vec3 at)` | Přesune hráče (výška se dorovná na terén, když je y = 0). |
| `float player_health(void)` | Krev hráče (0–100). |
| `void player_damage(float amount)` | Zraní hráče (body krve). |
| `float player_need(const char* need)` | Hodnota potřeby: hunger, thirst, fatigue, wetness, temperature, sickness, dirt. |
| `void player_set_need(const char* need, float value)` | Nastaví potřebu (hunger/thirst/fatigue 0–1…). |
| `int player_give_item(const char* item_id, int count)` | Dá hráči předmět (ID z katalogu předmětů); vrátí počet přidaných kusů. |
| `int player_item_count(const char* item_id)` | Kolik kusů předmětu hráč nese. |
| `bool player_in_building(void)` | Je hráč v budově? |

## Svět

| Funkce | Popis |
|---|---|
| `float terrain_height(float x, float z)` | Výška terénu v bodě (NAN mimo načtený svět → vrací 0). |
| `const char* building_at(float x, float z)` | ID budovy v bodě ("" = žádná). |
| `Entity spawn_zombie(Vec3 at)` | Vytvoří zombie v bodě; vrátí entitu (0 = nepodařilo se). |
| `int zombie_count(void)` | Počet aktivních zombie. |
| `void emit_noise(Vec3 at, float radius)` | Hluk v bodě (přiláká zombie v poloměru). |
| `void world_message(const char* text)` | Zpráva na obrazovce vedle předmětů… (alias hud_message). |

## Entity a prefaby

| Funkce | Popis |
|---|---|
| `Entity spawn_prefab(const char* prefab, Vec3 at, float yaw_deg)` | Vytvoří prefab podle ID (soubor <projekt>/prefabs/<id>.json) v bodě s natočením (stupně); vrátí entitu. |
| `void entity_destroy(Entity e)` | Odstraní entitu (prefab i zombie). |
| `bool entity_exists(Entity e)` | Existuje entita? |
| `Vec3 entity_position(Entity e)` | Poloha entity. |
| `void entity_set_position(Entity e, Vec3 at)` | Přesune entitu. |
| `void entity_set_yaw(Entity e, float yaw_deg)` | Natočí entitu (stupně kolem svislé osy). |
| `void entity_set_light(Entity e, bool on)` | Zapne/vypne světlo prefabu. |
| `void entity_set_prop(Entity e, const char* key, const char* value)` | Uloží vlastnost entity (text). |
| `const char* entity_prop(Entity e, const char* key)` | Přečte vlastnost entity (text, "" když není). |
| `const char* entity_kind(Entity e)` | Druh entity: ID prefabu, "zombie", "player" nebo "node" (uzel scény – typ vrátí node_type). |

## UI

| Funkce | Popis |
|---|---|
| `void hud_message(const char* text)` | Krátká zpráva na obrazovce. |
| `void hud_text(const char* id, const char* text, float x, float y)` | Trvalý text na obrazovce (id, text, x a y 0–1 od levého horního rohu). |
| `void hud_clear(const char* id)` | Odebere text z obrazovky. |
| `void objective_set(const char* text)` | Nastaví úkol (zobrazí se nahoře). |
| `void objective_clear(void)` | Zruší úkol. |
| `void show_dialog(const char* title, const char* text)` | Okno s nadpisem a textem (hra se nepozastaví). |
| `Node ui_show(const char* scene)` | Zavřeš ji node_destroy. Texty a hodnoty prvků měníš node_set_string(n, "text", …) / node_set_float(n, "value", …). |
| `void ui_mouse(bool visible)` | Ukáže (true) nebo schová a zachytí (false) kurzor myši – na klikání do rozhraní. |
| `void ui_focus(Node n)` | Dá prvku UI fokus klávesnice (textové pole, tlačítko). |

## Události a proměnné

| Funkce | Popis |
|---|---|
| `void timer_start(const char* name, float seconds, bool repeat)` | Spustí časovač; po uplynutí (s reálného času) zavolá on_timer(name). repeat = opakovat. |
| `void timer_stop(const char* name)` | Zastaví časovač. |
| `void event_emit(const char* name, int value)` | Pošle vlastní událost všem skriptům (on_event). |
| `void var_set(const char* name, int value)` | Sdílená celočíselná proměnná všech skriptů (ukládá se se hrou). |
| `int var_get(const char* name)` | Přečte sdílenou proměnnou (0, když není). |

## Scény a uzly

| Funkce | Popis |
|---|---|
| `Node scene_instantiate(const char* scene, Vec3 at, float yaw_deg)` | Vytvoří scénu (soubor scenes/…sscn projektu) v bodě s natočením (stupně); vrátí kořenový uzel. y = 0 → na terén. |
| `Node node_get(Node from, const char* path)` | Uzel podle cesty od uzlu: "Svetlo", "Dvere/Panel", ".." (rodič), "../Lampa". 0 = nenalezen. |
| `Node node_find(const char* name)` | První živý uzel se jménem v kterékoli scéně (0 = žádný). |
| `Node node_parent(Node n)` | Rodič uzlu ve scéně (0 = kořen scény). |
| `int node_child_count(Node n)` | Počet dětí uzlu. |
| `Node node_child(Node n, int index)` | Dítě uzlu podle pořadí (0 = neexistuje). |
| `const char* node_name(Node n)` | Jméno uzlu. *(čistá)* |
| `const char* node_type(Node n)` | Typ uzlu (Node3D, Model, Shape, Light, Sound, Label3D, Interactable, Trigger, Collision, Marker…). *(čistá)* |
| `Vec3 node_position(Node n)` | Poloha uzlu ve světě. |
| `void node_set_position(Node n, Vec3 at)` | Přesune uzel (poloha ve světě). |
| `Vec3 node_local_position(Node n)` | Poloha vůči rodiči. |
| `void node_set_local_position(Node n, Vec3 at)` | Nastaví polohu vůči rodiči. |
| `Vec3 node_rotation(Node n)` | Natočení vůči rodiči (stupně kolem os x, y, z). |
| `void node_set_rotation(Node n, Vec3 degrees)` | Nastaví natočení vůči rodiči (stupně). |
| `void node_set_scale(Node n, Vec3 scale)` | Nastaví měřítko uzlu. |
| `bool node_visible(Node n)` | Je uzel viditelný? |
| `void node_set_visible(Node n, bool visible)` | Skryje / zobrazí uzel i s dětmi. |
| `void node_destroy(Node n)` | Odstraní uzel i s dětmi (zavolá jejich on_exit). |
| `void node_set_float(Node n, const char* property, float value)` | Nastaví číselnou vlastnost uzlu (Light: energy, range, angle; Sound: volume; Label3D: size; Shape: …). |
| `float node_get_float(Node n, const char* property)` | Číselná vlastnost uzlu. |
| `void node_set_int(Node n, const char* property, int value)` | Nastaví celočíselnou vlastnost uzlu. |
| `int node_get_int(Node n, const char* property)` | Celočíselná vlastnost uzlu. |
| `void node_set_bool(Node n, const char* property, bool value)` | Nastaví logickou vlastnost (enabled u světla, interakce, spouště, kolize; shadow…). |
| `bool node_get_bool(Node n, const char* property)` | Logická vlastnost uzlu. |
| `void node_set_string(Node n, const char* property, const char* value)` | Nastaví textovou vlastnost (Label3D: text; Interactable: prompt; Model: model; Shape/Model: material…). |
| `const char* node_get_string(Node n, const char* property)` | Textová vlastnost uzlu. |
| `void node_set_vec3(Node n, const char* property, Vec3 value)` | Nastaví vektorovou vlastnost (color jako 0–1, size u tvaru, spouště a kolize). |
| `Vec3 node_get_vec3(Node n, const char* property)` | Vektorová vlastnost uzlu. |
| `void node_send(Node target, const char* message, int value)` | Pošle zprávu skriptu uzlu (on_message u cíle) – komunikace mezi uzly. |
| `void sound_play(Node n)` | Přehraje zvuk uzlu Sound. |
| `void sound_stop(Node n)` | Zastaví zvuk uzlu Sound. |
| `Node player_node(void)` | Hráč jako uzel (pro porovnání v on_trigger_enter, entity_position…). |

## Signály a skupiny

| Funkce | Popis |
|---|---|
| `void node_emit(Node n, const char* signal, ...)` | Vyšle signál uzlu (vlastní signal z C/GDScriptu nebo vestavěný) s argumenty: node_emit(self, "otevreno", 3); |
| `void node_connect(Node source, const char* signal, Node target, const char* method)` | Připojí signál uzlu k funkci skriptu jiného uzlu (method "" = jeho událost on_signal). |
| `void node_disconnect(Node source, const char* signal, Node target, const char* method)` | Odpojí signál (method "" = všechna připojení k cíli). |
| `bool node_in_group(Node n, const char* group)` | Je uzel (nebo entita) ve skupině? *(čistá)* |
| `void node_add_to_group(Node n, const char* group)` | Přidá uzel do skupiny (skupiny jako v Godotu – sdílí je C, GDScript i get_tree().get_nodes_in_group). |
| `void node_remove_from_group(Node n, const char* group)` | Odebere uzel ze skupiny. |
| `int group_count(const char* group)` | Počet živých uzlů ve skupině. |
| `Node group_node(const char* group, int index)` | Uzel skupiny podle pořadí (0 = neexistuje). |
| `void group_send(const char* group, const char* message, int value)` | Pošle zprávu všem uzlům skupiny (on_message u každého). |
| `Node autoload_node(const char* name)` | Globální skript nebo scéna z Autoloadů projektu jako uzel (0 = není nebo to není uzel). |

## Vstup

| Funkce | Popis |
|---|---|
| `bool input_pressed(const char* action)` | Je akce z mapy vstupů projektu právě stisknutá? (Nastavení projektu → Mapa vstupů) |
| `bool input_just_pressed(const char* action)` | Byla akce stisknuta v tomto snímku? |
| `bool input_just_released(const char* action)` | Byla akce puštěna v tomto snímku? |
| `float input_strength(const char* action)` | Síla akce 0–1 (analogové ovladače, klávesa = 0 nebo 1). |

## Resources

| Funkce | Popis |
|---|---|
| `ResourceData load_resource(const char* path)` | Načte resource (resources/…sres) do proměnné typu resource struct: Zbran z = load_resource("zbrane/pistole.sres"); |
| `bool res_exists(const char* path)` | Existuje resource? *(čistá)* |
| `const char* res_type(const char* path)` | Typ resource ("" = neexistuje). *(čistá)* |
| `int res_int(const char* path, const char* field)` | Celé číslo z resource (pole "jmeno" nebo "vnorena.jmeno"). *(čistá)* |
| `float res_float(const char* path, const char* field)` | Desetinné číslo z resource. *(čistá)* |
| `bool res_bool(const char* path, const char* field)` | Logická hodnota z resource. *(čistá)* |
| `const char* res_string(const char* path, const char* field)` | Text z resource. *(čistá)* |
| `Vec3 res_vec3(const char* path, const char* field)` | Vektor z resource. *(čistá)* |

## Události (háčky)

Funkci s touto signaturou napiš ve skriptu – engine ji zavolá, když událost nastane.

| Událost | Kdy |
|---|---|
| `void on_start(void)` | Po startu hry (nová hra i načtení uložené). |
| `void on_update(float dt)` | Každý snímek (dt = sekundy od minulého snímku). Pozor na výkon. |
| `void on_minute(int day, int hour, int minute)` | Každou herní minutu. |
| `void on_hour(int day, int hour)` | Každou herní hodinu. |
| `void on_day(int day)` | Nový herní den. |
| `void on_player_spawned(void)` | Hráč se objevil ve světě. |
| `void on_player_died(const char* cause)` | Hráč zemřel. |
| `void on_player_damaged(float amount)` | Hráč utrpěl zranění. |
| `void on_noise(Vec3 at, float radius)` | Ve světě zazněl hluk. |
| `void on_timer(const char* name)` | Vypršel časovač. |
| `void on_event(const char* name, int value)` | Vlastní událost (event_emit). |
| `void on_chunk_loaded(int chunk_x, int chunk_z)` | Načetl se chunk světa 256 × 256 m (generování: rozmístění prefabů, událostí…). |
| `void on_interact(Entity e, const char* prefab)` | Hráč použil entitu (klávesa interakce u prefabu). |
| `void on_game_saving(void)` | Hra se ukládá. |
| `void on_ready(Node self)` | Skript uzlu scény: uzel i jeho děti jsou ve světě (děti dřív než rodič). |
| `void on_process(Node self, float dt)` | Skript uzlu: každý snímek (dt = sekundy). Pozor na výkon. |
| `void on_used(Node self, Node source)` | Hráč použil uzel Interactable (source) – volá se ve skriptu toho uzlu, jinak nejbližšího předka se skriptem (self). |
| `void on_trigger_enter(Node self, Node body, Node trigger)` | Do spouště (trigger) vstoupil hráč nebo zombie (body; porovnej s player_node()); skript spouště nebo předka. |
| `void on_trigger_exit(Node self, Node body, Node trigger)` | Ze spouště (trigger) odešel hráč nebo zombie. |
| `void on_message(Node self, const char* message, int value)` | Skript uzlu: zpráva od jiného skriptu (node_send). |
| `void on_exit(Node self)` | Skript uzlu: uzel se odstraňuje (node_destroy, uvolnění chunku). |
| `void on_signal(Node self, Node source, const char* signal, int value)` | Skript uzlu: přišel signál připojený bez jména funkce (value = první číselný argument signálu, jinak 0). |
| `void on_input(const char* action, bool pressed)` | Akce z mapy vstupů projektu byla stisknuta (pressed = true) nebo puštěna. |
