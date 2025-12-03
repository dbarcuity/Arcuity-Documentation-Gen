# Generate Commit Summary

Analyze the staged changes and generate a detailed commit summary.

## Instructions

1. Run `git diff --cached` to see staged changes
2. Run `git status` to see what files are staged
3. Analyze the code changes thoroughly

## Generate Summary

Create a commit message with this structure:

```
<type>(<scope>): <short description>

<detailed description of what changed and why>

Changes:
- [file]: [what changed]
- [file]: [what changed]

Impact:
- [any notable impacts or considerations]
```

Types: feat, fix, docs, style, refactor, test, chore

## Output

1. Display the suggested commit message
2. Ask if the user wants to:
   - Use this message for the commit
   - Modify it
   - Add to daily report

If adding to daily report, append to `commit-reports/YYYY-MM-DD.md`
