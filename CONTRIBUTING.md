# Contributing to CodeRabbit for Zed

Thank you for your interest in contributing to the CodeRabbit for Zed extension! This document provides guidelines and information for contributors.

## Table of Contents

- [Code of Conduct](#code-of-conduct)
- [Getting Started](#getting-started)
- [Development Setup](#development-setup)
- [Contributing Process](#contributing-process)
- [Coding Standards](#coding-standards)
- [Testing](#testing)
- [Documentation](#documentation)
- [Submitting Changes](#submitting-changes)
- [Release Process](#release-process)

## Code of Conduct

This project adheres to a code of conduct that we expect all contributors to follow:

- **Be respectful** and inclusive in all interactions
- **Be constructive** in feedback and discussions
- **Focus on the code** and technical aspects, not personal attributes
- **Help others learn** and grow in their contributions
- **Report issues** responsibly and provide helpful context

## Getting Started

### Prerequisites

Before contributing, ensure you have:

1. **Rust toolchain** (latest stable)
2. **Zed editor** installed
3. **CodeRabbit CLI** installed and authenticated
4. **Git** for version control
5. **GitHub account** for pull requests

### First Time Setup

1. **Fork the repository** on GitHub
2. **Clone your fork** locally:
   ```bash
   git clone https://github.com/YOUR_USERNAME/zed-coderabbit.git
   cd zed-coderabbit
   ```
3. **Run the setup script**:
   ```bash
   ./scripts/setup-dev.sh
   ```
4. **Install the dev extension** in Zed (Extensions → Install Dev Extension)

## Development Setup

### Quick Setup

Use our automated setup script:

```bash
./scripts/setup-dev.sh
```

### Manual Setup

1. **Install Rust** (if not already installed):
   ```bash
   curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
   source $HOME/.cargo/env
   ```

2. **Add WebAssembly target**:
   ```bash
   rustup target add wasm32-unknown-unknown
   ```

3. **Install CodeRabbit CLI**:
   ```bash
   curl -fsSL https://cli.coderabbit.ai/install.sh | sh
   source ~/.zshrc  # or ~/.bashrc
   ```

4. **Build the extension**:
   ```bash
   cargo build --release --target wasm32-unknown-unknown
   ```

### Development Commands

- **Build**: `./scripts/build.sh` or `cargo build --release --target wasm32-unknown-unknown`
- **Test**: `./scripts/test.sh` or `cargo test`
- **Clean**: `./scripts/clean.sh` or `cargo clean`
- **Format**: `cargo fmt`
- **Lint**: `cargo clippy`

## Contributing Process

### Types of Contributions

We welcome various types of contributions:

- **Bug fixes** - Fix issues and improve stability
- **Features** - Add new functionality or enhance existing features
- **Documentation** - Improve guides, examples, and code comments
- **Testing** - Add or improve test coverage
- **Performance** - Optimize code for better performance
- **Accessibility** - Improve usability and accessibility

### Issue Guidelines

Before starting work:

1. **Check existing issues** to avoid duplicates
2. **Create an issue** for bugs or feature requests
3. **Discuss large changes** before implementing
4. **Use issue templates** when available

#### Bug Reports

Include:
- **Clear description** of the problem
- **Steps to reproduce** the issue
- **Expected vs actual behavior**
- **Environment details** (OS, Zed version, etc.)
- **Error messages** or logs if available

#### Feature Requests

Include:
- **Clear use case** and motivation
- **Detailed description** of the proposed feature
- **Alternative solutions** considered
- **Potential implementation** approach (optional)

### Branch Naming

Use descriptive branch names:

- `feature/slash-command-improvements`
- `fix/authentication-error-handling`
- `docs/update-installation-guide`
- `test/add-config-validation-tests`

## Coding Standards

### Rust Guidelines

Follow standard Rust conventions:

- **Use `rustfmt`** for consistent formatting
- **Run `clippy`** and address warnings
- **Follow naming conventions**:
  - `snake_case` for functions and variables
  - `PascalCase` for types and structs
  - `SCREAMING_SNAKE_CASE` for constants
- **Write clear documentation** with `///` comments
- **Use meaningful variable names**
- **Prefer explicit over implicit** when it improves clarity

### Code Organization

- **Keep functions focused** and single-purpose
- **Use appropriate visibility** (pub/private)
- **Group related functionality** in modules
- **Minimize dependencies** where possible
- **Handle errors explicitly** with proper error types

### Extension-Specific Guidelines

- **Use Zed Extension API** idioms and patterns
- **Handle CLI interactions** robustly with proper error handling
- **Format output** consistently for Zed's interface
- **Cache configurations** appropriately for performance
- **Validate user input** thoroughly

### Example Code Style

```rust
use zed_extension_api::{self as zed, Result, SlashCommand, SlashCommandOutput};

/// Handles CodeRabbit CLI authentication
fn authenticate(&self, worktree: Option<&zed::Worktree>) -> Result<SlashCommandOutput> {
    let args = vec!["auth".to_string(), "login".to_string()];
    
    match self.run_coderabbit_cli(args, worktree) {
        Ok(output) => {
            let formatted_text = format!(
                "# CodeRabbit Authentication\n\n✅ **Success**\n\n{}", 
                output.trim()
            );
            
            Ok(SlashCommandOutput {
                text: formatted_text,
                sections: vec![],
            })
        }
        Err(e) => {
            // Provide helpful error context
            Err(format!("Authentication failed: {}. Please ensure CodeRabbit CLI is installed.", e))
        }
    }
}
```

## Testing

### Test Categories

- **Unit tests** - Test individual functions and components
- **Integration tests** - Test CLI interaction and configuration
- **Manual testing** - Test in real Zed environment

### Running Tests

```bash
# Run all tests
cargo test

# Run specific test
cargo test test_name

# Run tests with output
cargo test -- --nocapture
```

### Test Guidelines

- **Write tests for new features**
- **Test error conditions** as well as success cases
- **Use descriptive test names** that explain the scenario
- **Mock external dependencies** when appropriate
- **Keep tests focused** and independent

### Manual Testing

Before submitting changes:

1. **Install as dev extension** in Zed
2. **Test all slash commands** in various scenarios
3. **Test configuration changes** and persistence
4. **Test error conditions** (CLI not installed, authentication issues, etc.)
5. **Test with different project types** (Rust, JavaScript, Python, etc.)

## Documentation

### Documentation Standards

- **Keep README updated** with new features
- **Document configuration options** thoroughly  
- **Provide usage examples** for new features
- **Include troubleshooting** for common issues
- **Write clear commit messages**

### Code Documentation

- **Document public APIs** with `///` comments
- **Explain complex logic** with inline comments
- **Document configuration** structures and options
- **Include examples** in documentation

## Submitting Changes

### Pull Request Process

1. **Create a feature branch** from `main`
2. **Make your changes** following coding standards
3. **Add/update tests** as appropriate
4. **Update documentation** if needed
5. **Test thoroughly** in Zed environment
6. **Submit pull request** with clear description

### Pull Request Guidelines

#### Title Format

Use conventional commit format:
- `feat: add support for custom CLI paths`
- `fix: resolve authentication timeout issues`
- `docs: update installation instructions`
- `test: add config validation tests`

#### Description Template

```markdown
## Description
Brief description of changes made.

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Breaking change
- [ ] Documentation update

## Testing
- [ ] Unit tests pass
- [ ] Manual testing completed
- [ ] Tested in Zed environment

## Checklist
- [ ] Code follows project standards
- [ ] Self-review completed
- [ ] Documentation updated
- [ ] No new warnings or errors
```

### Review Process

1. **Automated checks** must pass (build, tests, linting)
2. **Code review** by maintainers
3. **Manual testing** if needed
4. **Approval** and merge

## Release Process

### Version Numbering

We follow [Semantic Versioning](https://semver.org/):
- **MAJOR**: Breaking changes
- **MINOR**: New features (backwards compatible)
- **PATCH**: Bug fixes (backwards compatible)

### Release Steps

1. **Update version** in `Cargo.toml` and `extension.toml`
2. **Update CHANGELOG.md** with release notes
3. **Create release tag** following `v0.1.0` format
4. **Test release** thoroughly
5. **Publish to Zed marketplace** (when available)

## Getting Help

### Communication Channels

- **GitHub Issues** - Bug reports and feature requests
- **GitHub Discussions** - Questions and general discussion
- **CodeRabbit Discord** - Community chat and support
- **Email** - Direct contact for sensitive issues

### Maintainer Response Time

We aim to:
- **Acknowledge issues** within 2 business days
- **Review pull requests** within 1 week
- **Release bug fixes** promptly
- **Communicate delays** when they occur

### Resources

- **Zed Extension Documentation**: https://zed.dev/docs/extensions
- **CodeRabbit CLI Documentation**: https://docs.coderabbit.ai/cli/overview
- **Rust Documentation**: https://doc.rust-lang.org/
- **WebAssembly Documentation**: https://webassembly.org/

## Recognition

Contributors are recognized in:
- **CHANGELOG.md** for significant contributions
- **GitHub contributors** page
- **Release notes** for major features

Thank you for contributing to CodeRabbit for Zed! Your efforts help make code review more accessible and efficient for developers using Zed.