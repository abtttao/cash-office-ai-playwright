*** Settings ***
# Central import hub for Master Data feature.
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
Resource   ../keywords/pages/master_data/co_remaining_balance_page.resource

# Common variables (BASE_URL, PAGE_LOAD_TIMEOUT, BROWSER, etc.)
Variables  ../variables/common_variables.yaml

# Navigation locators (shared sidebar)
Variables  ../locators/paid_out/co_nav_locators.yaml

# Login locators
Variables  ../locators/login_locators.yaml

# Master Data page locators
Variables  ../locators/master_data/co_remaining_balance_locators.yaml

# Test data
Variables  ../variables/test_data.yaml
