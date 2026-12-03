# Doplnění do dokumentace pro začátečníky – UI Theme, Zvířata a Food Chain, Vozidla

> Sekce k vložení do dokumentu pro začátečníky (je na druhém účtu). Stav: APGE 2026.12.20 (ADR-328 až ADR-330).

---

## UI Theme – vzhled menu a HUD

**K čemu je:** na jednom místě nastavíš, jak vypadá celé UI tvé hry (tlačítka, okna, písma, zvuky kliknutí), a jedním klikem dostaneš hotové obrazovky: hlavní menu, pauzu, nastavení, ukládání a načítání, HUD, inventář, načítací obrazovku, obrazovku smrti a titulky.

**Kde ho najdeš:** karta **Tools** → **UI Theme**.

**Jak na to:**
1. Vlevo vyber **styl** (Clean Dark, Clean Light, Horror, Retro PS1, Pixel, Sci-fi). Hned uvidíš náhled uprostřed.
2. Uprav **barvy** (hlavní, akcent, pozadí, panely, text…), **písmo** (vlastní font, velikosti, VELKÉ nadpisy), **tvar** (zaoblení, okraje, stíny) a **zvuky** (najetí, klik, zpět).
3. Nahoře přepínej rozlišení náhledu (1080p, 720p, široké, Steam Deck), ať vidíš, jak to vypadá všude.
4. Vpravo můžeš doladit jednotlivé prvky (tlačítko, panel, posuvník…). Hodnota **Auto** se dopočítá ze základních barev.
5. **Add to project** přidá vybranou obrazovku, **Add all screens** všechny. Uloží se do `res://ui/` a motiv do `res://ui/theme.tres` – projekt ho použije automaticky.

**Tipy:**
- Existující obrazovky se nepřepíšou – klidně je po přidání uprav.
- HUD čte život a staminu z hráče, cíl z questů (Story). Inventář se otevírá klávesou Tab.
- Nastavení hry (rozlišení, kvalita, hlasitost, ovládání) se ukládá do `user://settings.cfg`.
- Ctrl+Z / Ctrl+Y = zpět / znovu, Ctrl+S = uložit.

---

## Zvířata a Food Chain

**K čemu to je:** zvířata, která se ve světě chovají sama – pasou se, pijí, spí, utíkají před dravci, loví, žijí ve stádech a smečkách, ptáci létají v hejnech a ryby plavou. Kdo koho loví a kdo se koho bojí, nastavíš v grafu **Food Chain**.

### Zvíře do scény
1. **Přidat uzel** → kategorie **Nature** → **APGEAnimal**.
2. V Inspektoru u **Profile** vytvoř nový **APGEAnimalProfile** a v poli **Preset** vyber předlohu: jelen (deer), divočák (boar), vlk (wolf), medvěd (bear), zajíc (rabbit), liška (fox), kráva (cow), ovce (sheep), pes (dog), pták na zemi (ground_bird), hejno ptáků (bird_flock), dravec (raptor), ryba (fish), zombie zvíře (zombie_animal).
3. Hotovo – spusť hru. Bez modelu dostane zvíře jednoduché tělo; svůj model (třeba z Klay) vlož jako dítě uzlu. Animace pozná podle jmen (idle, walk, run, eat…), nebo je nastavíš v předloze.
4. **Debug AI** ukáže nad zvířetem, co právě dělá a proč.

### Hodně zvířat najednou – spawn zóna
1. Přidej **APGEAnimalSpawner**, nastav oblast (krabice, kruh, polygon, nebo celý svět kolem hráče).
2. Do **Entries** přidej druhy a počty. Zvířata se objevují mimo pohled hráče a mizí, když je daleko.
3. Můžeš omezit hodiny (noční vlci), déšť, výšku letu ptáků nebo hladinu pro ryby.

