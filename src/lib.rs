use serde::{Deserialize, Serialize};
use std::path::PathBuf;
use std::process::{Command, Stdio};
use zed_extension_api::{self as zed, Result, SlashCommand, SlashCommandOutput};

struct CodeRabbitExtension;

#[derive(Debug, Clone, Serialize, Deserialize)]
struct CodeRabbitConfig {
    cli_path: String,
    auto_apply_fixes: bool,
    review_mode: String,
    base_branch: Option<String>,
    exclude_patterns: Vec<String>,
}

impl Default for CodeRabbitConfig {
    fn default() -> Self {
        Self {
            cli_path: "coderabbit".to_string(),
            auto_apply_fixes: false,
            review_mode: "plain".to_string(),
            base_branch: None,
            exclude_patterns: vec![
                "node_modules/**".to_string(),
                "target/**".to_string(),
                "build/**".to_string(),
                "dist/**".to_string(),
                ".git/**".to_string(),
            ],
        }
    }
}

impl CodeRabbitExtension {
    fn new() -> Self {
        Self
    }

    fn get_config(&self, worktree: Option<&zed::Worktree>) -> CodeRabbitConfig {
        let mut config = CodeRabbitConfig::default();

        // Try to load configuration from worktree settings
        if let Some(worktree) = worktree {
            if let Ok(settings) = worktree.read_text_file(".zed/coderabbit.json") {
                if let Ok(user_config) = serde_json::from_str::<CodeRabbitConfig>(&settings) {
                    config = user_config;
                }
            }
        }

        config
    }

    fn run_coderabbit_cli(
        &self,
        args: Vec<String>,
        worktree: Option<&zed::Worktree>,
    ) -> Result<String> {
        let config = self.get_config(worktree);
        let working_dir = worktree
            .map(|wt| PathBuf::from(wt.root_path()))
            .unwrap_or_else(|| PathBuf::from("."));

        let mut cmd = Command::new(&config.cli_path);
        cmd.args(args)
            .current_dir(&working_dir)
            .stdout(Stdio::piped())
            .stderr(Stdio::piped());

        let output = cmd.output()
            .map_err(|e| format!("Failed to execute CodeRabbit CLI: {}. Make sure CodeRabbit CLI is installed and in PATH.", e))?;

        if !output.status.success() {
            let stderr = String::from_utf8_lossy(&output.stderr);
            return Err(format!("CodeRabbit CLI failed: {}", stderr));
        }

        let stdout = String::from_utf8_lossy(&output.stdout);
        Ok(stdout.to_string())
    }

    fn review_code(
        &self,
        review_type: &str,
        worktree: Option<&zed::Worktree>,
    ) -> Result<SlashCommandOutput> {
        let config = self.get_config(worktree);
        let mut args = vec![];

        // Add review mode
        match config.review_mode.as_str() {
            "plain" => args.push("--plain".to_string()),
            "prompt-only" => args.push("--prompt-only".to_string()),
            _ => {} // Default interactive mode
        }

        // Add review type
        if review_type != "all" {
            args.extend_from_slice(&["--type".to_string(), review_type.to_string()]);
        }

        // Add base branch if configured
        if let Some(base_branch) = &config.base_branch {
            args.extend_from_slice(&["--base".to_string(), base_branch.clone()]);
        }

        let output = self.run_coderabbit_cli(args, worktree)?;
        self.format_review_output(output, review_type)
    }

