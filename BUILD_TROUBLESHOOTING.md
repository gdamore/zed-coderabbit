# Build Troubleshooting Guide

This guide helps resolve common build issues when compiling the CodeRabbit Zed extension.

## Common Issues

### 1. WebAssembly Target Not Found

**Error:**
```
error[E0463]: can't find crate for `core`
= note: the `wasm32-unknown-unknown` target may not be installed
= help: consider downloading the target with `rustup target add wasm32-unknown-unknown`
```

**Solutions:**

#### Option A: Install WebAssembly Target
```bash
rustup target add wasm32-unknown-unknown
cargo build --release --target wasm32-unknown-unknown
```

#### Option B: Update Rust Toolchain
```bash
# Update rustup and toolchain
rustup update stable
rustup default stable

# Reinstall WebAssembly target
rustup target remove wasm32-unknown-unknown
rustup target add wasm32-unknown-unknown
```

#### Option C: Use Nightly Toolchain (if stable fails)
```bash
rustup install nightly
rustup target add wasm32-unknown-unknown --toolchain nightly
cargo +nightly build --release --target wasm32-unknown-unknown
```

### 2. Conflicting Rust Installations

**Symptoms:**
- Multiple rustc versions shown
- Build fails with core crate errors
- Version mismatches

**Solution:**
```bash
# Remove homebrew rust (if installed)
brew uninstall rust

# Clean rustup
rustup self uninstall

# Reinstall rustup
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
source ~/.cargo/env

# Install required target
rustup target add wasm32-unknown-unknown
```

### 3. Dependency Version Conflicts

**Error:**
```
error: failed to select a version for `zed_extension_api`
```

**Solution:**
```bash
# Clean cargo cache and dependencies
cargo clean
rm Cargo.lock

# Update dependencies
cargo update

# Try building again
cargo build --release --target wasm32-unknown-unknown
```

### 4. macOS-Specific Issues

**Issue: Command Line Tools**
```bash
# Install/update Xcode command line tools
xcode-select --install

# Verify installation
xcode-select -p
```

**Issue: Homebrew Rust Conflicts**
```bash
# Check if homebrew rust is installed
brew list | grep rust

# If found, uninstall it
brew uninstall rust rustup

# Use official rustup installation
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
```

### 5. Memory/Disk Space Issues

**Error:**
```
error: linking with `rust-lld` failed: exit status: 1
note: rust-lld: error: unable to write output file
```

**Solutions:**
```bash
# Check disk space
df -h

# Clean cargo cache
cargo clean
rm -rf ~/.cargo/registry/cache

# Close other applications to free memory
```

## Alternative Build Approaches

### 1. Docker Build (Consistent Environment)

Create `Dockerfile`:
```dockerfile
FROM rust:1.75

RUN rustup target add wasm32-unknown-unknown

WORKDIR /app
COPY . .

RUN cargo build --release --target wasm32-unknown-unknown
```

Build with Docker:
```bash
docker build -t zed-coderabbit-builder .
docker run --rm -v $(pwd)/target:/app/target zed-coderabbit-builder
```

### 2. GitHub Actions Build

If local build fails, you can use CI to build:

`.github/workflows/build.yml`:
```yaml
name: Build Extension

on: [push, pull_request]

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
    - uses: actions/checkout@v4
    - uses: actions-rs/toolchain@v1
      with:
        toolchain: stable
        target: wasm32-unknown-unknown
    - run: cargo build --release --target wasm32-unknown-unknown
    - uses: actions/upload-artifact@v3
      with:
        name: extension-wasm
        path: target/wasm32-unknown-unknown/release/*.wasm
```

### 3. Use Stable vs Nightly

Some dependencies work better with nightly:
```bash
# Try nightly toolchain
rustup install nightly
cargo +nightly build --release --target wasm32-unknown-unknown
```

## Development Without WebAssembly

While working on fixing build issues, you can still develop and test:

### 1. Syntax and Logic Testing
```bash
# Check code compiles for native target
cargo check

# Run tests
cargo test

# Format and lint
cargo fmt
cargo clippy
```

### 2. Extension Development in Zed

Even without a compiled .wasm file, you can:
- Edit the extension code
- Test configuration parsing
- Validate extension.toml structure
- Work on documentation

### 3. CLI Integration Testing

Test the CLI integration separately:
```bash
# Test CodeRabbit CLI directly
coderabbit --version
coderabbit --help

# Test in a git repository
cd /path/to/git/repo
coderabbit review --plain
```

## Environment Verification

### Check Your Setup
```bash
# Rust version and targets
rustc --version
rustup show

# Cargo version
cargo --version

# Available targets
rustup target list --installed

# Zed extension development
zed --version  # (if available)
```

### Verify Dependencies
```bash
# Check if CodeRabbit CLI is available
which coderabbit
coderabbit --version

# Check git setup
git --version
git status  # (in a git repository)
```

## Getting Help

### 1. Check System Requirements
- **Rust**: 1.70+ (stable or nightly)
- **OS**: macOS, Linux, or Windows WSL
- **Memory**: At least 2GB free for compilation
- **Disk**: 1GB free space for dependencies

### 2. Collect Debug Information
```bash
# System information
uname -a
rustc --version --verbose
cargo --version --verbose

# Build with verbose output
RUST_LOG=debug cargo build --release --target wasm32-unknown-unknown -v
```

### 3. Community Support
- **GitHub Issues**: Report build problems with environment details
- **Rust Community**: For Rust/cargo specific issues
- **Zed Discord**: For Zed extension development questions

### 4. Alternative Installation

If building from source fails, consider:
1. Wait for pre-compiled releases
2. Use the extension from Zed marketplace (when available)
3. Use CodeRabbit CLI directly in terminal

## Known Working Configurations

### macOS (Apple Silicon)
```
rustc 1.75.0 (stable)
macOS Sonoma 14.0+
Xcode Command Line Tools installed
```

### macOS (Intel)
```
rustc 1.75.0 (stable)
macOS Monterey 12.0+
Xcode Command Line Tools installed
```

### Linux (Ubuntu)
```
rustc 1.75.0 (stable)
Ubuntu 20.04+ / Debian 11+
build-essential package installed
```

### Windows (WSL2)
```
rustc 1.75.0 (stable)
WSL2 with Ubuntu 20.04+
Windows 11 with WSL2 enabled
```

## Last Resort Solutions

### 1. Clean Slate Installation
```bash
# Backup your code
cp -r zed-code-rabbit zed-code-rabbit-backup

# Complete Rust removal and reinstall
rustup self uninstall
rm -rf ~/.cargo ~/.rustup

# Fresh install
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
source ~/.cargo/env
rustup target add wasm32-unknown-unknown

# Try build again
cd zed-code-rabbit
cargo build --release --target wasm32-unknown-unknown
```

### 2. Use Different Rust Version
```bash
# Try specific Rust version known to work
rustup install 1.75.0
rustup default 1.75.0
rustup target add wasm32-unknown-unknown

# Build with specific version
cargo build --release --target wasm32-unknown-unknown
```

### 3. Minimal Dependency Build

Edit `Cargo.toml` temporarily to reduce dependencies:
```toml
[dependencies]
zed_extension_api = "0.7.0"
serde = { version = "1.0", features = ["derive"] }
serde_json = "1.0"
# Comment out other dependencies temporarily
```

Remember to restore full dependencies after successful build.

---

If none of these solutions work, please create a GitHub issue with:
- Your operating system and version
- Rust version (`rustc --version`)
- Complete error output
- Steps you've already tried

The community and maintainers will help you resolve the build issues.