---
name: automation-gotchas
description: Surface known timing and state issues from automation_gotchas.md for a given feature
trigger_phrases:
  - /automation-gotchas
  - known issues
  - timing pitfalls
  - gotchas for
tools:
  - Read
  - Edit
---

When invoked, ask the user which feature they are working on (F01 cash-up, F02 safe management,
F03 user management, or General).

Read automation_gotchas.md and display all entries for that feature section, including:
  - Status (Open / Resolved)
  - Symptom
  - Workaround (if documented)
  - Jira reference (if present)

If the user describes a new gotcha during the session, guide them to add it to the correct
feature section using the entry format defined at the top of automation_gotchas.md.

Never invent gotchas that are not already documented or described by the user.
Never mark a gotcha as Resolved without the user's explicit confirmation and a date.
