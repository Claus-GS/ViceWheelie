# ViceWheelie

Wheelies you hold yourself, for motorbikes, quads and bicycles in GTA VI story mode. You keep a needle on a green spot with
the throttle, the brake and the stick, and your best distance is saved. Or set it to automatic, and the bike balances itself
while you steer.

> [!TIP]
> **Want everything in one mod?** [ViceUnleashed](https://github.com/Claus-GS/ViceUnleashed) has this built in, together with my
> other Vice mods. If it is installed, ViceWheelie does nothing and says so, so pick one of the two.

<p align="center"><b><a href="https://libertycity.net/files/gta-6/251134-vicewheelie-balance-wheelies-stoppies.html">Download ViceWheelie on LibertyCity</a></b>, where the ride plays as a video.</p>

<p align="center"><img src="docs/images/wheelie.webp" width="800" alt="Gameplay: a dirt bike pulled up into a long wheelie, with the balance dial beside the rider"></p>
<p align="center"><em>Front wheel up, and the needle kept on the green spot.</em></p>

<p align="center">
<img src="docs/images/wheelie-dial.jpg" width="32%" alt="A wheelie with the balance dial beside the bike">
<img src="docs/images/dial-closeup.jpg" width="32%" alt="The dial up close, its needle on the green spot">
<img src="docs/images/looped-out.jpg" width="32%" alt="Too far back: looped out">
</p>
<p align="center"><em>The dial beside the bike, the needle on the green 90 m in, and what too much throttle gets you.</em></p>

<p align="center"><img src="docs/images/kickstart.webp" width="800" alt="Gameplay: the rider kicks a dirt bike over and the kickstart display turns green"></p>
<p align="center"><em>The kickstart: left stick up, then down, and the engine runs.</em></p>

<p align="center"><sub>Filmed on an earlier version, the balance and the kick are the same.</sub></p>

## What it does

- **A wheelie you ride.** A dial beside the bike shows a needle and a green spot. The throttle, the brake and the stick keep the
  one on the other, and it gets harder the longer you hold it. Come down and you see how far you got.
- **Or automatic.** Hold the stick back on a little throttle: the front comes up to your angle and stays there, and you steer and
  do the speed.
- **You can turn with the front up.**
- **Stoppies**, by the same rules the other way round.
- **A bunny hop** on a flick of the left stick, and **a kickstart** for motorbikes and quads.
- **Controller or keyboard.**

<p align="center"><img src="docs/images/turning.jpg" width="800" alt="A dirt bike turning at a junction with its front wheel up"></p>

## Versions

| Version | What's new |
|---|---|
| [1.6.2](CHANGELOG.md) | Automatic wheelies: the stick holds the front up, the triggers set the speed at any angle |
| [1.6.1](CHANGELOG.md) | The name is one word now, nothing else |
| [1.6.0](CHANGELOG.md) | Automatic wheelies, steering in a wheelie, your own angle, a steady speed, a new menu, works next to my other mods |
| [1.5.2](../../releases/tag/v1.5.2) | A bike can be walked backwards before its kick |
| [1.5.0](../../releases/tag/v1.5.0) | The keyboard: Z and T balance and kick, B hops |

1.6.0 has been ridden in the game on a motorbike. Quads and bicycles have only passed the offline tests so far, so tell me how they
feel. The full history is in [CHANGELOG.md](CHANGELOG.md).

## Help wanted: test it, improve it

**Testers and contributors are very welcome.**

- **Test it** and say what feels wrong or breaks: [open an issue](../../issues/new/choose) with the bike, your runner and pad,
  and the `ViceWheelie` lines from `ViceHook.log`. A short clip says the most.
- **Tune the wheelie**: set `record = true` in `config.lua`, ride, and attach the `bikelog-<model>.csv` it writes.
- **Improve it**: pull requests of any size are welcome: fixes, tuning, features, docs. [CONTRIBUTING.md](CONTRIBUTING.md) says
  how to build it and run the tests without the game.

## Requirements

- GTA VI (PC build 1.0.2.1) under a runner that ViceHook supports: VODKA, larp, VIctory or darner.
- [ViceHook](https://github.com/0x000NULL/vicehook/releases) **0.24.0 or newer**, with `ViceLua.asi` or ViceMenu.
- **SDL3, if you play with a PlayStation controller under VODKA. This is required.**
  1. In VODKA's launcher, install **SDL3** under *System > Runtimes*.
  2. Set *Controls > Controller > PlayStation controller input* to **SDL**.
  3. Start the game again.

## Install

Close the game first. With ViceHook's installer:

```
install.bat -Mod path\to\ViceWheelie-1.6.2.zip
```

By hand: copy `asi\ViceWheelie.asi` into the mods folder (the one with `ViceHook.dll`) and the `scripts\vice-wheelie` folder into that
mods folder's `scripts` folder. `install.bat -RemoveMod vice-wheelie` takes it out again.

An update keeps what you set in the menu. `config.lua` is replaced, so copy any edits you made to it first.

## Controls

| Pad | Keyboard | |
|---|---|---|
| R1 + D-pad down, held half a second | F11 | The menu |
| Throttle held, left stick up, then flicked down | throttle held, T, then Z | Kick it over |
| Before the kick: brake, held | brake, held | Walk the bike backwards |
| Throttle + left stick back | throttle + Z | Wheelie |
| Brake + left stick forward | brake + T | Stoppie |
| Left stick flicked from bottom to top | B | Bunny hop |

The keys in `this type` have none until you give them one. Every button and key can be changed in the menu, under
**Options > Buttons**, or in `config.lua`.

## Wheelies

**Wheelies** on the menu's first page has three choices: the game's own, **Automatic** (hold the stick back on a little
throttle, and the front comes up to your angle and stays there) and **You balance** (you hold it, on the dial).
**Wheelie settings** has the difficulty, the angle and how well you turn with the front up.

## Riding a wheelie

1. Roll along, open the throttle wide and pull the left stick back. The front comes up and the dial shows, with the
   metres ridden in its middle.
2. Ease the throttle to about half. The needle (the bright dot) now moves by what you do, and runs away from the
   green spot by itself, faster the further off it is:
   - **more throttle** takes it up the dial (the nose up), **less** lets it down;
   - the **brake** (or Cross) brings it down: gently on the spot, hard when the needle is well over it;
   - the **stick** trims: held back it helps a little, pushed forward it pulls the front down fast, and a flick
     counts at once.
3. Keep the needle in the green. The spot moves up the dial as the bike gains speed and down as it slows, and the
   bike's nose follows the needle.
4. Off the top end of the dial (red) the bike loops out over its back wheel. Off the bottom end the front is set
   down and the wheelie is over; so is it when you slow to a walk, leave the ground for more than a moment, or lean
   over too far.

A stoppie is the same the other way round: brake hard with the stick pushed forward, and the brake carries it as
the throttle carries a wheelie. Its spot comes down the dial as the bike slows, so the back wheel is down as you
stop.

## The kickstart

Get on a motorbike or a quad and its engine is off, and stays off whatever you press. Hold the throttle and the
kick's display comes up where the balance dial sits: the word **KICK**, beside it the lever, a bright dot on a
straight row of dots that goes up and down with the left stick, and under them **LEFT STICK UP, THEN DOWN**. Take
the stick to the top, then flick it to the bottom in one quick stroke. That is a kick. The bike dips, the display
turns green, says **STARTED**, and the engine runs.

- A bike you have already been on this session starts on the first kick. A new one takes one to three: it says
  **AGAIN** after a kick that didn't start it.
- A slow push is no kick: it says **HARDER**, in red. Flick it.
- It happens every time you get on. The game doesn't tell a script whether a bike was left running, so the mod
  doesn't guess.
- Only on a bike you get on at a standstill. Bicycles have no engine.
- **On the keyboard** the lean keys are the lever: hold the throttle, press **T**, then **Z** within half a second. Too
  slow and it says **FASTER**.
- The kick can be switched off in the menu (or `kickstart = false` in `config.lua`). The first time you sit on the throttle without kicking, a note says so.

Until the engine is kicked over there are no wheelies and no hops, and the mod keeps no button from the game. The
brake walks the bike backwards, the rider pushing with his feet, and no kick is spent: out of a wall or a ditch after
a fall.

## With my other mods

You can run ViceWheelie next to the other Vice mods, in any mix. They work out between them who does what:

- **ViceShift, ViceRally, ViceManual**: they do the gears and leave a bike's engine to the kick.
- **[ViceDriftCam](https://github.com/Claus-GS/ViceDriftCam)**: it uses F11 for its cameras, so this menu is on **F2** beside it. On the pad nothing changes.
- **[ViceDrag](https://github.com/Claus-GS/ViceDrag)** is for cars, this one is for bikes.
- **[ViceUnleashed](https://github.com/Claus-GS/ViceUnleashed)** has everything in one mod. With it installed, ViceWheelie does nothing and says so.

Only one of their menus is open at a time. If ViceDriftCam's menu is open, close it before you open another.

## Known limits

- **Story mode only.**
- **In the air the bike is the game's.** A hop or a jump ends the wheelie, and its length counts.
- **The rider doesn't move**, and there is no kick animation: the bike dips instead.
- **You kick the bike over every time you get on.** The game doesn't say whether it was left running.

## If something's off

| You see | It means |
|---|---|
| *ViceWheelie.asi missing* | `ViceWheelie.asi` isn't next to `ViceHook.dll`, or the game wasn't restarted since it was copied in. |
| *ViceWheelie.asi is old: update it* | Copy in the plugin from the same zip as the scripts. |
| A car is taken for a bike, or the other way round | Put its name from `ViceHook.log` under `car_models` or `bike_models` in `config.lua`. |
| The menu's key does nothing | Another window has the keyboard: click into the game. |

If you report a problem, please add the `ViceWheelie` lines from `ViceHook.log`, your runner, and the car or bike.

## Building from source

On Linux, WSL or MSYS2, with Lua 5.4, luacheck, g++, MinGW-w64 and zip, `scripts/build.sh` lints, tests, builds
`ViceWheelie.asi` and writes `dist/ViceWheelie-1.6.2.zip`.

More on how it works inside: [docs/HOW-IT-WORKS.md](docs/HOW-IT-WORKS.md). GitHub Actions runs the same build on every push
and pull request, and its Release workflow (Actions tab) publishes the zip.

## Credits and licence

Made by Claus. Built on [ViceHook](https://github.com/0x000NULL/vicehook) by Ethan Aldrich. MIT, see [LICENSE](LICENSE); third-party
material is listed in [NOTICE.md](NOTICE.md). ViceWheelie is a fan-made mod, not made by, endorsed by or affiliated with Rockstar Games or
Take-Two Interactive.
