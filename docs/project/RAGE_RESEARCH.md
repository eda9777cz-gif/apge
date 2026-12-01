# RAGE a plán otevřeného světa v APGE

## Veřejně doložené techniky

| Zdroj | Co popisuje |
|---|---|
| [Aaron Garbut o vývoji GTA V](https://www.techradar.com/news/gaming/the-tech-that-built-an-empire-how-rockstar-created-the-world-of-gta-5-1181281) | Původ RAGE v sadě komponent pro vykreslování a fyziku, postupné sjednocení nástrojů. V GTA V přispělo vylepšené streamování k plynulým přechodům mezi hrou a scénami. |
| [Fabian Bauer, SIGGRAPH 2019](https://advances.realtimerendering.com/s2019/) | RDR2 propojuje oblohu, objemové mraky a mlhu s nepřímým osvětlením oblohy. |
| [Rockstar, nastavení a benchmark RDR2 na PC](https://support.rockstargames.com/articles/4dhIZ7x25mF7gO4NEhlUO9/graphics-performance-tuning-in-red-dead-redemption-2-on-pc) | Samostatné rozpočty kvality vody, odrazů, blízkých i vzdálených volumetrických efektů, světel a stínů. Hra obsahuje reprodukovatelné grafické měření. |
| [Alastair MacGregor, The Sound of GTA V](https://www.gdcvault.com/play/1021165/The-Sound-of-Grand-Theft) | Produkční postupy pro ozvučení otevřeného světa. [Rozhovor se zvukovým týmem](https://www.audiotechnology.com/features/grand-theft-audio) popisuje výběr hlasů podle vzdálenosti a priority i modulární syntézu AMP. |
| [Making the Believable Horses of RDR2, GDC](https://media.gdcvault.com/GDC%2B2021/making_horses_gdc2021.pdf) | Vrstvy lokomoce, synchronizační značky jezdce a koně, analýza terénu a volba pohybů z dat a kontextu. |
| [Mike Jones, lokomoce hráče v RDR2](https://gdconf.com/article/learn-the-secrets-of-red-dead-redemption-2-s-player-locomotion-at-gdc/) a [Alex O’Dwyer, zvířata v RDR2](https://gdconf.com/article/learn-how-rockstar-breathed-life-into-the-wildlife-of-red-dead-redemption-2-at-gdc/) | Produkce a technická podpora lokomoce postav a animace ekosystému. |
| [Take-Two, US11071916B2](https://patents.google.com/patent/US11071916B2/en) | Hierarchická navigace s hrubým grafem nad detailní sítí. Patent dokládá návrh. Jeho nasazení v konkrétní hře z něj nelze určit. |

Veřejné materiály popisují vybrané systémy a konkrétní hry. Podoba interního plánovače,
formáty streamovaných dat, rozpočty simulace a přesné rozhraní middleware se z nich nedají spolehlivě odvodit.
Následující etapy jsou návrhem pro APGE na Godotu 4.7.2.

## Etapy implementace

| Etapa | Navázání na projekt | Kritérium dokončení |
|---|---|---|
| 1. Měření streamingu | Rozšířit existující benchmark budov, `perf_probe` a `FrameSpikeLogger`. Zaznamenat čas první použitelné oblasti, špičky front, p95/p99 času snímku, draw calls a RAM. | Stejná trasa centrem a přes hranici regionu dává srovnatelné výstupy pro pěší přesun, rychlý průjezd a teleport. Headless měří CPU a fronty, grafický běh měří vykreslování. |
| 2. Streaming a dlouhý dohled | `StreamPriority`, `RegionChunkLoader`, HLOD domů, impostory a líné interiéry. Měřit a ladit předstih, rušení zastaralých úloh, uvolňování paměti a skoky přes velké vzdálenosti. | Po rychlém návratu zůstávají stabilní ID a delty, okolí cíle má kolize před převzetím ovládání. Cíl na GTX 1070/RX 580 při 1080p je 60 FPS, méně než 3 000 draw calls, 4 ms na instanciaci za snímek a méně než 6 GB RAM. |
| 3. Populace a navigace | Populace NPC po chuncích. Přidat hrubé trasy mezi chunky, lokální navigaci v aktivní oblasti a řidší simulaci vzdálených NPC. | Entita projde hranicí regionu, uchová ID i stav po uspání a reaguje na zavřený průchod při lokálním přepočtu. |
| 4. Lokomoce a fyzické reakce | Komponenty postav, `AnimationTree` a Jolt. Vrstvit pohyb, kontakt chodidel, interakční animace a přechody do ragdollu. Profilovat vzdálené postavy samostatně. | Stejné vstupy fungují na rovině, schodech a svahu, kontakt animace s interakcí je ověřitelný a fyzika zůstává stabilní při 60 Hz. |
| 5. Doprava a vozidla | Silniční graf z dostupných geodat, směry a návaznosti pruhů tam, kde jsou doložené. Rozšířit statické modely vozidel o ovládání, povrchy a vzdálenou simulaci dopravy. | Vozidlo přejede hranici chunku, reaguje na uzávěru a jeho stav přežije načtení uložené hry. |
| 6. Počasí, voda a povrchy | `GameDaylight`, `WeatherModel`, `WaterLayer` a PS1 materiály. Sladit mlhu, mraky a okolní osvětlení, přidat odstupňovanou kvalitu vody, přechod brodění/plavání a proud podle dostupných podkladů. | Přechod počasí je plynulý po uložení i načtení, voda má konzistentní fyziku a vypnutí efektů obnoví funkční scénu. |
| 7. Prostorový zvuk | Navázat na zvukovou kulisu ADR-096, kroky, `NoiseEmitter`, povrchy a Godot audio busy. Přidat zóny, přechod interiér/exteriér, omezení počtu hlasů a levný útlum při zakrytí. | Dveře mění slyšitelnost, zvuk zůstává čitelný v hustém centru a vypnutí zvukové vrstvy zachová herní události hluku. |
| 8. Události světa a režie | `StudioSceneRuntime`, Studio C a `LoadingScreen`. Znovupoužitelné spouštěče podle místa, času a stavu, sekvence kamer s připraveným okolím. | Jednu událost lze vytvořit v projektu, obnovit po načtení a bezpečně ukončit při odchodu z oblasti. |
| 9. Produkční nástroje | Diagnostika hranic, stavů a paměti chunků v existujícím editoru uzlu Svět. Validace návaznosti tras a exportu datových balíků. | Autor najde chybějící podklad nebo přerušenou trasu podle projektu, regionu a chunku. |

Etapy 1–2 dávají měření pro ostatní systémy. Navigace předchází vzdálené simulaci dopravy.

### Volumetrická atmosféra

Bauer na SIGGRAPHu popisuje voxelový rozptyl a propustnost, raymarching a využití oblohy pro okolní osvětlení a odrazy. APGE má subsamplovaný raymarch mraků. Nová blízká vrstva mlhy využívá volumetrický renderer Forward+ s omezeným dosahem a časovou reprojekcí. Hustotu přebírá ze stejného počasí jako dálkový opar. [Bauer, SIGGRAPH 2019](https://advances.realtimerendering.com/s2019/) · [Volumetrická mlha v Godotu](https://docs.godotengine.org/en/stable/tutorials/3d/volumetric_fog.html)

[Podrobný rozbor mraků a návrh pro APGE](CLOUD_RENDERING_DESIGN.md) uvádí konkrétní slidy RDR2 a samostatně obrazové reference GTA V Enhanced a GTA VI.

### Dynamické osvětlení, AO a paprsky v mlze

- **RDR2.** Bauer odděluje směrovou viditelnost, světlo oblohy a objemový rozptyl. Pro blízký objem kombinuje stíny terénu, oblačnosti a směrového světla, samostatné lokální zdroje a prostorové vzorky nepřímého osvětlení. Vzdálené objemy používají jiný rozpočet a znovu použitelné vstupy pro odrazy a světelné sondy. Proto se v APGE volby stínů, kontaktního zakrytí a energie mlhy nastavují samostatně. [Fabian Bauer, SIGGRAPH 2019, slidy 28–73](https://advances.realtimerendering.com/s2019/slides_public_release.pptx)
- **GTA VI.** Oficiální záběry z PS5 jsou referencí pro rozdíl mezi teplým přímým světlem, chladnějšími stíny a prostorovou září kolem světla. Rockstar oznámil ray-tracované stíny pro PS5 Pro. Zveřejněné materiály neurčují algoritmus AO, denoiser ani rozpočet jednotlivých efektů. [Záběry ze hry](https://www.rockstargames.com/VI/an-extended-look) · [Oznámení Rockstaru](https://www.rockstargames.com/newswire/article/89834o94713o21/pre-load-grand-theft-auto-vi-now)
- **APGE.** Přímé osvětlení zůstává v Godotu. Lokální RT přidává AO a kontaktní stín ze světové geometrie. Poloměr RT slunečního disku vychází z úhlové velikosti stejného světla a počet paprsků klesá se vzdáleností. Volumetrické paprsky vznikají v nativní mlze z viditelnosti směrového světla. Dálkový opar má vlastní rozptyl. Volitelné SSAO a SSIL doplňují volbu napájení ambientu z oblohy. [Godot Forward+ a jeho světelné efekty](https://docs.godotengine.org/en/4.7/about/list_of_features.html)

APGE RT zatím aplikuje výsledek na neprůhlednou barvu po vykreslení. Další krok je samostatný buffer viditelnosti s hloubkově a normálově řízeným odšuměním. Mapa propustnosti mraků má být společným vstupem pro světlo terénu a volumetrickou mlhu podle `CLOUD_RENDERING_DESIGN.md`.

Další prototypy: levná projekce stínů oblačnosti ze stejných dat jako sky shader, časově rozložená aktualizace prostorových vzorků světla oblohy a oddělený rozpočet pro odrazy. U každého kroku porovnat GPU čas a obraz za pohybu na cílovém hardwaru. Přesné rozpočty a implementační detaily GTA VI zůstávají veřejně nedoložené.

Každá herní vrstva má samostatné vypnutí, stav se ukládá jako delta a projektová data zůstávají
pod `ProjectManager`. Hranice 256m chunků, 4096m regionů a pevný geodetický počátek používají existující souřadnice.
Případný posun počátku za běhu vyžaduje samostatný návrh mapování fyzikálních a uložených souřadnic.

### Osvětlení a ray tracing (rešerše 2026-11-17)

- **Hardwarový ray tracing RAGE není v žádném veřejném patentu popsaný.** O GTA VI jsou veřejné jen rozbory
  trailerů (Digital Foundry: RT globální osvětlení a odrazy, pravděpodobně hybrid softwarového a hardwarového RT).
  Přesné metody Rockstaru pro RT proto nelze převzít, jen navrhnout vlastní řešení se stejným cílem.
- **[US12263404B2](https://patents.google.com/patent/US12263404B2/en) / [US11534688B2](https://patents.google.com/patent/US11534688B2/en)**
  (Take-Two, autoři z Rockstaru, priorita 2018 – období RDR2) popisují levné globální osvětlení:
  1. **Bounce map:** shora (světlo nad scénou) se vykreslí odražené světlo terénu do textury RGB + mapa výšek
     ve stejném rozlišení, box blur a mipmapy.
  2. **Za pixel:** normála se ohne k zemi, analyticky se spočte průsečík paprsku s vodorovnou rovinou ve výšce
     z mapy výšek a navzorkuje se bounce map (1 vzorek, kužel přes úroveň mipmapy podle vzdálenosti zásahu,
     nebo 4–16 kosinově rozložených vzorků). Patent to uvádí jako „výhody ray tracingu bez jeho ceny“.
  3. **Ambient Mask Volumes:** zapečená zakrytost oblohy (ambient cube, 6 hodnot) ve vrstvách – hrubý terén pro
     horizont, jemný terén streamovaný u kamery (sonda á 2 m), detailní objemy u míst zájmu, interiéry budov.
- **Godot 4.7** má v `RenderingDevice` základ hardwarového RT (BLAS/TLAS, raytracing pipeline, volání z GDScriptu),
  ale **jen pro Vulkan**. APGE na Windows používá D3D12 (`rendering_device/driver.windows`).

**Návrh pro APGE (k odsouhlasení):** nová volba osvětlení prostředí „APGE GI“ = bounce map + AMV podle patentu
(rychlé, funguje na D3D12 i GTX 1070) a nad ní volitelná vrstva hardwarového RT (Vulkan) jen v blízkém okruhu
kamery: kvalita a počet paprsků klesají se vzdáleností a viditelností, za hranicí přebírá bounce map a AMV.
