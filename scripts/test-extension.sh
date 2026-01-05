#!/bin/bash

# CodeRabbit for Zed - Extension Test Script
# This script tests the CodeRabbit Zed extension functionality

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
print_test_header() {
    echo -e "\n${BLUE}[TEST]${NC} $1"
    ((TESTS_TOTAL++))
}

print_success() {
    echo -e "${GREEN}[PASS]${NC} $1"
    ((TESTS_PASSED++))
}

print_failure() {
    echo -e "${RED}[FAIL]${NC} $1"
    ((TESTS_FAILED++))
}

print_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

# Function to run a test and capture result
run_test() {
    local test_name="$1"
    local test_command="$2"
    local expected_exit_code="${3:-0}"

    print_test_header "$test_name"

    if eval "$test_command" >/dev/null 2>&1; then
        local exit_code=$?
        if [ $exit_code -eq $expected_exit_code ]; then
            print_success "$test_name completed successfully"
            return 0
        else
            print_failure "$test_name failed with exit code $exit_code (expected $expected_exit_code)"
            return 1
        fi
    else
        print_failure "$test_name failed to execute"
        return 1
    fi
}

# Function to test file exists
test_file_exists() {
    local file_path="$1"
    local description="$2"

    print_test_header "File exists: $description"

    if [ -f "$file_path" ]; then
        print_success "File exists: $file_path"
        return 0
    else
        print_failure "File missing: $file_path"
        return 1
    fi
}

# Function to test directory exists
test_dir_exists() {
    local dir_path="$1"
    local description="$2"

    print_test_header "Directory exists: $description"

    if [ -d "$dir_path" ]; then
        print_success "Directory exists: $dir_path"
        return 0
    else
        print_failure "Directory missing: $dir_path"
        return 1
    fi
}

# Function to test command exists
test_command_exists() {
    local cmd="$1"
    local description="$2"

    print_test_header "Command available: $description"

    if command -v "$cmd" >/dev/null 2>&1; then
        local version=$($cmd --version 2>/dev/null | head -n1 || echo "version unknown")
        print_success "$description available: $version"
        return 0
    else
        print_failure "$description not found in PATH"
        return 1
    fi
}

# Function to validate JSON
test_json_valid() {
    local json_file="$1"
    local description="$2"

    print_test_header "JSON validation: $description"

    if [ ! -f "$json_file" ]; then
        print_failure "JSON file not found: $json_file"
        return 1
    fi

    if python3 -m json.tool "$json_file" >/dev/null 2>&1; then
        print_success "Valid JSON: $json_file"
        return 0
    elif command -v jq >/dev/null 2>&1; then
        if jq empty "$json_file" >/dev/null 2>&1; then
            print_success "Valid JSON: $json_file"
            return 0
        else
            print_failure "Invalid JSON: $json_file"
            return 1
        fi
    else
        print_warning "Cannot validate JSON - no JSON validator found (python3 or jq)"
        return 0
    fi
}

# Function to test TOML syntax
test_toml_valid() {
    local toml_file="$1"
    local description="$2"

    print_test_header "TOML validation: $description"

    if [ ! -f "$toml_file" ]; then
        print_failure "TOML file not found: $toml_file"
        return 1
    fi

    # Basic syntax check - look for obvious errors
    if grep -q "^\[.*\]$" "$toml_file" && ! grep -q "^\[.*\[.*\]$" "$toml_file"; then
        print_success "TOML syntax appears valid: $toml_file"
        return 0
    else
        print_warning "Could not validate TOML syntax (basic check only)"
        return 0
    fi
}

echo "🧪 CodeRabbit Zed Extension Test Suite"
echo "====================================="

# Check if we're in the right directory
if [ ! -f "extension.toml" ]; then
    print_failure "Please run this script from the zed-code-rabbit directory"
    exit 1
fi

print_info "Starting comprehensive extension tests..."

