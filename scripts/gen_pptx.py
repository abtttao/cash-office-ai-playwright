"""
gen_pptx.py — Generate the Cash Office Claude Setup Guide presentation.
Run: python scripts/gen_pptx.py
Output: reports/CashOffice_Claude_Setup_Guide.pptx
"""
from pptx import Presentation
from pptx.util import Inches, Pt, Emu
from pptx.dml.color import RGBColor
from pptx.enum.text import PP_ALIGN
from pptx.util import Inches, Pt
import os

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
W = Inches(10)
H = Inches(5.625)

# Palette
C_DARK    = RGBColor(0x06, 0x5A, 0x82)   # deep blue — dark slides
C_TEAL    = RGBColor(0x02, 0x80, 0x90)   # teal — step circles, headers
C_MINT    = RGBColor(0x02, 0xC3, 0x9A)   # mint — accent
C_LTBG    = RGBColor(0xF0, 0xF9, 0xFB)   # light teal bg
C_CARD    = RGBColor(0xFF, 0xFF, 0xFF)   # white cards
C_TEXT    = RGBColor(0x1E, 0x29, 0x3B)   # dark slate text
C_WHITE   = RGBColor(0xFF, 0xFF, 0xFF)
C_MUTED   = RGBColor(0x64, 0x74, 0x8B)   # muted grey
C_LTBLUE  = RGBColor(0xCA, 0xDC, 0xFC)   # ice blue — subtitle on dark


def rgb(r, g, b):
    return RGBColor(r, g, b)


def add_rect(slide, x, y, w, h, color, radius=None):
    shape = slide.shapes.add_shape(
        1 if radius is None else 5,  # MSO_SHAPE_TYPE RECTANGLE=1, ROUNDED_RECT=5
        Inches(x), Inches(y), Inches(w), Inches(h)
    )
    shape.fill.solid()
    shape.fill.fore_color.rgb = color
    shape.line.fill.background()
    return shape


def add_textbox(slide, x, y, w, h, text, size=14, bold=False, color=None,
                align=PP_ALIGN.LEFT, italic=False, wrap=True):
    txb = slide.shapes.add_textbox(Inches(x), Inches(y), Inches(w), Inches(h))
    tf = txb.text_frame
    tf.word_wrap = wrap
    p = tf.paragraphs[0]
    p.alignment = align
    run = p.add_run()
    run.text = text
    run.font.size = Pt(size)
    run.font.bold = bold
    run.font.italic = italic
    run.font.name = "Calibri"
    if color:
        run.font.color.rgb = color
    return txb


def add_multiline(slide, x, y, w, h, lines, size=13, color=None, bold=False, line_bold=None):
    """lines: list of str or (str, bold) tuples"""
    from pptx.util import Pt
    txb = slide.shapes.add_textbox(Inches(x), Inches(y), Inches(w), Inches(h))
    tf = txb.text_frame
    tf.word_wrap = True
    first = True
    for line in lines:
        if isinstance(line, tuple):
            text, lb = line
        else:
            text, lb = line, bold
        if first:
            p = tf.paragraphs[0]
            first = False
        else:
            p = tf.add_paragraph()
        p.alignment = PP_ALIGN.LEFT
        run = p.add_run()
        run.text = text
        run.font.size = Pt(size)
        run.font.bold = lb
        run.font.name = "Calibri"
        if color:
            run.font.color.rgb = color
    return txb


def add_circle_number(slide, cx, cy, r, number, bg_color=None, text_color=None):
    """Draw a circle at center (cx,cy) with radius r (all in inches) and a number label."""
    bg_color = bg_color or C_TEAL
    text_color = text_color or C_WHITE
    x = cx - r
    y = cy - r
    shape = slide.shapes.add_shape(
        9,  # MSO_AUTO_SHAPE_TYPE.OVAL = 9
        Inches(x), Inches(y), Inches(r * 2), Inches(r * 2)
    )
    shape.fill.solid()
    shape.fill.fore_color.rgb = bg_color
    shape.line.fill.background()
    tf = shape.text_frame
    tf.word_wrap = False
    p = tf.paragraphs[0]
    p.alignment = PP_ALIGN.CENTER
    run = p.add_run()
    run.text = str(number)
    run.font.size = Pt(22)
    run.font.bold = True
    run.font.name = "Calibri"
    run.font.color.rgb = text_color
    return shape


