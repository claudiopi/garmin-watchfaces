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

## Settings

| Setting | Options | Default |
| --- | --- | --- |
| Color | Ice, Fire, Mint, Violet, White | Fire |
| Background | Black, Topographic, Circuit | Circuit |
| Batteries | Chips at the top, or arcs at the top and bottom | Arcs |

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
test/               layout tests on the supported screen size
resources/          English strings, time font, icons, backgrounds, settings
resources-spa/      Spanish strings
tools/              generate_assets.py and the open fonts it uses
```

Code shared with other faces (formatting, colors, data readers, tap zones) lives in [`common/`](../../common).

## Assets

`python tools/generate_assets.py` (Pillow) rebuilds the time font, icons, backgrounds and launcher icon from
the fonts in `tools/fonts`. Its parameters are at the top of the script.
