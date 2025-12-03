# Sync Reports to Confluence

Sync the daily commit reports to Confluence.

## Instructions

1. Check if `.env` file exists with Confluence credentials
2. If not configured, prompt user to set up credentials
3. Read today's report from `commit-reports/YYYY-MM-DD.md`
4. Convert markdown to Confluence format
5. Upsert to Confluence

## Execution

Run:
```bash
./scripts/confluence-api.sh upsert "Commit Report - $(date +%Y-%m-%d)" "$(cat commit-reports/$(date +%Y-%m-%d).md | ./scripts/confluence-api.sh convert -)"
```

## If credentials not set

Tell the user to create a `.env` file with:
```
CONFLUENCE_DOMAIN=yourcompany.atlassian.net
CONFLUENCE_EMAIL=your-email@company.com
CONFLUENCE_API_TOKEN=your-api-token
CONFLUENCE_SPACE_ID=123456
```

They can get an API token from: https://id.atlassian.com/manage-profile/security/api-tokens
