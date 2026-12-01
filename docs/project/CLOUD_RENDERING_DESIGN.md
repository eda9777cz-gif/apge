# Objemové mraky APGE

## Veřejné podklady a vizuální cíle

| Podklad | Co dokládá | Cíl pro APGE |
|---|---|---|
| Red Dead Redemption 2, Fabian Bauer na SIGGRAPH 2019 | Rockstar popisuje voxelový výpočet rozptylu a propustnosti, ray marching a návaznost atmosféry na hlavní pohled, odrazy i prostorové vzorky nepřímého světla. | Společný stav oblohy, oblačnosti, mlhy a osvětlení. Velké kupy s členitým osvětleným okrajem, tmavou základnou a čitelnou paralaxou při letu. [Rockstar na SIGGRAPH](https://advances.realtimerendering.com/s2019/) |
| GTA V Enhanced | Rockstar uvádí raytracing pro AO, GI, stíny a odrazy. Oznámení a ukázka neurčují algoritmus vykreslování mraků. | Referenční záběry použít pro vztah oblohy k dohlednosti a odrazům. Rozpočet mraků měřit samostatně od RT. [Rockstar Newswire](https://www.rockstargames.com/newswire/article/7551a7k917554a/free-upgrade-for-grand-theft-auto-v-on-pc-now-available) · [Oficiální ukázka Enhanced](https://www.youtube.com/watch?v=dtJj0So2yq4) |
| GTA VI, galerie a dodané záběry | V dodaných záběrech se střídají osvětlené kupy nad pobřežím, masivní bouřková oblast vedle jasnější oblohy a teplý opar při západu slunce. Galerie je obrazový podklad. | Počasí se musí lišit po směru pohledu i vzdálenosti. Bouřka má vlastní prostor a tmavou základnu, okolní krajina si ponechá jiný průsvit. [Oficiální galerie GTA VI](https://www.rockstargames.com/VI/media/screenshots) |
| Nubis Evolved a Nubis³ | Guerrilla popisuje řízení minimální a maximální výšky, pokrytí, typů a obálek. Pro detailní voxelové objemy využívá přeskakování prostoru pomocí vzdálenostního pole. | Vrstvy a typy podle lokálních dat. Vzdálenostní pole vyhodnotit až po měření levnější hierarchie obsazenosti. [SIGGRAPH 2022](https://advances.realtimerendering.com/s2022/SIGGRAPH2022-Advances-NubisEvolved-NoVideos.pdf) · [SIGGRAPH 2023](https://d3d3g8mu99pzk9.cloudfront.net/AndrewSchneider/Nubis%20Cubed.pdf) |

Patent [US12263404B2](https://patents.google.com/patent/US12263404B2/en) společnosti Take-Two je relevantní pro škálování nepřímého světla a ambient mask volumes. Pro samotné světlo uvnitř mraků je přímo relevantní přihláška Perfect World [WO2023273112A1](https://patents.google.com/patent/WO2023273112A1/en), která popisuje časové využití dřívějších výsledků podle změny okluze. [WO2022116659A1](https://patents.google.com/patent/WO2022116659A1/en) popisuje levnější geometrické skořepiny a slouží jako srovnání s objemovou integrací. Tyto dokumenty nedokládají interní implementaci oblaků v GTA V Enhanced ani GTA VI.

### Co přesně popsal Rockstar u RDR2

- **Tvar a typ, slidy 14–18.** Nad mapou širokou přibližně 32 km používali mapu oblačnosti ve formátu R16G16 a rozlišení 512 × 512. Každý kanál řídí pokrytí jedné vrstvy. Data počasí a denní doby je modulují. Výškové profily pro kupovité a vrstevnaté tvary vybírají z atlasu. Dvě projekce 2D deformace posouvají vzorek Perlinova a Worleyho 3D šumu, který vyřezává jemný detail ze základního tvaru.
- **Světlo, slidy 28–36.** Jeden rozptyl a druhá přímá složka aproximující vícenásobný rozptyl. Stíny oblačnosti ukládají do exponenciální stínové mapy. Hloubka ve směru ke slunci je vážená propustností. Blur a mipmapy stabilizují stíny. Ambient pro vzdálený raymarch vychází ze samostatně vykreslené oblohy.
- **Pochod a skládání, slidy 43–73.** Blízká lokální mlha používá objem řízený kamerou. Vzdálený pochod končí podle geometrie, terénu a obálky oblohy. U mraků zpřesňuje kroky. Atmosférický rozptyl se při skládání počítá v průměrné hloubce vážené výsledkem pochodu. Tenké cirry kolem 8 km používají levný samostatný vzorek 2D hustoty. Odrazy a světelné sondy dostávají zjednodušené vzorkování stejného stavu.

[Originální slidy Fabiana Bauera, 14–73](https://advances.realtimerendering.com/s2019/slides_public_release.pptx)

## Co vytváří prostorový dojem

Mrak je pole koncentrace ve světových souřadnicích. Pohyb kamery mění pořadí a délku průchodu jednotlivými shluky. Světový bod uvnitř mraku má stejnou hustotu při pohledu ze země, z boku i shora. Mapa počasí určí, kde je vzduch vhodný pro kondenzaci. Obálka vymezí základnu, vrchol a horizontální hranici. Hrubý 3D šum modeluje kupy a jemný šum eroduje obvod. Jemné detaily musí ubývat s rostoucí vzdáleností a velikostí vzorku.

Paprsek kamery postupuje přes průniky s jednotlivými oblastmi vzduchu. Pro každý úsek délky `ds` s hustotou `rho` spočítá optickou tloušťku `tau = extinction * rho * ds` a propustnost `T_step = exp(-tau)`. Rozptýlené světlo se sčítá zepředu dozadu s vahou `T_accum * (1 - T_step)`. Výsledný pixel v lineárním HDR tvoří nasčítané světlo objemu a barva za ním násobená zbytkovou propustností.

Směr ke slunci potřebuje vlastní integraci optické tloušťky. Přímý rozptyl má úhlovou fázovou funkci, díky které vznikne světlejší obrys proti slunci. Difuzní světlo oblohy a přibližný vícenásobný rozptyl projasňují stín s rostoucí výškou a mírní nepřirozeně černé plochy. Při západu se mění spektrum světla a propustnost vzduchu. Tvar mraku se mění pohybem, vývojem počasí a vlhkostí, takže přechod přes hranici denní doby nepřepne celou oblohu naráz. [Fyzikální model atmosféry a oblaků ve Frostbite](https://sebh.github.io/publications/)

## Slabiny současného APGE

- `cloud_density.gdshaderinc` vyhodnocuje 3D šum, ale původní model používá společnou základnu a tloušťku a jedinou spřaženou hodnotu pokrytí. Zvětšení šumu samo vytvoří velké měkké útvary bez samostatných vrcholů a vrstev.
- V řídkém i hustém prostředí se znovu vyhodnocuje tvar po každém kroku. V hustých místech pak krátký pochod ke slunci běží uvnitř pochodu kamery. Při dlouhých paprscích u horizontu několika vzorkům odpovídají celé stovky metrů a pravidelný krok přenáší aliasing do osvětlení.
- V kontrolním renderu na RTX 3060 při pokrytí 65 % byl průměr GPU celého jednoduchého náhledu 0,263 ms před úpravou kvality a 1,587 ms po ní. V mezikroku A/B se při vypnutém samostínění ztratila většina stínových pruhů. Po snížení detailu stínu podle délky a vzdálenosti vzorku se pruhy zmírnily. Měkké siluety a nízká struktura shora jsou dál viditelné. Měření jednoduché scény nelze zaměnit za rozpočet reálného světa.
- Sky shader se vykreslí na pozadí scény. Při letu uvnitř mraku nemůže zakrýt objekt podle vzdálenosti ve stejné vrstvě. Pro tento případ musí pokročilá cesta číst hloubku scény. [Godot Sky shader](https://docs.godotengine.org/en/4.7/tutorials/shaders/shader_reference/sky_shader.html) · [Godot Compositor](https://docs.godotengine.org/en/4.7/tutorials/rendering/compositor.html)

## Návrh pro APGE

### Data počasí a typů

- Rozšířit `WeatherModel` o vzorkování v absolutním světovém XZ a čase se stávajícím seedem. Nízkofrekvenční mapa obsahuje lokální pokrytí, základnu, vrchol, mix typů, vítr a srážky. Regiony se interpolují přes okraj a při posunu plovoucího počátku zachovávají vztažný bod. Výpočet je deterministický. Pro prototyp zůstanou data čistě procedurální a oddělená od skutečných mapových dat.
- Pro různá patra držet oddělené obálky. Nízký stratus má malou výškovou tloušťku a velkou vodorovnou spojitost. Cumulus má izolované, zaoblené kupy s relativně plochou základnou. Altocumulus má shluky ve střední vrstvě. Cumulonimbus může vyrůst z nízké základny až do vysoké vrstvy a mít rozšířený vrchol po větru. Cirrus je tenká, řídká a směrově protažená vrstva. [WMO – výšková patra](https://cloudatlas.wmo.int/en/some-useful-concepts-levels.html) · [WMO – identifikace typů](https://cloudatlas.wmo.int/en/cloud-identification-guide.html)
- První konkrétní rozsahy pro ladění v mírném pásu jsou základna nízkého patra přibližně 0,3–2 km nad referenčním terénem, střední oblast kolem 2–7 km a vysoká kolem 5–13 km. Bouřkový sloup propojí více pater. Základna a vrchol jsou pole v metrech, takže se mění i uvnitř stejného typu. Rozsahy jsou pracovní limity předvoleb. [WMO – výšková patra](https://cloudatlas.wmo.int/en/some-useful-concepts-levels.html)
- Ranní vysoká vlhkost zvyšuje váhu nízkého stratu a přízemní mlhy. Denní konvekce může při vhodné vlhkosti podporovat cumulus. Vysoká intenzita srážek a nestabilita posilují lokální bouřkový profil. Noční přechod mění hlavně osvětlení a rychlost vývoje, takže existující bouřka může pokračovat. Projekt může zvolit automatiku nebo ručně přepsat vrstvy přes `AtmosphereProfile`.

### Vykreslování a datové vazby

| Část | Odpovědnost |
|---|---|
| `WeatherModel` a `WeatherConfig` | Stav regionů a jeho plynulý vývoj. Spotřebitelé jsou atmosféra, mlha a případně srážky nebo stíny. |
| `AtmosphereProfile` a `scene_atmosphere.gd` | Předvolby, přepínače, vrstvy a jejich výchozí parametry. Připraví neměnný snímek stavu pro renderer. Zachovají uživatelská přepsání v dokumentu scény a živou editaci. |
| `cloud_density.gdshaderinc` | Sdílený výpočet obálky a dvou úrovní hustoty. Nejprve levný test, zda je bod ve vrstvě a pokrytí je nenulové. Teprve potom 3D tvar a případný detail. Stejnou obálku vzorkují pohled i stín. |
| `atmosphere.gdshader` | Levná obloha a fallback, nízkofrekvenční vstup pro odrazy. Na kvalitní cestě odstraní detailní mraky z pozadí, aby se při skládání nevykreslily dvakrát. |
| Volitelný `CompositorEffect` | Pokročilá cesta Forward+ čte rozlišenou hloubku, určuje průnik a ukončuje pochod před neprůhlednou geometrií. Vlastní textury a časovou historii per viewport. Zachovává existující GI/RT efekt a respektuje změnu velikosti, projekce i zánik viewportu. [Godot Compositor](https://docs.godotengine.org/en/4.7/tutorials/rendering/compositor.html) · [RenderSceneBuffersRD](https://docs.godotengine.org/en/4.7/classes/class_renderscenebuffersrd.html) |

Před pochodem se levně určí průniky s obálkami. V hustotě se používá krátký krok, mimo ni větší krok přes konzervativně prázdné buňky. LOD má vycházet z průmětu kroku do šumu, nikoli jen z absolutní vzdálenosti. Pro nízkou oblačnost postačí prototyp s dvourozměrnou hierarchií obsazenosti a vymezenou výškou. Pro velké bouřkové věže lze po profilování přidat řídké pole nebo SDF.

První verze světla použije společnou hustotu směrem ke slunci a několik rozložených vzorků. Až profilování potvrdí, že vnořený pochod dominuje, oddělí se nízkofrekvenční optická tloušťka do aktualizované světelné mapy nebo řídkého objemu. Pozemní stín vzorkuje stejný stav. Ambient a odrazy přebírají zvlášť pomalu aktualizovanou aproximaci oblačnosti. Částicové a atmosférické vrstvy se skládají v HDR podle vzdálenosti. Integraci s nativní volumetrickou mlhou je potřeba ověřit podle pořadí callbacků Godotu, aby se závoj neaplikoval dvakrát.

Nejdřív změřit poloviční rozlišení bez historie a použít hloubkově řízené zvětšení výsledku. Potom přidat časovou reprojekci barvy i propustnosti s hloubkou prvního významného vzorku. Historie musí zohlednit pohyb kamery a advekci mraků a musí se odmítnout při změně zakrytí, změně předvolby nebo skoku kamery. Pevná mřížka šumu bez časového filtru při dlouhém paprsku přímo způsobuje viditelný vzor.

## Pořadí implementace a ověření

1. Dokončit malý průchozí krok ve stávajícím shaderu. Lokální základna a vrchol, dolní typ a samostatná výšková vrstva. Připojit předvolby a plynulé řízení počasím. Změřit vzhled i výkon ze stejné kamery.
2. Z profilu i automatiky vytvořit deterministické pole oblastí. Diagnostický pohled ukáže základnu, vrchol, typ a obsazenost. Ověřit plynulost přes hranici regionu, stabilitu plovoucího počátku a shodu dvou pohledů na tentýž mrak.
3. Teprve na stabilních datech prototypovat hloubkový compositor. Přidat test s letadlem uvnitř objemu a test kombinace s průhlednou vodou, mlhou, GI a RT. Před změnou výchozí cesty porovnat oba rendery.
4. Změřit jednotlivé průchody na RTX 3060 a cílové GTX 1070/RX 580, pokud je k dispozici. Pracovní rozpočet pro základní kvalitu je do 2 ms na GPU při 1080p. Opakovat stojící kameru, přelet a bouřkovou hranici při streamování. Reportovat medián i p95 bez ukládání snímků během měření.

Vizuální kontroly používají stejné kamery a expoziční nastavení. V poledne musí být patrné různé výšky a obrysy bez pravidelných pruhů. Soumrak musí měnit barvu bez skoku tvaru. Přelet ověří paralaxu a čitelnost stínu zespodu i zhora. Přechod z jasného okna do lokální bouře se hodnotí v pohybu, protože jednotlivý screenshot vady reprojekce neukáže.
