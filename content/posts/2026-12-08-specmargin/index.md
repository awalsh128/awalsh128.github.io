---
title: Spec Margin
summary: "A local review page for the spec documents your coding agent writes."
tags:
  - TypeScript
  - Agentic AI
  - Open Source
  - Article
---

<img src="logo.svg" alt="Spec Margin logo" width="64" height="64">

<!-- prettier-ignore-start -->
> [!IMPORTANT]
> I'm **looking for beta testers**. Spec Margin is still early and isn't on npm yet, so you run it from a
> clone. If your coding agent writes specs (Spec Kit, OpenSpec, Kiro or SpecLedger) and you want to try it on
> your own project, [open an issue](https://github.com/awalsh128/specmargin/issues) and let me know how it
> goes.
<!-- prettier-ignore-end -->

<!-- prettier-ignore-start -->
> [!NOTE]
> This post may become out of date. See the project's
> [README](https://github.com/awalsh128/specmargin/blob/main/README.md) for the latest.
<!-- prettier-ignore-end -->

I have been building [Spec Margin](https://github.com/awalsh128/specmargin), a review page for spec-driven
development[^1]. It runs on your machine and shows the spec documents your coding agent writes (Spec Kit,
OpenSpec[^2], Kiro[^3] or SpecLedger[^4]) as a board of features and a readable page per document. You can
tick tasks and edit a section's markdown from the page, while the agent keeps working on the same files.
Despite the similar name, SpecLedger here isn't my own [Spec Ledger](https://github.com/awalsh128/spec-ledger)
project.

I was reviewing my agent's specs by scrolling raw markdown in my editor while it kept rewriting the same
files. As the spec definitions grew for a complex project, it was difficult to put together a holistic view of
my specifications and possible drift or inconsistency in behavior (e.g. cross-functional dependencies like how
to handle logically grouped UI buttons).

## What you get

- **Board of features:** each card shows its stage, task progress, open clarification questions and documents.
- **Remembered projects:** add one by path or by browsing, or scan your repos folder and pick.
- **Sidebar and search:** Ctrl+K searches names, headings, requirement ids and tasks across the project.
- **Live updates:** the page refreshes once per burst of changes as the agent edits files.
- **Edits that don't clobber the agent:** tick tasks and edit sections from the page. A save is refused if the
  file changed since you opened it, so you never overwrite the agent's newer work.
- **Several frameworks:** Spec Kit, OpenSpec, Kiro and SpecLedger, or more than one in the same repo.
- **Settings:** five themes and a switch per spec framework.

## The feature gap

Spec frameworks are good at getting an agent to write specs. Spec Kit[^1], OpenSpec[^2] and Kiro[^3] each have
their own layout and commands, and teams are already picking one. What I didn't find was a good way for a
person to read and review those specs while the agent is still working on them.

A tendency of engineers sometimes is to re-invent the wheel, myself included. With the large new offerings of
agentic AI based tooling I considered pre-existing products, for example raw markdown in an editor or Kiro's
own spec view, and what was missing.

<a href="https://xkcd.com/927/">
  <img src="xkcd-standards.png" alt="XKCD on Standards" width="765" loading="lazy" style="display: block; margin: 0 auto;" />
</a>
<p style="text-align: center; font-size: 0.85em;">
  <a href="https://xkcd.com/927/">xkcd.com</a> - "Standards"
</p>

So I kept Spec Margin narrow. It doesn't write specs, run agents or add a format of its own. It reads the
files your framework already writes, through one adapter per framework, and gives you a page to review and
edit them. You keep the framework and agent you already use, and I don't have to re-invent the wheel on the
parts they already do well. Supporting another framework means writing one more adapter.

The value for me is in the review. Every edit goes back into the same markdown the agent reads, so there is
nothing to sync or export, and the tool stays small enough to trust with your files.

## Why the edits are safe

I lost an edit once when the agent rewrote the file while I was typing, so I wanted a save that refuses
instead of overwriting.

Under the page is a TypeScript library that reads each project into a framework-neutral model. Every section,
requirement, user story and task carries its exact byte range in the file. An edit is written back as a patch
to that one range, through a temporary file and a rename, so the rest of the file is untouched. Ticking a task
changes one byte.

Every write also sends the SHA-256 hash of the file as it was read. If the hash no longer matches (i.e. the
agent changed the file in the meantime), the write is refused. The page keeps your text, shows the newer copy
with **Reload document** and lets you save again.

It is also local only. The server listens on `127.0.0.1`, never runs a document's HTML and never loads its
images.

## Installation

You need Node.js 22.18 or later, which runs the TypeScript sources directly.

```sh
git clone https://github.com/awalsh128/specmargin.git
cd specmargin
npm ci
npm run build
node server/bin.ts
```

It prints the page's address (e.g. `http://127.0.0.1:41234/`). Open it and add your project folders on the
setup screen. Leave the page open while your agent works.

## Usage

Use a path to open one project straight away:

```sh
node server/bin.ts /path/to/your/project
```

Use `--frameworks` to show only some frameworks for one run:

```sh
node server/bin.ts --frameworks spec-kit,openspec
```

Use the library directly to scan a Spec Kit project and tick its first open task:

```ts
import { specKit } from "./src/index.ts";

const root = "/path/to/your/project";
const workspace = await specKit.scan(root);

const ref = workspace.workItems[0]?.documents.find((doc) => doc.kind === "tasks");
if (ref) {
  const doc = specKit.parse(ref, await specKit.read(root, ref));
  const task = doc.tasks.find((t) => !t.done);
  if (task) await specKit.toggleTask(root, ref, task, doc.hash);
}
```

`toggleTask` throws `StaleContentError` when the file's hash no longer matches.

## What's next

Comments and approvals aren't built yet. The plan is anchored review comments and approvals, with a feedback
prompt you can hand back to your agent, and then an npm release. A public demo is also coming at
`demo.awalsh128.com/specmargin`. It runs entirely in your browser with sample projects.

If you try it, I'd love to hear which framework you use and what's missing from the board. I hope it makes
reviewing your agent's specs a little less painful."

## References

[^1]: GitHub. [Spec Kit](https://github.com/github/spec-kit). Toolkit for spec-driven development.

[^2]:
    Fission AI. [OpenSpec](https://github.com/Fission-AI/OpenSpec). Spec-driven development for AI coding
    assistants.

[^3]: Kiro. [Specs](https://kiro.dev/docs/specs/). Kiro documentation.

[^4]:
    SpecLedger. [specledger/specledger](https://github.com/specledger/specledger). A Go CLI (`sl`) that forks
    spec-kit and keeps each feature's tasks as issues.
