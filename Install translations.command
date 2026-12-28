#!/bin/bash
# Installs a translation of Hearthstone Maccess as the mod's own wording ("Change what the mod says").
# Usage: double-click, or: bash "Install translations.command" [language, such as plPL] [Hearthstone folder]
here="$(cd "$(dirname "$0")" && pwd)"
language="${1:-}"
hs="${2:-/Applications/Hearthstone}"
acc="$hs/Accessibility"

if [ ! -e "$acc/HearthstoneAccess/HearthstoneAccess.dll" ]; then
    echo "Hearthstone Maccess was not found in $hs."
    echo "Install it first: https://arctic-labs.com/store/hearthstone-maccess"
    exit 1
fi

if [ -z "$language" ]; then
    # The only language next to English that Battle.net has installed is used without asking
    found=""
    count=0
    for file in "$here"/phrases/*.txt; do
        code="$(basename "$file" .txt)"
        if [ -d "$hs/Strings/$code" ]; then found="$code"; count=$((count + 1)); fi
    done
    if [ "$count" -eq 1 ]; then
        language="$found"
    else
        echo "Languages:"
        for file in "$here"/phrases/*.txt; do
            echo "$(basename "$file" .txt): $(sed -n '1s/^# Set: //p' "$file")"
        done
        printf "Type the code of your language, such as plPL, and press Return: "
        read -r language
    fi
fi

source="$here/phrases/$language.txt"
if [ -z "$language" ] || [ ! -f "$source" ]; then
    echo "There is no translation called \"$language\"."
    exit 1
fi
name="$(sed -n '1s/^# Set: //p' "$source")"
target="$acc/macos-phrases.txt"
sets="$acc/phrase-sets"
mkdir -p "$sets" || exit 1

# Wording that is already there is kept as a phrase set of its own
if [ -s "$target" ] && ! cmp -s "$source" "$target"; then
    kept="Before translation $(date '+%Y-%m-%d %H.%M.%S')"
    { echo "# Set: $kept"; grep -v '^# Set: ' "$target"; } > "$sets/$kept.txt" ||
        { echo "The current wording could not be saved, so nothing was changed."; exit 1; }
    echo "Your previous wording is saved as the phrase set \"$kept\"."
fi

if cp "$source" "$sets/$name.txt" && cp "$source" "$target.new" && mv -f "$target.new" "$target"; then
    echo "Done. Hearthstone Maccess now uses: $name ($language)."
    echo "It works right away, even while Hearthstone is running."
else
    rm -f "$target.new"
    echo "The translation could not be copied to $acc."
    exit 1
fi