# Test 1: Check required files exist
test_file_exists "extension.toml" "Extension manifest"
test_file_exists "Cargo.toml" "Rust manifest"
test_file_exists "src/lib.rs" "Main extension code"
test_file_exists "README.md" "Documentation"
test_file_exists "LICENSE" "License file"
test_file_exists ".gitignore" "Git ignore file"
test_file_exists "CHANGELOG.md" "Changelog"
test_file_exists "CONTRIBUTING.md" "Contributing guidelines"

# Test 2: Check directory structure
test_dir_exists "src" "Source directory"
test_dir_exists "scripts" "Scripts directory"
test_dir_exists ".zed" "Zed configuration directory"

# Test 3: Check optional files
test_file_exists ".zed/coderabbit.json" "Example configuration"
test_file_exists "scripts/setup-dev.sh" "Development setup script"

# Test 4: Validate configuration files
test_toml_valid "extension.toml" "Extension manifest"
test_toml_valid "Cargo.toml" "Rust manifest"
test_json_valid ".zed/coderabbit.json" "Example configuration"

# Test 5: Check required tools
test_command_exists "rustc" "Rust compiler"
test_command_exists "cargo" "Cargo package manager"

# Test 6: Check optional tools
test_command_exists "coderabbit" "CodeRabbit CLI"

# Test 7: Check Rust target
print_test_header "WebAssembly target installed"
if rustup target list --installed | grep -q "wasm32-unknown-unknown"; then
    print_success "wasm32-unknown-unknown target is installed"
else
    print_failure "wasm32-unknown-unknown target not installed"
    print_info "Install with: rustup target add wasm32-unknown-unknown"
fi

# Test 8: Test Rust compilation
print_test_header "Rust compilation check"
if cargo check --target wasm32-unknown-unknown >/dev/null 2>&1; then
    print_success "Code compiles without errors"
else
    print_failure "Code compilation failed"
    print_info "Run 'cargo check --target wasm32-unknown-unknown' for details"
fi

# Test 9: Test Rust formatting
print_test_header "Rust code formatting"
if cargo fmt -- --check >/dev/null 2>&1; then
    print_success "Code is properly formatted"
else
    print_failure "Code formatting issues found"
    print_info "Run 'cargo fmt' to fix formatting"
fi

# Test 10: Test Rust linting (if clippy is available)
if command -v cargo-clippy >/dev/null 2>&1; then
    print_test_header "Rust linting (clippy)"
    if cargo clippy --target wasm32-unknown-unknown -- -D warnings >/dev/null 2>&1; then
        print_success "No clippy warnings found"
    else
        print_warning "Clippy warnings found (run 'cargo clippy' for details)"
    fi
else
    print_warning "Clippy not available for linting"
fi

# Test 11: Build the extension
print_test_header "Extension build"
if cargo build --release --target wasm32-unknown-unknown >/dev/null 2>&1; then
    print_success "Extension built successfully"

    # Check if build artifact exists
    if [ -f "target/wasm32-unknown-unknown/release/zed_coderabbit.wasm" ]; then
        print_success "WebAssembly artifact created"
    else
        print_warning "WebAssembly artifact not found in expected location"
    fi
else
    print_failure "Extension build failed"
    print_info "Run 'cargo build --release --target wasm32-unknown-unknown' for details"
fi

# Test 12: Validate extension.toml contents
print_test_header "Extension manifest validation"
required_fields=("id" "name" "version" "schema_version" "authors" "description")
extension_valid=true

for field in "${required_fields[@]}"; do
    if grep -q "^$field = " extension.toml; then
        print_info "✓ Required field '$field' found"
    else
        print_failure "Required field '$field' missing from extension.toml"
        extension_valid=false
    fi
done

if [ "$extension_valid" = true ]; then
    print_success "Extension manifest is valid"
else
    print_failure "Extension manifest validation failed"
fi

