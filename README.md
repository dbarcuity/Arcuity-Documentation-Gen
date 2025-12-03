# Claude Code Documentation Generator

Automated documentation generation from code commits with Confluence integration.

## Features

- **AI-Powered Commit Summaries**: Claude Code analyzes your code changes and generates detailed summaries
- **Daily Commit Reports**: Automatically accumulates commit information into daily report files
- **Confluence Sync**: Push reports to Confluence Cloud automatically
- **Custom Commands**: Slash commands for manual control

## Setup

### 1. Configure Confluence (Optional)

Copy the environment template and fill in your Confluence credentials:

```bash
cp .env.example .env
```

Edit `.env` with your values:
- `CONFLUENCE_DOMAIN`: Your Atlassian domain (e.g., `yourcompany.atlassian.net`)
- `CONFLUENCE_EMAIL`: Your Atlassian account email
- `CONFLUENCE_API_TOKEN`: Get from [Atlassian API Tokens](https://id.atlassian.com/manage-profile/security/api-tokens)
- `CONFLUENCE_SPACE_ID`: Find in Confluence Space Settings > Space Details

### 2. Use with Claude Code

The following slash commands are available:

| Command | Description |
|---------|-------------|
| `/update-docs` | Analyze changes and update daily report |
| `/commit-summary` | Generate a commit message from staged changes |
| `/sync-confluence` | Push today's report to Confluence |

### 3. Automatic Tracking

When using Claude Code to make commits, the system automatically:
1. Records commit details to `commit-reports/YYYY-MM-DD.md`
2. Tracks files changed, commit messages, and timestamps

## Directory Structure

```
.
├── .claude/
│   ├── commands/           # Slash commands
│   │   ├── update-docs.md
│   │   ├── commit-summary.md
│   │   └── sync-confluence.md
│   └── settings.json       # Hooks configuration
├── commit-reports/         # Daily commit reports
├── scripts/
│   ├── confluence-api.sh   # Confluence API wrapper
│   └── update-commit-report.sh
├── .env.example            # Environment template
└── README.md
```

## Usage Examples

### Generate a commit summary
```
/commit-summary
```

### Update documentation after making changes
```
/update-docs
```

### Sync to Confluence
```
/sync-confluence
```

### Manual Confluence API usage
```bash
# Create a page
./scripts/confluence-api.sh create "Page Title" "<p>Content</p>"

# Update a page
./scripts/confluence-api.sh update "page-id" "New Title" "<p>New content</p>"

# Find a page
./scripts/confluence-api.sh find "Page Title"

# Create or update (upsert)
./scripts/confluence-api.sh upsert "Page Title" "<p>Content</p>"
```

## Customization

### Modify report format
Edit `scripts/update-commit-report.sh` to change the report structure.

### Add more slash commands
Create new `.md` files in `.claude/commands/` with instructions for Claude Code.

### Configure hooks
Edit `.claude/settings.json` to add or modify automation triggers.
