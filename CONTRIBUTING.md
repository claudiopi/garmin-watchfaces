# Contributing

Thanks for helping. Read [AGENTS.md](AGENTS.md) first: it has the map, the commands and the rules.

## Set up

1. Install the [Connect IQ SDK Manager](https://developer.garmin.com/connect-iq/sdk/), sign in with a Garmin account,
   and download the current SDK and the devices of the face you work on (for Wabi, the fēnix 8 models).
2. Install [PowerShell 7](https://github.com/PowerShell/PowerShell) and, to rebuild assets, Python 3 with Pillow.
3. Create a developer key at the repository root. It signs your builds and must never be committed:

   ```
   openssl genrsa -out developer_key.pem 4096
   openssl pkcs8 -topk8 -inform PEM -outform DER -in developer_key.pem -out developer_key.der -nocrypt
   ```

4. Run `pwsh scripts/check.ps1`. It opens the simulator for the unit tests.

## Make a change

- Start with a failing test of the behavior you want, in the `test` folder next to the code.
- Keep logic in pure functions that take values and return values; the drawing code calls them.
- Keep the face simple. A new data field or setting needs a reason in the pull request.
- Run `pwsh scripts/check.ps1` and try the face in the simulator, and on a watch if you have one.
- Title the pull request with [Conventional Commits](https://www.conventionalcommits.org/): `fix: steps overflow their
  chip`. Pull requests are squash-merged, so the title becomes the commit.

When the number of tests changes on purpose, run `pwsh scripts/check.ps1 -Raise`, include `tests/quality.json`
in the pull request and say why in its description.

## Add a face

1. Copy `faces/wabi` to `faces/<name>`, give it a new application id in `manifest.xml` (any 32 hex characters),
   and rename its classes.
2. Add an entry for it to `tests/quality.json`, then run `pwsh scripts/check.ps1 -Raise`.
3. Add it to the table in the root README.
4. When it needs something another face has, move that to `common/` with its tests.

## Report a bug or a device

Use the issue templates. For a layout problem, say the watch model; a photo of the watch helps most.
