# AMS2 Incidents Addon

[Português](README.pt-BR.md) · Part of [AMS2 ideas for Reiza](https://github.com/GabrielForchesatto/ams2-ideas-for-reiza)

Incident points for the Automobilista 2 dedicated server, charged only to the driver who caused the crash. A Lua addon, with no program to install.

![Simulated crashes, new and old version side by side](docs/img/simulacoes.png)

*The page [`docs/simulacoes.html`](docs/simulacoes.html) animates every simulated case (download it and open it in the browser).*

## What I built and why

| What | Why |
|---|---|
| **Blame by trajectory**: keeps the last seconds of every car's position and decides who hit from behind, dived, closed the door, rejoined on top of someone or braked for no reason | The `Impact` event says two cars touched. It does not say who caused it, and the force is similar on both sides. My first version used the force and almost always charged both |
| **When in doubt, nobody pays** | An unfair penalty is worse than a missed one |
| **Brake check detection**: learns where each car model usually brakes on each track | Someone who brakes hard 80 m before the normal point, with a clear track ahead, is the one who caused the crash |
| **The victim does not pay** for the wall or the run-off right after being hit | Being hit already costs the race. It should not cost points too |
| **Ping compensation** | The server receives each car's position at a different delay |
| **Three modes**: record only, warn in chat, warn and kick | The organiser can check the decisions for a few races before letting it punish |
| **One line per event** in a file per session | The first version rewrote its whole 4.8 MB history on every incident and froze the server for about 230 ms each time |

### Simulation results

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

The rules were tuned on these same cases, so a real race is still the test that counts. It has not been tested in one yet.

## What Reiza could bring to the base game

1. In the `Impact` event: who hit whom, relative speed and the position of both cars at the moment of contact. The game's physics knows this exactly; an addon has to reconstruct it.
2. A native incident counter per driver, with limits set by the organiser, as in other simulators.
3. Penalties through the Lua API: drive-through, stop & go, time and black flag. Today an addon can only send a chat message or kick.
4. A documented update rate for car positions, or a history of the last seconds that an addon can ask for.
5. `SavePersistentData` in the background, or a warning about its cost. With a large history it stops the server.
6. Documentation of what the restricted Lua allows. I found out by trial that `os.remove`, `os.rename`, creating folders and `coroutine` are missing.

## Download

In [Releases](https://github.com/GabrielForchesatto/ams2-incidents-addon/releases/latest):

- `sms_incidents-2.2.zip`: the addon only.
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
