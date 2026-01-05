# CodeRabbit for Zed

AI-powered code reviews directly in the Zed editor using CodeRabbit CLI. Get instant feedback on your code before committing, catch bugs early, and improve code quality with contextual suggestions.

NOTE: This is work-in-process, and was created nearly entirely using Claude Sonnet. It probably does not work yet.

## Features

- 🔍 **Real-time Code Review**: Review uncommitted changes instantly
- 🤖 **AI-Powered Analysis**: Leverages CodeRabbit's advanced AI for comprehensive code analysis
- ⚡ **Slash Commands**: Easy-to-use commands integrated with Zed's command system
- ⚙️ **Configurable**: Customize review modes, exclude patterns, and CLI settings
- 🔧 **Multiple Review Types**: Review uncommitted changes, all changes, or specific branches
- 📝 **Rich Output**: Formatted results with file-by-file breakdowns and actionable suggestions

## Installation

### Prerequisites

1. **Install CodeRabbit CLI** (required):
   ```bash
   curl -fsSL https://cli.coderabbit.ai/install.sh | sh
   ```

2. **Restart your shell**:
   ```bash
   source ~/.zshrc  # or ~/.bashrc for bash users
   ```

3. **Authenticate with CodeRabbit**:
   ```bash
   coderabbit auth login
   ```

### Install the Zed Extension

1. **Open Zed**
2. **Open Extensions** (`Cmd/Ctrl + Shift + X`)
3. **Install Dev Extension** - Select this repository folder
4. **Reload Zed** if prompted

Alternatively, you can install from the Zed Extensions marketplace once published.

## Usage

### Available Commands

All commands are available through Zed's slash command system. Type `/` in the assistant panel to see available commands.

#### `/coderabbit-review`
Reviews uncommitted changes in your working directory.

```
/coderabbit-review
```

**Use this when:**
- You've made changes but haven't committed yet
- You want to catch issues before committing
- You're actively developing and want quick feedback

#### `/coderabbit-review-all`
Reviews all changes in the current branch compared to the base branch.

```
/coderabbit-review-all
```

**Use this when:**
- You want to review an entire feature branch
- Preparing for a pull request
- Getting a comprehensive overview of all changes

#### `/coderabbit-auth`
Initiates the authentication process with CodeRabbit CLI.

```
/coderabbit-auth
```

**Use this when:**
- Setting up the extension for the first time
- Authentication has expired
- Switching CodeRabbit accounts

#### `/coderabbit-config`
Configure extension settings. Pass a JSON configuration object.

```
/coderabbit-config {"review_mode": "plain", "base_branch": "develop"}
```

**Use this when:**
- Customizing review behavior
- Setting up team-specific configurations
- Changing CLI path or other settings

## Configuration

### Configuration Options

Create or modify `.zed/coderabbit.json` in your workspace root:

```json
{
  "cli_path": "coderabbit",
  "auto_apply_fixes": false,
  "review_mode": "plain",
  "base_branch": "main",
  "exclude_patterns": [
    "node_modules/**",
    "target/**",
    "build/**",
    "dist/**",
    ".git/**"
  ]
}
```

### Configuration Reference

| Option | Type | Default | Description |
|--------|------|---------|-------------|
| `cli_path` | string | `"coderabbit"` | Path to CodeRabbit CLI executable |
| `auto_apply_fixes` | boolean | `false` | Auto-apply simple fixes (future feature) |
| `review_mode` | string | `"plain"` | Output format: `"plain"`, `"interactive"`, or `"prompt-only"` |
| `base_branch` | string | `null` | Base branch for comparisons (e.g., `"main"`, `"develop"`) |
| `exclude_patterns` | array | See default | File patterns to exclude from review |

### Review Modes

- **`plain`** _(Recommended)_: Clean, formatted output perfect for Zed's interface
- **`interactive`**: Full CLI interface (may not display well in Zed)
- **`prompt-only`**: Minimal output optimized for AI agents

## Example Workflows

### Daily Development Workflow

1. **Make code changes** in your editor
2. **Quick review** before staging:
   ```
   /coderabbit-review
   ```
