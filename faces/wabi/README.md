# Wabi

*Wabi* is Japanese for beauty in simple things. A large time and the six numbers you check most, nothing else.

<img alt="Wabi with the Fire theme and the circuit background" src="../../docs/images/wabi.png" width="300">

## What it shows

| Where | What | Touch and hold opens |
| --- | --- | --- |
| Center | Time, with a vertical gradient | Next color theme |
| Top arc | Watch battery | Battery widget |
| Bottom arc | Body Battery | Body Battery widget |
| Chips | Active calories, steps, heart rate, watch sensor temperature | Each one's widget; the temperature opens nothing |

Active calories are the day's total minus the resting calories burned since midnight. Connect IQ doesn't expose
them, so the resting part is an estimate from the user profile; without a full profile the chip
shows a dash.

## Devices

Every watch with a 454-pixel round AMOLED screen and Connect IQ 5 or later:

| Watch | Device id |
| --- | --- |
| Approach S70 47mm | `approachs7047mm` |
| Approach S72 47mm | `approachs7247mm` |
| D2 Mach 2 | `d2mach2` |
| D2 Mach 2 Pro | `d2mach2pro` |
| Descent Mk3i 51mm | `descentmk351mm` |
| epix Pro (Gen 2) 51mm / D2 Mach 1 Pro / tactix 7 - AMOLED Edition | `epix2pro51mm` |
| fēnix 8 47mm / 51mm / tactix 8 47mm / 51mm / quatix 8 47mm / 51mm | `fenix847mm` |
| fēnix 8 Pro 47mm / 51mm / MicroLED / quatix 8 Pro 47mm / 51mm | `fenix8pro47mm` |
| fēnix 9 47mm / 51mm | `fenix947mm` |
| fēnix 9 Pro 47mm | `fenix9pro47mm` |
| Forerunner 570 47mm | `fr57047mm` |
| Forerunner 965 | `fr965` |
| Forerunner 970 | `fr970` |
| MARQ (Gen 3) Athlete / Adventurer / Aviator / Commander / Golfer / Diver | `marq3` |
| Venu 3 | `venu3` |
| Venu 4 45mm / D2 Air X15 | `venu445mm` |

## Settings

| Setting | Options | Default |
| --- | --- | --- |
| Color | Ice, Fire, Mint, Violet, White | Fire |
| Background | Black, Topographic, Circuit | Circuit |
| Batteries | Chips at the top, or arcs at the top and bottom | Arcs |

<img alt="The five themes: Fire, Ice, Mint, Violet and White" src="../../docs/images/wabi-themes.png">

Touching and holding the time cycles the color theme. The other settings change from Connect IQ on the phone, or from
the watch face's menu, once the face comes from the Store: a sideloaded face gets neither.

## Battery

- With the screen on, the face is drawn into a buffer and redrawn only when the minute changes, every 10 s to
  refresh the data, or when a setting changes; the other seconds it is copied.
- In AMOLED always-on mode only the time is drawn, dimmed, and it shifts every minute against burn-in.
- The patterned backgrounds are pure black except for their lines.

## Layout

```
source/
  WabiApp.mc        entry point, settings changes
  WabiView.mc       lifecycle: buffer, redraw rate, always-on mode
  WabiDelegate.mc   taps: widgets and the theme
  FaceRenderer.mc   drawing: background, time, chips, arcs
  ChipLayout.mc     geometry with the batteries as chips
  ArcLayout.mc      geometry with the batteries as arcs
  Chip.mc           one chip's content
  Settings.mc       settings and color themes
  SettingsMenu.mc   the settings menu on the watch
test/               layout tests on the 454-pixel screen
resources/          English strings, time font, icons, backgrounds, settings
resources-spa/      Spanish strings
tools/              generate_assets.py and the open fonts it uses
```

Code shared with other faces (formatting, colors, data readers, tap zones) lives in [`common/`](../../common).

## Assets

`python tools/generate_assets.py` (Pillow) rebuilds the time font, icons, backgrounds and launcher icon from
the fonts in `tools/fonts`. Its parameters are at the top of the script.