def dark_slide(prs, title_text, subtitle_text, step_label=None):
    slide = prs.slides.add_slide(prs.slide_layouts[6])  # blank
    # Full dark background
    bg = add_rect(slide, 0, 0, 10, 5.625, C_DARK)
    # Accent panel at bottom
    acc = add_rect(slide, 0, 4.8, 10, 0.825, C_TEAL)
    # Title
    add_textbox(slide, 0.6, 1.5, 8.8, 1.5, title_text, size=36, bold=True,
                color=C_WHITE, align=PP_ALIGN.CENTER)
    # Subtitle
    if subtitle_text:
        add_textbox(slide, 0.6, 3.0, 8.8, 0.8, subtitle_text, size=18,
                    color=C_LTBLUE, align=PP_ALIGN.CENTER)
    if step_label:
        add_textbox(slide, 0.6, 4.9, 8.8, 0.5, step_label, size=12,
                    color=C_WHITE, align=PP_ALIGN.CENTER)
    return slide


def content_slide(prs, step_num, title_text):
    slide = prs.slides.add_slide(prs.slide_layouts[6])  # blank
    slide.background.fill.solid()
    slide.background.fill.fore_color.rgb = C_LTBG
    # Step circle
    if step_num is not None:
        add_circle_number(slide, 0.55, 0.55, 0.42, step_num)
    # Title
    tx = Inches(1.15) if step_num else Inches(0.5)
    add_textbox(slide, 1.15 if step_num else 0.5, 0.18, 8.5, 0.65,
                title_text, size=24, bold=True, color=C_DARK)
    # Divider line — implemented as thin rectangle
    div = slide.shapes.add_shape(1, Inches(0.5), Inches(0.9), Inches(9.0), Inches(0.03))
    div.fill.solid()
    div.fill.fore_color.rgb = C_TEAL
    div.line.fill.background()
    return slide


def add_card(slide, x, y, w, h, title, bullets, title_color=None, icon=None):
    title_color = title_color or C_TEAL
    # Card background
    card = slide.shapes.add_shape(1, Inches(x), Inches(y), Inches(w), Inches(h))
    card.fill.solid()
    card.fill.fore_color.rgb = C_CARD
    card.line.color.rgb = rgb(0xCC, 0xE5, 0xEB)
    card.line.width = Pt(1)
    # Title
    add_textbox(slide, x + 0.15, y + 0.1, w - 0.3, 0.4, title,
                size=13, bold=True, color=title_color)
    # Bullets
    add_multiline(slide, x + 0.15, y + 0.5, w - 0.3, h - 0.6,
                  bullets, size=11, color=C_TEXT)


# ---------------------------------------------------------------------------
# Build presentation
# ---------------------------------------------------------------------------
prs = Presentation()
prs.slide_width = W
prs.slide_height = H

# ── Slide 1: Title ──────────────────────────────────────────────────────────
slide1 = dark_slide(prs,
    "Setting Up QA Automation\nwith Claude Code",
    "Cash Office Rebuild — PPE Environment",
    "anuwat.bunrueang@lotuss.com  |  15 June 2026")

# Decorative mint oval (bottom-right)
ov = slide1.shapes.add_shape(9, Inches(7.5), Inches(3.5), Inches(3.5), Inches(3.5))
ov.fill.solid()
ov.fill.fore_color.rgb = C_MINT
ov.fill.fore_color.theme_color  # no-op, just trigger
ov.fill.fore_color.brightness = 0
# Use transparency workaround: set low opacity via XML hack not available in python-pptx directly
# Instead use a lighter color for visual effect
ov.fill.fore_color.rgb = rgb(0x02, 0x80, 0x90)  # teal, slightly transparent feel
ov.line.fill.background()

# Small mint circle top-left for logo feel
ov2 = slide1.shapes.add_shape(9, Inches(0.2), Inches(0.2), Inches(0.8), Inches(0.8))
ov2.fill.solid()
ov2.fill.fore_color.rgb = C_MINT
ov2.line.fill.background()
add_textbox(slide1, 0.22, 0.28, 0.76, 0.45, "QA", size=18, bold=True,
            color=C_WHITE, align=PP_ALIGN.CENTER)

# ── Slide 2: Overview ───────────────────────────────────────────────────────
s2 = content_slide(prs, None, "What We'll Cover — 10 Steps to Running Tests")
steps_overview = [
    ("Step 1", "Provide the bootstrap prompt to Claude"),
    ("Step 2", "Answer Claude's setup questions"),
    ("Step 3", "Claude generates 30+ project files"),
    ("Step 4", "Find the correct Python path"),
    ("Step 5", "Install missing dependencies"),
    ("Step 6", "Connect Claude in Chrome extension"),
    ("Step 7", "Discover real login flow via Chrome"),
    ("Step 8", "Create .env file with test credentials"),
    ("Step 9", "Write and run the login test suite"),
    ("Step 10", "Verify home screen — 3/3 PASS"),
]
col1 = steps_overview[:5]
col2 = steps_overview[5:]
for i, (step, desc) in enumerate(col1):
    y = 1.1 + i * 0.87
    add_circle_number(s2, 0.8, y + 0.2, 0.28, step.split()[1], bg_color=C_TEAL)
    add_textbox(s2, 1.25, y + 0.02, 3.8, 0.5, f"{step}: {desc}", size=12, color=C_TEXT)

