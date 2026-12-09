# Longer Days

Longer Days gives Luanti worlds **40 minutes of daylight and 10 minutes of night**. A progress bar at the top of the screen shows how far the current phase has advanced. The countdown above it shows the real time remaining until sunset or sunrise.

| Phase | In-game time | Real duration | HUD countdown |
| --- | --- | --- | --- |
| Day | 06:00–18:00 | 40 minutes | `SUNSET` |
| Night | 18:00–06:00 | 10 minutes | `SUNRISE` |

The HUD updates once per second and appears automatically when players join. The mod uses Luanti's built-in APIs and declares no mod dependencies. It can be enabled in VoxeLibre.

## Install

1. Put this folder in the Luanti user data directory under `mods/longer-days`. If you host a server, put it in the server's mods directory.
2. Select your world in Luanti and enable **Longer Days** in **Select Mods**. On a dedicated server, add the following line to that world's `world.mt` and restart the server:

   ```ini
   load_mod_longer_days = mods/longer-days
   ```

The mod ID is `longer_days`. The path on the right must match the installed folder name. If your folder is named `longer_days`, use `mods/longer_days`.

## Upgrade from Long Days

Replace the old `long_days` installation with this version and update any symlink that pointed to the old checkout. In each enabled world's `world.mt`, replace the `load_mod_long_days` entry with `load_mod_longer_days` and use the new install path. Restart the world or server.

## Customize the cycle

The timing is defined at the top of `init.lua`. With the default phase boundaries, `DAY_SPEED = 18` gives 40 minutes of daylight and `NIGHT_SPEED = 72` gives 10 minutes of night. Lower speeds make a phase longer. Restart the world after editing these values.

Longer Days sets the world's `time_speed` at each phase change. If another mod also changes the clock or its speed, the countdown can jump or differ from the actual time remaining.
