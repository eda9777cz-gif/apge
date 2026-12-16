# Návrh: Mocap z videa (pracovní název „Mimikr“)

Stav: **fáze 0–3 hotové v kódu** (2026-12-16): nástroj **Mimikr** v Tools (Experimental), ADR-500–501; neověřeno v GUI. Fáze 0: rešerše + měření. Sepsáno 2026-12-16 po vydání 2026.12.108.
Před fází 1 potvrdit s uživatelem.

## 1. Cíl

Nástroj v APGE, který z obyčejného videa (mobil, webkamera, záznam z YouTube s povolením) vytvoří animaci pro postavu
z Persony / Klay. Bez obleku, bez markerů, bez internetu. Výsledek jsou běžné klíče animace v Klay, které jde dál
ručně upravit.

Pro koho: autor PS1 / low-poly hry, který potřebuje rychle chůzi, běh, gesta, údery, sednutí, zvednutí předmětu…
Nejde o filmovou kvalitu, jde o věrohodný pohyb za pár minut místo hodin ručního klíčování.

## 2. Je to realistické?

**Ano, v omezeném rozsahu.**

Spolehlivé:
- jedna osoba celá v záběru;
- statická kamera, dobré světlo;
- pohyby těla: chůze, běh, skok, gesta, boj, tanec.

Slabé (pro hru ale použitelné po ručním doladění):
- prsty;
- rotace hlavy a zápěstí okolo vlastní osy;
- přesná hloubka (dopředu / dozadu);
- kontakt nohou se zemí;
- zakryté končetiny.

Mimo rozsah první verze:
- obličej / mimika;
- více lidí;
- pohyblivá kamera;
- interakce s objekty.

Podobné nástroje existují (Rokoko Vision, DeepMotion, Move.ai), takže princip je ověřený. Naše výhoda: běží lokálně
a výsledek jde rovnou do Klay a na postavy z Persony.

## 3. Pipeline

```
video ──► snímky ──► 2D/3D póza ──► vyhlazení ──► retarget na kostru ──► nohy na zem ──► klíče Klay
          (ffmpeg)   (model)        (filtr)       (Persona 15 kostí)    (foot lock)      (redukce)
```

1. **Načtení videa.** Dekódování na snímky (Godot VideoStreamTheora neumí MP4, takže ffmpeg jako externí program,
   nebo předpřevod). Volba úseku (od–do), FPS (výchozí 30) a ořez na osobu.

2. **Odhad pózy.** Model pro odhad pózy vrátí pro každý snímek klouby (2D v obraze a odhad 3D v metrech) a jistotu
   každého bodu.

   Kandidáti (licence je nutné ověřit před použitím):

   | Kandidát | Typ | Licence |
   |---|---|---|
   | MediaPipe Pose Landmarker (BlazePose) | 33 bodů, i „world“ 3D souřadnice, rychlý na CPU | Apache 2.0 |
   | RTMPose / RTMW3D (MMPose) | přesnější | kód Apache 2.0, váhy ověřit |
   | MotionBERT, VideoPose3D | zvednutí 2D → 3D přes časové okno, plynulejší hloubka | VideoPose3D je CC BY-NC (nekomerční) → nepoužít |

   Doporučení pro fázi 1: **MediaPipe** (licence, rychlost, 3D body přímo).

   Běh modelu:
   - ONNX Runtime (MIT) z C++ modulu; nebo
   - pomocný Python proces (jednodušší prototyp, horší distribuce).

   Cíl: vše uvnitř APGE.exe bez instalace Pythonu.

3. **Vyhlazení.** One Euro filtr na každý bod (málo zpoždění, potlačí třes). Vynechání bodů s nízkou jistotou a
   doplnění interpolací. Volitelně silnější vyhlazení pro „cinematic“.

4. **Retarget.** Z bodů spočítat rotace kostí Persony: Hips, Spine, Chest, Neck, Head, ramena / paže / předloktí,
   stehna / lýtka / chodidla (15 kostí jako v `apge_character`).
   - Délky kostí se berou z cílové postavy, ne z videa → žádné natahování končetin.
   - Rotace kosti = rotace z klidového směru kosti do směru (kloub → další kloub).
   - Twist (rotace kolem osy):
     - předloktí: odhad z dlaně / palce;
     - hlava: z očí a uší;
     - pánev: z kyčlí.
   - Kořen (Hips): posun ve světě z polohy pánve, výška z nejnižšího chodidla.

5. **Nohy na zem (foot lock).**
   - Detekce kontaktu: rychlost chodidla < práh a chodidlo nejníž.
   - Během kontaktu se chodidlo zamkne na místě a nohu dopočítá IK se dvěma klouby (stehno, lýtko).
   - Odstraní klouzání nohou, hlavní vadu mocapu z videa.

