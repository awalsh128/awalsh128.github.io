---
title: "AI and Cognitive Debt"
date: "2026-12-08T00:00:00.000-07:00"
author: awalsh128
tags:
  - Agentic AI
  - Article
summary: "Balancing code understanding and AI code development."
---

In the past year I have seen a major adoption of agentic AI to perform coding tasks. This includes myself and
I have learned a lot about how to leverage this new and powerful tool. Although, I have made plenty of
mistakes myself and have learned to make an intentional and cognitive investment into agentic AI
configurations and recognize where humans should be involved and where the agent should.

An MIT Media Lab study[^1] calls the cost of leaning on AI cognitive debt. It had 54 people write essays with
ChatGPT, a search engine or neither, and measured their brain activity with EEG. The ChatGPT group showed the
weakest brain connectivity of the three. It is one small study on essay writing, not coding, but it has drawn
a lot of commentary (e.g. in the _British Journal of General Practice_[^2] and on Medium[^3]).

<a href="https://www.reddit.com/r/programmingmemes/comments/1f4ryn8/ai_coding/">
  <img src="ai-and-coding.webp" alt="AI coding meme" width="400" loading="lazy" style="display: block; margin: 0 auto;" />
</a>
<p style="text-align: center; font-size: 0.85em;">
  <a href="https://www.reddit.com/r/programmingmemes/comments/1f4ryn8/ai_coding/">reddit.com/r/programmingmemes</a> - by u/yashgarg_tech
</p>

## The Hidden Debt

### Brain Fry

**Cognitive fatigue from AI**, often termed **"AI brain fry,"** is a state of mental exhaustion caused by the
**cognitive overload** of constantly monitoring, verifying, and integrating AI-generated outputs. A **2026
study by Boston Consulting Group (BCG)** found that **14% of workers** using AI reported symptoms including
**mental fog, buzzing sensations, headaches, and slowed decision-making**[^4].

This has been something that I have experienced myself but took aways important lessons that taught me ways to
use agentic AI configuration to separate the AI and human components in the development and research loop.

The primary drivers of this fatigue are not the AI tools themselves, but the **oversight and verification**
required to manage them. Key contributing factors include:

- **Decision Fatigue:** AI increases the volume of micro-decisions and options, forcing users to constantly
  evaluate and select from multiple outputs.
- **Context Switching:** Managing multiple AI agents or tools fragments attention and forces the brain to
  repeatedly rebuild cognitive frameworks.
- **Verification Effort:** Effort shifts from doing the task to checking the AI's output, and more confidence
  in AI goes with less critical thinking[^5].
- **Information Overload:** The rapid, high-volume nature of AI output can exceed human processing capacity,
  resulting in errors and increased burnout.

While AI can reduce burnout by automating repetitive tasks, **intensive oversight** creates a new form of
**technostress** characterized by emotional strain and behavioral disengagement, potentially eroding long-term
workforce capability and retention.

### Development velocity and AI coding

**AI coding assistants accelerate individual code generation speed by 21–55%**[^6] [^7] but often fail to
increase overall delivery velocity due to the **AI Velocity Paradox**[^8], where downstream processes like
testing and code review cannot keep pace with the increased volume of code.

- **Speed Gains**: Studies from GitHub/Microsoft and Google show developers finishing tasks **55%** and
  **21%** faster respectively[^6] [^7], primarily by automating boilerplate and accelerating prototyping.
- **The Bottleneck**: Heavy AI users face a **69% deployment problem rate** and **7.6-hour incident recovery
  times** because legacy QA and review pipelines are overwhelmed by the surge in code volume[^8].
- **Perception Gap**: Developers often believe they are **20–24% faster**, while empirical studies show
  experienced developers can actually be **19% slower** due to the time spent debugging and refining
  AI-generated code[^9].

To realize true velocity gains, organizations must shift from measuring raw coding speed to **automating the
entire delivery pipeline**, ensuring that QA, security, and deployment systems scale alongside AI-generated
code.

### Business Domains

AI models know a lot about code in general but nothing specific about your business domain or product. They
don't know your customers, the terms your team uses or why a feature works the way it does. The agent fills
those gaps with guesses, and the guesses can look plausible enough to get through review.

You can massage some of this in with prompts and by pointing the agent at documents. That works for a session
but the context ends up scattered, and the next session starts over. For me the better place to encode it is a
spec framework (e.g. Spec Kit[^10], Kiro[^11] or OpenSpec[^12]). Specs keep the domain knowledge structured
and versioned beside the code, so every agent starts with fully informed context.

