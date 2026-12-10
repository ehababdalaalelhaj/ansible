#!/usr/bin/env bash
set -euo pipefail

# Set target directory (defaults to current directory if not passed as an argument)
TARGET_DIR="${1:-.}"

if [[ ! -d "$TARGET_DIR" ]]; then
    echo "Error: Directory '$TARGET_DIR' does not exist."
    exit 1
fi

# Define items to keep
KEEP_ARGS=(
    ! -name 'README.md'
    ! -name '.gitignore'
    ! -name '.git'
    ! -name 'instructions.txt'
    ! -name 'clean-ansible.sh' # Prevents the script from deleting itself
)

echo "Target directory: $(realpath "$TARGET_DIR")"
echo "The following items will be DELETED:"
echo "----------------------------------------"

# Find and list matching items
mapfile -d '' ITEMS_TO_DELETE < <(find "$TARGET_DIR" -mindepth 1 -maxdepth 1 "${KEEP_ARGS[@]}" -print0)

if [[ ${#ITEMS_TO_DELETE[@]} -eq 0 ]]; then
    echo "Nothing to delete."
    exit 0
fi

printf '%s\n' "${ITEMS_TO_DELETE[@]}"
echo "----------------------------------------"

# Ask for confirmation
read -r -p "Are you sure you want to permanently delete these items? [y/N]: " CONFIRM
if [[ "$CONFIRM" =~ ^[Yy]$ ]]; then
    rm -rf -- "${ITEMS_TO_DELETE[@]}"
    echo "Cleanup complete."
else
    echo "Aborted. No files were deleted."
fi

