#!/bin/sh
# Build the release archive: dist/rcmd-kde-VERSION.tar.gz
set -eu
cd "$(dirname "$0")"
version=$(python3 -c 'import json; print(json.load(open("plasmoid/metadata.json"))["KPlugin"]["Version"])')
name=rcmd-kde-$version

mkdir -p dist
# S: keep the target of the engine.js symlink as it is
tar -czf "dist/$name.tar.gz" --owner=0 --group=0 --exclude=__pycache__ --transform "s,^,$name/,S" \
    install.sh README.md LICENSE bin keyd kwin plasmoid systemd
echo "dist/$name.tar.gz"
