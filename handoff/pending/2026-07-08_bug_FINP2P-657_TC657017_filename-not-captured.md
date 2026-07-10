## Pipeline Status: PENDING

- Agent: bug-reporter
- Feature: N/A (master data)
- Jira: FINP2P-657
- Blocked on: None

## Confirmed Failure

- Test: TC_657_017: Downloaded log filename matches "imported_failed_<timestamp>.txt"
- Suite: tests/suites/master_data/remaining_balance_import_error_log.robot (line 458)
- Run date: 2026-07-08 (Run #3)
- Status: FAIL

## First Error Line (verbatim)

Keyword '_Assert Download Filename Captured' failed after retrying 10 times. The last error was: Download filename not yet captured by JS interceptor — retrying

## Full Failure Chain (verbatim from output.xml)

The keyword '_Assert Download Filename Captured' retried 10 times, each time receiving:
  Download filename not yet captured by JS interceptor — retrying

Final robot error:
  Keyword '_Assert Download Filename Captured' failed after retrying 10 times. The last error was: Download filename not yet captured by JS interceptor — retrying

## Context

TC_657_017 verifies that clicking "Download Log" triggers a browser download whose
filename matches the pattern "imported_failed_<timestamp>.txt". The test uses a JS
interceptor (window.__dlFilename) injected via Evaluate JavaScript to capture the
blob download URL / filename. The interceptor did not capture a filename within the
retry window (10 retries). This may indicate:
- The download is triggered outside the intercepted event path
- The blob URL is generated asynchronously after the interceptor is evaluated
- The file is downloaded as a redirect or via a different mechanism than a blob URL

TC_657_016 (download a .txt file successfully) PASSED in the same run, confirming the
download itself works. Only the filename capture failed.

## Instructions for Bug Reporter

File a Jira bug under FINP2P-657 with:
- Summary: TC_657_017 — JS filename interceptor does not capture download filename for "Download Log"
- Description: Include the full failure chain above
- Priority: Medium (TC_657_016 confirms the download works; only filename assertion fails)
- Label: automation-failure