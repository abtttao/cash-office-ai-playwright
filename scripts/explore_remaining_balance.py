"""
Exploratory script: navigate to Remaining Balance New form, fill fields,
discover real locators, take screenshots. Does NOT submit the form.
"""
import os, sys, time
from pathlib import Path
from dotenv import load_dotenv

load_dotenv(Path(__file__).parent.parent / ".env")

USER  = os.getenv("CASH_ADMIN_USER", "")
PASS  = os.getenv("CASH_ADMIN_PASS", "")
BASE  = "https://ppe-cash-office.lotuss.com"
RB    = f"{BASE}/data-management/remainingbalance/list"

SS_DIR = Path(__file__).parent.parent / "reports" / "explore"
SS_DIR.mkdir(parents=True, exist_ok=True)

from playwright.sync_api import sync_playwright

def ss(page, name):
    p = SS_DIR / f"{name}.png"
    page.screenshot(path=str(p), full_page=False)
    print(f"  [screenshot] {p.name}")

def fill_combobox(page, label_text, value):
    """Generic: click combobox next to a label, type, pick first match."""
    # Try label-adjacent input
    try:
        loc = page.get_by_label(label_text, exact=False)
        loc.click()
        loc.fill(value)
        time.sleep(0.8)
        # pick first dropdown option
        opt = page.locator("li[role='option']").first
        if opt.is_visible():
            opt.click()
            print(f"  [fill] {label_text!r} = {value!r} (via label, option click)")
            return
    except Exception:
        pass
    # Fallback: look for placeholder
    try:
        loc = page.locator(f"input[placeholder*='{label_text}']")
        loc.click(); loc.fill(value)
        time.sleep(0.8)
        opt = page.locator("li[role='option']").first
        if opt.is_visible():
            opt.click()
            print(f"  [fill] {label_text!r} = {value!r} (via placeholder)")
            return
    except Exception:
        pass
    print(f"  [WARN] could not fill {label_text!r} — needs /find-locator")

def main():
    with sync_playwright() as pw:
        browser = pw.chromium.launch(headless=False, slow_mo=400)
        ctx = browser.new_context(viewport={"width": 1440, "height": 900})
        page = ctx.new_page()

        # ── 1. Login ──────────────────────────────────────────────────────
        print("[1] Navigating to app...")
        page.goto(BASE)
        page.wait_for_selector("input[type='text']", timeout=30000)
        page.fill("input[type='text']", USER)
        page.click("button[type='submit']")
        page.wait_for_selector("input[type='password']", timeout=15000)
        page.fill("input[type='password']", PASS)
        page.click("button[type='submit']")
        # Wait for SPA to load
        page.wait_for_url(f"{BASE}/**", timeout=30000)
        page.wait_for_timeout(3000)
        ss(page, "01_home")
        print(f"  [ok] logged in — {page.url}")

        # ── 2. Navigate to Remaining Balance list ─────────────────────────
        print("[2] Go to Remaining Balance list...")
        page.goto(RB)
        page.wait_for_load_state("networkidle", timeout=20000)
        page.wait_for_timeout(1500)
        ss(page, "02_rb_list")
        print(f"  [ok] {page.url}")

        # Inspect New button candidates
        print("  [inspect] New button candidates:")
        for sel in ["button:has-text('New')", "a:has-text('New')",
                    "[data-testid='btn-new']", "button.btn-new"]:
            els = page.locator(sel).all()
            if els:
                for el in els:
                    print(f"    found: {sel!r} — tag={el.evaluate('e=>e.tagName')} "
                          f"text={el.inner_text()!r}")

        # ── 3. Click New ──────────────────────────────────────────────────
        print("[3] Clicking New button...")
        try:
            page.locator("button:has-text('New')").first.click()
        except Exception:
            page.locator("a:has-text('New')").first.click()
        page.wait_for_timeout(2000)
        ss(page, "03_new_form_open")
        print(f"  [ok] form opened — {page.url}")

        # ── 4. Inspect all inputs in form ─────────────────────────────────
        print("[4] Form inputs found:")
        inputs = page.locator("input, select, textarea").all()
        for el in inputs:
            try:
                tag  = el.evaluate("e=>e.tagName")
                pid  = el.get_attribute("id") or ""
                pname= el.get_attribute("name") or ""
                phdr = el.get_attribute("placeholder") or ""
                ptype= el.get_attribute("type") or ""
                label = ""
                try:
                    if pid:
                        label = page.locator(f"label[for='{pid}']").inner_text(timeout=500)
                except Exception:
                    pass
                print(f"    {tag} id={pid!r} name={pname!r} type={ptype!r} "
                      f"placeholder={phdr!r} label={label!r}")
            except Exception:
                pass

        # ── 5. Fill Supplier Site ─────────────────────────────────────────
        print("[5] Fill Supplier Site = WF-MAHACHAI ...")
        fill_combobox(page, "Supplier Site", "WF-MAHACHAI")
        ss(page, "04_supplier_site")

        # ── 6. Fill Store Number ──────────────────────────────────────────
        print("[6] Fill Store Number = P01 ...")
        fill_combobox(page, "Store Number", "P01")
        ss(page, "05_store_number")

        # ── 7. Fill Cost Center ───────────────────────────────────────────
        print("[7] Fill Cost Center = 10052 ...")
        fill_combobox(page, "Cost Center", "10052")
        ss(page, "06_cost_center")

        # ── 8. Fill Store Type ────────────────────────────────────────────
        print("[8] Fill Store Type = HYPERMARKET ...")
        fill_combobox(page, "Store Type", "HYPERMARKET")
        ss(page, "07_store_type")

        # ── 9. Effective Date (+30 days) ──────────────────────────────────
        import datetime
        future = (datetime.date.today() + datetime.timedelta(days=30)).strftime("%d/%m/%Y")
        print(f"[9] Fill Effective Date = {future} ...")
        # try common date input patterns
        for sel in ["input[placeholder*='Date']", "input[placeholder*='date']",
                    "input[name*='date']", "input[name*='Date']",
                    "input[type='date']"]:
            els = page.locator(sel).all()
            if els:
                try:
                    els[0].fill(future)
                    print(f"  [fill] Effective Date = {future!r} via {sel!r}")
                    break
                except Exception:
                    pass
        else:
            # try by label
            fill_combobox(page, "Effective Date", future)
        ss(page, "08_effective_date")

        # ── 10. Fixed Float ───────────────────────────────────────────────
        print("[10] Fill Fixed Float = 1000000.13 ...")
        for sel in ["input[placeholder*='Float']", "input[placeholder*='float']",
                    "input[name*='float']", "input[name*='Float']",
                    "input[placeholder*='Amount']"]:
            els = page.locator(sel).all()
            if els:
                try:
                    els[0].triple_click()
                    els[0].fill("1000000.13")
                    print(f"  [fill] Fixed Float via {sel!r}")
                    break
                except Exception:
                    pass
        else:
            fill_combobox(page, "Fixed Float", "1000000.13")
        ss(page, "09_fixed_float")

        # ── 11. Final screenshot (form filled, not saved) ─────────────────
        page.wait_for_timeout(1000)
        ss(page, "10_form_filled_final")
        print("[done] Form filled. NOT saving. Browser stays open 15s for inspection.")
        print(f"  Screenshots saved to: {SS_DIR}")

        # Keep browser open so user can see
        page.wait_for_timeout(15000)
        browser.close()

if __name__ == "__main__":
    main()
