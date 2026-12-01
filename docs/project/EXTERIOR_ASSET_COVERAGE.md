# Venkovní assety – pokrytí

Zdroj: sbírka modelů dodaná uživatelem (soupis v `docs/CREDITS.md`). Reprodukovatelný import: `tools/asset_swap/import_exterior.py`. Přesné cesty a výřezy uzlů jsou v `data/definitions/props/exterior_models.json`.

## Napojené modely

- Osm civilních aut GGBot, 12 barev laku; běžné ulice i landmarková parkoviště. Řiditelné SUV z dodané sbírky má stejnou paletu.
- Všech 16 typů stromů, šest keřů, tráva a 20 přírodních detailů má nový zdrojový model. Vzdálené lesy ponechávají levné proxy LOD.
- 33 položek venkovního katalogu včetně plotů a výřezů Playground/Industrial_exterior. Zachovává se průběh geodat i význam interakcí.

## Přiřazené modely

- `lamp` → `res://assets/models/exterior/Psx_Street_Lamp__psx_street_lamp.glb`
- `bench` → `res://assets/models/exterior/URBAN__Bus_stops__busstop_bench.glb`
- `bus_shelter` → `res://assets/models/exterior/URBAN__Bus_stops__busstop_clean_bench.glb`
- `traffic_light` → `res://assets/models/exterior/URBAN__Traffic_lights__traffic_light.glb`
- `litter_bin` → `res://assets/models/exterior/URBAN__Litter__TrashCan__trash_can.glb`
- `dumpster` → `res://assets/models/exterior/URBAN__Litter__Dumpsters__dumpster_lid_closed.glb`
- `pallet_stack` → `res://assets/models/exterior/psx-factory-kit-free__glb__pallet_stack.glb`
- `hydrant` → `res://assets/models/exterior/Psx_Street_Fire_Hydrant__psx_street_fire_hydrant.glb`
- `bollard` → `res://assets/models/exterior/URBAN__Cones_and_Barriers__Bollards__security_bollard.glb`
- `concrete_block` → `res://assets/models/exterior/URBAN__Cones_and_Barriers__Concrete_Barriers__Jersey_barrier.glb`
- `police_barrier` → `res://assets/models/exterior/Psx_Street_Road_Closed_Barricade__psx_street_road_closed_barricade.glb`
- `trash_bag` → `res://assets/models/exterior/props__trashBag.glb`
- `trash_pile` → `res://assets/models/exterior/URBAN__Litter__Trash__trashpile_1.glb`
- `cardboard` → `res://assets/models/exterior/props__box.glb`
- `tent_army` → `res://assets/models/exterior/3D_Retro_World_0.01__GLTF__Props__Camp__Tent.glb`
- `post_box` → `res://assets/models/exterior/PSX_AssetsPack2__Mailbox__mailbox.glb`
- `fence` → `res://assets/models/exterior/URBAN__Walls_and_Fences__white_picket_fence__white_picket_fence_closed_left.glb`
- `wire_fence` → `res://assets/models/exterior/URBAN__Walls_and_Fences__metal_fence__metalfence_both_sides_topbar.glb`
- `hoop` → `res://assets/models/exterior/props__basketballHoop.glb`
- `debris` → `res://assets/models/exterior/3D_Retro_World_0.01__GLTF__Props__Gas_Station__Trash_Box.glb`
- `lamp_cobra` → `res://assets/models/exterior/Psx_Street_Lamp__psx_street_lamp.glb`
- `lamp_concrete` → `res://assets/models/exterior/Psx_Street_Lamp__psx_street_lamp.glb`
- `lamp_modern` → `res://assets/models/exterior/Psx_Street_Lamp__psx_street_lamp.glb`
- `lamp_hist` → `res://assets/models/exterior/Psx_Street_Lamp__psx_street_lamp.glb`
- `lamp_park` → `res://assets/models/exterior/Psx_Street_Lamp__psx_street_lamp.glb`
- `lamp_osm` → `res://assets/models/exterior/Psx_Street_Lamp__psx_street_lamp.glb`
- `sandbox` → `res://assets/models/exterior/sandbox__Playground.glb`
- `slide` → `res://assets/models/exterior/slide__Playground.glb`
- `swing` → `res://assets/models/exterior/swing__Playground.glb`
- `climber` → `res://assets/models/exterior/climber__Playground.glb`
- `container` → `res://assets/models/exterior/container__Industrial_exterior_v2.glb`
- `street_cabinet` → `res://assets/models/exterior/street_cabinet__Industrial_exterior_v2.glb`
- `silo` → `res://assets/models/exterior/silo__Industrial_exterior_v2.glb`

## Dosud parametrické typy bez přesného modelového protějšku

Značky, vedení a nápisy zůstávají parametrické kvůli konkrétnímu významu a rozměrům. Pro další níže uvedené objekty je potřeba doplnit odpovídající model. Nenahrazují se nesouvisejícím předmětem.

- `trailer`
- `hay_bale`
- `manure_heap`
- `tractor`
- `goal`
- `small_goal`
- `tennis_net`
- `bleacher`
- `floodlight`
- `loading_ramp`
- `flower_bed`
- `sign_prohibit`
- `sign_mandatory`
- `sign_warning`
- `sign_info`
- `sign_crossing`
- `sign_main`
- `sign_giveway`
- `sign_stop`
- `sign_direction`
- `bus_stop_sign`
- `recycling_set`
- `parcel_locker`
- `vending_machine`
- `bike_rack`
- `wood_shelter`
- `water_post`
- `street_clock`
- `phone_booth`
- `lift_gate`
- `power_pole_concrete`
- `power_pole_wood`
- `pylon`
- `guidepost`
- `info_board`
- `picnic_table`
- `ad_column`
- `billboard`
- `house_number_p`
- `house_number_o`
- `street_sign_s`
- `street_sign_m`
- `street_sign_l`
- `sign_speed`
- `sign_parking`
- `sign_city`
- `army_truck`
- `sandbags`
- `wire_coil`
- `glass_shards`
- `shopping_cart`
- `tire`
- `furniture_barricade`
- `bloodstain`

## Přírodní drobnosti bez přesného protějšku

- `stump_old`
- `stump_round`
- `stump_roundDetailed`
- `log`
- `log_large`
- `mushroom_red`
- `mushroom_redGroup`
- `mushroom_tanGroup`

## Omezení

- Basketbalová deska s obroučkou používá původní podpůrný sloup.
- Otevřená a shořelá auta mají nový společný základ karoserie, zatím bez samostatné deformované/otevřené varianty.
- Výkon v centru je nutné změřit na hlavní mapě; všechny nové statické modely běží přes MultiMesh. Výřezy ze scén nepřidávají jejich budovy nebo ukázkovou plochu.

Tráva od 2026-11-06 zachovává dodaný model jako zdroj dvoupohledového atlasu. Výskyty používají čtyřtrojúhelníkový shaderový impostor místo původních 30 trojúhelníků.
