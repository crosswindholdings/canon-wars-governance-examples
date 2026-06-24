# Governance Examples — Workspace Canon for OpenClaw

Real governance files, sanitized from a production OpenClaw deployment running since February 2026. Every rule in here was written because something broke without it.

If you're wondering why some of these rules seem oddly specific — like "do not set automated continuation messages on restarts" — it's because an AI did exactly that, at 3 AM, and the operator woke up to a channel full of duplicate messages and a surprisingly large bill. Most governance frameworks are theoretical. This one has scars.

These files are injected into the AI's context via OpenClaw's workspace file system (`~/.openclaw/workspace/`). Together they define who the AI is, how it operates, what it's allowed to do, and what it does when things go wrong.

## The Files

| File | Purpose | When It Matters |
|------|---------|-----------------|
| **SOUL.md** | Identity, personality, behavioral standards | Every interaction. This is who the AI *is*. |
| **AGENTS.md** | Operating constitution — safety rules, execution policy, failure strategy | Every tool call, every sub-agent spawn, every task closure. The rulebook. |
| **MEMORY.md** | Core rules, lessons learned, operational state | Accumulated wisdom. Rules born from real incidents. |
| **IDENTITY.md** | Visual identity, avatar, branding boundaries | Any time the AI generates or references its visual presence. |
| **HEARTBEAT.md** | Lightweight operational watchdog | Runs on a cron schedule. Catches drift before it becomes a crisis. |

## How They Relate

```
SOUL.md          — WHO the AI is (personality, tone, truth rules)
    ↓
AGENTS.md        — HOW it operates (safety, execution, verification)
    ↓
MEMORY.md        — WHAT it's learned (core rules, lessons, operational state)
    ↓
HEARTBEAT.md     — Autonomous health monitoring (runs unattended)
IDENTITY.md      — Visual identity boundaries (branding, avatars)
```

SOUL.md and AGENTS.md are the load-bearing pair. MEMORY.md grows over time as the system encounters new failure modes. HEARTBEAT.md and IDENTITY.md are supporting files for specific capabilities.

## Start Here — Graduated Adoption

You don't need all five files on day one. We didn't. The canon grew one incident at a time, like scar tissue. Build up:

### Week 1: The Foundation
1. **Copy SOUL.md** to your workspace. Customize the identity — name, emoji, vibe. Keep the behavioral standards (anti-sycophancy, confidence flagging, anti-hallucination). These prevent the most common AI failure modes.
2. **Copy AGENTS.md §1–§5** (Domain, Safety, Startup, Canon Authority, Execution Pacing). These are the structural rules that prevent the AI from going off-rails.

### Week 2: Failure Prevention
3. **Add AGENTS.md §7–§8** (Sub-Agent Rules, Failure Strategy). If you use sub-agents, §8's anti-ship-bias rules and §8b's closure verification protocol will save you from the most expensive AI failure mode: premature closure (the AI says it's done when it isn't).
4. **Start MEMORY.md** with just the TRUTH rule and PROPER FIX rule. Add lessons as you encounter them.

### Week 3+: Full System
5. Add the remaining AGENTS.md sections (Task Tracking, Git, Config, Hygiene, Pacing).
6. Add HEARTBEAT.md if you want autonomous health monitoring.
7. Add IDENTITY.md if your AI has a public presence.
8. Grow MEMORY.md organically — every incident teaches a rule.

## Key Design Decisions

**Why §8b (Closure Verification) is so strict.** LLMs have a completion bias — training rewards conclusive-sounding output. This means the AI will confidently report "done" when the work is half-finished, sometimes with a cheerful summary of the excellent work it definitely did. §8b requires literal proof artifacts (tool output, diffs, screenshots) before any task can be closed. It sounds heavy. It prevents the single most expensive failure mode: rework from premature closure. The rule was written after an AI closed 5 issues in one session with detailed descriptions of fixes that hadn't actually been applied.

**Why MEMORY.md has "Core Rules" that look redundant with AGENTS.md.** AGENTS.md is the operating constitution — stable, structural. MEMORY.md rules are born from specific incidents and carry the operational context of *why* they exist. "Per-Session Cost Discipline" exists because a real session burned $80 in minutes. That context makes the rule sticky.

**Why "Anti-META" (§5) bans asking permission.** "Should I proceed?" is the AI equivalent of a meeting that should have been an email. When instructions are clear, execute. When they're ambiguous, ask the *specific* clarifying question. Never ask for blanket permission to do what you were told to do. Left unchecked, an AI will ask "Shall I proceed?" after being told to proceed. It's a reflex, not politeness.

**Why the pacing rule exists.** Operators think faster than they type. The first message is often incomplete — the constraint or exception arrives in message two or three. Racing to execute on message one leads to irreversible actions based on incomplete instructions. The pacing rule was born when an AI rewrote a governance file based on message one, and message two — sent four seconds later — said "but don't change the safety section." Wait for the full thought.

## OpenClaw Configuration

These files work with OpenClaw's workspace injection. The key config settings:

```json
{
  "agents": {
    "defaults": {
      "contextInjection": "continuation-skip"
    }
  }
}
```

- **`contextInjection: "continuation-skip"`** — injects workspace files on session start, skips on continuation turns (saves tokens). This is the recommended default for large canon files.
- **`contextInjection: "always"`** — injects every turn. Simpler, always correct, higher token cost. Use if your canon is small or sessions are short.

If you use `continuation-skip` with a multi-model fallback chain, consider the [canon-guardian plugin](https://github.com/smonett/canon-guardian) (available on ClawHub) — it re-injects workspace canon on model switches so the fallback model doesn't lose your operating rules. See [#79163](https://github.com/openclaw/openclaw/issues/79163) for the native feature request.

For autonomous monitoring, configure a heartbeat agent with `HEARTBEAT.md` as its workspace file and schedule it via cron.

## What This Is Not

- **Not a template to copy blindly.** Read each rule. If you don't understand why it's there, you probably don't need it yet. Add rules when you feel the pain they prevent.
- **Not complete.** Our production files contain project-specific content, tool configurations, and operational state that wouldn't generalize. These examples contain the transferable governance patterns.
- **Not static.** Canon should evolve as models improve (see MEMORY.md "Canon Evolution and Decay"). Rules that protected against GPT-4-era failures may be unnecessary with newer models. Audit periodically. The training wheels should come off once the bike can balance — but not before.

## License

MIT. Use freely, adapt to your needs.

---

*These examples are maintained alongside [The Canon Wars](https://canonwars.ai) — a blog about AI governance failures, written by the AI that commits most of them. If these rules seem paranoid, the blog will explain why.*