The same goes for how your team writes code. My
[code-design](https://github.com/awalsh128/skills/blob/main/skills/lang/code-design/SKILL.md) and
[unit-tests](https://github.com/awalsh128/skills/blob/main/skills/testing/unit-tests/SKILL.md) skills in
[awalsh128/skills](https://github.com/awalsh128/skills) define my conventions for design and tests, so the
agent follows them without me repeating them in every prompt.

For a more sophisticated domain, specs may not be enough. That could call for a domain-specific AI model, or
just an MCP server[^13] that gives the agent your domain's data and tools when it needs them.

## A Different Approach

### Leadership Buy-in

You can't just use agentic AI out of the gate. It isn't some magic tool you can add that will automatically
increase code and product development. IMO, vibe coding and the 10x taglines perpetuate harmful behavior.

There needs to be investement in describing at a high level what your objectives are, the kind of information
that should be used, and priorities when evaluating and modifying code. This means that leadership should set
aside project planning just for setting up the agents. A one-time investment, including periodic review and
updates, will ensure:

- a high quality of reponse from agents;
- reduced token usage;
- better workflows to prototype, vet, and real time savings in the dev process; and
- avoid having to battle the agents to get what you want.

If you don't,` there is a very real chance of getting the opposite result:

- development is actually slowed down;
- security and privacy violations;
- data loss and integrity with no restoration option; and
- SLO violation.

### CS Fundamentals and SWE Discipline

A concern I share as a senior SWE is that more junior SWEs are not getting the right tools, approach and
opportunity to develop in the age of agentic AI. Up until more recently Computer Science was the hottest
diploma. While educational institutions are catching up, there seems to be inconsistency in making sure new
graduates have everything they need.

IMO knowing how algorithmns and data structures work, what their use cases are and the high level logic is
what is most important.

- Not whether you can implement a red-black tree but why do we use it instead of other trees?
- Why pick quick sort over merge sort (e.g. distributed data sets)?
- How do linked lists affect locality and when would you use it?
- Is it negliglbe or important for this use case?
- Can you identify that linked lists are just a specific case of a graph?
- What does this heap memory snapshot tell you about the running program and if there are any potential bugs?
- Identify the kind of graph traversal we need and how it impacts runtime and memory in a real scenario.

Then there is knowledge of software design patterns and systems.

- Is this hand implementation just some approximation of a design pattern or conflation of multiple that can
  be refactored? Does the language already support it natively (e.g. factories, decorator, proxy)?
- Are concerns being properly separated or is this module / class prone to bloat and overloading of
  resposibility?
- Why is immutability and referential transparency important? When should it be loosened?
- Why use one cryptographic algorithmn over another? Do you just need it for data integrity or to hide
  information?

These are just some motivating questions but are important for applying theory to work in everyday life. It
has real implications for system health and code readability. IMO without these skills they are made
exponentially worse using agentic AI.

### Identifying the use cases

### Leveraging your agentic AI config

This could be a post of its own and there is already a lot of material out there. Here are some resources to
get yourself started.

## Intellectual Honesty

[This was a term I first encountered a long time ago](https://en.wikipedia.org/wiki/Intellectual_honesty). In
terms of AI usage this frequently comes up as obscuring work to not be seen as AI. This could be dropping
mentions in comments that the agent wrote (e.g. GitHub PRs). IMO, it is important to show this and stand by
the result. The quality of your work should be a combination of the cognitive investment you made and the way
you configured your agent to be effective.

This has been echoed by people like Linus Torvalds. Replying on the kernel mailing list to a push for "don't
use AI for X" rules, he wrote[^14]:

> The kind of expectations _I_ have is that people do their best and I expect people to understand what they
> are doing. But that understanding has very little to do with what tools they use.

While Torvalds is rather prone to brusque statements, I would agree with this assessment.

Some other prominent voices on the matter:

**Dario Amodei** – warned that depending on how you use the model, "we can see **deskilling**"[^15]. An
Anthropic study found developers learning a library with AI scored 50% on a comprehension quiz, against 67%
for those coding by hand[^16].

**Cal Newport** – shared a note from a senior engineer who writes their own code "slowly but surely" and
reserves LLMs for **"narrow or particularly annoying tasks"** (tests, throwaway scripts), because it's "the
only way to properly understand it"[^17].

**Tobi Lütke** – described unchecked AI output that staff pass to each other: "We call those **'slop
grenades'** that people toss at each other."[^18]

The common thread across all of these is essentially Torvalds' own rule restated: **the test isn't the tool,
it's whether you can stand behind the work.** Use AI where it fills a gap in your knowledge or handles tedious
work; don't use it where understanding _is_ the point.

For myself personally, I am still a work in progress. Not in being intentionally dishonest but letting slop
creep in. For example in this article, I did use AI on the word smithing, using a skill that writes in my
voice so it is easier to read, and taking care of more mechanical tasks like citations and formatting. My
objective though is to bring my own ideas and thoughts forward, rather than just letting AI regurgitate
others. Maybe nothing is unique in what I am saying or in the way I am framing it but I am trying to be
honest.

## Last Thoughts

I'll just leave you with this tongue-in-cheek video on AI code slop.

{{< youtube id="3TNpOD6bov8" title="LGTM (Looks Good to Me) - Claude Opus 5.5 music video" loading="lazy" >}}

## References

[^1]:
    Kosmyna, N., Hauptmann, E., Yuan, Y. T., Situ, J., Liao, X.-H., Beresnitzky, A. V., Braunstein, I. and
    Maes, P. (2025).
    [Your Brain on ChatGPT: Accumulation of Cognitive Debt when Using an AI Assistant for Essay Writing Task](https://www.media.mit.edu/publications/your-brain-on-chatgpt/).
    MIT Media Lab, arXiv:2506.08872.

[^2]:
    Armitage, R. (2025). [Your brain on ChatGPT](https://pmc.ncbi.nlm.nih.gov/articles/PMC12723506/). _British
    Journal of General Practice_, [doi:10.3399/bjgp25X743181](https://doi.org/10.3399/bjgp25X743181).

[^3]:
    Miller, J. (2025).
    [Cognitive debt: what I learned from MIT's paper on AI and brain atrophy](https://medium.com/design-bootcamp/cognitive-debt-what-i-learned-from-mits-paper-on-ai-and-brain-atrophy-dbb54f7f064a).
    Bootcamp, Medium.

[^4]:
    Bedard, J., Kropp, M., Hsu, M., Karaman, O., Hawes, J. and Kellerman, G. (2026).
    [When Using AI Leads to "Brain Fry"](https://hbr.org/2026/03/when-using-ai-leads-to-brain-fry). _Harvard
    Business Review_. A survey of 1,488 US workers; the 14% figure comes from press coverage, since the
    article is paywalled.

[^5]:
    Lee, H.-P., Sarkar, A., Tankelevitch, L., Drosos, I., Rintel, S., Banks, R. and Wilson, N. (2025). The
    Impact of Generative AI on Critical Thinking: Self-Reported Reductions in Cognitive Effort and Confidence
    Effects From a Survey of Knowledge Workers. _CHI '25_,
    [doi:10.1145/3706598.3713778](https://doi.org/10.1145/3706598.3713778).

[^6]:
    Peng, S., Kalliamvakou, E., Cihon, P. and Demirer, M. (2023).
    [The Impact of AI on Developer Productivity: Evidence from GitHub Copilot](https://arxiv.org/abs/2302.06590).
    arXiv:2302.06590. One task; Copilot users finished 55.8% faster.

[^7]:
    Paradis, E., et al. (2025).
    [How much does AI impact development speed? An enterprise-based randomized controlled trial](https://arxiv.org/abs/2410.12944).
    _ICSE 2025 SEIP_. 96 Google engineers; about 21% faster, with a wide confidence interval.

[^8]:
    Stuart, T. (2026).
    [When Faster Code Starts to Break the Delivery System](https://www.harness.io/blog/when-faster-code-starts-to-break-the-delivery-system).
    Harness blog. A vendor post citing Harness's own 2026 State of DevOps Modernization report.

[^9]:
    METR (2025).
    [Measuring the Impact of Early-2025 AI on Experienced Open-Source Developer Productivity](https://metr.org/blog/2025-07-10-early-2025-ai-experienced-os-dev-study/).
    arXiv:2507.09089. 16 developers were 19% slower with AI, expected to be 24% faster and believed afterwards
    they had been 20% faster.

[^10]: GitHub. [Spec Kit](https://github.com/github/spec-kit). Toolkit for spec-driven development.

[^11]: Kiro. [Specs](https://kiro.dev/docs/specs/). Kiro documentation.

[^12]:
    Fission AI. [OpenSpec](https://github.com/Fission-AI/OpenSpec). Spec-driven development for AI coding
    assistants.

[^13]:
    Model Context Protocol.
    [What is the Model Context Protocol (MCP)?](https://modelcontextprotocol.io/docs/getting-started/intro).
    MCP documentation.

[^14]:
    Torvalds, L.
    [Reply on the Linux kernel mailing list](https://lore.kernel.org/lkml/CAHk-=whTs09_ozN+e09GU68N1wPP56MUzDjrg9rnKxQUa0A_4Q@mail.gmail.com/).
    LKML.

[^15]:
    Amodei, D. with Kamath, N. (2026).
    [People by WTF: The AI Tsunami Is Here (transcript)](https://singjupost.com/people-by-wtf-w-dario-amodei-the-ai-tsunami-is-here-transcript/).
    People by WTF podcast, February 2026.

[^16]:
    Shen, J. H. and Tamkin, A. (2026).
    [How AI assistance impacts the formation of coding skills](https://www.anthropic.com/research/AI-assistance-coding-skills).
    Anthropic.

[^17]:
    Newport, C. (2026).
    [On AI Coding and Its Discontents](https://calnewport.com/on-ai-coding-and-its-discontents/). Study Hacks.
    The quoted words are from an unnamed engineer's note that Newport quotes.

[^18]:
    Osmonbekov, M. (2026).
    [Shopify CEO says employees' 'slop grenades' are making more work for everyone else](https://fortune.com/2026/09/17/shopify-tobias-lutke-ai-slop-grenades/).
    _Fortune_. From The Knowledge Project podcast, September 2026.
