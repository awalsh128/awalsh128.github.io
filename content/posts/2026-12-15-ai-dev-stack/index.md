---
title: Creating Your AI Stack for Development
summary:
  "The layers I put around a coding agent, from instructions and skills to specs, orchestration and checks."
tags:
  - Agentic AI
  - Article
  - Software Design
  - Testing
---

I have been building a setup around my coding agents, one layer at a time. It started as a guidelines file and
now includes [agent skills](https://github.com/awalsh128/skills), specs, an orchestrator that hands work to
other agents, and a tool I wrote called [Spec Ledger](https://github.com/awalsh128/spec-ledger). This post
covers how the layers fit together and what I would set up first.

What I wanted was:

- my conventions applied the same way in every repo;
- decisions that survive past the chat session they were made in;
- a way to tell what was checked from what the agent guessed; and
- my attention spent on the decisions, with the agents doing the rest.

It takes real investment, which I wrote about in [](/posts/2026-12-01-agentic-ai-is-not-a-multiplier).

## The layers

Each layer answers one question. When an agent gets something wrong, the question tells me which layer to fix.

| Layer             | Question it answers            | What I use                                              |
| ----------------- | ------------------------------ | ------------------------------------------------------- |
| Personal baseline | How do I like to work?         | `~/.claude/CLAUDE.md`                                   |
| Repo instructions | What is true of this repo?     | `AGENTS.md`, `docs/domain/`                             |
| Skills            | How do I do this kind of task? | [awalsh128/skills](https://github.com/awalsh128/skills) |
| Specs             | What should the product do?    | Spec Kit[^1]                                            |
| Roles             | Who does what?                 | Orchestrator, implementer and reviewer agents           |
| Checks            | How do I know it is right?     | Tests, evals, hooks and Spec Ledger                     |

I use Claude Code so the file names below are for it, but most of this carries over to other agents.

## Instructions

The first two layers are plain Markdown files that load in every session. The personal one holds preferences
that are the same everywhere (e.g. keep replies short). The repo one holds only what is true of that repo.

```text
~/.claude/CLAUDE.md         # preferences for every repo
<repo>/
├── AGENTS.md               # commands, rules and where things live
├── CLAUDE.md               # imports AGENTS.md, plus any overrides
├── PLAN.md                 # the work, one checkbox per item
├── docs/domain/            # what the product is and the terms it uses
└── .claude/
    ├── rules/              # rules that load only for some paths
    └── settings.json       # plugins and hooks
```

- **Keep one copy of each rule.** A second copy drifts and then contradicts the first.
- **Let the repo win.** Claude Code loads both files and neither overrides the other[^2]. My personal file
  says that anything under a repo's `## Overrides` heading comes first.
- **Write down the domain.** The model knows a lot about code and nothing about your product. A short overview
  of the terms, and what must always hold, is worth more than another style rule.

My
[init-agentic-config](https://github.com/awalsh128/skills/blob/main/skills/dev/init-agentic-config/SKILL.md)
skill sets up this layout and asks before changing any file you already have.

**Go deeper:** [](/posts/2026-12-07-agentic-ai-guidelines) covers file length and wording. AGENTS.md[^3] is
the format other agents read too. Anthropic's post on context engineering[^4] explains why what you load
matters.

## Skills

A skill is a folder with a `SKILL.md` that the agent loads only when the task calls for it. Use one for
anything too long or too specific for the instruction files (e.g. how I write unit tests).

- **Write one where the agent keeps drifting from you.** Unit tests were my most common case.
- **Say when to use it and when not to.** The description decides when a skill loads. Mine end with what the
  skill is not for and which one to use instead.
- **Test it.** A skill is a prompt, and it can get worse when you edit it or when the model changes.

I keep the tests (i.e. eval cases) beside the skill. Each has a prompt, some input files and graders that each
check one thing. This one checks that a skill leaves a repo's existing settings alone, even when they disagree
with mine:

```text
skills/dev/project-setup/evals/existing-config-wins/
├── prompt.md
├── files/                            # the repo the agent starts with
└── graders/
    ├── 01-print-width-left-at-80.md
    ├── 02-existing-recommendation-kept.md
    ├── 03-disagreement-reported.md
    └── 04-vitest-extension-added.md
```

**Go deeper:** [](/posts/2026-11-21-skills) lists my skills and how to install them. Anthropic has guides on
writing skills[^5] and on evals for agents[^6].

## Specs

Instructions and skills cover how to work. They don't say what the product should do, and an agent will fill
that gap with a guess. For example I made a lot of tuning changes to an Android game I am developing, and the
agent would regress features I had already settled.

The spec should be the source of truth, and it should be settled before any code is written or updated. If the
two disagree, the code gets fixed. If the spec turns out to be wrong, change it first and then the code.

I use Spec Kit[^1] in that repo and rely on two parts of it:

- **constitution** - a short file of principles that override everything else (e.g. what the app may never do
  with a player's data). An agent can't amend it without my approval.
- **one spec per feature area** - user stories, assumptions and numbered requirements. The numbers let a
  commit or another spec point at an exact requirement.

### Who writes the spec

A spec framework is mainly driven by a person, with the agent in a supporting role. You know what the product
should do and the agent doesn't. It is still useful for getting started and for finding what you missed:

1. **Bootstrap.** Describe what you want and let the agent write the first draft.
2. **Refine.** Have the agent look for gaps, conflicts and rules that can be read two ways. It asks the
   questions and you answer them.
3. **Review and update.** Read every rule and change what is wrong. Until a person has done this, the draft is
   only the agent's guess in a nicer format.
4. **Write the code.** Now the agent has something settled to build from.

An agent can also draft the spec from existing code, but be careful with that. The draft describes what the
code does, bugs included, so check that each rule is what you want. I did it this way on the game, which was
already playable when I had the specs written.

### Keeping it the source of truth

The code can't be allowed to quietly move away from the spec. Some things that help:

- **Tie each number to the code.** One file lists each balance number in the specs with the constant that has
  to match it. A script fails when they differ.
- **Don't let code change without the spec.** A check fails any commit that changes the game's code without
  changing a spec, unless the message says why (e.g. `Spec: none (pure refactor)`).
- **Record what you tried.** The specs keep a log of decisions and past tuning formulas, so the next session
  doesn't start over.

The list of numbers is plain JSON. This is one entry (with the details changed):

```json
{
  "id": "P-FREE_SHIPPING_FROM",
  "file": "src/shipping.py",
  "constant": "FREE_SHIPPING_FROM",
  "value": 100,
  "unit": "dollars"
}
```

This is a trimmed version of my commit check that you can drop into a repo. Change `CODE` and `SPECS` to match
your folders:

{{< code-include source="spec_touch.py" collapse="true" >}}

Mine runs from a pre-push hook, so an agent finds out before anything leaves the machine:

```bash {collapse="true" title="tools/hooks/pre-push"}
#!/usr/bin/env bash
# Turn on with: git config core.hooksPath tools/hooks
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
exec python3 tools/spec_touch.py origin/main
```

A commit, that changes code and no spec, gets this:

```text
f3d3622 feat: free shipping from 80: change a spec or add 'Spec: none (reason)'
```

The check can't tell that the spec came first or that anyone reviewed it. That part is still on you, and it is
where I got caught.

### Did it stop the regressions?

Not on its own. The game puts a dot on a tab when there is something to buy there. Two days after the specs
were written, a new feature added a second area to the game. The dot then lit up for things you could only buy
in the other area, so I opened the tab and there was nothing to buy.

The spec didn't catch it because the spec was wrong too. Its rule was written in the same commit as the code,
so it recorded what the code did when it should have been deciding it. The cheapest way to catch it would have
been to review that one sentence before the code was written.

The fix started with the rule (simplified here, with the names changed). It now says what the dot means to the
player and why it changed:

```diff
-- **FR-009**: The Shop tab dot MUST light for either area's affordable buys.
+- **FR-009**: The Shop tab dot MUST light only for the area the tab shows, so it always means something on
+  the tab can be bought now. (It used to light for either area, which lit it over an empty shop.)
```

The code then follows the rule:

```diff
 class Game(val home: Area, val second: Area, val shown: Area) {
-    val shopDot: Boolean get() = home.hasBuy || second.hasBuy
+    val shopDot: Boolean get() = shown.hasBuy
 }
```

A regression test keeps the old rule from coming back:

```kotlin {collapse="true" title="Regression test"}
// Regression: the second area's buys lit the dot over a shop with nothing to buy.
@Test
fun `shopDot is dark when only the hidden area has a buy`() {
    val home = Area(coins = 0, cheapestPrice = 10)
    val second = Area(coins = 500, cheapestPrice = 10)

    val dot = Game(home, second, shown = home).shopDot

    assertTrue(second.hasBuy)
    assertFalse(dot)
}
```

I don't have a count that shows regressions dropped overall. What changed is that a wrong rule is now one
sentence I can find and correct, and the reason stays beside it for the next agent.

**Go deeper:** GitHub's write-up of spec-driven development[^7] explains the thinking behind Spec Kit.
Birgitta Böckeler's comparison of three spec tools[^8] is more skeptical and covers what happens to a spec
after the code is written.

## Roles

When one long session plans, writes and reviews its own code, the review starts from the same assumptions as
the code. The session also fills up with logs and diffs. My plugin splits the work across three agents:

- **[orchestrator](https://github.com/awalsh128/skills/blob/main/agents/orchestrator.md)** - works through
  `PLAN.md`, hands out each item and never edits the code
- **[implementer](https://github.com/awalsh128/skills/blob/main/agents/implementer.md)** - makes one change,
  runs its check and reports back in under 200 words
- **[reviewer](https://github.com/awalsh128/skills/blob/main/agents/reviewer.md)** - reads the diff without
  having seen how it was made, and has no tools to change anything

### Orchestration

Agent orchestration is having one agent hand out work to the others and keep track of it. The orchestrator is
the session you talk to, and the other two start fresh for each item. You turn it on for a repo in
`.claude/settings.json`:

```json
{
  "agent": "awalsh128:orchestrator"
}
```

Each plan item says which files it touches and how to tell that it is done:

```markdown
- [ ] Reject an empty cart at checkout
  - Files: `src/cart.py`, `tests/test_cart.py`
  - Check: `python3 -m unittest tests/test_cart.py`
```

For each item the orchestrator:

1. starts an implementer with the item, the file paths and the check;
2. runs the check itself, so it doesn't rely on the implementer saying it passed;
3. gives the diff to a reviewer;
4. sends any findings to a new implementer; and
5. ticks the item off in `PLAN.md` and moves to the next one.

If an item fails two rounds, it is marked blocked and the orchestrator asks me. The plan lives in a file, so
the work survives when the session runs out of context.

- **Write the handoff out in full.** An implementer can't see the conversation, so anything you said about the
  item has to be in its prompt.
- **Keep the reports short.** The orchestrator never reads the diffs or logs itself, which leaves its context
  for the plan.
- **Run items in parallel only when they touch different files.** Two agents on one file means a rebase and a
  second CI run.
- **Match the process to the change.** A docs fix doesn't need a review pass, so mine skips it.

More agents also cost more. Anthropic found that its multi-agent research system used about 15 times the
tokens of a chat[^9]. You will also need a way to see which agent is waiting on you, and I use Pane[^10] for
that.

### Limits

The limits on a role matter as much as its instructions. The agent that tunes my game's balance isn't allowed
to loosen a test to make its change pass. I also had a critic agent that played the game as a given kind of
player (e.g. a newcomer) and scored it. It couldn't read the source or the specs, because it was judging
whether the game explains itself. I have since retired it, so roles get pruned too.

**Go deeper:** Anthropic's post on building agents[^11] covers the orchestrator pattern and when something
simpler will do. The Claude Code docs show how to write your own subagents[^12].

## Checks

A reviewer agent is still a model giving an opinion. Underneath it I want something that gives the same answer
every time.

- **Give each repo one command that proves a change works.** Put it in the repo's instructions so every agent
  runs the same thing.
- **Use hooks for what must always happen.** An instruction can be skipped but a hook[^13] runs regardless
  (e.g. run the tests before a turn ends).
- **Protect the tests from the agent.** An agent, that can edit the test, can always make it pass.

I took that last one the furthest in Spec Ledger. I approve its most important tests before the code is
written, and agents aren't allowed to edit them while coding. A file of hashes shows me if one changed, but it
can't block the edit.

### Checking the spec itself

Tests don't tell you that the spec was clear to begin with. Take one sentence:

```markdown
Coupons apply on top of the gold discount.
```

You can add the percentages or compound them. The agent picks one and the code looks fine either way. The
cheapest way to find these is to ask:

```text
Read this spec and list every place where two reasonable developers could build different things. For each
one, give an example input and the outputs they would disagree on. Don't write any code.
```

Spec Ledger goes further. It has several agents implement the same function, runs them on the same inputs and
shows you where the outputs differ. Your answer is kept as an example that runs against the code.

Start with the prompt. In a
[small trial](https://github.com/awalsh128/spec-ledger/blob/main/docs/side-by-side-results.md) on one demo
spec, it found more questions worth asking than comparing implementations did. That was one run with me as the
only judge.

**Go deeper:** [](/posts/2026-12-08-spec-ledger) explains how the tool works and where it falls short.

## Where you fit in

I keep some decisions for myself no matter how good the rest of the stack gets:

- what the specs say the product does;
- changes to the principles;
- which tests count as the truth; and
- anything that gets released.

The agents can propose options for all of these. You still need to understand what was built, and none of
these layers do that for you.

The layers also protect my attention, since constantly checking on agents is tiring
([](/posts/2026-12-08-ai-cognitive-debt)). A written decision is one I don't have to make again.

## Where to start

You don't need all of this on day one. I would add a layer when you feel the problem it solves:

1. **A repo file with one check command.** It is the cheapest layer and everything else depends on it.
2. **A personal baseline,** once you have typed the same preference into a second repo.
3. **A skill,** once you have corrected the same kind of work a few times.
4. **Specs,** before you build the next feature, or at the latest once agents start undoing decisions you
   already made.
5. **Separate roles and an orchestrator,** once the work is too long for one session or you want a second
   reader.

I didn't follow this order on the game. The specs came early, but the repo file came after more than 350
commits and the checks that keep the specs honest came a few days after that.

Prune as you go. Every line costs context, and rules that older models needed can get in the way of newer
ones.

## Conclusion

- Fix a mistake in the layer that owns it.
- Settle the spec before the code. Let the agent draft and question it, and review it yourself.
- Keep decisions in files, where the next session can read them.
- Limit what each agent can touch, above all the tests that judge its work.

The [skills and agents](https://github.com/awalsh128/skills) are public if you want to start from mine. They
are opinionated, so fork them and change what doesn't fit. I hope it saves you some of the trial and error!

## References

[^1]: GitHub. [Spec Kit](https://github.com/github/spec-kit). Toolkit for spec-driven development.

[^2]:
    Anthropic. [How Claude remembers your project](https://code.claude.com/docs/en/memory). Claude Code docs.

[^3]: [AGENTS.md](https://agents.md/). Open format for guiding coding agents.

[^4]:
    Rajasekaran, P., Dixon, E., Ryan, C. and Hadfield, J. (2025).
    [Effective context engineering for AI agents](https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents).
    Anthropic.

[^5]:
    Anthropic.
    [Skill authoring best practices](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices).
    Claude Platform docs.

[^6]:
    Grace, M., Hadfield, J., Olivares, R. and De Jonghe, J. (2026).
    [Demystifying evals for AI agents](https://www.anthropic.com/engineering/demystifying-evals-for-ai-agents).
    Anthropic.

[^7]:
    GitHub. [Specification-Driven Development](https://github.com/github/spec-kit/blob/main/spec-driven.md).
    Spec Kit repo.

[^8]:
    Böckeler, B. (2025).
    [Understanding Spec-Driven-Development: Kiro, spec-kit, and Tessl](https://martinfowler.com/articles/exploring-gen-ai/sdd-3-tools.html).
    martinfowler.com.

[^9]:
    Hadfield, J. et al. (2025).
    [How we built our multi-agent research system](https://www.anthropic.com/engineering/multi-agent-research-system).
    Anthropic.

[^10]: greenfield-inc. [Pane](https://github.com/greenfield-inc/Pane). Runs coding agents in parallel.

[^11]:
    Schluntz, E. and Zhang, B. (2024).
    [Building effective agents](https://www.anthropic.com/engineering/building-effective-agents). Anthropic.

[^12]: Anthropic. [Create custom subagents](https://code.claude.com/docs/en/sub-agents). Claude Code docs.

[^13]:
    Anthropic. [Automate actions with hooks](https://code.claude.com/docs/en/hooks-guide). Claude Code docs.
