#!/bin/bash

# CodeRabbit for Zed - Development Setup Script
# This script sets up the development environment for the CodeRabbit Zed extension

set -e

echo "🚀 Setting up CodeRabbit Zed Extension development environment..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if we're in the right directory
if [ ! -f "extension.toml" ]; then
    print_error "Please run this script from the zed-code-rabbit directory"
    exit 1
fi

# Check if Rust is installed
print_status "Checking Rust installation..."
if ! command -v rustc &> /dev/null; then
    print_warning "Rust is not installed. Installing Rust..."
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
    source "$HOME/.cargo/env"
    print_success "Rust installed successfully"
else
    RUST_VERSION=$(rustc --version)
    print_success "Rust is already installed: $RUST_VERSION"
fi

# Check if wasm32 target is installed
print_status "Checking wasm32-unknown-unknown target..."
if ! rustup target list --installed | grep -q "wasm32-unknown-unknown"; then
    print_status "Installing wasm32-unknown-unknown target..."
    rustup target add wasm32-unknown-unknown
    print_success "wasm32-unknown-unknown target installed"
else
    print_success "wasm32-unknown-unknown target is already installed"
fi

# Check if CodeRabbit CLI is installed
print_status "Checking CodeRabbit CLI installation..."
if ! command -v coderabbit &> /dev/null; then
    print_warning "CodeRabbit CLI is not installed. Installing..."
    curl -fsSL https://cli.coderabbit.ai/install.sh | sh

    # Update PATH for current session
    export PATH="$HOME/.local/bin:$PATH"

    if command -v coderabbit &> /dev/null; then
        print_success "CodeRabbit CLI installed successfully"
    else
        print_error "CodeRabbit CLI installation failed. Please install manually:"
        print_error "curl -fsSL https://cli.coderabbit.ai/install.sh | sh"
        exit 1
    fi
else
    CODERABBIT_VERSION=$(coderabbit --version 2>/dev/null || echo "version check failed")
    print_success "CodeRabbit CLI is already installed: $CODERABBIT_VERSION"
fi

# Build the extension
print_status "Building the extension..."
if cargo build --release --target wasm32-unknown-unknown; then
    print_success "Extension built successfully"
else
    print_error "Failed to build extension"
    exit 1
fi

# Check if Zed is installed
print_status "Checking Zed installation..."
ZED_INSTALLED=false

if command -v zed &> /dev/null; then
    ZED_INSTALLED=true
elif [ -d "/Applications/Zed.app" ]; then
    ZED_INSTALLED=true
elif [ -d "$HOME/Applications/Zed.app" ]; then
    ZED_INSTALLED=true
fi

if [ "$ZED_INSTALLED" = true ]; then
    print_success "Zed is installed"
else
    print_warning "Zed is not installed. Please install Zed from https://zed.dev"
fi

# Create example workspace
print_status "Creating example workspace..."
EXAMPLE_DIR="example-workspace"
if [ ! -d "$EXAMPLE_DIR" ]; then
    mkdir -p "$EXAMPLE_DIR"
    cd "$EXAMPLE_DIR"

    # Initialize git repository
    git init

    # Create a sample Rust file with some issues for testing
    cat > main.rs << 'EOF'
use std::collections::HashMap;

fn main() {
    let mut map = HashMap::new();
    map.insert("key1", "value1");
    map.insert("key2", "value2");

    // This will cause a warning - unused variable
    let unused_var = 42;

    // This could be improved - unnecessary clone
    let key = "key1".to_string();
    if let Some(value) = map.get(&key.clone()) {
        println!("Found: {}", value);
    }

    // Memory leak potential - missing error handling
    let file = std::fs::File::open("nonexistent.txt");
    // file is not properly handled

    // Race condition potential
    use std::sync::Arc;
    use std::thread;

    let data = Arc::new(std::cell::RefCell::new(0));
    let data_clone = data.clone();

    thread::spawn(move || {
        *data_clone.borrow_mut() = 42;
    });

    // Accessing data without proper synchronization
    println!("Data: {}", *data.borrow());
}
EOF

    # Create .zed directory and copy config
    mkdir -p .zed
    cp ../.zed/coderabbit.json .zed/

    cd ..
    print_success "Example workspace created at $EXAMPLE_DIR"
else
    print_success "Example workspace already exists"
fi

# Create development scripts
print_status "Creating development scripts..."

cat > scripts/build.sh << 'EOF'
#!/bin/bash
echo "Building CodeRabbit Zed extension..."
cargo build --release --target wasm32-unknown-unknown
EOF

cat > scripts/test.sh << 'EOF'
#!/bin/bash
echo "Testing CodeRabbit Zed extension..."
cargo test
EOF

cat > scripts/clean.sh << 'EOF'
#!/bin/bash
echo "Cleaning build artifacts..."
cargo clean
rm -rf target/
EOF

chmod +x scripts/*.sh
print_success "Development scripts created"

# Print final instructions
echo
print_success "🎉 Development environment setup complete!"
echo
print_status "Next steps:"
echo "  1. Open Zed editor"
echo "  2. Go to Extensions (Cmd/Ctrl + Shift + X)"
echo "  3. Click 'Install Dev Extension'"
echo "  4. Select this directory: $(pwd)"
echo "  5. Open the example workspace: $(pwd)/example-workspace"
echo "  6. Test the extension with /coderabbit-review"
echo
print_status "Development commands:"
echo "  • Build: ./scripts/build.sh"
echo "  • Test: ./scripts/test.sh"
echo "  • Clean: ./scripts/clean.sh"
echo
print_status "Authentication (if needed):"
echo "  • Terminal: coderabbit auth login"
echo "  • In Zed: /coderabbit-auth"
echo
print_warning "Note: You may need to restart your shell after CodeRabbit CLI installation:"
print_warning "  source ~/.zshrc  # or ~/.bashrc"
echo
