#!/bin/bash
# Sync all markdown files to Confluence using Mark
# https://github.com/kovetskiy/mark

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

# Load environment variables
if [ -f "$PROJECT_DIR/.env" ]; then
    export $(grep -v '^#' "$PROJECT_DIR/.env" | xargs)
fi

# Check if Mark is installed
if ! command -v mark &> /dev/null; then
    echo "Error: 'mark' is not installed."
    echo "Install with: brew install kovetskiy/mark/mark"
    exit 1
fi

# Check required environment variables
if [ -z "$CONFLUENCE_BASE_URL" ] || [ -z "$CONFLUENCE_USERNAME" ] || [ -z "$CONFLUENCE_PASSWORD" ]; then
    echo "Error: Confluence credentials not configured."
    echo "Please set the following in your .env file:"
    echo "  CONFLUENCE_BASE_URL"
    echo "  CONFLUENCE_USERNAME"
    echo "  CONFLUENCE_PASSWORD"
    exit 1
fi

echo "Syncing documentation to Confluence..."
echo "Base URL: $CONFLUENCE_BASE_URL"
echo ""

# Sync README
echo "→ Syncing README.md..."
mark -f "$PROJECT_DIR/README.md" \
    --base-url "$CONFLUENCE_BASE_URL" \
    --username "$CONFLUENCE_USERNAME" \
    --password "$CONFLUENCE_PASSWORD" \
    ${CONFLUENCE_SPACE:+--space "$CONFLUENCE_SPACE"} \
    2>&1 || echo "  Warning: README sync failed"

# Sync all commit reports
if ls "$PROJECT_DIR/commit-reports"/*.md 1> /dev/null 2>&1; then
    echo ""
    echo "→ Syncing commit reports..."
    for report in "$PROJECT_DIR/commit-reports"/*.md; do
        filename=$(basename "$report")
        echo "  - $filename"
        mark -f "$report" \
            --base-url "$CONFLUENCE_BASE_URL" \
            --username "$CONFLUENCE_USERNAME" \
            --password "$CONFLUENCE_PASSWORD" \
            ${CONFLUENCE_SPACE:+--space "$CONFLUENCE_SPACE"} \
            2>&1 || echo "    Warning: $filename sync failed"
    done
else
    echo "No commit reports found to sync."
fi

echo ""
echo "✓ Sync complete!"
