#!/usr/bin/env bash

#!/bin/bash

ACCEL_PATH='<Actions>/DirViewActions/OpenInTerminal'
SHORTCUT='<Primary><Shift>t'
LINE="(gtk_accel_path \"$ACCEL_PATH\" \"$SHORTCUT\")"

CANDIDATES=(
    "$HOME/.gnome2/accels/nemo"
    "$HOME/.config/nemo/accels"
)

echo "This will close all open Nemo (file manager) windows."
read -rp "Continue? [y/N] " answer
[[ "$answer" =~ ^[Yy]$ ]] || { echo "Aborted."; exit 1; }

nemo --quit 2>/dev/null
sleep 1

for file in "${CANDIDATES[@]}"; do
    dir="$(dirname "$file")"
    created_dir=false
    created_file=false

    # Track what we create so we can clean up on failure
    if [ ! -d "$dir" ]; then
        mkdir -p "$dir"
        created_dir=true
    fi

    if [ ! -f "$file" ]; then
        echo "$LINE" > "$file"
        created_file=true
    else
        # Back up, then add/replace the entry
        cp "$file" "$file.bak"
        if grep -qF "$ACCEL_PATH" "$file"; then
            sed -i "s|.*$(echo "$ACCEL_PATH" | sed 's|/|\\/|g').*|$LINE|" "$file"
        else
            echo "$LINE" >> "$file"
        fi
    fi

    # Start Nemo briefly and capture stderr
    stderr=$(nemo 2>&1 &)
    sleep 2
    stderr=$(nemo --quit 2>&1)

    if echo "$stderr" | grep -q "gtk_accel_map"; then
        echo "✗ $file — not recognized by this Nemo version"
        # Roll back
        if $created_file; then
            rm "$file"
            $created_dir && rmdir "$dir" 2>/dev/null
        elif [ -f "$file.bak" ]; then
            mv "$file.bak" "$file"
        fi
        sleep 1
    else
        echo "✓ $file — shortcut set successfully"
        rm -f "$file.bak"
        echo "Ctrl+Shift+T will now open a terminal in Nemo."
        exit 0
    fi
done

echo "None of the known locations worked. Your Nemo version may store accels elsewhere."
exit 1