    fn format_review_output(
        &self,
        output: String,
        review_type: &str,
    ) -> Result<SlashCommandOutput> {
        let mut formatted_text = String::new();
        let sections = Vec::new();

        // Add header with review type
        let review_title = match review_type {
            "uncommitted" => "Uncommitted Changes",
            "committed" => "Committed Changes",
            "all" => "All Changes",
            _ => "Code Review",
        };

        formatted_text.push_str(&format!("# CodeRabbit Review: {}\n\n", review_title));

        // Check if output contains structured information
        if output.contains("findings") || output.contains("issues") {
            // Try to parse and format structured output
            let lines: Vec<&str> = output.lines().collect();
            let _current_file = String::new();

            formatted_text.push_str("## Review Results\n\n");

            for line in lines {
                if line.trim().is_empty() {
                    continue;
                }

                // Detect file paths
                if line.contains(".rs")
                    || line.contains(".js")
                    || line.contains(".py")
                    || line.contains(".go")
                    || line.contains(".java")
                    || line.contains(".cpp")
                {
                    if line.starts_with("  ") || line.contains(":") {
                        // This looks like a finding
                        formatted_text.push_str(&format!("- {}\n", line.trim()));
                    } else {
                        // New file
                        let _current_file = line.trim().to_string();
                        formatted_text.push_str(&format!("\n### {}\n\n", line.trim()));
                    }
                } else if line.contains("error")
                    || line.contains("warning")
                    || line.contains("info")
                {
                    formatted_text.push_str(&format!("**{}**\n", line.trim()));
                } else if line.starts_with("  ") || line.starts_with("-") {
                    formatted_text.push_str(&format!("{}\n", line));
                } else {
                    formatted_text.push_str(&format!("{}\n", line));
                }
            }
        } else {
            // Fallback to raw output formatting
            formatted_text.push_str("## Review Output\n\n");

            if output.trim().is_empty() {
                formatted_text.push_str("✅ **No issues found!**\n\nYour code looks good. CodeRabbit didn't find any problems to report.\n");
            } else {
                formatted_text.push_str("```\n");
                formatted_text.push_str(&output);
                formatted_text.push_str("\n```\n");
            }
        }

        // Add helpful tips
        formatted_text.push_str("\n---\n\n");
        formatted_text.push_str("💡 **Quick Commands:**\n");
        formatted_text.push_str("- `/coderabbit-review` - Review uncommitted changes\n");
        formatted_text.push_str("- `/coderabbit-review-all` - Review all changes\n");
        formatted_text.push_str("- `/coderabbit-auth` - Authenticate with CodeRabbit\n");
        formatted_text.push_str("- `/coderabbit-config` - Configure settings\n");

        Ok(SlashCommandOutput {
            text: formatted_text,
            sections,
        })
    }

    fn authenticate(&self, worktree: Option<&zed::Worktree>) -> SlashCommandOutput {
        let args = vec!["auth".to_string(), "login".to_string()];

        match self.run_coderabbit_cli(args, worktree) {
            Ok(output) => {
                let formatted_text = format!(
                    "# CodeRabbit Authentication\n\n✅ **Authentication process started**\n\n```\n{}\n```\n\n💡 **Next Steps:**\n1. Follow the browser link above to authenticate\n2. Copy the provided token\n3. Return to your terminal to complete setup\n4. Try running `/coderabbit-review` to test the integration",
                    output.trim()
                );

                SlashCommandOutput {
                    text: formatted_text,
                    sections: vec![],
                }
            }
            Err(e) => {
                let formatted_text = format!(
                    "# CodeRabbit Authentication Setup\n\n❌ **Setup Required:** {}\n\n## Installation Guide\n\n### 1. Install CodeRabbit CLI\n\n```bash\ncurl -fsSL https://cli.coderabbit.ai/install.sh | sh\n```\n\n### 2. Restart Your Shell\n\n```bash\nsource ~/.zshrc  # or ~/.bashrc for bash users\n```\n\n### 3. Verify Installation\n\n```bash\ncoderabbit --version\n```\n\n### 4. Authenticate\n\n```bash\ncoderabbit auth login\n```\n\n### 5. Test in Zed\n\nOnce installed, try `/coderabbit-auth` again in Zed.\n\n---\n\n📖 **More Info:** [CodeRabbit CLI Documentation](https://docs.coderabbit.ai/cli/overview)",
                    e
                );

                SlashCommandOutput {
                    text: formatted_text,
                    sections: vec![],
                }
            }
        }
    }

    fn configure(
        &self,
        config_json: &str,
        worktree: Option<&zed::Worktree>,
    ) -> Result<SlashCommandOutput> {
        let config: CodeRabbitConfig = serde_json::from_str(config_json)
            .map_err(|e| format!("Invalid configuration JSON: {}", e))?;

        // Try to save configuration to worktree if available
        let mut save_status = "⚠️ Configuration updated for this session only".to_string();

        if let Some(worktree) = worktree {
            let root_path = PathBuf::from(worktree.root_path());
            let zed_dir = root_path.join(".zed");
            let config_path = zed_dir.join("coderabbit.json");

            // Try to create .zed directory and save config
            if std::fs::create_dir_all(&zed_dir).is_ok() {
                if let Ok(config_str) = serde_json::to_string_pretty(&config) {
                    if std::fs::write(&config_path, config_str).is_ok() {
                        save_status =
                            format!("✅ Configuration saved to `{}`", config_path.display());
                    }
                }
            }
        }

        let formatted_text = format!(
            "# CodeRabbit Configuration Updated\n\n{}\n\n## Current Settings\n\n```json\n{}\n```\n\n## Next Steps\n\n- Run `/coderabbit-review` to test with new settings\n- Adjust settings as needed and run `/coderabbit-config` again\n- Settings persist across Zed sessions when saved to workspace",
            save_status,
            serde_json::to_string_pretty(&config).unwrap_or_default()
        );

        Ok(SlashCommandOutput {
            text: formatted_text,
            sections: vec![],
        })
    }

