# APGE – fotorealismus a výkon (studie, ADR-287)

> Stav 30. 11. 2026. Co vytváří dojem fotorealismu, jak to řeší jiné enginy, co z toho APGE má a co doplnit,
> a jak to všechno udržet na minimální sestavě **RTX 2050 (4 GB VRAM) + Core i5 + 16 GB RAM: 1080p 30 FPS s upscalingem,
> RT volitelný, výchozí bez RT** (rozhodnutí uživatele 30. 11.).

## 1. Co dělá obraz fotorealistickým

Fotorealismus nevzniká jedním efektem, ale souhrou šesti vrstev. Pořadí odpovídá tomu, jak moc chyba v dané vrstvě
„prozradí“ počítačovou grafiku:

1. **Světlo a expozice** – jediné slunce se správnou energií vůči obloze, HDR, expozice jako u fotoaparátu,
   filmový tonemapping (AgX/ACES), bílá rovnováha. Nesoulad energie slunce, oblohy a expozice je nejčastější chyba.
2. **Nepřímé světlo a zastínění** – odražené světlo (GI), ambientní okluze ve všech měřítkách (kontakt → objekt → les →
   údolí), spekulární okluze. Bez nich objekty „plavou“ a les svítí zevnitř.
3. **Atmosféra a měřítko** – vzdušná perspektiva (modrání a blednutí dálky), opar, objemové mraky s vlastním stínem,
   mlha v údolích. Právě dálka (modré hřebeny v pozadí) prodává velikost světa.
4. **Hustota a variabilita přírody** – tráva v trsech (ne rovnoměrný koberec), květy, keře na okrajích lesa, doprovodná
   zeleň potoků, ostré okraje lesa, žádné opakování. Les až k obzoru bez impostorů.
5. **Materiály (PBR)** – správné albedo (tráva není neonová), drsnost, normálové a výškové mapy, míchání vrstev podle
   výšky, prosvítání listí, vlhkost.
6. **Kamera a obraz** – stabilní obraz bez mihotání (TAA/FSR 2), jemná hloubka ostrosti do dálky, odlesky, adaptace oka.

## 2. Techniky podle oblastí (reference, cena, stav APGE)

| Oblast | Technika (kdo ji používá) | Cena (orientačně) | APGE | Doplnit / poznámka |
| --- | --- | --- | --- | --- |
| Obloha a atmosféra | Hillaire 2020 (Unreal): malé LUT tabulky (transmitance, vícenásobný rozptyl, obloha, vzdušná perspektiva), škáluje od mobilu po PC | < 0,5 ms | Fyzikální obloha Rayleigh/Mie/ozon, vzdušná perspektiva (ADR-216) | Ověřit barvu dálky proti referenci (Chlorophyll: modré hřebeny) |
| Mraky | Nubis / Horizon (raymarch objemu, nízké rozlišení + časová rekonstrukce) | 1–3 ms | 2 vrstvy, bouřkové věže, stíny mraků | Na Performance méně kroků (`cloud_steps`) |
| Mlha | Froxely (Frostbite, Godot) + přízemní mlha | 0,5–1,5 ms | Godot froxely + APGE objem (Koschmieder) | Performance: mřížka 64 × 48 (ADR-287) |
| Nepřímé světlo | Lumen (UE5), SDFGI, probe GI; Chlorophyll: hybrid obrazovka + voxely bez RT | 1–4 ms | APGE GI (bounce mapa), hybrid SDFGI + SSIL, RT GI | Performance: jen bounce mapa (levná) |
| AO | GTAO (Activision: 0,5 ms na PS4 v 1080p, poloviční rozlišení), bitová maska viditelnosti | 0,5–1 ms | SSAO, SSIL s bitovou maskou (ADR-268), RT AO | Spekulární okluze (GTSO) – plán |
| Kontaktní stíny | Krátké paprsky v hloubkovém bufferu (Days Gone, UE) | ~0,3 ms | Ano (ADR-245) | Od ADR-287 zapnuté ve všech předvolbách |
| Stíny slunce | Kaskády; cache vzdálených kaskád (CryEngine: přes 16 km, Cyberpunk 2077: rozložení přes snímky), virtuální stínové mapy (UE5) | 2–5 ms | 4 kaskády Godotu, RT měkké stíny | **Plán:** cachované vzdálené kaskády + stíny terénu z výškové mapy (hory stíní údolí) |
| Tráva | Ghost of Tsushima: stébla na GPU, trsy (Voronoi) sdílí výšku/barvu/směr, 2 LOD, ~83 000 stébel v ~2,5 ms | 1–3 ms | Stébla Acerola, LOD, vítr, maska trávy; **trsy od ADR-287**; rozmístění ve vláknech (ADR-285) | Plán: výpočet buněk v compute shaderu přímo do bufferu |
| Les do dálky | Chlorophyll: CLOD (virtuální geometrie) + voxely pro dálku, bez impostorů, 130 FPS RTX 3080 1440p; UE 5.7 Nanite Foliage: voxely 4×4×4, assemblies | 2–6 ms | Model → voxely 12³ → 6³ → proxy (ADR-242) | Prolínání úrovní ověřit na GPU |
| Překreslování listí | Depth prepass pro alfa-test (všechny moderní enginy), deferred texturing (Horizon FW) | úspora 30–50 % | Godot Forward+ depth prepass | Kontrolovat alpha scissor u Megascans |
| Terén do dálky | Barva louky do dálky = barva stébel (šev tráva / zem), makro variace, anti-tiling; OMPV (Call of Duty) | ~0 ms | **Louka do dálky od ADR-287**, normálové/HRA mapy (ADR-284) | – |
| Odrazy | SSR, RT odrazy | 1–3 ms | SSR, RT odrazy, voda vlastní | – |
| Tonemapping | AgX/ACES, lokální tonemapping (Ghost of Tsushima), Purkyňův jev v noci | < 0,2 ms | AgX, filmová expozice | Plán: lokální tonemapping, Purkyňův jev |
| Upscaling | FSR 2 (vlastní TAA), DLSS (tensor jádra RTX 2050) | 1–2 ms | FSR 2 + dynamické rozlišení (ADR-277) | DLSS by vyžadoval NVIDIA SDK (licence) – zvážit |

