#!/bin/bash -e
# Builds the USB stick image: usb/build.sh, result in usb/deploy/.
# Needs Docker; mkosi runs in a privileged container.
# DEBUG=1 usb/build.sh makes a test image with a root login.
cd "$(dirname "$0")"
version=$(cat ../crg-version)
rm -rf work/extra
mkdir -p work/extra/opt work/extra/usr/local/bin work/extra/etc/systemd/system work/extra/etc/pam.d \
    work/cache deploy

# CRG and the parts shared with the Raspberry Pi image
[ -f "work/crg-scoreboard_${version}.zip" ] || curl -fsSL -o "work/crg-scoreboard_${version}.zip" \
    "https://github.com/rollerderby/scoreboard/releases/download/${version}/crg-scoreboard_${version}.zip"
../common/crg-install.sh "work/crg-scoreboard_${version}.zip" work/extra/opt/crg /var/lib/crg
echo "${version}" > work/extra/opt/crg/VERSION
install -m 755 ../common/kiosk/crg-browser work/extra/usr/local/bin/
install -m 644 ../common/kiosk/crg-kiosk.service ../common/system/crg.service \
    ../common/system/crg-port80.service work/extra/etc/systemd/system/
install -m 644 ../common/kiosk/crg-kiosk.pam work/extra/etc/pam.d/crg-kiosk
install -m 644 ../common/system/crg-port80.nft work/extra/etc/
python3 ../common/kiosk/make-blank-cursor.py work/extra/usr/share/icons

docker build -q -t crg-usb-builder -f builder.Dockerfile . >/dev/null
# DEBUG=1: root password "crg", automatic login and the journal on the serial port, for testing only
debug=()
if [ "${DEBUG:-0}" = 1 ]; then
    debug=(--root-password=crg --autologin=yes
        "--kernel-command-line=$(sed -n 's/^KernelCommandLine=//p' mkosi.conf | sed 's/ quiet / /') console=tty1 console=ttyS0,115200 systemd.journald.forward_to_console=1")
fi
docker run --rm --privileged -v "$PWD:/usb" -w /usb crg-usb-builder \
    mkosi --force --extra-tree=work/extra --cache-directory=work/cache --output-directory=work/out \
        --image-version="${version}" "${debug[@]}" build
cp work/out/crg-scoreboard-usb_"${version}".raw.xz "deploy/crg-scoreboard-usb-${version}.img.xz"
ls -l deploy
