# Ruční úpravy míst podle fotek (overrides)

Automatická pipeline dělá budovy z otevřených dat (půdorys, výška, střecha z lidaru, barva střechy
z ortofota, rok a konstrukce z RÚIAN). Co z dat poznat nejde (barva fasády, truhlíky, lešení, opěrné zdi,
ploty, značky, sloupy elektriky, zaparkovaný náklaďák…), se doplní **souborem úprav místa**
v `data/overrides/*.json`. Hra ho načte sama, pipeline se nemusí pouštět znovu a úpravy přežijí i
nové zpracování dat (budovy jsou vázané na ID z RÚIAN).

## Postup pro nové místo

1. **Ve hře** se postav na místo, **F3** ukáže souřadnice a směr pohledu, **F7** vypíše, na co se díváš
   (souřadnice zásahu a ID budovy, např. `RUIAN-196274`) a zkopíruje to do schránky.
2. Pošli Claudovi: výstup F7 (případně víc), screenshot ze hry a snímky skutečného místa
   (panoramata z Mapy.com, Google, vlastní fotky – ručně uložené snímky obrazovky).
3. Claude si vykreslí mapu okolí s ID budov:
   `python tools/overrides/site_map.py --x 140 --z 516 --radius 110 --out site.png`
   přiřadí budovy ze snímků k ID, napíše `data/overrides/<misto>.json` a vykreslí ve hře pohledy
   ze stejných míst jako panoramata (Godot s `xvfb-run --rendering-driver opengl3`) a porovná je.
4. Po úpravě souboru stačí ve hře odejít z místa a vrátit se (nebo restart scény).

## Formát

```json
{
  "name": "popis místa",
  "buildings": {
    "RUIAN-196274": {
      "wall": "#c9c6bd", "socle": "#8e8a82", "trim": "#d4a640", "frame": "#7a4a22", "roof": "#3b3e44",
      "eave_band": true, "flower_boxes": true, "flower_color": "#d01822", "skylights": 1,
      "window_probability": 1.0, "chimneys": 0, "eave_overhang": 0.35,
      "surrounds": false, "belts": false, "cornice": false, "sills": true, "mullions": true, "shop_front": false,
      "levels": 1, "eave_above_floor_m": 3.0,
      "roof_shape": "gable", "roof_pitch_deg": 40,
      "roof_part_overrides": {"1": {"ridge_along_first_edge": true, "shape": "hip"}},
      "door_toward": [160.0, 540.0]
    }
  },
  "suppress": [ {"at": [143.0, 526.0], "r": 14.0, "kinds": ["lamp", "car", "bench", "fence"]} ],
  "objects": [ ... ]
}
```

Barvy `"#rrggbb"` nebo `[r, g, b]` (0–1). Souřadnice jsou lokální `[x, z]` (jako v F3: x = východ,
z = jih). Výšku objektů hra zjistí sama z terénu/silnice (paprsek, budovy ignoruje).

### Objekty

| type | klíče |
|---|---|
| `fence` | `points`, `style` (`mesh` panelový, `pickets` laťky, `wood` prkna, `railing`), `height`, `color`, `post_color`, `rail_color`, `base_height` (podezdívka), `base_color` |
| `retaining_wall` | `points`, `height`, `thickness`, `color` – lomový kámen |
| `wall` | `points`, `height`, `thickness`, `color` – hladká zeď |
| `hedge` | `points`, `height`, `width`, `color` |
| `sign` | `at`, `face_to` (bod, odkud je značka vidět), `plates`: `IP4b` (jednosměrka), `IP6` (přechod), `B20a:30` (rychlost), `B2` (zákaz vjezdu), `P2`, `P4`, `text:NÁPIS`; `height` |
| `power_line` | `points` (sloupy), `height`, `pole` (`concrete`/`wood`), `drops` `[[x, z, výška nad terénem]]` – přípojky na domy |
| `lamp` | `at`, `face_to` (směr výložníku), `height` |
| `truck` | `at`, `face_to` (kam míří kabina), `color`, `load` (`rubble`/`none`) – Praga V3S |
| `car` | `at`, `face_to`, `color` |
| `bin` | `at`, `face_to`, `color` |
| `cypress` | `at`, `height` |
| `scaffolding` | `points` (líc fasády, 2 body), `outward_to` (bod na straně ulice), `height` |
| `box` | `at`, `size` `[x, y, z]`, `yaw_deg`, `color`, `collide` |

`suppress` vypne automaticky generované lampy, auta, lavičky a ploty v kruhu (aby se nebily s ručními).

## Zvuky kroků

Hra bere vzorky z `assets/audio/footsteps/`: `<povrch>_<cokoli>.ogg|mp3|wav` nebo názvy Kenney
(`footstep_concrete_000.ogg`). Povrchy: `default, asphalt, concrete, grass, gravel, wood, metal, water`
(Kenney `snow` slouží jako štěrk, chybí-li `gravel`). Nahrávky (ogg/mp3) mají přednost před
generovanými WAV z `tools/audio/generate_footsteps.py`. Skutečné CC0 kroky: balík
**Kenney Impact Sounds** (kenney.nl/assets/impact-sounds) – rozbalit a soubory `footstep_*.ogg`
zkopírovat do této složky.