for i, (step, desc) in enumerate(col2):
    y = 1.1 + i * 0.87
    add_circle_number(s2, 5.7, y + 0.2, 0.28, step.split()[1], bg_color=C_DARK)
    add_textbox(s2, 6.15, y + 0.02, 3.5, 0.5, f"{step}: {desc}", size=12, color=C_TEXT)

# ── Slide 3: Step 1 — Bootstrap Prompt ─────────────────────────────────────
s3 = content_slide(prs, 1, "Provide the Bootstrap Prompt")
add_card(s3, 0.4, 1.05, 4.2, 2.0, "What to do",
    ["Open Claude Code in your project folder",
     "Paste the pipeline bootstrap template prompt",
     "Template contains [INPUT] fields — Claude asks you to fill them",
     "Claude reads all inputs before generating any files"])
add_card(s3, 4.75, 1.05, 4.8, 2.0, "The prompt asks Claude to create",
    ["CLAUDE.md — master instruction file",
     "FRAMEWORK_RULES.md — coding law (9 rules)",
     ".claude/agents/ — 6 specialized agent prompts",
     ".claude/skills/ — 8 slash command workflows",
     "handoff/ pipeline — pending → inprogress → done"])

# Code box for prompt snippet
code_bg = s3.shapes.add_shape(1, Inches(0.4), Inches(3.2), Inches(9.1), Inches(1.9))
code_bg.fill.solid()
code_bg.fill.fore_color.rgb = rgb(0x1E, 0x29, 0x3B)
code_bg.line.fill.background()
add_textbox(s3, 0.6, 3.25, 8.9, 1.7,
    'You are a senior QA automation architect. Your job is to bootstrap a\n'
    'production-grade automation pipeline for the following system:\n'
    '  System name: [INPUT]  |  App URL: [INPUT]  |  Framework: [INPUT]\n'
    '  Jira project: [INPUT] |  Roles: [INPUT]    |  Features: [INPUT]',
    size=10, color=C_WHITE)

# ── Slide 4: Step 2 — Answer Questions ─────────────────────────────────────
s4 = content_slide(prs, 2, "Answer Claude's Setup Questions")
qa_pairs = [
    ("Test framework?",    "Robot Framework + SeleniumLibrary"),
    ("App URL / type?",    "https://ppe-cash-office.lotuss.com/ — Internal web app (PPE)"),
    ("PM tool?",           "Jira  |  Project key: FINP2P"),
    ("User roles?",        "Admin, Manager, Cashier, Auditor"),
    ("Database access?",   "Yes — PostgreSQL (read-only queries via db_helper.py)"),
    ("Features in scope?", "F01 Cash-up  |  F02 Safe Management  |  F03 User Management"),
    ("Reporting format?",  "Excel TC tracker + HTML Robot report + Jira comment poster"),
]
for i, (q, a) in enumerate(qa_pairs):
    y = 1.05 + i * 0.63
    # Q bubble
    qbg = s4.shapes.add_shape(1, Inches(0.35), Inches(y), Inches(3.1), Inches(0.48))
    qbg.fill.solid()
    qbg.fill.fore_color.rgb = rgb(0xE0, 0xF2, 0xF7)
    qbg.line.fill.background()
    add_textbox(s4, 0.45, y + 0.04, 2.9, 0.4, q, size=11, bold=True, color=C_DARK)
    # Arrow
    add_textbox(s4, 3.5, y + 0.06, 0.3, 0.35, "→", size=14, bold=True, color=C_TEAL)
    # A
    add_textbox(s4, 3.85, y + 0.06, 5.7, 0.42, a, size=11, color=C_TEXT)

# ── Slide 5: Step 3 — Files Generated ──────────────────────────────────────
s5 = content_slide(prs, 3, "Claude Generates 30+ Project Files Automatically")
files_left = [
    ("CLAUDE.md", "Master instruction — agents, skills, handoff, stop rules"),
    ("FRAMEWORK_RULES.md", "Coding law — 9 strict rules for all .robot files"),
    ("automation_gotchas.md", "Known app quirks tracker — updated each session"),
    (".claude/agents/ (×6)", "tc-writer, locator-inspector, test-runner, code-reviewer…"),
    (".claude/skills/ (×8)", "/find-locator, /new-feature, /run-readiness, /tc-review…"),
]
files_right = [
    ("tests/suites/", "Smoke + regression stubs for each feature"),
    ("tests/resources/", "Keywords, locators YAML, variables YAML"),
    ("scripts/", "lint_framework, db_helper, jira_reporter, export_excel"),
    ("handoff/pending/", "First bootstrap checklist — tracks work across agents"),
    ("setup.ps1 / setup.sh", "One-command bootstrap for Windows and Linux/Mac"),
]
for i, (fname, desc) in enumerate(files_left):
    y = 1.1 + i * 0.88
    add_card(s5, 0.35, y, 4.55, 0.78, fname, [desc], title_color=C_TEAL)
