# garmin-watchfaces

Open-source Connect IQ watch faces for Garmin, in Monkey C. Each face is simple on purpose: big numbers, few of them,
easy on the battery.

This is the one guide for people and AI agents alike. Keep it short.

## Map

| Path | What lives there |
| --- | --- |
| `common/source` | Code every face shares: formatting, colors, reading the watch's data, tap zones. No drawing. |
| `common/test` | Tests of `common/source`. Each face builds them in and runs them. |
| `faces/<face>/source` | One face: its app, view, input, layout, drawing and settings. |
| `faces/<face>/test` | Tests of the face's pure logic, mostly layout on every screen size it supports. |
| `faces/<face>/resources`, `resources-spa` | Strings (English default, Spanish), fonts, icons, backgrounds, settings. |
| `faces/<face>/tools` | The asset generator and the open fonts it uses. |
| `scripts/` | `check.ps1`, the one check; `release.ps1`, a face's release; `ConnectIQ.psm1`, their shared SDK helpers. |
| `tests/quality.json` | Each part's test count and tested-functions floor. |
| `docs/` | `ARCHITECTURE.md`, decisions in `adr/`, release notes in `releases/`, images for the README. |

A face shares code through its `monkey.jungle`, whose `base.sourcePath` adds `../../common/source` and
`../../common/test` ([ADR 0001](docs/adr/0001-share-code-through-source-paths.md)).

## Commands

| Command | What it does |
| --- | --- |
| `pwsh scripts/check.ps1` | Rules, a build for every device of every face, unit tests in the simulator, the test-count ratchet and the tested-functions floor. Run it before every pull request. |
| `pwsh scripts/check.ps1 -RulesOnly` | The part that needs no SDK; what CI runs on pull requests from forks, which get no secrets. |
| `pwsh scripts/check.ps1 -Raise` | Accepts the current test count and tested functions as the new baseline, only when everything else passes. Only when a person asks, with the reason in the pull request. |
| `pwsh scripts/release.ps1 -Tag wabi-v1.0.0` | Builds a `.prg` per device and the Store's `.iq` into `dist/`; `-Publish` creates the GitHub Release from `docs/releases/<tag>.md`. `release.yml` runs it on a pushed tag. |
| `python faces/<face>/tools/generate_assets.py` | Rebuilds a face's fonts, icons and backgrounds. |

Install on a watch: copy the built `.prg` to `GARMIN/Apps` over USB.

## How to work

1. Write the test first, red, at the edge of the pure function the change needs. Drawing code has no tests:
   keep logic out of it.
2. Make it pass with the smallest change. Delete what the change replaces.
3. Run `pwsh scripts/check.ps1`, then the `comment-trimmer` agent on the changed sources, then the `reviewer` agent.
4. Check the face on the simulator, and on a watch when it touches drawing or taps.

A feature's test budget is one behavior, one test. When a face needs a helper another face already has, move it
to `common/` on the second copy, not before.

## Rules and what enforces them

| Rule | Enforced by |
| --- | --- |
| Files up to 300 lines, functions up to 40, lines up to 120 characters. | `scripts/check.ps1` |
| No TODO, FIXME or XXX: open an issue. | `scripts/check.ps1` |
| Every device in each manifest builds with the strict type check (`-l 3`). | `scripts/check.ps1` |
| Unit tests pass in the simulator. | `scripts/check.ps1` |
| The number of test cases equals `tests/quality.json` and what the simulator ran; it moves only with `-Raise`, with the reason in the pull request. | `scripts/check.ps1` |
| The tested public functions of the pure files in `tests/quality.json` never drop below their floor. | `scripts/check.ps1` |
| Pull request titles follow Conventional Commits (`feat`, `fix`, `perf`, `refactor`, `docs`, `test`, `build`, `ci`, `chore`, `revert`). | `ci.yml`, job `pr-title` |
| Everything in English: code, comments, commits, docs. Spanish only in `resources-spa`. | `reviewer` agent |
| Comments say why, never what, and carry no history. | `comment-trimmer` agent |
| No dead code, no duplicated concept, no stale doc. | `reviewer` agent |
| A face stays simple: a new data field or setting needs a reason in its pull request, and the README's "Not yet" lists what was turned down. | `reviewer` agent, a person |
| Battery first: no drawing work each second beyond copying the buffer; always-on mode draws only the time. | `reviewer` agent, [ADR 0003](docs/adr/0003-battery-budget.md) |
| Dependencies (GitHub Actions, the SDK manager) stay current through weekly Renovate PRs a person merges. | `renovate.json`, `renovate.yml` |
| Never commit `developer_key.*`. | `.gitignore` |
| Versions follow SemVer, in the face's manifest only; a release is the tag `<face>-vX.Y.Z`. | `scripts/release.ps1` |
| Never force push to `main`; changes reach it through pull requests. | `.claude/settings.json`, branch protection |
| Commits use the GitHub noreply email. | GitHub's "Block command line pushes that expose my email" |
