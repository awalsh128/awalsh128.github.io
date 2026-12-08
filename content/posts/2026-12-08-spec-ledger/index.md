---
title: Spec Ledger
summary: "Find where a Markdown spec is ambiguous, and record how each clause is known to hold."
tags:
  - Python
  - Agentic AI
  - Testing
  - Open Source
  - Article
---

<img src="logo.svg" alt="Spec Ledger logo" width="64" height="64">

<!-- prettier-ignore-start -->
> [!IMPORTANT]
> I'm **looking for beta testers**. Spec Ledger is early and pre-release, I'm the only user so far and it isn't
> published to any registry yet. If you write specs for a coding agent and want to try it on your own project,
> [open an issue](https://github.com/awalsh128/spec-ledger/issues) and let me know how it goes.
<!-- prettier-ignore-end -->

<!-- prettier-ignore-start -->
> [!NOTE]
> This post may become out of date. See the project's
> [README](https://github.com/awalsh128/spec-ledger/blob/main/README.md) for the latest.
<!-- prettier-ignore-end -->

I have been building [Spec Ledger](https://github.com/awalsh128/spec-ledger), a CLI and local review page that
reads the Markdown specs you give a coding agent and finds where they are ambiguous. It shows each ambiguity
as one concrete input with the outputs that disagree. You pick the right one and your answer is kept as an
example that runs against the code.

I write a spec for most features I hand to an agent now. When I went back to review the code, I couldn't tell
which parts of the spec had been checked and which ones the agent had quietly guessed at. For example I made a
lot of tuning for a game I was developing. It would consistently regress features and refinements I had done
previously causing me to lose trust in the agentic AI modifications and concern over possible slop and
inefficiency.

## The problem

Agents write most of the code now, so for me the job has shifted to deciding whether it is right. Specs help
but a few gaps remain:

- **Ambiguity stays invisible.** "Coupons apply on top of the gold discount" has at least two readings (add
  the percentages or compound them). The agent picks one silently and the reviewer sees code that looks
  plausible.
- **Verification is unlabeled.** A clause might be covered by tests, a property check or nothing at all, and
  nothing records which.
- **Decisions lose their detail.** An answer given in chat lives in a transcript, so the next agent session
  can reopen the question.

GitHub Spec Kit[^1] and Kiro[^2] already ask about ambiguity before code is written. In their docs I didn't
find a record, for each clause, of what was checked and against which version of the code.

Despite the similar name, Spec Ledger isn't related to SpecLedger[^3], a Go CLI that builds on Spec Kit.

## How it works

1. **Read the spec.** Split existing Markdown specs into clauses. No new syntax to learn.
2. **Find ambiguity.** Generate several candidate implementations of a function through your agent CLI (Claude
   Code for now), run them on sampled inputs in a container and keep the inputs where they disagree.
3. **Ask in examples.** The review page shows the input and the competing outputs side by side. You pick one,
   describe a third behavior, or say either is fine. There is no command-line way to answer, so the answers
   come from a person.
4. **Write it back.** Your answer becomes an example and a decision record in a ledger file beside the spec.
   The tool never edits your Markdown.
5. **Show the ledger.** Every clause shows how it is known to hold (e.g. failing, ambiguous, example-verified,
   human-confirmed or unchecked) along with the code it was checked against.

## An example

The demo spec is one sentence:

```markdown
Orders of 100 or more ship free.
```

The ledger beside it binds that clause to a function and holds one example you wrote by hand:

```yaml
clauses:
  - id: c1
    text: Orders of 100 or more ship free.
    binding:
      call: shipping:fee
      inputs: { total: { type: int, min: 0, max: 1000 } }
      outputs: { fee: { type: int } }
examples:
  - { id: e1, clause: c1, given: { total: 50 }, expect: { fee: 5 }, source: human }
```

Two candidate implementations disagree at `total=100`, so `report` marks `c1` as `ambiguous` with one open
question. You open the review page, pick the reading that gives `fee=0` at `total=100`, and that becomes a
second example. After the next `check`, the clause reads `example-verified: 2 of 2 examples`.

## Installation

You need Python 3.12+ and uv[^4]. `check`, `search` and `report` also need Docker running.

```sh
git clone https://github.com/awalsh128/spec-ledger.git
cd spec-ledger
uv sync
uv run spec-ledger --help
```

The repo's `demo/README.md` walks the shipping example above end to end. It uses two scripted candidates in
place of real Claude Code sessions, so it won't count against your usage.

## Commands

- `read` - propose clauses from Markdown specs
- `init` - write the configuration file
- `bind` - draft a binding from a function's signature
- `binding-hash` - print the value that confirms each binding
- `check` - run the accepted examples against the code
- `search` - sample candidates and show where they disagree
- `report` - print the trust status of every clause
- `review` - serve the review page on this machine

## What I don't know yet

The open question is whether finding ambiguity by running code beats just asking the agent. I ran a first
small trial on one demo spec. A plain prompt asking the agent for ambiguities found more questions worth
asking than comparing implementations did. The next step is a prototype phase to test that with more people
and more specs, which is where beta testers come in.

If you try it, I'd love to hear where it found real ambiguity and where it just made noise. I hope it saves
you a few rounds of back and forth with your agent!

## References

[^1]: GitHub. [Spec Kit](https://github.com/github/spec-kit). Toolkit for spec-driven development.

[^2]: Kiro. [Specs](https://kiro.dev/docs/specs/). Kiro documentation.

[^3]:
    SpecLedger. [specledger/specledger](https://github.com/specledger/specledger). A Go CLI (`sl`) that forks
    spec-kit and keeps each feature's tasks as issues.

[^4]: Astral. [uv](https://docs.astral.sh/uv/). Python package and project manager documentation.
