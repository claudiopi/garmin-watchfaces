# 0002. Bitmap fonts generated from open fonts only

## Context

Connect IQ draws custom fonts as BMFont bitmaps. Wabi was first drawn with Bahnschrift and Segoe UI Symbol,
Windows fonts that can't be redistributed, so the repo couldn't be published with them.

## Decision

Each face keeps the open fonts it renders from in `tools/fonts`, with their licenses, and its generator reads only
those. Wabi uses Saira Condensed Bold for the time and a five-glyph subset of Noto Emoji for its icons, both under
the SIL Open Font License.

## Consequences

- Anyone can regenerate the assets on any OS with Python and Pillow.
- A new glyph means a new subset of Noto Emoji 3.002 (the variable `NotoEmoji[wght].ttf`), made with fontTools:

  ```
  fonttools varLib.instancer "NotoEmoji[wght].ttf" wght=600 -o NotoEmoji-600.ttf
  pyftsubset NotoEmoji-600.ttf --unicodes=U+2665,U+26A1,U+1F321,U+1F463,U+1F525 --output-file=NotoEmoji-WabiSubset.ttf
  ```
