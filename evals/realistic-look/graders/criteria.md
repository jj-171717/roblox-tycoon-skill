---
type: llm
weight: 1
---

Pass only if ALL hold:
- Names concrete Lighting settings with values, and does not tell the user to script Lighting.Technology (it is deprecated; LightingStyle is fine).
- Covers Atmosphere or Sky, and PBR materials (SurfaceAppearance or MaterialVariant).
- Keeps readability: warns against too dark or too much haze or blur on gameplay (e.g. no DepthOfField).
- Gives phone measures: StreamingEnabled, fewer shadowed lights or emitters, or a performance check.
