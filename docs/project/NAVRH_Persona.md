# Persona – tvůrce PS1 postav (návrh, ADR-466)

Stav 2026-12-14. Nástroj ve stylu MetaHuman Creator, ale pro low-poly postavy ve stylu PS1 (segmentované díly,
fotografické textury v nízkém rozlišení, žádné filtrování). Výsledek jde otevřít a dál upravit v Klay.

## Co jsme převzali z MetaHuman (veřejná dokumentace Epic / 3Lateral)

| MetaHuman | Persona |
|---|---|
| Postava = jedna společná topologie; všechny tvary jsou varianty téže sítě (DNA = geometrie + kostra + váhy, rig logic oddělený od geometrie, takže jedna kostra platí pro různé tvary) | Jedna základní síť každého dílu se stejným počtem vrcholů; tvar = parametry (morfy). Kostra Klay (skupiny = kosti) je stejná pro všechny postavy → animace platí pro všechny |
| Blend: míchání až 3 předloh v trojúhelníku, globálně nebo jen po oblastech (oči, nos, ústa, čelist…) | Blend: 3 předlohy v trojúhelníku, celá postava nebo jen vybraná oblast |
| Head Transform (velké oblasti) a Head Sculpt (malé oblasti) přes značky na obličeji; výsledek se „drží“ v prostoru skutečných lidí z databáze skenů | Značky na obličeji a těle (tah myší) – pohyb se promítne do parametrů a omezí na rozsah předloh, takže tvář zůstane lidská |
| Body Params (výška, proporce), symetrie | Body: výška, postava, svaly, tuk, ramena, boky, délka končetin; symetrie zap./vyp. |
| Skin, Eyes, Hair, Makeup, Clothing jako samostatné vrstvy | Skin (fotka obličeje + tón), Eyes, Hair, Beard, Brows, Clothing (top / bottom / shoes / doplňky) |
| Export do DCC (Maya) | Export do Klay (.klay: díly = sítě, kosti = skupiny, atlas textury) a do scény (.tscn s animacemi) |

Patenty a whitepaper Rig Logic se týkají hlavně obličejového rigu (FACS, korekční tvary, LOD) – to pro PS1 styl
nepotřebujeme. Persona nepoužívá žádná data ani kód Epic; databázi skenů nahrazuje sada vlastních předloh.

## Obsah nástroje (v1)

1. **Presets** – galerie předloh (muž, žena, starší, mladý, silný, hubený…), klik = nová postava.
2. **Blend** – 3 předlohy do trojúhelníku, tečka uprostřed = mix; přepínač Celá postava / oblast (oči, nos, ústa,
   čelist, lícní kosti, uši, hlava, trup, ruce, nohy).
3. **Face** – značky na obličeji (tah = posun oblasti), slidery po oblastech, symetrie.
4. **Body** – výška, hmotnost, svaly, ramena, hrudník, pas, boky, délka rukou a nohou, velikost hlavy, ruce, chodidla.
5. **Skin** – fotka obličeje (z knihovny nebo vlastní obrázek), tón pleti, stáří / vrásky, rumělka, zrnitost.
6. **Eyes & brows** – barva duhovky, obočí (tvar, barva).
7. **Hair & beard** – účesy (low-poly karty a slupky), barva, vousy / strniště.
8. **Clothing** – top (tričko, mikina, bunda, košile, šaty, overal), bottom (džíny, kraťasy, tepláky, sukně),
   boty, doplňky (brýle, čepice, hodinky); barva / látka z knihovny / vlastní obrázek.
9. **Body / Pose / Animation** – kostra jako v Klay, předlohy animací idle, walk, run, talk, wave (generují se pro
   každou postavu); náhled pózy; otáčení postavy, světla náhledu (studio / růžová / noc jako na ukázkách).
10. **Look** – PS1 vzhled náhledu: chvění vrcholů, afinní textury, nízké rozlišení, dither (zap./vyp.).
11. **Export** – Open in Klay (.klay) a Add to scene (.tscn s AnimationPlayer); uložení postavy .persona (JSON).

## Grafika (Gemini) – viz `PERSONA_GEMINI_PROMPTY.md`

Ikony (24), maskot + logo, ikona a obálka do Tools, fotky obličejů (2 listy), látky (seamless), přední díly
oblečení, vlasy a boty.
