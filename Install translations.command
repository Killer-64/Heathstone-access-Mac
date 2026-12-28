#!/bin/bash
# Copies the translated messages of Hearthstone Maccess into the game's Strings folder.
# Usage: double-click, or: bash "Install translations.command" [Hearthstone folder]
here="$(cd "$(dirname "$0")" && pwd)"
hs="${1:-/Applications/Hearthstone}"

if [ ! -d "$hs/Strings" ]; then
    echo "Hearthstone was not found in $hs."
    echo "Run this again with the folder, for example: bash \"$0\" \"/path/to/Hearthstone\""
    exit 1
fi
[ -e "$hs/Accessibility/HearthstoneAccess/HearthstoneAccess.dll" ] ||
    echo "Note: Hearthstone Maccess doesn't seem to be installed. Get it from https://arctic-labs.com/store/hearthstone-maccess"

count=0
failed=0
for source in "$here"/strings/*/ACCESSIBILITY.txt; do
    language="$(basename "$(dirname "$source")")"
    # Only the languages that Battle.net has installed
    [ -d "$hs/Strings/$language" ] || continue
    target="$hs/Strings/$language/ACCESSIBILITY.txt"
    # Another mod's file is kept once, next to the new one
    if [ -e "$target" ] && ! cmp -s "$source" "$target" && [ ! -e "$target.backup" ]; then
        cp -p "$target" "$target.backup" || { echo "$language: could not back up the current file"; failed=1; continue; }
    fi
    if cp "$source" "$target"; then
        echo "$language: installed"
        count=$((count + 1))
    else
        echo "$language: could not be copied"
        failed=1
    fi
done

if [ "$failed" -ne 0 ]; then
    echo "Something went wrong. See above."
    exit 1
fi
if [ "$count" -eq 0 ]; then
    echo "None of the translated languages is installed in Hearthstone. Choose the language in Battle.net first."
    exit 1
fi
echo "Done. Restart Hearthstone if it is running."