3. **Address any issues** highlighted by CodeRabbit
4. **Commit with confidence** knowing your code has been reviewed

### Pre-Pull Request Workflow

1. **Complete your feature** on a branch
2. **Comprehensive review** of all changes:
   ```
   /coderabbit-review-all
   ```
3. **Review and fix** any issues found
4. **Create pull request** with higher confidence in code quality

### Team Setup Workflow

1. **Configure for your team**:
   ```
   /coderabbit-config {"base_branch": "develop", "review_mode": "plain"}
   ```
2. **Share configuration** by committing `.zed/coderabbit.json` to your repository
3. **Team members** automatically get the same settings

## Troubleshooting

### Common Issues

#### "CodeRabbit CLI not found"

**Solution:**
1. Verify installation: `coderabbit --version`
2. If not found, reinstall:
   ```bash
   curl -fsSL https://cli.coderabbit.ai/install.sh | sh
   source ~/.zshrc
   ```
3. For custom installation paths, update configuration:
   ```
   /coderabbit-config {"cli_path": "/full/path/to/coderabbit"}
   ```

#### "Authentication failed"

**Solution:**
1. Run authentication in terminal: `coderabbit auth login`
2. Or use the extension command: `/coderabbit-auth`
3. Follow the browser redirect to complete authentication

#### "No repository found"

**Solution:**
- Ensure you're in a Git repository
- Check that `.git` directory exists in your workspace
- Initialize Git if needed: `git init`

#### Reviews taking too long

**Solution:**
- Use `review_mode: "prompt-only"` for faster results
- Add more exclude patterns for large codebases
- Consider reviewing only uncommitted changes instead of all changes

### Getting Help

1. **Check CLI status**: Run `coderabbit --version` in terminal
2. **Verify authentication**: Run `coderabbit auth login`
3. **Review configuration**: Use `/coderabbit-config` without arguments
4. **Check Zed logs**: View Zed logs for detailed error information

## Development

### Building from Source

1. **Clone the repository**:
   ```bash
   git clone https://github.com/coderabbit-ai/zed-coderabbit
   cd zed-coderabbit
   ```

2. **Install Rust** (if not already installed):
   ```bash
   curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
   ```

3. **Build the extension**:
   ```bash
   cargo build --release
   ```

4. **Install in Zed**:
   - Open Zed
   - Extensions → Install Dev Extension
   - Select the `zed-coderabbit` directory

### Project Structure

```
zed-code-rabbit/
├── extension.toml          # Extension manifest
├── Cargo.toml             # Rust dependencies
├── src/
│   └── lib.rs            # Main extension code
├── README.md             # This file
└── .zed/
    └── coderabbit.json   # Example configuration
```

### Contributing

1. **Fork the repository**
2. **Create a feature branch**: `git checkout -b feature/amazing-feature`
3. **Make your changes**
4. **Add tests** if applicable
5. **Commit your changes**: `git commit -m 'Add amazing feature'`
6. **Push to the branch**: `git push origin feature/amazing-feature`
7. **Open a Pull Request**

## Roadmap

- [ ] **Auto-apply fixes**: Automatically apply simple suggestions
- [ ] **Inline annotations**: Show issues directly in the editor
- [ ] **Custom rule configuration**: Define team-specific review rules
- [ ] **Integration with Zed diagnostics**: Surface issues in Problems panel
- [ ] **Review history**: Track and compare review results over time
- [ ] **Multi-repository support**: Handle monorepos and multiple projects

## License

MIT License - see [LICENSE](LICENSE) file for details.

## Links

- **CodeRabbit**: https://coderabbit.ai
- **CodeRabbit CLI Documentation**: https://docs.coderabbit.ai/cli/overview
- **Zed Editor**: https://zed.dev
- **Zed Extension Documentation**: https://zed.dev/docs/extensions

## Support

- **GitHub Issues**: Report bugs and feature requests
- **Discord**: Join the CodeRabbit community
- **Documentation**: Visit https://docs.coderabbit.ai
