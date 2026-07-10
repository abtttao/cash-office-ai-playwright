"""
jira_reporter.py — file bug reports and post test result comments to Jira FINP2P.

Usage (filing a bug):
    python scripts/jira_reporter.py file-bug \
        --summary "Safe drop form: amount field not validated" \
        --description "..." \
        --steps "1. Navigate to Safe Management..." \
        --expected "Validation error shown" \
        --actual "Form submits with empty amount" \
        --log-url "reports/log.html"

Usage (posting a run comment):
    python scripts/jira_reporter.py post-comment \
        --issue FINP2P-41 \
        --body "Regression run: 12 passed, 0 failed (2026-06-20)"

Usage (listing recent issues):
    python scripts/jira_reporter.py list-issues --max 10

Credentials are loaded from .env. Never hardcode credentials in this file.
SSL: uses JIRA_CA_BUNDLE from .env (corporate CA pem exported by export_certs.py).
"""
import argparse
import os
import sys
from pathlib import Path

import requests
from requests.auth import HTTPBasicAuth
from dotenv import load_dotenv

_ROOT = Path(__file__).parent.parent
load_dotenv(dotenv_path=_ROOT / ".env")

JIRA_BASE   = os.environ.get("JIRA_BASE_URL", "https://lotusretails.atlassian.net")
PROJECT_KEY = os.environ.get("JIRA_PROJECT_KEY", "FINP2P")
API_TOKEN   = os.environ.get("JIRA_API_TOKEN", "")
USER_EMAIL  = os.environ.get("JIRA_USER_EMAIL", "")
_CA_BUNDLE  = str(_ROOT / os.environ.get("JIRA_CA_BUNDLE", "scripts/corporate_ca.pem"))

_AUTH    = HTTPBasicAuth(USER_EMAIL, API_TOKEN)
_HEADERS = {"Accept": "application/json", "Content-Type": "application/json"}


def _api(method: str, path: str, **kwargs):
    url = f"{JIRA_BASE}/rest/api/3/{path.lstrip('/')}"
    resp = requests.request(method, url, auth=_AUTH, headers=_HEADERS,
                            verify=_CA_BUNDLE, timeout=20, **kwargs)
    resp.raise_for_status()
    return resp.json() if resp.content else {}


def list_issues(max_results: int = 10) -> list:
    data = _api("GET", "search/jql",
                **{"params": {"jql": f"project={PROJECT_KEY} ORDER BY created DESC",
                              "maxResults": max_results,
                              "fields": "summary,status,issuetype,assignee"}})
    issues = data.get("issues", [])
    for iss in issues:
        key      = iss["key"]
        summ     = iss["fields"]["summary"][:65]
        status   = iss["fields"]["status"]["name"]
        itype    = iss["fields"]["issuetype"]["name"]
        assignee = (iss["fields"].get("assignee") or {}).get("displayName", "Unassigned")
        print(f"  {key:<14} [{itype:<10}] {status:<15} {assignee:<22} — {summ}")
    return issues


def file_bug(summary: str, description: str, steps: str,
             expected: str, actual: str, log_url: str) -> str:
    body = {
        "fields": {
            "project":   {"key": PROJECT_KEY},
            "summary":   summary,
            "issuetype": {"name": "Bug"},
            "description": {
                "type": "doc", "version": 1,
                "content": [
                    {"type": "paragraph", "content": [{"type": "text", "text": description}]},
                    {"type": "paragraph", "content": [{"type": "text", "text": f"Steps to Reproduce:\n{steps}"}]},
                    {"type": "paragraph", "content": [{"type": "text", "text": f"Expected: {expected}"}]},
                    {"type": "paragraph", "content": [{"type": "text", "text": f"Actual:   {actual}"}]},
                    {"type": "paragraph", "content": [{"type": "text", "text": "Environment: PPE — https://ppe-cash-office.lotuss.com/"}]},
                    {"type": "paragraph", "content": [{"type": "text", "text": f"Robot log: {log_url}"}]},
                ],
            },
            "labels": ["automated-test", "regression"],
        }
    }
    result = _api("POST", "issue", json=body)
    key = result["key"]
    print(f"Filed: {JIRA_BASE}/browse/{key}")
    return key


def post_comment(issue_key: str, body_text: str) -> None:
    payload = {
        "body": {
            "type": "doc", "version": 1,
            "content": [{"type": "paragraph",
                         "content": [{"type": "text", "text": body_text}]}],
        }
    }
    _api("POST", f"issue/{issue_key}/comment", json=payload)
    print(f"Comment posted to {JIRA_BASE}/browse/{issue_key}")


def main():
    parser = argparse.ArgumentParser(description="Jira reporter for Cash Office Rebuild")
    sub = parser.add_subparsers(dest="command", required=True)

    li = sub.add_parser("list-issues", help="List recent FINP2P issues")
    li.add_argument("--max", type=int, default=10)

    bug = sub.add_parser("file-bug", help="File a new Bug issue")
    bug.add_argument("--summary",     required=True)
    bug.add_argument("--description", required=True)
    bug.add_argument("--steps",       required=True)
    bug.add_argument("--expected",    required=True)
    bug.add_argument("--actual",      required=True)
    bug.add_argument("--log-url",     default="reports/log.html")

    comment = sub.add_parser("post-comment", help="Post a comment to an existing issue")
    comment.add_argument("--issue", required=True)
    comment.add_argument("--body",  required=True)

    args = parser.parse_args()

    if not API_TOKEN or not USER_EMAIL:
        print("ERROR: JIRA_API_TOKEN and JIRA_USER_EMAIL must be set in .env")
        sys.exit(1)

    if args.command == "list-issues":
        print(f"\nLatest {args.max} issues in {PROJECT_KEY}:\n")
        list_issues(args.max)

    elif args.command == "file-bug":
        print(f"\nAbout to file a Bug in {PROJECT_KEY}:")
        print(f"  Summary: {args.summary}")
        confirm = input("Confirm? [y/N] ").strip().lower()
        if confirm != "y":
            print("Aborted.")
            sys.exit(0)
        file_bug(args.summary, args.description, args.steps,
                 args.expected, args.actual, args.log_url)

    elif args.command == "post-comment":
        print(f"\nAbout to post comment to {args.issue}:")
        print(f"  Body: {args.body[:120]}")
        confirm = input("Confirm? [y/N] ").strip().lower()
        if confirm != "y":
            print("Aborted.")
            sys.exit(0)
        post_comment(args.issue, args.body)


if __name__ == "__main__":
    main()
