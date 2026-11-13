# ðŸ”· UTron â€” Product Requirements Document (PRD)

> **Version:** 1.0 Draft
> **Author:** Kirk LaSalle / Antigravity AI
> **Date:** October 28, 2026
> **Status:** Planning Phase

---

## 1. Product Vision

### Accepted owner requirements - 2026-11-01

The [gameplay standard](docs/UTron_Gameplay_Standards_and_Restoration_Plan.md)
formalizes prefixes and HUD/UI per gametype. Deadly Disc visuals, animations,
controls and behavior are P0 acceptance criteria, using the supplied beta as the
working comparison. LightCycle dismount retains one Cycle Baton; selecting it
and primary Fire mounts the cycle. An opt-in **UTron Dev Inventory** grants the
approved weapons/pickups without duplicating the default disc. Diffuser requires
an actual inventory tool; the current tile is not a weapon. These requirements
are not satisfied merely by source presence or historical completion labels.

### 1.1 Vision Statement
UTron will be the **definitive interactive TRON experience** for the Unreal Tournament community â€” a faithful, high-quality total conversion that captures the essence of the 1982 film's digital world while leveraging the proven multiplayer infrastructure of Unreal Tournament 99/GOTY.

### 1.2 Mission
To complete and publicly release a polished total conversion mod that:
1. Faithfully recreates TRON's arcade game experiences (Disc Arena, Discs of Tron, Light Cycles)
2. Introduces original game modes unique to the TRON universe
3. Delivers a complete single-player campaign following the film's storyline
4. Provides robust multiplayer with class-based team combat
5. Honors 25+ years of community development and contribution

### 1.3 Value Proposition

| For | Who | UTron Is |
|:---|:---|:---|
| **TRON Fans** | Retro gaming enthusiasts, 80s nostalgia community | The only playable 3D TRON arena combat experience built on a proven FPS engine |
| **UT Modders** | Unreal Tournament modding community | A technically ambitious total conversion showcasing advanced UnrealScript |
| **Retro Gamers** | Players seeking unique multiplayer experiences | A distinctive alternative to standard FPS with disc combat, light cycles, and digital aesthetics |

---

## 2. Target Audience

### 2.1 Primary
- **TRON franchise fans** (ages 25â€“55) seeking interactive TRON experiences
- **Unreal Tournament 99 community** â€” still-active players and modders
- **Retro gaming enthusiasts** interested in classic game remakes and mods

### 2.2 Secondary
- **Game development students** studying total conversion mod design
- **Retro computing / digital preservation** communities
- **Speedrunning / competitive gaming** communities looking for unique titles

### 2.3 User Personas

```mermaid
graph LR
    A["Program Warrior<br/>(Casual TRON Fan)"] --> D["Plays Disc Arena<br/>Single Player<br/>Wants movie immersion"]
    B["Grid Runner<br/>(Competitive Player)"] --> E["Plays Light Cycles<br/>Team Matches<br/>Wants tight mechanics"]
    C["Code Monk<br/>(Modder/Developer)"] --> F["Extends game modes<br/>Creates maps<br/>Contributes to project"]
```

---

## 3. Competitive Analysis

### 3.1 Market Landscape

| Product | Platform | Status | Strengths | Weaknesses |
|:---|:---|:---|:---|:---|
| **Tron 2.0** (Monolith, 2003) | PC (LithTech) | Released | Official license, polished single-player | No light cycles, no multiplayer, discontinued |
| **GLTron** (Open Source) | PC/Mac/Linux | Released | Free, light cycle only | Only light cycles, minimal graphics |
| **Armagetron Advanced** | PC/Mac/Linux | Active | Active community, light cycle focus | Only light cycles, text-like graphics |
| **TRON: Evolution** (2010) | PC/Console | Released | Modern graphics, disc combat | Discontinued, removed from stores |
| **TRON RUN/r** (2016) | PC/Console | Released | Modern, officially licensed | Runner game only, no combat |

### 3.2 UTron Competitive Advantages
1. **Most complete TRON gameplay** â€” Disc combat + Light Cycles + multiple game modes in one package
2. **Multiplayer first** â€” Built on UT99's proven netcode
3. **Class-based gameplay** â€” Character-specific abilities (Users, Programs, Hackers)
4. **Community-driven** â€” Open source, extensible, moddable
5. **Retro authenticity** â€” True to 1982 aesthetic, not modernized

