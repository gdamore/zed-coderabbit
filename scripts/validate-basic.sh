#!/bin/bash

# CodeRabbit for Zed - Basic Validation Script
# This script performs basic validation without requiring WebAssembly compilation

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Test counters
TESTS_TOTAL=0
TESTS_PASSED=0
TESTS_FAILED=0

# Function to print colored output
print_test() {
    echo -e "${BLUE}[TEST]${NC} $1"
    ((TESTS_TOTAL++))
}

print_pass() {
    echo -e "${GREEN}[PASS]${NC} $1"
    ((TESTS_PASSED++))
}

print_fail() {
    echo -e "${RED}[FAIL]${NC} $1"
    ((TESTS_FAILED++))
}

print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

echo "🔍 CodeRabbit Zed Extension - Basic Validation"
echo "=============================================="

# Check if we're in the right directory
if [ ! -f "extension.toml" ]; then
    print_fail "Please run this script from the zed-code-rabbit directory"
    exit 1
fi

# Test 1: Required files exist
print_test "Checking required files"
required_files=("extension.toml" "Cargo.toml" "src/lib.rs" "README.md" "LICENSE")
all_files_exist=true

for file in "${required_files[@]}"; do
    if [ -f "$file" ]; then
        print_info "  ✓ $file"
    else
        print_info "  ✗ $file (missing)"
        all_files_exist=false
    fi
done

if [ "$all_files_exist" = true ]; then
    print_pass "All required files exist"
else
    print_fail "Some required files are missing"
fi

# Test 2: Extension manifest validation
print_test "Validating extension.toml"
manifest_valid=true

# Check required fields
required_fields=("id" "name" "version" "schema_version" "authors" "description")
for field in "${required_fields[@]}"; do
    if grep -q "^$field = " extension.toml; then
        print_info "  ✓ $field"
    else
        print_info "  ✗ $field (missing)"
        manifest_valid=false
    fi
done

# Check slash commands
required_commands=("coderabbit-review" "coderabbit-review-all" "coderabbit-auth" "coderabbit-config")
for cmd in "${required_commands[@]}"; do
    if grep -q "\[slash_commands\.$cmd\]" extension.toml; then
        print_info "  ✓ /$cmd"
    else
        print_info "  ✗ /$cmd (missing)"
        manifest_valid=false
    fi
done

if [ "$manifest_valid" = true ]; then
    print_pass "Extension manifest is valid"
else
    print_fail "Extension manifest has issues"
fi

# Test 3: Rust code syntax check
print_test "Checking Rust syntax"
if command -v rustc >/dev/null 2>&1; then
    if cargo check --quiet >/dev/null 2>&1; then
        print_pass "Rust code compiles without errors"
    else
        print_fail "Rust code has compilation errors"
        print_info "  Run 'cargo check' for details"
    fi
else
    print_fail "Rust compiler not found"
    print_info "  Install Rust: https://rustup.rs/"
fi

# Test 4: JSON configuration validation
print_test "Validating configuration files"
json_valid=true

if [ -f ".zed/coderabbit.json" ]; then
    if command -v python3 >/dev/null 2>&1; then
        if python3 -m json.tool .zed/coderabbit.json >/dev/null 2>&1; then
            print_info "  ✓ .zed/coderabbit.json"
        else
            print_info "  ✗ .zed/coderabbit.json (invalid JSON)"
            json_valid=false
        fi
    elif command -v jq >/dev/null 2>&1; then
        if jq empty .zed/coderabbit.json >/dev/null 2>&1; then
            print_info "  ✓ .zed/coderabbit.json"
        else
            print_info "  ✗ .zed/coderabbit.json (invalid JSON)"
            json_valid=false
        fi
    else
        print_info "  ? .zed/coderabbit.json (cannot validate - no JSON parser found)"
    fi
else
    print_info "  ? .zed/coderabbit.json (optional file not found)"
fi

