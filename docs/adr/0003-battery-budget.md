# 0003. Battery budget

## Context

A watch face runs all day. On AMOLED, lit pixels and redraws cost battery; on MIP, redraws do.

## Decision

- Draw the full frame into a buffer only when the minute changes, every 10 seconds to refresh the data, or after
  a settings change. Every other update copies the buffer.
- In always-on mode draw only the time, dimmed, and move it a little every minute against burn-in.
- Backgrounds are pure black outside their lines.
- No per-second work beyond the copy; no seconds hand.

## Consequences

Data lags by up to 10 seconds while the screen is on. A change that draws more often, or lights large areas,
needs a measured reason.