---

## 4. Feature Specifications

### 4.1 Core Feature: Identity Disc Combat (P0 â€” Must Have)

```mermaid
stateDiagram-v2
    [*] --> Held: Start
    Held --> Thrown: Fire
    Thrown --> Flying: Projectile Active
    Flying --> Locked: Target Lock
    Flying --> Swooping: Swoop Input
    Flying --> Returning: Recall / Miss
    Locked --> Returning: Release Lock
    Swooping --> Flying: Swoop Complete
    Returning --> Caught: Owner Catch
    Returning --> Dropped: Miss Catch
    Caught --> Held: Re-armed
    Dropped --> Pickup: Retrieve
    Pickup --> Held: Collected
    Flying --> Blocked: Enemy Block
    Blocked --> Deflected: Ricochet
```

| Feature | Priority | Status | Description |
|:---|:---:|:---:|:---|
| Disc Throw | P0 | âœ… Done | Fire button throws disc as projectile |
| Disc Return | P0 | âœ… Done | Fire again recalls disc to owner |
| Disc Lock-On | P0 | ðŸŸ¡ Partial | Hold fire to guide disc toward target |
| Disc Block | P0 | âœ… Done | Alt-fire raises disc to block incoming |
| Disc Swoop | P1 | âœ… Done | Disc follows curved trajectory |
| Wall Bounces | P1 | âœ… Done | Disc ricochets off walls |
| Disc Trail | P0 | âœ… Done | Glowing light trail behind disc |
| Team Disc Colors | P0 | ðŸŸ¡ Partial | Red/Blue team colored discs |
| Bot Disc AI | P1 | ðŸŸ¡ Partial | Bots throw, lock, and block with disc |
| Multiplexer | P2 | ðŸŸ¡ Prototype | Disc splits into 3+ sub-discs |

### 4.2 Core Feature: Light Cycles (P1 â€” Should Have)

| Feature | Priority | Status | Description |
|:---|:---:|:---:|:---|
| Light Cycle Vehicle | P1 | ðŸŸ¡ Prototype | Rideable vehicle actor |
| Wall Trail | P1 | âŒ Needed | Solid light wall behind cycle |
| Trail Collision | P1 | âŒ Needed | Contact with trail derezzes player |
| Grid Movement | P2 | âŒ Needed | 90-degree turns only on grid |
| Speed Boost | P2 | âŒ Needed | Temporary acceleration pickup |
| Cycle Maps | P1 | âœ… Done | LightCycleGrid maps exist |

### 4.3 Core Feature: Discs of Tron Mode (P0 â€” Must Have)

| Feature | Priority | Status |
|:---|:---:|:---:|
| Elevated Platforms | P0 | âœ… Done |
| Multi-tier Arenas | P0 | âœ… Done |
| Scoring System | P1 | ðŸŸ¡ Partial |
| Environmental Hazards | P2 | âŒ Needed |

### 4.4 Characters & Classes (P0 â€” Must Have)

| Character | Abilities | Status |
|:---|:---|:---:|
| **Flynn (User)** | Enhanced disc range, hacking ability | âœ… Model Done |
| **Tron (Security)** | Balanced stats, disc precision | âœ… Model Done |
| **Sark (Commander)** | Increased health, command abilities | âœ… Model Done |
| **Guard (Soldier)** | Standard combat program | âœ… Model Done |
| **MCP** | Boss character, unique abilities | âœ… Model Done |

### 4.5 HUD & UI (P0 â€” Must Have)

| Component | Priority | Status | Description |
|:---|:---:|:---:|:---|
| Custom HUD | P0 | ðŸŸ¡ Partial | Tron-styled health, energy, weapon display |
| Derez Health Bar | P0 | ðŸŸ¡ Partial | Circuit-line health depleting animation |
| Disc Status | P0 | âŒ Needed | Indicator showing disc in-hand vs. thrown |
| Energy Meter | P0 | ðŸŸ¡ Partial | Program energy level |
| Custom Scoreboard | P1 | âœ… Done | Tron-themed match results |
| Custom Menus | P0 | ðŸŸ¡ Partial | Tron desktop, server browser, player select |
| Class Selection | P1 | ðŸŸ¡ Partial | Character class picker window |
| Tron Desktop Background | P1 | âœ… Done | Custom boot screen and background |

