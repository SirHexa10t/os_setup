#!/usr/bin/env bash

script_dir=$(dirname -- "$(readlink -f -- "$BASH_SOURCE")")
cp -r "$script_dir/scripts/" "$HOME/.local/share/nemo/"

