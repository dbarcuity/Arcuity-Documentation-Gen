<!-- Space: ${CONFLUENCE_SPACE} -->
<!-- Title: Arcuity Documentation Generator -->

# Arcuity Documentation Generator

Automated documentation generation from code commits with Confluence integration using **aicommits** + **Mark**.

## Features

- **AI-Powered Commit Messages**: Uses [aicommits](https://github.com/Nutlope/aicommits) to generate meaningful commit messages
- **Daily Commit Reports**: Automatically accumulates commit information into daily markdown reports
- **Confluence Sync**: Uses [Mark](https://github.com/kovetskiy/mark) to sync markdown files to Confluence
- **Claude Code Integration**: Slash commands for manual control

## Quick Start

### 1. Install Dependencies

```bash
# Install aicommits (AI commit message generator)
npm install -g aicommits

# Install Mark (Confluence sync)
brew install kovetskiy/mark/mark
```

### 2. Configure API Keys

```bash
cp .env.example .env
```

Edit `.env` with your credentials:

**For aicommits:**
```bash
# Set OpenAI key
aicommits config set OPENAI_KEY=your-key

# Or use TogetherAI (cheaper)
aicommits config set type=togetherai
```

**For Confluence (Mark):**
```
CONFLUENCE_BASE_URL=https://yourcompany.atlassian.net/wiki
CONFLUENCE_USERNAME=your-email@company.com
CONFLUENCE_PASSWORD=your-api-token
CONFLUENCE_SPACE=DEV
```

Get your API token from: [Atlassian API Tokens](https://id.atlassian.com/manage-profile/security/api-tokens)

## Usage

### AI Commit Messages

```bash
# Stage your changes
git add .

# Generate AI commit message and commit
aicommits

# Or generate without committing
aicommits --generate 3  # Generate 3 options
```

### Update Daily Report

After committing, update the daily report:

```bash
./scripts/update-commit-report.sh
```

### Sync to Confluence

Sync all markdown files to Confluence:

```bash
# Sync README only
mark -f README.md

# Sync all reports
mark -f commit-reports/*.md

# Sync everything
./scripts/sync-to-confluence.sh
```

## Claude Code Commands

| Command | Description |
|---------|-------------|
| `/update-docs` | Analyze changes and update daily report |
| `/commit-summary` | Generate a commit message from staged changes |
| `/sync-confluence` | Push all markdown files to Confluence |

## Directory Structure

```
.
├── .claude/
│   └── commands/           # Claude Code slash commands
├── commit-reports/         # Daily commit reports (synced to Confluence)
│   └── YYYY-MM-DD.md
├── scripts/
│   ├── sync-to-confluence.sh    # Sync all docs to Confluence
│   └── update-commit-report.sh  # Update daily report
├── .env.example            # Environment template
└── README.md               # This file (synced to Confluence)
```

## Workflow

1. **Make changes** to your code
2. **Stage changes**: `git add .`
3. **AI Commit**: `aicommits` generates and applies commit message
4. **Update report**: `./scripts/update-commit-report.sh`
5. **Sync to Confluence**: `./scripts/sync-to-confluence.sh`

Or use Claude Code: Just ask it to commit your changes and it will handle steps 2-5.

## Configuration

### Mark Metadata

Each markdown file can have Confluence metadata at the top:

```markdown
<!-- Space: DEV -->
<!-- Title: My Page Title -->
<!-- Parent: Parent Page Name -->
```

### aicommits Options

```bash
aicommits config set type=conventional  # Use conventional commits
aicommits config set max-length=72      # Limit message length
aicommits config set generate=3         # Generate 3 options by default
```

## Links

- [aicommits](https://github.com/Nutlope/aicommits) - AI commit message generator
- [Mark](https://github.com/kovetskiy/mark) - Markdown to Confluence sync
- [Claude Code](https://claude.ai/claude-code) - AI coding assistant
