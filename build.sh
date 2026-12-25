#!/bin/sh
# Build the release files in dist/: the archive, and deb, rpm and Arch packages (needs nfpm or docker)
set -eu
cd "$(dirname "$0")"
version=$(python3 -c 'import json; print(json.load(open("plasmoid/metadata.json"))["KPlugin"]["Version"])')
name=rcmd-kde-$version

mkdir -p dist
# S: keep the target of the engine.js symlink as it is
tar -czf "dist/$name.tar.gz" --owner=0 --group=0 --exclude=__pycache__ --transform "s,^,$name/,S" \
    install.sh README.md LICENSE bin keyd kwin plasmoid systemd
echo "dist/$name.tar.gz"

# Packages install to /usr, so rcmd-ctl is not in the home folder and the widget needs its own engine.js
stage=dist/stage
rm -rf "$stage"
mkdir -p "$stage/app"
cp -r bin keyd "$stage/app"
rm -rf "$stage/app/bin/rcmd-reload" "$stage/app/bin/__pycache__" # rcmd-reload is for development
cp -rL kwin plasmoid systemd "$stage"
sed -i 's,\\"$HOME/.local/bin/rcmd-ctl\\",/usr/bin/rcmd-ctl,' "$stage/plasmoid/contents/ui/Ctl.qml"
sed -i 's,%h/.local/bin,/usr/bin,' "$stage/systemd/rcmd-assign@.service"
if grep -rn '/\.local/' "$stage"; then
    echo "home folder paths left in the package" >&2
    exit 1
fi

if command -v nfpm >/dev/null; then
    nfpm() { VERSION=$version command nfpm "$@"; }
else
    nfpm() {
        docker run --rm -u "$(id -u):$(id -g)" -v "$PWD:/src" -w /src -e VERSION="$version" goreleaser/nfpm "$@"
    }
fi
for format in deb rpm archlinux; do
    nfpm package --config packaging/nfpm.yaml --packager "$format" --target dist/
done
rm -rf "$stage"