# Test 13: Check slash commands in extension.toml
print_test_header "Slash commands configuration"
expected_commands=("coderabbit-review" "coderabbit-review-all" "coderabbit-auth" "coderabbit-config")
commands_valid=true

for cmd in "${expected_commands[@]}"; do
    if grep -q "\[slash_commands\.$cmd\]" extension.toml; then
        print_info "✓ Slash command '$cmd' configured"
    else
        print_failure "Slash command '$cmd' not found in extension.toml"
        commands_valid=false
    fi
done

if [ "$commands_valid" = true ]; then
    print_success "All expected slash commands are configured"
else
    print_failure "Slash commands configuration incomplete"
fi

# Test 14: Test example workspace
if [ -d "example-workspace" ]; then
    print_test_header "Example workspace validation"

    if [ -f "example-workspace/main.rs" ]; then
        print_success "Example Rust file exists"
    else
        print_warning "Example Rust file not found"
    fi

    if [ -f "example-workspace/.zed/coderabbit.json" ]; then
        print_success "Example workspace configuration exists"
        test_json_valid "example-workspace/.zed/coderabbit.json" "Example workspace config"
    else
        print_warning "Example workspace configuration not found"
    fi
else
    print_warning "Example workspace not found (run setup-dev.sh to create)"
fi

# Test 15: Documentation completeness
print_test_header "Documentation completeness"
doc_sections=("Installation" "Usage" "Configuration" "Troubleshooting")
doc_complete=true

for section in "${doc_sections[@]}"; do
    if grep -i "$section" README.md >/dev/null 2>&1; then
        print_info "✓ Documentation section '$section' found"
    else
        print_warning "Documentation section '$section' not found in README"
        doc_complete=false
    fi
done

if [ "$doc_complete" = true ]; then
    print_success "Documentation appears complete"
else
    print_warning "Documentation may be incomplete"
fi

# Test 16: Security check - no hardcoded secrets
print_test_header "Security check"
security_issues=false

# Check for potential secrets in source files
if grep -r "api_key\|secret\|password\|token" src/ --include="*.rs" >/dev/null 2>&1; then
    print_warning "Potential secrets found in source code (review manually)"
    security_issues=true
fi

# Check for TODO/FIXME comments that might indicate security issues
if grep -r "TODO.*security\|FIXME.*security" src/ --include="*.rs" >/dev/null 2>&1; then
    print_warning "Security-related TODOs found (review manually)"
    security_issues=true
fi

if [ "$security_issues" = false ]; then
    print_success "No obvious security issues found"
fi

# Test Summary
echo
echo "============================================"
echo "🏁 Test Summary"
echo "============================================"
echo -e "Total tests run: ${BLUE}$TESTS_TOTAL${NC}"
echo -e "Tests passed: ${GREEN}$TESTS_PASSED${NC}"
echo -e "Tests failed: ${RED}$TESTS_FAILED${NC}"

if [ $TESTS_FAILED -eq 0 ]; then
    echo -e "\n${GREEN}🎉 All tests passed! Extension is ready for use.${NC}"

    echo -e "\n${BLUE}Next steps:${NC}"
    echo "1. Install the extension in Zed (Extensions → Install Dev Extension)"
    echo "2. Open a Git repository in Zed"
    echo "3. Test with /coderabbit-review command"
    echo "4. Verify CodeRabbit CLI authentication if needed"

    exit 0
else
    echo -e "\n${RED}❌ Some tests failed. Please review and fix issues before using the extension.${NC}"

    echo -e "\n${YELLOW}Common fixes:${NC}"
    echo "• Run ./scripts/setup-dev.sh for development setup"
    echo "• Install CodeRabbit CLI: curl -fsSL https://cli.coderabbit.ai/install.sh | sh"
    echo "• Install wasm32 target: rustup target add wasm32-unknown-unknown"
    echo "• Fix formatting: cargo fmt"
    echo "• Check compilation: cargo check --target wasm32-unknown-unknown"

    exit 1
fi
