#!/bin/bash
# Confluence Cloud API Integration Script
# Version: 1.1.0
# Note: For markdown sync, prefer using Mark (https://github.com/kovetskiy/mark)
#
# Required environment variables:
#   CONFLUENCE_DOMAIN    - Your Atlassian domain (e.g., yourcompany.atlassian.net)
#   CONFLUENCE_EMAIL     - Your Atlassian account email
#   CONFLUENCE_API_TOKEN - API token from https://id.atlassian.com/manage-profile/security/api-tokens
#   CONFLUENCE_SPACE_ID  - The space ID where pages will be created

set -e

# Load environment variables from .env if it exists
if [ -f "$(dirname "$0")/../.env" ]; then
    source "$(dirname "$0")/../.env"
fi

# Validate required environment variables
validate_env() {
    local missing=()
    [ -z "$CONFLUENCE_DOMAIN" ] && missing+=("CONFLUENCE_DOMAIN")
    [ -z "$CONFLUENCE_EMAIL" ] && missing+=("CONFLUENCE_EMAIL")
    [ -z "$CONFLUENCE_API_TOKEN" ] && missing+=("CONFLUENCE_API_TOKEN")
    [ -z "$CONFLUENCE_SPACE_ID" ] && missing+=("CONFLUENCE_SPACE_ID")

    if [ ${#missing[@]} -ne 0 ]; then
        echo "Error: Missing required environment variables: ${missing[*]}" >&2
        echo "Please set these in your .env file or export them." >&2
        exit 1
    fi
}

# Base64 encode credentials for Basic Auth
get_auth_header() {
    echo -n "$CONFLUENCE_EMAIL:$CONFLUENCE_API_TOKEN" | base64
}

# Create a new Confluence page
# Usage: create_page "Page Title" "HTML content" [parent_page_id]
create_page() {
    local title="$1"
    local content="$2"
    local parent_id="$3"

    validate_env

    local auth=$(get_auth_header)
    local payload

    # Escape content for JSON
    local escaped_content=$(echo "$content" | jq -Rs .)

    if [ -n "$parent_id" ]; then
        payload=$(cat <<EOF
{
    "spaceId": "$CONFLUENCE_SPACE_ID",
    "title": "$title",
    "parentId": "$parent_id",
    "body": {
        "representation": "storage",
        "value": $escaped_content
    }
}
EOF
)
    else
        payload=$(cat <<EOF
{
    "spaceId": "$CONFLUENCE_SPACE_ID",
    "title": "$title",
    "body": {
        "representation": "storage",
        "value": $escaped_content
    }
}
EOF
)
    fi

    curl -s -X POST "https://$CONFLUENCE_DOMAIN/wiki/api/v2/pages" \
        -H "Authorization: Basic $auth" \
        -H "Content-Type: application/json" \
        -d "$payload"
}

# Update an existing Confluence page
# Usage: update_page "page_id" "New Title" "HTML content"
update_page() {
    local page_id="$1"
    local title="$2"
    local content="$3"

    validate_env

    local auth=$(get_auth_header)

    # Get current version number
    local current_version=$(curl -s -X GET "https://$CONFLUENCE_DOMAIN/wiki/api/v2/pages/$page_id" \
        -H "Authorization: Basic $auth" | jq -r '.version.number')

    local new_version=$((current_version + 1))
    local escaped_content=$(echo "$content" | jq -Rs .)

    local payload=$(cat <<EOF
{
    "id": "$page_id",
    "status": "current",
    "title": "$title",
    "body": {
        "representation": "storage",
        "value": $escaped_content
    },
    "version": {
        "number": $new_version
    }
}
EOF
)

    curl -s -X PUT "https://$CONFLUENCE_DOMAIN/wiki/api/v2/pages/$page_id" \
        -H "Authorization: Basic $auth" \
        -H "Content-Type: application/json" \
        -d "$payload"
}

# Find a page by title
# Usage: find_page "Page Title"
find_page() {
    local title="$1"

    validate_env

    local auth=$(get_auth_header)
    local encoded_title=$(echo "$title" | jq -sRr @uri)

    curl -s -X GET "https://$CONFLUENCE_DOMAIN/wiki/api/v2/pages?spaceId=$CONFLUENCE_SPACE_ID&title=$encoded_title" \
        -H "Authorization: Basic $auth"
}

# Create or update a page (upsert)
# Usage: upsert_page "Page Title" "HTML content" [parent_page_id]
upsert_page() {
    local title="$1"
    local content="$2"
    local parent_id="$3"

    # Check if page exists
    local existing=$(find_page "$title")
    local page_id=$(echo "$existing" | jq -r '.results[0].id // empty')

    if [ -n "$page_id" ]; then
        echo "Updating existing page: $page_id" >&2
        update_page "$page_id" "$title" "$content"
    else
        echo "Creating new page: $title" >&2
        create_page "$title" "$content" "$parent_id"
    fi
}

# Convert Markdown to Confluence storage format (basic conversion)
# Usage: md_to_confluence "markdown content"
md_to_confluence() {
    local md="$1"

    # Basic markdown to HTML conversion
    # For production, consider using pandoc or a proper converter
    echo "$md" | sed \
        -e 's/^### \(.*\)$/<h3>\1<\/h3>/g' \
        -e 's/^## \(.*\)$/<h2>\1<\/h2>/g' \
        -e 's/^# \(.*\)$/<h1>\1<\/h1>/g' \
        -e 's/^\* \(.*\)$/<li>\1<\/li>/g' \
        -e 's/^\- \(.*\)$/<li>\1<\/li>/g' \
        -e 's/`\([^`]*\)`/<code>\1<\/code>/g' \
        -e 's/\*\*\([^*]*\)\*\*/<strong>\1<\/strong>/g' \
        -e 's/\*\([^*]*\)\*/<em>\1<\/em>/g' \
        -e 's/^$/<br\/>/g'
}

# Main command handler
case "$1" in
    create)
        create_page "$2" "$3" "$4"
        ;;
    update)
        update_page "$2" "$3" "$4"
        ;;
    find)
        find_page "$2"
        ;;
    upsert)
        upsert_page "$2" "$3" "$4"
        ;;
    convert)
        md_to_confluence "$2"
        ;;
    *)
        echo "Confluence API Script"
        echo ""
        echo "Usage: $0 <command> [args...]"
        echo ""
        echo "Commands:"
        echo "  create <title> <content> [parent_id]  - Create a new page"
        echo "  update <page_id> <title> <content>    - Update an existing page"
        echo "  find <title>                          - Find a page by title"
        echo "  upsert <title> <content> [parent_id]  - Create or update a page"
        echo "  convert <markdown>                    - Convert markdown to Confluence format"
        echo ""
        echo "Environment variables required:"
        echo "  CONFLUENCE_DOMAIN, CONFLUENCE_EMAIL, CONFLUENCE_API_TOKEN, CONFLUENCE_SPACE_ID"
        ;;
esac
