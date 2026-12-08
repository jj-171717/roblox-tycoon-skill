# roblox-tycoon — an agent skill for building Roblox tycoons

[![check](https://github.com/jj-171717/roblox-tycoon-skill/actions/workflows/check.yml/badge.svg)](https://github.com/jj-171717/roblox-tycoon-skill/actions/workflows/check.yml)

A [Claude Code](https://claude.com/claude-code) skill (also readable by OpenCode and other agents
that load `SKILL.md` skills) for building Roblox tycoons that are **fun**, give players **a reason
to come back the next day**, and **earn fairly** from skins and power-ups.

## What's inside

| File | Contents |
|---|---|
| `roblox-tycoon/SKILL.md` | rules, anti-patterns, metrics targets, ship checklist, map of the references |
| `references/architecture.md` | Rojo layout, boot pattern, server-authoritative purchases, plots + co-op, conveyors |
| `references/saves.md` | ProfileStore template, migration, receipts-safe saving |
| `references/economy.md` + `sim.luau` | cost/income/rebirth/offline formulas and a runnable run-1 simulator |
| `references/feel.md` | juice numbers, next-goal UI, surprise rewards, active play, lighting/VFX, realistic look |
| `references/luau.md` | strict types, deprecated APIs, remote checks, hot paths, module shape |
| `references/retention.md` | return hooks (offline, streaks, overnight timers), rebirth, collections, social, discovery |
| `references/monetisation.md` | skins, power-ups, prices, idempotent receipts, game passes, offer placement, policy |
| `roblox-tycoon/team.txt` | the 18 agents to install from agency-agents |
| `references/team.md` | lanes, prompts, playtest protocol, solo workflow |
| `references/benchmarks.md` | what leading tycoons do, from public Roblox data |
| `references/troubleshooting.md` | common bugs and fixes |

## Install

In a terminal:

```bash
claude plugin marketplace add jj-171717/roblox-tycoon-skill
claude plugin install roblox-tycoon@roblox-tycoon-skill
```

Or in Claude Code, open `/plugin`, add the marketplace `jj-171717/roblox-tycoon-skill` and install
`roblox-tycoon`. Then start a new chat and type `/roblox-tycoon` (shown as
`/roblox-tycoon:roblox-tycoon` when installed as a plugin), or just ask for tycoon work.
The skill works alone: the agent team and companion tools below are optional.

Or copy the folder by hand:

The skill:

```bash
git clone https://github.com/jj-171717/roblox-tycoon-skill.git
ln -s "$PWD/roblox-tycoon-skill/roblox-tycoon" ~/.claude/skills/roblox-tycoon
```

The team (18 agents from [agency-agents](https://github.com/msitarzewski/agency-agents), MIT):

```bash
git clone https://github.com/msitarzewski/agency-agents.git && cd agency-agents
./scripts/install.sh --tool claude-code --agents-file ../roblox-tycoon-skill/roblox-tycoon/team.txt
```

When the skill loads, it picks the lanes a task needs and launches them in parallel (see `SKILL.md` -> "The team").

Optional: add `roblox-tycoon/PROJECT.local.md` with your own project's decisions. It is
gitignored, and the skill reads it first.

Run the simulator (needs [lune](https://github.com/lune-org/lune)):

```bash
cd roblox-tycoon/references && lune run sim.luau
```

## Companion skills

The skill calls these when they are installed, and skips them when not: [superpowers](https://github.com/obra/superpowers) (brainstorming, plans, TDD, debugging, verification), ECC (Everything Claude Code), `game-dev-team`, [ruflo](https://github.com/ruvnet/ruflo) (optional swarm runner and memory for the team), and [unslop](https://heydamir.design/unslop) by Damir Sokolovsky (CC BY 4.0) for UI polish. See `SKILL.md` -> "Companion skills".

## Status

The Luau snippets follow the documented Roblox and ProfileStore APIs but have **not been verified
in Studio yet**. `SKILL.md` lists what to check. All numbers are starting targets: playtest and
measure.

Built for kids' audiences: the skill aims for compelling, not compulsive. No paid random items,
no pressure tactics.

## License

MIT

## Tests

- `evals/`: 10 cases (receipts, remote security, first-minutes economy, fair monetisation, low D1,
  rebirth, strict Luau, realistic look, five-prompt build vague and detailed), each run with and without the skill: `claude plugin eval . --no-publish`.

  Last run (2026-12-08, 2 runs per case, clean clone):

  | Case | With skill | Without |
  |---|---|---|
  | dev-product-receipt | 1.00 | 1.00 |
  | purchase-remote | 1.00 | 0.00 |
  | first-minutes-economy | 1.00 | 0.00 |
  | rebirth | 1.00 | 0.50 |
  | fair-monetisation | 0.75 | 0.00 |
  | low-d1 | 0.50 | 0.50 |
  | **Mean** | **0.88** | **0.33** |
- CI on every push: plugin validation, selene + stylua, and `lune run references/sim.luau`, which
  fails if any run-1 wait is over target.

## Known limits

- The Luau snippets follow the documented Roblox and ProfileStore APIs but are not yet verified in
  Studio (see "Verification status" in `SKILL.md`).
- Benchmarks come from public Roblox data; your own analytics replace them.
- Not yet proven on a live game with many players.
