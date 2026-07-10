# Framework Rules — Cash Office Rebuild

These rules are coding law. No PR passes code-reviewer unless every applicable rule is satisfied.
A waiver requires a FINP2P Jira comment on the ticket and an inline comment in the file.

---

## 1. File Organization

| Artifact | Location | Extension |
|---|---|---|
| Test suites | tests/suites/<feature>/ | .robot |
| Keyword libraries | tests/resources/keywords/ | .resource |
| Locator definitions | tests/resources/locators/ | .yaml |
| Variable definitions | tests/resources/variables/ | .yaml |
| Python helper scripts | scripts/ | .py |
| Generated reports | reports/ | (auto-generated, git-ignored) |
| Handoff files | handoff/{pending,inprogress,done}/ | .md |

One feature = one subfolder under tests/suites/.
Never place suite files in the root of tests/ or tests/suites/.

---

## 2. Naming Conventions

### Suite Files
- Pattern: `<feature>_<scope>.robot`
- Scope values: `smoke`, `regression`, `sanity`
- Example: `cash_up_smoke.robot`, `safe_management_regression.robot`
- All lowercase, underscores only, no spaces, no hyphens.

### Resource Files
- Pattern: `<feature>_keywords.resource`
- Shared utilities file: `common.resource` only — no other shared files
- Example: `safe_management_keywords.resource`

### Keywords
- Title Case with spaces: `Open Cash Up Session`, `Verify Safe Balance`, `Submit End Of Day`
- Do not prefix keywords with the feature name inside a feature resource (it is redundant).
- Keywords in common.resource are called without a prefix; they describe a general action.
- Do not create two keywords that do the same thing under different names.

### Locator Keys (YAML)
- snake_case: `cash_up_start_btn`, `safe_drop_amount_field`, `user_role_dropdown`
- Group by page or section as the top-level YAML key, then list elements underneath.
- Use descriptive names — the key must say what the element is, not where it sits in the DOM.

### Variables
- UPPER_CASE in .yaml files: `BASE_URL`, `DEFAULT_TIMEOUT`, `OPENING_AMOUNT`
- Suite-local variables: `${my_var}` lowercase with underscores

---

## 3. Import Rules

Every .robot suite imports resources through that feature's keyword file only.
The feature keyword file imports common.resource internally.
Suites must not import common.resource directly.

**Correct (in cash_up_smoke.robot):**
```robot
*** Settings ***
Resource    ../../resources/keywords/cash_up_keywords.resource
Variables   ../../resources/variables/common_variables.yaml
```

**Correct (in cash_up_keywords.resource — this is the right place to import common):**
```robot
*** Settings ***
Resource    common.resource
Variables   ../locators/cash_up_locators.yaml
Library     Browser
```

**Violation (suite imports common.resource directly):**
```robot
*** Settings ***
Resource    ../../resources/keywords/common.resource    # VIOLATION
```

---

## 4. Locator Rules

- All locators must live in the feature's YAML file under tests/resources/locators/.
- No locator string (XPath, CSS selector, id=, text=, role=) may appear in a .robot or .resource file.
- Locator YAML is loaded via the Variables setting at the top of the feature .resource file.
- Use XPath as the primary locator strategy.
- CSS is allowed only when XPath produces an unstable or unreadable selector.
- Prefer `data-testid` attributes. Prefer ARIA roles second. Use positional XPath only as last resort.
- Positional XPath (e.g. `//div[3]/span[2]`) requires a comment in the YAML explaining why it is stable.

**Correct (in cash_up_keywords.resource):**
```robot
*** Settings ***
Variables    ../locators/cash_up_locators.yaml

*** Keywords ***
Click Start Cash Up
    Click    ${CASH_UP_START_BTN}
```

**Correct (in cash_up_locators.yaml):**
```yaml
CASH_UP_START_BTN: xpath=//button[@data-testid='start-cashup']
CASH_UP_AMOUNT_FIELD: xpath=//input[@name='openingAmount']
CASH_UP_SUBMIT_BTN: xpath=//button[@data-testid='submit-cashup']
```

**Violation (locator inline in keyword):**
```robot
Click    xpath=//button[@data-testid='start-cashup']    # VIOLATION
```

---

## 5. Assertion Rules

- Never replace `Should Be Equal` with `Should Contain` to make a failing test pass.
- Never add `Run Keyword And Continue On Failure` to hide a real failure.
- Never skip a test with `Skip` or `Skip If` without a Jira reference in the comment.
- Never use `Run Keyword And Ignore Error` unless the error is genuinely expected and documented.
- All monetary assertions must use exact equality: `Should Be Equal As Numbers`.
- All status assertions must use exact string match: `Should Be Equal    ${status}    Approved`.

**Waiver format (required in file if weakening is approved by the team):**
```robot
# WAIVER FINP2P-42: UI shows partial amount pending backend fix — revert post-release
Should Contain    ${displayed_amount}    ${expected_partial}
```

---

## 6. Keyword Scope Rules

| Scope | File | Rule |
|---|---|---|
| Feature-specific | <feature>_keywords.resource | Only called from that feature's suites |
| Shared utility | common.resource | Navigation, login/logout, date/format helpers only — no feature logic |
| Setup / teardown | Inside the suite *** Keywords *** block | Named Suite Setup, Suite Teardown, Test Setup, or Test Teardown |

A keyword used only by one feature must live in that feature's .resource file.
A keyword used by two or more features moves to common.resource.
Never put feature-specific assertions or domain logic in common.resource.

---

## 7. State Isolation Rules

- Every test case must be fully independent. No test may rely on state left by a previous test.
- Suite Setup handles browser launch and login. Suite Teardown handles logout and browser close.
- Test Setup resets any preconditions the test requires (navigate to correct page, clear prior data).
- Test Teardown cancels or completes any transaction the test opened (cash-up session, safe drop form).
- Tests must not share a browser context unless a shared-context fixture is documented in the handoff file.
- Never chain test cases using `depends_on` patterns or ordering assumptions.

---

## 8. Sleep and Wait Rules

- `Sleep` is banned. The pre-commit hook will reject any .robot or .resource file containing it.
- Use `Wait For Elements State    ${locator}    visible    timeout=${DEFAULT_TIMEOUT}` instead.
- Use `Wait Until Keyword Succeeds` for retry loops on flaky conditions.
- All timeout values come from common_variables.yaml — never hardcode `10s` or `30s` inline.
- If a timing issue is discovered, add it to automation_gotchas.md before implementing a wait.

---

## 9. Data Rules

- No test may hardcode a branch ID, user ID, employee ID, or financial amount as a literal value.
- All test data values come from tests/resources/variables/test_data.yaml or from scripts/db_helper.py.
- Read-only DB queries are permitted in test setup via db_helper.py.
- Write queries against the test database require explicit approval recorded in a handoff file.
- Do not store record IDs in committed files — load them dynamically at test setup time.
