#!/usr/bin/env sh

nix-shell -p nixfmt --run 'find . -name "*.nix" -exec nixfmt {} +'

