<h1 align="center">garmin-watchfaces</h1>

<h3 align="center">Simple watch faces for Garmin. Big, clear, easy on the battery.</h3>

<p align="center">
  <a href="https://github.com/claudiopi/garmin-watchfaces/releases/latest"><img alt="Release" src="https://img.shields.io/github/v/release/claudiopi/garmin-watchfaces"></a>
  <a href="https://github.com/claudiopi/garmin-watchfaces/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/claudiopi/garmin-watchfaces/actions/workflows/ci.yml/badge.svg"></a>
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/github/license/claudiopi/garmin-watchfaces"></a>
</p>

Open-source [Connect IQ](https://developer.garmin.com/connect-iq/) watch faces that show what you look at
during the day, large enough to read at a glance, and nothing else.

<p align="center">
  <img alt="Wabi cycling through its five color themes: a large time with a color gradient, battery and Body Battery as thin arcs along the top and bottom edges, and four chips with active calories, steps, heart rate and the watch's temperature, over a dark circuit pattern." src="docs/images/wabi.png" width="340">
</p>

## Faces

| Face | What it shows | Devices |
| --- | --- | --- |
| [Wabi](faces/wabi) | Time, watch battery, Body Battery, active calories, steps, heart rate, watch temperature | 16 watches with a 454-pixel round AMOLED screen: fēnix 8 and 9, epix Pro, Forerunner 570, 965 and 970, Venu 3 and 4, MARQ, D2, Descent and Approach ([full list](faces/wabi#devices)) |

## Install

Wabi is not in the Connect IQ Store yet. Until it is, install it by cable:

1. Download `Wabi-<device>.prg` for your watch from the [latest release](https://github.com/claudiopi/garmin-watchfaces/releases/latest).
2. Connect the watch over USB and copy the file to `GARMIN/Apps`.
3. Unplug the watch and choose Wabi under **Watch Face**.

Touch and hold the time to switch the color theme.

## Not yet

What these faces leave out on purpose, or can't do yet:

- **Training Readiness.** Garmin doesn't give it to third-party watch faces.
- **Opening the temperature widget.** The watch has no shortcut to it for third-party faces, so the temperature chip does nothing when touched.
- **Settings on the watch or phone for a sideloaded face.** They appear once Wabi is in the Store; until then, touch and hold the time.
- **Other screens.** Wabi is drawn for a 454-pixel round AMOLED screen; smaller AMOLED watches and the MIP models (Solar, Enduro, Instinct) need their own font sizes, backgrounds and colors.
- **Dates, weather, notifications, seconds.** Not planned: they make a face busier, not clearer.

## Build from source

You need the [Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/) with the fēnix 8 devices, PowerShell 7 and a developer key. [CONTRIBUTING.md](CONTRIBUTING.md) has the steps. Then:

```
pwsh scripts/check.ps1
```

It checks the rules, builds every device and runs the unit tests in the simulator.

## Contributing

Bug reports, device reports and new faces are welcome. Read [CONTRIBUTING.md](CONTRIBUTING.md) first. [AGENTS.md](AGENTS.md) is the map of the repo, for people and AI agents alike.

## Built with AI in the open

This repo is written with AI coding agents, reviewed by a person. The rules agents follow, and what enforces each one, are in [AGENTS.md](AGENTS.md).

## License

[MIT](LICENSE). The fonts in `faces/*/tools/fonts` are under the SIL Open Font License; see [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).

Garmin, fēnix, Connect IQ and Body Battery are trademarks of Garmin Ltd. or its subsidiaries. This project is not affiliated with Garmin.
