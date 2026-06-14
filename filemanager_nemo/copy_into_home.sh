#!/usr/bin/env bash

SCRIPT_HOME='./HOME'
find "$SCRIPT_HOME" -type f | while read -r file; do
    dest="$HOME/${file#"$SCRIPT_HOME/"}"
    mkdir -p "$(dirname "$dest")"  # allows symlinks instead of folders - no single cp command allows that without pre-prep
    cp "$file" "$dest"
    echo "copied '$file' into '$dest'"
done
