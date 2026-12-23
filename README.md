# AMS2 Incidents Addon

[Português](README.pt-BR.md) · Part of [AMS2 ideas for Reiza](https://github.com/GabrielForchesatto/ams2-ideas-for-reiza)

Incident points for the Automobilista 2 dedicated server, charged only to the driver who caused the crash. A Lua addon, with no program to install.

## What it solves

The server's `Impact` event reports that two cars touched, but not who caused the contact, and the recorded force is similar on both sides. The addon identifies who is responsible by the path of the cars in the seconds before.

## Features

| Feature | Description |
|---|---|
| **Blame by trajectory** | Recognises hits from behind, dives, closing the door, rejoining on top of another car and braking for no reason |
| **No clear culprit, no points** | When in doubt, no driver is charged |
| **Braking for no reason** | Learns where each car model usually brakes on each track and compares it with the braking at that moment |
| **Protection for whoever was hit** | Wall contact and run-off right after being hit do not count |
| **Ping compensation** | Discounts the delay in each car's position |
| **Three modes** | Record only, warn in chat, or warn and kick |
| **Record per session** | One line per event, in one file per session |

### Simulation results

A page animates every simulated crash, with the previous and the current version side by side. In the image, car 1 hits car 2 from behind on the straight. The left list shows how many of the 40 repetitions each version got right (current: 40, previous: 18). The points charged are at the bottom: the previous version charged car 2, which was hit; the current one charged car 1.

![Simulated crash: new and old version side by side](docs/img/simulacoes.png)

To see the animations, download [`docs/simulacoes.html`](docs/simulacoes.html) and open it in the browser. The totals for all cases:

23 kinds of incident, 40 times each, with random speed, corner and network delay.

| Condition | Right decisions | Runs in which an innocent driver paid |
|---|---|---|
| Normal internet | 918 of 920 | 2 |
| Bad internet | 920 of 920 | 0 |
| Very bad internet | 919 of 920 | 1 |
| Bad internet, ping unknown | 913 of 920 | 4 |
| One position every 500 ms | 909 of 920 | 9 |
| One position every second | 777 of 920 | 95 |
| First version, normal internet | about 25% | |

The rules were tuned on these same cases. The addon has not been tested in a real race yet.

## Suggestions for the base game

1. In the `Impact` event: who hit whom, relative speed and the position of both cars at the moment of contact. The game's physics knows this exactly; an addon has to reconstruct it.
2. A native incident counter per driver, with limits set by the organiser, as in other simulators.
3. Penalties through the Lua API: drive-through, stop & go, time and black flag. Today an addon can only send a chat message or kick.
4. A documented update rate for car positions, or a history of the last seconds that an addon can ask for.
5. `SavePersistentData` in the background, or a warning about its cost. With a large history it stops the server.
6. Documentation of what the restricted Lua allows. Not available, for example: `os.remove`, `os.rename`, creating folders and `coroutine`.

## Before you start: the dedicated server

The dedicated server is a separate application from the game. With only Automobilista 2 installed, the folders used here do not exist.

1. In Steam, open the **Library**, switch **Games** to **Tools** in the list filter, search for **Automobilista 2 - Dedicated Server** and install it. It takes about 16 MB.
2. To open its folder, right-click the name and choose **Manage › Browse local files**. The default is `C:\Program Files (x86)\Steam\steamapps\common\Automobilista 2 - Dedicated Server`.
3. It comes without a configuration file. Copy `config_sample\server_game_controlled.cfg` to the main folder and rename it to `server.cfg`. In that sample the track is chosen in the lobby; in `server_rotate_events.cfg`, the server chooses it.

## Download

In [Releases](https://github.com/GabrielForchesatto/ams2-incidents-addon/releases/latest):

- `sms_incidents-2.2.1.zip`: the addon only.
- `Source code (zip)`: the whole project, with the simulator and the samples.

There is no .exe: the server itself runs the addon. For a screen with results and settings, use [AMS2 Hub](https://github.com/GabrielForchesatto/ams2-hub).

## Install

1. Copy `lua\sms_incidents` to the server's `lua` folder and create the folder `lua_output\sms_incidents`. The server cannot create it.
2. In `server.cfg`: `enableLuaApi : true` and add `"sms_incidents"` to `luaApiAddons`. Restart the server.
3. It starts in record-only mode. To change it, copy [`amostras/ajustes.exemplo.txt`](amostras/ajustes.exemplo.txt) to `lua_output\sms_incidents\ajustes.txt` and edit `modo`: `registrar` (record), `avisar` (warn) or `punir` (warn and kick). The addon reads the file again every 3 seconds, with the server running.

## Samples

- [`amostras/2026-12-19_210500_race1.jsonl`](amostras/2026-12-19_210500_race1.jsonl): a simulated race with 24 invented drivers. Each line is a JSON event with the reason for the decision.
- [`amostras/pista_1016.txt`](amostras/pista_1016.txt): what the addon learns about braking points.

## Test

Needs `lua53.exe` and `lua53.dll` in the `teste` folder, from `lua-5.3.6_Win64_bin.zip` of the [LuaBinaries](https://sourceforge.net/projects/luabinaries/) project. It runs outside the server, with no network. It takes about a minute.

```powershell
.\teste\rodar.ps1
.\teste\rodar.ps1 -Completo
```

## Good to know

- Cost in the test with 24 cars and 60 crashes in a minute: 0.15% of the time, worst pause 16 ms.
- A brake check in a stretch the addon does not know yet (fewer than 8 passes of that model) is still charged to whoever hit from behind.
- The files keep the drivers' names and SteamIDs. Do not publish your server's.
- Messages and comments are in Brazilian Portuguese; the chat texts can be changed in the settings.

## Licence

[MIT](LICENSE). Community project, not affiliated with Reiza Studios. Automobilista 2 and its trademarks belong to their owners.
