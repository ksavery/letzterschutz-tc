# Operation: Letzterschutz TC

**Operation: Letzterschutz** (Majik Monkee & Team, 2004 / Wolf4SDL Edition), a 30-level, 6-episode post-WWII South America total conversion for *Wolfenstein 3D*, playable in UZDoom on AFADoomer's [Wolf3D TC 3.0](https://github.com/AFADoomer/Wolf3D-TC-3.0).

**Quick links:** [Story & Features](#story--features) · [How it fits together](#how-it-fits-together) · [Setup on Windows](#setup-on-windows) · [Setup on Linux](#setup-on-linux) · [Screenshots](#screenshots)

<table>
<tr>
<td width="50%"><img src="docs/images/let-title.png" alt="Operation: Letzterschutz title screen"></td>
<td width="50%"><img src="docs/images/let-credits.png" alt="Operation: Letzterschutz credits screen"></td>
</tr>
<tr>
<td align="center"><sub>Title screen (Majik Monkee, 2004)</sub></td>
<td align="center"><sub>Credits screen</sub></td>
</tr>
<tr>
<td><img src="docs/images/tc-let1.png" alt="Episode 1: Engineering (U-Boat Wolfram)"></td>
<td><img src="docs/images/tc-let10.png" alt="Episode 2: Jungle Intro"></td>
</tr>
<tr>
<td align="center"><sub>Episode 1 — <i>Engineering</i> (U-Boat Wolfram)</sub></td>
<td align="center"><sub>Episode 2 — <i>Jungle Intro</i></sub></td>
</tr>
</table>

---

## Story & Features

> *Following the fall of Nazi Germany, a secret cabal known as The Triumvirate escapes via U-boat to South America to rebuild their war machine. B.J. Blazkowicz infiltrates the giant U-boat "Wolfram" and pursues their leaders across jungles, camps, villas, monasteries, and airfields...*

Built on top of AFADoomer's Wolf3D TC `GameExtension` API:

- **All 30 levels across 6 episodes** — *Deep Trouble*, *Jungle Fever*, *Camp Deadly*, *Villa*, *Monastery*, and *Airfield* (4 main levels + 1 secret *Haunted* floor per episode).
- **Reverse-engineered from `OpLetztSDL.exe`** (its symbols) — each map's own IMF track (`_songs[]`), ceiling and floor colours (`VGAClearScreen`), LET's statics and pickups (`_statinfo`), 4-skill hit points, the bosses (*La Cucaracha*, *Hon Fu*, *Schwarzritter*, *El Presidente*, *Emmet Von Braun*, *Wolfgang Eisenkreiger*), the robot, the Jeep and the jungle gnats, its secret weapons (Napalm Launcher with splash, Cobra gun, throwing knives) with their ammo, the elevator switches and the episode-ending exit tiles, floor numbers as LET draws them, and its digitized and AdLib sounds.
- **Authentic presentation** — Original `VGAGRAPH.LET` title, credits, menu graphics, and *Read This!* articles.
- **Optional modern enhancements** — **Use Dynamic Lights** (on by default), **Distance Shading** slider (`0.0`–`2.0`), **Field of View** slider (`75`–`120`), and full Wolf3D TC HUD/compatibility options.

---

## How it fits together

| Piece | Where it comes from | Built into |
|---|---|---|
| **The Wolf3D TC** | AFADoomer's repo (`areyep-dev`), cloned next to this one | `run/Wolf3D-TC.ipk3`, loaded as IWAD |
| **The Letzterschutz mod** | this repo | `run/Letzterschutz.pk3` |
| **The game data** | your own free copy of `OLSDL.zip` (Wolf3D.net) | `VSWAP.LET`, `GAMEMAPS.LET`, `MAPHEAD.LET`, plus `run/Letzterschutz-data.pk3` |

No copyrighted game data is stored in this repository.

---

## Setup on Windows

```powershell
git clone -b areyep-dev https://github.com/ksavery/Wolf3D-TC-3.0.git
git clone https://github.com/ksavery/letzterschutz-tc.git
cd letzterschutz-tc
py tools\stage.py --source $HOME\Downloads
py tools\build.py
uzdoom -iwad run\Wolf3D-TC.ipk3 -file run\Letzterschutz.pk3 run\Letzterschutz-data.pk3 run\VSWAP.LET run\GAMEMAPS.LET run\MAPHEAD.LET
```

---

## Setup on Linux

```bash
git clone -b areyep-dev https://github.com/ksavery/Wolf3D-TC-3.0.git
git clone https://github.com/ksavery/letzterschutz-tc.git
cd letzterschutz-tc
python3 -I tools/stage.py --source ~/Downloads
python3 -I tools/build.py
tools/play.sh
```

Headless feature test:

```bash
tools/featuretests.sh
```

---

## Screenshots

### Dynamic Lights & Distance Shading, before and after

<table>
<tr><th width="50%">Dynamic Lights On (default)</th><th width="50%">Dynamic Lights Off (classic)</th></tr>
<tr>
<td><img src="docs/images/set-lights-on.png" alt="Dynamic Lights On"></td>
<td><img src="docs/images/set-lights-off.png" alt="Dynamic Lights Off"></td>
</tr>
</table>

<sub>Camp Main Bldg. With dynamic lights on, the lamps light the floor and walls around them and the rest of the room is shaded a little darker; off is the classic look, with the light pools painted into the lamp art.</sub>