for i, (fname, desc) in enumerate(files_right):
    y = 1.1 + i * 0.88
    add_card(s5, 5.05, y, 4.55, 0.78, fname, [desc], title_color=C_DARK)

# Stat box
stat = s5.shapes.add_shape(9, Inches(4.35), Inches(2.4), Inches(1.3), Inches(1.3))
stat.fill.solid()
stat.fill.fore_color.rgb = C_MINT
stat.line.fill.background()
add_textbox(s5, 4.38, 2.45, 1.24, 0.55, "30+", size=26, bold=True,
            color=C_WHITE, align=PP_ALIGN.CENTER)
add_textbox(s5, 4.3, 2.98, 1.4, 0.35, "files created", size=9,
            color=C_WHITE, align=PP_ALIGN.CENTER)

# ── Slide 6: Step 4 — Python Path ───────────────────────────────────────────
s6 = content_slide(prs, 4, "Find the Correct Python Path")
# Problem card
add_card(s6, 0.35, 1.1, 4.5, 1.5, "The Problem",
    ["Default `python` command → Microsoft Store stub (no packages)",
     "PowerShell reports: Python 3.13.1 but robotframework not found",
     "Need to point to the real Python installation with RF installed"])
# Solution card
add_card(s6, 5.1, 1.1, 4.5, 1.5, "The Solution",
    ["Run: where.exe python  (shows all Python executables)",
     "Identify path containing robotframework in site-packages",
     "Use full absolute path for all subsequent commands"])

# Path box
pb = s6.shapes.add_shape(1, Inches(0.35), Inches(2.85), Inches(9.25), Inches(1.7))
pb.fill.solid()
pb.fill.fore_color.rgb = rgb(0x1E, 0x29, 0x3B)
pb.line.fill.background()
add_textbox(s6, 0.55, 2.9, 9.0, 0.45,
    "Path found:", size=11, bold=True, color=C_MINT)
add_textbox(s6, 0.55, 3.3, 9.0, 0.5,
    r"C:\Users\TH15010814\OneDrive - Lotus's\Documents\automation_setup3\Python\python.exe",
    size=11, color=C_WHITE)
add_textbox(s6, 0.55, 3.75, 9.0, 0.4,
    r"Version: Python 3.13.1   |   Run all tests with:  python.exe -m robot ...",
    size=10, color=C_LTBLUE)

# ── Slide 7: Step 5 — Install Dependencies ──────────────────────────────────
s7 = content_slide(prs, 5, "Install Missing Dependencies")
pkgs = [
    ("robotframework 7.1.1", "Already installed", C_MINT),
    ("robotframework-seleniumlibrary 6.3.0", "Already installed", C_MINT),
    ("selenium 4.27.1", "Already installed", C_MINT),
    ("python-dotenv", "Installed by Claude", C_TEAL),
    ("webdriver-manager", "Installed by Claude", C_TEAL),
]
for i, (pkg, status, col) in enumerate(pkgs):
    y = 1.1 + i * 0.82
    dot = s7.shapes.add_shape(9, Inches(0.4), Inches(y + 0.15), Inches(0.28), Inches(0.28))
    dot.fill.solid()
    dot.fill.fore_color.rgb = col
    dot.line.fill.background()
    add_textbox(s7, 0.82, y + 0.08, 4.5, 0.35, pkg, size=13, bold=True, color=C_TEXT)
    add_textbox(s7, 0.82, y + 0.4, 4.5, 0.3, status, size=11, color=C_MUTED)

# Note card on right
note_bg = s7.shapes.add_shape(1, Inches(5.6), Inches(1.1), Inches(3.95), Inches(3.5))
note_bg.fill.solid()
note_bg.fill.fore_color.rgb = rgb(0xFF, 0xF3, 0xCD)
note_bg.line.color.rgb = rgb(0xFF, 0xC1, 0x07)
note_bg.line.width = Pt(1)
add_textbox(s7, 5.75, 1.2, 3.7, 0.4, "⚠  Note: rfbrowser init failed", size=12, bold=True, color=rgb(0x8B, 0x60, 0x00))
add_multiline(s7, 5.75, 1.65, 3.65, 2.8, [
    "Node.js 22.13.1 installed, but",
    "rfbrowser init requires ≥ 22.22.1",
    "",
    "Solution: Switch to SeleniumLibrary",
    "(already installed, stable, no Node dependency)",
    "",
    "ChromeDriver managed automatically",
    "via webdriver-manager package",
], size=11, color=rgb(0x8B, 0x60, 0x00))

