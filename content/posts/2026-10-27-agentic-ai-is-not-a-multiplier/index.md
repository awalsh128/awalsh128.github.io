---
title: Agentic AI Is Not Just a Productivity Multiplier
tags:
  - Agentic AI
  - Article
summary: "Planning and setting expectations for using agentic AI."
---

I think [agentic AI](https://en.wikipedia.org/wiki/AI_agent) is the future of engineering, and it has real
advantages, although it is not some magical tool you can use out of the gate.

AI tools are already used at work by most developers. The problem is **not adoption but how it is planned**,
and what to measure once you do start using it.

**Plan on what you can measure about agentic AI, task by task, not on a fixed multiplier**.

- Measured gains run from about zero to about 26% in the better-designed studies, which mostly cover earlier
  tools (e.g. chat and code completion assistants) and not agents. Self-reported gains run higher but are the
  least reliable.
- Cases of AI-led staff cuts show leaders measuring output and missing quality.
- Two further risks are plausible but unproven: hidden costs from skipping effortful work, and erosion of
  original thinking.

So adopt the tools, set expectations by kind of work, measure quality and stability, and test the risks
instead of assuming them.

From personal experience working in codebases I have seen drastically different developer productivity based
on investment in:

- Pre-existing [technical debt](https://en.wikipedia.org/wiki/Technical_debt) which makes code harder to
  reason about for conditional branches at runtime and statically. Possibly with hard to locate bugs.
- Comprehension debt where understanding of the codebase is either scattered across developers or a complete
  unknown due to employees no longer at the company or agentic AI code without understanding what was
  generated.
- Agentic AI configurations that are not tuned to the workflows of developers from how to handle code to the
  business domain it operates in. This is an ever changing landscape as models get better and skills are less
  useful or even a hindrance to performance.

These differences are part of why I would not plan on one number. Section 3 comes back to comprehension debt.

## 1. Measured gains vary too widely for one number

Leaders are often handed one planning number: a productivity multiplier. It treats an hour of engineering as
worth the same whether it goes to [boilerplate](https://en.wikipedia.org/wiki/Boilerplate_code) or to
diagnosing a failure nobody has seen before. I don't think the evidence supports that.

| Study                                                                                                                  | Finding                                                                                                                                                                                                                                                                                                                                      | Main limit                                                                                                              |
| ---------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------- |
| Customer support, 5,179 agents, staggered rollout[^1]                                                                  | 14% more issues resolved per hour, 34% for novices, minimal for the most experienced                                                                                                                                                                                                                                                         | Not randomized; about five months of follow-up                                                                          |
| Developers, three field experiments, 4,867 people[^2]                                                                  | 26% more [pull requests](https://en.wikipedia.org/wiki/Distributed_version_control#Pull_requests), larger for less experienced developers, with a [standard error](https://en.wikipedia.org/wiki/Standard_error) of about 10 points; 19% unweighted, not [statistically significant](https://en.wikipedia.org/wiki/Statistical_significance) | Measures activity, not quality                                                                                          |
| Experienced open-source developers, [randomized trials](https://en.wikipedia.org/wiki/Randomized_controlled_trial)[^3] | 2025: tasks took 19% longer ([interval](https://en.wikipedia.org/wiki/Confidence_interval) 2% to 39%). 2026 follow-up: inconclusive                                                                                                                                                                                                          | 16 developers in 2025; self-reported time; [METR](https://en.wikipedia.org/wiki/METR) calls the 2025 result out of date |
| 25,000 Danish workers, 11 exposed occupations[^4]                                                                      | No detectable effect on earnings or hours two years on, ruling out effects above 2%                                                                                                                                                                                                                                                          | Measures pay, not output                                                                                                |
| About 5,000 professionals, survey[^5]                                                                                  | About 90% use AI at work. Adoption is associated with higher individual effectiveness, code quality and throughput, and with higher delivery instability                                                                                                                                                                                     | Self-reported; [observational](https://en.wikipedia.org/wiki/Observational_study)                                       |

Self-reported gains run higher. METR's 2026 survey of 349 technical workers found a median self-reported gain
in the value of work of 1.4 to 2x. METR doubts the size, partly because developers in its 2025 trial believed
they were about 20% faster when they were slower[^3]. If you plan on a self-reported number, you are planning
on the weakest evidence available. The expectation also changes behavior.
[DORA](https://en.wikipedia.org/wiki/DevOps_Research_and_Assessment)'s interviews report that perceived
capacity gains have already invited higher output expectations in some organizations, with demands and
resources otherwise unchanged[^5].

## 2. AI-led staff cuts show output measured and quality missed

People often cite reversed AI layoffs as proof that replacing people with AI fails. I think that overreads
them. Each case documents a decision and a reversal, and none isolates the cause. What they do show is a
measurement gap.

| Case                                                                                    | What was measured or claimed                                                                                                                                       | What followed                                                                                                                                                                                | Main limit                                                                  |
| --------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------ | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------- |
| [Klarna](https://en.wikipedia.org/wiki/Klarna), 2024                                    | AI assistant handled two-thirds of chats, equal to 700 agents, with a satisfaction score on par with humans and resolution time cut from 11 minutes to under 2[^6] | The CEO said the emphasis on cost had lowered quality, and the company began hiring human agents again[^7], while remaining AI-first[^8]                                                     | Company-reported figures                                                    |
| [Commonwealth Bank of Australia](https://en.wikipedia.org/wiki/Commonwealth_Bank), 2025 | The bank said its voice bot cut call volumes by about 2,000 a week, and cut 45 roles[^9]                                                                           | The union said volumes were rising. The bank reversed on 21 August, about three weeks after announcing the cuts, saying its assessment had missed relevant business considerations[^9] [^10] | Union and legal pressure were involved                                      |
| Meta, 2026                                                                              | Code changes to internal platforms up 220% year on year, against 36% for changes reaching users; major incidents up 40%[^11]                                       | A cut of about 10% went ahead and a second wave was cancelled. The CEO said agents had not advanced as quickly as expected[^11]                                                              | Internal posts, unaudited; Reuters could not establish why the plan changed |

Forecasts and surveys point the same way but are weaker. [Gartner](https://en.wikipedia.org/wiki/Gartner)
predicts that half of companies that attributed cuts to AI will rehire by 2027, yet its own survey found only
20% of customer service leaders had cut staff because of AI[^12].
[Forrester](https://en.wikipedia.org/wiki/Forrester_Research) forecasts that half of AI-attributed layoffs
will be quietly reversed, often offshore or at lower pay[^13]. Careerminds is a vendor survey with no stated
sampling method[^14].

My claim here is narrow. Decisions that assumed a uniform gain were made without measuring quality, stability
and knowledge loss. The cases do not show that replacement always fails, or that lost understanding caused the
reversals.

## 3. Two further risks are plausible but unproven

These two risks are the ones that worry me most. Both are reasonable, and neither has been tested directly.

**Hidden cost of skipping understanding.** I suspect the stuck phase is where working on a hard problem turns
into understanding. If so, code produced without that phase can work and leave no one who knows why. That is a
kind of comprehension debt, and it shows up in an incident no prompt anticipated. The evidence is thin. DORA
associates AI adoption with higher delivery instability, but its authors attribute that mainly to systems and
processes that have not adapted (e.g. platforms, small batches and
[version control](https://en.wikipedia.org/wiki/Version_control)), and not to lost understanding[^5].

**Erosion of original thinking.** The loss I find most striking is losing the tolerance for not yet knowing,
which the poet [Keats](https://en.wikipedia.org/wiki/John_Keats) called
[negative capability](https://en.wikipedia.org/wiki/Negative_capability)[^15]. Heavy reliance may weaken it. A
survey of 319 online-recruited knowledge workers linked higher confidence in AI to less self-reported critical
thinking, but the study reports correlations between self-reported measures and did not measure skill[^16].
DORA found no association between adoption and developers' self-reported
[need for cognition](https://en.wikipedia.org/wiki/Need_for_cognition), sense of meaningful work or ownership
of their code[^5]. A [preregistered](<https://en.wikipedia.org/wiki/Preregistration_(science)>) experiment
with 293 non-professional writers found that AI story ideas made stories rated more creative but more similar
to one another[^17]. That is one short task, and it says nothing directly about engineering.

Testing these claims takes measures of skill and a controlled comparison. Self-report is not enough.

## 4. What to do

Adopt the tools, with expectations based on measured, task-specific effects.

- **Match expectations to the kind of work.** Routine, well-understood tasks are where large gains are most
  plausible. Core systems and unfamiliar problems need time to understand.
- **Measure quality and stability next to output.** Track change fail rate, rework rate, failed deployment
  recovery time, time to diagnose unfamiliar failures, and onboarding time. DORA's delivery measures are
  established for delivery performance[^5]. Reading them as signals of understanding is a hypothesis.
- **Test the unproven risks with a controlled comparison.** Pick teams or components at random and set
  expectations for them: protect time to attempt a problem before consulting an agent, use agents to challenge
  solutions as well as write them, and review whether authors can explain important changes. Stagger the
  rollout and keep a two to three quarter baseline. Use rework rate and time to diagnose as primary outcomes,
  with throughput as a guardrail, and take the data from system records. Fix the decision rule in advance, and
  add periodic unassisted exercises (e.g. diagnosing a past incident without AI) to test skill itself.
- **Be realistic about power.** The developer experiments had a standard error of about 10 points with 4,867
  people[^2]. A 100-engineer organization facing similar noise would see a standard error on the order of 70
  points on activity counts. That is a rough scaling and not a
  [power calculation](<https://en.wikipedia.org/wiki/Power_(statistics)>). Weigh results as evidence, pool
  them across organizations where possible, and keep them out of individual performance reviews.

## Conclusion

Agentic AI is the future of engineering, and its gains are real. I would plan for it as a measurable but
uneven gain, not a fixed multiplier. Invest in the tools, and plan that investment like a high-priority
deliverable, because all the work done afterward gains from it. Set expectations by kind of work, and measure
what output metrics miss, including whether understanding is being preserved. The first question I would test
is whether skipping the effortful work erodes that understanding.

## References

<!-- prettier-ignore-start -->
> [!NOTE]
> Sources are as of October 2026. Some could only be read through a syndicated copy, an earlier version or in
> part, and the references say where. Several are news coverage, company-reported figures or come from firms
> with commercial interests. Claims marked as hypotheses or untested are worded that way on purpose.
<!-- prettier-ignore-end -->

[^1]:
    Brynjolfsson, E., Li, D. and Raymond, L. R. (2025).
    [Generative AI at Work](https://www.nber.org/papers/w31161). _Quarterly Journal of Economics_, 140(2),
    889-942, [doi:10.1093/qje/qjae044](https://doi.org/10.1093/qje/qjae044). The November 2023 working-paper
    version was read; the published version was not.

[^2]:
    Cui, K. Z., Demirer, M., Jaffe, S., Musolff, L., Peng, S. and Salz, T. (2025).
    [The Effects of Generative AI on High-Skilled Work: Evidence from Three Field Experiments with Software Developers](https://economics.mit.edu/sites/default/files/inline-files/draft_copilot_experiments.pdf).
    Working paper, February 2025 draft, read in full.

[^3]:
    METR.
    [Measuring the Impact of Early-2025 AI on Experienced Open-Source Developer Productivity](https://metr.org/blog/2025-07-10-early-2025-ai-experienced-os-dev-study/)
    (July 2025);
    [We are Changing our Developer Productivity Experiment Design](https://metr.org/blog/2026-02-24-uplift-update/)
    (February 2026); and
    [Measuring the Self-Reported Impact of Early-2026 AI on Technical Worker Productivity](https://metr.org/blog/2026-05-11-ai-usage-survey/)
    (May 2026). All three read in full.

[^4]:
    Humlum, A. and Vestergaard, E. (2026).
    [Still Waters, Rapid Currents: Early Labor Market Transformation under Generative AI](https://www.nber.org/papers/w33777),
    [NBER](https://en.wikipedia.org/wiki/National_Bureau_of_Economic_Research) Working Paper 33777, previously
    circulated as _Large Language Models, Small Labor Market Effects_. The March 2026 version was read through
    [RFBerlin](https://www.rfberlin.com/wp-content/uploads/2026/03/26078.pdf), with the authors'
    [Brookings summary](https://www.brookings.edu/articles/still-waters-rapid-currents-early-labor-market-transformation-under-generative-ai/).

[^5]:
    DORA, Google (2025). _State of AI-assisted Software Development Report_.
    [Report PDF](https://services.google.com/fh/files/misc/2025_state_of_ai_assisted_software_development.pdf),
    read in large part. Cross-sectional survey of nearly 5,000 professionals, June to July 2025, with
    self-reported outcomes. The report describes its estimates as comparisons, not causal effects.

[^6]:
    Klarna (27 February 2024). _Klarna AI assistant handles two-thirds of customer service chats in its first
    month_. Press release issued with OpenAI, read in full through a
    [syndicated copy](https://www.vktr.com/the-wire/klarna-ai-assistant-handles-two-thirds-of-customer-service-chats-in-its-first-month/)
    of the
    [PR Newswire original](https://www.prnewswire.com/news-releases/klarna-ai-assistant-handles-two-thirds-of-customer-service-chats-in-its-first-month-302072740.html).
    Company-reported figures.

[^7]:
    Entrepreneur (May 2025).
    [Klarna Is Hiring Customer Service Agents After AI Couldn't Cut It on Calls, According to the Company's CEO](https://www.entrepreneur.com/business-news/klarna-ceo-reverses-course-by-hiring-more-humans-not-ai/491396).
    Reports the CEO's comments to Bloomberg.

[^8]:
    Fortune (9 May 2025).
    [As Klarna flips from AI-first to hiring people again, a new landmark survey reveals most AI projects fail to deliver](https://www.fortune.com/2025/05/09/klarna-ai-humans-return-on-investment).
    Includes Klarna's statement that it remains AI-first.

[^9]:
    Bloomberg, via Staffing Industry Analysts (26 August 2025).
    [Australia's biggest bank reverses plan to replace jobs with AI](https://www.staffingindustry.com/news/global-daily-news/australias-biggest-bank-reverses-plan-to-replace-jobs-with-ai).
    Includes the union's account of call volumes.

[^10]:
    Inner East Review (22 August 2025).
    [Major bank apologises, reverses AI job replacement plan after 'error'](https://www.innereastreview.com.au/story/9046323).
    Reports the bank's statement on its initial assessment, dated 21 August. The cuts were announced in late
    July, per
    [iTnews](https://www.itnews.com.au/news/cba-to-keep-roles-it-had-reviewed-after-installing-ai-bot-619751).

[^11]:
    Reuters, Katie Paul (26 August 2026). _Mark Zuckerberg had a bold plan to replace Meta staff with AI.
    Here's how it imploded._ Read in full as syndicated by
    [Devdiscourse](https://www.devdiscourse.com/article/international/3968118-special-report-mark-zuckerberg-had-a-bold-plan-to-replace-meta-staff-with-ai-heres-how-it-imploded).
    Original at
    [Reuters](https://www.reuters.com/investigations/mark-zuckerberg-had-bold-plan-replace-meta-staff-with-ai-heres-how-it-imploded-2026-08-26/),
    which could not be opened.

[^12]:
    Gartner (2 February 2026).
    [Gartner Predicts Half of Companies That Cut Customer Service Staff Due to AI Will Rehire by 2027](https://www.gartner.com/en/newsroom/press-releases/2026-02-03-gartner-predicts-half-of-companies-that-cut-customer-service-staff-due-to-ai-will-rehire-by-2027).
    Press release, read in full. A forecast, and a survey of 321 service leaders.

[^13]:
    Forrester (12 November 2025).
    [Predictions 2026: The Workforce Muddles Through Ambient Disruption](https://www.forrester.com/blogs/future-of-work-predictions-2026-whats-coming-for-work-and-the-workforce).
    Blog summary read in full; the underlying client report is not public. A forecast.

[^14]:
    Careerminds (19 February 2026).
    [AI-led layoffs: What HR leaders wish they knew before making job cuts](https://careerminds.com/blog/cost-of-ai-layoffs).
    Survey of 600 HR professionals, read in full. A vendor source.

[^15]:
    Keats, John. Letter to George and Tom Keats, December 1817, in _The Letters of John Keats_, ed. H. E.
    Rollins (Cambridge University Press, 1958), vol. 1, p. 193. See
    [Britton, Keats Letters Project](https://keatslettersproject.com/correspondence/allthevicesofapoet/).

[^16]:
    Lee, H.-P., Sarkar, A., Tankelevitch, L., Drosos, I., Rintel, S., Banks, R. and Wilson, N. (2025). _The
    Impact of Generative AI on Critical Thinking: Self-Reported Reductions in Cognitive Effort and Confidence
    Effects From a Survey of Knowledge Workers_.
    [CHI](https://en.wikipedia.org/wiki/Conference_on_Human_Factors_in_Computing_Systems) '25.
    [doi:10.1145/3706598.3713778](https://doi.org/10.1145/3706598.3713778). Read in full through an
    [author-hosted copy](https://advait.org/files/lee_2025_ai_critical_thinking_survey.pdf).

[^17]:
    Doshi, A. R. and Hauser, O. P. (2024).
    [Generative AI enhances individual creativity but reduces the collective diversity of novel content](https://pmc.ncbi.nlm.nih.gov/articles/PMC11244532).
    _Science Advances_, 10(28), eadn5290. Preregistered online experiment with 293 writers and 600 evaluators.
    Methods checked through extracts of the paper and its
    [data repository](https://datadryad.org/dataset/doi%3A10.5061/dryad.qfttdz0pm); effect sizes from the
    [University of Exeter release](https://news.exeter.ac.uk/?p=13749). The full paper could not be opened.
