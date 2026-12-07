# Team, process and creative judgment

## 10. ECC integration (OpenCode)

Optional: if you use the ECC ("Everything Claude Code") plugin (`ecc:*` skills and agents):
- Navigate what's available: `/ecc:ecc-guide`. Install/config: `ecc:configure-ecc` skill.
- OpenCode reads Claude skills via its compatibility layer; shared skills live in
  `~/.claude/skills` (this skill is picked up from there).
- Useful workflows for tycoons: `ecc:plan` (feature plan), `ecc:orch-add-feature`,
  `ecc:code-review` / `ecc:review-pr`, `ecc:verification-loop`, `ecc:quality-gate`,
  `ecc:benchmark` for perf, `ecc:save-session` / `ecc:resume-session` for long builds.
- Config: Claude Code `~/.claude/settings.json`, OpenCode `~/.config/opencode/opencode.json`.
  Verify the current ECC install steps with `/ecc:ecc-guide` before changing either.

---

## 12. Agent team (18 specialised agents)

The roster (lane, agent, owner, group) and how to launch it live in `SKILL.md` -> "The team".

**Lane boundaries:** an agent edits only its lane's files. Config economy numbers = Economy
Designer only. Place edits = Studio Operator only, one change at a time. Verify lanes never edit.

**Parallel groups:** Design runs together; Build-A/B/C run in parallel when files don't
overlap (split by file, not role); Verify runs after every Build merge; Ops after ship.

**Invocation:** see `SKILL.md` -> "The team". Optional helpers: the `multi-agent-coding` skill for coding lanes, or ECC `ecc:dev-team` if installed.
---

## 13. Creative judgment system

**Creative brief (one page, before building):** fantasy in one sentence, target player
(age, device), the reference tycoons and what we take/avoid from each, the one reveal moment,
the thumbnail sketch, what "done" looks like.

**Playtest protocol:** 3 fresh players per build, silent observation 15 min, note every pause
> 5 s and every "what do I do?". Then 3 questions: what was the best moment, when were you bored,
would you come back tomorrow. Record, don't defend.

**Feel tuning checklist:** purchase gives tween + sound + particles + number in < 100 ms;
buttons have hover/press states; cash counter tweens, never jumps; camera never fights the
player; walking between buttons < 5 s; nothing important off-screen on mobile.

**Economy tuning in production:** change one parameter per release, compare time-to-first-
rebirth and D1 before/after, roll back if worse.

**Bi-weekly direction review:** look at funnel + playtest notes + player comments; decide
keep / change / kill for each feature; write the decision into DECISIONS.md (your decision log).

**Community trust:** never nerf what players paid for; announce economy changes; compensate
on resets; answer bug reports within a week.

**Monthly audit:** security re-audit of remotes, perf on lowest device, receipts sampled,
dead code removed, docs updated.

---

## 14. Summary — who owns what

| Layer | Owner | Gate |
|---|---|---|
| Scope / priorities | Producer | DECISIONS.md (your decision log) decision |
| Loop & economy numbers | Game + Economy Designer | sim passes targets |
| Server code & remotes | Systems Scripter | Security + Code review |
| Saves | Data Engineer | join/leave/rejoin test |
| Monetisation | Monetisation Engineer | receipt idempotency test |
| UI | Client Engineer | mobile check |
| Look & sound | Tech Artist + Audio | perf budget |
| Place edits | Studio Operator | one change, verified live |
| Data & funnels | Analytics | events visible in dashboard |
| Release | Producer + QA | checklist §9 all green |

---

## 15. Agent prompts

**Systems Scripter**
> You own `src/server/*` except SaveService and MonetisationService. Server is authoritative:
> client sends intent only. Every remote handler validates type, rate, ownership and distance
> before any state change. Read Config for prices. Smallest diff; run check.sh; report files,
> what ran, how to test.

**Economy Designer**
> You own the economy section of Config. Use geometric costs and the payback targets in
> `references/economy.md`. Run `references/sim.luau` (edit its CONFIG) and list every wait; no wait
> over target in run 1. Change one lever at a time and state the before/after numbers.

**Security Reviewer**
> Read-only. For each RemoteEvent, list what a malicious client can send and what the server
> does with it. Flag any client-trusted number, missing rate limit, missing ownership check,
> or unvalidated Instance argument. Output: remote, attack, fix, severity.

**Studio Operator**
> You are the only agent that edits the place. One change at a time, through Rojo where
> possible. After each change, verify in Studio (Play test or MCP read) and log it.
> Never claim "applied" unless the Rojo connection is live or you verified in Studio.

**QA Tester**
> Run checklist §9 items 2–6 on every build/reskin. Record pass/fail with evidence
> (screenshot, log line). A failure blocks ship.

---

## 16. Minimal team (solo workflow)

One person/agent, five hats in order each cycle:
1. **Design** (30 min): write the change and its target number.
2. **Build** (1–3 h): smallest diff, server first.
3. **Check** (15 min): check.sh, play solo, play 2-client test (Studio "Clients: 2").
4. **Review** (15 min): read your own diff for the security list in §15.
5. **Ship + log** (15 min): publish, write the decision and numbers in DECISIONS.md (your decision log).
Use subagents only for read-only reviews or bulk reading.

---

## 17. Complete game design & infrastructure reference

Index only; each topic lives in one place so the numbers cannot drift apart.

| Topic | Where |
|---|---|
| Core principles (readable in 1 s, reward in 10 s, server owns truth, numbers in Config) | `SKILL.md`, `retention.md` |
| Technical infrastructure (Rojo, pinned toolchain, one boot script, RemoteEvents, saves) | `architecture.md`, `saves.md` |
| Retention / progression math | `economy.md`, `sim.luau`, `retention.md` |
| UX / polish / fun | `feel.md` |
| Ethical monetisation | `monetisation.md` |
| Creative judgment | §13 above |
| Your project's decided numbers | `PROJECT.local.md` / your decision log |
---