# ── Slide 8: Step 6 — Claude in Chrome ──────────────────────────────────────
s8 = content_slide(prs, 6, "Connect Claude in Chrome Extension")
steps_chrome = [
    ("1", "Install", "Add 'Claude in Chrome' extension from the Chrome Web Store"),
    ("2", "Open", "Click the extension icon in the Chrome toolbar"),
    ("3", "Connect", "Click the Connect button in the extension popup"),
    ("4", "Verify", "Claude detects: Browser 1 — Windows (local)"),
    ("5", "Use", "Claude can now navigate, screenshot, and read page elements"),
]
for i, (num, action, detail) in enumerate(steps_chrome):
    y = 1.1 + i * 0.87
    add_circle_number(s8, 0.7, y + 0.25, 0.28, num, bg_color=C_TEAL)
    add_textbox(s8, 1.15, y + 0.06, 1.2, 0.36, action, size=13, bold=True, color=C_DARK)
    add_textbox(s8, 2.4, y + 0.06, 7.1, 0.5, detail, size=12, color=C_TEXT)

# Result banner
rb = s8.shapes.add_shape(1, Inches(0.35), Inches(5.0), Inches(9.3), Inches(0.45))
rb.fill.solid()
rb.fill.fore_color.rgb = C_TEAL
rb.line.fill.background()
add_textbox(s8, 0.5, 5.05, 9.0, 0.35,
    "Result: Claude gains live browser control — can inspect real DOM, take screenshots, and discover actual locators",
    size=11, color=C_WHITE, align=PP_ALIGN.CENTER)

# ── Slide 9: Step 7 — Discover Login Flow ────────────────────────────────────
s9 = content_slide(prs, 7, "Discover the Real Login Flow via Chrome")
# Discovery box
db_bg = s9.shapes.add_shape(1, Inches(0.35), Inches(1.1), Inches(9.3), Inches(0.65))
db_bg.fill.solid()
db_bg.fill.fore_color.rgb = rgb(0xFF, 0xED, 0xED)
db_bg.line.color.rgb = rgb(0xFF, 0x99, 0x99)
db_bg.line.width = Pt(1)
add_textbox(s9, 0.55, 1.15, 9.0, 0.55,
    "Discovery: Navigating to https://ppe-cash-office.lotuss.com/ immediately redirects to lotus-dev.onelogin.com — "
    "the app uses OneLogin SSO, NOT a direct login form.",
    size=11, color=rgb(0x7F, 0x00, 0x00))

# Two-step flow
flow_items = [
    ("Step 1", "Username Field", "css=input[type='text']", "Enter email address, click Continue"),
    ("Step 2", "Password Field", "css=input[type='password']", "Enter password, click Continue"),
    ("Post-login", "Lotus's Logo", "xpath=//img[@alt='Workflow']", "Confirms redirect to /home"),
]
for i, (step, label, locator, note) in enumerate(flow_items):
    x = 0.35 + i * 3.15
    card_bg = s9.shapes.add_shape(1, Inches(x), Inches(1.95), Inches(3.0), Inches(2.2))
    card_bg.fill.solid()
    card_bg.fill.fore_color.rgb = C_CARD
    card_bg.line.color.rgb = rgb(0xCC, 0xE5, 0xEB)
    card_bg.line.width = Pt(1)
    add_textbox(s9, x + 0.1, 2.0, 2.8, 0.38, step, size=11, bold=True, color=C_TEAL)
    add_textbox(s9, x + 0.1, 2.38, 2.8, 0.3, label, size=13, bold=True, color=C_DARK)
    # locator
    loc_bg = s9.shapes.add_shape(1, Inches(x + 0.1), Inches(2.72), Inches(2.8), Inches(0.42))
    loc_bg.fill.solid()
    loc_bg.fill.fore_color.rgb = rgb(0x1E, 0x29, 0x3B)
    loc_bg.line.fill.background()
    add_textbox(s9, x + 0.15, 2.74, 2.75, 0.38, locator, size=10, color=C_MINT)
    add_textbox(s9, x + 0.1, 3.2, 2.8, 0.8, note, size=10, color=C_MUTED)

add_textbox(s9, 0.35, 4.25, 9.3, 0.55,
    "All locators saved to: tests/resources/locators/login_locators.yaml — never hardcoded in test files",
    size=11, bold=True, color=C_DARK)
add_textbox(s9, 0.35, 4.78, 9.3, 0.45,
    "App architecture confirmed: React SPA, teal loading screen after SSO (3-8 sec), accordion sidebar navigation",
    size=10, color=C_MUTED)

