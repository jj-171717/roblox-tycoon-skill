# Changelog

## 1.2.0 — 2026-12-08
- Five-prompt build: a new game ships in 5 user messages or fewer, with at most 3 rounds of
  interview questions (none when the idea is already described), one choice per question. Two new
  evals test it.
- Build turn says how code reaches Studio (Rojo, Studio MCP, or paste-ready).
- No Robux pass that grants random rolls; no weekly-rotating paid offers.
- Low D1: measure the funnel first, fix that step before adding content.

## 1.1.0 — 2026-12-08
- New `references/luau.md`: strict types, deprecated APIs and replacements, remote checks, hot
  paths, module shape. API facts checked against the Roblox docs.
- `feel.md` §4.8: realistic look that stays readable. `Lighting.Technology` replaced by
  `LightingStyle` (it is deprecated).
- References cross-link each other; snippets have no function over 15 lines.
- Firmer rule: no paid random items, no rotating or "today only" paid offers.
- Two new evals: luau-strict, realistic-look.

## 1.0.0 — 2026-12-08
- Installable as a Claude Code plugin (`plugin.json`, marketplace).
- Eval suite: 6 cases scored with and without the skill.
- CI: plugin validation, selene, stylua, economy sim gate (exits 1 when a run-1 wait is over target).
- Shorter skill description. Agent team, ruflo and graphify are now optional; nothing runs on activation.

## 0.x — 2026-12-07
- First public skill: rules, references, economy simulator, agent team, companion skills.
