# Operating model

- **O-1** Builders keep going through milestones until done, blocked or out of usage. They do
  not pause to ask what is next.
- **O-2** The merge gate is automatic and author-side: CI green, plus a fresh-context reviewer
  subagent with no blocking findings, plus screenshots for design PRs. The reviewer gets only
  the spec sections and the PR diff, never the author's reasoning or chat history. The author
  fixes and re-reviews in a loop, then merges.
- **O-3** Cross-tool review is an async audit of merged PRs, filed as GitHub issues. It never
  blocks a merge.
- **O-4** Builders never ask the owner to relay a message to another builder. They file an
  issue labelled `cross-tool` and carry on with unblocked work.
- **O-5** `STATE.md` is updated at every milestone.
- **O-6** Reports keep "merged" and "verified live on a machine" separate.