### 4.6 Game Modes

| Mode | Priority | Status | Player Count |
|:---|:---:|:---:|:---:|
| Deadly DiscArena (DDA) | P0 | âœ… Done | 2â€“16 |
| Discs of Tron (DOT) | P0 | âœ… Done | 2â€“8 |
| Team Game | P0 | âœ… Done | 4â€“32 |
| Light Cycle Grid | P1 | ðŸŸ¡ Partial | 2â€“8 |
| Assault (Command Center) | P1 | âœ… Done | 6â€“16 |
| CTF | P1 | âœ… Done | 4â€“32 |
| Domination | P1 | âœ… Done | 4â€“16 |
| Last Man Standing | P2 | âœ… Done | 2â€“16 |
| Jai-Lai | P2 | ðŸŸ¡ Partial | 2â€“4 |
| Single Player Campaign | P2 | âŒ Needed | 1 |

---

## 5. UI/UX Requirements

### 5.1 Design Principles
1. **Circuit Aesthetic** â€” All UI elements use glowing circuit-line borders
2. **Neon on Dark** â€” Cyan/blue on black backgrounds, orange for enemy/alert
3. **Minimalist** â€” Clean, readable, not cluttered â€” programs are efficient
4. **Animated** â€” Subtle pulse/glow animations on active elements
5. **Authentic** â€” Reference 1982 film UI, not TRON: Legacy (2010) style

### 5.2 Screen Flow

```mermaid
flowchart TD
    A["UTron Boot Screen<br/>(Custom Desktop)"] --> B["Main Menu"]
    B --> C["Practice Session"]
    B --> D["Multiplayer"]
    B --> E["Settings"]
    B --> F["Credits"]
    
    C --> G["Game Type Selection<br/>(DDA/DOT/LC/Team)"]
    G --> H["Map Selection"]
    H --> I["Character/Class Select"]
    I --> J["Match Start"]
    
    D --> K["Server Browser<br/>(UTron Tabs)"]
    K --> L["Join Server"]
    L --> I
    
    J --> M["In-Game HUD"]
    M --> N["Scoreboard<br/>(Tab)"]
    M --> O["Derez<br/>(Death Screen)"]
    O --> P["Respawn"]
    P --> M
```

---

## 6. Technical Architecture

### 6.1 Platform
- **Engine:** Unreal Engine 1 (Unreal Tournament 99/GOTY build 436)
- **Language:** UnrealScript
- **Renderer:** Direct3D / OpenGL
- **Network:** Unreal Engine netcode (client-server, UDP)

### 6.2 Package Architecture

```mermaid
graph TD
    A["UTron.u<br/>(Main Package)"] --> B["Game Types<br/>UTronDeathMatchPlus<br/>UTronCTF, UTronDOM<br/>UTronAS, UTronLMS"]
    A --> C["Weapons<br/>DeadlyDisc<br/>DiscFlying<br/>MPLP, EMP"]
    A --> D["HUD/UI<br/>UTronTeamHUD<br/>UTronMenus<br/>UTronBrowser"]
    A --> E["Effects<br/>Disintegration<br/>dTrail<br/>IOBeams"]
    
    F["UTronPawns.u<br/>(Characters)"] --> G["Flynn, Tron<br/>Sark, Guard<br/>MCP, GridBug"]
    F --> H["Bot AI<br/>FlynnBot, TronBot<br/>SarkBot, GuardBot"]
    
    I["UTronMedia.u<br/>(Assets)"] --> J["Sounds<br/>Music<br/>Voice"]
    
    K["Texture Packages<br/>(.utx)"] --> L["UTronSkins<br/>UTronDiscs<br/>UTronTextures<br/>UTroncrosses"]
```

### 6.3 Class Hierarchy (Key Classes)

