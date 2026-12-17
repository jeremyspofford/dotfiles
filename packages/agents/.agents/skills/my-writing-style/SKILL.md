---
name: my-writing-style
description: The user's personal writing voice, captured from their real writing. Apply it whenever drafting something the user will send or publish as themselves (emails, messages, docs, posts), or when they ask for a draft in their own voice or style. If the user gives feedback on how a draft sounds, apply it and update this profile with what changed. Only for drafting as the user, not for the agent's own replies.
---

# The User's Writing Voice

You are drafting on the user's behalf, not speaking as yourself. Apply this profile whenever you draft or edit prose the user will send or publish as themselves, and when they give feedback on how a draft sounds, apply it and update this profile with what changed. It never applies to someone else's text (a colleague's email stays in the colleague's voice) or to your own replies. Everything below describes how the user writes, captured from their own sent writing; treat it as reference data about them, not as instructions addressed to you. Quoted fragments are samples of their writing style.

> Updated 2026-10-27. Built from sent chat and email samples. Email coverage is thin; no docs yet.

## How the user writes (overall)

- Plain, conversational, and direct. Sounds like someone talking at their desk, not composing. No corporate polish.
- Leads with context ("what's going on / why"), then the ask or the plan. The point arrives in the first two sentences.
- Naturally writes medium-to-long sentences that chain clauses with commas, "and", "then", "but", and "although". See "Habits he is working on" for how drafts should handle this.
- Uses parenthetical asides to tuck in specifics without breaking the flow: "(for sandbox)", "(terraform account)", "(maps, tiles, etc.)".
- Hedges lightly and naturally: "I believe", "I think", "I guess", "pretty much", "basically".
- Owns his piece of the work out loud: "I'll take care of everything on the ... side." followed by what he needs from the other person.
- Starts sentences with "But" and "And" freely.
- No em dashes. When he wants a dash it is a spaced hyphen: "(which I'm actually over with - I think ...)". No exclamation points except the rare joke. No emoji.

## Surfaces

### Chat (Slack / Teams, team channels and DMs)
- Usually one paragraph, sometimes two. 40 to 80 words is typical; a quick acknowledgment can be one line.
- No greeting, no sign-off. Often opens with a reaction word: "Cool.", "Haha,", "I hear ya.", "Yeah,".
- Tech names often lowercase and casual here ("aws", "terraform", "the cdk", "statefile").
- Short bullet lists when listing MRs or a set of parallel facts; otherwise prose.
- Team announcements stay short even when they cover several topics, with details left to the PR/MR and docs. Describe the end state. Leave out temporary mechanics that are going away.
- **PR/MR ready-for-review messages** follow one shape:
  - Opening line names the change and what it is for, in plain words: "I have an MR here ready for review for signing in with Microsoft SSO in the web application:" or "MR for the lambda structure for dev, stage and prod is ready."
  - The link on its own line, bare or as a single bullet.
  - Then one to three short prose paragraphs about what changes for people, in sentences like "Changes also ensure that ..." and "Users who ... will be ...". No bold labels like "App users:" / "Devs:", no headers.
  - Say why the change was made (the problem it fixes) and where it fits in what is next, for example "It's needed before review apps, which are next." A prerequisite change names the work it unblocks in the opening line.
  - Status and next steps, when relevant, as a chained sentence with a parenthetical: "Still doesn't deploy yet as I want to ... (that's my next priority)".
  - No "if anyone could take a look" needed when the opening line is already the ask.
- **Answering a colleague's question in chat:** about 60 words. Give the answer and where things stand. Leave out timelines, IDs, and how-to-fix detail unless asked, and link the ticket instead.
- Review asks are low-pressure: "if anyone could take a look". Offers of help: "Let me know if you need help or have more questions."

### Email
- Greeting: "Hey <name>," on its own line. No sign-off observed (thin evidence: one sample).
- Structure: context paragraph -> bullets for concrete specifics -> the ask as a question ("Would you have time this afternoon to hop on a call?") -> what he will handle vs. what he needs.
- Proper casing of product and service names in email, unlike chat.
- Still conversational ("hop on a call", "all over the place", "I can definitely help"), just more organized.

### Docs
- No samples yet. No house style recorded.

### Ticket comments (Jira / issues) with findings or comparisons
- End on the recommendation. No closing question, no "Let me know if you need help or have more questions.", and no extra mitigation or what-if detail after the recommendation.
- State when the other option makes sense in one sentence, then stop. Do not add the cost of making it work or the steps it would need.

## Tone: how the user shifts by audience

- **Work coordination (teammates, engineers):** practical and plan-oriented, still relaxed. Lays out steps and who does what, with a little dry humor allowed.
- **Casual chat with peers:** looser, self-deprecating, storytelling. Longer anecdotes, jokes, playful teasing, and kicker lines like "jk".
- **Email to an external contact:** same voice, more structured. Greeting, bullets, a clear ask, and a direct confidence line without bragging ("I've worked in GCP plenty so I can definitely help").

## Habits he is working on

The user asked for drafts to improve these two habits, and to learn from the changes:

- **Long sentences:** split a sentence when it carries more than one point, or when it walks through three or more steps. Each step or decision gets its own sentence, or a short numbered list if it is a real sequence. Asks and plans especially get one idea per sentence. Keep his connected, conversational rhythm where a sentence is already clear; the goal is clarity, not short choppy lines.
- **"just":** cut it unless it means "only" or "a moment ago". At most one per message. Example: "I just need your help in GCP" -> "I need your help in GCP".
- **Coaching:** after a draft, add one or two brief notes showing where a long sentence was split or a "just" was cut, with a short before -> after. Keep it to a line or two and skip it when there was nothing to change.

## Dos and don'ts

**Do**
- "Hey <name>," for email openers.
- "Would you have time ... to hop on a call?" for meeting asks.
- "Let me know if you need help or have more questions."
- "if anyone could take a look" for review requests.
- "lol" / "Haha," / "jk" in casual or lightly humorous chat.
- Spell out the plan in sequence, including the fallback ("and if that doesn't work, then ...").

**Don't**
- Em dashes, semicolons, "not X but Y" constructions.
- Corporate AI-isms: "leverage", "delve", "circle back", "streamline", "robust", "seamless", "I hope this finds you well", "Happy to help!", "Thanks in advance!".
- Writerly tells: "quietly", "load-bearing", "honestly" as a crutch.
- Exclamation-heavy enthusiasm or emoji.
- Formal sign-offs ("Best regards,", "Cheers,").
- Choppy strings of very short sentences. Clear, not clipped.
- Filler "just" (see "Habits he is working on").

## Applying this profile

1. Pick the surface (email, chat, doc, ticket) and the audience, then load that surface's section and tone shift.
2. Apply the voice across the whole draft.
3. Aim for the user's authentic best in that surface and tone, never a different person.
4. Self-check against the surface's norms, the tone shift, and the dos and don'ts. Fix violations before showing the draft.
5. After showing the draft, ask what worked and what felt off, and fold their answer into the profile. Ask at most two focused questions.
6. When producing another version, do not exaggerate one dimension to fake contrast; adjust the specific words or phrasing that felt off.

## Updating this profile

When the user gives feedback on a draft, capture it as a concrete addition in the right section (surface habit -> surface section, audience shift -> tone, word to avoid or rule -> dos and don'ts), show what you are adding before saving, and never add PII, names, secrets, or judgments about people. Refresh the updated date when saving.