### Food Chain – kdo koho jí
1. **Tools** → **Food Chain**.
2. Bubliny = druhy, šipky = vztahy. **Pravým tlačítkem táhni** od jednoho druhu k druhému a vyber vztah: loví (eats), spásá (grazes), bojí se (fears), brání se (defends).
3. **+ druh** přidá zvíře, rostlinu, hráče nebo lidi. **New animal preset** uloží novou předlohu do `res://animals`.
4. **Simulace** ukáže, jak se budou počty vyvíjet (30 dní až 3 roky) a upozorní na vymření nebo přemnožení.
5. Uloží se jako `res://animals/food_chain.tres` – zvířata ve hře ho čtou sama.

**Chceš chování změnit úplně?** Připoj k APGEAnimal skript ze šablony **APGE Animal – full code**: dostaneš celé chování v GDScriptu a můžeš v něm upravit cokoli.

---

## Vozidla

**K čemu jsou:** auta, do kterých hráč nastoupí a jezdí jako v GTA – s kamerou za autem, světly, zvuky, poškozením – a provoz, který sám jezdí po silnicích tvého světa.

### Auto do scény (nejrychlejší cesta)
1. **Tools** → **Vehicles**.
2. Vlevo vyber předlohu: Compact, Sedan, Sports, Muscle, SUV, Offroad, Pickup, Van, Truck, Bus, Police, Taxi. Dole vidíš statistiky (rychlost, zrychlení, ovladatelnost, brzdy, odolnost).
3. Klikni na **Test drive** – hned jezdíš na zkušební dráze s rampami a provozem (Esc = konec).
4. Líbí se ti? Klikni na **Add to scene** – auto se objeví před tvým 3D pohledem.
5. Ve hře dojdi k levým předním dveřím a stiskni **E**.

**Ovládání v autě:** W / S = plyn a brzda (dlouhé S = couvání), A / D = zatáčení, mezerník = ruční brzda (smyk), V = kamera (daleko / blízko / z kapoty), H = klakson, L = světla, G = maják (policie), E = vystoupit, myš = rozhlížení. Funguje i gamepad (spouště = plyn a brzda).

### Vlastní auto
1. Vyber předlohu, změň cokoli vpravo (rychlost, hmotnost, přilnavost, barvu, zvuky…) a klikni na **+ New vehicle** – uloží se do `res://vehicles`.
2. **Model:** klikni na **Model in Klay**, v Klay vyber **New → Car (Vehicle)**, uprav ho a exportuj (.glb). Pak ve Vehicles u **Model** vyber exportovaný soubor. Kola, dveře a světla se točí, otvírají a svítí samy.
3. Vlastní model odjinud: pojmenuj díly `wheel_fl`, `wheel_fr`, `wheel_rl`, `wheel_rr` (kola), `door_fl`… (dveře), `headlight_l`… a `taillight_l`… (světla). Auto musí mířit k −Z.
4. Zvuky můžeš nechat prázdné – engine si zvuk motoru, klaksonu a sirény vyrobí sám.

### Provoz
1. Nakresli silnice nástrojem **World** (křivka APGEWorldPath, druh Road), nebo použij silnice z mapových dat.
2. Ve Vehicles klikni na **Add traffic** (nebo přidej uzel **APGETrafficSpawner**).
3. Nastav počet aut a vzdálenosti. Auta jezdí v pruzích, zastavují za ostatními, troubí a na křižovatkách odbočují. Daleko od hráče jezdí bez fyziky, takže jich může být hodně.
4. **Debug Draw** ukáže pruhy, po kterých provoz jezdí.

### Poškození
Zapnuté je **Damage Enabled**: auto se při nárazu promáčkne, ubývá mu zdraví, kouří a nakonec hoří. **Can Explode** povolí výbuch. Z kódu: `damage()`, `repair()`, `explode()`.

### Pro pokročilé
- Signály: `entered`, `exited`, `crashed`, `damaged`, `destroyed` – připoj je třeba na misi.
- AI řidič: `follow_route(body)`, `drive_to(pozice)`, `follow(uzel)`, `stop()`.
- Vlastní řízení skriptem: `external_controls = true` a `set_controls(plyn, zatáčení, brzda, ruční_brzda)`.
- Chceš změnit úplně všechno? Připoj šablonu **APGE Vehicle – full code**.
