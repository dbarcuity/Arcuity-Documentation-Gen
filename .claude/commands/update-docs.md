# Generate Commit Summary and Update Documentation

You are helping generate documentation for code changes. Follow these steps:

## Step 1: Analyze Recent Changes

Run `git log --oneline -10` and `git diff HEAD~1` (or appropriate range) to understand recent changes.

## Step 2: Generate Summary

Create a comprehensive summary that includes:
- **Overview**: Brief description of what changed
- **Files Modified**: List of files with a short description of changes
- **Key Changes**: Bullet points of significant modifications
- **Impact**: Any breaking changes or notable impacts

## Step 3: Update Daily Report

1. Check if today's report exists in `commit-reports/YYYY-MM-DD.md`
2. If not, create it with a header
3. Append the new commit summary to the file

Format for the report:
```markdown
# Commit Report - YYYY-MM-DD

## Commit: [short hash] - [time]

### Summary
[Generated summary]

### Files Changed
- file1.ts: [description]
- file2.ts: [description]

### Details
[Detailed analysis]

---
```

## Step 4: Sync to Confluence (if configured)

If the user wants to sync to Confluence, use the script at `scripts/confluence-api.sh`:

```bash
./scripts/confluence-api.sh upsert "Commit Report - $(date +%Y-%m-%d)" "$(cat commit-reports/$(date +%Y-%m-%d).md)"
```

## Step 5: Commit the Updated Report

After updating the report file, commit it:
```bash
git add commit-reports/
git commit -m "docs: update daily commit report for $(date +%Y-%m-%d)"
```

Now analyze the repository and generate the documentation.