6. **Klíče do Klay.**
   - Redukce klíčů: Ramer–Douglas–Peucker na křivkách, chyba pod X°.
   - Uložení jako nová animace na postavě v Klay (formát, který už Klay používá pro animace Persony, ADR-472).
   - Volitelně smyčka: srovnání prvního a posledního snímku chůze.

## 4. UI (návrh)

Nový nástroj v Tools, nejdřív v kategorii **Experimental** (ADR-486). Okno má tři části.

- **Vlevo:** video s nakreslenou kostrou (body a čáry, barva podle jistoty), časová osa a úsek od–do.
- **Vpravo:** 3D náhled cílové postavy (Persona / Klay), přehrávání synchronně s videem.
- **Panel nastavení:**
  - cílová postava;
  - FPS;
  - vyhlazení (slider);
  - foot lock zap/vyp;
  - smyčka;
  - kořen „na místě“ / „s pohybem“;
  - tlačítka **Analyze** a **Send to Klay**.

Ikony a vzhled: prompty pro Gemini jsou v `docs/MIMIKR_GEMINI_PROMPTY.md` (8 promptů, akcent #9B7BFF; obrázky do `Downloads/APGE/Mimikr/`).

## 5. Fáze

| Fáze | Obsah | Odhad |
|---|---|---|
| 0 – rešerše | ověřit licence modelů, velikost ONNX modelu, rychlost na slabším PC, převod videa | 1 sezení |
| 1 – prototyp | MediaPipe 3D body → retarget na Persona kostru → klíče do Klay, bez foot locku; test na chůzi a mávnutí | 2–3 sezení |
| 2 – kvalita | One Euro filtr, foot lock + IK, redukce klíčů, smyčka, vynechání nejistých bodů | 2 sezení |
| 3 – UI | okno nástroje, náhled kostry na videu, synchronní 3D náhled, ikony z Gemini | 2 sezení |
| 4 – doladění | twist zápěstí / hlavy, ruce (volitelně model ruky), více formátů videa, dávkové zpracování | dle potřeby |

## 6. Rizika

- **Hloubka z jedné kamery** je nejistá. Pohyby přímo ke kameře vyjdou ploše. Zmírnění: časové okno (2D → 3D lifting)
  a návod „natáčej z boku / ze 3/4“.
- **Distribuce modelu a runtime** (ONNX Runtime ~10–20 MB, model 5–30 MB) zvětší instalátor. Řešení: stáhnout až při
  prvním použití nástroje (jako volitelný balík).
- **Video dekódování:** Godot neumí MP4/H.264. Řešení: přibalený ffmpeg (LGPL build) nebo převod přes systém.
  Licenci ffmpeg buildu ověřit.
- **Licence vah modelů:** některé jsou jen pro nekomerční použití → do enginu jen Apache / MIT / BSD.
- **Výkon:** MediaPipe na CPU zhruba 20–60 snímků/s. Desetisekundové video je tedy hotové do pár sekund, v pořádku
  i na slabším PC.

## 7. Co je potřeba od uživatele

1. Souhlas s fází 0–1.
2. Krátká testovací videa (chůze, běh, mávnutí, úder), ideálně 5–10 s, statická kamera, celá postava.
3. Rozhodnutí, zda je přijatelné stahovat model až při prvním použití (menší instalátor).

## 8. Odkazy v projektu

- Kostra a postava hráče: `module/apge_character.cpp` (15 kostí Persony).
- Animace v Klay a z Persony: ADR-472.
- Experimentální nástroje v Tools: ADR-486.
- Předávka: `docs/project/PREDAVACI_DOKUMENT.md` (řádek „Rozpracováno“ odkazuje sem).

## 9. Rozhodnutí uživatele (2026-12-16)

- **Model je součást enginu** (nástroj v APGE, žádné stahování při použití).
- **Video se vkládá přímo do nástroje.** Po vytvoření a uložení animace se video ze souborů hry (projektu) **smaže** –
  v projektu zůstane jen animace. (Video se tedy nekopíruje do `res://` natrvalo; nástroj ho drží jen po dobu práce.)
- Testovací videa: volně licencovaná z webu (viz 10.5).

## 10. Fáze 0 – výsledky (2026-12-16)

### 10.1 Model pózy
- **MediaPipe BlazePose GHUM (full)** – kód i váhy Apache 2.0, 33 bodů těla + 2D i 3D („world“, metry, střed v pánvi).
  Soubor `pose_landmark_full.tflite` (6,4 MB) je přímo v balíčku `mediapipe` 0.10.18 (PyPI).
- Převod do ONNX (`tf2onnx --opset 17`) **funguje**: `pose_landmark_full.onnx` 12,8 MB (fp32), vstup `[1,256,256,3]` RGB 0–1,
  výstupy: 39×5 bodů v obraze (x, y, z, viditelnost, přítomnost), přítomnost osoby, maska, heatmapy, **39×3 bodů ve světě**.
- **Detektor osoby** (`pose_detection.tflite`) se převést nepodařilo (chyba tf2onnx). Náhrada: na 1. snímku uživatel
  potáhne obdélník kolem postavy (nebo celý snímek), dál se výřez sleduje z bodů předchozího snímku – ověřeno, funguje.
- Alternativa: RTMPose / RTMW (OpenMMLab, Apache 2.0) – přesnější, ale RTMW3D-x má ~370 MB; ponechat jako zálohu.

### 10.2 Běh modelu – ONNX Runtime
- MIT licence, CPU knihovna několik MB (`onnxruntime.dll` + C API `onnxruntime_c_api.h`).
- Engine se staví MinGW → ONNX Runtime **načíst za běhu** (`LoadLibrary` + `OrtGetApiBase`, čisté C API – bez problémů
  s C++ ABI). Když DLL chybí, nástroj jen napíše, že Mocap není k dispozici; zbytek enginu běží.
- Model 12,8 MB jde do enginu (gen.h / soubor vedle exe); případně fp16 / int8 pro menší velikost (ověřit přesnost).

### 10.3 Měření (cloud, 2 jádra CPU, ONNX Runtime 1.32, Python prototyp)
- **~11 ms na snímek** (256×256) → 10 s videa při 30 fps (300 snímků) ≈ 3–4 s analýzy. Na slabším PC odhad 2–4× víc, pořád OK.
- Test se **známou pravdou**: postava z Persony vyrenderovaná v APGE (chůze z boku, běh ze 3/4 zezadu, 60 snímků), úhly
  kloubů z modelu proti úhlům kostí:

  | Test | Koleno blíž ke kameře | Koleno vzadu (zakryté) | Loket |
  |---|---|---|---|
  | Chůze z boku | chyba 5,5°, korelace 0,89 | 11,3°, 0,72 | 7,7°, 0,84 |
  | Běh ze 3/4 | 16,4°, 0,84 | 24,6°, 0,63 | 8,2° (malý rozsah pohybu) |

  Body sedí na postavě i u PS1 stylu (obrázky `tests/mocap/`). Závěr: průběh pohybu se chytá dobře, absolutní úhly
  hlavně u zakryté nohy a do hloubky kolísají → **nutné vyhlazení, foot lock a omezení kloubů** (fáze 2).
- Pozor na strany: u paží Persony vyšla lepší shoda s prohozenou stranou → ve fázi 1 ověřit, které strany kostí
  odpovídají levé / pravé MediaPipe (zrcadlení pohledu).

### 10.4 Video ve Windows
- Godot umí jen Ogg Theora (H.264 kvůli patentům ne). Řešení: **Windows Media Foundation** (`IMFSourceReader`,
  výstup RGB32) – je součástí Windows, dekóduje MP4 / H.264 / HEVC kodeky systému, engine nic nepřibaluje. Hlavičky jsou
  v MinGW (`mfreadwrite.h`). Linux: zatím jen převedené .ogv (Theora) nebo sekvence obrázků.
- Alternativa ffmpeg (LGPL DLL, desítky MB) – zbytečně velké.

### 10.5 Testovací videa
- Cloud nemá přístup na weby s videi; videa stáhne uživatel. Vhodné zdroje s volnou licencí: **Mixkit** (Mixkit License,
  bez vodoznaku, např. „young man seen in full body in profile walking“), Pexels (Pexels License). Vybírat: celá postava,
  statická kamera, 5–10 s, z boku nebo ze 3/4.
- Do té doby slouží jako testovací sada **videa z Persony** (renderované v APGE) – mají přesnou pravdu (kosti), takže jde
  měřit přesnost každé změny automaticky.

### 10.6 Doporučení pro fázi 1
1. C++ modul `APGEMocap`: Media Foundation → snímky; ONNX Runtime (dynamicky) → body; sledování výřezu; uložení bodů.
2. Retarget na 15 kostí Persony (+ Mixamo jména), délky kostí z cílové postavy, kořen z pánve.
3. Klíče do Klay (formát animací Persony, ADR-472); automatický test na renderech z Persony (chyba úhlů jako dnes).
4. Video jen dočasně v nástroji; po uložení animace se smaže z projektu (rozhodnutí uživatele).