# ── Slide 10: Step 8 — .env file ────────────────────────────────────────────
s10 = content_slide(prs, 8, "Create .env File with Test Credentials")
# Left: why
add_card(s10, 0.35, 1.1, 4.4, 2.2, "Why .env?",
    ["Robot Framework %{VAR} syntax reads OS environment variables",
     "Credentials must NOT be hardcoded in .robot or .resource files",
     "File is git-ignored — never committed to the repository",
     "env_loader.py runs load_dotenv() at Library import time"])

# Right: env content
env_bg = s10.shapes.add_shape(1, Inches(4.95), Inches(1.1), Inches(4.7), Inches(2.2))
env_bg.fill.solid()
env_bg.fill.fore_color.rgb = rgb(0x1E, 0x29, 0x3B)
env_bg.line.fill.background()
add_textbox(s10, 5.1, 1.15, 4.5, 0.35, "# .env (project root — never commit)", size=10, color=C_MUTED)
add_multiline(s10, 5.1, 1.5, 4.5, 1.75, [
    "CASH_ADMIN_USER=anuwat.bunrueang@lotuss.com",
    "CASH_ADMIN_PASS=<test password>",
    "CASH_MGR_USER=manager@lotuss.com",
    "CASH_CASHIER_USER=cashier@lotuss.com",
    "CASH_DB_HOST=your_postgres_host",
], size=10, color=C_WHITE)

# env_loader snippet
loader_bg = s10.shapes.add_shape(1, Inches(0.35), Inches(3.5), Inches(9.3), Inches(1.8))
loader_bg.fill.solid()
loader_bg.fill.fore_color.rgb = rgb(0x1E, 0x29, 0x3B)
loader_bg.line.fill.background()
add_textbox(s10, 0.55, 3.55, 9.0, 0.35, "# scripts/env_loader.py — imported as Library in each suite", size=10, color=C_MUTED)
add_multiline(s10, 0.55, 3.9, 9.0, 1.3, [
    "from dotenv import load_dotenv",
    "from pathlib import Path",
    "_project_root = Path(__file__).parent.parent",
    "load_dotenv(dotenv_path=_project_root / '.env', override=False)",
], size=11, color=C_WHITE)

# ── Slide 11: Step 9 — Write & Run Tests ────────────────────────────────────
s11 = content_slide(prs, 9, "Write and Run the Login Test Suite")
# Test cases
test_cases = [
    ("TC-01", "Login Page Is Reachable", "Navigate to app — confirm OneLogin form loads with username field"),
    ("TC-02", "Admin Can Log In Successfully", "Two-step SSO: username → Continue → password → Continue → verify /home"),
    ("TC-03", "Invalid Password Is Rejected", "Wrong password → stays on onelogin.com, never redirects to app"),
]
for i, (tc, name, desc) in enumerate(test_cases):
    y = 1.1 + i * 1.1
    tc_bg = s11.shapes.add_shape(1, Inches(0.35), Inches(y), Inches(9.3), Inches(0.95))
    tc_bg.fill.solid()
    tc_bg.fill.fore_color.rgb = C_CARD
    tc_bg.line.color.rgb = rgb(0xCC, 0xE5, 0xEB)
    tc_bg.line.width = Pt(1)
    badge = s11.shapes.add_shape(1, Inches(0.45), Inches(y + 0.25), Inches(0.9), Inches(0.38))
    badge.fill.solid()
    badge.fill.fore_color.rgb = C_TEAL
    badge.line.fill.background()
    add_textbox(s11, 0.47, y + 0.27, 0.86, 0.34, tc, size=10, bold=True, color=C_WHITE, align=PP_ALIGN.CENTER)
    add_textbox(s11, 1.5, y + 0.08, 7.8, 0.38, name, size=13, bold=True, color=C_DARK)
    add_textbox(s11, 1.5, y + 0.5, 7.8, 0.38, desc, size=11, color=C_TEXT)

# Run command
cmd_bg = s11.shapes.add_shape(1, Inches(0.35), Inches(4.4), Inches(9.3), Inches(0.75))
cmd_bg.fill.solid()
cmd_bg.fill.fore_color.rgb = rgb(0x1E, 0x29, 0x3B)
cmd_bg.line.fill.background()
add_textbox(s11, 0.55, 4.45, 9.0, 0.3, "Run command:", size=10, bold=True, color=C_MINT)
add_textbox(s11, 0.55, 4.73, 9.0, 0.35,
    r'python.exe -m robot --outputdir reports/ tests/suites/login/login_smoke.robot',
    size=11, color=C_WHITE)