    fn show_config_help(&self) -> SlashCommandOutput {
        let default_config =
            serde_json::to_string_pretty(&CodeRabbitConfig::default()).unwrap_or_default();

        let help_text = format!(
            "# CodeRabbit Configuration\n\n## Usage\n\nUse `/coderabbit-config` followed by a JSON configuration object.\n\n## Example Configuration\n\n```json\n{}\n```\n\n## Configuration Options\n\n### `cli_path` (string)\nPath to the CodeRabbit CLI executable. Use full path if `coderabbit` is not in your PATH.\n\n**Default:** `\"coderabbit\"`\n**Example:** `\"/usr/local/bin/coderabbit\"`\n\n### `auto_apply_fixes` (boolean)\nAutomatically apply simple fixes suggested by CodeRabbit.\n\n**Default:** `false`\n**Note:** Currently not implemented in CLI mode\n\n### `review_mode` (string)\nOutput format for CodeRabbit reviews.\n\n**Options:**\n- `\"plain\"` - Detailed text output with suggestions (recommended for Zed)\n- `\"interactive\"` - Full CLI interface (may not work well in Zed)\n- `\"prompt-only\"` - Minimal output optimized for AI agents\n\n**Default:** `\"plain\"`\n\n### `base_branch` (string, optional)\nBase branch for comparisons. If not specified, CodeRabbit will use the repository's default branch.\n\n**Example:** `\"develop\"`, `\"main\"`, `\"master\"`\n\n### `exclude_patterns` (array of strings)\nFile patterns to exclude from review.\n\n**Default patterns:**\n- `node_modules/**`\n- `target/**`\n- `build/**`\n- `dist/**`\n- `.git/**`\n\n## Quick Setup Examples\n\n### Basic Configuration\n```json\n{{\n  \"cli_path\": \"coderabbit\",\n  \"review_mode\": \"plain\"\n}}\n```\n\n### Development Team Configuration\n```json\n{{\n  \"cli_path\": \"coderabbit\",\n  \"review_mode\": \"plain\",\n  \"base_branch\": \"develop\",\n  \"exclude_patterns\": [\"node_modules/**\", \"*.test.js\", \"coverage/**\"]\n}}\n```\n\n---\n\n💡 Configuration is saved to `.zed/coderabbit.json` in your workspace and persists across sessions.",
            default_config
        );

        SlashCommandOutput {
            text: help_text,
            sections: vec![],
        }
    }
}

impl zed::Extension for CodeRabbitExtension {
    fn new() -> Self {
        Self::new()
    }

    fn run_slash_command(
        &self,
        command: SlashCommand,
        args: Vec<String>,
        worktree: Option<&zed::Worktree>,
    ) -> Result<SlashCommandOutput> {
        match command.name.as_str() {
            "coderabbit-review" => {
                match self.review_code("uncommitted", worktree) {
                    Ok(output) => Ok(output),
                    Err(e) => Ok(SlashCommandOutput {
                        text: format!("# CodeRabbit Review Failed\n\n❌ **Error:** {}\n\n💡 **Troubleshooting:**\n- Ensure CodeRabbit CLI is installed (`/coderabbit-auth` for help)\n- Check if you're authenticated (`coderabbit auth login`)\n- Verify you're in a Git repository\n- Try `/coderabbit-config` to check settings", e),
                        sections: vec![],
                    }),
                }
            }
            "coderabbit-review-all" => {
                match self.review_code("all", worktree) {
                    Ok(output) => Ok(output),
                    Err(e) => Ok(SlashCommandOutput {
                        text: format!("# CodeRabbit Review Failed\n\n❌ **Error:** {}\n\n💡 **Troubleshooting:**\n- Ensure CodeRabbit CLI is installed (`/coderabbit-auth` for help)\n- Check if you're authenticated (`coderabbit auth login`)\n- Verify you're in a Git repository\n- Try `/coderabbit-config` to check settings", e),
                        sections: vec![],
                    }),
                }
            }
            "coderabbit-auth" => {
                Ok(self.authenticate(worktree))
            }
            "coderabbit-config" => {
                if args.is_empty() {
                    Ok(self.show_config_help())
                } else {
                    let config_json = args.join(" ");
                    match self.configure(&config_json, worktree) {
                        Ok(output) => Ok(output),
                        Err(e) => {
                            let help = self.show_config_help();
                            Ok(SlashCommandOutput {
                                text: format!("# Configuration Error\n\n❌ **Error:** {}\n\n{}", e, help.text),
                                sections: vec![],
                            })
                        }
                    }
                }
            }
            _ => Err(format!("Unknown command: {}", command.name)),
        }
    }
}

zed::register_extension!(CodeRabbitExtension);
