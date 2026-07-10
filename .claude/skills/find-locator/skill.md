---
name: find-locator
description: Interactive locator discovery for a missing or broken element locator in the Cash Office app
trigger_phrases:
  - /find-locator
  - element not found
  - locator missing
  - locator broken
  - selector not working
tools:
  - Read
  - Write
  - Edit
  - Grep
---

When invoked, ask the user three questions: (1) which feature (cash_up, safe_management, user_management),
(2) which page or screen within that feature, and (3) describe the element (label text, button text,
field name, or visual description).

Create a handoff file in handoff/pending/ with type 'data' describing the element to locate.
Invoke locator-inspector with that handoff as context.

Before writing the YAML entry, confirm the discovered locator with the user.
Never write a locator that has not been verified against the live PPE application at
https://ppe-cash-office.lotuss.com/.

After confirmation, add the locator to tests/resources/locators/<feature>_locators.yaml
using snake_case key naming and XPath as the primary locator strategy.
