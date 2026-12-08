---
title: Creating Agentic AI Guidelines for Code
summary: "What I put in the guidelines my coding agents follow, and how I keep them short."
tags:
  - Agentic AI
  - Software Design
  - Testing
  - Article
---

<!-- prettier-ignore-start -->
> [!NOTE]
> This post is part advice on agentic AI guidelines and part my opinionated code design philosophy.
<!-- prettier-ignore-end -->

I have been writing guidelines for the coding agents I use and eventually packaged them as
[agent skills](https://github.com/awalsh128/skills) ([](/posts/2026-11-21-skills)). Along the way I learned a
few things about where the guidelines should live, how long they should be and what is worth writing down.

I kept seeing agents make decisions that didn't match how I would do the work (e.g. code layout, unit tests).
The models learn from a lot of public code, and a lot of that code is outdated or has many anti-patterns.

What I wanted was:

- one set of instructions every agent reads, instead of a copy per tool;
- short files that load fast and don't crowd out the task; and
- rules that encode my conventions over what the model picked up from public code.

## Filename

To keep the prompt file generic for most agents, I used to name it `AI_GUIDELINES.md`. Now I use `AGENTS.md`,
since it is the name most agents look for (e.g. Codex, Copilot, Cursor). Claude Code reads `AGENTS.md` only
when there is no `CLAUDE.md`, so if you need a `CLAUDE.md` make it a single line importing the other one:

```markdown
@AGENTS.md
```

Without the import, adding a `CLAUDE.md` stops Claude from reading `AGENTS.md` at all.

## Keep the document concise

Every line in these files is read on every session, and by every subagent too. Some rules I follow to keep
them short.

- **Split by scope.** Preferences that hold in every repo go in one personal file (`~/.claude/CLAUDE.md`). The
  repo's file holds only what is true of that repo. The skill I use to set them up aims for 15 to 30 lines.
- **Never copy a base rule into the repo.** A second copy drifts and then contradicts the first. If a repo
  really needs a different rule, put it under an `## Overrides` heading that names the rule it replaces.
- **Load the long material only when needed.** Domain notes go in `docs/domain/` and the repo file points to
  them. A skill keeps its longer material in a `references/` folder that it reads only for the cases that need
  it (e.g. DOM or concurrency tests).
- **Say what a rule is for, and what it is not for.** A skill's description decides when it gets used, so I
  keep it narrow and end it with what to use instead.

## Know the profiles of different models

Some observations that can skew behavior based on the LLM that is chosen. Note I am keeping this generic and
reflective of my observations as of the date of this post.

- **The same file doesn't land the same way on every model.** Some follow a short rule as written, while
  others need the reason spelled out before it sticks. Anthropic's
  [prompting guide](https://docs.claude.com/en/docs/build-with-claude/prompt-engineering/claude-4-best-practices)
  makes the same point: "NEVER use ellipses" works less well than saying the text will be read aloud by a
  text-to-speech engine.
- **Stronger models tend to over-apply rules.** Shouting that worked on older models (e.g. "CRITICAL: You MUST
  use this tool when...") now makes newer ones use the tool or skill where it was never meant to. Anthropic's
  guide says to soften it to "Use this tool when...", so I also say when a rule doesn't apply.
- **Rules buried in a long file get skipped.** Models pay the most attention to the start and end of their
  context ([Lost in the Middle](https://arxiv.org/abs/2307.03172)). Putting the important rules first helped
  more than writing them louder.
- **Rules go stale as models get better.** Things older models needed spelled out (e.g. "If in doubt, use
  [tool]") are default behavior now, and the extra text only costs context. I go back and prune every so
  often.

## Tips on styling guidelines

Part of this is experience I have gained from performing hundreds of code reviews, agreed-upon standards at
Google, and personal opinions I have formed. The full rules are in the
[code-design](https://github.com/awalsh128/skills/blob/main/skills/lang/code-design/SKILL.md) and
[unit-tests](https://github.com/awalsh128/skills/blob/main/skills/testing/unit-tests/SKILL.md) skills. Below
are the ones I find myself repeating most.

### Let the repo win

Both skills start with an order of precedence: the repo's own documented conventions (`AGENTS.md`,
`CONTRIBUTING`, lint config), then my rules, then the language's style guide. When the repo disagrees with me
the agent follows the repo and says so in its summary. That keeps my opinions from fighting a codebase that
already decided otherwise.

### Method length

The skill sets a nesting limit rather than a line count, since deep nesting is what makes a method hard to
read.

- **Open with guard clauses.** Handle the skipped or failing case first and return, then write the main path
  after it, outside any `else`.
- **Nest at most two blocks.** Past an `if` inside a loop, move the loop body into a function named for what
  it does to one item.
- **Name intermediate values.** Prefer them to long chained one-liners and nested ternaries.

```typescript
function shippingCost(order: Order): number {
  if (order.items.length === 0) {
    return 0;
  }

  const weight = totalWeight(order.items);
  return weight * RATE_PER_KG;
}
```

### Naming by responsibility, not technology

Name a module or class after the concept it owns (e.g. `order`, `RateLimiter`, `parseRepoUrl`). A name that
needs a vague suffix to hold it together (e.g. `*Helper`, `*Utils`, `*Manager`, `*Service`) usually means it
has several jobs. Split it by job and name each part for what it does.

### Single Responsibility

Each module has one responsibility, and code that changes together lives together. Before making a new file
the agent looks for a home in this order:

1. The module of its only caller, when it is small and nothing else needs it.
2. The existing module that already owns the concept.
3. A new module named for its job, only when two or more modules need it.

Folders are organized by feature instead of by kind (i.e. no top-level `types/` or `utils/` folders). A pile
of one-function files is as hard to navigate as one grab-bag file, so the agent matches the size of the
modules around it.

### Testing

Tests are where agents drifted from my conventions the most. Unit tests were my most common use case for the
skills, so most of these rules came out of reviewing agent-written tests.

- **Focus on behavior, not APIs.** Call the unit the way production code does and assert on what a caller can
  observe. A test that reaches into private fields or internal call order breaks on every refactor.
- **Use constants.** Give a meaningful input or expected value a name (e.g. `EXPIRED_TOKEN`) so the assert
  reads as intent. Keep those names in the test file that uses them.
- **Abstract away boilerplate not directly related to the behavior under test.** Push incidental setup into a
  small factory with defaults (e.g. `makeOrder({ status: "paid" })`), but keep the setup that matters visible
  in the test. Readable beats DRY here.
- **Arrange, Act, Assert.** One behavior per test, laid out in that order with a blank line between the parts,
  and named for the method, the condition and the expected result.
- **Fake only the boundaries.** Use real in-process collaborators and fake what crosses the network, the clock
  or randomness. A sleep in a unit test is a bug.

```typescript
describe("withdraw", () => {
  it("throws when funds are insufficient", () => {
    const account = makeAccount({ balance: 50 });

    const act = () => account.withdraw(OVERDRAFT_AMOUNT);

    expect(act).toThrow(InsufficientFundsError);
  });
});
```

## Conclusion

- Use `AGENTS.md`, and import it from `CLAUDE.md`.
- Keep each file short, split by scope, and load the long material only when needed.
- Let the repo's own conventions beat yours.
- Write down the rules where agents actually drift from you.

If you want to start from mine, the [skills](https://github.com/awalsh128/skills) are public. Take what fits
and let your repo's own conventions win over the rest. These guidelines are always a work in progress. As
models get better some rules become redundant, so I prune them as often as I add them.

## References

- [AGENTS.md](https://agents.md/) - the open format for agent instruction files and the list of agents that
  read it.
- [How Claude remembers your project](https://code.claude.com/docs/en/memory) - when Claude Code reads
  `CLAUDE.md` and `AGENTS.md`, and how `@` imports work.
- [Agent Skills overview](https://docs.claude.com/en/docs/agents-and-tools/agent-skills/overview) - how skills
  load their description first and the rest only when needed.
- [Agent Skills specification](https://agentskills.io/) - the open `SKILL.md` format other agents also read.
- [Claude prompting best practices](https://docs.claude.com/en/docs/build-with-claude/prompt-engineering/claude-4-best-practices) -
  giving the reason behind an instruction, and softening aggressive language for newer models.
- [Lost in the Middle: How Language Models Use Long Contexts](https://arxiv.org/abs/2307.03172) - why
  information in the middle of a long context gets used less.
- [Google style guides](https://google.github.io/styleguide/) - the language style guides my rules fall back
  to.
- [Google engineering practices](https://google.github.io/eng-practices/) - Google's guide to code review.
- [Replace Nested Conditional with Guard Clauses](https://refactoring.com/catalog/replaceNestedConditionalWithGuardClauses.html) -
  the refactoring behind opening a method with guard clauses.
- [Software Engineering at Google: Unit Testing](https://abseil.io/resources/swe-book/html/ch12.html) -
  testing behavior over methods, and preferring clear (DAMP) tests to DRY ones.
- [Software Engineering at Google: Test Doubles](https://abseil.io/resources/swe-book/html/ch13.html) - when
  to use real collaborators instead of fakes and mocks.
- [Arrange Act Assert](http://wiki.c2.com/?ArrangeActAssert) - the test layout used in the example above.
