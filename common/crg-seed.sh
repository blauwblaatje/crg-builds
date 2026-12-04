#!/bin/sh
# crg-seed.sh INSTALL_DIR DATA_DIR
# Creates the data folders and copies the release's example files into them,
# without overwriting anything that is already there. No owners or modes are
# copied, so it also works on a FAT partition.
set -eu
dir=$1 data=$2
while read -r p; do
    mkdir -p "$data/$p"
    cp -R --preserve=timestamps --update=none "$dir/defaults/$p/." "$data/$p/"
done < "$dir/bin/data-paths"
