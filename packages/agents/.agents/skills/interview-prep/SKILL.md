---
name: interview-prep
description: "Prep the user for a recruiter screen, hiring-manager, or technical interview for a job application: likely questions with short answers, skills/gap table, stories, and questions to ask."
---

# Interview Prep

Build a one-page reference doc the user keeps open during a call about a job application.

## 1. Identify the application and the stage

- Application: match it to a folder in `~/workspace/personal/portfolio/applications/` (or the user's configured applications directory). If unclear which one, ask.
- Stage: one of `recruiter`, `hiring-manager`, `technical`. If not stated, infer it from who the call is with; if still unclear, ask one question.

## 2. Gather the material (before creating the doc)

In the portfolio repo, check the current branch and pull latest cleanly, following the repo's own rules.

Read from the application folder:
- `job-description.md` (requirements, level, years asked for)
- `gap-report.md` (strong / adjacent / gap per requirement, and how to address gaps)
- `resume.yml` (the tailored claims and exact employment dates)
- any earlier `prep-*.md` (what was learned in previous rounds: company name, pay range, team, what the manager cares about)

If the repo is not reachable, say so clearly and ask the user to provide the files. Do not build from memory.

## 3. Rules for every answer

- No fabrication. Every claim traces to `evidence/log.md`, `src/data/`, the tailored resume, or something the user directly confirmed.
- Verify all employment dates and years of experience against `resume.yml`. Never invent dates or conflate specialized years with total years in tech.
- Only use stories the user has confirmed. Drop anything they did not recognize (check gap-report notes).
- Gaps: name them directly, then say what carries over. Do not paper over them.
- Do not blend two projects' or clients' work into one story without saying so.
- Things only the user can decide (salary number, why they are looking, notice period, work authorization, contract vs full-time): never invent an answer. Put them in a "Decide before the call" checklist.
- Writing in the user's voice: short sentences, plain words, no em dashes, cut filler "just".

## 4. Create the doc

Title: `<Stage> Prep: <Role> (<Company or "via recruiter">)`.

Sections, in order:

1. **Decide before the call**: checklist of the decisions above that are still open.
2. **Quick facts**: table of relevant years, total years in tech, current role, location/time zone, certifications, main stack (all verified from `resume.yml`).
3. **What they will likely ask**: question in bold, then a short answer in a blockquote, in the user's voice.
4. **Skills checklist**: table of requirement | Fit (Strong / Yes / Some / **Gap**) | answer. Cover every requirement from the posting; pull gaps from `gap-report.md`.
5. **Stories to tell**: numbered, 30 seconds each for a recruiter, longer for other stages.
6. **Questions to ask**: checklists grouped by theme.
7. **After the call**: what to write down and send back.

### Adjust by stage

**Recruiter** (not an engineer)
- Their questions: background in under a minute, why looking, what you want next, salary, years of experience, level fit, remote/location, start date, other interviews, work authorization, contract vs full-time, permission to submit.
- Keep technical answers to one or two lines.
- Your questions: company name, employment type, pay range and level, remote/travel, benefits, why the role is open, team size and manager, on-call, which skills are must-haves, interview steps and timeline, what the manager cares about. Protect yourself: "check with me before submitting my resume anywhere", direct client or another agency, when to expect to hear back.

**Hiring manager**
- Their questions: scope of recent work, how you prioritize, working with developers, handling incidents, a disagreement you handled, why this company.
- Stories get more detail: situation, what you did, result with numbers.
- Your questions: biggest problems in the first 90 days, how success is measured, team structure, on-call and incident process, tech debt, deploy frequency, how decisions get made.

**Technical**
- Likely topics from the posting: design questions (CI/CD pipeline design, IaC structure, multi-environment layout, secrets, networking), troubleshooting scenarios, and the gap tools.
- For each gap tool: what it is, the closest thing the user has done, and how they would ramp up. Clearly label it as approach, not direct experience.
- Include a root-cause-analysis story only if one is confirmed in the evidence; otherwise add a checklist item asking the user to prepare one.
- Your questions: current stack and pain points, how infrastructure changes are reviewed and deployed, monitoring and alerting setup, what a typical week looks like.

## 5. Save a pointer in the repo

Write `applications/<folder>/prep-<stage>.md` with the doc reference, the date, and open items. Commit only after the user approves.

## 6. After the call

When the user reports back (company name, pay range, next steps, what was asked), add it to `prep-<stage>.md`. If the company name is new, offer to rename the application folder and update the gap report.