# ── Slide 12: Step 10 — Results ─────────────────────────────────────────────
s12 = dark_slide(prs,
    "3/3 PASS",
    "Login test suite completed successfully on the first run after fixes",
    "View screenshots embedded in:  reports/log.html")

# Override title to be extra large
tf_shapes = [sh for sh in s12.shapes if sh.has_text_frame and "3/3" in sh.text_frame.text]
for sh in tf_shapes:
    for para in sh.text_frame.paragraphs:
        for run in para.runs:
            run.font.size = Pt(54)
            run.font.color.rgb = C_MINT

# Pass cards
results = [
    ("Login Page Is Reachable", "PASS", "OneLogin form visible, username and Continue button present"),
    ("Admin Can Log In Successfully", "PASS", "Redirected to /home as ITAdmin after two-step SSO"),
    ("Invalid Password Is Rejected", "PASS", "Stayed on onelogin.com — no redirect to app"),
]
for i, (name, verdict, detail) in enumerate(results):
    x = 0.35 + i * 3.2
    rc = s12.shapes.add_shape(1, Inches(x), Inches(3.3), Inches(3.05), Inches(1.3))
    rc.fill.solid()
    rc.fill.fore_color.rgb = rgb(0x0D, 0x3D, 0x5C)
    rc.line.color.rgb = C_MINT
    rc.line.width = Pt(1.5)
    add_textbox(s12, x + 0.1, 3.35, 2.85, 0.35, name, size=11, bold=True, color=C_WHITE)
    vbg = s12.shapes.add_shape(1, Inches(x + 0.1), Inches(3.72), Inches(0.75), Inches(0.28))
    vbg.fill.solid()
    vbg.fill.fore_color.rgb = C_MINT
    vbg.line.fill.background()
    add_textbox(s12, x + 0.12, 3.74, 0.71, 0.24, verdict, size=9, bold=True,
                color=rgb(0x1E, 0x29, 0x3B), align=PP_ALIGN.CENTER)
    add_textbox(s12, x + 0.1, 4.06, 2.85, 0.48, detail, size=9, color=C_LTBLUE)

# ── Slide 13: Key Discoveries ────────────────────────────────────────────────
s13 = content_slide(prs, None, "Key Discoveries from Live App Inspection")
discoveries = [
    ("OneLogin SSO", "App does NOT have its own login form — redirects to lotus-dev.onelogin.com immediately"),
    ("Two-step Login", "Username field → Continue button, then password field → Continue (separate DOM steps)"),
    ("Teal Loading Screen", "3-8 second teal animated screen after SSO — wait for Lotus's logo, NOT the 'Loading' text node"),
    ("SPA Architecture", "React single-page app — no full page reloads; always wait for DOM elements, not page loads"),
    ("Accordion Sidebar", "Two-click navigation: (1) click sidebar icon to expand, (2) click sub-link to navigate"),
    ("Real App Features", "Paid In (invoices, receipts), Paid Out (invoices), Master Data — NOT a cash register system"),
]
for i, (title, desc) in enumerate(discoveries):
    col = i % 2
    row = i // 2
    x = 0.35 + col * 4.85
    y = 1.1 + row * 1.45
    card_bg = s13.shapes.add_shape(1, Inches(x), Inches(y), Inches(4.6), Inches(1.25))
    card_bg.fill.solid()
    card_bg.fill.fore_color.rgb = C_CARD
    card_bg.line.color.rgb = rgb(0xCC, 0xE5, 0xEB)
    card_bg.line.width = Pt(1)
    add_textbox(s13, x + 0.15, y + 0.08, 4.3, 0.38, title, size=12, bold=True, color=C_TEAL)
    add_textbox(s13, x + 0.15, y + 0.48, 4.3, 0.68, desc, size=10, color=C_TEXT)

add_textbox(s13, 0.35, 5.3, 9.3, 0.25,
    "All discoveries recorded in automation_gotchas.md — consulted before writing any new keyword",
    size=10, color=C_MUTED, align=PP_ALIGN.CENTER)

# ── Slide 14: Project Structure ──────────────────────────────────────────────
s14 = content_slide(prs, None, "Project Structure Created")

# Left tree
tree_left = [
    ("tests/", True),
    ("  suites/login/login_smoke.robot", False),
    ("  resources/keywords/", True),
    ("    common.resource", False),
    ("    login_keywords.resource", False),
    ("  resources/locators/", True),
    ("    login_locators.yaml", False),
    ("  resources/variables/", True),
    ("    common_variables.yaml", False),
]
tree_right = [
    ("scripts/", True),
    ("  env_loader.py", False),
    ("  db_helper.py", False),
    ("  lint_framework.py", False),
    ("  jira_reporter.py", False),
    (".claude/agents/ (×6)", True),
    (".claude/skills/ (×8)", True),
    ("handoff/", True),
    ("  pending/ | inprogress/ | done/", False),
]

