#!/bin/bash
# Update daily commit report after each commit
# Called automatically by Claude Code hooks or manually

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
REPORT_DIR="$PROJECT_DIR/commit-reports"
TODAY=$(date +%Y-%m-%d)
REPORT_FILE="$REPORT_DIR/$TODAY.md"
TIMESTAMP=$(date +"%H:%M:%S")

# Load environment for Confluence space
if [ -f "$PROJECT_DIR/.env" ]; then
    export $(grep -v '^#' "$PROJECT_DIR/.env" | xargs 2>/dev/null) || true
fi

# Get the latest commit info
COMMIT_HASH=$(git rev-parse --short HEAD 2>/dev/null || echo "unknown")
COMMIT_MSG=$(git log -1 --pretty=format:"%s" 2>/dev/null || echo "No commit message")
COMMIT_BODY=$(git log -1 --pretty=format:"%b" 2>/dev/null || echo "")
COMMIT_AUTHOR=$(git log -1 --pretty=format:"%an" 2>/dev/null || echo "Unknown")
FILES_CHANGED=$(git diff-tree --no-commit-id --name-only -r HEAD 2>/dev/null | head -20 || echo "")

# Create report directory if it doesn't exist
mkdir -p "$REPORT_DIR"

# Create new report with Mark metadata if it doesn't exist
if [ ! -f "$REPORT_FILE" ]; then
    SPACE_KEY="${CONFLUENCE_SPACE:-DOCS}"
    cat > "$REPORT_FILE" << EOF
<!-- Space: $SPACE_KEY -->
<!-- Title: Commit Report - $TODAY -->
<!-- Parent: Commit Reports -->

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
EOF

# Add commit body if present
if [ -n "$COMMIT_BODY" ]; then
    cat >> "$REPORT_FILE" << EOF

**Details:**
$COMMIT_BODY
EOF
fi

# Add files list header
echo "" >> "$REPORT_FILE"
echo "**Files Changed:**" >> "$REPORT_FILE"

# Add files list
if [ -n "$FILES_CHANGED" ]; then
    echo "$FILES_CHANGED" | while read -r file; do
        if [ -n "$file" ]; then
            echo "- \`$file\`" >> "$REPORT_FILE"
        fi
    done
else
    echo "- No files recorded" >> "$REPORT_FILE"
fi

echo "" >> "$REPORT_FILE"
echo "---" >> "$REPORT_FILE"

echo "✓ Updated commit report: $REPORT_FILE"