if [ "$json_valid" = true ]; then
    print_pass "Configuration files are valid"
else
    print_fail "Configuration files have issues"
fi

# Test 5: Documentation completeness
print_test "Checking documentation"
doc_complete=true
required_sections=("Installation" "Usage" "Configuration" "Troubleshooting")

for section in "${required_sections[@]}"; do
    if grep -i "$section" README.md >/dev/null 2>&1; then
        print_info "  ✓ $section section"
    else
        print_info "  ✗ $section section (missing from README)"
        doc_complete=false
    fi
done

if [ "$doc_complete" = true ]; then
    print_pass "Documentation appears complete"
else
    print_fail "Documentation may be incomplete"
fi

# Test 6: Check for CodeRabbit CLI
print_test "Checking CodeRabbit CLI availability"
if command -v coderabbit >/dev/null 2>&1; then
    version=$(coderabbit --version 2>/dev/null || echo "version check failed")
    print_pass "CodeRabbit CLI available: $version"
else
    print_fail "CodeRabbit CLI not found"
    print_info "  Install: curl -fsSL https://cli.coderabbit.ai/install.sh | sh"
fi

# Test 7: Git repository check
print_test "Checking Git repository status"
if git rev-parse --git-dir >/dev/null 2>&1; then
    print_pass "Git repository detected"
else
    print_fail "Not in a Git repository"
    print_info "  Extension requires Git repository to function"
fi

# Test 8: Script permissions
print_test "Checking script permissions"
scripts_executable=true

for script in scripts/*.sh; do
    if [ -x "$script" ]; then
        print_info "  ✓ $script (executable)"
    else
        print_info "  ✗ $script (not executable)"
        scripts_executable=false
    fi
done

if [ "$scripts_executable" = true ]; then
    print_pass "All scripts are executable"
else
    print_fail "Some scripts are not executable"
    print_info "  Fix: chmod +x scripts/*.sh"
fi

# Test 9: Security check
print_test "Basic security check"
security_ok=true

# Check for potential secrets in source
if grep -r "api_key\|secret\|password\|token" src/ --include="*.rs" >/dev/null 2>&1; then
    print_fail "Potential secrets found in source code"
    security_ok=false
else
    print_pass "No obvious secrets found in source code"
fi

# Test 10: License check
print_test "Checking license"
if [ -f "LICENSE" ]; then
    if grep -q "MIT License" LICENSE; then
        print_pass "MIT License found"
    else
        print_info "License file exists but may not be MIT"
        print_pass "License file present"
    fi
else
    print_fail "LICENSE file missing"
fi

# Summary
echo
echo "============================================"
echo "📊 Validation Summary"
echo "============================================"
echo -e "Total tests: ${BLUE}$TESTS_TOTAL${NC}"
echo -e "Passed: ${GREEN}$TESTS_PASSED${NC}"
echo -e "Failed: ${RED}$TESTS_FAILED${NC}"

if [ $TESTS_FAILED -eq 0 ]; then
    echo -e "\n${GREEN}🎉 Basic validation passed!${NC}"
    echo
    print_info "Extension structure is valid and ready for development"
    echo
    echo -e "${BLUE}Next steps:${NC}"
    echo "1. Fix any WebAssembly build issues (see BUILD_TROUBLESHOOTING.md)"
    echo "2. Install as dev extension in Zed"
    echo "3. Test functionality with /coderabbit-review"
    echo "4. Report any issues on GitHub"

    exit 0
else
    echo -e "\n${RED}❌ Validation found issues${NC}"
    echo
    echo -e "${YELLOW}Common fixes:${NC}"
    echo "• Install missing dependencies"
    echo "• Fix Rust compilation errors: cargo check"
    echo "• Make scripts executable: chmod +x scripts/*.sh"
    echo "• Install CodeRabbit CLI for full functionality"
    echo "• Ensure you're in a Git repository for testing"

    exit 1
fi
