*** Settings ***
# Central import hub for Reimbursement feature.
# Suite files import this resource to get all keywords, variables, and locators in scope.

Library    Browser
Library    String
Library    Collections
Library    BuiltIn

# Shared utilities
Resource   ../keywords/common/cpwebcommon.resource

# Navigation
Resource   ../keywords/navigation/co_nav_page.resource

# Page-level keywords
Resource   ../keywords/pages/reimbursement/co_reimbursement_page.resource

# Common variables (BASE_URL, PAGE_LOAD_TIMEOUT, BROWSER, etc.)
Variables  ../variables/common_variables.yaml

# Locators
Variables  ../locators/paid_out/co_nav_locators.yaml
Variables  ../locators/reimbursement/co_reimbursement_locators.yaml

# Login locators (needed for post-login verification)
Variables  ../locators/login_locators.yaml
