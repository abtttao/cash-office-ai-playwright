---
name: write-a-skill
description: Author a new skill file correctly with YAML front-matter and a clear body
trigger_phrases:
  - /write-a-skill
  - create skill
  - new skill
  - add skill
tools:
  - Write
  - Read
---

When invoked, ask the user four questions:
  1. What is the skill name (kebab-case, e.g. run-readiness)?
  2. What is it for — describe the use case in one sentence.
  3. What trigger phrases should invoke it?
  4. What should the skill do step-by-step, and what must it never do?

Read one existing skill file from .claude/skills/ as a formatting reference.

Write the new skill to .claude/skills/<name>/skill.md with:
  - YAML front-matter block: name, description, trigger_phrases (list), tools (list)
  - A clear body of 6-12 lines: when to ask clarifying questions, what to produce,
    what confirmation is required before writing files, and what the skill must never do.

After writing, show the user the file path and ask them to review the content before using it.
