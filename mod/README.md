# ViceWheelie

Wheelies you hold yourself, for motorbikes, quads and bicycles in GTA VI story mode. You keep a needle on a green spot with
the throttle, the brake and the stick, and your best distance is saved. Or set it to automatic, and the bike balances itself
while you steer.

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
install.bat -Mod path\to\ViceWheelie-1.6.1.zip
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
**Wheelie settings** has the difficulty, the angle, how well you turn with the front up, and a steady speed to weave with.

## With my other mods

You can run ViceWheelie next to the other Vice mods, in any mix. They work out between them who does what:

- **ViceShift, ViceRally, ViceManual**: they do the gears and leave a bike's engine to the kick.
- **ViceDriftCam**: it uses F11 for its cameras, so this menu is on **F2** beside it. On the pad nothing changes.
- **ViceDrag** is for cars, this one is for bikes.
- **ViceUnleashed** has everything in one mod. With it installed, ViceWheelie does nothing and says so.

Only one of their menus is open at a time. If ViceDriftCam's menu is open, close it before you open another.

## If something's off

| You see | It means |
|---|---|
| *ViceWheelie.asi missing* | `ViceWheelie.asi` isn't next to `ViceHook.dll`, or the game wasn't restarted since it was copied in. |
| *ViceWheelie.asi is old: update it* | Copy in the plugin from the same zip as the scripts. |
| A car is taken for a bike, or the other way round | Put its name from `ViceHook.log` under `car_models` or `bike_models` in `config.lua`. |
| The menu's key does nothing | Another window has the keyboard: click into the game. |

If you report a problem, please add the `ViceWheelie` lines from `ViceHook.log`, your runner, and the car or bike.

## Credits and licence

Made by Claus. Built on [ViceHook](https://github.com/0x000NULL/vicehook) by Ethan Aldrich. MIT, see `LICENSE`; third-party
material is listed in `NOTICE.md`. ViceWheelie is a fan-made mod, not made by, endorsed by or affiliated with Rockstar Games or
Take-Two Interactive.
