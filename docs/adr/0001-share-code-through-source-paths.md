# 0001. Share code through source paths, not a barrel

## Context

Several faces need the same formatting, colors and data readers. Connect IQ offers barrels (Monkey C libraries)
for sharing code, but a barrel needs its own manifest, a module namespace, versioning, and a separate way to run
its tests.

## Decision

Shared code lives in `common/` and each face adds it with `base.sourcePath` in its `monkey.jungle`. It compiles
into each face like the face's own code, and its tests run in each face's test build.

## Consequences

- Nothing to version or publish; a change in `common/` is checked against every face by `scripts/check.ps1`.
- `common/` can't use a face's resources or settings; anything face-specific stays in the face.
- If faces ever need different versions of shared code, switch to a barrel then.