## 3. Minimální sestava RTX 2050 – rozpočet

RTX 2050 (notebook) má výkon zhruba na úrovni GTX 1650, **4 GB VRAM a 64bit sběrnici**; RT jádra jsou pro hry příliš
slabá, DLSS pomáhá. Proto:

| Položka | Rozpočet (30 FPS = 33 ms) | Nastavení předvolby Performance (ADR-287) |
| --- | --- | --- |
| Rozlišení | interně ~720p (0,67) → 1080p | FSR 2, dynamické rozlišení na 30 FPS, min. 0,5 |
| Terén + louka do dálky | 3–4 ms | normálové/HRA mapy, louka do dálky |
| Tráva | 2–3 ms | hustota 55 %, dohled 75 % (`APGEGrassField::quality_*`) |
| Les | 5–7 ms | voxely + proxy (bez změny) |
| Stíny | 3–4 ms | atlas 2048, měkkost Low, 4 kaskády |
| AO + kontaktní stíny + GI | 2–3 ms | SSAO medium (poloviční), kontaktní stíny, bounce GI |
| Atmosféra, mraky, mlha | 3–4 ms | mlha 64 × 48 |
| Post (FSR 2, glow, AgX) | 2 ms | – |
| **VRAM** | **≤ 3,2 GB** | Megascans 1K–2K BC textury, terénní textury 2K BC |

Silnější GPU s předvolbou Performance zůstane na plném rozlišení (měřítko se jen snižuje) a má FPS navíc.

## 4. Plán (pořadí podle poměru realismus / práce)

1. ✅ ADR-287: louka do dálky, trsy trávy, luční květy, krajina podhůří v generátoru (meandry, okraje lesa podle svahu,
   doprovodná zeleň potoků), Performance = RTX 2050.
2. ✅ ADR-288: stíny terénu z výškové mapy (hory stíní údolí za dosahem kaskád). Zbývá: cache vzdálených kaskád.
3. Spekulární okluze (GTSO z bent normal SSAO) – lesklé plochy v zastínění nesvítí.
4. Lokální tonemapping + Purkyňův jev (noc).
5. Tráva a keře výpočtem na GPU (compute shader zapisuje přímo do bufferu MultiMeshe).
6. Automatická předvolba podle GPU (VRAM ≤ 4 GB → Performance) a měřič VRAM v ladicím panelu.

## 5. Zdroje

- Chlorophyll Engine (Toni Macaroni): CLOD + voxely pro dálku, hybridní GI bez RT – wccftech.com, playstylegame.com (11/2026)
- Unreal Engine 5.7 Nanite Foliage (voxely 4×4×4, assemblies) – dev.epicgames.com/documentation/unreal-engine/nanite-foliage
- E. Wohllaib: Procedural Grass in Ghost of Tsushima (GDC 2021); J. Patry: Lighting, Atmosphere, and Tonemapping in Ghost of Tsushima (SIGGRAPH 2021)
- S. Hillaire: A Scalable and Production Ready Sky and Atmosphere Rendering Technique (EGSR 2020); Physically Based Sky, Atmosphere and Cloud Rendering in Frostbite (2016)
- J. Jimenez a kol.: Practical Real-Time Strategies for Accurate Indirect Occlusion (GTAO/GTSO, Activision 2016)
- CryEngine Cached Shadows; Dybisz: Shadows Optimizations in Cyberpunk 2077 (SIGGRAPH 2021); Insomniac CSM Scrolling (2012)
- J. McLaren: Adventures with Deferred Texturing in Horizon Forbidden West (GDC 2022)
- Godot docs: Resolution scaling (FSR 2 na slabých GPU), 3D antialiasing
- Notebookcheck: GeForce RTX 2050 Mobile (výkon ~GTX 1650, 4 GB, 64 bit)
