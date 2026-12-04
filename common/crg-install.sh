#!/bin/sh
# crg-install.sh ZIP INSTALL_DIR DATA_DIR
# Unpacks a CRG release zip into INSTALL_DIR and replaces every folder CRG
# writes to with a link into DATA_DIR, so games, uploads and settings live
# apart from the program and survive an update. What the release ships in
# those folders goes to INSTALL_DIR/defaults, crg-seed.sh copies it over.
set -eu
zip=$1 dir=$2 data=$3
here=$(dirname "$0")
tmp=$(mktemp -d)
unzip -q "$zip" -d "$tmp"
mkdir -p "$dir"
cp -a "$tmp"/crg-scoreboard_*/. "$dir"/
rm -rf "$tmp" "$dir/scoreboard-Windows.exe" "$dir/scoreboard-mac.command"
mkdir -p "$dir/bin"
cp "$here/data-paths" "$here/crg-seed.sh" "$dir/bin/"
chmod 755 "$dir/bin/crg-seed.sh"
while read -r p; do
    mkdir -p "$dir/defaults/$p" "$(dirname "$dir/$p")"
    if [ -d "$dir/$p" ]; then
        cp -a "$dir/$p/." "$dir/defaults/$p/"
        rm -rf "${dir:?}/$p"
    fi
    ln -s "$data/$p" "$dir/$p"
done < "$here/data-paths"
