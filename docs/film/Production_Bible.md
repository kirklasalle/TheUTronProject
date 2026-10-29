# TRON RE-DIGITIZED — PRODUCTION BIBLE & TRANSMEDIA BLUEPRINT

> **Executive Producer & Creator:** Kirk LaSalle (KennyLives / ViRTUAL INTERACTiVE)  
> **Production Studio:** ViRTUAL INTERACTiVE Media Group  
> **Transmedia Project Anchor:** The UTron Project (`D:\Projects\GameDevelopment\TheUTronProject` & `D:\Projects\Websites\TheUTronProject`)  
> **Date:** October 2026  

---

## 1. Project Overview & Transmedia Vision

*Tron Re-Digitized* is a high-concept sci-fi motion picture exploring the breakthrough invention of a **handheld portable digitizer**. Unlike the massive, immovable laser installations of ENCOM's 1982 facility, the portable unit allows bidirectional translation between physical reality and the Digital Frontier on demand.

The film serves as the narrative vanguard for the **UTron Total Conversion**, establishing the canonical origin story for:
1. **The Digitized Sports Car (`UTronDigitizedSportsCar` in UT2004):** Translating physical internal combustion torque and downforce into digital grid propulsion.
2. **The Elevated Jai-Lai Gladiatorial Sport (`UTronJaiLaiCesta` and `UTronJaiLaiBall`):** Elevating the classic cybernetic court into a lethal, high-velocity spectator sport.
3. **The I/O Gateway Network (`UTronIOPort`):** Explaining how Users and Programs traverse between independent city hubs and combat sectors.

---

## 2. Character Biographies

### Kaien / The User
* **Archetype:** Hardware Hacker / Rebel Automotive Architect
* **Costume / Visuals:** Real-world leather bomber jacket and grease-stained workwear transitioning into a matte-black illuminated circuit suit with cyan power nodes (`Images/characters/Male-intransition-position-2023-11-13_19-19-09_2033.png` & `setting-maninsuite-walkstoledge-DoF-BlurredCity-NEwTRON_1.png`).
* **Gear:** The Portable Digitizer (PD-4) worn on a tactical chest rig; prototype dual-mode Identity Disc mounted to upper back.

### Sola / The Jai-Lai Champion
* **Archetype:** High-Agility Digital Gladiator / Underground Courier
* **Costume / Visuals:** Sleek illuminated Asian character in form-fitting cyan circuitry, tactical shoulder pads, and open/closed helmet options (`Images/characters/female-2-asian-fullbody-NEwTRON_7.png` & `female-headandshoulders-centershot-openhelmet-2023-11-13_18-47-52_2530.png`).
* **Weapon of Choice:** The Jai-Lai Cesta arm launcher (`UTronJaiLaiCesta`). Moves with gymnast agility across Robin's Living Grid tiles and parabolic arena walls.

### Commander Sark-09
* **Archetype:** MCP Regional Garrison Commander
* **Costume / Visuals:** Towering crimson cyber armor with horned helmet silhouettes and unlit obsidian chest plate (`Images/characters/male-hearandshoulders-negativeframe-closedhelmet-red-2023-11-03_19-32-02_9031.png`).
* **Command Spire:** Oversees Sector 7 from the Media Broadcast Control (MBC) center (`Images/settings/Setting-controlcenter-MAIN-mediabroadcastcontrol-MBC-2023-11-13_18-33-24_6265.png`).

---

## 3. Vehicular Specifications: The Apex Digitron

* **In-Game Class:** `UTron2004.UTronDigitizedSportsCar` (UE2.5) / `UTron.UTronVehicle` (UE1) / `BP_DigitronSportsCar` (UE5.8+)
* **Chassis Design:** Aggressive mid-engine exotic hypercar profile with low frontal splitters, functional side intake tunnels, and massive rear diffuser venturis.
* **Lighting Signature:** Unlit body with pure cyan underglow skirts, illuminated wheel rims, and neon steering column telemetry.
* **Propulsion:** Digitized V8 internal combustion translation delivering instant digital torque, Karma 4-wheel independent grip, and high-energy nitro boost.
* **Archival Renders:**
  - Front 3/4 Perspective: `Images/cars and cycles/car-front-passanger-threequartershot-2023-11-13_14-25-05_4180.png`
  - Rear 3/4 Diffuser: `Images/cars and cycles/car-back-rear-passanger-threequartershot--2023-11-13_17-31-02_6809.png`
  - Side Profile: `Images/cars and cycles/car-side-2023-10-31_14-31-01_1759.png`
  - High-Speed Tunnel Run: `Images/cars and cycles/car-erar-tunnel-2023-10-31_14-36-40_5900.png`

---

## 4. The Jai-Lai Colosseum: Arena & Weapon Mechanics

* **Court Architecture:** Sunken colosseum floor consisting of an $8 \times 8$ matrix of Robin Bussell's Living Grid tiles (`lifetile` / `UTronLifeTile`), flanked by 40-foot vertical parabolic glass banking walls and suspended scoring rings.
* **The Jai-Lai Cesta:** Curved composite wicker/alloy arm basket functioning as both a catapult launcher and magnetic reception scoop.
* **Ball Physics Kinematics:**
  - Velocity: $2200 \text{ UU/s}$ baseline, up to $4500 \text{ UU/s}$ supercharged.
  - Elastic Restitution: $e = 0.92$ ensuring lively parabolic bank shots.
  - Kinetic Escalation: Each consecutive wall strike boosts velocity and damage by $+15\%$.
  - Magnus Effect: Lateral spin vectors allow curving strikes around defensive barriers.

---

## 5. Scene-to-Asset Mapping Catalog

| Scene | Location / Description | Associated Render Asset | Associated Motion Video |
|:---:|:---|:---|:---|
| **Scene 1** | Real-World Workshop & Digitizer Activation | `Images/characters/Male-intransition-position-2023-11-13_19-19-09_2033.png` | `the_man_is_walking_fast_lights_flicker...mp4` |
| **Scene 2** | Sports Car Materializes in Sector 7 | `Images/cars and cycles/car-side-2023-10-31_14-31-01_1759.png` | `camera_zooms_in_the_car_drives_away...mp4` |
| **Scene 3** | Media Broadcast Control Room | `Images/settings/Setting-controlcenter-MAIN-mediabroadcastcontrol-MBC-2023-11-13_18-33-24_6265.png` | `track_left__Image__1_Attachment...mp4` |
| **Scene 4** | Light Cycle Highway Pursuit & Nitro Drift | `Images/cars and cycles/cycle-frontshot-withrider-2023-11-13_21-42-09_2530.png` | `the_camera_zooms_in_the_car_swerved_left...mp4` |
| **Scene 5** | Arrival at Jai-Lai Colosseum | `Images/settings/setting-battle-arena-52968.jpg` | `zoom_in_rotate__Image__1_Attachment...mp4` |
| **Scene 6** | Gladiatorial Jai-Lai Match (Kaien vs Sola) | `Images/characters/female-2-asian-fullbody-NEwTRON_7.png` | `the_background__becomes_electified_with_green...mp4` |
| **Scene 7** | Central I/O Spire Escape & Tank Jump | `Images/settings/setting-car-largeroom-reardriver-threequartershot...png` | `the_camera_zooms_in_the_car_drives_away_walls_explode...mp4` |
| **Scene 8** | Central I/O Spire Transcendence | `Images/cityscape_animatedstyle.webp` | `the_man_is_walking_fast...mp4` |
