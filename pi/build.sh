#!/bin/bash -e
# Builds the Raspberry Pi image: pi/build.sh, result in pi/deploy/.
# ONLY_CRG=1 pi/build.sh redoes only the CRG stage after a first full build.
# Needs Docker and python3, and on a non-ARM computer qemu-user-binfmt.
cd "$(dirname "$0")"
PI_GEN_REF=${PI_GEN_REF:-ac7da68984dee90bee0e581a3dd2af067ec824bd}
version=$(cat ../crg-version)
work=work/pi-gen

[ -d "$work" ] || git clone -q -b arm64 https://github.com/RPi-Distro/pi-gen.git "$work"
git -C "$work" fetch -q origin arm64
git -C "$work" checkout -q --force "$PI_GEN_REF"
git -C "$work" clean -q -fdx -e work -e deploy

cp -a stage-crg "$work/"
# git keeps no empty folders: 00-crg/files only exists in a working copy
mkdir -p "$work/stage-crg/00-crg/files" "$work/stage-crg/01-kiosk/files"
cp -a ../common "$work/stage-crg/00-crg/files/common"
cp -a ../common "$work/stage-crg/01-kiosk/files/common"
python3 ../common/kiosk/make-blank-cursor.py "$work/stage-crg/01-kiosk/files/icons"
# only the CRG image, not Raspberry Pi OS Lite as well
touch "$work/stage2/SKIP_IMAGES"
# ONLY_CRG=1: rebuild just stage-crg on the base system of the last build
if [ "${ONLY_CRG:-0}" = 1 ]; then
    touch "$work/stage0/SKIP" "$work/stage1/SKIP" "$work/stage2/SKIP"
    CONTINUE=1
fi
{ cat config; echo "export CRG_VERSION=$version"; } > "$work/config"

# keep the build container, so ONLY_CRG=1 can reuse its base system
(cd "$work" && CONTINUE=${CONTINUE:-0} PRESERVE_CONTAINER=1 ./build-docker.sh)
mkdir -p deploy
cp "$work"/deploy/*.img.xz "$work"/deploy/*.info deploy/ 2>/dev/null || cp "$work"/deploy/* deploy/
ls -l deploy
