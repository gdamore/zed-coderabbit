# Changelog

All notable changes to the CodeRabbit for Zed extension will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- Initial release of CodeRabbit for Zed extension
- Integration with CodeRabbit CLI for AI-powered code reviews
- Slash command support for triggering reviews from within Zed
- Configuration system with workspace-specific settings
- Support for reviewing uncommitted and committed changes
- Formatted output with file-by-file breakdown of issues
- Authentication management through Zed interface
- Development setup script for easy contributor onboarding

### Features
- `/coderabbit-review` - Review uncommitted changes
- `/coderabbit-review-all` - Review all changes in current branch
- `/coderabbit-auth` - Handle CodeRabbit CLI authentication
- `/coderabbit-config` - Configure extension settings
- Multiple review modes: plain, interactive, and prompt-only
- Configurable exclude patterns for files/directories
- Base branch configuration for comparison reviews
- Rich markdown output with syntax highlighting
- Error handling with helpful troubleshooting guidance

### Technical
- Rust WebAssembly extension using Zed Extension API
- Synchronous CLI integration for reliable performance  
- JSON-based configuration system
- Cross-platform support (macOS, Linux, Windows via WSL)
- Comprehensive error handling and user feedback
- Development tooling and example workspace

## [0.1.0] - 2024-01-XX

### Added
- Initial beta release
- Core functionality for code review integration
- Basic slash command support
- Configuration management
- Documentation and setup guides

### Known Issues
- Auto-apply fixes feature not yet implemented
- Interactive mode may not display optimally in Zed interface
- Some advanced CodeRabbit CLI features not yet exposed

### Requirements
- Zed editor
- CodeRabbit CLI installed and authenticated
- Git repository for code review functionality
- Rust toolchain for development (contributors only)

---

## Release Notes

### Version 0.1.0 Beta

This is the initial beta release of CodeRabbit for Zed. The extension provides core functionality for running AI-powered code reviews directly within the Zed editor using CodeRabbit's CLI tool.

**Key Features:**
- Real-time code review through slash commands
- Configurable review settings per workspace
- Support for multiple review types and modes
- Rich formatted output with actionable feedback
- Seamless integration with existing CodeRabbit workflows

**Getting Started:**
1. Install CodeRabbit CLI: `curl -fsSL https://cli.coderabbit.ai/install.sh | sh`
2. Install the Zed extension from the marketplace or as a dev extension
3. Authenticate: `/coderabbit-auth` or `coderabbit auth login`
4. Start reviewing: `/coderabbit-review`

**Feedback Welcome:**
This is a beta release and we welcome your feedback! Please report issues, feature requests, and suggestions through GitHub Issues or the CodeRabbit community Discord.

---

## Migration Guide

### From Manual CLI Usage

If you've been using CodeRabbit CLI manually in your terminal, migrating to the Zed extension is straightforward:

1. **Install the extension** following the setup instructions
2. **Import your authentication** - no changes needed, the extension uses your existing CLI authentication
3. **Configure per-workspace** using `/coderabbit-config` or `.zed/coderabbit.json`
4. **Replace terminal commands** with slash commands:
   - `coderabbit` → `/coderabbit-review`
   - `coderabbit --type all` → `/coderabbit-review-all`
   - `coderabbit auth login` → `/coderabbit-auth`

### Configuration Migration

Your existing CodeRabbit CLI configuration continues to work. For workspace-specific settings in Zed:

```json
{
  "cli_path": "coderabbit",
  "review_mode": "plain",
  "base_branch": "main",
  "exclude_patterns": ["node_modules/**", "target/**"]
}
```

---

## Planned Features

### v0.2.0
- [ ] Auto-apply simple fixes directly in editor
- [ ] Integration with Zed's diagnostics system
- [ ] Inline annotations for review findings
- [ ] Review history and comparison features

### v0.3.0
- [ ] Custom review rule configuration
- [ ] Team-specific review templates
- [ ] Batch review operations
- [ ] Advanced filtering and sorting options

### v1.0.0
- [ ] Full feature parity with CodeRabbit web interface
- [ ] Advanced AI agent integration
- [ ] Multi-repository support
- [ ] Performance optimizations
- [ ] Comprehensive test coverage

---

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for details on how to contribute to this project.

## Support

- **Documentation**: [README.md](README.md)
- **Issues**: [GitHub Issues](https://github.com/coderabbit-ai/zed-coderabbit/issues)
- **Community**: [CodeRabbit Discord](https://discord.gg/coderabbit)
- **Email**: support@coderabbit.ai