tree_bg_l = s14.shapes.add_shape(1, Inches(0.35), Inches(1.1), Inches(4.55), Inches(4.2))
tree_bg_l.fill.solid()
tree_bg_l.fill.fore_color.rgb = rgb(0x1E, 0x29, 0x3B)
tree_bg_l.line.fill.background()
add_multiline(s14, 0.5, 1.15, 4.3, 4.1,
    [(t, b) for t, b in tree_left],
    size=10, color=C_WHITE)

tree_bg_r = s14.shapes.add_shape(1, Inches(5.1), Inches(1.1), Inches(4.55), Inches(4.2))
tree_bg_r.fill.solid()
tree_bg_r.fill.fore_color.rgb = rgb(0x1E, 0x29, 0x3B)
tree_bg_r.line.fill.background()
add_multiline(s14, 5.25, 1.15, 4.3, 4.1,
    [(t, b) for t, b in tree_right],
    size=10, color=C_WHITE)

# Bold headers in tree — workaround: overlay second textboxes for bold items
for i, (t, bold) in enumerate(tree_left):
    if bold:
        add_textbox(s14, 0.5, 1.15 + i * 0.44, 4.3, 0.43, t, size=10, bold=True, color=C_MINT)
for i, (t, bold) in enumerate(tree_right):
    if bold:
        add_textbox(s14, 5.25, 1.15 + i * 0.44, 4.3, 0.43, t, size=10, bold=True, color=C_MINT)

# ── Slide 15: What's Next ────────────────────────────────────────────────────
s15 = content_slide(prs, None, "What's Next — Continue Feature Test Development")
next_items = [
    ("Use /find-locator skill",    "Inspect Paid In and Paid Out pages to discover real element locators"),
    ("Use /new-feature skill",     "Scaffold smoke + regression suite stubs for Paid In and Paid Out"),
    ("Write Paid In smoke tests",  "Cover: Manage Invoice list, Manage Receipt, Report page reachability"),
    ("Write Paid Out smoke tests", "Cover: Manage Invoice list, Pending Invoice list, Report page"),
    ("Fill automation_gotchas.md", "Document timing, dialogs, and state issues found in each feature"),
    ("Run /run-readiness gate",    "Pre-flight check before executing full regression — env, data, locators"),
]
for i, (action, detail) in enumerate(next_items):
    y = 1.1 + i * 0.73
    num_circle = s15.shapes.add_shape(9, Inches(0.55), Inches(y + 0.15), Inches(0.3), Inches(0.3))
    num_circle.fill.solid()
    num_circle.fill.fore_color.rgb = C_DARK
    num_circle.line.fill.background()
    add_textbox(s15, 0.57, y + 0.17, 0.26, 0.26, str(i+1), size=9, bold=True,
                color=C_WHITE, align=PP_ALIGN.CENTER)
    add_textbox(s15, 1.05, y + 0.04, 2.8, 0.35, action, size=12, bold=True, color=C_DARK)
    add_textbox(s15, 1.05, y + 0.38, 8.5, 0.32, detail, size=11, color=C_MUTED)

# ── Slide 16: Summary ────────────────────────────────────────────────────────
s16 = dark_slide(prs,
    "From Zero to Running Tests\nin One Session",
    "One bootstrap prompt → complete QA pipeline",
    "reports/log.html contains all step screenshots")

# Stats row
stats = [
    ("30+", "files generated"),
    ("6",   "specialized agents"),
    ("8",   "slash command skills"),
    ("3/3", "tests PASS"),
]
for i, (num, label) in enumerate(stats):
    x = 1.0 + i * 2.1
    sc = s16.shapes.add_shape(1, Inches(x), Inches(3.5), Inches(1.8), Inches(1.7))
    sc.fill.solid()
    sc.fill.fore_color.rgb = rgb(0x0D, 0x3D, 0x5C)
    sc.line.color.rgb = C_TEAL
    sc.line.width = Pt(1)
    add_textbox(s16, x, 3.55, 1.8, 0.85, num, size=32, bold=True,
                color=C_MINT, align=PP_ALIGN.CENTER)
    add_textbox(s16, x, 4.35, 1.8, 0.55, label, size=11,
                color=C_WHITE, align=PP_ALIGN.CENTER)

# ---------------------------------------------------------------------------
# Save
# ---------------------------------------------------------------------------
out_dir = r"C:\Users\TH15010814\OneDrive - Lotus's\Documents\Cash Office Rebuild\reports"
os.makedirs(out_dir, exist_ok=True)
out_path = os.path.join(out_dir, "CashOffice_Claude_Setup_Guide.pptx")
prs.save(out_path)
print(f"Saved: {out_path}")
