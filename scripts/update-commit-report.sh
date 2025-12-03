#!/bin/bash
# Update daily commit report after each commit
# Called automatically by Claude Code hooks

set -e

REPORT_DIR="$(dirname "$0")/../commit-reports"
TODAY=$(date +%Y-%m-%d)
REPORT_FILE="$REPORT_DIR/$TODAY.md"
TIMESTAMP=$(date +"%H:%M:%S")

# Get the latest commit info
COMMIT_HASH=$(git rev-parse --short HEAD 2>/dev/null || echo "unknown")
COMMIT_MSG=$(git log -1 --pretty=format:"%s" 2>/dev/null || echo "No commit message")
COMMIT_AUTHOR=$(git log -1 --pretty=format:"%an" 2>/dev/null || echo "Unknown")
FILES_CHANGED=$(git diff-tree --no-commit-id --name-only -r HEAD 2>/dev/null | head -20 || echo "")

# Create report directory if it doesn't exist
mkdir -p "$REPORT_DIR"

# Create or append to today's report
if [ ! -f "$REPORT_FILE" ]; then
    cat > "$REPORT_FILE" << EOF
# Commit Report - $TODAY

*Auto-generated daily commit report*

---

EOF
fi

# Append the new commit entry
cat >> "$REPORT_FILE" << EOF

## [$COMMIT_HASH] - $TIMESTAMP

**Author:** $COMMIT_AUTHOR

**Message:** $COMMIT_MSG

**Files Changed:**
EOF

# Add files list
if [ -n "$FILES_CHANGED" ]; then
    echo "$FILES_CHANGED" | while read -r file; do
        echo "- \`$file\`" >> "$REPORT_FILE"
    done
else
    echo "- No files recorded" >> "$REPORT_FILE"
fi

echo "" >> "$REPORT_FILE"
echo "---" >> "$REPORT_FILE"

echo "Updated commit report: $REPORT_FILE"

# Auto-commit the report (optional - uncomment to enable)
# git add "$REPORT_FILE"
# git commit -m "docs: update commit report for $TODAY" --no-verify
