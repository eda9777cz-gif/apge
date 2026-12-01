# APGE render pipeline – plán (ADR-148)

Cíl: fotorealistické osvětlení (RDR2 / GTA VI) plynule ve velkém otevřeném světě. Postup ve dvou úrovních.

## Úroveň 1 – vlastní průchody nad Forward+ Godotu (GDScript + GLSL, bez úprav C++)
Všechny průchody jako `CompositorEffect` řízené jedním uzlem prostředí; sdílí historii snímků, matice a nastavení kvality.

| Pořadí | Průchod | Stav |
|---|---|---|
| po neprůhledné geometrii | APGE RT: AO, kontaktní stíny, GI 1 odraz, odrazy blízko (`systems/rendering/apge_rt`) | hotovo (ADR-142–146) |
| po neprůhledné geometrii | **mraky s hloubkou** (compute, poloviční rozlišení + časová rekonstrukce) – mraky před horami, let nad mraky | další |
| po neprůhledné geometrii | **mapa propustnosti mraků ke slunci** (2D, kolem kamery) → stíny mraků na terénu, **god rays** ve volumetrické mlze | další |
| po průhledných | kapky deště (dopady, kroužky v kalužích přes mapu vln), mokré povrchy | plán |
| post | filmová kamera: anamorfní záře, zrno, vinětace, chromatická aberace, automatická expozice | plán |

Rozpočet na RTX 3060 při 1080p: RT ≤ 3 ms, mraky ≤ 1,5 ms, mlha a god rays ≤ 1 ms, post ≤ 0,5 ms.
Optimalizace: poloviční / čtvrtinové rozlišení s časovou rekonstrukcí, kvalita podle vzdálenosti (blízko RT, dál
screen-space, dál předpočítané), střídání aktualizací po snímcích (šachovnice), jen viditelné okolí kamery.

## Úroveň 2 – vlastní G-buffer (úprava C++ jádra Godotu)
Albedo, kovovost a drsnost pro přesné RT GI a odrazy kovů, deferred světla pro tisíce lamp města.
Vyžaduje vlastní build Godotu 4.7.2 (fork) – **rozhodnutí uživatele**, zatím neprováděno.

## Nanite-like (ADR-154)
- **Úroveň 1 (hotovo):** `systems/rendering/apge_lod` – automatické LOD přes meshoptimizer v Godotu, culling podle velikosti na obrazovce, automatické okludery.
- **Úroveň 2 (C++, povoleno uživatelem):** modul `modules/apge_meshlets` ve vlastním buildu Godotu 4.7.2 – při importu rozdělit sítě na shluky (~128 trojúhelníků), postavit DAG zjednodušených skupin shluků (chyba v objektovém prostoru), za běhu compute shader vybere shluky podle chyby na obrazovce, otestuje frustum a Hi-Z okluzi (dva průchody s hloubkou minulého snímku) a vykreslí je nepřímým kreslením (indirect draw). Navazuje na RenderingDevice Forward+.