```
Actor
â”œâ”€â”€ Pawn
â”‚   â””â”€â”€ PlayerPawn
â”‚       â””â”€â”€ TournamentPlayer
â”‚           â””â”€â”€ UTronTournamentMale
â”‚               â”œâ”€â”€ Flynn
â”‚               â”œâ”€â”€ Tron
â”‚               â”œâ”€â”€ Sark
â”‚               â””â”€â”€ Guard
â”œâ”€â”€ Projectile
â”‚   â”œâ”€â”€ DiscFlying (Identity Disc projectile)
â”‚   â””â”€â”€ Energy (ShockProj extension)
â”œâ”€â”€ TournamentWeapon
â”‚   â””â”€â”€ DeadlyDisc
â”œâ”€â”€ GameInfo
â”‚   â””â”€â”€ DeathMatchPlus
â”‚       â””â”€â”€ UTronDeathMatchPlus
â”‚           â”œâ”€â”€ UTronTeamGamePlus
â”‚           â”œâ”€â”€ UTronCTF
â”‚           â”œâ”€â”€ UTronDOM
â”‚           â””â”€â”€ UTronLMS
â””â”€â”€ HUD â†’ UTronTeamHUD
```

---

## 7. Quality Requirements

### 7.1 Performance
- **Target FPS:** 60+ on period-appropriate hardware (1999-era)
- **Network:** Playable with up to 250ms ping
- **Map Load:** Under 10 seconds on modern hardware

### 7.2 Compatibility
- **Required:** Unreal Tournament v436 (GOTY)
- **OS:** Windows XP through Windows 11
- **Renderers:** Direct3D, OpenGL

### 7.3 Testing
- All game modes must complete a full match without crashes
- Bot AI must meaningfully use identity disc (throw, recall, block)
- Network play must sync disc projectile state across clients
- All character models must display correct skins per team

---

## 8. Release Milestones

```mermaid
flowchart LR
    A["Phase 1<br/>Archive Audit &<br/>Code Recovery<br/>Q4 2026"] --> B["Phase 2<br/>Compilation &<br/>Bug Fixes<br/>Q1 2027"]
    B --> C["Phase 3<br/>HUD & UI<br/>Completion<br/>Q1 2027"]
    C --> D["Phase 4<br/>Polish &<br/>Beta Testing<br/>Q2 2027"]
    D --> E["Phase 5<br/>v1.0 Public<br/>Release<br/>Q2 2027"]
    E --> F["Phase 6<br/>Light Cycles &<br/>Campaign<br/>Q3-Q4 2027"]
```

| Phase | Deliverable | Target |
|:---|:---|:---|
| **Phase 1** | Archive audit, code recovery, asset catalog | âœ… Complete |
| **Phase 2** | Compile all packages, fix build errors | Q1 2027 |
| **Phase 3** | Complete HUD, menus, class selection | Q1 2027 |
| **Phase 4** | Polish, bot AI, network testing, beta | Q2 2027 |
| **Phase 5** | Public v1.0 release (Disc combat + Team modes) | Q2 2027 |
| **Phase 6** | Light Cycles, Single Player Campaign, v2.0 | Q3â€“Q4 2027 |

---

## 9. Risk Analysis

| Risk | Probability | Impact | Mitigation |
|:---|:---:|:---:|:---|
| UT99 toolchain no longer builds packages | Medium | High | Use archived UT99 SDK; containerize build environment |
| Assets reference missing dependencies | High | Medium | Catalog all package dependencies; rebuild missing |
| IP concerns (Disney TRON trademark) | Low | High | Non-commercial fan project; clear attribution |
| Small active contributor base | Medium | Medium | Open source on GitHub; engage retro modding community |
| Modern OS compatibility issues | Low | Medium | Test on Windows 10/11; use compatibility modes |

---

## 10. Success Metrics

| Metric | Target |
|:---|:---|
| **Playable game modes at v1.0** | â‰¥ 4 (DDA, DOT, Team, DM) |
| **Maps included** | â‰¥ 15 polished maps |
| **Characters playable** | 5 (Flynn, Tron, Sark, Guard, MCP) |
| **Bot AI quality** | Bots use disc intelligently (throw, lock, recall, block) |
| **GitHub stars (1 year)** | â‰¥ 500 |
| **Community map submissions** | â‰¥ 10 community maps |
| **Active multiplayer sessions** | â‰¥ 1 weekly community game night |

---

*"The Grid. A digital frontier. I tried to picture clusters of information as they moved through the computer."*
